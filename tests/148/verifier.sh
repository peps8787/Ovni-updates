#!/usr/bin/env bash
# Base 147 importée de test uniquement. Chaque exécution crée ses propres profils.
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
base=$(realpath "${1:?Indiquer la copie 147}")
sortie=$(realpath -m "${2:?Indiquer un dossier de sortie neuf}")
zips=$(realpath "${3:-$repo/correctifs}")
[[ -f "$base/project.godot" && -d "$base/.godot" && ! -e "$sortie" && "$sortie/" != "$base/"* ]]
[[ -f "$base/.temple_modules/147-iska-ba6214ae6a13/journal.json" ]]
mkdir -p "$sortie"
export PROFILS="$sortie/profils"
if [[ ${RESSOURCES_PARTAGEES:-0} == 1 ]]; then
 # Pour deux copies de banc sur le même volume, seuls les gros fichiers non modifiés sont partagés.
 python3 - "$base" "$sortie/jeu" <<'PY'
import os,shutil,sys
def copie(a,b):
    if os.path.getsize(a)>500000 and not a.endswith((".gd",".godot",".cfg")):
        os.link(a,b)
        return b
    return shutil.copy2(a,b)
shutil.copytree(*sys.argv[1:],copy_function=copie)
PY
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
jeu Refus 148/Refus REFUS_OK "$zips"
jeu Installation 137b/banc/Installation 'JOURNAL_OK 7 fichiers, 7 sauvegardes' "$zips" 148-Atelier-Iska.zip
grep -Fq 'INSTALLATION 1' "$sortie/Installation.log"
grep -Fq 'RELANCE 0 • Jeu à jour' "$sortie/Installation.log"
flock "${TMPDIR:-/tmp}/essai148.lock" python3 -B "$repo/tests/148/strategie.py" "$PWD"
jeu Archives 148/Archives ARCHIVES_OK
jeu Visite 145/Plage ISKA_OK
jeu Vol 146/Mission "MISSION_OK Vol" Vol
diff -qr "$base/ovni" ovni
cmp "$base/project.godot" project.godot
echo "PROTECTIONS_OK • projet et ovni intacts"
