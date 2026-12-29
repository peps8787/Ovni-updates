# Reprise 121i · Observation physique en chantier

Branche de travail `codex/alina-121i` issue de `3318b30`. Lire aussi [le JTOP](Passation121i.md). La version publique de départ est la 121h. Aucun déploiement depuis cette branche.

## Témoin mesuré avant les changements

Dans une copie jetable du laboratoire, avec des profils isolés, installation de 121e, f, g et h sur 121d. Les dix empreintes de la 121h correspondent aux fichiers, au manifeste et au journal de Mise facile. Guardian accepte le projet après relance. Copier [Temoin.gd](../tests/121i/Temoin.gd) à la racine d’une copie du jeu importée et lancer `godot --headless --path COPIE -s Temoin.gd` avec un HOME de test et sans redirection XDG vers un profil personnel.

Résultats identiques sous Godot Linux 4.4.1 et 4.8, pas de 1/60 s. Quatre voisins à 85 cm autour du soldat ferment toutes les directions dans le code de déplacement. Le banc fournit les voisins à la requête spatiale et appelle directement le vrai `move_guard`. Le poste témoin n’appelle aucun déplacement.

| Cas de 2,5 s | Tentatives | Pas refusés | Distance |
| --- | ---: | ---: | ---: |
| Poste | 0 | 0 | 0 m |
| Encerclé | 150 | 150 | 0 m |
| Voie libre | 150 | 0 | 7,802 m |

Pour le relevé, le test instancie un soldat, active son pantin et impose une pose couchée avant d’appeler `recover`. Sur les 36 images de l’interpolation, la tête gagne 1,690 m de hauteur au total. Au rattachement, la racine et la tête se déplacent chacune de 1,027 m dans cette configuration. Une mesure de la racine seule ne permet pas de qualifier le rendu.

Empreinte de la trace des positions et des poses sur ces deux bancs avant modification `909d74ff77d8fe43250997a975bffd09ad02144c267ee9d8b5312c755d70e4d1`. Refaire le témoin sur chaque vraie base avant de comparer.

**Limites.** Le laboratoire est reconstitué à partir du dépôt de jeu et des correctifs. Certaines ancres anciennes de Clone, dont celles liées aux impulsions, manquent à la source disponible. Le test ne passe pas par `pas_appui`, la décision tactique ni la chute libre. Aucun résultat Android ou visuel. Ne jamais distribuer ce laboratoire.
