#!/bin/bash
set -eu
cd "${RUNE_UPDATE_DIR:?}"
game=RuneBelow.love
backup=RuneBelow.previous.love
if [ "${1:-}" = restore ]; then
    test -s "$backup"
    cp "$backup" "$game.restore"
    mv -f "$game.restore" "$game"
    exit 0
fi
case "${1:-}" in
 main|combat-shield-boar) branch="$1";;
 *) exit 2;;
esac
tmp=$(mktemp -d "$PWD/.update.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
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
if [ -f "$game" ]; then
    cp "$game" "$tmp/backup"
    mv -f "$tmp/backup" "$backup"
fi
mv -f "$tmp/game.love" "$game"
printf '%s\n' "$branch" > version.txt
