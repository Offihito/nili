#!/bin/sh
# tests/lex, parse, check and ir hold small files and one want.txt each, with what -t, -p, -c or -i says about
# every file and its exit code. usage: tests/golden.sh build/nili, and with --update after it writes the want.txt
# files again, read their diff before committing
nili=${1:-build/nili}
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
cp -r tests/check/lib "$tmp/lib"

for pair in lex:-t parse:-p check:-c ir:-i; do
    dir=tests/${pair%:*}
    for source in $(ls $dir/*.nili | LC_ALL=C sort); do
        echo "== $source"
        NO_COLOR=1 "$nili" ${pair#*:} "$source" 2>&1
        code=$?
        echo "exit $code"
        # what passes the checks must also get through to llvm
        if [ $dir = tests/check ] && [ $code = 0 ]; then
            cp "$source" "$tmp/one.nili"
            grep -q "func main(" "$source" || echo "func main() {}" >> "$tmp/one.nili"
            "$nili" -l "$tmp/one.nili" > "$tmp/ll" 2>&1 || echo "no llvm ir: $(head -n 1 "$tmp/ll")"
        fi
    done > "$tmp/got"
    if [ "$2" = --update ]; then
        cp "$tmp/got" "$dir/want.txt"
    elif ! cmp -s "$tmp/got" "$dir/want.txt"; then
        echo "FAIL $dir:"
        diff "$dir/want.txt" "$tmp/got" | head -20
        failed=1
    fi
done

[ $failed -eq 0 ] && echo "golden tests passed"
exit $failed
