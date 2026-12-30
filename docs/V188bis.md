# 121o • TEST V188 bis • Assaut du Temple

Dans Mise facile, appliquer la 121o après la 121n. Fermer puis rouvrir le projet sans enregistrer les anciens scripts. Au menu principal, choisir **TEST V188 bis • Assaut du Temple** sous TEST 188. Conserver les ressources du Créateur et de la campagne dans le projet. Le paquet réutilise les modèles locaux.

## La bataille

- Partir de la nef avec les 22 alliés de la formation d’origine, dont Rex. Neutraliser les huit gardes et entrer dans le grand hall.
- Trois galeries de 28 m sur 96 m communiquent par cinq ouvertures de chaque côté de la galerie centrale. Les parois des ailes donnent sur la salle de l’estrade, le briefing, les archives et les cristaux. Les deux escaliers intérieurs d’origine desservent la carte stellaire.
- Douze défenseurs prennent position au fond, puis rejoignent le combat par petits groupes. Les groupes suivants entrent par les galeries et les salles. Les départs sont espacés d’au moins 4,8 secondes, avec quatre soldats au maximum par groupe et douze ennemis actifs au lancement. Les ralliements temporaires peuvent rendre des soldats à l’ennemi. Deux groupes alliés de trois commandos et un médecin arrivent en cours de bataille.
- Avec les effectifs par défaut, le banc compte 214 défenseurs avant le final, dont les huit gardes de la nef et 206 répartis sur 52 groupes. Les renforts des transports rejoignent le combat à pied. La fin de la réserve ne suffit pas pour ouvrir les grilles. Éliminer ou rallier définitivement les derniers défenseurs.
- Monter par un des trois escaliers du fond. Les trois volées débouchent sur un palier commun. Prendre la passerelle centrale vers le hall vitré. Vaincre Anakin et ses six gardes. Les survivants continuent par les escaliers. Si Alina est vivante et loin du hall à l’entrée du duel, elle y rejoint directement le groupe.

La victoire est enregistrée séparément sous `missions/v188bis`. Les compteurs du hangar et les autres missions restent distincts. Le guidage d’Alina utilise la grille des galeries pour contourner les obstacles en conservant la destination choisie et l’allure. Aucune fuite n’est imposée. L’installation ne réinitialise ni le réseau ni les corrections. Le duel et les ressources repris de 121L sont documentés dans [la fiche 121L](Alina121L.md).

## Reproduire les essais

Depuis la racine du dépôt, avec une copie complète 121n déjà importée dans la version de Godot choisie, lancer les commandes suivantes.

```sh
python3 -B outils/121o/build.py /tmp/121o-V188bis.zip
GODOT=/chemin/vers/godot python3 -B tests/121o/banc.py /chemin/vers/121n --combat
```

Le banc travaille dans des copies temporaires, avec un profil isolé par scénario. Il simule la publication via le lanceur d’origine, vérifie le journal des 25 fichiers, le second passage « Jeu à jour », la relance de Guardian, les secours, STOP, la conservation de la sauvegarde neuronale témoin et la mémoire d’écoute.

Les 160 parcours de `Passages.gd` couvrent les traversées dans les deux sens, les différences de niveau, le verrouillage, les trois accès au palier et 60 départs de soldats vers la nef. `Assaut.gd` teste le déploiement, le mouvement initial, les pauses, les réserves, la protection de l’entrée du duel, la défaite et la victoire avec une ancienne sauvegarde témoin. Il accélère le temps et applique des dégâts de test. L’option `--combat` ajoute les contrôles de TEST 188 et Campagne118. Le banc ne mesure ni la difficulté d’une partie complète jouée à la main ni la fluidité sur Android.
