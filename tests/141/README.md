# Contrôles de la 141

[Guide du joueur](../../docs/JT-correctifs.md#141--cartes-3d-de-zéro) · [Passation](../../docs/Passation141.md) · [Construction](../../outils/141/build.py)

| Élément | Valeur |
| --- | --- |
| Source avant travaux | `e308bf8603024ddebd59ba285bea2df50915db0e` |
| Relais | [c286fd1](https://github.com/peps8787/Ovni-updates/blob/c286fd13bc17b1cf76b33a94468a3811bb243f56/docs/alina141.sh) |
| Parent | `140d-gestes-32d0586abe05` |
| Paquet | `141-cartes-dc506b5d7a27` |
| ZIP | `141-Cartes-3D.zip` · 32 658 octets |
| SHA-256 du ZIP | `e9e38d4bef6dacc53d5261abf3c7f13d68dc47ce5f00b1f78d03d458d6a1a290` |

## Livraison vérifiée

Le [workflow 53179372762](https://github.com/peps8787/Ovni-updates/actions/runs/53179372762) a réussi sur [2008bef](https://github.com/peps8787/Ovni-updates/commit/2008bef3d6f8eeca856a15ac594d0c74e88b4144). Le [ZIP public](https://github.com/peps8787/Ovni-updates/releases/tag/maj-e9e38d4bef6dacc5) suit la 140d dans le catalogue. Le [contrôle](resultats/publication.log) a comparé les octets et le SHA-256 avant les installations [standard](resultats/public-normal.log) et [121y-bis](resultats/public-bis.log). Chaque copie a reçu un correctif puis affiché « Jeu à jour ». Aucun fichier de `ovni/` modifié. Les résultats publiés regroupent les lignes de contrôle des bancs.

Le [secours réel](resultats/dernier.log) a produit [Sable Verticale](sable.json), 22 × 22 m, six volumes, avec une réponse de quota 3036 simulée puis le vrai Qwen 2.5 3B Q4_K_M sur CPU. Son [rejeu Godot](resultats/sable.log) a trouvé une route jusqu’à la destination, avec 82 polygones de navigation. Des essais de développement ont aussi produit des plans refusés, notamment une scène dont tous les objets étaient en hauteur. La production de cartes valides n’est pas garantie à chaque tentative. Les [contrôles du relais](resultats/robuste.log) couvrent aussi l’échec des deux propositions locales et la persistance du quota après redémarrage.

La première vérification du trajet après deux trames physiques s’est révélée trop précoce lors d’un essai. Le banc attend désormais la synchronisation du maillage et vérifie toujours la destination. Les deux réinstallations publiques ont passé ce contrôle. [Archive vérifiée](resultats/archives.log).

## Nature des essais

- Linux et Godot 4.4.1 sans affichage. Deux copies importées de la 140d avec le modèle de la 135. Aucun appel au compte Cloudflare du joueur ni essai sur son téléphone. Les essais ne renseignent pas sur le débit, les FPS ou la chauffe Android.
- [Cartes](cartes.py) lance le vrai relais 141 sur la boucle locale avec une association temporaire. Le test simule la réponse distante et le quota 3036. Il rejoue ensuite [la réponse brute du 3B](astre-brut.json) obtenue via llama-server et vérifie sa [conversion](rejeu3b.json). Le jeu ne contient aucun de ces plans de test. L’origine affichée pendant ce banc indique le chemin simulé.
- [Test Godot](Cartes.gd) avec la vraie galerie et les contrôles d’ouverture du jeu. Le banc règle la liaison et fait avancer le cycle, sans déclencher le bouton de création pour la première carte. Vérification du refus de commandes dans le titre, de la taille des objets, des copies déplacées et d’une pièce de hauteur négative. Une carte distante de test et la carte du 3B sont lancées dans Test libre 3D. Contrôle des positions des collisions et d’un chemin de navigation jusqu’au but. Aucune victoire en combat déduite de ce contrôle.
- [Archive](Archive.gd) sur copie de l’export du joueur, hors dépôt. Relecture de 171 événements et vérification des 21 plans à l’identique et des favoris après ajout et relecture d’une nouvelle carte. Cette vérification ne remplace pas un test de migration Android.
- [Gestes](gestes.py) rejoue le test de la liaison 140d contre la 141. [Carnet](Carnet.gd) vérifie la reprise de 12 gestes, du programme, des archives et statistiques, l’apprentissage du treizième, le refus du doublon et la relecture jusqu’à 768 entrées synthétiques.
- [Installation](verifier.sh) utilise le lanceur du jeu, un catalogue de test et des profils jetables. Contrôles des deux variantes, des refus de prérequis et divergences, du journal, des huit copies de sauvegarde, du deuxième passage, des titres, de Guardian et des secours. Les fichiers de `ovni/` sont comparés avant et après.
- [Publication](publication.py) vérifie le téléchargement public, le manifeste et les commandes de démarrage. Il simule le lancement du script téléchargé et le refus d’un fichier altéré.

## Reproduire sur des copies

Utiliser des dossiers de sortie neufs. Garder le port 18771 libre. Pour le test facultatif du vrai secours, lancer llama-server sur 127.0.0.1, port 18770, avec Qwen 2.5 3B Instruct Q4_K_M et un contexte de 2 048 jetons. Les réponses varient et une géométrie refusée ne doit pas être enregistrée.

```bash
bash -n docs/alina141.sh
python3 -B outils/141/build.py
python3 -B tests/141/publication.py "$PUBLIC"
bash tests/141/verifier.sh "$BASE_140D" "$SORTIE" "$PUBLIC"
bash tests/141/verifier.sh "$BASE_140D_BIS" "$SORTIE_BIS" "$PUBLIC"
python3 -B tests/141/relais.py
python3 -B tests/141/secours.py
```
