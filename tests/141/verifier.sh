#!/usr/bin/env bash
# Ne travailler que sur une copie de la 140d déjà importée.
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
base=$(realpath "${1:?Indiquer la copie 140d}")
sortie=$(realpath -m "${2:?Indiquer un dossier de sortie neuf}")
zips=$(realpath "${3:-$repo/correctifs}")
[[ -f "$base/project.godot" && -d "$base/.godot" && ! -e "$sortie" && "$sortie/" != "$base/"* ]]
[[ -f "$base/.temple_modules/140d-gestes-32d0586abe05/journal.json" ]]
mkdir "$sortie"
export PROFILS="$sortie/profils"
cp -a --reflink=auto "$base" "$sortie/jeu"
cd "$sortie/jeu"
jeu() {
  local lib="$1" test="$2" profil="$3"
  shift 3
  local fich="$sortie/$lib.log"
  PROFILE="$profil" bash "$repo/tests/137b/banc/godot-test" --quit-after 600 -s "$repo/tests/$test.gd" "$@" > "$fich" 2>&1 || { tail -18 "$fich"; return 1; }
  if grep -qE 'ERROR:|Assertion failed|leaked' "$fich"; then head -24 "$fich"; return 1; fi
  grep -E '^INSTALLATION|^RELANCE|^[A-Z_É]+_OK' "$fich" || { tail -12 "$fich"; return 1; }
}
integrite() {
  find ovni -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum > "$sortie/$1.sha"
}
integrite avant
sha256sum ovni/{Diagnostic47,Atelier109,Depart}.gd
jeu Refus 141/Refus refus -- "$zips"
jeu Avant 141/Carnet carnet -- avant
jeu MenuAvant 141/Menu carnet -- 140d
jeu Installation 137b/banc/Installation inst -- "$zips" 141-Cartes-3D.zip
grep -q 'INSTALLATION 1' "$sortie/Installation.log"
grep -q 'RELANCE 0 • Jeu à jour' "$sortie/Installation.log"
grep -q 'JOURNAL_OK 8 fichiers, 8 sauvegardes' "$sortie/Installation.log"
python3 -B "$repo/tests/140d/echantillon.py" > "$sortie/exemple.json"
jeu Apres 141/Carnet carnet -- apres "$sortie/exemple.json"
jeu MenuApres 141/Menu carnet -- 141
jeu Ecran 140/Ecran ecran
python3 -B "$repo/tests/141/gestes.py" "$PWD"
flock "${TMPDIR:-/tmp}/essai141.lock" python3 -B "$repo/tests/141/cartes.py" "$PWD"
integrite apres
cmp "$sortie/avant.sha" "$sortie/apres.sha"
echo "OVNI_OK • $(wc -l < "$sortie/apres.sha") fichiers intacts"
