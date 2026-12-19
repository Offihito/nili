#!/bin/sh
# prints a nili function that gives the text of the files by name, so the compiler carries them inside it
name=$1
shift
echo "pub func $name(name: str) -> String {"
for f in "$@"; do
    printf '    if name == "%s" {\n        return String.from("' "$(basename "$f" .nili)"
    awk '{ gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); printf "%s\\n", $0 }' "$f"
    echo '");'
    echo '    }'
done
echo '    return String.new();'
echo '}'
