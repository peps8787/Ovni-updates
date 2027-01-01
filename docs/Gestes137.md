# 137 · Alina invente les mouvements d’Ahsoka

## Lancer une création

Le correctif s’installe après **136a**. Si tu as le ZIP manuel, extrais le dossier **Installer-Gestes-137** à côté de `project.godot`. Dans l’éditeur Godot, ouvre **Installer-Gestes-137/Installer.tscn** et lance la scène actuelle avec **F6**. L’installateur utilise le lanceur du jeu. Si tu as déjà reçu la 137 par **Mise facile**, passe directement au redémarrage.

Ferme et rouvre Ovni sans enregistrer les anciens scripts. Vérifie **CHRONOS / 137**. Active Alina et l’atelier des compagnons, puis ouvre **Menu IA → Alina → Laboratoire → Mes compagnons → Ahsoka • Auto → École**.

- Hors combat, Alina démarre une séance automatiquement, au maximum une fois par minute civile. **Créer de zéro** lance une séance supplémentaire quand le banc est libre.
- **Repos**, **Marche**, **Sabres** et **Garde** montrent les mouvements retenus. **Rejouer** revient au début de la démonstration. Dans **Code**, chaque ligne donne l’instant en pourcentage, puis les angles en degrés. Le numéro identifie la création en service.
- Le carnet **École** indique les résultats. Si la création précédente reste meilleure, elle reste en service. Les dernières propositions refusées apparaissent aussi dans **Journal des essais** pour Qwen.
- Dans **TEST 188** et **TEST V188 bis**, choisis **Libre** ou **Menaces** et avance pour engager le combat. **Suspendre auto** rend la main au comportement de base. **STOP** garde la priorité.

## Ce que crée Alina

Chaque nouveau candidat part de quatre listes de poses vides. Alina choisit les instants, la durée, la rotation du bassin, du buste et de la tête, les appuis, les directions des bras, des avant-bras et des deux lames. La préparation et la sortie de frappe peuvent suivre des courbes différentes. Le jeu interpole ces valeurs et raccorde la frappe à la pose en cours. Le modèle GLB d’origine, les doigts, le sourire, les cheveux, les vêtements et les règles de navigation restent ceux du projet.

La génération locale fonctionne sans serveur. Si Qwen est associé, Alina peut aussi lui demander une trajectoire de frappe lors de deux des six créneaux de programmation. Il fournit la durée, le moment du contact et deux ou trois points avant et après le contact. Chaque point dirige la lame, la flexion et l’ouverture du second sabre. Le jeu met le tracé à l’échelle du bras et le traduit en poses. Une seule proposition attend le banc. Le modèle envoie des nombres. Aucun script généré ne s’exécute.

Alina compare de six à douze programmes sur le modèle. Elle contrôle la marche, le sourire, le détour simulé, le déplacement de la pointe et le contact avec trois hauteurs pour chaque main. Les six contacts sont nécessaires. Le jeu conserve les poses validées dans `user://ecole_ahsoka_135.json`. Un ancien carnet reste lisible. Un carnet illisible bloque l’écriture.

Les essais 3D ont lieu hors combat. Les essais tactiques légers de la 136a restent actifs en partie. Les nouvelles poses déterminent la position des lames, avec les mêmes contrôles de collision, de visibilité, de protection des alliés et de dégâts. La réussite sur le banc ne garantit pas une touche en partie.

## Reproduire les essais

Depuis la racine du dépôt, exécuter `python3 outils/137/build.py` pour reconstruire le paquet de Mise facile. Un argument supplémentaire, chemin d’un ZIP de sortie distinct, construit aussi l’installateur manuel. Les anciens ZIP sont lus sans modification.

Sur une copie jetable du jeu 136a déjà importée, utiliser des profils vierges distincts. Depuis la racine de cette copie, définir `DEPOT` comme chemin absolu du dépôt des correctifs, puis lancer l’installateur local.

```sh
godot --headless -s "$DEPOT/tests/129/Installation.gd" -- "$DEPOT/correctifs" 137-Gestes-Alina.zip
```

Vérifier une installation, puis « Jeu à jour ». Relancer Godot. Pour les tests ci-dessous, utiliser `TEST_DUO=1 godot --headless --fixed-fps 60 -s "$DEPOT/tests/137/Atelier.gd"` en remplaçant le chemin pour chaque scénario.

| Test | Contrôle |
| --- | --- |
| `137/Poses.gd` | Mille créations, bornes, continuité des boucles, miroir et relecture JSON. |
| `137/Atelier.gd` | Interface, ancien carnet, JSON simulé, refus des entrées invalides, pause, Guardian et STOP. |
| `136/Mission.gd` | Rotation des compagnons, cinq séances et rechargement du programme. |
| `135/Combat.gd` | Ajouter `-- Test188`, puis répéter avec `-- Test188Bis`. Vérifie les impacts et les soins. Ce test historique attend exactement une séance. Si le test passe à la minute suivante pendant sa boucle, le relancer sur un profil vierge. |
| `136a/Combat.gd` | Mêmes arguments. Vérifie les essais tactiques avec FPS et alerte thermique simulés. |
| `137/Qwen.gd` | Facultatif, sans `--fixed-fps`, avec le serveur Qwen 1,5B sur le port local 18770. Vérifie la réception et l’essai sur le modèle. Une proposition peut être refusée. |

Les essais Linux sans rendu ne mesurent ni la fluidité sur téléphone, ni la qualité visuelle de chaque pose.

## Résultats de la 137

Sur des copies de test reconstituées sous Linux, Godot 4.4.1 et 4.7.2 ont relu les 1 000 créations du test, avec 822 chronologies et 17 durées de frappe distinctes. Les tests de combat ont enregistré une touche de 14 PV dans chacune des deux scènes, sur des cibles placées pour l’essai. Un essai avec le serveur local Qwen 2.5 1,5B Q4_K_M et Godot 4.4.1 a produit cinq poses et réussi les six contacts simulés. Ce résultat rend la proposition admissible. L’école peut toujours préférer une autre création.

Le lanceur de la 136a a installé les dix fichiers du paquet `137-gestes-bfee7c595fdf` depuis un flux de test local puis indiqué « Jeu à jour ». L’installateur manuel a reconnu le paquet au deuxième lancement. Les deux méthodes ont produit les mêmes empreintes.
