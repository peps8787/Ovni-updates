# 150 · Iska autonome et navette du Temple

[Procédure sur téléphone](JT-correctifs.md) · [Banc de test](../tests/150/README.md) · [Diff des scripts existants](../outils/150/mission.diff)

## Reprise automatique de la 150 sur les commandes 52e

Le refus de `play/Controls.gd` correspond à la variante 52e (empreinte `2de2a46c…`). La 150 initiale exigeait `cc78a395…`. Le [constructeur](../outils/150/compat52e.py) rejoue le parcours historique et applique les cinq insertions de pilotage sur les passages communs. Le panneau FPS et la gestion de la visibilité de 52e sont conservés. Le résultat commence par `6e2cb4a8…`. Utiliser cette seconde base pour tester les prochains correctifs qui touchent les commandes.

[150-Compat-52e.zip](../correctifs/150-Compat-52e.zip) garde le prérequis 149, l’identifiant `150-iska-8c3d985e50a5` et les quinze autres fichiers de la 150. Le refus du premier ZIP peut rester visible dans le journal technique. Le bilan final du lanceur fait foi. Une 150 déjà installée conserve son journal et ses sauvegardes. Aucun changement de relais pour cette reprise.

## Quelle version installer

La 145 introduit la plage. La suite publique passe par 146, 147, 148, 148a et 149. La capture associe un atelier 149 à un relais 148. Le ZIP 150 exige `149-iska-dae3a58cf9d3`. Le lanceur sauvegarde 13 scripts et en ajoute trois. Il ne modifie ni les modèles 3D, ni le lanceur, ni Guardian, ni les poids neuronaux.

Le [relais 150](alina150.sh) est épinglé à `3bc3daad8d8f4f8301dbe5b839c2b395c39e3938`, SHA-256 `103aae5681e71ba6bf9587e596ade97ae682a43ae91074e789fcac4da59c66da`. Les anciens ZIP et relais restent disponibles. Conserver les clés dans Termux. Aucun secret ni journal de téléphone n’est requis pour les essais.

## Quand le 120B répond « invalide »

L’ancienne validation pouvait écarter un titre avec tiret ou une troisième taille de groupe pourtant cohérente. La trace utilisateur ne contient pas la réponse brute. On ignore quelle vérification a échoué sur ce téléphone. Le relais sait maintenant réunir les fragments de texte de sortie, normaliser les noms et certaines représentations équivalentes. Il refuse les données supplémentaires, proportions incohérentes, ordres, abris et règles hors limites. Le diagnostic indique la catégorie fautive sans afficher le contenu brut.

[Direction150](../outils/150/iska/Direction150.gd) prépare un plan procédural à partir des obstacles et du bilan précédent. Le premier essai local démarre à l’ouverture de la plage sans plan existant si le laboratoire est autorisé. Le joueur peut le relancer. La création distante reste explicite avec un plafond de un à trois appels par séance. En cas de premier format invalide sans projet retenu, l’atelier essaie le générateur local, sans dépense supplémentaire. Une surchauffe suspend le calcul. STOP conserve le dernier plan validé.

Le moteur teste les deux sources sur les mêmes collisions et 90 secondes simulées, réparties sur les images. Il contrôle les tirs des deux camps, les renforts et les trois vagues. Alina règle la disposition des abris, les effectifs par vague, les ordres et les réactions conditionnelles dans les limites du jeu. Elle ne modifie pas les scripts du projet. Le Journal d’Alina explique le plan par écrit. Les parties en équipe avec plan ont deux points de ravitaillement à usage unique et un bilan pendant la partie.

## Réflexion pendant le combat

[Reflexion](../outils/150/mission150/Reflexion.gd) utilise la liaison locale existante. La première association avec Termux auto actif autorise la réflexion par défaut. Le choix du bouton se conserve dans `user://avis150.cfg`. Un arrêt volontaire, une pause, une surchauffe, le changement de scène ou de vague invalident les essais concernés. Les avis tactiques historiques gardent leurs propres contrôles de fraîcheur. Une série en cours peut avancer au Temple, une proposition par lecture.

Les nouvelles demandes passent en HTTP asynchrone sur la façade locale 18770. Au Temple, un geste au maximum par corps de combat rejoint les contrôles de l’école. Sur Iska en équipe, au plus une demande par vague peut ajuster l’axe, l’avance et l’écart alliés du plan en cours. Les règles conditionnelles restent prioritaires. Le plan du carnet reste intact. Le journal et l’export du dernier test correspondant incluent les ordres reçus et valides sous `test_3d.ordres_termux`. Mesurer sur le téléphone les démarrages à froid du 3B et les retards. Une demande n’est pas une preuve d’application.

## Temple

[Navette](../outils/150/mission150/Navette.gd) pilote l’appareil d’appui au-dessus du parvis extérieur. Le pilote reste au sol. Le joystick, l’altitude, la caméra et le cercle utilisent le même état. Il faut quatre emplacements dégagés et une ligne de vue ouverte. La réserve de 12 se conserve au retour aux commandes de la navette pendant la mission. Les quatre alliés de chaque groupe sont un commando, un soldat, un lourd et un médecin.

Le duel ne déclenche plus les vols ennemis de renfort. Si le boss n’a plus de cible derrière un obstacle, il tente un retour vers le parvis sur segment libre. Après une défaite effective du boss, la garde se retire sans faux KO. V188 bis conclut la mission si le joueur est vivant. V188 conserve la suite de la campagne.

## Téléphone 52e et 121y avec deux mises à jour bloquées

Les [empreintes avant installation](../AGENTS.md) correspondent aux refus successifs sur les commandes puis le duel. Le premier refus empêchait de voir le suivant. Pour reconstruire le duel, partir du contenu de `123f-Compat121y.zip` et appliquer les ancrages de `123n-Equipe.zip`. Pour la mission bis, conserver le ralliement de la 121t et suivre la variante 123f compatible. Le commit historique `44fc9ca` contient les ZIP 121t à 121y-bis. Tester avec leurs scripts de combat, notamment les adversaires et le duel bis.

Construire avec `python3 -B outils/150/compat121y.py "$BASE149Y"`. L’archive de compatibilité partage l’identifiant 150 et se place dans la publication `maj-38d1f0e7b282b487` avec la 52e. Le lanceur trie par date de publication. Une nouvelle publication après la 150a arrive trop tard car la 150a réserve deux scripts en attendant la 150.

Sur une copie de test importée, placer les trois ZIP 150 et la 150a dans un même dossier. Lancer `tests/150a/File121y.gd` via le banc Godot 137b avec le chemin absolu de ce dossier après `--`. Le premier catalogue doit afficher deux correctifs en attente. Le deuxième doit en installer deux, puis afficher « Jeu à jour ». Relancer Godot avec `tests/150a/Navette.gd` pour Test188 et Test188Bis. La 121y bis saute déjà l’entrée du boss. Le test vérifie ce démarrage immédiat, la commande tactile et la fin effective.
