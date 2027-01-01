# 144 · Duel au Temple

[Installer sur téléphone](../../docs/JT-correctifs.md) · [Construction](../../outils/144/build.py) · [Contrôleur](../../outils/144/Alliee.gd) · [Squelette et lames](../../outils/144/Corps.gd) · [Pistes](../../outils/144/PartitionLibre.gd)

La version 144 s’applique à la 143 publiée. Elle remplace cinq scripts. Aucun modèle 3D, journal du joueur ou jeton ne figure dans le paquet. Les programmeurs peuvent reconstruire le ZIP avec les versions 138, 142 et 143 du dépôt.

## Ce qui se passe en combat

- Le service existant du Temple instancie l’alliée en **Libre** et **Menaces**. Le contrôleur utilise les informations de menace d’Alina et les projectiles hostiles. Il peut traiter en priorité un ennemi à moins de 2,8 m d’Alina quand sa cible habituelle est éloignée. Il ne modifie ni son ordre ni sa cible. Il réutilise le déplacement avec collisions, les contrôles de terrain et les distances de sécurité.
- Les gestes de liaison proviennent du carnet local. Ces gestes initialement classés sans contact animent l’approche et la couverture. Leur rotation et leur saut sont réduits pour maintenir la garde. Le mouvement des bras rejoint l’attaque en 120 ms. Les attaques libres et les anciennes variantes passent en rotation. Sans attaque apprise, la frappe de base reste disponible. Les gestes longs conservent leur horloge tant que le combat le permet.
- La lecture de combat lisse les passages entre deux segments de même sens. Les extrêmes, les tenues et les changements de direction gardent leurs valeurs. Le corps déplace ses appuis selon le déplacement réel. Le bassin amorce, le buste compense et les poignets accompagnent le pivot. Un sillage additif de 75 ms au maximum utilise les deux segments de lame et six échantillons au plus. Aucune collision n’est attachée au sillage.
- Les 16 derniers tirs au maximum alimentent l’anticipation. Une menace sur le torse d’Alina peut déclencher une couverture pendant 480 ms. La parade exige toujours une lame à moins de 37 cm de la trajectoire contrôlée et une ligne dégagée. Le délai entre parades reste de 360 ms. Les impacts offensifs exigent une cible hostile, une lame à portée, les contrôles de mur, du joueur et d’Alina. Le coup reste à 14 points avant les règles de la cible, avec une seule attribution par geste.
- Les pistes et la classification du banc restent intactes. Le mouvement final varie avec le terrain et les tirs. L’aperçu au laboratoire montre le geste d’origine. La lecture en combat ne lance ni requête au modèle ni entraînement supplémentaire.

## Reproduire les essais

Godot 4.4.1 dans le PATH et deux copies déjà importées de la 143. Prévoir des dossiers de sortie neufs. L’installation et les essais utilisent des profils jetables. Dans l’environnement de validation, les fichiers de données immuables sont partagés par liens physiques entre copies.

```bash
python3 -B outils/144/build.py
python3 -B tests/144/publication.py
bash tests/144/verifier.sh "$BASE_143" "$SORTIE/standard" correctifs Test188
bash tests/144/verifier.sh "$BASE_143_BIS" "$SORTIE/bis" correctifs Test188Bis
```

[Essai contrôlé](Duel.gd) utilise des tirs et des cibles de test avec le squelette du jeu. [Essai au Temple](Temple.gd) ouvre la scène par le menu, installe une rencontre reproductible sur le parvis et vérifie le déplacement de la pointe, l’impact et la relecture du carnet. Les pistes de test viennent des contrôles historiques. L’export Examen 132 ne contient pas les courbes personnelles. Le rendu, la chauffe et le débit d’images restent à apprécier sur Android.

Pour contrôler la distribution, exécuter `python3 -B tests/144/publication.py "$SORTIE/public"` avec un dossier neuf puis employer ce dossier à la place de `correctifs` dans les deux commandes de vérification.

## Résultats avant mise en ligne

[Parcours standard](resultats/std.log) · [Parcours bis](resultats/bis.log)

Les deux parcours sous Godot 4.4.1 sans affichage ont validé l’installation, la relance, les cinq sauvegardes, Guardian, STOP, le carnet synthétique de 768 gestes et l’intégrité du dossier ovni (229 fichiers sur la version standard, 232 sur la variante bis). Sur le parvis, le contrôleur a enregistré une touche dans chaque variante pendant l’assaut. Le test de parade a lancé un tir vers le torse d’Alina et contrôlé sa disparition au contact de la lame. Le contrôle distinct sur une attaque de 8,5 s a enregistré une seule touche à 7,66 s.

## Vérification de Mise facile

[Version publique 144](https://github.com/peps8787/Ovni-updates/releases/tag/maj-9866efe4903cbfa5) · [Résultats de réinstallation](resultats/publication.log) · [Construction GitHub](https://github.com/peps8787/Ovni-updates/actions/runs/53193363046)

Le paquet public de 25 686 octets, identifiant `144-duel-e2a387e3ae90`, est identique au ZIP du commit `082f9dd`. Son SHA-256 est `9866efe4903cbfa591cd1a643bbe15c560eca8e3946bb85b7da026fb229a0c16`. Le téléchargement, l’installation sur deux autres copies de la 143, la relance, le test de protection et les deux rencontres au Temple ont réussi. Deux contrôles complémentaires sur les premières installations ont vérifié une parade à gauche et une à droite, ainsi que l’absence de blocage sur un projectile renvoyé ou derrière un mur. Ces scénarios mesurent la mécanique de combat sous Godot sans affichage. Ils ne mesurent pas la qualité visuelle sur le téléphone.
