# 123m • Analyse des combats et corrections locales

Installer par Mise facile après 123h et rouvrir le projet Godot. Dans Menu IA, lorsque CHRONOS et le suivi des bugs sont actifs, la ligne **Analyse et corrections auto • ON** affiche le dernier bilan. Toucher la ligne pour suspendre ou reprendre. L’option démarre sur ON au premier lancement. Elle conserve ensuite le choix du joueur. Elle n’active ni CHRONOS ni Termux. STOP, Guardian, le mode privé et la suspension du suivi restent prioritaires.

L’extension ajoute un autoload et son script. Elle ne modifie aucun fichier d’origine. Les 40 derniers bilans de partie ou d’Alina et le suivi de l’essai restent dans `user://analyse123m.json`. Le jeu conserve ses propres sauvegardes. Une partie terminée fournit le résultat, la durée, la carte, les PV, les tirs disponibles, les éliminations de tous les camps et un bilan des victoires récentes sur cette carte. Les visites sont exclues.

Quand Alina combat, ses observations individuelles alimentent aussi le bilan tactique. Une observation sans durée ou sans choix, un suivi partiel, un bug marqué par le joueur ou une erreur détectée par le journal 123h empêchent son emploi pour cette nouvelle correction. Cela ne change pas les autres apprentissages déjà présents dans le jeu.

## Décision pour le prochain combat

- Chercher un problème présent lors du dernier combat et dans au moins deux des cinq observations valides récentes. Le jeu peut tester le contournement d’obstacles, la parade pendant l’assaut et la protection pendant l’arrivée des renforts.
- Comparer chaque option au comportement de référence dans le simulateur du jeu. Il faut un résultat favorable sur 40 cas puis 40 contrôles indépendants. Une simulation reste une approximation. Les essais avancent entre les parties, un groupe de quatre simulations par image. Une alerte thermique ou une mesure thermique indisponible sur Android suspend les essais.
- Passer par les modèles vérifiés, le compilateur et la sauvegarde du jeu. Au plus une correction à la fois. Préserver les décisions et brouillons existants. Une correction acceptée entre en jeu au combat suivant. Les résultats restent visibles dans les corrections d’Alina.
- Dès deux observations valides après application, retirer la correction automatique en cas de hausse des incidents par minute, de baisse du taux de victoire ou des PV moyens par rapport à la référence. Après cinq observations sans recul, la conserver. La difficulté et la carte peuvent varier. Le suivi indique une évolution observée sans prouver sa cause.
- L’arrêt des essais laisse en place les décisions déjà enregistrées. Leur retrait manuel reste possible dans le journal habituel. Le module ne corrige ni les erreurs de scripts ni les animations ou les performances du moteur.

## Vérification sur copies

Construire avec `python3 outils/123m/build.py` depuis la racine du dépôt. Utiliser un projet jetable à jour et un répertoire de données Godot isolé pour chaque essai. Les scripts de test se lancent avec `godot --headless --path PROJET --fixed-fps 60 -s CHEMIN_ABSOLU_DU_TEST -- ARGUMENT`. Vérifier les lignes OK et les erreurs, y compris si le moteur renvoie zéro.

- `tests/123m/Installer.gd` reçoit le chemin absolu du ZIP. Il simule la réponse du service et vérifie l’installation unique puis « Jeu à jour ». Relancer Godot après cette étape.
- `Auto.gd` avec `tout` puis, sur un autre profil, `protection`. Sur un troisième profil exécuter successivement `initial`, `reprise` et `off` en gardant les données. Ces scénarios injectent des observations contrôlées dans le système de mémoire et vérifient la compilation, le retrait et les protections.
- `Partie.gd` avec chaque entrée TempleV9, Campagne118, Test188, Test188Bis, Iska et Sauvetage. Le test ouvre le mode et provoque une fin de partie anticipée pour vérifier le décompte.
- `Guardian.gd` uniquement sur une copie dont le script d’autonomie ne correspond déjà plus à l’empreinte officielle. Le test vérifie l’absence d’activation et de modification.

Essais effectués sous Godot 4.7.2 sans affichage sur les bases 121s et 121y-bis avec la série 123 à 123L et les scripts d’autonomie officiels. Les performances Android restent à mesurer sur appareil.
