# Alina 109c • Recherche d’une correction par le modèle local

Installe la 109b puis la 109c avec **Mise facile**. Ferme et rouvre le projet Godot. Démarre le [serveur local dans Termux](Chronos70.md) sur le port 18770. Active Guardian et CHRONOS et termine une bataille du Temple avec Alina en autonomie.

Après un combat avec incident, Alina interroge le modèle sur cet appareil. Il reçoit des mesures de combat, les lignes numérotées contenant des comparaisons numériques admissibles dans `Autonomie107.gd`, leurs fonctions et jusqu’à quatre fiches récentes de la 109c avec leurs résultats. Il choisit l’incident et la ligne, rédige la ligne complète, explique son hypothèse et son risque. Aucun des sept remplacements de la 109b ne sert de réponse de secours.

- **Enregistrer le brouillon** conserve le texte sans changer la bataille suivante.
- **Accepter et appliquer** vérifie la ligne et la compilation avant de mémoriser le changement. Le nouveau comportement est actif dès la prochaine partie. Le script installé reste intact.
- **Mes corrections** permet de revoir les fiches et de rétablir une ligne. Les anciennes fiches 109b restent en archive et les corrections déjà acceptées restent actives et réversibles.
- Si aucune fiche ne s’ouvre, vérifie le bilan et le serveur. Dans **Menu IA → Alina / Apprentissage et ingénierie → Mes corrections**, utilise **Relancer l’IA** après un combat avec incident. STOP annule la demande.

La recherche porte sur les conditions numériques du script d’autonomie. Le modèle peut réviser des seuils et ajouter un test sur l’état d’Alina. Le contrôle refuse toute modification hors de cette syntaxe. Une réponse vide, invalide ou incompatible ne change rien au jeu.

Dans **Mes progrès**, compare jusqu’à cinq combats avant et cinq après chaque acceptation. Observe les incidents par minute, les PV et les victoires dans des situations similaires. **Exporter mon travail** garde le journal dans `user://relais_alina109.json`. Le modèle reçoit un historique limité sans réentraînement de ses poids.

Tests Godot 4.7.2 avec un serveur simulé et avec le serveur éteint. La pertinence des réponses du modèle sur téléphone reste à mesurer.
