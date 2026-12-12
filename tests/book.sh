#!/bin/sh
# every ```nili block in docs/book is a whole program and has to build. when an ```output block comes right
# after it, the program runs and what it prints, stderr included, has to match. plain ``` blocks are not checked

nili=$(cd "$(dirname "${1:-build/nili}")" && pwd)/$(basename "${1:-build/nili}")
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0

for page in docs/book/*.md; do
    name=$(basename "$page" .md)
    # each block goes to $tmp/<page>_<n>/main.nili, and its output to expected next to it
    awk -v dir="$tmp/$name" '
        state == "" && $0 == "```nili" { n++; d = dir "_" n; system("mkdir -p " d); file = d "/main.nili"; state = "code"; next }
        state == "code" && $0 == "```" { close(file); state = "after"; next }
        state == "code" { print > file; next }
        state == "after" && $0 == "" { next }
        state == "after" && $0 == "```output" { file = d "/expected"; printf "" > file; state = "out"; next }
        state == "after" { state = "" }
        state == "out" && $0 == "```" { close(file); state = ""; next }
        state == "out" { print > file; next }
    ' "$page"
done

for d in "$tmp"/*/; do
    block=$(basename "$d")
    # built from inside its directory, so panics say main.nili like the book does
    if ! (cd "$d" && "$nili" build main.nili -o prog > build.err 2>&1); then
        echo "FAIL book $block: build failed"
        cat "$d/build.err"
        failed=1
        continue
    fi
    if [ -f "$d/expected" ]; then
        (cd "$d" && ./prog < /dev/null > actual 2>&1)
        if ! cmp -s "$d/expected" "$d/actual"; then
            echo "FAIL book $block:"
            diff "$d/expected" "$d/actual"
            failed=1
        fi
    fi
done

[ "$failed" = 0 ] && echo "book tests passed"
exit "$failed"
