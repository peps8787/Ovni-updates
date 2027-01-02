# Iska 149 · Escouade sur la plage

Le paquet vient après 148a. Il s’installe depuis Mise facile sur les deux variantes de Guardian. Pour le parcours téléphone, voir le [JT](JT-correctifs.md). Le [constructeur](../outils/149/build.py) relit les ZIP de 147 à 148a, vérifie leurs empreintes, applique les modifications des sept scripts existants et ajoute deux scripts de jeu. Aucun changement dans les relais, dans les modèles, dans le lanceur ou dans la campagne du Temple.

## Projet de départ

L’export a fourni le plan court **Assaut Bleu**. La variante **Percée bleue** accessible par **Assaut Bleu +** reprend les six ordres initiaux, le renfort de 30 secondes et les 120, 115 puis 115 adversaires. Elle ajoute huit abris, huit règles de réaction et un avertissement de 1,6 seconde avant chaque tir de char sur le joueur. S’éloigner de plus de trois mètres ou se mettre à couvert permet d’éviter le tir. Le renfort d’urgence à 24 pertes reste possible.

Le bouton échange les carnets en mémoire. La variante garde ses propres résultats dans `user://percee149.cfg`. **Mon atelier** retrouve la sélection précédente. L’export OVNI-Iska-1 conserve le lien entre plan, banc et partie. Un champ facultatif `test_3d.details` donne l’issue, la vague, les neutralisations de chars, les esquives, le nombre d’activations des pouvoirs et les mesures de l’équipe. Le rapport identifie aussi la contribution de Codex à la variante. Aucune mesure de jeu du téléphone n’est incluse dans le paquet.

## Pilotage et pouvoirs

Un toucher tire sur un rayon temporaire. Seul un glissement ou une demande explicite de ciblage change l’orientation. La recherche de cible exclut le demi-plan arrière. Si le sol sous l’appareil est pris, la descente en équipe recherche un point proche avec une trajectoire ouverte. Le vol solo conserve le refus historique au-dessus d’un obstacle.

Au sol, le modèle Joueur2284 utilise ses clips et ses attaches de main. Le personnage, les sabres et le blaster suivent une vue à l’épaule qui se rapproche au contact du décor. [Pouvoirs149](../outils/149/Pouvoirs149.gd) reprend les quinze commandes de Controls, avec des effets adaptés à Front146, des coûts de Force, de la régénération, un relais visuel et des effets temporaires. Stase s’affiche comme Ralliement. Les unités ralliées combattent dans le groupe du joueur. Elles ne comptent pas dans les éliminations. Un adversaire confus retrouve son camp à l’échéance ou quand il est le dernier obstacle à la capture.

## Entraînement en jeu

[Equipe149](../outils/149/Equipe149.gd) pilote Alina, Ahsoka, le B2 et le 212 avec les modèles du projet. Les quatre personnages sont en plus du front historique. La formation suit le pilote au sol ou accompagne le front en vol. Le tir des appuis vérifie la ligne de vue. Ahsoka cherche le contact, exécute ses gestes disponibles et ne marque un impact que si sa lame atteint la cible, avec une trajectoire dégagée et une perte effective de vie. Les programmes déjà autorisés par l’école restent soumis aux contrôles de celle-ci. Une attaque par défaut est disponible hors ligne. Les compagnons sont des appuis persistants, sans barre de vie individuelle sur cette carte.

Les parties terminées d’au moins dix secondes alimentent `user://equipe_iska149.cfg`. Les statistiques distinguent le départ et le type de mission (plage, atelier ou variante). L’équipe teste d’abord la formation serrée puis la large. Le score sur 100 tient compte des impacts et soins par seconde (40), de la progression (30) et de la victoire (30). Le résultat initial de chaque formation est ensuite mis à jour avec 40 % du score récent. L’équipe reprend la meilleure et explore l’autre tous les six essais. Cet apprentissage local n’entraîne pas les poids du modèle et n’ajoute aucun appel réseau. Les sauvegardes se font à la fin de la partie.

Après les trois vagues et les deux chars, le joueur à pied tient le poste pendant quatre secondes. En vol avec l’équipe, le pilote doit rester à six mètres au maximum du centre en projection au sol et Alina doit atteindre le cercle de quatre mètres. Le chronomètre repart de zéro si le groupe sort de la zone. Le mode solo demande toujours la descente du joueur.

[Reproduire les essais](../tests/149/README.md)
