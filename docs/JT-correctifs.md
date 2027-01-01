# JT des correctifs · 136c

## 136c · Lire les essais et l’attente de Qwen

Dans **Mes compagnons → Ahsoka • Auto**, « Essais locaux actifs » indique que les recherches locales sont autorisées. Le bandeau indique aussi l’activité qui retarde Qwen et, le cas échéant, le délai minimal avant une nouvelle demande. Une analyse de combat, un avis tactique ou la lecture d’une série de compagnons peuvent par exemple réserver le modèle. Le délai ne garantit pas que la tâche précédente sera finie.

Le numéro de version compte les programmes retenus. La 136c conserve la sélection de la 136b et précise dans le journal quand le score reste identique, y compris si une variante de Qwen est retenue. Les entrées déjà enregistrées gardent leur libellé d’origine.

Le test tactique d’Ahsoka commence à 5, 8 et 11 mètres. Il vérifie aussi le rappel, le contournement et la couverture. À 112,62 points, l’écran affiche « plafond du test d’approche ». Plusieurs programmes peuvent atteindre cette note. Elle ne mesure ni les performances en combat réel ni la qualité des mouvements évaluée dans **École**.

### Contrôles de la 136c

Reconstruire avec `python3 outils/136c/build.py` depuis la racine. Installer `136c-Essais-Alina.zip` sur une copie de la 136b comme indiqué plus bas, puis rouvrir le projet. Copier les deux scripts de [tests/136c](../tests/136c) à la racine du projet de test et utiliser un profil temporaire distinct pour chacun.

```bash
TEST_DUO=1 XDG_DATA_HOME="$(mktemp -d)" godot --headless --fixed-fps 60 -s Attente.gd
TEST_DUO=1 XDG_DATA_HOME="$(mktemp -d)" godot --headless --fixed-fps 60 -s Scores.gd
```

Le premier test simule les tâches concurrentes et une réponse de chargement du modèle sans envoyer de requête. Le second vérifie les quinze couples vitesse et distance des trois approches, puis les égalités, les refus et le titre du journal. Les contrôles portent sur le laboratoire sous Linux. Ils ne mesurent pas la disponibilité du relais sur le téléphone ni les progrès en bataille.

## 136b · Apprendre avec les cartes en pause

Après la 136a, installe **Mise facile** et rouvre le projet sans enregistrer les anciens scripts. Vérifie **CHRONOS / 136b**. Garde **test map à Lina** en pause et ferme cette vue. Ouvre **Menu IA → Alina → Laboratoire → Mes compagnons → Ahsoka • Auto**. Hors combat, le premier programme validé remplace « En préparation ». Le **Journal des essais** montre aussi les propositions refusées.

- **Essais locaux actifs** confirme que les essais continuent sur l’appareil. Qwen est facultatif. Le bandeau précise par exemple si le relais Termux est sans association ou si sa connexion automatique est coupée.
- **Auto en pause** indique le premier blocage rencontré. Si le message indique « Atelier suspendu », reviens à **Mes compagnons → Activer l’atelier**. Si tu as suspendu les essais dans le panneau d’Ahsoka, touche **Reprendre auto**.
- La pause des cartes laisse fonctionner l’école commune et les essais légers d’Ahsoka en combat. Elle conserve le réglage des cartes et ne coupe plus une demande Qwen de l’école en cours. Les contrôles de Guardian, STOP, la veille, les protections thermiques et la déconnexion volontaire restent en place.

### Contrôles de la 136b

Exécuter `python3 outils/136b/build.py` depuis la racine du dépôt. Sur une copie importée de la 136a, utiliser [Installation.gd](../tests/129/Installation.gd) avec le dossier absolu de `correctifs` puis `136b-Ecole-Alina.zip` en arguments après `--`. Fermer puis relancer Godot. Copier les trois scripts de [tests/136b](../tests/136b) à la racine du projet de test. Utiliser uniquement des profils temporaires vierges, en réutilisant celui de Pause pour sa reprise.

```bash
export TEST_DUO=1
profils=$(mktemp -d)
XDG_DATA_HOME="$profils/pause" godot --headless --fixed-fps 60 -s Pause.gd
XDG_DATA_HOME="$profils/pause" godot --headless --fixed-fps 60 -s Pause.gd -- reprise
XDG_DATA_HOME="$profils/relais" godot --headless --fixed-fps 60 -s Relais.gd
XDG_DATA_HOME="$profils/terrain" godot --headless --fixed-fps 60 -s Terrain.gd
```

Sur des copies reconstituées du laboratoire sous Linux avec Godot 4.4.1 et 4.7.2, le lanceur installe le correctif une fois puis indique « Jeu à jour ». Les sept empreintes du journal concordent. Les contrôles du menu, de Guardian, des secours, du premier programme avec les cartes en pause, de la séance de mouvements, de la reprise, des motifs de suspension et de STOP ont réussi. Le relais utilise une réponse simulée. L’arène plane sans adversaires vérifie la présence d’Ahsoka et l’évaluation tactique. Les combats complets du Temple, le vrai modèle Termux et Android restent à vérifier.

## 136a · Essais en pleine partie

Après Mise facile, fermer et rouvrir le projet. Activer l’atelier des compagnons et le mode Libre ou Menaces dans le Temple. Dans **Mes compagnons → Ahsoka • Auto → Journal des essais**, chercher « Combat local ». Le journal garde les 24 dernières entrées. Les séances complètes du modèle 3D et les propositions Qwen reprennent hors combat. Les avis tactiques de Termux restent disponibles.

- En partie, Alina teste une variante locale d’Ahsoka à la fois, sur la vitesse d’approche ou la distance de déclenchement du sabre. Elle prépare puis évalue sur deux passages distincts du minuteur. Elle attend la fin de la frappe pour appliquer un réglage.
- Après au moins trois secondes, la cadence visée est de 15 s dès 20 FPS et de 30 s à 10–19 FPS. Sous 10 FPS ou après une image de plus de 120 ms, le prochain essai attend au moins deux secondes de retour au calme. La surchauffe, la suspension ou STOP interrompent les essais. Aucun rattrapage en rafale.
- Le banc existant vérifie les trois approches, la couverture, le rappel et le détour. Un score inférieur reste refusé. À égalité, une distance plus courte peut être retenue si elle aurait conservé tous les départs réussis observés (au moins un) et différé au moins deux ratés. Cette estimation sur les douze derniers arcs exploitables du réglage en cours ne prédit pas les touches futures.
- Les fenêtres interrompues sans résultat sont ignorées. Les impacts sont pris en compte immédiatement. Les échantillons de combat restent en mémoire. Les programmes et leur journal utilisent la sauvegarde de la 136 à la sortie du combat, à la suspension ou à la fermeture normale. Un arrêt brutal peut perdre les dernières modifications.
- Les règles générales d’Alina et les corrections manuelles sont inchangées.

Pour reconstruire, exécuter `python3 outils/136a/build.py` depuis la racine. Sur une copie importée avec Godot 4.4.1 et un profil de test vide, appliquer le ZIP après la 136. Copier `tests/136a/Combat.gd` à la racine du jeu et lancer `TEST_DUO=1 godot --headless --fixed-fps 60 -s Combat.gd -- Test188`, puis répéter avec `Test188Bis` et un autre profil. Ce test contrôle les scènes en injectant les FPS, des événements de frappe et une alerte thermique. Il ne mesure pas les performances sur Android.


## Mission 1 en test

Dans Mes compagnons → Ahsoka • Auto, vérifier que les essais sont actifs. Conserver l’autorisation de l’atelier et le relais associé pour Qwen. Fermer la vue des cartes. Les deux rotations indépendantes commencent par Ahsoka, Ahsoka, B2, Ahsoka, Ahsoka, 212. La création automatique de cartes, les essais de carte et l’import automatique de navette sont suspendus. Les tickets déjà transmis peuvent finir.

Hors combat, vérifier le journal des essais après 60 secondes et l’école de mouvement sur deux minutes. Le moteur génère des programmes dans les limites du langage de la 135. Un candidat refusé ne remplace pas le programme retenu. En combat Libre ou Menaces, contrôler la marche, les attaques et le soutien. Vérifier les avis tactiques Termux puis comparer les mesures au retour. Vérifier STOP, pause thermique, redémarrage et conservation des programmes. Aucun test Android réalisé ici.

## Retours du joueur à reproduire séparément

- Anakin arrive, reste bloqué et tombe sans utiliser ses pouvoirs. Enregistrer positions, cible, portée, visibilité et délais de chaque pouvoir. Rejouer l’encerclement et vérifier bulle, dégagement, projection d’un soldat contre un autre et attaques au sabre.
- À réception du dossier de navigation d’Alina, comparer les mêmes trajets avec et sans ses règles, sur les alliés puis le boss. Garder Alina inchangée. Mesurer temps immobile, gain de distance, collisions, détours et FPS.
- Les alliés restent groupés. Tester une dispersion vers des postes distincts pour gagner du terrain. Relever les refus de poste et la couverture.
- Rex demande une reproduction précise du défaut avant diagnostic.
- Canonniers de Taba, conserver les modèles réussis et isoler la panne d’intégration en partie. Navettes, reprendre le ticket existant de mise à l’échelle.

Ces points restent ouverts et ne sont pas inclus dans le correctif de planification.
