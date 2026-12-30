# 123i · Embarquer dans TEST 188 original

Dans **Mise facile**, installe les correctifs proposés puis ferme et rouvre le projet Godot. Lance **TEST 188**. Pour retrouver les deux modèles dans la même bataille, conserve la rotation B/C. Un choix de modèle fixe reste prioritaire.

## Monter à bord

1. Sur le parvis, regarde la navette voulue et touche **JETPACK**. Le bouton fonctionne dès le compte à rebours, en interface complète et épurée. Au clavier, utilise Espace.
2. Le jetpack passe par une porte latérale et se coupe au contact du pont. Le joystick déplace le personnage. Glisse à droite pour tourner la caméra. Le blaster, le sabre et les pouvoirs utilisent les commandes habituelles.
3. Marche vers une ouverture ou touche **DÉCOLLER** pour sortir en vol. Pour remonter, coupe la propulsion si elle est encore active, puis touche à nouveau **JETPACK**. Un obstacle infranchissable rend le contrôle du vol au joueur.

Chaque première navette emporte 16 soldats déjà visibles. Les renforts descendent en rappel après 8,5 secondes d'approche et 10 secondes de vol stationnaire. Les deux tireurs aux portes couvrent leurs camarades, puis les rejoignent. Le transport vide attend encore au moins 8 secondes et reste sur place tant que le joueur est à bord. Le jetpack dispose de 12 secondes de carburant. Il se recharge au sol et dans la cabine.

## Reprise du développement

Le correctif exige `123h-diagnostic-1fd7b49e876c`. Son identifiant est `123i-embarquement-419edddc59bc`. Le SHA-256 du ZIP est `6e7b43908b411d299b365ac2ff2b6569f17452daad751ba81d41e339202e055b`.

Le test de scène porte sur `res://origine119/Test188.tscn`. Les scripts partagés conservent leur chemin habituel dans les autres modes. L'escadrille utilise les deux transports réels dès le départ. Le drapeau de la première vague empêche leur duplication au lancement du combat. Les deux fichiers `renfort123/B.dat` et `C.dat` restent ceux de la 123h, vérifiés octet par octet avec les modèles fournis.

- `Pont.gd` ajoute des volumes de collision sous et sur le pont, des cloisons, un plafond et des montants autour des ouvertures. Le facteur 1,5 s'applique à la coque et à son pont. Les combattants conservent leur taille.
- `Vol.gd` instancie le manifeste une seule fois. Chaque passager est un combattant du jeu. Le même objet rejoint la file d'admission, la corde puis le combat au sol. Les morts sont retirés de la file. La visée de la coque tient compte de ses propres collisions.
- `Jet.gd` utilise le corps `Marche` et la caméra du joueur. Les déplacements testent la capsule. L'assistance choisit une porte proche selon la position et le regard, franchit les bordures, contourne le dessous et suit le plancher mobile. En vol libre à l'extérieur, la consigne minimale est de 8,5 m.
- Le générateur vérifie les passages à remplacer avant de constituer l'archive. Depuis la racine du dépôt, exécuter `python3 outils/123i/build.py /chemin/vers/jeu-123h`. Le ZIP contient trois scripts et les modifications ciblées de neuf scripts existants. Il ne contient aucun modèle, enregistrement de jeu ni rapport personnel.

## Résultats sur copies de test

Les tests ont utilisé le moteur Linux, le menu d'origine et un répertoire utilisateur de test. L'installateur conserve ses contrôles, ses dépendances et ses journaux. Le banc remplace seulement le téléchargement par la lecture des ZIP locaux dans l'ordre des publications et intercepte l'affichage final. Les essais de combat utilisent des copies reconstruites du projet. Les essais tactiles simulent les formats d'écran et les pressions. Un téléphone ou une tablette Android physique reste à tester.

| Essai | Résultat observé |
|---|---|
| 123h standard, Godot 4.4.1 et 4.7.2 | Un correctif installé, douze empreintes conformes, zéro réinstallation. La progression témoin, la scène du Temple, le duel, Alina, les modèles et les fichiers du mode bis contrôlés sont inchangés. |
| Ancien duel 121y, Godot 4.7.2 | L'empreinte `dfe56cf8…` reproduit le refus de la 123f historique. Les paquets de compatibilité déjà publiés reprennent la file. Les quatre étapes 123f, 123g, 123h et 123i s'installent, puis le compteur reste à zéro. |
| Embarquement, Godot 4.4.1 et 4.7.2 | B et C à l'échelle 1,83 contre 1,22. Deux équipages de 16. Dans la partie testée, 8 éliminations à bord et 24 soldats distincts arrivés au sol, dont 6 de la 212e. Aucun mort réapparu. Tirs de couverture des deux navettes. |
| Accès et commandes | Cinq points de départ par modèle, dont la verticale sous la soute. Plancher, fond et plafond détectés. Marche, rotation, blaster, éclairs, sortie à pied et en vol. Bouton activable en 1800 × 810 et 1440 × 1080, avec et sans épuration. |
| Vol continu, Godot 4.7.2 | Depuis le départ, chaque appareil a été atteint en 3 secondes avant le signal du combat. Le même personnage a marché pendant le vol, décollé puis rejoint la navette par l'autre côté. |
| Duel et diagnostic | Entrée déclenchée au niveau du parvis. Anakin au centre puis actif avec 650 PV et quatre gardes. Un coup de sabre lui retire des PV. Diagnostic intègre, signalement local relu dans le rapport Alina 123h. |
| TEST 188 bis | Ouverture depuis le menu, jetpack de 4 secondes et coques d'échelle 1,22 conservés. |

### Rejouer les tests

Sur une copie importée, placer les scripts de `tests/123i` et les ZIP `correctifs/123*.zip` à la racine du jeu. Partir de la 123h ou de la 123e avec le duel 121y pour le parcours de compatibilité. Utiliser un profil de test distinct et lancer les commandes depuis cette copie. L'installation modifie la copie. Attendre la ligne VALIDÉ à chaque lancement et contrôler les éventuelles erreurs dans le journal.

```sh
godot --headless --quit-after 150 -s Installation.gd
godot --headless --fixed-fps 30 --quit-after 90 -s Embarquement.gd -- Test188
godot --headless --fixed-fps 30 --quit-after 600 -s Continu.gd -- Test188 0
godot --headless --fixed-fps 30 --quit-after 600 -s Continu.gd -- Test188 1
godot --headless --fixed-fps 30 --quit-after 90 -s Acces.gd -- Test188
godot --headless --fixed-fps 30 --quit-after 90 -s Acces.gd -- Test188Bis
```

Le test de déploiement avance les horloges de manière contrôlée. Le test Continu laisse tourner la boucle normale, maintient les PV du joueur pour isoler le trajet et vérifie l'identité du personnage. Le test du duel positionne le personnage au seuil de l'étape du parvis. Les essais ne couvrent pas une campagne complète.
