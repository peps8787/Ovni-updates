# Brouillon 122 — TABA et fin de bataille

Sauvegarde de travail sur la base de 121z (d9c78895). Le joueur a demandé d’arrêter le développement et de conserver ce travail pour la prochaine mise à jour. Ne pas diffuser ce ZIP tel quel. Le texte LIRE.txt est une ébauche de notice.

## Demande prioritaire à reprendre

- Revoir la modélisation de la navette dans TEST 188 et TEST V188 bis. Le joueur veut voir les clones **à l’intérieur de la cabine qui tirent depuis les ouvertures** en soutien aérien. Conserver la descente en rappel. Le changement de textures et la vue extérieure ne suffisent pas.
- Dans origine119/Appui188.gd, le bonus aérien actuel simule une frappe depuis un point. Il reste à placer et animer les tireurs dans la soute, faire partir les tirs des canons des armes, vérifier cibles hostiles et obstacles et éviter les doubles dégâts. Distinguer le soutien allié des transports ennemis et conserver le pilotage manuel. Vérifier visuellement depuis le sol et à bord sur mobile.
- Reproduire et corriger les bugs d’Anakin en fin de bataille. Le symptôme exact reste à préciser. Aucun correctif du duel dans ce brouillon. Suivre play/Duel121L.gd, origine119/play/Adversaire121L.gd, origine119/play/Operation.gd et v188bis/Duel.gd et Mission.gd. Tester le hangar et le retour au parvis, les dégâts et collisions, la disparition du boss, les quatre gardes, les conversions temporaires, la fin des pouvoirs et l’enregistrement unique de la victoire. Vérifier aussi défaite et reprise. L’ancien test Assaut.gd suppose une victoire après le seul KO du boss, à confronter à la gestion actuelle de l’escorte.

## Travail conservé

Le ZIP contient les modifications de scripts par ancrage et les quatre textures PNG d’origine de la sauvegarde 006. Sa géométrie LAAT est identique à celle de la patrouille de 121z. Aucune nouvelle coque sculptée. Le brouillon remplace plusieurs usages de la navette simplifiée, déplace les appareils, ajoute Vue TABA et modifie les attaches, la prise et la descente sur corde. Vérifier le cadrage, le passage par les portes, la place à l’atterrissage et les renforts tardifs. Contrôler les changements de position et de rythme avant diffusion.

Godot 4.7.2 a accepté le paquet sur une copie de 121z. Sonde.gd a observé deux transports au départ des deux modes et trois passagers en descente sur le premier appareil vers 6,8 secondes en simulation accélérée. Une erreur de sortie dans ovni/Pression121k.gd ligne 347 existe également sur la base. Aucun test visuel final, aucune validation Android ni partie complète sur cette révision.

Pour reconstruire dans ce dossier, mettre le chemin du projet 121z non modifié dans un fichier base. Récupérer les quatre fichiers payloads/origine119/assaut/Taba122_N.dat.bin du ZIP et les copier sous origine/LAAT_Image_N.png pour N = 3, 5, 7, 8. Exécuter python3 build.py. Sonde.gd se lance sur copie isolée avec profil temporaire et un argument Test188 ou Test188Bis. repere.gd inspecte les dimensions. Attribution du modèle dans LIRE.txt.

SHA-256 du brouillon 122-TABA-HD.zip — e596d9642de0402de227c3e2d51b2f399344a0620fce1b084c87c3d344433b25
