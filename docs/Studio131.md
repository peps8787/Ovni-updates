# 131 · Alina crée sa mission

## Sur le téléphone

1. Lance **Mise facile**. Après installation, ferme puis rouvre le projet Godot sans enregistrer les anciens scripts. La 131 se pose sur la 130L.
2. Si Qwen 2.5 **1,5B** fonctionne déjà dans Termux, garde-le. Sinon, ouvre **Alina → Bibliothèque 3D • Packs → Copier 1,5B**. Arrête l’ancien processus dans Termux avec **Ctrl+C** puis colle la commande. Le modèle pèse environ 1,12 Go. Garde ton code d’association. Le ZIP contient le correctif du jeu, le modèle reste sur ton téléphone.
3. Avec le relais local associé et actif, ouvre **Menu IA → Alina → test map à Lina → Créer de zéro**. Touche le bouton une seule fois. Laisse la page ouverte pour voir le terrain puis les compagnons. La durée dépend du téléphone. Dans **Journal**, tu peux lire les erreurs, les changements et le code des compagnons. Tu peux aussi suspendre le travail ou désactiver **Création libre** pour retrouver l’atelier classique.
4. Utilise **Test** ou **Test libre 3D** pour jouer. Les plans validés restent dans la galerie. **Carte locale** conserve le générateur classique hors connexion.
5. Pour reprendre des observations plus anciennes, ouvre **Mémoire complète → Lire un export JSON** entre deux combats. Importe chaque ancien export Alina une fois. Le jeu vérifie les bilans communs. Un rapport Examen concerne les cartes et les programmes.

## Ce qui change

Dans le studio, le relais est authentifié puis le jeu vérifie le modèle local sur le port 18770. Il accepte un seul profil Qwen identifié 1,5B. L’identifiant et, quand il est disponible, le nombre de paramètres sont vérifiés. Si l’identification échoue, l’atelier attend. Le moteur de combat Godot garde son propre réseau de risque.

Alina part d’un terrain vide. Elle définit la taille, les positions, le décor, la mission, le but et les adversaires. Elle écrit ensuite les conditions de décision, une action par défaut, un profil et un talent pour un ou deux compagnons. Elle peut ensuite réviser la carte et les programmes. Les commandes ont une syntaxe vérifiée et s’exécutent dans le langage du jeu. Elles ne peuvent pas réécrire les scripts du moteur. Une carte peut être simple, imparfaite ou difficile à gagner.

Les cibles **B2** et **212** transmettent les décisions compatibles aux partenaires déjà présents dans le Temple, si **Mes compagnons → Activer l’atelier** est activé. Une cible **carte** reste dans la mission. Les talents, les points de vie et le décor de la mission restent propres à la carte. Dans le Temple, les décisions utilisent les capteurs disponibles, dont la vie d’Alina et la présence d’une menace. Les contrôles de tir, la distance de rappel et les modèles du duo restent en place. La pause et la désactivation rendent au duo ses règles précédentes.

Chaque essai est inscrit dans le journal local. Une position impossible peut être rapprochée d’une case libre. Alina reçoit ses dernières erreurs et retouches lors de l’essai suivant. Le jeu conserve le terrain intermédiaire après une fermeture. Une version en échec ne remplace jamais la dernière version validée. Après trois révisions refusées, Alina peut repartir sur un autre terrain. Un signalement sur la dernière version peut rouvrir la révision. L’apprentissage du studio passe par les retours du jeu et ses programmes sauvegardés. Les poids de Qwen restent inchangés.

## Vérifier le progrès

Chaque nouvelle version passe une simulation tactique sur copie de 12 tours maximum. Pour une révision, le studio compare trois façons de jouer sur l’ancienne et la nouvelle version. Le joueur simulé avance en tirant, tient sa position en tirant ou privilégie le déplacement. Une victoire perdue ou un joueur auparavant vivant qui meurt entraîne un refus. Le nombre de réussites figure dans **Journal** et les résultats détaillés dans **Exporter JSON → atelier131**. Ces essais ne modifient aucun compteur du joueur. Les changements de terrain peuvent aussi changer la difficulté.

Les simulations de référence de `tests/131/Combats.gd` reprennent une mission et la révision d’un talent générées par Qwen 1,5B sur profil vierge. Pour chaque paire, le terrain, les adversaires, le joueur et ses consignes sont identiques. Seul le talent change. Cinq rôles ennemis, quatre effectifs et trois façons de jouer donnent 60 paires par série.

| Test sur cette carte | Avant | Après |
| --- | ---: | ---: |
| Survivre 6 tours, groupes de 1 à 4 | 60/60 | 60/60 |
| Survivre 12 tours, groupes de 4, 8, 12 ou 16 | 42/60 | 50/60 |

Ce test synthétique mesure une révision sur une seule carte. Il ne prédit pas le taux de victoire dans les batailles du Temple.

Après trois refus du même poste, Alina vérifie six autres positions sur les côtés, la hauteur, les obstacles et les places occupées. Sur les 30 configurations fixes de `Parcours.gd`, 9 postes étaient accessibles avant et 23 après. Les cinq configurations entièrement fermées restent refusées. Quand Alina reste contre une paroi, elle essaie aussi une diagonale ou un retrait. Une direction sans progrès est pénalisée pour la suite de la session.

**Mémoire** distingue le compteur total, les fiches détaillées conservées et les décisions de garde ou d’assaut dont la conséquence est observable dans les 600 ms. La relecture des archives compatibles se fait hors combat, sans recompter les parties. Un bilan seul ne permet pas de retrouver une décision absente. Le gain du petit réseau mesure une variation de perte logarithmique pour le risque. Les brouillons de corrections de trajet conservent leur statut.

## Reprise du développement

- Point de départ vérifié sur la branche principale, 130L, commit `f784e9b`. Construire avec `python3 outils/131/build.py`. Le constructeur vérifie le ZIP précédent et produit `correctifs/131-Studio-Alina.zip`.
- Utiliser des copies importées du jeu et un profil Linux vierge différent par test. Le dépôt de mises à jour seul ne contient pas le jeu. `tests/129/Installation.gd` utilise le vrai programme d’installation avec le téléchargement remplacé par le ZIP local. Relancer le test après redémarrage du projet.
- Depuis une copie installée, employer par exemple `HOME="$(mktemp -d)" BANC_131=1 godot --headless -s /chemin/vers/tests/131/Banc.gd`. Vérifier le marqueur de succès et l’absence d’erreur Godot.
- `Menu` contrôle Guardian, STOP, les commandes et le mode local. `Banc` simule le relais, les mauvais profils, les erreurs, la reprise, les versions et l’export. `Duo` appelle les deux partenaires sur une scène minimale. `Parcours` utilise les routines du jeu avec des obstacles géométriques fixes. `Combats` exécute les 120 paires.
- `Modele` demande un vrai serveur llama.cpp local Qwen 2.5 1,5B sur 127.0.0.1, port 18770. Les sorties peuvent varier. `Memoire` accepte après `--` les chemins privés des exports Alina, du plus récent au plus ancien. Ne publier aucun export utilisateur.
- Le ZIP a été installé sur les deux variantes de lanceur. Les contrôles Godot ont été effectués sous Linux en mode sans affichage. Un essai sur appareil Android reste à faire.
