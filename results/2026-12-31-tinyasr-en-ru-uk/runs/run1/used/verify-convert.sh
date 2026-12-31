#!/usr/bin/env bash
# Rebuild a published GGUF file by running a named conversion script on its stated inputs, and compare the two.
#
#   verify-convert.sh setup   MODEL                  download and check the files, build the container
#   verify-convert.sh rebuild MODEL RUN ["REASON"]   convert and compare; REASON says why you try this run
#   verify-convert.sh test    MODEL RUN              change one bit in our file; the checker must notice
#   verify-convert.sh same    MODEL RUN1 RUN2        check that two of our own runs gave the same file
#
# MODEL is a settings file in models/, without ".conf". RUN is a new name you choose, such as run1.
#
# Exit codes of "rebuild":
#   0 whole file matches   3 only tensors match   1 a tensor differs   2 error, no verdict
set -Eeuo pipefail
# Any command that fails unexpectedly is an error (2). It must never look like "a tensor differs" (1).
trap 'echo "ERROR: unexpected failure at line $LINENO" >&2; exit 2' ERR

PROJECT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECKER="$PROJECT/tools/ggufcheck.py"
# Podman gets its own private storage here, separate from the images and containers of any other work.
RUNTIME="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/verisame"
PODMAN=(podman --cgroup-manager=cgroupfs --root "$PROJECT/.podman/storage"
        --runroot "$RUNTIME/run" --tmpdir "$RUNTIME/tmp")
LOW=(nice -n 19 ionice -c 3)   # low priority, so that other programs stay responsive
EVIDENCE=(Containerfile requirements.lock environment.txt)

die() { echo "ERROR: $*" >&2; exit 2; }
usage() { sed -n '2,12s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"; exit 2; }
check_run_name() { [[ "$1" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "RUN may only have small letters, numbers and dashes"; }

# Compare every file with the hash in the settings file. Any difference stops the script.
check_hashes() { ( cd "$WORK" && printf '%s\n' "$SHA256SUMS" | sha256sum --check --strict --quiet ); }

hash_ok() {   # is this one file here, with the hash in the settings file?
  local line
  line="$(printf '%s\n' "$SHA256SUMS" | grep -E "^[0-9a-f]{64}  $1\$")" || die "no hash for $1 in $CONF"
  [ -f "$WORK/$1" ] && ( cd "$WORK" && printf '%s\n' "$line" | sha256sum --check --strict --status )
}

# Save the comparison first and show it afterwards, so that a verdict is only seen once its report is complete.
# "NAME.txt" is a finished comparison. "NAME-error.txt" is one that gave no verdict.
compare_logged() {
  local log="$1" code=0; shift
  python3 "$CHECKER" compare "$@" > "$log.part" 2>&1 || code=$?
  case "$code" in
    0|1|3) mv "$log.part" "$log" || return 2; cat "$log" || return 2 ;;
    *) mv "$log.part" "${log%.txt}-error.txt" || return 2; cat "${log%.txt}-error.txt" || return 2; code=2 ;;
  esac
  return "$code"
}

save_build_evidence() {
  local image="$1" destination="$2" item
  mkdir -p "$destination"
  for item in "${EVIDENCE[@]}" SHA256SUMS; do
    "${PODMAN[@]}" run --rm --pull=never --network=none --read-only \
      --cap-drop=all --security-opt=no-new-privileges "$image" \
      cat "/build-evidence/$item" > "$destination/$item" \
      || die "could not read the build records from the image; run setup again"
  done
  ( cd "$destination" && sha256sum --check --strict --status SHA256SUMS ) \
    || die "the image's build records do not match their hashes"
}

setup() {
  local path url packed context="$WORK/image/context"
  rm -f "$WORK/image/id.txt" "$WORK/image/id.new"   # no rebuild can start until this setup has finished
  mkdir -p "$WORK/published" "$context"

  echo "== 1/3 Download and check the files"
  while read -r path url; do
    if hash_ok "$path"; then echo "$path: already here"; continue; fi
    mkdir -p "$(dirname "$WORK/$path")"
    curl --fail --location --proto '=https' --output "$WORK/$path.part" "$url" || die "download failed: $path"
    mv "$WORK/$path.part" "$WORK/$path"
    hash_ok "$path" || die "wrong hash: $path"
  done <<< "$DOWNLOADS"

  echo "== 2/3 Unpack and check the inputs"
  while read -r packed path; do
    if hash_ok "$path"; then echo "$path: already here"; continue; fi
    mkdir -p "$(dirname "$WORK/$path")"
    gzip --decompress --stdout "$WORK/$packed" > "$WORK/$path" || die "could not unpack $packed"
    hash_ok "$path" || die "wrong hash after unpacking: $path"
  done <<< "$UNPACK"
  check_hashes || die "wrong hash, see above"
  echo "all $(printf '%s\n' "$SHA256SUMS" | wc -l) hashes OK"

  echo "== 3/3 Build the container"
  cp "$PROJECT/$CONTAINERFILE" "$context/Containerfile"
  cp "$PROJECT/$LOCK" "$context/requirements.lock"
  "${LOW[@]}" "${PODMAN[@]}" build --build-arg "UBUNTU_SNAPSHOT=$UBUNTU_SNAPSHOT" \
    --iidfile "$WORK/image/id.new" --file "$context/Containerfile" "$context" 2>&1 \
    | tee "$WORK/image/build.log" || die "image build failed, see $WORK/image/build.log"
  save_build_evidence "$(cat "$WORK/image/id.new")" "$WORK/image/records"
  mv "$WORK/image/id.new" "$WORK/image/id.txt"
  echo "SETUP DONE"
}

rebuild() {
  local run="$1" reason="$2" dir="$WORK/$1" file="$NAME-$QUANTS.gguf" log image code=0 warned=0 path command mounts=()
  check_run_name "$run"
  [ -s "$WORK/image/id.txt" ] || die "run setup first"
  check_hashes || die "a file has changed since setup, see above"
  mkdir "$dir" 2>/dev/null || die "$run already exists. Old results are never overwritten: choose a new name"
  # Record the attempt before anything else can fail. It stays "unfinished" unless finish() is reached.
  mkdir "$dir/used"
  echo "unfinished" > "$dir/used/status.txt"
  { echo "method: convert"; date --utc '+started: %F %T UTC'; echo "reason: ${reason//$'\n'/ }"; } > "$dir/used/run.txt"

  # No network. The container sees each checked input and the converter, read-only, and one new empty folder.
  # It never sees the published file or an older run. "-I" keeps Python from loading any other local file.
  image="$(cat "$WORK/image/id.txt")"
  log="$dir/$QUANTS-rebuild.log"
  while read -r path; do mounts+=(--volume "$WORK/$path:/$path:ro"); done \
    < <(printf '%s\n' "$SHA256SUMS" | sed -nE 's#^[0-9a-f]{64}  ((inputs|source)/.+)$#\1#p')
  command=("${PODMAN[@]}" run --rm --pull=never --network=none --read-only --cap-drop=all
    --security-opt=no-new-privileges --tmpfs /tmp
    "${mounts[@]}" --volume "$dir/out:/out" "$image"
    /venv/bin/python -I -B "/source/$CONVERTER" "${CONVERT_ARGS[@]}" --output "/out/$file")

  # Keep exactly what was used, so that this run can be repeated later.
  mkdir "$dir/out"
  cp "${BASH_SOURCE[0]}" "$CHECKER" "$CONF" "$dir/used/"
  save_build_evidence "$image" "$dir/used/image-build"
  { echo "image: $image"; echo "command:$(printf ' %q' "${command[@]}")"
    uname -m; grep -m1 'model name' /proc/cpuinfo; grep -m1 '^flags' /proc/cpuinfo; } >> "$dir/used/run.txt"

  echo "== $run $QUANTS: converting"
  "${LOW[@]}" "${command[@]}" > "$log" 2>&1 || code=$?
  if [ "$code" -ne 0 ] || [ ! -s "$dir/out/$file" ]; then
    echo "$run $QUANTS: REBUILD FAILED (exit $code), see $log"; finish "$dir" 2
  fi
  # The converter only warns about an unexpected input. For us that is an error.
  grep -qi '^warning:' "$log" || warned=$?   # 0 = found, 1 = not found, anything else = could not read the log
  if [ "$warned" -ne 1 ]; then
    echo "$run $QUANTS: REBUILD FAILED, the converter gave a warning or its log is unreadable, see $log"; finish "$dir" 2
  fi
  mv "$dir/out/$file" "$dir/$file"
  rmdir "$dir/out" || die "the converter wrote more than one file, see $dir/out"
  compare_logged "$dir/$QUANTS-compare.txt" "$WORK/published/$file" "$dir/$file" || code=$?
  finish "$dir" "$code"
}

finish() { echo "finished, exit code $2" > "$1/used/status.txt"; exit "$2"; }

tamper_test() {
  local dir="$WORK/$1" ours copy code=0
  check_run_name "$1"
  ours="$dir/$NAME-$QUANTS.gguf"; copy="$dir/$NAME-$QUANTS.tampered.gguf"
  [ -s "$ours" ] || die "$1 has no rebuilt file"
  python3 "$CHECKER" tamper "$ours" "$copy" || die "could not make the changed copy"
  compare_logged "$dir/$QUANTS-tamper-test.txt" "$ours" "$copy" || code=$?
  rm -f "$copy"
  [ "$code" -eq 1 ] || die "TEST FAILED (exit $code): do not trust the checker"
  echo "$QUANTS: TEST PASSED, the change was noticed"
}

same() {
  local one="$WORK/$1/$NAME-$QUANTS.gguf" two="$WORK/$2/$NAME-$QUANTS.gguf" code=0
  check_run_name "$1"; check_run_name "$2"
  [ "$1" != "$2" ] || die "name two different runs"
  sha256sum "$one" "$two" || die "a rebuilt file is missing"
  cmp --silent "$one" "$two" || code=$?
  case "$code" in
    0) echo "$QUANTS: SAME" ;;
    1) echo "$QUANTS: DIFFERENT, our own process is not repeatable yet"; exit 1 ;;
    *) die "the two files could not be compared" ;;
  esac
}

[ $# -ge 2 ] || usage
[[ "$2" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || die "bad MODEL name"
CONF="$PROJECT/models/$2.conf"
[ -f "$CONF" ] || die "no settings file: $CONF"
# shellcheck source=/dev/null
. "$CONF"
[ "${METHOD:-}" = convert ] || die "$2 is not a conversion check; use verify-gguf.sh"
[[ "$QUANTS" != *" "* ]] || die "this script handles one file per settings file"
WORK="$PROJECT/runs/$WORK_NAME"
mkdir -p "$WORK"
exec 9> "$WORK/.lock"
flock --nonblock 9 || die "another verify-convert.sh command is still working on $2"

case "$1:$#" in
  setup:2)     setup ;;
  rebuild:3)   rebuild "$3" "" ;;
  rebuild:4)   rebuild "$3" "$4" ;;
  test:3)      tamper_test "$3" ;;
  same:4)      same "$3" "$4" ;;
  *)           usage ;;
esac
