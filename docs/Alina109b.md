# Alina 109b • Une ligne après le combat

La 109b complète la 109. Ferme les scripts ouverts et garde une copie du projet avec son dossier caché `.temple_modules`. Lance **Mise facile** et attends la fin de l’installation avant de fermer et rouvrir le projet dans Godot. Si tu vois encore « 107d • Passage introuvable » sur `play/Controls.gd`, consulte [la réparation du lanceur Play](Compatibilite-107d-109.md).

## Essayer la correction

1. Dans **Menu IA**, active **Guardian**, puis **CHRONOS**. Joue une bataille du Temple avec Alina en autonomie.
2. En fin de combat, Alina affiche au plus une proposition. Elle indique l’incident, la zone, le moment, la fonction, le numéro de ligne, le code avant et après et le risque du changement. Sans incident correspondant à une règle disponible, elle laisse le bilan à l’écran.
3. **Enregistrer le brouillon** garde la proposition sur cet appareil. Tu peux reprendre la décision plus tard. **Accepter et appliquer** active la ligne pour le prochain combat. **Voir le bilan** referme la fiche sans accepter.
4. Dans **Menu IA → Alina / Apprentissage et ingénierie → Mes corrections**, utilise la liste des combats pour retrouver une fiche. **Rétablir la ligne d’origine** retire uniquement cette correction pour les combats suivants. Les autres corrections restent actives.

Les anciens boutons **Valider pour examen** et **Refuser** concernent l’examen externe de la 109. Un avis favorable déjà enregistré n’active aucune modification.

## Observer son apprentissage

Alina classe les incidents de cette partie d’après leur fréquence sur les dix derniers combats, puis leur nombre dans la partie. Elle dispose de sept règles portant sur la parade, l’escouade, le repli, les obstacles, le déplacement, le sabre et le pistolet. Si seul un incident déjà conservé en brouillon revient, elle peut rouvrir ce brouillon. Une ligne déjà active, retirée ou refusée est écartée.

Dans **Mes progrès**, compare jusqu’à cinq combats avant l’acceptation avec les cinq premiers combats après. Regarde les incidents par minute, les PV finaux moyens et les victoires. Par exemple, une inversion plus précoce près d’un obstacle peut augmenter le compteur de changements de côté. Rejoue une situation proche avant de conclure et change une seule règle à la fois. La carte, les adversaires et tes choix influencent aussi le résultat.

**Exporter mon travail → Exporter localement** écrit le journal dans `memoire.journal` du fichier `user://relais_alina109.json`. Chaque export remplace le précédent. La mémoire locale conserve au maximum 100 fiches. Les brouillons et les décisions sont protégés lors du retrait des anciennes propositions sans suite. Restaurer la mémoire du laboratoire conserve les combats et les décisions.

## Fonctionnement

La sélection et les mesures sont locales. Le modèle de langage ne reçoit aucun entraînement supplémentaire. Après acceptation, le jeu recompose une copie en mémoire de `ovni/Autonomie107.gd` à partir de la source vérifiée par Guardian et des remplacements prédéfinis. Il vérifie la compilation avant de sauvegarder la décision. Les identifiants acceptés persistent entre les lancements. Le fichier du projet reste intact et le texte du dialogue ou de l’export ne sert jamais de code exécutable.

Les essais sous Godot 4.7.2 sans rendu ont couvert les 128 combinaisons de lignes, les gestes tactiles simulés, le retour au bilan, la persistance, la restauration, un échec d’écriture et la reprise depuis une sauvegarde. Ces contrôles ne mesurent pas les performances sur un téléphone.
