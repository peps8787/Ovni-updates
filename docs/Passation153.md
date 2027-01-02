# Reprendre la bataille d’Iska après la 153

## Priorité du joueur

Travailler sur les endroits que le joueur traverse et voit depuis le sol. La référence est un débarquement en pleine journée, avec la mer à gauche, des ombres qui traversent la plage, du sable humide au premier plan et une jungle haute et dense qui borde les combattants. Garder la visibilité des cibles. Le joueur a écarté le travail sur les rochers éloignés. Il attend des captures du moteur ainsi que la mise à jour jouable.

## Où intervenir

1. Repartir du dernier état de `peps8787/Ovni-updates` et de la base Ovni existante. Charger `res://iska/Plage.tscn` dans Godot 4.4.1 en mode GL Compatibility. La scène de base de la 145 est remplacée par la 153. Les comportements de la 152b restent en place.
2. Lire [Rendu.gd](../outils/153/iska/nacre153/Rendu.gd). Le nœud RenduNacre prépare les matériaux avant la création des lots de soldats. Il réutilise le ciel de la scène. Dupliquer la ressource Sky produisait deux avertissements de textures OpenGL à chaque fermeture sur le banc Linux. Rejouer plusieurs chargements successifs.
3. Distinguer les deux constructions. Sur la plage classique, `Littoral/Mangrove` remplace visuellement les deux anciens décors lorsque le maillage est chargé. Pour une opération, `Plage.gd::afficher148` masque Littoral et crée `AbrisAlina`. Le rendu affecte le matériau au nouveau lot. Conserver les couleurs utiles, les repères au sol et les limites de chaque collision. Ne jamais placer un obstacle visuel au milieu d’un chemin libre.
4. Le point d’entrée est [build.py](../outils/153/build.py). Les données prêtes à charger sont versionnées. [foret.py](../outils/153/foret.py) génère sept lots de géométrie hors ligne avec NumPy. Le binaire contient, pour chaque lot, le nombre de sommets et la taille compressée en uint32 little-endian, puis neuf flottants par sommet compressés avec zlib. Les autres fichiers DAT contiennent des JPEG ou, pour le feuillage, un PNG avec transparence. Inclure ces données brutes dans tout export éventuel.
5. Pour la suite, créer une nouvelle version avec le dernier identifiant publié comme prérequis. Une entrée qui remplace un fichier doit vérifier son empreinte précédente. Conserver les anciens ZIP, y compris les variantes. Ne jamais republier un ZIP modifié sous le même numéro.

## Prochaines améliorations par ordre de priorité

- Prendre deux captures comparables à hauteur d’épaule et une vue d’ensemble, avec les mêmes coordonnées, le même plan et le même instant. Montrer aussi la mission avec l’interface et les temps de rendu sur le téléphone. Vérifier les rangs proches de la ligne d’eau en mouvement.
- Améliorer le premier plan. La mer est encore calculée sur un plan. Tester une houle géométrique peu coûteuse uniquement côté mer, de l’écume qui se retire et des empreintes sur le sable. Garder les déplacements et les collisions inchangés.
- Améliorer les silhouettes proches, la marche, les contacts des pieds et le détail des troncs avant d’augmenter la densité de la jungle. Mesurer la mémoire et le coût de la transparence du feuillage. Vérifier la lisibilité de la vue tactique.
- Donner aux secteurs d’Alina des transitions naturelles tout en conservant la lecture des voies et de l’objectif. Contrôler à la fois un ancien plan hors ligne et une opération de 72 cases. Le générateur et les décisions d’Alina ne sont pas modifiés en 153.

## À préserver et à vérifier

Conserver les sauvegardes, les deux variantes Guardian, les limites de séance, OFF, STOP, les protections thermiques, les postes et les vagues. Ne jamais publier les exports personnels ou les secrets du relais. Rejouer les [contrôles 153](../tests/153/README.md) et compléter sur téléphone par le lancement tactile après redémarrage, la vue extérieure, le passage au sol, les tirs, les renforts et la fin de mission. Les contrôles Linux couvrent le démarrage et le début du combat. Ils ne mesurent pas la chauffe du téléphone.

## Provenance des ressources

Textures CC0 de Poly Haven, adaptées pour le chargement direct dans Godot. [Sable et relief](https://polyhaven.com/a/coast_sand_03), [écorce](https://polyhaven.com/a/bark_brown_02), [sol forestier](https://polyhaven.com/a/forest_leaves_03) et [panorama](https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky). L’atlas de feuillage a été généré pour ce décor. La géométrie forestière provient du générateur inclus. Les personnages et véhicules restent fournis par leur installation d’origine.
