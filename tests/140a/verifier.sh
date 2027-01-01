#!/usr/bin/env bash
# Une copie 140 importée par parcours. Conserver la base intacte pour la vérification publique.
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
banc="$repo/tests/137b/banc"
base=$(realpath "${1:?Indiquer la copie 140 importée}")
sortie=$(realpath -m "${2:?Indiquer un dossier de sortie neuf}")
zips=$(realpath "${3:-$repo/correctifs}")
[[ -f "$base/project.godot" && -d "$base/.godot" && ! -e "$sortie" && "$sortie/" != "$base/"* ]]
[[ -f "$base/.temple_modules/140-cloudflare-22f41cf833de/journal.json" ]]
mkdir "$sortie"
export PROFILS="$sortie/profils" VERSION_BANC=140a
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

jeu Refus 140a/Refus refus -- "$zips"
jeu Avant 140a/Transition carnet -- avant
jeu Installation 137b/banc/Installation inst -- "$zips" 140a-Relais-32B.zip
grep -q 'INSTALLATION 1' "$sortie/Installation.log"
grep -q 'RELANCE 0 • Jeu à jour' "$sortie/Installation.log"
grep -q 'JOURNAL_OK 4 fichiers, 4 sauvegardes' "$sortie/Installation.log"
jeu Apres 140a/Transition carnet -- apres
for test in 137b/banc/Menu 137b/Profils 137b/Reprise 139/Original 140/Atelier 140/Ecran; do
  jeu "${test##*/}" "$test" "${test##*/}"
done
echo "FIN_OK"
