#!/bin/bash
set -eu
cd "${RUNE_UPDATE_DIR:?}"
game=RuneBelow.love
backup=RuneBelow.previous.love
version=version.txt
previous_version=version.previous.txt
case "${1:-}" in
 main|experimental) branch="$1";;
 restore) test -s "$backup";;
 *) exit 2;;
esac
tmp=$(mktemp -d "$PWD/.update.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
if [ "${1:-}" = restore ]; then
    cp "$backup" "$tmp/game.love"
    if [ -s "$previous_version" ]; then
        cp "$previous_version" "$tmp/version.txt"
    else
        printf '%s\n' Unknown > "$tmp/version.txt"
    fi
    mv -f "$tmp/game.love" "$game"
    mv -f "$tmp/version.txt" "$version"
    exit 0
fi
url="https://codeload.github.com/vctrac/Rune-Below/zip/refs/heads/$branch"
if command -v curl >/dev/null; then
    curl -fL --connect-timeout 15 --max-time 120 "$url" -o "$tmp/source.zip"
else
    wget -T 30 -O "$tmp/source.zip" "$url"
fi
python3 - "$tmp" <<'PY'
import sys, zipfile, pathlib
p = pathlib.Path(sys.argv[1])
with zipfile.ZipFile(p/'source.zip') as src:
    assert src.testzip() is None
    files = {n.split('/')[1]: n for n in src.namelist()
             if len(n.split('/')) == 2 and n.endswith('.lua')}
    assert {'main.lua','conf.lua','art.lua','floors.lua','controls.lua','dungeon.lua','sword.lua','room_geometry.lua'} <= files.keys()
    with zipfile.ZipFile(p/'game.love','w',zipfile.ZIP_DEFLATED) as out:
        for name, member in files.items():
            out.writestr(name, src.read(member))
with zipfile.ZipFile(p/'game.love') as out:
    assert out.testzip() is None
PY
printf '%s\n' "$branch" > "$tmp/version.txt"
if [ -f "$game" ]; then
    cp "$game" "$tmp/backup"
    if [ -s "$version" ]; then
        cp "$version" "$tmp/previous-version"
    else
        printf '%s\n' Unknown > "$tmp/previous-version"
    fi
    mv -f "$tmp/backup" "$backup"
    mv -f "$tmp/previous-version" "$previous_version"
fi
mv -f "$tmp/game.love" "$game"
mv -f "$tmp/version.txt" "$version"
