# 121n • Viseur, passage au Temple et repli

Installer par Mise facile après 121m, puis fermer et rouvrir sans enregistrer les anciens scripts.

Dans TEST 188 et la campagne, les petits gestes sont moins sensibles en canonnière. Le cercle orange indique la cible suggérée. Chaque tir normal recherche à nouveau la cible visible la plus centrée dans une marge de 3,5° avec l’ancienne tolérance minimale de 1,05 m. Les obstacles restent contrôlés au tir. Les salves automatiques, le tir explosif et les armes au sol gardent leurs propres règles. Le duel final reste en place sans navette d’extraction dans le hangar.

Dans TEST 188, le joueur est protégé pendant le pilotage. Bonus donne accès une fois par partie aux commandos, à l’appui aérien, aux médecins, aux mitrailleurs, aux jetpacks et au bouclier des alliés. Le passage au hall transfère les survivants disponibles des marches par groupes de trois au maximum toutes les 0,4 s si les emplacements sont libres. Les chefs et les soldats appelés passent en priorité. Les autres doivent avoir atteint la zone des marches et ne pas avoir d’ordre de position. Les corps extérieurs sont désactivés et les unités du hall gardent leurs PV et rôles. Ce transfert ne montre pas une traversée animée du seuil.

Questions → Repli propose un exercice inspiré du récit du joueur. Les totaux locaux des combats 47 et 48 peuvent manquer et ne prouvent pas la chronologie. La leçon reste limitée aux exercices.

## Contrôles Godot 4.4.1

Construire avec python3 -B outils/121n/build.py /tmp/121n-Alina.zip. Sur une copie jetable 121m, utiliser le banc MiseFacile avec la publication locale et Relance sur le même profil. Vérifier le journal des 15 fichiers. Copier tests/121n/Bataille.gd et tests/121l/Mission.gd dans le projet et exécuter chaque script avec --headless --fixed-fps 60 -s NOM.gd -- Test188 puis Campagne118 sur des profils isolés. Le banc de passage place les alliés sur les marches et simule le seuil. Contrôler sur téléphone le confort au doigt et les performances de la traversée.
