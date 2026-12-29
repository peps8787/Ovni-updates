# Alina 121k · Victoire au hangar et entraide en V188

La 121k reprend la [121j](Alina121j.md) et les travaux décrits dans la [passation du Temple](Passation121k.md).

## Installation

1. Lance **Mise facile**. Après installation, ferme le jeu et rouvre le projet Godot sans enregistrer les anciens scripts.
2. Vérifie que le laboratoire et CHRONOS affichent **121k**. Laisse les fichiers de mémoire en place. Il est inutile de réassocier Termux.
3. En cas d’alerte Guardian, garde CHRONOS arrêté et fais vérifier les fichiers après réouverture. Si le message persiste, relève le nom du fichier et le message exact.

## Gagner au Temple

Entre dans le hangar depuis le hall vitré. Le déploiement doit être terminé. Le repère indique le défenseur le plus proche et le compteur inclut les douze membres de la garnison encore hostiles et les autres ennemis présents dans la salle, chacun une seule fois. Les morts, les ralliés et les fugitifs sont exclus. Un membre de la garnison encore actif qui a quitté la salle reste indiqué.

Quand le joueur est vivant dans le hangar et que le dernier hostile est neutralisé, même par un allié, la mission se termine. Les renforts du parvis, les objectifs précédents, l’orientation de la caméra et le film de fuite ne conditionnent plus la victoire. Le balcon du Conseil et le rez-de-chaussée ne déclenchent pas la fin.

**Mes progrès** affiche le nombre de hangars gagnés depuis la 121k et l'état d'Alina à la dernière victoire. Une victoire du joueur avec Alina à terre conserve la défaite personnelle d’Alina. Le jeu ne reclasse aucune ancienne partie.

## Essayer la poursuite

Active **Menu IA** puis lance la bataille, **Campagne complète • Alina** ou **TEST 188**. Dans **Alina → Mes progrès**, le bouton **Menace V188** est activé par défaut. Désactive-le avant la partie témoin pour conserver les tirs ordinaires et mesurer une vague sans poursuite dédiée. Les visites, l’observation seule et l’IA coupée restent en dehors de l’exercice.

- Après le début du combat, cinq adversaires disponibles se détachent d’un même groupe. La vague 0 correspond au groupe de départ. Les vagues de renforts peuvent prendre le relais. Dans TEST 188, les réservistes qui arrivent un par un sont regroupés par dizaines. Le jeu attend cinq candidats, sans créer de soldats. Une fenêtre dure 22 secondes, suivie d’au moins 8 secondes de répit.
- Les adversaires approchent par le déplacement habituel et doivent acquérir leur cible. Ils tirent à 32 m au maximum avec le lanceur de projectiles du jeu. Portée, visibilité, dispersion, parade et cadence continuent de s’appliquer. Un tir dirigé peut manquer. Les dégâts passent par la capsule habituelle, avec son plancher de 1 PV pour ce type de projectile. Les essais spéciaux du char et de l’embuscade gardent leurs propres règles de KO.
- Alina peut garder jusqu’à cinq alliés en marche. Les rappels et ordres du joueur restent prioritaires. Un équipier effectivement visé et son agresseur visibles peuvent orienter le choix de cible. La riposte est comptée si Alina ou un autre équipier tire sur ce même agresseur dans les trois secondes. Les cas où plusieurs équipiers sont visés par le même ennemi restent indéterminés. Une corrélation temporelle ne prouve pas l’intention du tireur.
- Après une décision de repli, une préférence décroissante pendant 0,8 seconde réduit les changements immédiats face à la même cible. Le pilote conserve le choix parmi les actions autorisées. Le réseau utilise ses résultats habituels. Aucun bonus d’apprentissage ni résultat de combat fictif n’est ajouté.

## Lire les résultats

Rejoue la même entrée avec le même mode de commande et la même difficulté. Pour distinguer l’effet du char, compare séparément les parties sans char, avec char puis avec embuscade. Conserve des conditions de départ proches et répète les essais. L’activation d’une pause ou d’un changement de mode peut écourter un relevé.

**Mes progrès** montre les deux derniers relevés et compare les fenêtres complètes de 22 secondes de même scène, vague, mode et type d’essai. Quand les poursuivants se dispersent plus tôt, le relevé continue pour séparer les résultats appris avant et après leur dispersion. Compare les PV, les pertes, les déplacements, les replis et les ripostes. Un apprentissage plus fréquent peut aussi provenir d’échecs répétés.

Les deux exports contiennent le champ `cerveau121c.vagues121k`. Le carnet local conserve au maximum 40 fenêtres et 16 exemples de riposte par fenêtre. Les ordres reçus comptent les équipiers distincts ayant pris un poste. L’avancée est le déplacement net en mètres vers le Temple sur l’axe du parvis, moyenné pour le groupe. Les consultations et résultats concernent toute la fenêtre. La mention du char sert à classer les essais et ne révèle aucun ennemi au réseau.

## Vérification technique

Le constructeur vérifie les archives d’origine. Il conserve les numéros de ligne d’Autonomie107, les règles de révision, le format des poids, les leçons, les réglages B2, la déconnexion volontaire et les deux lanceurs. Le nouveau carnet est séparé du profil. Les correctifs du jeu utilisent des passages uniques dans les deux variantes de la bataille.

Sur une copie jetable du projet 121j importé, lancer les commandes suivantes depuis la racine du dépôt.

```sh
python3 -B outils/121k/build.py /tmp/121k-Alina.zip
GODOT=/chemin/vers/godot python3 -B tests/121k/banc.py /copie/121j --combat
GODOT=/chemin/vers/godot python3 -B tests/121k/banc.py /copie/121j --109m
```

Le banc travaille dans un autre dossier avec des profils temporaires. L’option `--109m` attend un lanceur 109 initial. Pour comparer une vague entière, placer `tests/121k/Comparer.gd` à la racine d’une copie 121k. Lancer Godot sans rendu à 60 pas fixes, avec deux profils de départ identiques et séparés.

```sh
HOME=/tmp/essai-avec godot --headless --fixed-fps 60 -s Comparer.gd -- Campagne118 ON
HOME=/tmp/essai-sans godot --headless --fixed-fps 60 -s Comparer.gd -- Campagne118 OFF
```

Les essais Linux utilisent une reconstitution du jeu. Pour la campagne, les cartes, le déplacement et quelques propriétés des soldats proviennent de variantes de travail. TEST 188 utilise sa scène dédiée. Le banc place le joueur dans la salle, active le chargement pour le test de garnison et appelle la logique de siège. Les tests de la file de vagues attribuent des numéros de vague à des renforts sur la copie. Le parcours à pied de bout en bout, le rendu et la cadence sur téléphone Android restent à vérifier.
