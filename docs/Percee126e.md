# 126e • La percée du Temple

Après la 126d, lance **Mise facile**, puis ferme et rouvre le projet Godot sans enregistrer les scripts déjà ouverts.

## TEST 188 original

Avance vers le pied des marches avec le combat actif. La percée se déclenche dès que le joueur atteint les marches (z ≤ 80) ou lorsque les pertes adverses satisfont la condition historique. Les 45 soldats arrivent en quelques secondes sur cinq rangs. Les points occupés, masqués ou trop proches du joueur sont évités. En cas d’encombrement, une deuxième série de points est disponible sur les marches. La formation conserve son plafond de trois tireurs affectés au joueur à la fois.

Une fois la vague déployée, deux canonnières font un tour de quinze secondes autour de la percée. Elles remplacent les deux appels arrière. Les tireurs couvrent le repli de G1. La première s’arrête côté Temple et dépose deux soldats en rappel. La seconde se pose sur le parvis et ouvre ses portes pour faire descendre ses douze passagers encore en vie.

G1 court vers la navette. Jusqu’à trois survivants du débarquement y remontent avec lui. Tu peux encore intercepter G1, neutraliser la navette ou embarquer en jetpack. Quel que soit le résultat, continue vers le duel et le hangar. La poursuite ne compte jamais comme une victoire de campagne.

## La fuite du général lâche

Le bouton du menu principal rejoue la même séquence directement depuis le parvis. L’interception de G1 ou l’échec de son extraction donne la victoire dans cette mission indépendante. Son départ avec la navette termine la poursuite. TEST V188 bis conserve ses propres vagues.

## Reproduire les contrôles

Depuis la racine du dépôt, exécuter `python3 outils/126e/build.py` puis `python3 tests/126e/test.py`. La variable `GODOT` permet de choisir le moteur.

Le banc reconstruit les scripts concernés à partir des ZIP, utilise le lanceur avec un catalogue local et vérifie deux passages de Mise facile. Godot exécute les contrôleurs installés, les coques B et C et les équipages. Les acteurs, le relief, les obstacles et les tirs sont simulés. Le banc contrôle les deux parcours, le plafond de tir, le survol, les débarquements, les pertes, la capture, le détournement, l’interception à bord et le maintien de la vague historique hors TEST 188 original.

À vérifier sur Android en bataille complète, notamment la fluidité pendant le survol, les collisions du décor et la visibilité de G1 parmi les troupes.
