# Alina 121c · Retrouver ses combats et exporter son travail

1. Termine la partie et les calculs en cours. Dans le projet Godot en 121b, lance **Mise facile**. Ferme et rouvre le projet **sans enregistrer les anciens scripts**.
2. Vérifie **CHRONOS 121c**, puis **Menu IA ON → Alina → Laboratoire → Mes progrès**. Vérifie le total des combats et les fiches dans **Mes corrections**.
3. Touche **Exporter mon travail → Exporter sur le téléphone**. Attends **Copie vérifiée** et relève le chemin du JSON dans Téléchargements. Si Godot ne peut pas écrire dans ce dossier, touche **Choisir un dossier**.

Le bouton du téléphone s’appelait auparavant « Importer sur le téléphone ». Le fichier est personnel. Le jeu ne l’envoie à personne. **Exporter localement** écrit le relais dans le dossier utilisateur de Godot. Les deux exports incluent le réseau et ses paramètres dans `cerveau121c`. L’export du téléphone contient aussi le bilan, les incidents, les performances et les annexes disponibles.

## Pourquoi les compteurs pouvaient tomber à zéro

La 121b a déplacé des lignes du script de combat utilisées par les corrections. Une fiche qui ne correspondait plus à sa position pouvait faire refuser la mémoire entière et sa copie précédente. La 121c vérifie l’ancienne ligne, son identifiant, sa fonction et le code actuel avant de déplacer la référence. Les décisions du joueur restent en vigueur. Les brouillons restent inactifs. La première lecture ne remplace aucun des deux fichiers de mémoire.

Si la mémoire reste indisponible, **Exporter une copie de secours** crée un JSON séparé nommé `Alina_Secours_…`. Il conserve les octets des fichiers locaux disponibles dans `secours.fichiers_base64` et signale les fichiers omis, notamment ceux de plus de 2 Mio chacun. La sauvegarde en jeu reste bloquée dans cet état. Conserve les originaux et la copie. Ne réinitialise pas le projet. Un export externe ne se recharge pas automatiquement.

## Expérience de combat

Le réseau de base 13 → 8 → 1 et les leçons de Rex sont conservés. Une nouvelle estimation locale utilise les événements détaillés des 16 derniers combats au maximum. Chaque passage en garde ou en assaut peut fournir une seule observation dans les 600 ms, dans la même zone et pour la même action. Une parade ou une touche confirmée compte comme une réussite, une perte de PV mesurée comme un revers. Un tir bloqué ou un raté prévu ne suffit pas.

Le jeu recalcule les poids à l’ouverture du laboratoire et après un combat enregistré. Il ne cumule pas les mêmes observations à chaque relance. À partir de trois observations pour une action et une zone, il peut ajuster le risque estimé de six points de pourcentage au maximum selon les PV, l’énergie, les forces en présence et l’effectif du groupe. Le journal ne permet pas de confirmer l’identité de la cible. Les résultats appris en direct restent comptés séparément. Les ordres du joueur, STOP et Guardian gardent la priorité.

## Vérification

Reconstruction avec `python3 outils/121c/build.py` depuis la racine du dépôt. Le script utilise les archives publiques 109r, 109s, 121 et 121b. Aucun profil de joueur n’entre dans la construction.

Tests Linux sans affichage sous Godot 4.4.1 et 4.8 sur des copies du laboratoire. Le scénario vérifie la transition depuis la 121b, la relance, Guardian, STOP, les secours, la compilation des corrections, les deux exports et la relecture. Le test d’expérience compare deux historiques opposés à situation identique. Ces contrôles ne mesurent ni les victoires ni les permissions de stockage sur un appareil Android.

Pour reproduire, utiliser exclusivement une copie jetable du projet, un dossier Téléchargements vide et des profils utilisateur isolés. Copier les scripts de `tests/121` et `tests/121c` à la racine de cette copie.

- Sous la 121b, lancer `godot --headless -s Export.gd -- preparer` sur un profil vierge. Cette commande crée un journal fictif et vérifie le blocage. Conserver ce profil et le dupliquer pour les essais de protection.
- Avec un autre profil, lancer `godot --headless -s MiseFacile.gd -- /chemin/versions 121b 121c-Alina.zip` puis `godot --headless -s Relance.gd -- 121c`. Le dossier de versions doit contenir le ZIP et les pages des Releases comme pour la 121.
- Sur le premier profil, lancer `godot --headless -s Export.gd -- lecture` puis `godot --headless -s Export.gd -- relance`. Sur les copies indépendantes, tester les arguments `repli`, `secours`, `version`, `identifiant` et `injection`. Ces modes modifient les sauvegardes de test.
- Utiliser des profils vierges distincts pour `Experience.gd` et `Reseau.gd`. Pour les restaurations, suivre les essais de la 121b avec `Secours121.gd` et la version `121c`.
