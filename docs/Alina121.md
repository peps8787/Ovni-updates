# Alina 121 • Pilotage neuronal et apprentissage auprès de Rex

Depuis la 120, touche **Mise facile**, puis ferme et rouvre le projet sans enregistrer les anciens scripts. Vérifie **CHRONOS 121** et **Menu IA ON**. Une préférence active est reprise au démarrage si Guardian le permet. Si tu avais arrêté Alina, réactive-la dans le menu. STOP, la déconnexion volontaire et tes ordres restent prioritaires. L’apprentissage est local et fonctionne sans Termux.

## Apprendre de Rex

En combat, Alina observe automatiquement Rex lorsqu’il est allié, visible, à 30 m ou moins et libre de ses mouvements. Laisse-le exécuter ses propres ordres.

* **Observer Rex pour apprendre** demande aussi à Alina de l’accompagner. Rex garde son commandement.
* **Bilan Rex** donne les progressions et les revers enregistrés. **Libre** met fin à l’escorte. L’observation de proximité continue.
* **Laboratoire → Mes progrès** affiche le bilan et les dernières décisions du réseau. Les compteurs de Rex sont conservés entre les parties. Les derniers choix affichés concernent la session en cours.

Alina compare deux observations espacées d’environ une seconde, pour le même ordre et un objectif stable ou se déplaçant peu dans la même direction. Progresser de plus de 35 cm vers cet objectif sans perdre de vie renforce la manœuvre. S’en éloigner de plus de 35 cm en perdant de la vie la pénalise. Un repli réussi vers un abri peut donc compter comme une progression. Un changement d’ordre, une perte de visibilité ou un saut de position trop grand interrompent la comparaison.

L’avance, la couverture, le repli, le contournement, la dispersion et l’escorte de Rex influencent les déplacements et les formations correspondantes. Une leçon de Rex pèse 35 % d’un résultat personnel dans cet ajustement. Ses tirs et ses victoires ne sont jamais crédités à Alina. Un compteur à zéro signifie qu’aucune observation concluante n’a encore été enregistrée.

## En bataille, en campagne et dans TEST 188

Le réseau de base 13 → 8 → 1 estime le risque de cinq actions. Les sorties de commande combinent ces estimations avec la situation du combat et l’expérience locale. Alina choisit parmi les actions autorisées, puis ajuste la cible, la trajectoire, l’arme, l’attaque ou la parade, le moment et la direction du repli. Les limites de santé, d’énergie, de portée et de tir restent en vigueur.

Pour voir l’escouade se former, reste immobile au sol au moins 1,5 s en combat libre près d’alliés disponibles. Alina peut en réunir jusqu’à cinq. Elle choisit le placement, l’espacement et les tirs groupés ou indépendants. **Escouade off** libère les soldats. TEST 188 conserve son système d’appui d’origine.

La 121 reprend les poids, les compteurs et les exemples valides de la 120 dans `user://neurones_alina.json`. Le réseau retient jusqu’à 2 000 exemples et peut en rejouer sept par nouvel apprentissage. Les nouvelles commandes partent de réglages de jeu et s’ajustent localement. Un fichier incompatible est conservé et signalé.

## Vérification technique

`python3 outils/121/build.py` reconstruit le paquet à partir des ZIP 119 et 120 et des sources de cette version. Le lanceur reste inchangé.

Essais sous Linux sans affichage sur des copies de test reconstituées du projet avec Godot 4.4.1 et 4.8. Les vérifications couvrent le passage du menu 120 à la 121, la relance, Guardian, les secours, les trois scènes, le repli, l’escouade, STOP et la persistance des leçons de Rex. Ces essais ne mesurent ni le taux de victoire ni les performances sur Android.

Pour rejouer les contrôles, copie les scripts de `tests/121` à la racine d’une copie jetable du jeu. Utilise un dossier utilisateur isolé. Les scripts modifient les réglages et les sauvegardes de test.

* Sur la 120, lance `godot --headless -s MiseFacile.gd -- /chemin/versions` avec les pages des Releases GitHub de 100 éléments nommées `page1.json`, `page2.json`, etc. et le ZIP 121 dans ce dossier. Relance avec le même dossier utilisateur et `godot --headless -s Relance.gd`.
* Sur la 121, utilise des profils vierges pour `Reseau.gd`, `Rex.gd` et chaque variante de `Scene.gd`. Exemple avec `godot --headless --fixed-fps 60 -s Scene.gd -- TempleV9`. Les autres variantes sont `Test188`, `Campagne118` et `OFF`.
* Lance `Reprise.gd` trois fois sur un profil commun avec les arguments successifs `-- on`, `-- reprendre` et `-- off`. Pour `Secours121.gd`, simule une dégradation sur une copie de test et passe le nom du script concerné après `--` (Diagnostic47.gd, Autonomie107.gd, Recherche109c.gd ou Atelier109.gd).
