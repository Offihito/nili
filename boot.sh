#!/bin/sh
# the nili compiler is written in nili, so building it takes a nili that already runs. this fetches the released
# one named here into build/boot and checks its sha256.
# a newer release goes here once the compiler's own source wants something only that one can do
version=0.3.0
name=nili-v$version
case "$(uname -s)-$(uname -m)" in
    Linux-x86_64) base=$name-linux-x86_64; file=$base.tar.gz; sum=d1ecc3c91ed4a6e158a1d31e798cede6302000cb333c1c3166e76cbd6b52232f ;;
    Darwin-arm64) base=$name-macos-arm64; file=$base.tar.gz; sum=ff4362f88dddb5aae2355682218fc8bbf5c38b0bfdd2370e78850de4490969f4 ;;
    *_NT-*-x86_64) base=$name-windows-x86_64; file=$base.zip; sum=5996302820ed4483d3a9e61e743ae9311370c71cb86cbb443d292a783354d188 ;;
    *)
        echo "there is no nili $version release for this system to start from. build one from the v$version tag, which" >&2
        echo "still has a compiler in c, and pass it: make NILI=/path/to/nili" >&2
        exit 1 ;;
esac

dir=build/boot
mkdir -p $dir
curl -fsSL --retry 3 -o "$dir/$file" "https://github.com/nili-lang/nili/releases/download/v$version/$file" || {
    echo "cannot download $file. with a nili at hand: make NILI=/path/to/nili" >&2
    exit 1
}
if command -v sha256sum > /dev/null; then
    got=$(sha256sum < "$dir/$file")
else
    got=$(shasum -a 256 < "$dir/$file")
fi
if [ "${got%% *}" != "$sum" ]; then
    echo "$file is not the file that was released, its sha256 is ${got%% *}" >&2
    rm "$dir/$file"
    exit 1
fi
case $file in
    *.zip) unzip -qo "$dir/$file" -d $dir ;;
    *) tar xzf "$dir/$file" -C $dir ;;
esac
mv -f "$dir/$base"/nili* $dir/
