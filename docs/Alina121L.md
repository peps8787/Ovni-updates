# 121L · Rex et le dernier duel du Temple

## Jouer

1. Lance **Mise facile**, puis ferme et rouvre le projet Godot sans enregistrer les scripts déjà ouverts. Vérifie **Laboratoire 121L**. Si tu étais encore en 121j et que le lanceur signale un prérequis, laisse-le finir la 121k, rouvre et vérifie une seconde fois.
2. En campagne ou dans TEST 188, lance le combat avec **Statique OFF**. Active Alina et choisis un mode de combat pour qu’elle participe. Le capitaine conserve le bouton **Appel Rex**, ses PV et son arme. S’il a été éliminé, le duel ne le recrée pas.
3. Va au hangar par la porte du hall vitré. Neutralise les gardes. Au fond de la salle, Anakin monte les marches et allume son sabre. Son entrée dure cinq secondes. Il devient vulnérable à la fin de cette entrée.
4. Le cercle bleu annonce la projection. La frappe vise le secteur devant lui. Une parade peut arrêter les tirs. Anakin a 650 PV. Le dernier coup peut venir d’un allié. Si le joueur tombe, la mission est perdue. Si Alina tombe, elle cesse de combattre pour cette partie et tu peux encore gagner. La victoire de l’équipe et le bilan personnel d’Alina restent distincts.

## Ce qu’Alina apprend

Le motif instrumental de cinq secondes est une composition originale. L’écoute exploite l’empreinte des échantillons PCM envoyés au lecteur, avec le format et la fréquence. Aucun microphone, serveur, code Termux ou enregistrement de voix n’est requis. La reconnaissance porte sur cet enregistrement exact. Une autre interprétation ou une version réencodée peut constituer un autre motif.

Le premier passage ajoute **zéro** au calcul du danger. Pendant vingt secondes de bataille au maximum, le jeu relève les pertes de PV du joueur, d’Alina et des alliés proches présents au départ, ainsi que les projections et les éliminations. Un même allié projeté plusieurs fois compte une fois. Le relevé se clôt aussi lors d’une fin de combat ou de l’élimination d’Alina. Un passage complet sans dommage réduit l’association. Une mesure incomplète sans conséquence ne compte pas. STOP ou la disparition du corps interrompt l’écoute.

La mesure est une association temporelle. Elle ne permet pas de savoir qui a causé les dégâts. Le calcul et les coefficients sont dans [Ecoute.gdpart](../outils/121l/Ecoute.gdpart). Une exposition ultérieure fournit au pilote une estimation atténuée selon le nombre de mesures. Les actions autorisées, les ordres du joueur, les poids et la situation tactique restent déterminants. Aucun ordre de retraite ou d’attaque n’est attaché à la musique.

**Mes progrès** affiche le risque associé et le nombre de choix différents. Pour chaque arbitrage comparable, le pilote recalcule le classement en retirant seulement la contribution sonore. Une seule action est exécutée. Le compteur peut légitimement rester à zéro. L’export du bilan inclut `sons121L`. Les associations locales persistent dans `user://ecoute121L.json`. Les compteurs de comparaison sont propres à la session. Le script ne remplace ni les poids neuronaux ni le journal de combat d’Alina.

## Modèles et licences

Les trois GLB fournis pour cette mission ont été adaptés. Les crédits d’origine figurent aussi dans les modèles. Les licences des contributeurs s’appliquent aux éléments qu’ils détiennent. Respecter les droits des titulaires des personnages et de la franchise. **Usage non commercial pour le sabre.**

- [Captain Rex](https://sketchfab.com/3d-models/captain-rex-18a73ab03ac84cf49015559c522a2965), par [Anakin](https://sketchfab.com/Vikttor.Smolentsiev), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Textures réduites et armure adaptée aux treize segments de l’animation V188. Le fusil provient du jeu. Le modèle autonome comporte l’armure et le squelette. Les poses, le fusil et la logique d’appel sont fournis à l’exécution. La chute physique reprend le pantin du jeu.
- [Star Wars Episode 3 Anakin Skywalker](https://sketchfab.com/3d-models/star-wars-episode-3-anakin-skywalker-afde81fe035b4e0aa8d1b3b96c9fd7ff), par alnmathew, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Squelette, pondération, prise de main, textures et poses procédurales adaptés pour le duel.
- [Anakin Skywalker Lightsaber](https://sketchfab.com/3d-models/anakin-skywalker-lightsaber-8030d3a1d11b44a6be75e2f890261c9d), par Manuel W., [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/). Poignée mise à l’échelle et liée à la main. Lame et éclairage produits par Godot.

## Vérification et reprise

`outils/121l/compat.py` produit l’alternative 121k pour la variante V188 qui inclut déjà la méthode de placement d’Alina et l’interception 120. Elle partage l’identifiant 121k. Le lanceur ignore l’alternative sur un projet déjà à jour. La 121L s’applique ensuite aux deux chemins de bataille et garde les numéros de règles d’Autonomie107.gd. Les fichiers de secours historiques sont conservés.

```bash
python3 -B outils/121l/compat.py /tmp/121k-Compat-V188.zip
python3 -B outils/121l/build.py /tmp/121l-Alina.zip
GODOT=/chemin/vers/godot python3 -B tests/121l/banc.py /copie/121k
GODOT=/chemin/vers/godot python3 -B tests/121l/banc.py /copie/121k --combat
```

Le banc travaille sur une copie de projet importée et des profils temporaires. Il simule le téléchargement au moyen du vrai lanceur, vérifie les empreintes, la relance, les secours et la mémoire sonore. L’option combat ajoute les scénarios du jeu. Les tests de mission placent le joueur dans la salle et accélèrent les pas de mission. Ils ne mesurent ni la cadence Android ni la difficulté d’un parcours complet. Les fichiers de modèles empaquetés en `.dat` sont des GLB à charger directement. Pour les reconstruire depuis les fichiers originaux avec NumPy, SciPy et Pillow, lancer les commandes suivantes depuis le dépôt.

```bash
python3 -B outils/121l/rig.py captain_rex.glb rex /tmp/Rex121L.dat
python3 -B outils/121l/rig.py "star_wars_episode_3_anakin_skywalker (1).glb" anakin_skywalker_lightsaber.glb /tmp/Duel121L.dat
```
