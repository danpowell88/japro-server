#!/bin/sh
# Link the retail assets and the jaPRO files into a base path in /tmp, keep configs in /ja, run the dedicated server.
set -eu
BASE=/tmp/japro-base
MOD=japro
mkdir -p "$BASE/base" "$BASE/$MOD" "/ja/$MOD"
for f in /gamedata/base/* /gamedata/Base/*; do
  [ -f "$f" ] || continue
  case "$(basename "$f" | tr 'A-Z' 'a-z')" in *.pk3) ln -sf "$f" "$BASE/base/$(basename "$f")" ;; esac
done
ls "$BASE"/base/*.pk3 >/dev/null 2>&1 || { echo "No .pk3 files under /gamedata/base (mount your Jedi Academy GameData/base folder there)." >&2; exit 1; }
BIN=$(find /opt/japro -name 'taystjkded*' -type f | head -1)
cp -f "$BIN" "$BASE/japroded"
# game module and any mod pk3s from the build's mod folder
for f in $(find /opt/japro -path '*/taystjk/*' -type f); do cp -f "$f" "$BASE/$MOD/"; done
find /opt/japro -name 'jampgame*.so' -exec cp -f {} "$BASE/$MOD/" \;
[ -e "/ja/$MOD/server.cfg" ] || cp /opt/server.cfg "/ja/$MOD/server.cfg"
cd "$BASE"
exec ./japroded +set fs_basepath "$BASE" +set fs_homepath /ja +set fs_game "$MOD" +set dedicated 2 +set net_port "$PORT" \
  +set sv_hostname "$HOSTNAME" +set sv_maxclients "$MAXCLIENTS" +exec server.cfg ${EXTRA_ARGS}
