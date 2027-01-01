#!/usr/bin/env bash
# Rebuild a publisher's full-precision GGUF from the original model, and compare the two.
#
#   verify-lineage.sh setup   MODEL       download the original model, build llama.cpp's converter
#   verify-lineage.sh convert MODEL RUN   convert the original to GGUF and compare with the publisher's file
#   verify-lineage.sh same    MODEL RUN1 RUN2   check that two of our own runs gave the same file
#
# MODEL is a settings file in models/, without ".conf". RUN is a new name you choose, such as run1.
#
# A model can have more than one file made from the original. Its settings then list them all in CONVERSIONS, one per
# line: our file name, the publisher's file, its SHA-256, and the converter's options.
#
# Exit codes of "convert" (the worst result of all its files):
#   0 whole file matches   3 only tensors match   1 a tensor differs   2 error
set -euo pipefail

PROJECT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECKER="$PROJECT/tools/ggufcheck.py"
RUNTIME="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/verisame"
PODMAN=(podman --cgroup-manager=cgroupfs --root "$PROJECT/.podman/storage"
        --runroot "$RUNTIME/run" --tmpdir "$RUNTIME/tmp")
LOW=(nice -n 19 ionice -c 3)

die() { echo "ERROR: $*" >&2; exit 2; }
usage() { sed -n '2,14s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"; exit 2; }


# A logging failure is an execution error, never a comparison verdict.
compare_logged() {
  local log="$1"; shift
  local statuses
  python3 "$CHECKER" compare "$@" 2>&1 | tee "$log" || {
    statuses=("${PIPESTATUS[@]}")
    [ "${statuses[1]}" -eq 0 ] || return 2
    case "${statuses[0]}" in
      0|1|2|3) return "${statuses[0]}" ;;
      *) return 2 ;;
    esac
  }
}

setup() {
  local hash path f lock expected
  mkdir -p "$WORK"/{original,image}
  rm -f "$WORK/image/id.txt"

  echo "== 1/3 Download the original model $ORIG_REPO at revision $ORIG_REVISION"
  for f in $ORIG_FILES; do
    # Reuse only files verified against a recorded or predefined hash.
    expected="$(printf '%s\n' "$ORIG_SHA256SUMS" | awk -v path="original/$f" '$2 == path {print $1}')"
    if [ -z "$expected" ] && [ -f "$WORK/SHA256SUMS.original" ]; then
      expected="$(awk -v path="original/$f" '$2 == path {print $1}' "$WORK/SHA256SUMS.original")"
    fi
    if [ -n "$expected" ] && printf '%s  %s\n' "$expected" "$WORK/original/$f" | sha256sum --check --status; then
      echo "$f: verified, already here"; continue
    fi
    # A failed transfer leaves only .part; a retry starts a fresh transfer.
    mkdir -p "$(dirname "$WORK/original/$f")"
    curl --fail --location --proto '=https' --output "$WORK/original/$f.part" \
      "https://huggingface.co/$ORIG_REPO/resolve/$ORIG_REVISION/$f" || die "download failed: $f"
    [ -s "$WORK/original/$f.part" ] || die "empty download: $f"
    if [ -n "$expected" ]; then
      printf '%s  %s\n' "$expected" "$WORK/original/$f.part" | sha256sum --check --status \
        || die "wrong download hash: $f"
    fi
    mv "$WORK/original/$f.part" "$WORK/original/$f"
  done

  echo "== 2/3 Check the files"
  printf '%s\n' "$ORIG_SHA256SUMS" > "$WORK/SHA256SUMS.published"
  ( cd "$WORK" && sha256sum --check SHA256SUMS.published ) || die "wrong hash: delete the file named above and run setup again"
  ( cd "$WORK"; for f in $ORIG_FILES; do sha256sum "original/$f" || exit 2; done ) > "$WORK/SHA256SUMS.original"
  while read -r name target hash options; do
    echo "TARGET $hash"
    if [ ! -f "$WORK/$target" ] && [ -n "${TARGET_REPO:-}" ] && [[ "$target" == published/* ]]; then
      mkdir -p "$WORK/published"
      curl --fail --location --proto '=https' --output "$WORK/$target.part" \
        "https://huggingface.co/$TARGET_REPO/resolve/$TARGET_REVISION/${target##*/}" || die "download failed: $target"
      mv "$WORK/$target.part" "$WORK/$target"
    fi
    echo "$hash  $WORK/$target" | sha256sum --check \
      || die "the publisher's file is missing or wrong: $target (run verify-gguf.sh setup for that model first)"
  done <<< "$CONVERSIONS"

  echo "== 3/3 Build llama.cpp $LLAMA_TAG's converter in a container"
  [ -n "${UBUNTU_SNAPSHOT:-}" ] || die "UBUNTU_SNAPSHOT is missing from $CONF"
  lock="$PROJECT/locks/convert-$LLAMA_TAG.txt"
  [ -s "$lock" ] || die "no Python lock file for llama.cpp $LLAMA_TAG: $lock"
  # The container build sees only this folder: the lock file, under the name Containerfile.convert expects.
  mkdir -p "$WORK/image/context"
  cp "$lock" "$WORK/image/context/requirements.lock"
  "${LOW[@]}" "${PODMAN[@]}" build --build-arg "LLAMA_COMMIT=$LLAMA_COMMIT" \
    --build-arg "UBUNTU_SNAPSHOT=$UBUNTU_SNAPSHOT" --iidfile "$WORK/image/id.new" \
    --tag "localhost/gguf-convert:$LLAMA_TAG" --file "$PROJECT/Containerfile.convert" "$WORK/image/context" 2>&1 \
    | tee "$WORK/image/build.log" || die "image build failed, see $WORK/image/build.log"
  "${PODMAN[@]}" run --rm --pull=never --network=none "$(cat "$WORK/image/id.new")" cat /environment.txt \
    > "$WORK/image/environment.txt" || die "could not read the build details"
  grep -qxF "llama.cpp commit: $LLAMA_COMMIT" "$WORK/image/environment.txt" || die "wrong llama.cpp commit"
  mv "$WORK/image/id.new" "$WORK/image/id.txt"
  echo "setup done"
}

convert() {
  local dir="$WORK/$1" worst=0 code name target hash options suffix
  [[ "$1" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || die "bad RUN name"
  [ -s "$WORK/image/id.txt" ] || die "run setup first"
  [ -e "$dir" ] && die "$dir already exists: choose a new RUN name"
  ( cd "$WORK" && sha256sum --check --quiet SHA256SUMS.original ) || die "the original files changed since setup"
  mkdir -p "$dir/used" || die "could not make $dir"
  cp "${BASH_SOURCE[0]}" "$CHECKER" "$CONF" "$WORK/image/environment.txt" "$dir/used/" || die "could not save what was used"
  suffix=""   # the first file keeps the plain report names, which add-result.py looks for
  while read -r name target hash options; do
    code=0
    [ -z "$suffix" ] || suffix="-${name%.gguf}"
    echo "$hash  $WORK/$target" | sha256sum --check --status || die "the publisher's file changed since setup: $target"
    echo "== Convert $name (no network, original mounted read-only)"
    # shellcheck disable=SC2086   # the options are separate words on purpose
    "${LOW[@]}" "${PODMAN[@]}" run --rm --pull=never --network=none \
      -v "$WORK/original:$ORIG_DIR:ro,Z" -v "$dir:/out:Z" "$(cat "$WORK/image/id.txt")" \
      /venv/bin/python /src/convert_hf_to_gguf.py "$ORIG_DIR" $options --outfile "/out/$name" < /dev/null \
      > "$dir/convert$suffix.log" 2>&1 || die "conversion failed, see $dir/convert$suffix.log"
    [ -s "$dir/$name" ] || die "conversion made no file, see $dir/convert$suffix.log"
    sha256sum "$dir/$name" "$WORK/$target" >> "$dir/SHA256SUMS" || die "could not hash the files"
    compare_logged "$dir/compare$suffix.txt" "$WORK/$target" "$dir/$name" || code=$?
    case "$code" in
      0) echo "RESULT: whole file matches" ;;
      3) echo "RESULT: every tensor matches; metadata or layout differs (listed above)" ;;
      1) echo "RESULT: at least one tensor differs" ;;
      *) echo "RESULT: error, no verdict"; code=2 ;;
    esac
    case "$worst$code" in   # keep the worst result: 2, then 1, then 3, then 0
      *2*) worst=2 ;; *1*) worst=1 ;; *3*) worst=3 ;;
    esac
    suffix="-next"
  done <<< "$CONVERSIONS"
  return "$worst"
}

same() {
  local name rest code result=0
  while read -r name rest; do
    code=0
    sha256sum "$WORK/$1/$name" "$WORK/$2/$name" || die "a converted file is missing"
    cmp --silent "$WORK/$1/$name" "$WORK/$2/$name" || code=$?
    case "$code" in
      0) echo "SAME" ;;
      1) echo "DIFFERENT, our own conversion is not repeatable yet"; result=1 ;;
      *) die "the two files could not be compared" ;;
    esac
  done <<< "$CONVERSIONS"
  return "$result"
}

[ $# -ge 2 ] || usage
[[ "$2" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || die "bad MODEL name"
CONF="$PROJECT/models/$2.conf"
[ -f "$CONF" ] || die "no settings file: $CONF"
# shellcheck source=/dev/null
. "$CONF"
WORK="$PROJECT/runs/$WORK_NAME"
# Older settings files name one file, which is always the full-precision one.
CONVERSIONS="${CONVERSIONS:-$OUT_NAME $TARGET $TARGET_SHA256 --outtype bf16}"

case "$1:$#" in
  setup:2)   setup ;;
  convert:3) convert "$3" ;;
  same:4)    same "$3" "$4" ;;
  *)         usage ;;
esac
