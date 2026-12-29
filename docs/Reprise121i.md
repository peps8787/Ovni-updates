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

## Travaux sauvegardés

Le code et les tests sont au commit `1e3e325`. Le premier commit de mesure est `d364b72` et la première intégration `1f8bf94`. Utiliser la tête de la branche pour bénéficier du suivi des détours et de TEST 188. Vérifier `origin/main`, les dernières publications et le [JTOP initial](Passation121i.md) avant de préparer la suite. Cette branche ne contient aucune donnée utilisateur.

### Refaire les essais

Depuis la racine du dépôt, avec Python 3, Godot et un projet 121h **déjà importé avec la même version de Godot**. Le banc crée une copie temporaire, utilise des profils vides, simule les réponses de Mise facile, puis lance chaque vérification dans un processus neuf. Il lui faut les fichiers du jeu, le journal des installations précédentes, les deux variantes des gardes, les autoloads du laboratoire dont `PontTemple119`, Alina et le modèle de la leçon 1. Le dépôt de correctifs seul ne constitue pas un jeu.

```bash
git fetch origin refs/heads/codex/alina-121i
git switch codex/alina-121i
export GODOT=/chemin/vers/godot
python3 tests/121i/banc.py /copie/du/jeu-121h --test188
```

Si le dépôt est cloné avec une seule branche et que la branche locale manque, utiliser `git switch -c codex/alina-121i FETCH_HEAD` après la récupération explicite ci-dessus. L’option `--test188` exige la carte et les ressources de la 119. Ajouter `--109m` seulement pour simuler, sur la copie temporaire d’un ancien lanceur 109, le remplacement par le lanceur 109m standard ou Play correspondant à son empreinte. Les deux commandes du dernier banc étaient équivalentes à celles-ci.

```bash
GODOT=/chemin/godot-4.8 python3 tests/121i/banc.py /copie/standard-121h --109m --test188
GODOT=/chemin/godot-4.4.1 python3 tests/121i/banc.py /copie/play-121h --109m
```

Pour isoler la construction, utiliser un répertoire temporaire hors de `correctifs/`.

```bash
rep=$(mktemp -d)
python3 outils/121i/build.py "$rep/121i-Alina.zip"
```

Candidat de travail `121i-observation-a92690f650d3`, SHA-256 `653ab0e0e187a2106db92a0722a685f0b50c92424858e5d8e3ca4da6ebfd6946`. Le constructeur vérifie la 121h `121h-termux-40f4b709659e`, les empreintes des éléments réutilisés et les ancres de génération. Le lanceur applique ensuite huit modifications ciblées dans quatre scripts de déplacement. Au total, le journal du candidat couvre 13 fichiers distincts. Toute modification du candidat impose de rejouer les essais sur une base 121h propre. L’identifiant dérive de Diagnostic47, le SHA-256 du ZIP couvre aussi les ancres.

### Où reprendre le code

- [Observation121i.gd](../outils/121i/Observation121i.gd) contient les détecteurs et le journal séparé. [build.py](../outils/121i/build.py) assemble le paquet. [mesure.gdpart](../outils/121i/mesure.gdpart) s’exécute avant le retour anticipé de `presence70()`. Le combat reprend l’identifiant de `Journal109s` et son numéro. L’arrêt ou le changement de scène libère les abonnements. Les limites thermiques restent celles de `Atelier109.surchauffe`.
- **Laboratoire → Observation physique**, également accessible par **Mes progrès**. Active par défaut, l’observation se suspend et se reprend indépendamment du pilote. Le panneau affiche les fiches et les réserves. Les deux exports utilisent `cerveau121c.observation121i`. Les fiches restent distinctes des erreurs de programmation. Elles ne déclenchent ni ordre, ni correction, ni entraînement, ni requête Termux.
- Les positions des pas sont exprimées dans le repère local du terrain. Le refus n’est émis qu’après épuisement des directions par le code de déplacement. Dans le hall, le détour temporaire de 0,65 s, recalculé après 0,85 s, n’annule pas l’objectif. La première version du détecteur manquait ce cas. Le test vérifie maintenant `dont_detours` et 150 refus sur chacune des deux variantes de `HallGuard`.
- Les capsules et les cinq points de pose sont en coordonnées mondiales. La grille se renouvelle par tours de 16 unités par pas de physique. Six poses simultanées au maximum, 256 suivis de blocages et 256 de contacts. Le journal conserve les 48 dernières fiches et signale les évictions. `cpu_us` et `pic_us` couvrent l’échantillonnage, `cpu_refus_us` les rappels de pas refusés. Les compteurs de couverture comptent des passages, une unité pouvant être lue plusieurs fois.
- Deux générations locales `user://observations-121i-0.json` et `-1.json` alternent avec vérification avant renommage. Sauvegarde à la suspension manuelle, à la pause, en veille, à la fin de combat, au changement de scène et à STOP. Une fermeture brutale peut perdre les mesures depuis la dernière écriture. Si les deux copies sont illisibles, les conserver et arrêter uniquement l’observateur. Les exports de secours restent identifiés. Le constructeur inscrit le script dans `SCRIPTS70`, le charge via `script70`, met à jour les trois secours et recalcule la paire Diagnostic47 / Atelier109.

### Seuils de travail et tests

| Hypothèse | Critère provisoire | Témoins vérifiés |
| --- | --- | --- |
| Blocage | Au moins 6 pas refusés pendant 1,5 s ou plus, but à 2 m ou plus, écart à la position de départ ≤ 15 cm, variation du but ≤ 50 cm | Poste, marche libre, destination atteinte, ordre remplacé, contrôle, déploiement, mort, suspension, chaleur, pause, intervalle perdu |
| Collision entre soldats | Deux capsules verticales de même zone, dénivelé ≤ 35 cm, pénétration horizontale ≥ 24 cm pendant au moins 0,8 s et 4 mesures | Simple proximité, autre étage et croisement bref |
| Relevé | Saut d’un segment ≥ 60 cm en 80 ms au plus, ou rotation du tronc ≥ 50° avec variation de flexion < 8° | Pose articulée, segment masqué, changement de niveau de détail, mort, transport et trou de mesure |

- Sur les deux moteurs, la trace des positions du scénario de référence reste identique avec observation. Les poids, la mémoire et les permissions sont comparés avant et après le scénario. Les trois fiches du scénario principal correspondent dans les deux exports relus sur disque. Un nouveau processus retrouve les trois identifiants distincts. Tests de copie tronquée, des deux générations illisibles, de l’export sans réseau neuronal et de l’export de secours.
- Mise facile hors ligne avec le menu 121h en mémoire, demande de relance 109m, redémarrage, vérification des 13 empreintes, accès au laboratoire et relecture d’une observation neuronale enregistrée avant installation. Relecture des leçons de code, d’Impératrice, de Rex et d’Innovation. Pour Experience121c et Observation121i, refus de la copie ou du journal altéré, puis réparation manuelle et vérification de la sauvegarde de l’ancien fichier.
- Scène `origine119/Test188.tscn` sous Godot 4.8, sans passer par le menu principal. Après lancement, 78 soldats sur le parvis et 26 évaluations du pilote au point de contrôle. Une pause, une reprise dans la même session et une fin provoquée par le test. Deux passages ont donné chacun 1 857 échantillons et aucune alerte, avec respectivement 152 et 161 pas refusés. Les pics CPU d’échantillonnage mesurés sur ces deux passages étaient de 5,28 et 4,17 ms sous Linux, hors rappels de pas refusés. Il n’y avait ni relevé ni garde intérieur dans cette séquence. Les essais intérieurs et les poses sont provoqués séparément. Ces chiffres ne mesurent ni le taux de victoire ni la précision sur le téléphone.
- [Relais 121h](../tests/121h/relais.py) sous Godot 4.8, 13 passages avec des relais locaux et un modèle simulé, y compris arrêt, déconnexion, chaleur et indisponibilité. C’est une vérification de compatibilité. La réflexion tactique facultative de la section 7 reste à construire.

## Prochain travail conseillé

1. Vérifier en priorité la campagne et le Temple complet, avec le vrai Clone du téléphone. Rejouer [Escouade.gd](../tests/121b/Escouade.gd), [Pause.gd](../tests/121f/Pause.gd), la veille Android, la sonde absente et les réparations de Diagnostic47, Atelier109 et Recherche109c. Comparer les coûts en bataille avec et sans observation. Confirmer l’affichage et l’export réel vers Téléchargements.
2. Ajouter des preuves de contact avec le décor et de traversée de paroi en réutilisant les tests déjà exécutés par le moteur. Gérer les portes et les étages. Distinguer aussi le survivant resté au sol. Étalonner les seuils sur des scènes annotées, conserver les références par famille et contexte, puis mesurer les cas manqués et les fausses alertes sur une mission inédite. Les compteurs d’incomplétude actuels peuvent compter deux fragments d’un même épisode interrompu.
3. Reprendre les sections 7 à 10 du [JTOP](Passation121i.md). Préparer la réflexion Termux facultative et le bilan de deux batailles, les questions hors ligne, l’attribution prudente des conséquences puis l’évaluation des leçons. Ne pas utiliser les alertes physiques comme récompenses ou erreurs du pilote. Garder les leçons, décisions et observations dans des rubriques distinctes.
4. Aucune diffusion de la 121i n’a été faite. Les essais hors ligne n’attestent pas le fonctionnement d’une future archive publique. Ne pas joindre de sauvegarde ou d’export personnel aux travaux.
