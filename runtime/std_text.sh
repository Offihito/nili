#!/bin/sh
# prints std_source for runtime_text.nili: import std.name gets the text of std/name.nili from inside the compiler
echo 'pub func std_source(name: str) -> String {'
for f in "$@"; do
    printf '    if name == "%s" {\n        return String.from("' "$(basename "$f" .nili)"
    awk '{ gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); printf "%s\\n", $0 }' "$f"
    echo '");'
    echo '    }'
done
echo '    return String.new();'
echo '}'
