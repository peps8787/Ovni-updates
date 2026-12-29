# Alina 121j · Piste B2

Base de développement [121i](Alina121i.md). La diffusion passe par le ZIP dans `correctifs/` sur `main` et la publication GitHub Actions. Une branche de travail seule ne déclenche aucune installation.

## Ce que les questions vérifient

Le laboratoire choisit des sujets prédéfinis à partir des événements locaux. Dans ces quatre exercices, le résultat attendu est « A et B ». Le texte d'une leçon reste une note. Seul le choix de règle est évalué sur les cas proposés. Ces réponses ne modifient aucune commande de combat.

| Sujet | Deux conditions à réunir | Interprétation |
| --- | --- | --- |
| Tir bloqué | Ligne dégagée et cible hostile | Autoriser le tir dans l'exercice. Une ligne obstruée ne compte pas comme un tir raté. |
| Déplacement | Ordre de marche maintenu et contact avec le mur | Signaler une paroi probable. |
| Assaut | Impact dans les deux premières secondes et aucune touche préalable | Suspecter un départ trop tôt. Il reste à en déterminer la cause. |
| Programmation B2 | Distance supérieure au seuil et ordre de suivi actif | Suivre Alina. La mission de tir est évaluée séparément. |

## Cas à reproduire sur la piste

Le B2 démarre à 1,5 m de son alliée. Une instruction qui attend une distance inférieure ou égale à 1 m avant d'avancer risque de rester inactive. Sur la mission de tir, attendre à moins de 1 m ne déclenche aucun tir vers la cible à 5 m. Le banc doit conserver ces échecs et mesurer séparément les variantes. Seule une décision humaine peut activer des règles sur la piste. Les initiatives, les pièces, les seuils de combat et les leçons restent en dehors du lot.
