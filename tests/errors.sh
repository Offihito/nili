#!/bin/sh
# checks every tests/errors/*.nili with -c and compares what it says and its exit code with the .out file.
# for messages only the nili compiler has, so stage1.sh cannot hold them against the c seed
nili=${1:-build/nili}
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0

for source in tests/errors/*.nili; do
    NO_COLOR=1 "$nili" -c "$source" > "$tmp/actual" 2>&1
    echo "exit $?" >> "$tmp/actual"
    if ! cmp -s "$tmp/actual" "${source%.nili}.out"; then
        echo "FAIL $source:"
        diff "${source%.nili}.out" "$tmp/actual"
        failed=1
    fi
done

[ $failed -eq 0 ] && echo "error tests passed"
exit $failed
