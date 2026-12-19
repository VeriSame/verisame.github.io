#!/usr/bin/env bash
# Rebuild a publisher's full-precision GGUF from the original model, and compare the two.
#
#   verify-lineage.sh setup   MODEL       download the original model, build llama.cpp's converter
#   verify-lineage.sh convert MODEL RUN   convert the original to GGUF and compare with the publisher's file
#   verify-lineage.sh same    MODEL RUN1 RUN2   check that two of our own runs gave the same file
#
# MODEL is a settings file in models/, without ".conf". RUN is a new name you choose, such as run1.
#
# Exit codes of "convert": 0 whole file matches   3 only tensors match   1 a tensor differs   2 error
set -euo pipefail

PROJECT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECKER="$PROJECT/tools/ggufcheck.py"
RUNTIME="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/verisame"
PODMAN=(podman --cgroup-manager=cgroupfs --root "$PROJECT/.podman/storage"
        --runroot "$RUNTIME/run" --tmpdir "$RUNTIME/tmp")
LOW=(nice -n 19 ionice -c 3)

die() { echo "ERROR: $*" >&2; exit 2; }
usage() { sed -n '2,10s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"; exit 2; }

setup() {
  local hash path f
  mkdir -p "$WORK"/{original,image}
  rm -f "$WORK/image/id.txt"

  echo "== 1/3 Download the original model $ORIG_REPO at revision $ORIG_REVISION"
  for f in $ORIG_FILES; do
    [ -s "$WORK/original/$f" ] && { echo "$f: already here"; continue; }
    curl --fail --location --proto '=https' --continue-at - --output "$WORK/original/$f" \
      "https://huggingface.co/$ORIG_REPO/resolve/$ORIG_REVISION/$f" || die "download failed: $f"
  done

  echo "== 2/3 Check the files"
  printf '%s\n' "$ORIG_SHA256SUMS" > "$WORK/SHA256SUMS.published"
  ( cd "$WORK" && sha256sum --check SHA256SUMS.published ) || die "wrong hash: delete the file named above and run setup again"
  ( cd "$WORK" && sha256sum original/* ) > "$WORK/SHA256SUMS.original"
  echo "TARGET $TARGET_SHA256" ; echo "$TARGET_SHA256  $WORK/$TARGET" | sha256sum --check \
    || die "the publisher's file is missing or wrong: $TARGET (run verify-gguf.sh setup for that model first)"

  echo "== 3/3 Build llama.cpp $LLAMA_TAG's converter in a container"
  mkdir -p "$WORK/image/empty"
  "${LOW[@]}" "${PODMAN[@]}" build --build-arg "LLAMA_COMMIT=$LLAMA_COMMIT" --iidfile "$WORK/image/id.new" \
    --tag "localhost/gguf-convert:$LLAMA_TAG" --file "$PROJECT/Containerfile.convert" "$WORK/image/empty" 2>&1 \
    | tee "$WORK/image/build.log" || die "image build failed, see $WORK/image/build.log"
  "${PODMAN[@]}" run --rm --pull=never --network=none "$(cat "$WORK/image/id.new")" cat /environment.txt \
    > "$WORK/image/environment.txt" || die "could not read the build details"
  grep -qxF "llama.cpp commit: $LLAMA_COMMIT" "$WORK/image/environment.txt" || die "wrong llama.cpp commit"
  mv "$WORK/image/id.new" "$WORK/image/id.txt"
  echo "setup done"
}

convert() {
  local dir="$WORK/$1" code=0
  [[ "$1" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || die "bad RUN name"
  [ -s "$WORK/image/id.txt" ] || die "run setup first"
  [ -e "$dir" ] && die "$dir already exists: choose a new RUN name"
  ( cd "$WORK" && sha256sum --check --quiet SHA256SUMS.original ) || die "the original files changed since setup"
  mkdir -p "$dir"
  echo "== Convert (no network, original mounted read-only)"
  "${LOW[@]}" "${PODMAN[@]}" run --rm --pull=never --network=none \
    -v "$WORK/original:$ORIG_DIR:ro,Z" -v "$dir:/out:Z" "$(cat "$WORK/image/id.txt")" \
    /venv/bin/python /src/convert_hf_to_gguf.py "$ORIG_DIR" --outtype bf16 --outfile "/out/$OUT_NAME" 2>&1 \
    | tee "$dir/convert.log" || die "conversion failed, see $dir/convert.log"
  [ -s "$dir/$OUT_NAME" ] || die "conversion made no file, see $dir/convert.log"
  sha256sum "$dir/$OUT_NAME" "$WORK/$TARGET" | tee "$dir/SHA256SUMS"
  echo "== Compare with the publisher's file"
  python3 "$CHECKER" compare "$WORK/$TARGET" "$dir/$OUT_NAME" 2>&1 | tee "$dir/compare.txt" || code=$?
  case "$code" in
    0) echo "RESULT: whole file matches" ;;
    3) echo "RESULT: every tensor matches; metadata or layout differs (listed above)" ;;
    1) echo "RESULT: at least one tensor differs" ;;
    *) echo "RESULT: error, no verdict" ;;
  esac
  return "$code"
}

same() {
  sha256sum "$WORK/$1/$OUT_NAME" "$WORK/$2/$OUT_NAME" || die "a converted file is missing"
  if cmp --silent "$WORK/$1/$OUT_NAME" "$WORK/$2/$OUT_NAME"; then echo "SAME"
  else echo "DIFFERENT, our own conversion is not repeatable yet"; return 1; fi
}

[ $# -ge 2 ] || usage
[[ "$2" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || die "bad MODEL name"
CONF="$PROJECT/models/$2.conf"
[ -f "$CONF" ] || die "no settings file: $CONF"
# shellcheck source=/dev/null
. "$CONF"
WORK="$PROJECT/runs/$WORK_NAME"

case "$1:$#" in
  setup:2)   setup ;;
  convert:3) convert "$3" ;;
  same:4)    same "$3" "$4" ;;
  *)         usage ;;
esac
