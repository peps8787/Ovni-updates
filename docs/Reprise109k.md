# Note pour la prochaine IA · Guardian et Atelier109.gd

## Diagnostic reproduit

La 109i reste en mémoire pendant que Mise facile installe la 109j. Le menu 109i compare le nouveau fichier à son ancienne empreinte et signale « Guardian • fichier absent ou modifié : Atelier109.gd ». La 109j publiée contient bien l’empreinte de son propre atelier dans `Diagnostic47.gd`, table `SCRIPTS70`. La capture seule ne permet pas de conclure à une corruption sur le téléphone. La première étape est de rouvrir le projet sans réenregistrer les anciens scripts, puis de vérifier Guardian.

## Ce que fait la 109k

- Le paquet `109k-atelier-3aea37168551` ajoute un autoload indépendant, `SecoursAtelier109k`, et deux copies de secours. Il dépend de la 109i afin de rester installable quand la 109j est en attente. Aucun chemin d’écriture n’est commun avec le paquet 109j.
- Le secours n’est chargé qu’au prochain lancement du projet. Si le menu chargé diffère du fichier sur disque, il ne restaure rien. Si le menu et l’atelier sur disque correspondent à une paire publiée, il indique qu’il faut rouvrir Godot.
- Si le menu chargé et le disque concordent, le secours exige le journal de la version la plus récente reconnue et les empreintes des deux scripts. Il refuse un journal ambigu, une mauvaise copie, un changement entre affichage et validation, ou une réparation pendant que CHRONOS est active. Une restauration est toujours manuelle. Le fichier existant est sauvegardé, la copie temporaire vérifiée puis renommée. Guardian reste à réarmer par le joueur.
- Ne pas réécrire les anciennes publications. Si un prochain correctif modifie le menu ou l’atelier, prévoir la nouvelle paire de fichiers et tester que les secours antérieurs ne proposent pas de retour en arrière. Ne pas supprimer le verrou, relâcher les contrôles ni créer un journal sur l’appareil.

| Version | Identifiant du journal | SHA-256 de l’atelier |
| --- | --- | --- |
| 109i | `109i-alina-beeb0577d77c` | `b01c35bf87fc32695ad5976a4bf376f28acbaa161e8f6c048b7371a339d3d018` |
| 109j | `109j-alina-54d9b57aab73` | `0c0c26f885f3822d82de08ba7ad0df534ee216c44b9f4ac046a9ab07e5b9a31a` |

## Reproduire sur la base officielle

La branche officielle du jeu au commit `1e06061` contient le laboratoire v106 dans `Alina-106-Sources.zip`. La branche `main` de ce dépôt au commit `419f8b7` fournit les correctifs suivants jusqu’à la 109j. Utiliser les archives officielles. La racine du jeu seule ne contient pas l’installation Mise facile du joueur.

Depuis ce dépôt, avec le dépôt du jeu à côté et Godot sur le PATH, exécuter les commandes suivantes dans un environnement de test.

```bash
git -C ../Ovni show '1e06061:bilan de Grock codex/Chronos-106/Alina-106-Sources.zip' > /tmp/official106.zip
python3 outils/109k/build.py
python3 tests/109k/recette.py /tmp/official106.zip
```

Le test utilise des copies temporaires, un HOME isolé et un marqueur de présence pour la 106 déjà fournie. Pour les anciennes archives contenant aussi des cartes, il ne retient que les entrées du laboratoire. Le premier refus de la 109 pour `Depart.gd` est suivi de l’installation de sa variante publique compatible Play. Les paquets 109i, 109j et 109k sont appliqués intégralement par le gestionnaire Godot. Le mode facultatif avec un second argument, un dossier contenant les pages `page1.json`, `page2.json` des Releases et le ZIP 109k, rejoue la détection publique et le second passage sans réinstallation.

Essais Linux sans rendu sur Godot 4.4.1 et 4.7.2. Couverture de la transition, du fichier manquant, d’une ancienne copie, du blocage de la 109j sur la 109i, de la sauvegarde, des refus, du réarmement, du démarrage et du choix du combat 7 sur 8. Le téléphone Android du joueur et son installation Termux restent à vérifier séparément.
