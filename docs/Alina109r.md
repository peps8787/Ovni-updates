# Alina 109r · Programmation

## Installation

1. Si une analyse est en cours, attends sa fin. Ouvre **Mise facile**. La 109r s’installe après la 109q.
2. Ferme et rouvre Godot sans enregistrer les anciens scripts. Ouvre **Menu IA** et vérifie que le titre indique **109r**. Si Guardian le demande, utilise **Vérifier et réarmer Guardian**, puis **Démarrer**.
3. Ouvre **Alina / Apprentissage et ingénierie → Programmation**. Le relais 109q et l’association Termux restent utilisables. L’école fonctionne aussi hors connexion.

Garde ton projet et ses données utilisateur. Si Godot affiche encore une ancienne version, quitte le projet sans enregistrer les anciens onglets avant de le rouvrir. Une installation directe de l’archive demande la 109q complète. Garde une copie de tes données avant de revenir à une version plus ancienne, car celle-ci ne connaît pas la mémoire de l’école.

## Optimiser pendant la bataille

Avec Guardian actif, le bouton d’optimisation du Menu IA revient au combat après activation si celui-ci était en cours. Les touches du menu ne commandent plus le jeu situé derrière. Si tu avais déjà mis la partie en pause, utilise **Reprendre** dans le jeu. Le raccourci **Optimiser** du combat et la commande « optimise » restent disponibles.

## Les cinq soldats

- **Sans combat**, choisis un soldat puis **Étudier ce soldat**. Alina essaie de programmer sa position dans la formation, la direction de marche, le freinage et l’arrêt devant un obstacle. Les essais de base sont simulés.
- **En bataille libre au Temple**, laisse Alina active et reste immobile au sol au moins 1,5 s près de cinq alliés disponibles. Laisse ensuite l’escouade agir. Les chefs, soignants et unités réservées gardent leurs missions. Le nombre de soldats observés dépend des alliés présents.
- **Après la bataille**, choisis un poste dans **Programmation**. Les observations montrent le dernier occupant étudié, ses maillages, sa capsule si elle est identifiable, sa vitesse et les fonctions du jeu reconnues. Alina compare le déplacement mesuré à la consigne précédente. Si elle relève une perte de PV pendant le mouvement, elle l’indique séparément.
- Les prévisions reposent sur les réactions du même poste et de la même famille de script. Alina attend au moins trois mesures et une majorité stricte. Les relevés suivants servent à compter les prévisions justes. Une tendance peut changer et les réactions ne prouvent pas la cause du mouvement.

## Idée proposée

**Dans Mon programme**, tu peux enregistrer une idée en brouillon, la valider, la retirer ou copier le programme. Une idée validée reste un exercice pour le poste choisi. Elle réutilise les caractéristiques étudiées sans ajouter un nouveau soldat dans ta bataille. Pour remplacer un ancien exercice par les dernières observations, retire l’idée puis relance les tests.

**Dans Idées et corrections**, tu retrouves les propositions de combat et leur ligne exacte. Trois refus successifs d’un même poste peuvent amener Alina à proposer un point en retrait. Si elle se retrouve face à une paroi sans issue du côté choisi à trois reprises, elle peut proposer de tester l’autre côté. Un ordre isolé ou une marche lente ne suffit pas.

Choisis **Enregistrer en brouillon** pour garder la fiche sans effet en jeu, **Valider l’idée** pour utiliser la ligne au prochain combat ou **Refuser** pour la classer. Tu peux aussi **Copier cette fiche** avant de décider. Les décisions figurent également dans **Mes corrections**. **Rétablir la ligne d’origine** retire la modification pour la suite.

Les deux adaptations locales utilisent des règles vérifiées du jeu. L’apprentissage repose sur les observations, les exercices et l’historique des résultats. Les poids de Qwen restent inchangés.

[Guide de la 109q et du relais Termux](Alina109q.md)
