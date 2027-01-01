# 146 · Assaut de Nacre

Dans **Mise facile**, utilise **Vérifier maintenant**, ferme le projet et rouvre-le. Dans le menu, choisis **ISKA • Bataille de la plage**, puis **Jouer la mission • 146**. Les six caméras restent disponibles avant de lancer la mission. Le numéro 146 figure sur le bouton de la plage. La version du laboratoire CHRONOS reste inchangée.

## Objectif

Tu as cinq minutes pour neutraliser les deux AAT et les trois vagues de droïdes, puis tenir le cercle de l’avant-poste à pied pendant quatre secondes consécutives. Quitter le cercle remet la capture à zéro. Perdre tous tes PV ou épuiser le temps termine la mission. Le bilan permet de revenir à la plage ou de quitter vers le menu. Cette bataille indépendante se termine à l’avant-poste. Elle ne modifie aucune progression de campagne.

| Commande | Effet |
|---|---|
| Joystick à gauche | Piloter le TABA 01 ou marcher après la descente |
| Glisser sur la vue | Orienter la caméra et la direction de marche |
| Toucher une cible | Viser et tirer avec assistance si la ligne est libre |
| Cibler | Recentrer la vue sur une cible accessible, en priorité un AAT, puis vers le poste après le combat |
| Maintenir Canon ou Tir | Tirer en continu dans la direction visée, avec une courte pause entre deux coups |
| Vue externe, Vue canon | Alterner entre le suivi de la canonnière et ses deux tubes |
| Vol bas, Prendre hauteur | Passer entre 8,5 et 12,5 m, si le passage le permet |
| Rappel | Descendre en trois secondes au-dessus d’une zone libre. Le passage au sol est définitif pour cette partie |
| Pause | Suspendre la bataille et afficher les commandes |

Sur ordinateur, utiliser les flèches ou ZQSD / WASD, la souris, Espace pour tirer, C pour cibler, V pour la vue, R pour le rappel, P pour la pause et Échap pour quitter. Sur le radar, les alliés apparaissent en vert, les droïdes en rouge, les AAT en jaune et le poste en bleu. Les groupes denses sont échantillonnés. Le compteur affiche les unités actives.

## Règles de cette version

- Les 203 alliés de la scène comprennent 157 soldats déjà sur la plage, 30 passagers des deux canonnières et 16 de la navette amphibie. Ils débarquent en fonction des pertes ou du temps. Les transports quittent la plage après le déploiement. Le TABA 01 attend aussi la descente du joueur.
- Les 350 droïdes de la 145 forment trois vagues de 120, 115 et 115, du rivage vers l’intérieur. La suivante entre en combat à 25 adversaires restants ou après 40 secondes. Les pertes des deux camps sont décomptées. Les boucliers disparaissent avec les dégâts.
- Les tirs prennent en compte les obstacles et les volumes des blindés. Le canon applique des dégâts de zone. L’infanterie avance par groupes et recherche d’autres angles de tir. La logique tourne par pas de 100 ms et réutilise les effets et les maillages de la 145. Les impacts sont calculés au départ du tir, les traits lumineux illustrent la trajectoire.
- Le chronomètre, le découpage des vagues, les PV et les délais sont des réglages de la 146. Le pilotage est limité au secteur de la plage, avec deux altitudes. Le modèle de collision simplifie les obstacles par volumes. La 146 ne remplace ni les modèles ni les crédits de la 145.

## Vérification

Depuis la racine du dépôt, sur Linux avec Python 3 et Godot dans le PATH, fournir une copie importée de la version 145 et un répertoire de résultats neuf.

```bash
python3 outils/146/build.py
bash tests/146/verifier.sh "$BASE_145" "$RESULTATS"
```

Le constructeur vérifie l’empreinte de la 145. Mise facile sauvegarde le contrôleur de la plage et ajoute quatre scripts sous `iska/`. Les fichiers du Temple et d’Alina, les services de secours et les sauvegardes des joueurs sont hors du paquet.

Le banc Godot 4.8 sans affichage couvre l’installation, la deuxième vérification, la visite de la 145, les commandes tactiles simulées, deux parcours gagnants, le délai, la défaite et la relance. Les parcours pilotent la visée et les déplacements par script, sans supprimer d’ennemis pour provoquer une victoire. Le test du Temple de la 144 s’exécute sur Test188 et Test188Bis. Le banc vérifie également Guardian et compare le dossier ovni et project.godot avant et après. Il ne mesure ni les images par seconde, ni la chauffe, ni le confort tactile sur téléphone.
