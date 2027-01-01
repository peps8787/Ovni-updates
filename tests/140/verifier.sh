#!/usr/bin/env bash
# Lancer avec une copie importée 139, un chemin de sortie neuf et Godot dans le PATH.
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
banc="$repo/tests/137b/banc"
export VERSION_BANC=140
base=$(realpath "${1:?Indiquer la copie 139 importée}")
sortie=$(realpath -m "${2:?Indiquer un dossier de sortie neuf}")
[[ -f "$base/project.godot" && -d "$base/.godot" && ! -e "$sortie" && "$sortie/" != "$base/"* ]]
mkdir "$sortie"
export PROFILS="$sortie/profils"
cp -a --reflink=auto "$base" "$sortie/jeu"
cd "$sortie/jeu"

jeu() {
  local lib="$1" test="$2" profil="$3"
  shift 3
  local fich="$sortie/$lib.log"
  PROFILE="$profil" bash "$banc/godot-test" --quit-after 1500 -s "$repo/tests/$test.gd" "$@" > "$fich" 2>&1 || { tail -12 "$fich"; return 1; }
  if grep -qE 'ERROR:|Assertion failed' "$fich"; then head -14 "$fich"; return 1; fi
  grep -E '^INSTALLATION|^RELANCE|^[A-Z_É]+_OK' "$fich" | cut -c1-180 || { tail -12 "$fich"; return 1; }
}
jeu Installation 137b/banc/Installation inst -- "${3:-$repo/correctifs}" 140-Cloudflare-32B.zip
grep -q 'INSTALLATION 1' "$sortie/Installation.log"
grep -q 'RELANCE 0 • Jeu à jour' "$sortie/Installation.log"
grep -q 'JOURNAL_OK 8 fichiers, 5 sauvegardes' "$sortie/Installation.log"
jeu Menu 137b/banc/Menu Menu
jeu Profils 137b/Profils Profils
jeu Serie 137b/Reprise Serie
jeu Combat 137b/Combat Combat
jeu Libre 138/Libre Libre
jeu Pause 137b/banc/Pause Pause
jeu Reprise 137b/banc/Pause Pause -- reprise
for test in 137b/banc/Inventions 136c/Attente 136b/Relais 137a/Interruptions 137/Consignes 136/Mission 136b/Terrain 136c/Scores; do
  jeu "${test##*/}" "$test" "${test##*/}"
done
jeu Original 139/Original Original
jeu Atelier 140/Atelier Atelier
jeu Ecran 140/Ecran Ecran
jeu Abri 140/Abri Abri -- Test188
jeu AbriBis 140/Abri AbriBis -- Test188Bis
echo "FIN_OK"
