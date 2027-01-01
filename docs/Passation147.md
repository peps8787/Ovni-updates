# Iska 147

Le dernier main au début des travaux était 805d274. La 143 publique concerne la durée des gestes. La 145 ajoute la plage et la 146 la mission. La stratégie d’Alina est donc la 147 sur la bataille indépendante. Le mode campagne original reste séparé.

## Données et commandes

[Le constructeur](../outils/147/build.py) relit les ZIP 141, 143, 145 et 146. Il épingle le [relais](alina147.sh) à 2780cbd par commit et SHA-256. Le ZIP 147 exige `146-iska-f420a71adc99`. Les fichiers publiés sont immuables. Modifier de nouveaux paquets, sans contourner les empreintes.

La scène Iska de la 145 utilise le front de la 146 pour les deux modes. Dans [l’atelier](../outils/147/atelier.txt), Création demande un seul plan via un ticket signé iska147. Le relais utilise uniquement GPT-OSS 120B pour cette fonction. Une série en cours peut se terminer, les nouvelles séries automatiques de l’école attendent la sortie d’Iska. Pas de relance payante automatique si le fournisseur échoue. Le 32B et le 3B restent disponibles pour les gestes et les cartes ordinaires.

Le relais borne les sorties à 1 200 jetons et réserve avant envoi un essai dans le fichier local iska147.json. Maximum de six par jour UTC, avec au moins 600 secondes entre deux envois. Il s’agit d’un plafond de demandes propre à Iska. Le nombre de neurones consommés dépend du fournisseur et de la réponse. Le code de quota 3036 est commun aux autres ateliers. Ne demander aucun secret, jeton ou fichier privé.

Alina choisit un nom, une échéance de renfort et un tableau de trois vagues contenant chacune deux groupes d’ordres numériques. De gauche à droite, les valeurs règlent l’axe de déplacement et de priorité des cibles, la largeur, l’avancée, les occasions de tir sur dix pas, l’écartement des ailes et le repli en cas de pertes. Chaque camp exécute ses propres ordres. Les effectifs, les conditions d’entrée des vagues, le pilotage, les collisions, les PV et les objectifs restent ceux du jeu. L’urgence des renforts à 24 pertes et l’approche des derniers adversaires gardent la priorité. Aucun code du modèle ne s’exécute dans Godot.

## Validation et expérience

Un second Front146 indépendant joue 900 pas de 100 ms sans intervention du pilote. Vérifier les trois vagues, les 46 débarquements, au moins une perte adverse et la survie d’alliés. La simulation ne garantit pas une victoire. La géométrie des cordes emploie une multiplication à droite par Basis.from_scale pour rester compatible avec Godot 4.4.1.

Test 3D démarre immédiatement le plan retenu sans appel réseau. Les résultats d’une partie finie sont écrits dans user://iska147.cfg. Au prochain appui sur Création, seuls les ordres numériques du dernier plan testé et six mesures (pertes adverses et alliées, secondes, tirs et touches du joueur, victoire) peuvent compléter la consigne. Les nombres entiers issus du lecteur JSON de Godot sont reconvertis avant envoi. Le nom, les scènes, les sauvegardes et le code d’association restent sur le téléphone. Le bouton Meilleur plan restaure le meilleur essai terminé, classé par victoire, droïdes neutralisés puis pertes alliées. Le jeu ne réentraîne pas le modèle.

[Contrôles et limites](../tests/147/README.md)
