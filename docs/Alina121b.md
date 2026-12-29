# Alina 121b • Apprendre à commander avec Rex

Lance **Mise facile**, puis ferme et rouvre le projet sans enregistrer les anciens scripts. Vérifie **CHRONOS 121b** et **Menu IA ON**. Le correctif suit la [121](Alina121.md) et conserve les poids et la mémoire locale d’Alina.

## Voir Alina apprendre

1. Sur le parvis, laisse Rex commander librement. Alina observe automatiquement le capitaine et ses soldats visibles à 30 m ou moins. Écris **Observe l’escouade de Rex** dans le dialogue en combat pour qu’elle l’accompagne. **Libre** arrête l’escorte et conserve l’observation à proximité.
2. Reste immobile au sol au moins 1,5 s en combat libre près d’alliés disponibles. Alina peut alors commander jusqu’à cinq soldats. Les soldats déjà sous ses ordres sont exclus de ce qu’elle apprend de Rex.
3. Écris **Bilan Rex** ou consulte **Laboratoire → Mes progrès**. Pour chaque tactique, les trois nombres donnent les leçons, les revers et les reprises par Alina. Par exemple, « flancs • 1 / 0 / 2 » signifie qu’Alina a observé une progression collective, aucun revers et donné deux fois des postes inspirés de cette formation à au moins deux de ses soldats.

**Escouade off** libère ses soldats. Tes consignes, les limites de déplacement, les obstacles, les contrôles de tir, STOP et Guardian gardent la priorité.

## Ce qu’elle retient

Alina suit l’avance, la dispersion, les flancs, la couverture, le repli et l’escorte. Elle compare à une seconde d’intervalle les postes distribués par Rex, les destinations encore en vigueur et les mouvements des mêmes soldats. Un changement d’ordre, un poste remplacé, une disparition ou un bond anormal excluent la comparaison concernée. Rex peut lui-même rester immobile.

Une leçon exige qu’au moins deux soldats progressent de plus de 35 cm vers leur poste sans perdre de vie et qu’ils soient plus nombreux que les blessés observés. Au moins deux blessés, aussi nombreux ou plus nombreux que les progressions, diminuent la confiance dans la tactique. Une observation ambiguë ne suffit pas.

Alina apprend la largeur et la profondeur de la formation ainsi que la tendance à viser la même cible. Le réseau ajuste ses choix de formation, d’espacement et de tir. Alina oriente les postes appris selon sa propre cible et son effectif, puis vérifie le passage. Dans les couloirs étroits, elle conserve le placement resserré. Les progrès et les blessures de ses propres soldats modifient ensuite la confiance dans le modèle repris.

Le fichier local `user://neurones_alina.json` conserve au plus un modèle par ordre, avec cinq positions relatives et les compteurs. Les identifiants des soldats et les coordonnées de la bataille ne sont pas enregistrés dans ces modèles. Les tirs de Rex et de ses soldats ne comptent pas comme des victoires d’Alina.

## Vérification

Reconstruire le ZIP avec `python3 outils/121b/build.py` depuis la racine du dépôt. Le paquet 121 et le lanceur restent inchangés.

Essais sans affichage sur des copies de test reconstituées sous Linux, avec Godot 4.4.1 et 4.8. Installation depuis la 121 et relance, passage depuis la 120 avec les deux correctifs, Guardian, secours, STOP, bataille, TEST 188 et campagne. Aucun essai matériel Android.

Pour rejouer les essais, utiliser une copie jetable du jeu 121 et des profils utilisateur de test isolés. Copier les scripts de `tests/121` et `tests/121b` à la racine du projet. Les essais modifient le projet de test et ses sauvegardes.

* Utiliser le même profil pour `godot --headless -s MiseFacile.gd -- /chemin/versions 121 121b-Alina.zip` et `godot --headless -s Relance.gd -- 121b`. Le dossier de versions doit contenir le ZIP et les pages des Releases comme pour la 121.
* Avec un profil vierge par scène, lancer `godot --headless --fixed-fps 60 -s Escouade.gd -- Test188`, puis répéter avec `TempleV9` et `Campagne118`. Le test change la direction du front, vérifie les cinq destinations, les exclusions, la réaction à une blessure et la relecture des leçons.
* Sur une copie de test dégradée, le second argument de `Secours121.gd` indique la version attendue, par exemple `-- Atelier109.gd 121b`.
