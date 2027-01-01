#!/bin/bash
set -eu
cd /workspace/scratch
repo=/workspace/Ovni-updates
base="$1"
prefix="$2"
cp -a --reflink=auto "$base" "$prefix"
cd "$prefix"
case "$base" in *441) export PATH=/workspace/scratch/godot441:$PATH;; *) export PATH=/usr/local/bin:$PATH;; esac
jeu() {
  local lib="$1" test="$2" profil="$3"
  shift 3
  local fich="../$prefix-$lib.log"
  PROFILE="$prefix-$profil" bash ../godot-test --quit-after 1500 -s "$test.gd" "$@" > "$fich" 2>&1 || { tail -12 "$fich"; return 1; }
  if grep -qE 'ERROR:|^ERROR|SCRIPT ERROR|Assertion failed' "$fich"; then head -14 "$fich"; return 1; fi
  grep -E '^INSTALLATION|^RELANCE|^[A-Z_É]+_OK' "$fich" |cut -c1-90 || { tail -12 "$fich"; return 1; }
}
jeu Installation Installation inst -- "$repo/correctifs" 137b-Programme-Termux.zip
grep -q 'INSTALLATION 1' "../$prefix-Installation.log"; grep -q 'RELANCE 0 • Jeu à jour' "../$prefix-Installation.log"
sed -i 's@CHRONOS   /   137a"@CHRONOS   /   137b"@' Menu.gd Pause.gd Inventions.gd
jeu Menu Menu Menu
jeu Profils "$repo/tests/137b/Profils" Profils
jeu Combat "$repo/tests/137b/Combat" Combat
jeu Pause Pause Pause
jeu Reprise Pause Pause -- reprise
for test in Inventions Attente Relais Interruptions Consignes Mission Terrain Scores; do
  if [ -f "$test.gd" ]; then jeu "$test" "$test" "$test"; fi
done
echo "$prefix FIN_OK"
