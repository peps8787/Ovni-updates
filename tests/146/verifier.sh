#!/usr/bin/env bash
# Banc local sur une copie importée de la 145. Chaque profil est jetable.
set -eu
racine=$(cd "$(dirname "$0")/../.." && pwd)
base=$(realpath "$1")
sortie=$(realpath -m "$2")
paquets=${3:-"$racine/correctifs"}
[[ -f "$base/project.godot" && -d "$base/.godot" && ! -e "$sortie" && "$sortie/" != "$base/"* ]]
mkdir -p "$sortie"
cp -a "$base" "$sortie/projet"
cd "$sortie/projet"
cp "$racine/tests/137b/banc/Installation.gd" Installer146.gd
cp "$racine/tests/145/Plage.gd" Vue145.gd
mkdir -p essais146/144 essais146/138
cp "$racine/tests/144/Temple.gd" essais146/144/Temple.gd
cp "$racine/tests/138/Libre.gd" essais146/138/Libre.gd
cp "$racine/tests/146/Mission.gd" Verif146.gd
export TEST_DUO=1
banc(){
 local nom=$1 script=$2 marque=$3
 shift 3
 local log="$sortie/$nom.log"
 export HOME="$sortie/profil-$nom"
 mkdir -p "$HOME/Downloads"
 export XDG_DATA_HOME="$HOME/data" XDG_CONFIG_HOME="$HOME/conf" XDG_CACHE_HOME="$HOME/cache"
 timeout 240 godot --headless --resolution 1440x810 --fixed-fps 60 --quit-after 600 --path . -s "res://$script.gd" -- "$@" > "$log" 2>&1 || { tail -20 "$log"; return 1; }
 if grep -qE 'ERROR:|Leaked instance|Orphan StringName' "$log" || ! grep -Fq "$marque" "$log";then head -30 "$log";return 1;fi
 grep -F "$marque" "$log"
}
banc Installation Installer146 'JOURNAL_OK 5 fichiers, 1 sauvegardes' "$paquets" 146-Assaut-Iska.zip
grep -Fq 'INSTALLATION 1' "$sortie/Installation.log"
grep -Fq 'RELANCE 0 • Jeu à jour' "$sortie/Installation.log"
banc Visite Vue145 ISKA_OK &
p1=$!
banc Limites Verif146 LIMITES_OK Limites &
p2=$!
banc Perte Verif146 DEFAITE_OK Perte &
p3=$!
wait "$p1";wait "$p2";wait "$p3"
for mode in Vol Pied;do
 banc "$mode" Verif146 "MISSION_OK $mode" "$mode" &
 p1=$!
 temple=Test188
 if [[ "$mode" == Pied ]];then temple=Test188Bis;fi
 banc "$temple" essais146/144/Temple "TEMPLE_OK $temple" "$temple" &
 p2=$!
 wait "$p1";wait "$p2"
done
diff -qr "$base/ovni" ovni
cmp "$base/project.godot" project.godot
echo "PROTECTIONS_OK"
