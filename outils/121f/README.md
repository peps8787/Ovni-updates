# Alina 121f • Innovation

Mise facile installe les deux correctifs dans l’ordre. Fermer puis rouvrir le projet sans enregistrer les anciens scripts. La base du projet est la 121d puis le candidat 121e du commit e168e5b329e2b498051316a918b293ffb84f7b94 de peps8787/Ovni-updates. Le correctif 121f dépend de la 121e. Aucun fichier du profil du joueur n’est inclus.

## Dans le jeu

Avec Menu IA activé, lancer une bataille puis ouvrir le Laboratoire et toucher **Innovation** dans Mes progrès. Pour chaque idée, comparer le déplacement initial, la variante, le contexte et le critère proposé. « Retenir » marque la proposition pour examen. « Écarter » évite de reproposer la même variante dans les mêmes conditions durant ce combat. Les deux avis restent consultatifs. L’export JSON privé inclut les idées et leur statut dans cerveau121c.innovation121f. Exporter avant le prochain combat ou l’arrêt de l’IA.

## Fonctionnement

La branche consulte les choix de déplacement disponibles pour l’action courante. Elle ne modifie pas le classement du pilote. Elle combine zone, action et signal observé (tir gêné, blocage ou progression normale) avec une variante de déplacement. Elle dispose de quatre sorties logistiques (direct, prudent, tenir, déborder) qui exploitent les sept entrées du pilote, dont deux dérivées des risques du réseau neuronal. Les ajustements locaux sont limités à ±0,25 et réinitialisés à chaque combat. Un bonus de diversité plafonné à 0,08 favorise les variantes peu observées lors de la sélection, sans modifier les scores affichés. Le modèle général conserve sa sauvegarde habituelle.

La branche utilise seulement les résultats des déplacements effectivement suivis et restés dans les traces du contrôleur. Une variante hypothétique ne reçoit aucun résultat fictif. Les scores ne prouvent ni un gain, ni une relation de cause à effet. Les comptages par zone et action agrègent différents obstacles. Les propositions restent limitées à six fiches. Ni génération de scripts, ni ajout de commandes, ni envoi automatique de données. Le script Innovation121f.gd est inclus dans SCRIPTS70 et ses accès dépendent du contrôleur Alina existant.

La 121f conserve aussi le contrôleur quand l’application perd le focus pendant une pause manuelle de combat, hors menus. Le retour vérifie Guardian et laisse la pause au joueur. STOP doit toujours rester prioritaire.

## Reconstruction et essais reproductibles

Depuis la racine du dépôt, exécuter `python3 outils/121f/build.py` sans l’option -O et vérifier le SHA-256 de correctifs/121f-Alina.zip, attendu `ef43855421cec551ab4be0c0efa7bdbb775b8aaf95c32e33bd71b7142427faee`. Les anciens correctifs nécessaires pour reconstruire aussi la 121e figurent sur la branche codex/alina-121e. Dans le dépôt, ne jamais publier de profil, d’export, de clé ni de projet privé. Une fusion sur main avec les ZIP active le workflow de distribution.

Toujours travailler sur une copie jetable du projet Godot déjà importé. Les tests simulent des changements de fichiers ou des incidents. Utiliser un profil temporaire distinct par test sauf pour la relance de la même installation. Copier les .gd de tests/121f à la racine de la copie du jeu. Lancer Godot avec --headless --fixed-fps 60 --quit-after 350 -s NOM.gd et contrôler les marqueurs OK et l’absence de SCRIPT ERROR. Un code de sortie nul seul ne suffit pas.

- Depuis la base 121d, préparer un flux local avec `python3 tests/121f/flux.py /chemin/flux`. Lancer Chaine.gd avec `-- /chemin/flux`, puis Relance.gd avec `-- 121f` dans le même profil. Les correctifs s’installent dans l’ordre, la sauvegarde doit survivre et l’ancien menu se verrouiller.
- Sur 121f, Innovation.gd vérifie les variantes, les traces abandonnées, le score, l’export et les avis. Tactile.gd simule les pressions dans une fenêtre 640 × 320. Pause.gd teste la pause manuelle avec les notifications Godot de perte et de reprise du focus.
- Guardian.gd exige `-- --copie-jetable`. Il modifie temporairement le script Innovation de la copie et contrôle le verrou avant de remettre les octets initiaux. Ne jamais le lancer sur le jeu du téléphone.
- Combat.gd accepte `-- Test188`, `-- Campagne118`, `-- TempleV9` ou `-- OFF`. Pour le test long, remplacer la limite par --quit-after 3500 et passer `-- Test188 3000`. La ligne CREATION indique comparaisons, résultats et fiches conservées. Les 77 incidents du test d’index sont injectés après les mesures.
- Les essais utilisent Godot 4.8 sans écran, sur des copies reconstituées depuis le projet, les correctifs et des ressources de référence compatibles. Ils ne reproduisent pas à l’identique le téléphone. À vérifier sur Android en situation réelle : aller-retour Termux, pause, taille des boutons, affichage, performances, STOP et persistance après relance. Aucun gain de FPS ni de victoire n’est établi.
