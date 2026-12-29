# Passation pour le prochain Codex · Temple et entraide en V188

> Cette note précède la réalisation. Voir [le correctif 121k et ses essais](Alina121k.md).

**Point de reprise après la [121j](Alina121j.md)** · Le joueur demande de sauvegarder le travail et de confier la suite au prochain Codex. « 121k » désigne le chantier. Aucun nouveau comportement de combat ni ZIP de mise à jour n’est livré avec cette note. La 121j reste la version du jeu de référence, au commit `157ebb54ec32a0025167b7e98a69af4658a57c1a`.

## Ce que montrent les essais du char et de l’embuscade

Le joueur a vu Alina perdre ses alliés, hésiter entre assaut et repli en moins d’une seconde et finir à terre à répétition. Il a remarqué qu’elle apprenait « deux fois plus vite » malgré ses échecs. Les deux exports confirment une accélération du **nombre de résultats enregistrés par minute de combat**.

| Combats terminés avec télémétrie directe | Temps de jeu cumulé | Résultats appris | Par minute |
| --- | ---: | ---: | ---: |
| 21 à 24, avant la série | 512,501 s | 181 | 21,19 |
| 25 à 35, nouvelle série | 418,768 s | 352 | 50,43 |
| Dont 28 à 35, huit fins à 0 PV | 228,717 s | 238 | 62,44 |

Le rythme est multiplié par **2,38** entre les deux premières lignes. Calculer la somme des `releve121e.direct121e.apprentissages` divisée par la somme des `bilan.ms`, puis multiplier par 60 000. Les combats 1 à 20 ne donnent pas de compteur direct exploitable. Les interruptions sont exclues de ce calcul.

- La mémoire du réseau passe de 213 à 653 résultats. Les 213 premiers restent identiques. Les 440 ajouts comprennent 352 résultats en combats terminés et 88 dans les relevés interrompus. Le total de victoires reste à une.
- Les 440 ajouts comprennent 217 observations d’assaut, 150 de trajet, 39 de garde et 34 de repli. Sur les replis, le jeu classe 28 résultats en échec et 6 en réussite. Le compteur de reprises de la tactique de repli de Rex passe de 0 à 7.
- Combat 35, sur la même cible, Alina choisit repli à 21,0 s, assaut à 21,2 s, puis repli à 21,4 s. Vérifier la stabilité des décisions sous pression et mesurer si elle s’éloigne, gagne un couvert et cesse de prendre des dégâts. Le seuil de repli à 22 PV est déjà programmé sous certaines conditions.
- Les exports regroupent plusieurs situations. Le réseau utilise notamment les PV, l’énergie, le secteur et les effectifs. Il ne dispose pas d’une entrée identifiant directement le char. La fréquence des retours ne mesure ni la maîtrise d’une tactique antichar ni un doublement de l’efficacité. Pour isoler l’effet du char, comparer des vagues identiques avec et sans char, puis avec embuscade, à durée et difficulté comparables.

Les sauvegardes personnelles, les leçons, les clés et l’association Termux restent privées.

## 1. Finir la mission du Temple dès que le hangar est sécurisé

Le joueur veut arriver au hangar, neutraliser la défense locale et obtenir l’écran de victoire. Il signale une cinématique désactivée. Conserver cette désactivation et rendre la victoire indépendante du film.

- Dans la campagne, `play/Operation.gd`, `mission_step()` vérifie encore le passage des étapes antérieures, la distance de 2,8 m au repère et la visibilité depuis la caméra. Au stade 8 viennent la garnison, le dialogue éventuel de G2 puis `sortie39`, `hostiles39()` et `ovni_positions`. Même si le hangar est vide, des ennemis d’autres salles peuvent bloquer la fin. `end(true)` revérifie les conditions globales avant `fin21()`. L’appel à `escape93()` se situe après ces contrôles.
- Dans `origine119/play/Operation.gd` (TEST 188), la variante est différente. Elle exige le dernier repère et appelle aussi `escape93()`. Inspecter les deux fichiers sur la version réellement installée. Les deux chemins passent par `temple93/Siege.gd` ou son équivalent sous `origine119/`. La zone « Hangar » déploie 12 défenseurs. Le plancher est à 5,75 m, avec un autre étage au-dessus.
- Détecter la présence du joueur dans le vrai hangar au bon étage. Attendre la fin du déploiement, compter les hostiles vivants de la garnison et les autres hostiles réellement dans la salle. Exclure les morts, ralliés et fugitifs. Afficher le nombre restant et guider vers le plus proche. Une fois la zone vide, autoriser la fin locale même si un objectif annexe ou des soldats du parvis subsistent. Conserver la défaite quand le joueur est à terre. Éviter les doubles fins et les objectifs fictifs.
- Conserver le cessez-le-feu, le nettoyage et le bilan de mission. Vérifier `save_progress()` qui ignore actuellement certains combats et `Autonomie107.conclure107()` qui compte une victoire personnelle si la mission est gagnée et Alina encore en vie. Vérifier le compteur après réouverture et distinguer la victoire du joueur du sort d’Alina. Ne pas reclasser rétroactivement les défaites.

## 2. Envoyer de petites escouades contre Alina en V188

La cible demandée est la bataille officielle V188 avec ses vagues. Couvrir « Lancer la bataille », « Campagne complète • Alina » et l’entrée « TEST 188 • Bataille d’origine » en respectant les différences des scripts. Laisser le mode observation et les visites hors de cet exercice.

1. Prendre **cinq ennemis** ordinaires d’une vague, une seule escouade à la fois, puis ménager une pause entre les groupes. Préférer les troupes déjà présentes pour respecter le budget mobile. Dans `ztt/Battle53.gd`, voir `gerer116b`, `lancement116b`, `vague116b` et la limite de 60 actifs. L’autre variante utilise `origine119/ztt/Battle53.gd` et `waves()`. Épargner les chefs, escortes, unités en déploiement, personnages de scénario et alliés convertis.
2. Leur faire approcher Alina avec la navigation et les collisions existantes. Dans les deux `powers/Actions.gd`, intégrer le choix de destination avant le calcul du déplacement, puis la visée avant le choix de tir ordinaire. Vérifier portée, ligne de vue, murs, cadence, précision et `ready_to_fire()`. Utiliser `spawn_bolt()` et `intercepter107()`. La capsule peut déjà intercepter un projectile de passage. Cela ne suffit pas à prouver qu’un soldat a visé Alina.
3. Relâcher le ciblage si Alina disparaît, est KO ou change de mode, si Guardian ou l’IA sont coupés, lors d’un STOP, d’une pause, d’une entrée au Temple ou de la fin de partie. Préserver les ordres du joueur. Aucun dégât automatique, aucune réponse imposée à Alina.

## 3. Faire progresser l’entraide en mouvement

Dans `ovni/Autonomie107.gd`, `commander108()` rend le groupe quand le joueur s’éloigne de plus de 0,40 m du point mémorisé et attend 1,5 s de stabilité avant de recruter. C’est une piste concrète pour expliquer pourquoi Alina se contente de suivre quand le groupe avance. `analyser()` cherche surtout les ennemis autour du centre choisi, sans faire d’un tir sur un équipier une priorité explicite.

- Maintenir jusqu’à cinq alliés disponibles en marche en mode autonome. Conserver la priorité des ordres manuels et rendre les soldats au changement de zone ou à l’arrêt de l’IA.
- Observer un allié effectivement visé ou blessé et son agresseur visible. Proposer au pilote une interception, un tir de couverture ou la concentration des tirs de ses équipiers. Lui laisser choisir son arme, la formation, le maintien de position ou le repli. Réutiliser `cibler121()`, `formation121()`, `tir_escouade121()` et `evaluer_groupe121()`. Respecter les alliés dans la ligne de tir.
- Mesurer par vague les ennemis affectés, les tirs dirigés sur Alina, les impacts, les ordres réellement reçus, la riposte, les pertes du groupe et son avancée. Relier la réaction au même ennemi et au même allié dans une fenêtre courte. Classer les observations ambiguës comme indéterminées. Comparer les résultats dans le laboratoire et les exports.

## Reprise technique

La reconstitution locale a permis de retrouver les empreintes de `play/Operation.gd`, `Parvis.gd` et `ztt/Battle53.gd` de la collecte 118. L’empreinte de `powers/Actions.gd` diffère. Vérifier ses points d’insertion sur la copie cible avant tout paquet. Éviter d’appliquer deux fois les changements concurrents de 107 et 107b.

Le banc existant `tests/121f/Combat.gd` a été exécuté sous Godot 4.7.2 Linux sans rendu sur une copie de travail 121j reconstituée, avec des profils temporaires. Les modes TempleV9, Campagne118 et Test188 ont atteint DIRECT_OK. OFF a atteint OBSERVATION_OK. Campagne118 a aussi atteint REPRISE_FOCUS_STOP_OK, avec quatre ressources encore utilisées à la fermeture. Des avertissements d’import B2 subsistent. Ces essais de référence ne couvrent ni la future victoire, ni la nouvelle escouade, ni Android.

Avant diffusion, tester en particulier le dernier garde vivant, la salle non chargée, le mauvais étage, le dernier garde vaincu par un allié, la victoire unique après relance, les vagues successives, la ligne de vue bloquée, le KO, STOP et les ordres manuels. Les corrections validées peuvent dépendre des numéros de ligne de `Autonomie107.gd`. Préserver les ancrages ou migrer explicitement les fiches. Contrôler `Revision109.gd`, `Memoire109.gd`, `Diagnostic47.gd`, les trois secours et les deux lanceurs de Mise facile. Conserver les neurones, les leçons, les créations B2 et l’association Termux.

### Outils pour reproduire le diagnostic

- [Comparer deux exports](../outils/121k/bilan.py) avec `python3 outils/121k/bilan.py AVANT.json APRES.json`. Le script lit les exports localement et affiche uniquement les agrégats. Sur les deux exports du joueur il retrouve 2,38, les 440 observations et les 7 reprises de Rex.
- [Repérer les variantes de scripts](../outils/121k/rejouer.py) avec `python3 outils/121k/rejouer.py --inspecter CHEMIN_PROJET`. Le mode `--base CHEMIN_TEMPLE_4.4.1 --sortie DOSSIER_NEUF` rejoue uniquement les changements utiles à la comparaison des sources. Le script exclut notamment les médias, l’IA, le lanceur et TEST 188. Son résultat est une reconstitution partielle destinée à la lecture. Le banc Godot a utilisé une copie 121j importée séparément.
- Dans la reconstitution, utiliser la variante de `engine/PlayerV2.gd` de la base Temple 4.4.1 pour la campagne. La variante issue d’une autre branche demande `ailes_combat`, absent de l’Operation reconstituée. Les autres passages non retrouvés lors de la relecture concernent Clone, RearGunship, Controls et PlanV10. Ne pas remplacer ces fichiers sur le téléphone pour faire correspondre le banc.
- Sur une copie jetable du jeu importée, placer [Combat.gd](../tests/121f/Combat.gd) à la racine. Lancer `godot --headless --fixed-fps 60 -s Combat.gd -- TempleV9`, puis répéter avec `Campagne118`, `Test188` et `OFF`, avec un profil vierge distinct à chaque fois. Le banc modifie le profil de test. Vérifier les messages de fin et les erreurs de script dans chaque journal.
