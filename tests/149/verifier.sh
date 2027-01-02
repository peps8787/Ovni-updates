#!/usr/bin/env bash
# Base 148a importée de test uniquement. Chaque exécution crée ses propres profils.
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
base=$(realpath "${1:?Indiquer la copie 148a}")
sortie=$(realpath -m "${2:?Indiquer un dossier de sortie neuf}")
zips=$(realpath "${3:-$repo/correctifs}")
[[ -f "$base/project.godot" && -d "$base/.godot" && ! -e "$sortie" && "$sortie/" != "$base/"* ]]
[[ -f "$base/.temple_modules/148a-iska-47024c844913/journal.json" ]]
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
 PROFILE=$nom bash "$repo/tests/137b/banc/godot-test" --resolution 1440x810 --quit-after 600 -s "$repo/tests/$script.gd" -- "$@" >"$log" 2>&1 || { tail -16 "$log";return 1; }
 if grep -qE 'ERROR:|Leaked instance|Orphan StringName' "$log" || ! grep -Fq "$marque" "$log";then tail -30 "$log";return 1;fi
 grep -E '^INSTALLATION|^RELANCE|^[A-Z_É0-9]+_OK' "$log"
}
jeu Refus 149/Refus REFUS_OK "$zips"
jeu Installation 137b/banc/Installation 'JOURNAL_OK 9 fichiers, 7 sauvegardes' "$zips" 149-Iska-Escouade.zip
grep -Fq 'INSTALLATION 1' "$sortie/Installation.log"
grep -Fq 'RELANCE 0 • Jeu à jour' "$sortie/Installation.log"
jeu Export 148a/Export EXPORT_OK
flock "${TMPDIR:-/tmp}/essai148.lock" python3 -B "$repo/tests/149/strategie.py" "$PWD"
jeu Archives 148/Archives ARCHIVES_OK
jeu Section 149/Section MEMOIRE_OK
jeu Pied 149/Pied PIED_OK
python3 -B "$repo/tests/149/parcours.py" "$PWD"
diff -qr "$base/ovni" ovni
cmp "$base/project.godot" project.godot
echo "PROTECTIONS_OK • projet et ovni intacts"
