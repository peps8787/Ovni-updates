# 121y-bis • Version affichée et secours d’Alina

Dans le projet Godot, toucher **Mise facile • vérifier maintenant**. Après l’installation, fermer et rouvrir le projet sans enregistrer les scripts de l’ancienne session. Le menu CHRONOS et le laboratoire doivent afficher **121y-bis**.

La 121y affichait encore 121x. Son menu vérifiait correctement le script Autonomie107.gd de la 121y, mais son secours proposait de restaurer celui de la 121f. Si la 121y est encore affichée avant la relance, attendre la fermeture et la réouverture avant d’utiliser un secours.

Si l’ancienne restauration a déjà été faite, le secours de la 121y-bis permet de restaurer Autonomie107.gd à la demande. Vérifier le nom du fichier et la version proposés. Après restauration, fermer et rouvrir le projet. Si Guardian est verrouillé, utiliser **Vérifier et réarmer Guardian**. Le démarrage de CHRONOS reste manuel.

## Périmètre

Le paquet requiert la 121y. Il met à jour les libellés, les empreintes des fichiers concernés, les trois scripts de secours et les copies locales. Le script actif Autonomie107.gd reste intact. La nouvelle copie de secours provient du ZIP public 121y et correspond à l’empreinte prévue par Guardian. Aucune modification du combat, du protocole Termux ni des modèles.

## Reproduire les essais

Depuis la racine du dépôt, avec Python 3 et Godot 4 disponible sous le nom godot, lancer sur une copie importée avec les journaux de Mise facile.

```sh
python3 -B outils/121y-bis/build.py
python3 -B tests/121y-bis/banc.py /chemin/vers/projet-121y
```

Le banc travaille sur une copie temporaire. Il contrôle les journaux, le second passage de Mise facile, la relance, la mémoire, Guardian, STOP, le refus d’une copie ou d’un journal altéré et la restauration manuelle du bon script. Les épreuves de tir et de duel utilisent deux parties distinctes car le duel immédiat de la 121y peut déjà avoir éliminé Alina avant les douze tirs. Les tests sans affichage ne mesurent ni les performances du téléphone ni le téléchargement sur Android.
