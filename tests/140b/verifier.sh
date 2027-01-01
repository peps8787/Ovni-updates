#!/usr/bin/env bash
# Ne travailler que sur une copie de la 140a déjà importée.
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
base=$(realpath "${1:?Indiquer la copie 140a}")
sortie=$(realpath -m "${2:?Indiquer un dossier de sortie neuf}")
zips=$(realpath "${3:-$repo/correctifs}")
[[ -f "$base/project.godot" && -d "$base/.godot" && ! -e "$sortie" && "$sortie/" != "$base/"* ]]
[[ -f "$base/.temple_modules/140a-relais-fb9f31476c31/journal.json" ]]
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
jeu Refus 140b/Refus refus -- "$zips"
jeu Avant 140b/Progres carnet -- avant
jeu Installation 137b/banc/Installation inst -- "$zips" 140b-Relais-Progres.zip
grep -q 'INSTALLATION 1' "$sortie/Installation.log"
grep -q 'RELANCE 0 • Jeu à jour' "$sortie/Installation.log"
grep -q 'JOURNAL_OK 6 fichiers, 6 sauvegardes' "$sortie/Installation.log"
jeu Apres 140b/Progres carnet -- apres
python3 -B "$repo/tests/140b/liaison.py" "$PWD"
