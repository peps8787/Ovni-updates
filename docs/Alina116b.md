# Alina 116b · Le Temple par vagues

Ouvre **Mise facile**. Une fois la mise à jour installée, ferme et rouvre le projet Godot sans enregistrer les anciens scripts. Vérifie que le laboratoire indique **116b**, puis commence une nouvelle bataille du Temple. Garde ton association Termux et tes réglages. Si Guardian affiche encore une erreur après relance, conserve le message et le journal.

## Début de partie

L’objectif est de démarrer le combat avec **30 ennemis actifs**. Les chefs et les gardes indispensables restent présents. Les autres soldats attendent en réserve, masqués, sans animation ni collision active. Le compteur de 60 soldats inclut les alliés. Par exemple, avec 30 ennemis et 22 alliés, quatre pertes ennemies libèrent les douze places nécessaires à la première navette.

- Les navettes alternent entre les deux côtés. Une navette transporte **12 soldats** et les dépose progressivement. Chaque descente vérifie les places libres.
- Après plusieurs pertes, un groupe de **15 soldats** peut sortir du Temple. La dernière vague peut être plus petite. Les groupes attendent de disposer de suffisamment de places libres et d’une sortie dégagée.
- Si la défense du haut des marches se déclenche après la réserve du Temple, elle fait arriver jusqu’à trois petits groupes de six.
- Le commandement, la sécurité de la piste et les places libres déterminent le moment de l’arrivée. En cas de piste bloquée, le Temple peut prendre le relais. Une navette en cours de déchargement a la priorité.
- À **60 actifs**, les renforts automatiques du parvis attendent. Les réserves sont finies. Le jeu conserve les personnages nécessaires aux objectifs et les unités ajoutées par d’autres modes.

Les soldats ordinaires éloignés passent plus tôt à une géométrie légère. En se rapprochant, ils retrouvent leur niveau de détail habituel. La façade et le sol restent en place. L’intérieur se construit par étapes à l’approche du Temple et se décharge en revenant vers le parvis. Garde la porte en vue lors du premier essai pour repérer un éventuel retard de chargement.

## Contrôle sur téléphone

Les vagues fonctionnent automatiquement. Ouvre **Laboratoire → Performances et optimisation**. Consulte les FPS, les alertes, le nombre de vagues et le maximum de soldats actifs relevé. La mesure est périodique. Une pointe très courte peut lui échapper.

| Modes | Délai minimal de référence | Défense de poste |
|---|---|---|
| A ou C | 5 s | habituelle |
| B | 4 s | habituelle |
| D | 6 s | habituelle |
| E | 6 s | renforcée |
| F | 5 s | renforcée |

Pour comparer les délais, refais le même trajet en B puis en D avec les mêmes réglages graphiques. Les relevés 116 sont conservés à part dans les comparaisons. Le bouton **Exporter le diagnostic** produit un JSON privé qui contient aussi la mémoire d’Alina. Ne le publie pas.
