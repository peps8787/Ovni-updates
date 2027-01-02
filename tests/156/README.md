# Iska 156 · Allongement de la plage de Nacre

La plage classique et les plans locaux vont de −150 à +150 m le long du rivage. La forêt s’étend de Z = −39 à Z = −163 au poste. Les deux ailes et la traversée centrale sont accessibles à pied. La canonnière garde une marge de 4 m côté plage. Le plan permet de dézoomer jusqu’à 224 m de haut. Les opérations à 72 cases conservent leurs limites et leurs objectifs.

## Installation

Depuis la racine du dépôt, avec Python 3 et Godot 4.4.1, utiliser le maillage fourni ou le reconstruire avec NumPy avant de produire le paquet.

```sh
python3 -B outils/156/foret.py
python3 -B outils/156/build.py
python3 -B tests/156/installation.py "$GODOT"
```

Le test du lanceur contrôle les trois variantes de commandes, les refus, sept sauvegardes et une écriture, le second passage et la file 154 → 155 → 156. Il utilise un catalogue local et des profils temporaires.

## Parcours et captures

Utiliser une copie de test importée d’Iska avec la 156, sans démarrage automatique de la campagne. Les données de mission sont les exemples de test du dépôt. Le premier argument de Mission.gd peut aussi désigner un plan local classique au format OVNI-Iska-1 qui laisse le centre et le rivage libres.

```sh
dossier=$(mktemp -d)
python3 -B -c 'import json,sys; sys.path.insert(0,"tests/152"); import exemple152 as e; print(json.dumps(e.base()))' > "$dossier/plan.json"
python3 -B -c 'import json,sys; sys.path.insert(0,"tests/152"); import exemple152 as e; print(json.dumps(e.projet()))' > "$dossier/operation.json"
TEST_DUO=1 HOME="$dossier" XDG_DATA_HOME="$dossier/data" XDG_CONFIG_HOME="$dossier/config" XDG_CACHE_HOME="$dossier/cache" \
  "$GODOT" --path "$BANC_ISKA" --audio-driver Dummy --rendering-method gl_compatibility \
  --resolution 1280x720 --quit-after 65 -s "$PWD/tests/156/Mission.gd" -- \
  "$dossier/plan.json" "$dossier/operation.json" "$dossier"
```

Vérifier les deux traversées du rivage, le passage central à pied et en vol, le déplacement d’Alina depuis une aile, les coordonnées du poste et les captures. Les trois départs doivent afficher 553 unités, réserves comprises, et atteindre le douzième pas sans erreur. Le test ne mesure ni les performances Android ni une mission complète.
