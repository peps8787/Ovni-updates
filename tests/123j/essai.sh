#!/usr/bin/env bash
# Banc local sur une copie de développement importée sous Linux.
set -euo pipefail
if [ "$#" != 3 ]; then
  echo "Usage : bash essai.sh COPIE_JEU_123i EXPORT_RECENT.json EXPORT_ANTERIEUR.json" >&2
  exit 2
fi
root=$(cd "$(dirname "$0")/../.." && pwd)
jeu=$(realpath "$1")
recent=$(realpath "$2")
ancien=$(realpath "$3")
test -f "$jeu/project.godot"
test -f "$jeu/ovni/Memoire109.gd"
test -f "$recent"
test -f "$ancien"
banc=$(mktemp -d)
echo "Profil privé du test dans $banc"
export HOME="$banc" XDG_DATA_HOME="$banc/data" XDG_CONFIG_HOME="$banc/config" XDG_CACHE_HOME="$banc/cache" ALINA_BANC_123J=1
mkdir "$jeu/memoire123j"
cp "$root/outils/123j/Historique.gd" "$root/outils/123j/Revision.gd" "$jeu/memoire123j/"
godot --headless --path "$jeu" --quit-after 100 -s "$root/tests/123j/TestDonnees.gd" -- "$recent" "$ancien" 2>&1 | tee "$banc/resultat.log"
grep -q 'VALIDÉ 123j' "$banc/resultat.log"
if grep -Eq 'SCRIPT ERROR|^ERROR:' "$banc/resultat.log"; then exit 1; fi
