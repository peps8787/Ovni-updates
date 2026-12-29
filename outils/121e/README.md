# Reprise Codex · Alina 121e

Le joueur demande de transmettre le travail à un autre Codex. Cette branche sert à la reprise. La base est la 121d, commit `e16713e`. **Attention, une fusion sur main avec le ZIP déclenche la diffusion automatique par Mise facile.** Lire `AGENTS.md` et `docs/Reprise109k.md`.

## État de la livraison

- [Correctif candidat](../../correctifs/121e-Alina.zip) · `121e-direct-f8620680463b`. Il exige `121d-pilote-7d0271d51635`.
- SHA-256 du ZIP · `c510748a99d415c4d932441893e8ba9739c0bab386999bda611cb9614dd56f6c`.
- [Diff des neuf scripts](direct.diff) et [générateur](build.py). Depuis la racine du dépôt, lancer `python3 outils/121e/build.py` puis `sha256sum correctifs/121e-Alina.zip`. Le générateur part des ZIP publics, recalcule les empreintes des scripts protégés et met à jour les secours. Ne jamais contourner Guardian.
- [Quatre scripts en clair](lecture/) pour la revue. Ces copies correspondent à la version testée. Pour modifier le correctif, modifier le diff puis reconstruire et resynchroniser ces copies. PoidsAlina et Experience121c restent ceux de la base. Aucun export personnel requis pour reconstruire.

## Vérifier le cerveau dans le jeu

1. Dans `Diagnostic47.gd`, voir L354 pour l’instanciation, L455–457 pour le début du relevé, L4993 pour le bandeau et L5114 pour le retour en premier plan. La perte de focus en bataille active conserve le contrôleur. Vérifier la pause manuelle, STOP et le verrou Guardian sur le téléphone.
2. Dans `Autonomie107.gd`, voir L453 et L1044–1106. Le contrôleur transmet la situation et les choix permis. [Pilotage121.gd L65–111](lecture/Pilotage121.gd#L65) calcule les cinq risques et compare le gagnant avec et sans les deux entrées de risque. Une seule décision est exécutée. Le seuil des 200 épreuves concerne l’avis supplémentaire garde/assaut. Le pilote utilise les risques dès la première décision.
3. L1178–1222 relie les résultats observés à l’action. Les commandes secondaires abandonnées ne reçoivent plus le crédit de l’action stable. [NeuronesAlina.gd L263–315](lecture/NeuronesAlina.gd#L263) traite la file différée et met à jour les matrices. [Experience121c.gd L71](lecture/Experience121c.gd#L71) borne à 0,06 l’ajustement historique.
4. Activer **Menu IA**, quitter le mode épuré, lancer un combat. Le bandeau indique évaluations, écarts et résultats appris. Dans l’export, inspecter `cerveau121c.direct121e`, les empreintes `poids_debut` et `poids_actuels`, `dernier_ecart` et les douze derniers apprentissages. Les consultations incluent les décisions à option unique. Les écarts mesurent le rôle des risques dans le classement, y compris les déplacements. Le compteur changements compare uniquement l’action principale à la règle de base.
5. [Essai long Test188](../../tests/121e/Test188-3000.txt) avec Godot 4.4.1 sans écran, profil neuf, 3 000 images physiques après lancement. 379 évaluations, 1 059 consultations, 51 résultats appris, 2 écarts sur 727 comparaisons, dont un déplacement de tenir vers deborder. L’action principale a changé 0 fois par rapport à la règle. Les résultats varient entre parties. Aucune conclusion sur le taux de victoire.

## Autres corrections et limites

- `Journal109s`, `Observation109`, `Rapport109s` enregistrent des bilans partiels et un index de fin des 512 premiers incidents (rang, type, temps, zone). Un fait récupéré par index porte `index_seul`. Les coordonnées perdues restent inconnues. Le test de 77 faits est synthétique. Les huit anciens incidents signalés ne sont pas restaurés. L’export brut demandé pour le diagnostic historique n’a pas été retrouvé.
- `Autonomie107.gd` L1390 et L1431 traite les détours à gain cumulé négatif et trois refus de poste. Tester sur les vrais obstacles du hall. Le diagnostic de renforts dans `Performances116.gd` L399 compare FPS et temps d’image dans la même zone et le même segment. La causalité reste à vérifier.
- `Atelier109.gd` L655 et L778 permet de parcourir les brouillons et de vérifier le refus sur disque. Laisser au joueur le choix de valider ou refuser ses quatre fiches. Les seuils de base dans `Autonomie107.gd` restent repérables aux lignes 437 (sortie d’épuisement à 45), 491 (arrêt à 1,53 m), 608 (début de frappe à 1,93 m avec angle et énergie), 624 (contact à moins de 0,52 m et passage libre), 918 (poste en retrait optionnel), 945 (tangente opposée optionnelle).

## Tests et travail restant

Utiliser une copie jetable du jeu complet à jour, jamais le profil du joueur. Copier les deux scripts de `tests/121e/` à la racine du projet 121e. Sous Linux, exécuter depuis cette copie avec un HOME temporaire différent à chaque passage.

```bash
for mode in Test188 Campagne118 TempleV9 OFF; do
  HOME="$(mktemp -d)" godot --headless --fixed-fps 60 --quit-after 350 -s Direct.gd -- "$mode"
done
HOME="$(mktemp -d)" godot --headless --fixed-fps 60 --quit-after 350 -s Controles.gd
HOME="$(mktemp -d)" godot --headless --fixed-fps 60 --quit-after 3500 -s Direct.gd -- Test188 3000
```

Vérifier les marqueurs de succès et l’absence de `SCRIPT ERROR`. Godot peut rendre le code 0 après une assertion. L’essai long archivé précède l’ajout de la corruption volontaire du journal et ne contient aucun incident injecté. Le script actuel injecte les 77 faits après le relevé.

- Essais passés sur cette machine avant l’ajout du test de corruption, dont Test188, Campagne118 avec reprise et STOP, TempleV9, OFF, Reseau, Controles (bascule assaut vers garde, obstacle, performance, refus de brouillon). Transition simulée avec les scripts `tests/121/MiseFacile.gd` et `tests/121/Relance.gd` réussie depuis 121d avec conservation des poids du profil de test.
- [Test de corruption réussi](../../tests/121e/Test188-index.txt) avec 77 faits et une entrée partielle retrouvée par index. Le premier essai supposait à tort que le premier lot contenait un incident. Il peut s’agir d’un simple point de sauvegarde. Le test cherche désormais le premier lot de faits avant le lot final.
- Vérifier sur Android le retour de Termux, une pause manuelle, les commandes tactiles en petite fenêtre, un arrêt puis redémarrage, la conservation de la mémoire, les performances et la lisibilité du bandeau. Confirmer les compteurs dans un export privé récent. Ne jamais publier les codes ou le journal du joueur.
- Pour terminer la diffusion, contrôler que main est compatible, reconstruire et tester, puis intégrer le candidat validé dans main. Vérifier le workflow Publier les correctifs Godot, la release `maj-<16 premiers caractères du SHA-256>` et son ZIP. Relancer le projet sans enregistrer les anciens scripts et vérifier les secours après la mise à jour.
