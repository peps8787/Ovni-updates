# Alina 121g • Relais et leçons

Lance **Mise facile**. Après installation, ferme le jeu puis rouvre le projet Godot sans enregistrer les scripts de la session précédente. Attends que **CHRONOS 121g** apparaisse. Si Guardian est verrouillé, touche **Vérifier et réarmer Guardian**, puis **Démarrer**.

## Si Guardian signale Experience121c.gd

Le menu 121c chargé pendant une installation compare encore l’ancien fichier et celui installé par 121d. Ce cas a été reproduit avec 121c en mémoire et 121f sur le disque. Ne remplace rien depuis l’ancien menu. À la réouverture, la version 121g contrôle tous les scripts. Un fichier réellement absent ou différent après relance peut être restauré avec **Restaurer Experience121c.gd** si le menu, les journaux 121d et 121g et la copie de secours concordent. Toute version existante est sauvegardée avant le remplacement. Rouvre le projet et réarme Guardian toi-même. Le verrou et STOP restent actifs. En cas de refus, conserve les originaux et note le nom et la version affichés.

## Réactiver le relais complet

1. Dans **Laboratoire → Relais Termux**, utilise **Vérifier** si le code est déjà enregistré.
2. Si nécessaire, utilise **Copier la commande** puis colle-la dans Termux. La commande des compagnons installe le même relais. Pour relancer ensuite, saisis `bash ~/alina121g.sh`.
3. Un relais compatible vérifié déjà ouvert sur 18771 peut rester en service. Si le test reconnaît un ancien relais sans les compagnons, attends la fin de ses calculs, interromps-le avec Ctrl+C dans sa propre session et relance `bash ~/alina121g.sh`. Le script ne termine aucun service tiers. Le modèle local utilise le port 18770. Vérifie sa session séparément si nécessaire.
4. Si le code n’est pas enregistré ou a changé, saisis les douze chiffres de la session Termux uniquement dans le jeu. Ne les partage pas. Touche **Réactiver tout**. La vérification précède l’activation des séries de compagnons. Les pauses thermiques, la désactivation volontaire et le mode sans modèle restent prioritaires.
5. Pour reprendre une file suspendue, touche **Réessayer** dans Mes propositions du B2 ou **Récupérer** dans Mes corrections. Garde Termux ouvert. Les codes refusés et les réponses non vérifiées ne remplacent pas le code enregistré.

## Retrouver les leçons

**Laboratoire → Mes progrès → Leçons enregistrées** relit les compteurs du journal, les révisions d’API, les leçons de code et le réseau. **Enregistrer et vérifier** effectue une nouvelle lecture. Le carnet local conserve les nouveaux avis retenus ou écartés dans Innovation, les mesures des trois allures de l’Impératrice et les réponses non sensibles reçues pour cette leçon. Ces textes restent consultatifs. Ils ne sont jamais exécutés. Aucun message éphémère d’une ancienne session ne peut être reconstitué.

## Contrôles sur copies jetables

Construire avec `python3 outils/121g/build.py` depuis la racine du dépôt. Les entrées proviennent des archives 109, 109u, 117, 119, 121d et 121f. Ne jamais tester sur un profil de joueur. Les essais suivants ont été effectués sous Godot 4.7.2 pour Linux.

- Copier les scripts de tests/121g dans une copie 121c et définir un HOME vide. Préparer les pages avec `python3 tests/121g/flux.py /tmp/flux121g`. Exécuter `godot --headless -s Mise.gd -- /tmp/flux121g` puis, dans de nouveaux processus, RelanceG.gd, SecoursG.gd avec `-- --copie-jetable`, et RelanceG.gd. Le test de secours modifie les fichiers de la copie.
- Sur une autre copie 121g avec HOME de test vide, lancer Memoire.gd avec `-- init`, puis sans argument. Le mode facultatif profil vérifie uniquement les totaux d’un jeu de test privé, exclu de la publication.
- Sur une machine de test sans serveur local avec le B2 importé, exécuter `python3 tests/121g/relais.py /chemin/vers/copie121g`. Le serveur de génération est simulé. Le relais Python, les requêtes locales de Godot et les contrôles de réponse sont réels. Vérifier séparément le serveur, la mise en veille et la température sur Android.
