# OVNI 128 · Les packs de ressources d’Alina

## Ajouter des ressources

1. Dans **Mise facile**, installe la 128 après la 127. Ferme et rouvre le projet Godot sans enregistrer les scripts déjà ouverts.
2. Ouvre **Menu IA → Alina → Bibliothèque 3D • Packs**. Tu peux aussi partir de **test map à Lina → Bibliothèque 3D**.
3. Donne un nom au pack pour regrouper plusieurs ajouts. Choisis **Importer un fichier**, **Importer un dossier**, **Importer un ZIP** ou **Ajouter du code**. Le bouton **Ressources du jeu** référence les modèles locaux disponibles dans la sélection OVNI, dont Iska et la navette V188. Il ne modifie aucune scène.
4. Attends le bilan des fiches, doublons et fichiers ignorés. Ouvre **Explorer les ressources**, choisis le pack et la catégorie, puis une fiche. **Prévisualiser en 3D** permet de faire tourner l’aperçu et de choisir une animation disponible. Pour un modèle lié à des images ou à un fichier BIN, fournis tout le dossier ou un ZIP avec son arborescence.
5. Conserve ton association Termux. Le relais local et le modèle doivent fonctionner. Le cycle de la 127 intervient selon le délai choisi par Alina, la disponibilité du modèle, la température, la veille et les protections du jeu. Un import ne force aucune mission. Aucune progression fictive ne s’ajoute à la réouverture.

Le sélecteur demande le dialogue natif de Godot. Si le fournisseur Android ne donne pas accès à un dossier, place une copie ZIP dans Téléchargements. Préfère des dossiers dédiés, sans clés, mots de passe ni fichiers privés. Les extraits de code et de documents consultés par le modèle local peuvent apparaître dans le rapport. Relis-le avant partage.

## Regarder les résultats après quelques sessions

Dans **test map à Lina**, choisis une carte et sa version, puis touche **Test**. Une version en chantier reste visitable dès qu’une case est libre. Les essais utilisent une copie. Le joueur peut avancer, tirer, déclencher un pouvoir, attendre ou utiliser le mode Direct. Les modèles 3D suivent les cases, les déplacements et les formations. Le zoom suit le joueur.

- **Garder** ajoute une étoile à une version et la signale à Alina. La sélection est réversible. Les autres versions restent disponibles.
- **Journal → Repartir de cette version** crée une nouvelle révision à partir de la version choisie. Cette opération annule une génération en cours pour éviter qu’elle écrive sur une base périmée.
- **En clair** rassemble les objectifs et risques déclarés des corrections ainsi que les mesures. Le banc interne rejoue, quand il existe, le dernier parcours enregistré sur l’ancienne et la nouvelle copie. Les résultats d’un ensemble de corrections ne permettent pas d’attribuer un progrès à chacune séparément.
- **Noter mon retour** et **Signaler un bug** enregistrent tes observations avec la carte et sa version.
- **Exporter le rapport JSON** indique le chemin du fichier. Le rapport contient les fiches et les références aux ressources, les versions dans le journal, les actions et programmes déclaratifs, les essais, les commentaires, les incidents disponibles et les idées hors langage. Il ne contient pas les modèles binaires. L’export reste local.

## Compatibilité et limites

| Ressource | Ce que le jeu peut faire |
| --- | --- |
| GLB et glTF 2 | Lire les maillages, matériaux, squelettes et pistes de transformation compatibles avec Godot 4.8. Résoudre les dépendances dans le lot choisi. |
| OBJ et MTL | Trianguler les faces simples, reconstruire les normales et lire les UV, couleurs et textures diffuses. |
| PNG, JPG, WebP | Mesurer les dimensions et échantillonner neuf couleurs. Appliquer l’image comme texture. La reconnaissance du contenu d’une photo demanderait un modèle visuel. |
| Code collé, scripts et textes reconnus | Conserver le fichier comme donnée. Alina peut demander des extraits et traduire ses idées en instructions isolées. Les scripts importés ne sont jamais lancés. |
| TRES | Extraire la couleur de base d’un StandardMaterial3D texte simple. |
| TSCN, SCN, RES, TRES complexes | Conserver les originaux isolés, repérer les liens textuels disponibles. Exporter une scène de confiance en GLB depuis son projet d’origine. |
| FBX, BLEND | Conversion facultative sur ordinateur avec Blender avant réimport en GLB. |
| Autres fichiers | Indexer et isoler les formats inconnus. Un lecteur ou une conversion reste nécessaire pour les utiliser. Les liens, chemins non sûrs, archives chiffrées, ZIP64 et fichiers trop lourds peuvent être refusés. Les métadonnées cachées, fichiers vides et certaines clés sont ignorés. |

Pour convertir un fichier local de confiance, utiliser [convertir.py](../outils/128/convertir.py) avec Blender. Une copie texte se trouve également dans le projet sous `atelier128/convertir.py.txt`. Copier le fichier sous le nom `convertir.py` sur l’ordinateur. Choisir un nom de sortie libre.

```sh
blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python convertir.py -- source.blend sortie.glb
```

Le rendu reste celui d’un jeu tactique sur grille. La forme du décor définit le passage et les collisions. Le moteur ne déduit pas la physique complète de chaque maillage. Une unité représente un détachement. Une formation peut en comporter plusieurs. Le Temple expérimental reprend les obstacles du rez-de-chaussée de `play/hall.json` sur une grille éditable. Le modèle d’Iska peut servir de décor. Les cartes officielles ne changent pas.

Le budget mémoire dépend des informations fournies par le système, avec une réserve pour le jeu, Termux et le pilote. Les dimensions et le nombre de triangles sont mesurés. La mémoire et la charge sont estimées. Le décodage d’un gros objet peut ralentir le jeu. Les FPS des essais dépendent du téléphone. Un import interrompu avant le bilan doit être relancé.

## Intégration et vérification

Le paquet requiert `127-examen-954f90158e8e`. Il ajoute uniquement des fichiers dans `atelier128/` et inscrit l’autoload `BibliothequeAlina128`. Il s’appuie sur la galerie et la vue de la 127 par héritage au démarrage. Le service ExamenLibre127 reste responsable des demandes locales, de Guardian et de STOP. Sans pack, la demande et la construction passent par la 127. Les fichiers de la bibliothèque sont conservés sous leur empreinte dans `user://bibliotheque128/`. Le journal de la 127 reçoit de nouvelles étapes sans réécriture des anciennes.

Essais reproductibles sur une copie jetable avec le dépôt Ovni au commit `3bb2d13` et Ovni-updates à partir de `6bf7711`.

```sh
python3 outils/128/build.py
GODOT=/chemin/vers/godot-4.8 python3 tests/128/test.py ../Ovni
```

Godot 4.8 stable sous Linux, sans rendu à l’écran. Le lanceur du jeu installe la 127 puis la 128 avec des pages de versions simulées. Le banc vérifie les empreintes des fichiers antérieurs, le journal d’installation, le second contrôle « Jeu à jour », le démarrage suivant, les imports, une archive à chemin interdit, les doublons, les animations, les programmes, les déplacements, les combats, les corrections groupées, les commentaires et le JSON. Les fixtures couvrent 34 ressources, quatre cartes, cinq versions avant redémarrage et 28 étapes conservées. La reprise produit une version 3 puis restaure une copie de la version 2 comme version 4.

Les objets 3D et les scènes Godot du banc sont réels. Le menu hôte, les états thermiques, STOP, le relais et les réponses du modèle sont simulés. Le banc ne valide ni une installation Android complète, ni le modèle du joueur, ni le rendu visuel ou les performances du téléphone. Les scénarios du banc ne font pas partie du correctif.
