#!/bin/sh
# the nili compiler builds itself: stage1 (built by the c one) builds stage2, stage2 builds stage3.
# stage2 must print the same llvm ir for itself as stage1 does, and on linux all three must be the same
# program byte for byte once the symbol table, which names the temp file of the runtime, is stripped.
# usage: tests/bootstrap.sh build/nili-stage1 [-Ldir -lname...], the flags that link libLLVM
stage1=${1:-build/nili-stage1}
shift
strip=${STRIP:-strip}
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT

"$stage1" build src/main.nili -o "$tmp/stage2" "$@" || { echo "FAIL bootstrap: stage1 cannot build stage2"; exit 1; }
"$tmp/stage2" build src/main.nili -o "$tmp/stage3" "$@" || { echo "FAIL bootstrap: stage2 cannot build stage3"; exit 1; }

"$stage1" -l src/main.nili > "$tmp/want" 2>&1
for stage in stage2 stage3; do
    "$tmp/$stage" -l src/main.nili > "$tmp/got" 2>&1
    if ! cmp -s "$tmp/want" "$tmp/got"; then
        echo "FAIL bootstrap: $stage prints other llvm ir for the compiler than stage1"
        exit 1
    fi
done

if [ "$(uname -s)" = Linux ]; then
    "$strip" -o "$tmp/1" "$stage1" && "$strip" -o "$tmp/2" "$tmp/stage2" && "$strip" -o "$tmp/3" "$tmp/stage3" || exit 1
    if ! cmp -s "$tmp/1" "$tmp/2" || ! cmp -s "$tmp/2" "$tmp/3"; then
        echo "FAIL bootstrap: stage1, stage2 and stage3 are not the same program"
        exit 1
    fi
fi
echo "bootstrap tests passed"
