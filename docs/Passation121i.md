# JTOP · Passation au prochain Codex · Alina 121i

**État de départ — 121h publiée, 121i à réaliser.** Cette passation documente le travail préparatoire. Aucun détecteur 121i n’a encore été intégré, testé ou diffusé. La dernière demande du joueur confie l’implémentation au prochain Codex.

**But du joueur.** Permettre à Alina d’étudier le jeu de l’intérieur, hors ligne, sous contrôle humain. Repérer des collisions suspectes, des soldats bloqués et des soldats qui se relèvent « comme des pièces d’échecs ». Inclure les observations et les indices dans l’export personnel. Une alerte reste une hypothèse. Alina ne doit ni modifier la partie ni déclencher une réparation à partir de ces observations.

**Quatre demandes supplémentaires pour la 121i.** Ajouter une [liaison Termux activable en bataille](#7-réflexion-termux-en-bataille) et un [bouton Questions dans le dialogue](#8-questions-et-leçons-ciblées). Relier aussi [les décisions à leurs conséquences](#9-décisions-et-conséquences) et mesurer les changements de choix dans les deux exports. Aider Alina à [apprendre à apprendre](#10-apprendre-à-apprendre) et mesurer l’effet des leçons du joueur. Ces fonctions restent à développer. Les choix techniques proposés ci-dessous préservent le contrôle du joueur.

**Première tâche à la reprise.** Reproduire sur une copie de la 121h un arrêt volontaire, un vrai blocage et un relevé de soldat. Vérifier quels signaux distinguent ces cas avant de choisir des seuils. Garder les mesures de référence pour la comparaison avec la 121i.

## 1. Retrouver la bonne base

- Dépôt de diffusion [peps8787/Ovni-updates](https://github.com/peps8787/Ovni-updates), branche `main`. Les fichiers de ce dépôt sont des correctifs incrémentaux. Le jeu installé cumule les versions précédentes.
- Dernier changement du jeu étudié [3785b1a](https://github.com/peps8787/Ovni-updates/commit/3785b1a1a52f30b1a901f9338457c414813ecbcf). [Archive publique 121h](https://github.com/peps8787/Ovni-updates/releases/tag/maj-2fb5894422e5e809) et [copie du dépôt](../correctifs/121h-Alina.zip).
- Identifiant du manifeste `121h-termux-40f4b709659e`. SHA-256 du ZIP `2fb5894422e5e809beda1a699d1d2a2894bd556d3c4e84cc4aab6097bd7418e0`. La 121h dépend de `121g-relais-10e32a6c17b8`. Vérifier les nouvelles publications et la branche distante avant de choisir la dépendance et le nom du prochain paquet.
- Lire [les consignes du dépôt](../AGENTS.md) et [la procédure Guardian](Reprise109k.md). Sur une copie jetable du projet, rapprocher le menu chargé, les fichiers sur disque et `.temple_modules/121h-termux-40f4b709659e/journal.json`. Vérifier les entrées de `manifest.json` et leurs empreintes. Le titre du menu seul ne suffit pas.
- Si l’espace de travail précédent est encore disponible, les copies de test se nomment `hPublic` et `hPublicStd` dans `scratch/termux`. **Attention au banc reconstitué**. Sa variante de `characters/Clone.gd` remplace `pas_appui` par une fonction qui retourne toujours faux. Comparer à la vraie version installée avant de conclure sur l’équilibre, les chutes ou les animations. Ne jamais distribuer les fichiers de ce banc.

## 2. Journal des acquis à conserver

| Version | Fonction acquise et témoin à rejouer |
| --- | --- |
| [109t](Alina109t.md), [109u](Alina109u.md), [117](Alina117.md) | Le B2 reçoit des règles limitées, des essais et des validations. Le B2 et le soldat 212 accompagnent Alina autonome au Temple. `Partenaire117.gd` peut réutiliser une règle B2 active, validée et réussie si aucune règle de compagnon applicable ne prime. |
| 118 et 119 | Campagne, observation locale, TEST 188 et atelier. Vérifier chaque mode séparément. Ne pas supposer que les unités ont toutes le même squelette. |
| [120](Alina120.md) · `8c1b894` | Réseau de base 13 → 8 → 1, poids initiaux, mémoire locale et exemples. La sauvegarde `user://neurones_alina.json` doit rester lisible. |
| [121](Alina121.md) · `01f04d3` | Estimation des risques pour cinq actions, choix de trajectoire, cible, attaque, parade, repli et formation. Observation individuelle de Rex. Les ordres du joueur restent prioritaires. |
| [121b](Alina121b.md) · `45bf504` | Alina observe l’escouade de Rex et peut reprendre six tactiques avec ses propres soldats. Contrôler les leçons, revers et reprises avec **Bilan Rex** et [Escouade.gd](../tests/121b/Escouade.gd). |
| [121c](Alina121c.md) · `dbc2095` | Migration des références des corrections, mémoire protégée, export local et téléphone, copie de secours. L’historique des combats alimente une estimation distincte de l’expérience directe. |
| [121d](../tests/121d/Pilote.gd) · `e16713e` et [121e](../outils/121e/README.md) · `e168e5b` | Mesures du pilote et apprentissage différé. Distinguer consultation, écart de classement, changement de décision et résultat confirmé. Conserver `cerveau121c.direct121e`, les empreintes des poids et les observations de Rex. |
| [121f](../outils/121f/README.md) · `8890521` | Innovation consultative et maintien de la pause manuelle. Une idée retenue reste à examiner. Conserver `innovation121f` et les [contrôles de pause](../tests/121f/Pause.gd). |
| [121g](Alina121g.md) · `ef4c93c` | Vérification du relais, relecture des leçons, réparation manuelle protégée de `Experience121c.gd`. |
| [121h](Alina121h.md) · `3785b1a` | **Réactiver tout** contrôle le relais signé 18771 puis le modèle 18770. Dialogue, code, nouveaux projets 3D, reprise du ticket d’analyse, file B2, séries de compagnons. Ancien relais compatible au premier plan. Le salon privé garde son choix séparé. |

### Vérifications réellement effectuées sur la 121h

- Sous Linux, Godot 4.4.1 et 4.8 ont installé la 121h depuis la 121g avec les deux lanceurs de test. L’archive publique correspondait au ZIP local. Les dix entrées, les sauvegardes, le journal et la relance ont été contrôlés.
- Sous Godot 4.8, relecture des leçons de code et de Rex, restauration sur copies jetables de Diagnostic47, Atelier109, Recherche109c, Autonomie107 et Experience121c. Dans le scénario contrôlé TempleV9, une dispersion observée et une reprise par Alina. Le B2 et le 212 sont apparus sans relais. Une fiche B2 de test déjà validée a changé le comportement du B2 de « suivre » à « observer ».
- [Tests du relais](../tests/121h/relais.py) avec vrais relais Python locaux et **modèle simulé**. Une seule analyse pour le ticket repris, deux fiches B2, trois essais de compagnons, dialogue, code et studio. Contrôles de STOP, désactivation, mode Sans modèle, chaleur simulée, signature refusée, relais absent et modèle indisponible ou en chargement.
- Ces essais ne mesurent ni le taux de victoire, ni la qualité du modèle sur téléphone, ni les performances Android. Les trois anomalies signalées par le joueur restent à reproduire dans les conditions réelles.

## 3. Ce que la lecture du code a révélé

Les chemins ci-dessous sont relatifs au projet Godot installé. Les numéros de ligne sont des repères de la copie étudiée. Retrouver les fonctions par leur nom si les fichiers ont évolué.

| Signal | Où regarder | Erreur à éviter |
| --- | --- | --- |
| Cycle de bataille | `ovni/Diagnostic47.gd`, `initialiser109`, `_physics_process` vers 444, `liberer70`, `arreter109`. `ovni/Atelier109.gd`, `observer_s` et `conclure` | Le retour anticipé sur `presence70()` saute l’initialisation quand Alina est déjà présente. Placer l’échantillonnage récurrent dans le chemin réellement exécuté pendant la bataille. |
| Déplacement | `characters/Commandement.gd`, `put` et `destination`. `powers/Actions.gd`, `move_guard`. `play/Operation.gd`, `command_goal`. `play/HallGuard.gd`, `tick` | L’ordre théorique peut être remplacé. Une unité qui attend à son poste ou qui tient sa position n’est pas bloquée. L’intérieur et le parvis suivent des chemins différents. |
| Contacts | `characters/Clone.gd`, `create_proxy`, `hit_centres`. `ovni/Duo117.gd`, `noter_contact`. `play/Operation.gd`, `blocked` | Un simple contact est normal. Distinguer décor, unités et étages. Certains appels de lecture apparente incrémentent des compteurs de performance. Privilégier les données déjà disponibles. |
| Relevé | `characters/Clone.gd`, `_physics_process` vers 663, `recover` vers 763, `_process` vers 396. `physics/Pantin.gd`, `LIMBS` | `recover` replace la racine, rattache les morceaux et lance une interpolation avec `rising` et `rise_from`. Un saut de la racine seul ne prouve pas un défaut visuel. Mesurer aussi la tête, le bassin, le torse et les jambes en coordonnées mondiales. |
| Réparations existantes | `ovni/Atelier109.gd`, `panneau_w`, `autoriser_w`, `physique_w`, `separer_w` | Ces fonctions peuvent déplacer un garde ou changer une collision après autorisation. **Ne jamais les activer depuis l’observateur.** Conserver les choix manuels existants et indiquer si une intervention a pu influencer la mesure. |

## 4. Plan proposé pour la 121i

Les choix techniques ci-dessous restent à valider sur le jeu. Aucun seuil n’est établi à ce stade.

1. **Isoler l’observation.** Utiliser un module sous Guardian qui reçoit des mesures et produit des fiches locales. Aucun ordre, déplacement, changement de collision, animation, modification de script ou entraînement du pilote à partir d’une suspicion. Aucun appel réseau. Les seuls écrits propres à cette fonction sont son journal de diagnostic, ses références statistiques et l’export demandé.
2. **Suivre une même unité dans le temps.** Distinguer session, combat, scène et apparition de l’unité. Vider les comparaisons lors des pauses, interruptions, changements de scène, réapparitions et grands intervalles sans mesure. Écarter les morts, unités suspendues, contrôlées, transportées, en déploiement ou hors simulation selon le détecteur.
3. **Apprendre des références locales.** Commencer par des règles explicables. Mesurer les durées et amplitudes des séquences normales par famille d’unité et contexte. Conserver effectif, dispersion, version et seuil utilisé. Comparer sur des combats distincts. Avec trop peu d’exemples ou des articulations invisibles, signaler « données insuffisantes ». Un cas fréquent peut aussi correspondre à un défaut récurrent.
4. **Limiter la charge.** Échantillonner les troupes par lots, accélérer temporairement sur les transitions de pose, éviter les comparaisons de toutes les paires à chaque image. Mesurer temps CPU, mémoire, unités couvertes et observations manquées. Regrouper les alertes répétées du même épisode avec début, fin et nombre de relevés.
5. **Restituer les preuves.** Dans le Laboratoire, prévoir un résumé lisible, un accès aux fiches et la possibilité de suspendre l’observation. Aucun bouton d’application automatique. Conserver le fonctionnement du reste de l’IA quand l’observateur est arrêté.

### Cas à provoquer et témoins à comparer

| Famille | Cas suspect à reproduire sur copie | Témoins qui doivent rester silencieux |
| --- | --- | --- |
| Collision | Deux volumes restent imbriqués, un corps pénètre un obstacle ou traverse une paroi confirmée. Relever les points, le type d’obstacle, l’écart et la durée. | Croisement bref, simple proximité, autre étage, passage dans une porte ouverte, projection autorisée. |
| Soldat bloqué | Ordre de marche stable, destination encore éloignée et progression négligeable malgré des tentatives. Relever trajet, distance restante, tentatives et contacts. | Garde volontaire, tir à l’arrêt, destination atteinte, ordre remplacé, attente en formation, pause ou immobilisation imposée. |
| Relevé | Du sol à debout en un saut ou rotation de tout le corps avec très peu de flexion relative. Distinguer le survivant qui reste au sol sans amorcer de relevé. | Relevé articulé, cadavre, suspension, chute en cours, changement de niveau de détail, perte de plusieurs images. |

Pour chaque famille, comparer les alertes aux scènes annotées par un humain. Compter les détections justes, les fausses alertes, les cas manqués et les épisodes non mesurables. Conserver un scénario inédit pour vérifier le transfert à une autre mission.

## 5. Export, contrôle et reprise

- **Export complet.** Suivre les deux chemins de `Atelier109.gd` — `agir("export")` vers `Memoire109.exporter` et `donnees_tel` vers `exporter_vers121c`. Une option est d’ajouter `cerveau121c.observation121i` aux deux, sans changer les champs historiques. Prévoir aussi le cas où le réseau ou la mémoire est indisponible. Garder la récupération de secours utilisable.
- **Incidents.** `Journal109s.gd` filtre les types et les mesures autorisés. Vérifier `Rapport109s.gd` et `VueIncidents109s.gd` avant d’y raccorder les fiches. Une annexe séparée évite de confondre ces observations avec les erreurs qui alimentent les corrections. Tester la relecture du JSON final sur le téléphone et localement.
- **Contenu proposé.** Version de la méthode, session et combat, zone, unité et type, temps de simulation, échantillons avant et après, positions, intention connue, état physique, mesure, unité de mesure, référence apprise, seuil, cause supposée, explication, récurrences, pauses et pertes. Indiquer clairement tout export incomplet. Vérifier les limites de taille, les écritures interrompues, la sauvegarde précédente et la déduplication après relance. Aucun code privé, message personnel ou export de joueur dans Git.
- **Thermique et cycle de vie.** `Diagnostic47.niveau109()` fournit un niveau Android de 0 à 6, ou −1 si indisponible. Ce nombre ne représente pas des degrés. `Atelier109.surchauffe()` suspend à partir de 2 ou si la sonde Android manque. Conserver ces protections. Espacer les lectures, suspendre les relevés coûteux et marquer les trous de mesure. Comparer avec `Performances116.gd`. Respecter STOP, Menu IA OFF, Guardian, la pause volontaire, la veille et le retour au premier plan. Aucune reconnexion Termux nécessaire à l’observation.
- **Intégrité.** Repartir du [constructeur 121h](../outils/121h/build.py) et du manifeste réel. Déclarer les scripts surveillés dans `SCRIPTS70`, charger le module par `script70`, recalculer la paire Diagnostic47 / Atelier109 et ses copies. Examiner `AtelierSecours109k`, `RechercheSecours109g` et `Secours109`, notamment les indices de versions et la preuve des journaux 121d et 121g pour Experience121c. Tester la réparation manuelle et le refus d’une copie ou d’un journal altéré. Ne jamais désactiver Guardian.

## 6. Avant toute future diffusion

- [ ] Démontrer que l’observateur n’écrit dans aucun acteur, ordre, poids du pilote, décor ou permission. Comparer des séquences déterministes avec et sans observation. Distinguer les changements normaux dus au jeu.
- [ ] Tester les cas positifs et négatifs au Temple, puis vérifier la couverture réelle en campagne et dans TEST 188. Documenter les limites des unités simplifiées et contrôler visuellement les relevés sur une version fidèle.
- [ ] Vérifier les deux exports hors ligne, les compteurs après redémarrage, la pause, la chaleur, l’absence de sonde Android, STOP et le verrou Guardian. Rejouer [mémoire](../tests/121g/Memoire.gd), [secours](../tests/121g/SecoursG.gd), [Rex](../tests/121b/Escouade.gd) et [Termux](../tests/121h/Reconnexion.gd) sur profils jetables.
- [ ] Tester [Mise facile](../tests/121/MiseFacile.gd) avec l’ancien menu 121h encore en mémoire, puis [la relance](../tests/121/Relance.gd) dans un nouveau processus. Vérifier les deux lanceurs, Guardian, le journal, les copies de secours et la conservation des données. Distinguer les essais Linux des essais sur Android.
- [ ] Lors de la mission de publication, vérifier le ZIP, son empreinte et son installation depuis le flux public. Le [workflow de diffusion](../.github/workflows/publier.yml) réagit aux changements de `correctifs/*.zip` sur `main`. Cette passation seule ne publie aucune version du jeu.

## 7. Réflexion Termux en bataille

**Demande du joueur.** Relier les évaluations du pilote neuronal et la situation tactique au modèle local de Termux. Pouvoir activer et désactiver cette liaison dans le jeu, puis voir ce qui change après une première et une deuxième bataille.

### Commande et comportement proposés

- Ajouter dans le menu IA accessible en bataille un bouton **Réflexion Termux · OFF / ON**, initialement OFF. Afficher l’état réel du service, y compris « indisponible », « en attente » ou « pause thermique ». Distinguer ce bouton de **Réactiver tout** en 121h. La reconnexion du relais ne doit pas activer l’expérience à l’insu du joueur.
- **OFF** conserve le pilote local, les leçons de Rex et les autres usages de Termux. Aucune nouvelle demande tactique. Annuler la demande tactique en cours et ignorer les réponses tardives, même après un retour sur ON. Garder la session Termux et l’association existantes.
- **ON** vérifie les services locaux existants. Sur un événement pertinent, transmettre un résumé borné des risques évalués, du choix local, de l’objectif, des observations et des précédents pertinents. Garder l’observateur physique indépendant et hors réseau. Exclure conversations privées, clés et fichiers bruts. Limiter la fréquence et les demandes simultanées. La simulation ne doit jamais attendre le modèle.
- Pour cette première expérience, Alina peut afficher un avis motivé, signaler un risque au joueur ou formuler une question. Montrer la décision locale et l’avis séparément. Aucun ordre exécuté par Termux, aucune écriture directe dans les poids, les scripts ou la scène. Si la situation a changé, écarter l’avis et compter le motif. Une explication générée ne prouve pas ce qui a causé une décision.
- Raccorder le contrôle à STOP, Guardian, la chauffe et la pause. Sur panne ou délai dépassé, continuer localement. Vérifier les conflits avec les autres usages du modèle 18770. Repartir du contrôle de disponibilité de 121h et de la télémétrie de 121e. Le bouton du salon privé reste indépendant.

### Bilan après chaque bataille

Proposer **Laboratoire → Mes progrès → Comparer les batailles**. Après la première bataille, afficher une référence. Après la deuxième, afficher les deux bilans côte à côte et leurs écarts, même si les deux batailles étaient sur ON. Séparer les périodes d’une bataille où le joueur a changé de mode et la marquer « mixte ».

Inclure dans les deux exports personnels les éléments suivants, sous une rubrique versionnée distincte du journal physique.

| À comparer | Mesures à enregistrer |
| --- | --- |
| Conditions | Identifiant du combat, scène, durée, difficulté si disponible, état demandé et effectif, changements horodatés, temps réellement connecté, modèle si connu |
| Réactions | Événement, risques estimés, action locale avant la réponse, avis et justification courte, délai, avis affiché ou ignoré, action réellement observée ensuite, résultat mesurable ou inconnu |
| Évolution | Évaluations, écarts, replis, dégâts et pertes rapportés à la durée, leçons apprises et réutilisées, empreintes des poids avant et après, incidents et questions nouvelles |
| Coût | FPS, temps physique, niveau thermique, interruptions, délais dépassés et réponses périmées |

**Essai témoin.** Comparer OFF puis ON sur une même mission avec deux copies du même profil initial. Refaire en ordre inverse. À part, enchaîner deux parties sur le même profil pour mesurer ce qui persiste. Deux batailles donnent un premier constat. La progression du joueur, les événements aléatoires et les leçons reçues peuvent aussi expliquer les écarts. Ne pas attribuer automatiquement un changement à Termux.

## 8. Questions et leçons ciblées

**Demande du joueur.** Dans le dialogue, un petit bouton **Questions** ouvre les questions qu’Alina souhaite poser au joueur. Le joueur peut lui enseigner précisément ce qui lui manque, notamment en programmation.

1. Partir d’une difficulté identifiable, comme un test échoué, une incohérence entre deux essais ou une notion de code absente des leçons. Rattacher la question à l’événement. Regrouper les doublons. Sans question pertinente, afficher un état vide. Ne pas interrompre la bataille.
2. Présenter **Ce que j’ai observé**, **Ce que je ne comprends pas** et **Ma question**. Exemple fictif — « Le garde a un ordre de marche mais sa position ne change pas. En GDScript, comment vérifier s’il est bloqué contre un mur ou si son ordre a été annulé ? »
3. Proposer **Donner une leçon**, **Plus tard** et **Écarter**. Accepter une explication ou un extrait de code. Permettre au joueur de relire, corriger ou retirer la leçon. Réutiliser les contrôles du carnet de code dans `Diagnostic47.gd` autour de `memoriser85` et `lire84`. Aucun code fourni ou généré ne doit être exécuté automatiquement.
4. Conserver localement le lien entre question, réponse, contexte et sujet. À la prochaine difficulté comparable, retrouver la leçon et permettre à Alina de reformuler ce qu’elle en a compris. Distinguer **réponse reçue**, **leçon réutilisée** et **résultat vérifié**. La mémorisation d’un exemple ne réentraîne pas le modèle de langage.
5. Garder les questions et les leçons accessibles sans Termux. Proposer des questions formulées localement à partir des événements quand le modèle est indisponible. Exporter les identifiants, sujets, statuts, réutilisations et résultats, en excluant les secrets et les messages privés. Laisser au joueur le choix d’inclure ses extraits de code.

### Contrôles supplémentaires avant diffusion

- [ ] OFF, ON, OFF pendant une réponse, ON de nouveau, puis changement de bataille. Vérifier l’absence de réponse périmée et de demande tactique en mode OFF. Tester STOP, chauffe, absence du modèle et pause sans perturber le B2 ni les analyses.
- [ ] Rejouer deux combats comparables puis un combat mixte. Rapprocher les valeurs à l’écran et les JSON après relance. Distinguer absence de différence, absence de données et service indisponible.
- [ ] Provoquer une question de code, la différer, y répondre, relancer et retrouver la leçon dans un cas proche. Vérifier la déduplication, le retrait, la confidentialité et l’absence d’exécution. Contrôler que les questions restent accessibles quand la liaison tactique est coupée.

La modélisation de scènes et les corrections automatiques ne font pas partie de cette expérience.

## 9. Décisions et conséquences

**Demande du joueur pour la 121i.** Apprendre à rattacher une réussite ou une perte à la décision qui a pu y contribuer, même si le résultat arrive plus tard. Pouvoir suivre dans l’export ce qui change ensuite dans les évaluations et les choix d’Alina. Cette expérience doit fonctionner aussi avec Réflexion Termux OFF.

### Suivre un épisode de bout en bout

1. **Avant la décision**, identifier la session, le combat, le moment, les unités et l’objectif. Conserver les entrées pertinentes du pilote, les options permises, leurs risques et scores, le choix proposé, l’ordre effectivement exécuté et son origine. Distinguer initiative d’Alina, ordre du joueur et avis de Termux.
2. **Après l’action**, relever les événements immédiats et différés avec leur délai. Séparer PV perdus ou préservés, soldats touchés ou perdus, progression vers l’objectif et issue de la bataille. Une victoire n’implique pas que chaque ordre était bon. Une absence de données n’est pas une réussite.
3. **Attribuer avec prudence.** Relier chaque événement aux décisions candidates par identifiants, destinataires et chronologie. Définir et tester une durée de suivi selon le type d’action. Vérifier si l’ordre a été suivi, remplacé ou interrompu. Documenter les explications concurrentes, notamment collision, intervention du joueur, autre ordre ou nouvelle menace. Classer le lien comme étayé, ambigu ou non attribuable et conserver les indices. Ne jamais pénaliser automatiquement le dernier ordre donné.
4. **Apprendre sous contrôle.** Partir de la file différée de `NeuronesAlina.gd`, des résultats de `Autonomie107.gd` et du suivi collectif de `EcoleRex121b.gd`. Tester d’abord sur copie. Seuls les résultats suffisamment étayés peuvent alimenter une mise à jour bornée de l’apprentissage local. Empêcher le double comptage avec le suivi existant, la relecture historique et la reprise après interruption. Les suspicions physiques, les avis de Termux et les cas ambigus restent consultatifs. Aucune modification autonome des scripts, de la scène, des permissions ou de Guardian.
5. **Comparer à situation identique.** Sur copie, réévaluer les mêmes options avec les mêmes entrées avant et après l’apprentissage, sans exécuter une seconde action ni réentraîner le modèle. Mesurer les écarts de risque, de classement et de choix. Puis relever la prochaine situation comparable réellement rencontrée, y compris dans une autre bataille. Signaler si elle ne se présente jamais.

### Traces à retrouver dans les exports local et téléphone

Proposition de rubrique versionnée `cerveau121c.consequences121i`, reliée à `direct121e` et au bilan de la section 7. Conserver les données de l’épisode, le lien proposé et ses limites, l’évolution des scores par option, les empreintes des poids avant et après, la mise à jour appliquée ou le motif d’abstention, puis l’identifiant du prochain choix comparable. Distinguer **risque révisé**, **choix modifié** et **meilleur résultat observé**. Une explication rédigée après coup ou une empreinte différente ne suffit pas à démontrer une amélioration.

**Exemple fictif.** Alina ordonne une avance. Trente secondes plus tard, trois soldats sont perdus. Si le joueur a changé leur destination entre-temps, garder les pertes dans le journal et signaler l’attribution incertaine. Dans un autre essai où le lien est étayé, vérifier si le risque estimé de l’avance évolue et si cette variation suffit à faire préférer la couverture.

### Vérifications à transmettre avec les résultats

- [ ] Tester succès, perte immédiate, conséquence retardée, ordre annulé, obstacle, décisions concurrentes et fin de partie sans observation complète. Vérifier l’absence de double apprentissage après relance.
- [ ] Comparer sur profils identiques une version témoin sans ce nouvel apprentissage et une version avec lui. Garder Termux dans le même état, puis refaire l’expérience dans l’autre état. Comparer plusieurs scénarios, dont une mission inédite.
- [ ] Retrouver la même chaîne d’événements dans les deux JSON et le bilan de bataille. Tester aussi les cas où le score change sans modifier le choix et où aucune évolution n’est mesurable.

## 10. Apprendre à apprendre

**Demande du joueur pour la 121i.** Alina doit repérer ce qui lui pose problème, demander une leçon ciblée et vérifier si elle réussit mieux ensuite. Relier le bouton **Questions** de la section 8 aux résultats de la section 9. Garder cette boucle accessible hors ligne, même avec Réflexion Termux OFF.

### De la lacune à la prochaine leçon

1. **Repérer une difficulté.** Regrouper les essais comparables par compétence. Compter les erreurs récurrentes, les réussites et les occasions de pratiquer. Distinguer une lacune probable d’un défaut du jeu, d’une donnée absente ou d’un épisode ambigu. Afficher les exemples qui justifient la question et permettre au joueur de corriger le diagnostic.
2. **Choisir quoi apprendre.** Classer les difficultés selon leur fréquence, leurs conséquences et la solidité des observations. Poser une question précise sur la difficulté prioritaire. Avant la réponse, conserver une mesure de départ et définir un critère de réussite vérifiable, indépendant de l’avis d’Alina.
3. **Essayer la leçon.** Identifier chaque version de la réponse du joueur et sa méthode pédagogique (explication, exemple, contre-exemple, exercice). Distinguer une leçon enregistrée, retrouvée, réellement appliquée et évaluée. Relier les essais à la version utilisée. Aucun code reçu ne s’exécute automatiquement.
4. **Vérifier le progrès.** Comparer les résultats avant et après sur des cas de difficulté similaire. Réserver un exercice inédit pour le transfert et refaire un essai à distance après relance pour la rétention. Vérifier aussi qu’une compétence déjà acquise ne régresse pas. Ne jamais compter une simple reformulation comme réussite.
5. **Adapter la suite.** Si l’erreur persiste après une explication, demander par exemple un contre-exemple sur le point encore mal compris. Si une méthode aide régulièrement pour cette compétence, la proposer en priorité en expliquant les résultats observés. Si le progrès se maintient, espacer les révisions. Le joueur peut modifier, refuser ou retirer une leçon. Ne pas changer les scripts, les autorisations ou les poids du pilote sur cette seule base.

### Vérification dans les deux exports

Prévoir une rubrique versionnée, par exemple `cerveau121c.lecons121i`, identique dans les JSON local et téléphone. Pour chaque compétence, conserver les identifiants de lacune, question, leçon, version, décision et essais, la méthode, les contextes et le mode Termux. Exclure les secrets et respecter le choix du joueur concernant les extraits de code.

Afficher dans **Mes progrès** et exporter les réussites sur le total des essais évaluables, les erreurs, les exclusions motivées, l’écart avant/après, les résultats sur cas inédits et différés, et la prochaine révision proposée. Séparer **progrès observé**, **stable**, **régression** et **données insuffisantes**. Documenter les seuils et le nombre minimal d’essais. Sans occasion comparable, laisser le résultat inconnu.

**Exemple fictif.** Alina confond un garde volontairement immobile avec un soldat bloqué. Le joueur lui apprend à vérifier si un ordre de marche reste actif. Sur deux séries comparables, elle passe de 6 à 9 diagnostics corrects sur 10. Vérifier séparément les fausses alertes et les blocages manqués, puis tester un couloir inconnu. Pour isoler l’effet de la leçon, rejouer les mêmes cas sur deux copies du profil initial, avec et sans cette leçon, à réglages et mode Termux identiques. Une hausse brute peut aussi venir de la pratique.

### Tests attendus

- [ ] Relier une erreur récurrente à une question puis à une leçon. Vérifier que la méthode proposée change si la première échoue et que le motif figure dans les exports.
- [ ] Tester réussite, stagnation, régression, absence d’essai, succès limité à l’exemple enseigné et oubli après relance. Comparer les deux JSON au bilan affiché.
- [ ] Modifier puis retirer une leçon. Vérifier la séparation des versions, l’absence de double comptage après reprise et la non-réutilisation du contenu retiré.
