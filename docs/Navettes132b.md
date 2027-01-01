# 132b • Navettes du parvis, jetpacks et tenue de G2

Dans **Mise facile**, installe la mise à jour, puis ferme et rouvre le projet Godot. Le bouton **Rex +4** sur le parvis de TEST V188 et TEST V188 bis permet de reconnaître cette mise à jour de la bataille. Le laboratoire d’Alina conserve son numéro de version.

## En jeu

- Vise la cabine d’une navette active et utilise **Jetpack**. La sélection porte jusqu’à 100 m en visant. Les deux modes du parvis disposent de 12 secondes de réserve. Les appareils en partance et les éléments du décor sont exclus.
- Les transports B et C ont une échelle commune de 1,16. Dans le mode qui multipliait 1,22 par 1,5, cela réduit leurs dimensions d’environ 37 %. Les portes et le pont suivent la cabine en mouvement, y compris pendant l’extraction.
- Une fois tous les soldats sortis ou éliminés et la réserve à bord épuisée, le transport repart après environ une seconde. Il attend si tu es dedans et laisse jusqu’à quatre secondes pour terminer une approche engagée. La navette chargée d’extraire le général attend sa mission.
- Au début de la bataille, avance sur le parvis avec Rex en vie et les ennemis mobiles. Appuie sur **Rex +4** pour faire venir quatre soldats alliés de la Légion en navette. Ce renfort est disponible une fois par bataille, avant l’entrée dans le Temple. L’appel habituel reste disponible ensuite.
- Rex et les porteurs de jetpack alliés volent par impulsions en extérieur et rechargent au sol. Les réacteurs, les jambes et la réception accompagnent le mouvement. Le stratège G3 conserve son rôle de sniper.

## Tenue de G2

[Clone scout trooper](https://sketchfab.com/3d-models/clone-scout-trooper-631b759ce00a4496a1960ae0ff49cde0) de [thomas_125](https://sketchfab.com/thomas_125), sous [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adaptation du modèle fourni pour G2 avec ajustement de taille et de pose, création du squelette, pondération sur 13 segments et compression des textures. Les crédits sont aussi installés dans `vol132b/Credits.txt`. Les quatre renforts utilisent les modèles déjà présents dans le jeu.

## Vérification

Sur une copie du projet en 132a avec 130l, Mise facile a installé un correctif, puis indiqué « Jeu à jour » au passage suivant. Les fichiers du dossier `ovni` sont restés identiques. Huit essais automatisés ont réussi avec Godot 4.8 sous Linux, sans affichage. Les essais pilotent les états de la bataille et simulent certaines éliminations. Le rendu, les performances et les commandes tactiles restent à vérifier sur Android.

Pour reproduire les essais, copier les scripts de `tests/132b` à la racine d’une copie importée et mise à jour. Utiliser un profil temporaire distinct par exécution. Lancer `godot --headless --path CHEMIN_DU_PROJET --fixed-fps 60 --quit-after 80 -s res://Navettes.gd -- Test188` et vérifier les marqueurs ci-dessous et l’absence d’erreur dans les journaux.

| Script | Argument ou condition | Résultat attendu |
|---|---|---|
| Integrite.gd | Aucun | INTEGRITE_OK, Guardian intègre et secours vide |
| tests/132a/Reprise.gd copié à la racine | Linux, profil vierge, BANC_132=1 | REPRISE_OK |
| Navettes.gd | Test188 puis Test188Bis | TENUE_OK 13 et NAVETTES_OK, quatre alliés débarqués, plusieurs décollages de Rex |
| Mouvements.gd | Test188 puis Test188Bis | MOUVEMENTS_OK, ponts mobiles et extraction |
| Parvis.gd | Test188 puis Test188Bis | 24 soldats débarqués, victoire bloquée tant qu’un ennemi reste, puis VICTOIRE true true |

## Reconstruction

Depuis la racine du dépôt, `python3 outils/132b/build.py` reprend le modèle adapté du ZIP après contrôle de son empreinte et reconstruit le paquet à partir des sources. Pour refaire l’adaptation depuis le GLB original, utiliser Python 3, NumPy, SciPy et ImageMagick, puis lancer `python3 outils/132b/preparer_g2.py clone_scout_trooper.glb Scout.dat` et `python3 outils/132b/build.py Scout.dat`.

Empreinte SHA-256 du ZIP testé `9440adfbfd898c430f29b6e85f5d429be7f15d818b804c1fd6bf7e2403082a3b`.
