# Ahsoka et l’atelier des compagnons

Lance **Mise facile**, puis ferme et rouvre le projet Godot sans enregistrer les anciens scripts. La version **CHRONOS / 134** inclut les deux correctifs. Si la 133 a déjà été installée manuellement, elle garde son identifiant et Mise facile passe directement à la 134.

## Voir Alina travailler

Active Alina. Entre deux combats, ouvre **Menu IA → Alina → Laboratoire → Mes compagnons → Ahsoka • Auto**. Si tu avais suspendu l’atelier des compagnons, touche **Activer l’atelier** dans Mes compagnons.

- Choisis **Ahsoka**, **B2** ou **212**. Le modèle montre les mouvements en boucle. **Rejouer** revient au début de la démonstration et **Tourner** change l’angle de vue.
- **Programme** indique l’origine et la version retenue. Les règles se lisent de haut en bas. La première condition satisfaite donne la consigne.
- **Journal des essais** conserve les 24 derniers événements, y compris les refus. Les distances du banc de simulation et les résultats enregistrés dans le Temple apparaissent séparément.
- **Suspendre auto** rend les décisions aux comportements précédents, dont l’accompagnement de base d’Ahsoka. **STOP** coupe Alina. Les ordres du joueur, Guardian et la pause restent prioritaires.

## Ce que décide Alina

L’atelier est automatique par défaut. Hors combat, le calcul local forme douze variantes par recherche, les compare, puis reprend un compagnon à tour de rôle toutes les 30 secondes. Si le relais Termux et le studio sont actifs, le créneau de génération en arrière-plan peut aussi interroger Qwen 1,5B sur le programme en cours, les résultats des essais et les compteurs du Temple. Il laisse la priorité aux créations demandées par le joueur. Le délai minimum entre deux demandes pour les compagnons est de deux minutes.

Alina programme les priorités, les distances, le côté de l’approche, la vitesse, le geste et la cadence dans un langage limité aux actions du jeu. Godot exécute les mouvements, les collisions, les dégâts et les contrôles de visibilité. Aucun script généré n’est exécuté. Il faut atteindre trois cibles simulées et réussir les contrôles de rappel, d’obstacle et de secours. Une proposition moins bien notée est refusée. Une proposition différente de Qwen à égalité peut être retenue. Les programmes et mesures sont conservés dans `user://compagnons134.json`.

Dans **TEST 188** et **TEST V188 bis**, choisis **Libre** ou **Menaces** et commence à te déplacer pour engager le combat.

- Ahsoka avance sur la menace d’Alina, frappe au contact avec ses sabres et peut intercepter les tirs. Quand Alina a assez de vie et d’énergie, un appui visible peut faire pencher sa décision vers l’assaut. Les actions observées et les résultats confirmés alimentent sa mémoire tactique. Une retraite nécessaire reste possible.
- B2 et 212 avancent, se décalent si le tir est bloqué et tirent à portée. Chacun peut rendre jusqu’à 7 PV à Alina à moins de 2,35 m, avec cinq secondes de récupération. Un allié entre le tireur et sa cible peut empêcher le tir.
- Dans les cartes d’Alina, les ordres **approcher** et **tirer** enchaînent déplacement et tir à portée. **Soigner** permet de rejoindre un partenaire blessé et de lui rendre un PV par tour. **Attendre** est conservé.

## Construction et vérification

Le modèle fourni pour le projet, `[XP]Ahsoka_Model.glb`, a été adapté pour le Temple avec un squelette de 22 os, des poids réaffectés, des textures intégrées et deux sabres animés. Seule la version de jeu est incluse dans le paquet 133. Le constructeur peut réutiliser cette ressource directement depuis le ZIP.

```sh
python3 outils/133/build.py correctifs/133-Ahsoka.zip
python3 outils/134/build.py
```

Travailler sur une copie importée avec un profil utilisateur temporaire vide. Le banc `tests/129/Installation.gd` remplace le téléchargement par les ZIP locaux et utilise l’installateur du jeu. Relancer le projet avant les autres essais.

Avec `TEST_DUO=1`, lancer les scènes de test par `godot --headless --fixed-fps 60 -s CHEMIN_ABSOLU_DU_TEST` depuis la copie du jeu. Pour les deux essais de bataille, ajouter `-- Test188` puis répéter avec `-- Test188Bis`.

- `tests/133/Duo.gd` vérifie dans un scénario contrôlé le passage du repli à l’assaut avec appui, le maintien du repli en danger et la relecture d’une leçon.
- `tests/134/Combat.gd` mesure les déplacements, les impacts sur des cibles placées pour l’essai, le refus de tirer à travers le partenaire, les soins et l’arrêt.
- `tests/134/Menu.gd` ouvre les trois aperçus, suspend et reprend le mode automatique, rejette une proposition invalide, recharge le carnet et contrôle STOP.
- `tests/134/Cartes.gd` vérifie les ordres de mission et la validation du soin.
- `tests/134/Qwen.gd` utilise directement un serveur de test Qwen 1,5B compatible llama.cpp sur le port local 18770. Ce test se lance sans cadence fixe. Il vérifie la génération et le traitement des propositions, sans simuler l’association d’un téléphone à Termux.
