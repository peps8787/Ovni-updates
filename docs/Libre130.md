# OVNI 130 · Essais 3D et créations d’Alina

## 130a · Une réflexion ne crée plus de version vide

Avec les six ressources locales et le contexte court, Qwen a renvoyé un commentaire sans action. La 130 seule enregistrait alors une version, même en l’absence de changement. La 130a garde la réflexion, les éventuelles questions et le délai dans le journal. Le prochain appel reçoit ce contexte et rappelle au modèle qu’il décide seul. La galerie conserve son nombre de cartes et de versions. Une déclaration de fin reste possible pour une mission construite et validée. Les versions antérieures sont conservées.

Le banc rejoue la réponse vide réelle, vérifie l’absence de version fictive, puis ouvre en 3D un autre brouillon du modèle. La 130a requiert la 130.

## Sur le téléphone

Lance **Mise facile** après la 129. Ferme et rouvre le projet Godot sans enregistrer les scripts déjà ouverts. Garde ton association locale. Si ton lanceur installe plusieurs versions à la suite, laisse la file se terminer. Conserve une copie de tes sauvegardes avant les essais.

Dans **Menu IA → Alina → Bibliothèque 3D • Packs**, importe les ressources avec leurs dépendances. Les GLB autonomes restent les plus pratiques. Consulte les fiches et les incompatibilités. La commande **Ressources du jeu** référence aussi les modèles locaux de la sélection OVNI.

Dans **test map à Lina**, choisis une version enregistrée. **Test** conserve le parcours tactique pour comparer les versions. **Test libre 3D** ouvre la même création en vue subjective sur une copie. Un chantier sans mission complète reste visitable si le plan propose une entrée. Aucun niveau préfabriqué n’est livré au nom d’Alina. Le premier résultat dépend de la disponibilité du modèle local et de la validité de sa réponse.

- Glisse à gauche pour marcher, à droite pour regarder. Les flèches du clavier fonctionnent aussi.
- **Saut** franchit un obstacle bas. Vise un adversaire visible à portée et touche **Tirer**. Le viseur change quand une cible est disponible. Les décisions de combat sont traitées à intervalles d’environ une seconde de jeu.
- Quand la création comporte des pouvoirs, sélectionne-en un et touche **Activer**.
- **Retour** termine l’essai. Ajoute ton commentaire ou signale un bug, puis consulte **En clair** et **Exporter JSON**. Vérifie le rapport avant tout partage. Il peut inclure des noms de fichiers, des retours personnels et des extraits de textes importés.

La 130 s’intègre à la galerie existante. Elle ne modifie pas le menu principal. Le problème d’ouverture des panneaux signalé sur téléphone reste à diagnostiquer séparément.

## Création et simulation

Le modèle peut placer un objet avec position décimale, altitude, orientation et échelle par la commande `espace`. Les objectifs, les trajets et la logique des programmes utilisent toujours les coordonnées du plan. La surface disponible est calculée selon la mémoire estimée et le nombre de détachements. La limite fixe de 48 × 32 est retirée pour les nouveaux plans. Les profils peuvent dépasser les anciens plafonds de PV et de dégâts. Les valeurs et la taille des instructions restent bornées pour éviter les surcharges.

La commande `condition` permet d’inventer un critère de réussite en combinant des mesures, opérations et registres. La commande `conduite` permet de composer une décision pour un rôle nommé par Alina. Les programmes peuvent mémoriser une variable, la réutiliser dans une autre règle, tester un seuil et agir sur les unités. Les primitives disponibles sont décrites dans les consignes exportées. Le langage reste isolé, sans boucle libre, appel système ni chargement de code depuis les packs. Les réponses et instructions refusées sont conservées.

Pour une création de source `temple`, le mode libre reconstruit les volumes de la version locale de `play/hall.json` si l’empreinte correspond. Alina peut les examiner par indice, déplacer, redimensionner, recolorer, masquer ou restaurer avec `inspecter` et `hall`. Les changements restent dans la révision. Si l’empreinte ne correspond plus, le jeu utilise la projection tactique. La copie ne lance aucun script des scènes de la campagne.

Les décors importés utilisent les triangles de la pose initiale dans la limite du budget mémoire. Le parcours des détachements repose sur un maillage de navigation précalculé en arrière-plan à l’ouverture. Les corps mobiles utilisent des capsules. Une unité représente un détachement. Les animations, la collision des vêtements et la physique des véhicules ne sont pas simulées os par os. Une ouverture dynamique peut nécessiter un nouvel essai pour actualiser entièrement la navigation. Les gros modèles peuvent ralentir l’ouverture ou avoir un rendu simplifié.

## Imports

Les textures bénéficient d’une mesure de luminosité, de contraste, de contours et de transparence ainsi que d’une grille de luminance de 6 × 6. Le modèle peut consulter ces données, les articulations, les matériaux, les collisions et les usages antérieurs. Cette analyse ne reconnaît pas le contenu sémantique d’une photo. La présentation des familles au modèle tourne sur l’ensemble de la bibliothèque.

Les scènes TSCN simples sont lues comme texte. Seules certaines primitives, poses et couleurs sont reconstruites. Aucun script du pack n’est lancé. Pour les formats complexes, travaille **uniquement dans un projet d’origine de confiance** sur une copie. Le convertisseur s’utilise manuellement hors de la bibliothèque.

- BLEND et FBX suivent la [procédure Blender](Packs128.md).
- SCN, TSCN, RES ou TRES de confiance contenant une scène 3D, un maillage ou un matériau standard peuvent être exportés via [Exporter.gd.txt](../outils/130/Exporter.gd.txt). Copie ce fichier sous le nom Exporter.gd dans le projet d’origine et utilise Godot avec les dépendances présentes. Un matériau seul est présenté sur une sphère. Le résultat GLB doit être réimporté. Ne jamais utiliser ce chargeur sur un projet ou fichier inconnu.

```sh
godot --headless --path mon_projet -s Exporter.gd -- res://scene.scn sortie.glb
```

## Suivi et conservation

Les événements `debut3d`, `tour3d` et `sortie3d` rejoignent le journal existant. Le rapport `Examen-Alina-130` fournit positions, parcours, cibles, actions, activations, incidents observés, avertissements de rendu et compteurs séparés. Les FPS mesurés dépendent du matériel. La détection d’une animation arrêtée ou d’un trajet bloqué reste un indice à vérifier, et ne détecte pas tous les bugs.

Chaque commande `correction` précède les actions à lui attribuer. Quand un parcours tactique précédent existe, le banc interne rejoue la base, le lot et chaque modification isolable. Les mesures comparent les PV, les blocages, les refus et l’issue du parcours. Les résultats d’un changement purement 3D nécessitent un essai 3D. Une correction sans parcours ou dépendante d’une autre ne reçoit pas de résultat fictif. La restauration d’une ancienne copie reste disponible dans le journal.

Le cycle de la 127 reste propriétaire de l’association, de Guardian, de la veille, de la confidentialité et de STOP. L’atelier travaille pendant que l’application est active et que les contrôles autorisent le calcul. Une première demande sans pack est raccourcie. Une erreur de connexion HTTP signalée par le cycle est enregistrée et déclenche un contexte court jusqu’à la prochaine réponse valide. Aucune progression hors ligne n’est ajoutée.

## Vérification reproductible

Depuis la racine d’Ovni-updates avec Python 3, patch, le dépôt Ovni au commit 3bb2d13 et des profils temporaires.

```sh
python3 outils/130/build.py
python3 outils/130/suivi.py
GODOT=/chemin/godot-4.8 python3 tests/130/test.py ../Ovni
GODOT=/chemin/godot-4.8 GODOT130=/chemin/godot-4.4.1 python3 tests/130/test.py ../Ovni
```

Le banc reconstruit les dépendances nécessaires, utilise le lanceur du jeu avec des réponses de téléchargement locales et installe les ZIP 127 à 130a. La seconde commande de test bascule en 4.4.1 après installation de la 129 afin de tenir compte des appels de la 128 à FileAccess.get_size. Le profil de test est jetable. Les sources du menu hôte, du relais authentifié et les sondes d’arrêt et de température sont remplacées par des doubles pour les scénarios. Le banc n’émule ni Android ni son système de permissions.

Les tests vérifient 35 fiches, quatre cartes, cinq versions au premier démarrage du banc, la conservation de 28 événements, la reprise et la restauration. Le personnage Commandant contient 50 528 triangles, 55 os et 16 animations. Les autres contrôles incluent un plan de 56 × 36, un critère inédit, un rôle programmé, un glissement tactile synthétique, une collision sur géométrie importée, le trajet d’un allié, une pause thermique simulée, la création concurrente d’une nouvelle version, la reconstruction du hall, le tir, la victoire, STOP et l’export JSON. Les scripts du banc et leurs scénarios sont exclus du ZIP. Les résultats graphiques et la fluidité sur téléphone ne sont pas validés par les essais sans affichage.

Pour tester les conversions, la variable CONVERSIONS désigne un dossier avec les GLB produits par Blender (fbx.glb et blend.glb) et par le convertisseur de scènes (exemple.scn.glb et modele.res.glb). Le banc a relu les quatre cubes convertis et vérifié les douze triangles de chacun.

Pour un essai facultatif avec un serveur de modèle déjà disponible en local sur 127.0.0.1:18770, ajouter QWEN=1. PACK_QWEN=1 sélectionne les six modèles du jeu avec le contexte court. Le test appelle directement le serveur, sans reproduire l’association Android. La réception HTTP et l’acceptation d’une création sont deux résultats distincts.

Avec Qwen2.5 Coder 3B Instruct Q4_K_M sur CPU Linux, le premier essai long a dépassé le délai de 300 secondes. Une première demande allégée a produit une carte dont l’identifiant contenait des espaces. Après normalisation, le test reprend cette réponse exacte et ouvre le brouillon en 3D. Un autre appel direct a donné une nouvelle carte avec départ, sans objectif final. Ces observations ne démontrent pas que le modèle termine seul une mission complexe.

Sur le banc Linux avec six modèles, la 130a a également reçu une réponse sans action **et** sans note. Le validateur a refusé la réponse vide, comme prévu. Le test automatisé d’une réflexion valide avec note et sans action a réussi sur les deux versions de Godot. L’autonomie créative du modèle avec ces ressources reste à observer sur les sessions du joueur.
