# Contrôler la 153

Dans une copie du dépôt avec les archives historiques présentes, utiliser Python 3 et Godot 4.4.1. Le générateur de forêt nécessite NumPy uniquement si le maillage est recréé.

```bash
python3 -B outils/153/build.py
python3 -B tests/153/installation.py /chemin/vers/godot
```

Le test emploie le lanceur 109 dans trois dossiers temporaires avec la scène de la 145, le script de la 152b et les fichiers de commandes standard, 52e et 121y. Il simule le journal du parent déjà installé. Le catalogue est local. Le lanceur doit refuser le paquet en l’absence du parent ou si la scène a divergé. Pour chaque base intacte, attendre une installation, seize empreintes correctes, une sauvegarde et zéro installation au second passage. Les trois fichiers de commandes contrôlés doivent conserver leurs octets.

## Début de mission

Utiliser une copie de banc Iska 152b importée avec la 153 installée, un profil vierge, sans service distant et sans chargement automatique de la campagne. Le script de test crée un substitut vide pour ExamenLibre127. Fournir un plan classique local valide au format OVNI-Iska-1 et une opération de test. Le banc ne publie aucun export.

```bash
dossier=$(mktemp -d)
python3 -B -c 'import json,sys; sys.path.insert(0,"tests/152"); import exemple152; print(json.dumps(exemple152.projet()))' > "$dossier/operation.json"
TEST_DUO=1 HOME="$dossier" XDG_DATA_HOME="$dossier/data" XDG_CONFIG_HOME="$dossier/config" XDG_CACHE_HOME="$dossier/cache" \
  godot --path "$BANC_ISKA" --audio-driver Dummy --rendering-method gl_compatibility \
  --resolution 1152x648 --quit-after 600 -s "$PWD/tests/153/Mission.gd" -- \
  "$PLAN_ISKA" "$dossier/operation.json" "$dossier"
```

Sur Linux avec Mesa llvmpipe, les trois départs ont atteint le douzième pas. La plage originale compte 21 obstacles, le plan local testé en compte 31 et l’opération de test en compte 15. Le nombre d’unités initiales, réserves comprises, vaut 553 pour chaque parcours. Vérifier les trois PNG et l’absence d’erreur dans la sortie. Les tests ne couvrent ni une partie complète ni Android, le réseau, les autres missions ou les protections Guardian en fonctionnement.
