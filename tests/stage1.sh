#!/bin/sh
# the c seed must dump, check, lower and emit llvm ir for every .nili file exactly like the nili compiler it
# builds, exit code included, so the seed can still build the next nili
c=${1:-build/nili-boot}
nili=${2:-build/nili}
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0

for source in $(find tests examples src runtime -name '*.nili' | sort); do
    # a feature the seed does not have, only nili has to get it right
    head -n 1 "$source" | grep -q '^// nili only' && continue
    for mode in -t -p -c -i -l; do
        "$c" $mode "$source" > "$tmp/want" 2>&1
        echo "exit $?" >> "$tmp/want"
        "$nili" $mode "$source" > "$tmp/got" 2>&1
        echo "exit $?" >> "$tmp/got"
        if ! cmp -s "$tmp/want" "$tmp/got"; then
            echo "FAIL $mode $source:"
            diff "$tmp/want" "$tmp/got" | head -10
            failed=1
        fi
    done
done

[ $failed -eq 0 ] && echo "stage1 tests passed"
exit $failed
