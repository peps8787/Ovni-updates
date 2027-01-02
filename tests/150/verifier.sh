#!/usr/bin/env bash
# Base 149 importée de test uniquement. Chaque exécution crée ses propres profils.
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
base=$(realpath "${1:?Indiquer la copie 149}")
sortie=$(realpath -m "${2:?Indiquer un dossier de sortie neuf}")
zips=$(realpath "${3:-$repo/correctifs}")
[[ -f "$base/project.godot" && -d "$base/.godot" && ! -e "$sortie" && "$sortie/" != "$base/"* ]]
[[ -f "$base/.temple_modules/149-iska-dae3a58cf9d3/journal.json" ]]
mkdir -p "$sortie"
export PROFILS="$sortie/profils"
if [[ ${RESSOURCES_PARTAGEES:-0} == 1 ]]; then
 python3 -B "$repo/tests/148a/copie.py" "$base" "$sortie/jeu"
else
 cp -a --reflink=auto "$base" "$sortie/jeu"
fi
cd "$sortie/jeu"
jeu() {
 local nom=$1 script=$2 marque=$3
 shift 3
 local log="$sortie/$nom.log"
 PROFILE=$nom bash "$repo/tests/137b/banc/godot-test" --resolution 1440x810 --quit-after 2400 -s "$repo/tests/$script.gd" -- "$@" >"$log" 2>&1 || { tail -16 "$log";return 1; }
 if grep -qE 'ERROR:|Leaked instance|Orphan StringName' "$log" || ! grep -Fq "$marque" "$log";then tail -30 "$log";return 1;fi
 grep -E '^INSTALLATION|^RELANCE|^[A-Z_É0-9]+_OK' "$log"
}
jeu Refus 150/Refus REFUS_OK "$zips"
jeu Installation 137b/banc/Installation 'JOURNAL_OK 16 fichiers, 13 sauvegardes' "$zips" 150-Iska-Navette.zip
grep -Fq 'INSTALLATION 1' "$sortie/Installation.log"
grep -Fq 'RELANCE 0 • Jeu à jour' "$sortie/Installation.log"
jeu Iska 150/Iska LOCAL_OK
for m in Test188Bis Test188;do
 jeu "Pilote$m" 150/Temple DUEL_OK "$m"
 jeu "Appui$m" 144/Temple TEMPLE_OK "$m"
done
jeu Export 148a/Export EXPORT_OK
flock "${TMPDIR:-/tmp}/essai148.lock" python3 -B "$repo/tests/150/strategie.py" "$PWD"
jeu Archives 148/Archives ARCHIVES_OK
jeu Section 149/Section MEMOIRE_OK
jeu Pied 149/Pied PIED_OK
python3 -B "$repo/tests/149/parcours.py" "$PWD"
flock "${TMPDIR:-/tmp}/essai148.lock" python3 -B "$repo/tests/150/liaison.py" "$PWD"
diff -qr "$base/ovni" ovni
cmp "$base/project.godot" project.godot
echo "PROTECTIONS_OK • projet et ovni intacts"
