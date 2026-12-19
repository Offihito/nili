#!/bin/sh
# the nili compiler builds itself: build/nili, itself built by this source, builds stage2, stage2 builds stage3.
# each must print the same llvm ir for the compiler, and on linux all three must be the same
# program byte for byte once the symbol table, which names the temp file of the runtime, is stripped.
# usage: tests/bootstrap.sh build/nili [-Ldir -lname...], the flags that link libLLVM
first=${1:-build/nili}
shift
strip=${STRIP:-strip}
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT

"$first" build src/main.nili -o "$tmp/stage2" "$@" || { echo "FAIL bootstrap: build/nili cannot build stage2"; exit 1; }
"$tmp/stage2" build src/main.nili -o "$tmp/stage3" "$@" || { echo "FAIL bootstrap: stage2 cannot build stage3"; exit 1; }

"$first" -l src/main.nili > "$tmp/want" 2>&1
for stage in stage2 stage3; do
    "$tmp/$stage" -l src/main.nili > "$tmp/got" 2>&1
    if ! cmp -s "$tmp/want" "$tmp/got"; then
        echo "FAIL bootstrap: $stage prints other llvm ir for the compiler than build/nili"
        exit 1
    fi
done

if [ "$(uname -s)" = Linux ]; then
    "$strip" -o "$tmp/1" "$first" && "$strip" -o "$tmp/2" "$tmp/stage2" && "$strip" -o "$tmp/3" "$tmp/stage3" || exit 1
    if ! cmp -s "$tmp/1" "$tmp/2" || ! cmp -s "$tmp/2" "$tmp/3"; then
        echo "FAIL bootstrap: build/nili, stage2 and stage3 are not the same program"
        exit 1
    fi
fi
echo "bootstrap tests passed"
