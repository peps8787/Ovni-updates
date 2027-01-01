# 135 · Ahsoka et l’école d’Alina

Dans le projet Godot, lance le jeu et touche **Mise facile • vérifier maintenant**. Attends la fin du téléchargement de `135-Ahsoka-Ecole.zip` (7,3 Mo). Ferme puis rouvre le projet sans enregistrer les anciens scripts. Le menu indique **CHRONOS / 135**. Aucune commande Termux ni installation manuelle n’est nécessaire.

Active Alina puis ouvre **Menu IA → Alina → Laboratoire → Mes compagnons → Ahsoka • Auto**. Si l’atelier est suspendu, réactive-le.

- **École** présente les essais de sourire, marche, sabres et garde. Chaque jour où le jeu est ouvert, hors combat et avec l’atelier actif, Alina compare de 6 à 12 programmes. Elle mesure le geste des lèvres, la marche, les trajectoires des deux lames sur six cibles et le détour autour d’un obstacle simulé. Le carnet garde les trente dernières séances.
- **Code** affiche les règles et les instructions de mouvement retenues. La sélection est locale et utilise les commandes prévues par le jeu. B2 et le 212 évaluent chacun les tactiques proposées. Les ordres, la pause, STOP et Guardian gardent la priorité.
- **Os** permet de parcourir les 1 047 os du fichier, dont 213 ont des poids directs sur le maillage. **Pose GLB** restaure la pose exportée et **Animer** reprend le programme. Les contraintes propres à Blender peuvent être absentes de l’export.
- Dans **TEST 188** et **TEST V188 bis**, choisis **Libre** ou **Menaces** et avance pour engager le combat.

## Installation et vérification

Le paquet requiert la [134](Compagnons134.md). Il accepte aussi les fichiers identiques du correctif manuel 134 GLB. Les fichiers modifiés sont sauvegardés par le lanceur dans `.temple_modules`. Le jeu lit le GLB d’origine directement et partage les ressources entre le laboratoire et les combats. Conserve aussi son fichier `.glb.import`. Le premier chargement et la mémoire nécessaire peuvent varier selon le téléphone.

Pour reconstruire à partir du GLB inclus, exécuter `python3 outils/135/build.py` depuis la racine du dépôt. Un chemin vers le GLB source peut aussi être passé en argument. Son SHA-256 est `41d3f229b00d647d714b825276816bab970e060e3c40ba3eead8f359bd43a606`.

Sur une copie importée du jeu 134 avec un profil temporaire, exécuter `tests/129/Installation.gd` avec le dossier absolu des correctifs et le nom du ZIP 135 en arguments après `--`. Relancer après l’installation. Depuis la copie mise à jour, lancer chaque test avec un profil vierge et `TEST_DUO=1 godot --headless --fixed-fps 60 -s CHEMIN_ABSOLU_DU_TEST`.

- `tests/135/Menu.gd` vérifie le titre, Guardian, les secours, les trois aperçus, l’inspection des os, la pause et STOP.
- `tests/135/Jours.gd` simule cinq dates et relit le programme enregistré.
- `tests/135/Combat.gd` prend les arguments `-- Test188` ou `-- Test188Bis`. Il vérifie le programme utilisé, l’impact des sabres, les tirs et les soins.

Essais réalisés sous Linux avec Godot 4.7.2 sur une copie de test reconstituée. Les performances Android restent à mesurer.
