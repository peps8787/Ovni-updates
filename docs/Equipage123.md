# 123 · Navettes et équipages

La 123 s’installe directement sur **121s** avec Mise facile. Relancer le projet sans enregistrer les scripts déjà ouverts. Un menu historique peut toujours indiquer 121p. Pour confirmer l’installation, contrôler le fichier `.temple_modules/123-equipage-4e1a541617b8/journal.json` et le dossier `renfort123`.

La diffusion des versions 121t à 122 reste suspendue. La 123 ne les désinstalle pas d’une copie qui les aurait déjà reçues. Utiliser une base 121s restaurée dans ce cas. Le correctif ne réécrit ni les scripts du duel et des pouvoirs d’Anakin, ni les fichiers d’apprentissage d’Alina.

## En jeu

- Dans la bataille du Temple et la campagne complète d’Alina, le commandement conserve ses règles de renforts. Les pertes, une zone libre et les places disponibles déterminent l’arrivée du transport. Les réservations tiennent compte de la limite de 60 combattants actifs.
- Dans TEST 188 et TEST V188 bis, les deux appareils de flanc arrivent au début de la bataille. Une cabine contient au plus douze combattants à la fois. Sur les vols historiques à seize, les quatre suivants prennent les places libérées. Le rythme de la bataille régule les sorties en rappel.
- Sur Iska, le débarquement a lieu à Nacre. Sur TABA, les réservistes de la deuxième baie utilisent la navette secondaire. Dans le hangar autonome et le sauvetage d’Aélis, douze membres de la section de droite utilisent le second appareil. La navette d’évacuation de gauche reste disponible. Les visites sans bataille conservent leur fonctionnement.
- Jusqu’à deux soldats couvrent le groupe depuis la porte. Viser un combattant au blaster permet de l’éliminer à bord ou pendant la descente. Une perte parmi les soldats débarqués accélère la relève. Sans perte, les derniers tireurs rejoignent aussi le sol. Les pilotes fixes de la maquette restent décoratifs.
- Les transports utilisent les coques du projet, à une échelle de jeu augmentée de 22 % par rapport au réglage de la 122. Leurs maillages ne projettent pas d’ombres. Le terrain et l’éclairage global restent ceux de la 121s. [Crédits et conditions d’utilisation non commerciale](../outils/123/renfort123/Credits.txt).

## Essais

Godot 4.7.2 Linux sans rendu, profils isolés et copies de travail 121s reconstituées. Pour le banc classique, le plan du créateur a servi de PlanV10 et les deux compteurs de déplacement absents de la variante de Clone ont été initialisés à zéro. Ces adaptations locales ne font pas partie du ZIP. Aucun essai Android, aucune mesure de fluidité sur téléphone.

[Scripts de vérification](../tests/123/). Les essais du Temple passent par le menu. Ils simulent des pertes dans les modes à renforts conditionnels et maintiennent le joueur en vie. Les cartes à scénario utilisent leurs scènes avec progression accélérée jusqu’à la zone de combat et horloge simulée. La colonne « arrivés au sol » inclut le soldat ensuite éliminé pendant le test du Temple.

| Mode | Effectif du vol suivi | Éliminé à bord | Arrivés au sol |
|---|---:|---:|---:|
| Temple classique | 12 | 1 | 11 |
| Campagne complète | 12 | 1 | 11 |
| TEST 188 | 16 | 1 | 15 |
| TEST V188 bis | 16 | 1 | 15 |

Les quatre essais des baies ont vérifié le tir, une élimination à bord, une au sol, la relève et la fin du débarquement. Groupes de douze sur Iska, dans le hangar et sur le croiseur, de huit sur TABA. Les scénarios complémentaires couvrent les seize arrivées sans perte, le mode Statique, la pause, le détournement et l’explosion. Les tests de parcours et d’assaut ont été adaptés à la progression 121s. Résultats obtenus sur la copie mise à jour, 270 trajets sans blocage, deux vagues de 45 puis 50, réserve finie, victoire et défaite du duel bis. Le test d’écoute 121L passe également.

Les deux lanceurs local et Mise facile reconnaissent une installation déjà faite. Le test MiseFacile.gd simule la réponse du serveur et utilise le lecteur du jeu, le journal et les empreintes des dix-neuf fichiers. Lancer les tests sur une copie importée avec un profil jetable, par exemple `godot --headless --path COPIE --fixed-fps 60 -s CHEMIN_ABSOLU/tests/123/Temple.gd -- Test188Bis`. Les autres arguments pour ce test sont TempleV9, Campagne118 et Test188. Baies.gd accepte iska, taba, hangar et croiseur.

## Reconstruction

Depuis un répertoire de travail distinct, exécuter `python3 CHEMIN/outils/123/construire.py COPIE_121s OVNI-Navettes-122-Godot.zip 123-Equipage.zip` puis `python3 CHEMIN/outils/123/livrer.py`. Le premier script vérifie les modèles et les passages à remplacer avant de produire le module. Le second prépare la scène d’installation hors ligne.

SHA-256 du module distribué par Mise facile

`5f641897964e4b07442d7d95d219980ca98304c22ea9d8e04d3d53a7f9228a33`
