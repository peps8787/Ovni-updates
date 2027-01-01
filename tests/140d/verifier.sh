#!/usr/bin/env bash
# Ne travailler que sur une copie de la 140c déjà importée.
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
base=$(realpath "${1:?Indiquer la copie 140c}")
sortie=$(realpath -m "${2:?Indiquer un dossier de sortie neuf}")
zips=$(realpath "${3:-$repo/correctifs}")
[[ -f "$base/project.godot" && -d "$base/.godot" && ! -e "$sortie" && "$sortie/" != "$base/"* ]]
[[ -f "$base/.temple_modules/140c-chat-c396f5221f49/journal.json" ]]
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
jeu Refus 140d/Refus refus -- "$zips"
jeu Avant 140d/Carnet carnet -- avant
jeu MenuAvant 140d/Menu carnet -- 140c
jeu Installation 137b/banc/Installation inst -- "$zips" 140d-Gestes-32B.zip
grep -q 'INSTALLATION 1' "$sortie/Installation.log"
grep -q 'RELANCE 0 • Jeu à jour' "$sortie/Installation.log"
grep -q 'JOURNAL_OK 5 fichiers, 5 sauvegardes' "$sortie/Installation.log"
python3 -B "$repo/tests/140d/echantillon.py" > "$sortie/exemple.json"
jeu Apres 140d/Carnet carnet -- apres "$sortie/exemple.json"
jeu MenuApres 140d/Menu carnet -- 140d
jeu Ecran 140/Ecran ecran
python3 -B "$repo/tests/140d/liaison.py" "$PWD"
integrite apres
cmp "$sortie/avant.sha" "$sortie/apres.sha"
echo "OVNI_OK • $(wc -l < "$sortie/apres.sha") fichiers intacts"
