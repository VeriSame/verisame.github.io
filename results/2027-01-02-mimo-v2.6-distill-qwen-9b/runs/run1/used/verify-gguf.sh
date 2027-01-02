#!/usr/bin/env bash
# Rebuild a published GGUF file from its stated inputs, and compare the two.
#
#   verify-gguf.sh setup   MODEL               download files, build llama.cpp, read the recipes
#   verify-gguf.sh rebuild MODEL RUN METHOD    rebuild and compare; METHOD is "recipe" or "plain"
#   verify-gguf.sh test    MODEL RUN           change one bit in our file; the checker must notice
#   verify-gguf.sh same    MODEL RUN1 RUN2     check that two of our own runs gave the same files
#
# MODEL is a settings file in models/, without ".conf". RUN is a new name you choose, such as run1.
#   recipe = use the compression types read from the published file
#   plain  = use only llama.cpp's standard settings
#
# Exit codes of "rebuild" (the worst result of all its files):
#   0 whole file matches   3 only tensors match   1 a tensor differs   2 error, no verdict
set -euo pipefail
# Only a finished comparison may exit with 1 or 3. Any other failure, also a missing setting, is an error (2).
VERDICT=""
trap 'code=$?; [ -n "$VERDICT" ] || [ "$code" -eq 0 ] || [ "$code" -eq 2 ] \
  || { echo "ERROR: unexpected failure (exit $code), no verdict" >&2; exit 2; }' EXIT

PROJECT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECKER="$PROJECT/tools/ggufcheck.py"
# Podman gets its own private storage here, separate from the images and containers of any other work.
RUNTIME="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/verisame"
PODMAN=(podman --cgroup-manager=cgroupfs --root "$PROJECT/.podman/storage"
        --runroot "$RUNTIME/run" --tmpdir "$RUNTIME/tmp")
LOW=(nice -n 19 ionice -c 3)   # low priority, so that other programs stay responsive

die() { echo "ERROR: $*" >&2; exit 2; }
usage() { sed -n '2,14s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"; exit 2; }

check_hashes() { ( cd "$WORK" && sha256sum --check --quiet SHA256SUMS ); }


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

save_build_evidence() {
  local image="$1" destination="$2" item
  mkdir -p "$destination"
  for item in Containerfile llama-quant.cpp environment.txt SHA256SUMS; do
    "${PODMAN[@]}" run --rm --pull=never --network=none --read-only \
      --cap-drop=all --security-opt=no-new-privileges "$image" \
      cat "/build-evidence/$item" > "$destination/$item" \
      || die "could not export image build evidence; run setup again"
  done
  ( cd "$destination" && sha256sum --check --strict --status SHA256SUMS ) \
    || die "image build evidence hash mismatch"
}

setup() {
  local hash path q fma
  mkdir -p "$WORK"/{inputs,published,recipes,image}
  rm -f "$WORK/image/id.txt"   # no rebuild can start until this setup has finished
  printf '%s\n' "$SHA256SUMS" > "$WORK/SHA256SUMS"

  echo "== 1/3 Download and check the files"
  while read -r hash path; do
    if [ -e "$WORK/$path" ] && echo "$hash  $WORK/$path" | sha256sum --check --status; then
      echo "$path: already here"; continue
    fi
    curl --fail --location --proto '=https' --continue-at - --output "$WORK/$path" \
      "https://huggingface.co/$REPO/resolve/$REVISION/${path##*/}" || die "download failed: $path"
  done < "$WORK/SHA256SUMS"
  check_hashes || die "wrong hash: delete the file named above and run setup again"
  echo "all hashes OK"

  echo "== 2/3 Build llama.cpp $LLAMA_TAG in a container"
  local build_file="$PROJECT/Containerfile" context="$WORK/image/context"
  mkdir -p "$context"
  if [ "${LLAMA_TAG}" = b11845 ] || [ -n "${QUANT_SOURCE_TAG:-}" ]; then
    build_file="$PROJECT/Containerfile.nemotron"
    cp "$PROJECT/verification-targets/lesson-06/bartowski.cpp" "$context/bartowski.cpp"
  fi
  # Build with the same staged instruction bytes that COPY preserves in the image.
  cp "$build_file" "$context/Containerfile"
  [ -n "${UBUNTU_SNAPSHOT:-}" ] || die "UBUNTU_SNAPSHOT is missing from $CONF"
  "${LOW[@]}" "${PODMAN[@]}" build --build-arg "LLAMA_COMMIT=$LLAMA_COMMIT" \
    --build-arg "UBUNTU_SNAPSHOT=$UBUNTU_SNAPSHOT" --iidfile "$WORK/image/id.new" \
    --tag "localhost/gguf-rebuild:$LLAMA_TAG" --file "$context/Containerfile" "$context" 2>&1 \
    | tee "$WORK/image/build.log" || die "image build failed, see $WORK/image/build.log"
  "${PODMAN[@]}" run --rm --pull=never --network=none "$(cat "$WORK/image/id.new")" cat /environment.txt \
    > "$WORK/image/environment.txt" || die "could not read the build details"
  grep -qxF "llama.cpp commit: $LLAMA_COMMIT" "$WORK/image/environment.txt" || die "wrong llama.cpp commit"
  fma="$(sed -n 's/^fused multiply-add instructions: //p' "$WORK/image/environment.txt")"
  [ "$fma" = 0 ] || die "fused multiply-add instructions: '$fma', expected 0. Other PCs may round differently"

  echo "== 3/3 Read the recipes from the published files"
  for q in $QUANTS; do
    if [ -n "${RECIPE_PATH:-}" ]; then
      [ "$QUANTS" = "$q" ] || die "RECIPE_PATH requires exactly one quantization"
      curl --fail --location --proto '=https' \
        --output "$WORK/recipes/$q.txt.part" \
        "https://huggingface.co/$REPO/resolve/$REVISION/$RECIPE_PATH" \
        || die "recipe download failed"
      [ -n "${RECIPE_SHA256:-}" ] || die "RECIPE_SHA256 is missing"
      printf '%s  %s\n' "$RECIPE_SHA256" "$WORK/recipes/$q.txt.part" \
        | sha256sum --check --status || die "recipe hash mismatch"
      mv "$WORK/recipes/$q.txt.part" "$WORK/recipes/$q.txt"
    else
      python3 "$CHECKER" recipe "$WORK/published/$NAME-$q.gguf" \
        "$WORK/recipes/$q.txt" || die "no recipe for $q"
    fi
  done
  mv "$WORK/image/id.new" "$WORK/image/id.txt"
  echo "SETUP DONE"
}

rebuild() {
  local run="$1" method="$2" dir="$WORK/$1" worst=0 image built q file log code args line input imatrix mounts
  [[ "$run" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "RUN may only have small letters, numbers and dashes"
  [[ "$method" == recipe || "$method" == plain ]] || die "METHOD must be recipe or plain"
  [ -s "$WORK/image/id.txt" ] || die "run setup first"
  check_hashes || die "a downloaded file has changed"
  # Ask the container itself which llama.cpp it holds. The settings file may have changed since setup.
  image="$(cat "$WORK/image/id.txt")"
  built="$("${PODMAN[@]}" run --rm --pull=never --network=none --read-only --cap-drop=all \
    --security-opt=no-new-privileges "$image" cat /build-evidence/environment.txt)" \
    || die "could not read the container's build details; run setup again"
  grep -qxF "llama.cpp commit: $LLAMA_COMMIT" <<< "$built" \
    || die "the container was not built with llama.cpp commit $LLAMA_COMMIT, which $CONF names; run setup again"
  mkdir "$dir" 2>/dev/null || die "$run already exists. Old results are never overwritten: choose a new name"

  # Keep exactly what was used, so that this run can be repeated later.
  mkdir "$dir/used"
  cp "${BASH_SOURCE[0]}" "$CHECKER" "$CONF" "$dir/used/"
  save_build_evidence "$image" "$dir/used/image-build"
  { echo "method: $method"; echo "image: $image"; date --utc '+started: %F %T UTC'
    grep -m1 'model name' /proc/cpuinfo; grep -m1 '^flags' /proc/cpuinfo; } > "$dir/used/run.txt"

  # Optional settings, for publishers who name their files differently or used no calibration file.
  input="${INPUT_FILE:-$NAME-bf16.gguf}"
  mounts=(--volume "$WORK/inputs:$MODEL_DIR:ro")
  if [ -n "${NO_IMATRIX:-}" ]; then
    imatrix=()
  elif [ -n "${IMATRIX_PATH:-}" ]; then   # the exact path recorded in the published file, even a relative one
    imatrix=(--imatrix "$IMATRIX_PATH")
    mounts+=(--volume "$WORK/inputs/$IMATRIX_FILE:/work/$IMATRIX_PATH:ro" --workdir /work)
  else
    imatrix=(--imatrix "$MODEL_DIR/$NAME-imatrix.gguf")
  fi

  for q in $QUANTS; do
    file="$NAME-$q.gguf"; log="$dir/$q-rebuild.log"; code=0; args=()
    if [ "$method" = recipe ]; then
      cp "$WORK/recipes/$q.txt" "$dir/used/recipe-$q.txt"
      while read -r line; do args+=(--tensor-type "$line"); done < "$WORK/recipes/$q.txt"
      [ "${#args[@]}" -gt 0 ] || die "the recipe for $q is empty"
    fi
    echo "== $run $q: rebuilding ($method)"
    # No network. The container sees the inputs, but never the published files.
    "${LOW[@]}" "${PODMAN[@]}" run --rm --pull=never --network=none --read-only --cap-drop=all \
      --security-opt=no-new-privileges --tmpfs /tmp \
      "${mounts[@]}" --volume "$dir:/out" "$image" \
      /src/build/bin/llama-quantize "${imatrix[@]}" "${args[@]}" \
      "$MODEL_DIR/$input" "/out/$file" "$q" > "$log" 2>&1 || code=$?
    if [ "$code" -ne 0 ] || [ ! -s "$dir/$file" ]; then
      [ ! -e "$dir/$file" ] || mv "$dir/$file" "$dir/$file.failed"
      echo "$run $q: REBUILD FAILED (exit $code), see $log"; worst=2; continue
    fi
    compare_logged "$dir/$q-compare.txt" "$WORK/published/$file" "$dir/$file" || code=$?
    [[ "$code" =~ ^[0123]$ ]] || code=2   # the checker was stopped or crashed: an error, not a verdict
    case "$worst$code" in   # keep the worst result: 2, then 1, then 3, then 0
      *2*) worst=2 ;; *1*) worst=1 ;; *3*) worst=3 ;;
    esac
  done
  VERDICT=1
  return "$worst"
}

tamper_test() {
  local dir="$WORK/$1" q ours copy code
  for q in $QUANTS; do
    ours="$dir/$NAME-$q.gguf"; copy="$dir/$NAME-$q.tampered.gguf"; code=0
    [ -s "$ours" ] || die "$1 has no rebuilt $q file"
    python3 "$CHECKER" tamper "$ours" "$copy" || die "could not create tampered copy for $q"
    compare_logged "$dir/$q-tamper-test.txt" "$ours" "$copy" || code=$?
    rm -f "$copy"
    [ "$code" -eq 1 ] || die "TEST FAILED for $q (exit $code): do not trust the checker"
    echo "$q: TEST PASSED, the change was noticed"
  done
}

same() {
  local q bad=0 code
  for q in $QUANTS; do
    sha256sum "$WORK/$1/$NAME-$q.gguf" "$WORK/$2/$NAME-$q.gguf" || die "a rebuilt $q file is missing"
    code=0
    cmp --silent "$WORK/$1/$NAME-$q.gguf" "$WORK/$2/$NAME-$q.gguf" || code=$?
    case "$code" in
      0) echo "$q: SAME" ;;
      1) echo "$q: DIFFERENT, our own process is not repeatable yet"; bad=1 ;;
      *) die "the two files could not be compared" ;;
    esac
  done
  VERDICT=1
  return "$bad"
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
  rebuild:4) rebuild "$3" "$4" ;;
  test:3)    tamper_test "$3" ;;
  same:4)    same "$3" "$4" ;;
  *)         usage ;;
esac
