# Secours 109g pour Recherche109c.gd

Ce correctif ajoute une réparation à la demande au Menu IA de la 109c et de la 109f. Le titre CHRONOS continue d’indiquer la version du jeu. Le serveur Termux est indépendant de cette vérification.

1. Ferme les anciens scripts sans les réenregistrer. Sauvegarde le projet avec son dossier caché `.temple_modules`. Lance **Mise facile**. Si la 109f reste en attente à cause de `Recherche109c.gd`, la 109g peut quand même s’installer.
2. Ferme puis rouvre le projet Godot. Dans **Menu IA**, si le fichier est encore absent ou modifié, touche **Restaurer Recherche109c.gd**. Si CHRONOS est active, touche d’abord STOP. Sur une installation conforme, le bouton reste caché.
3. Après la restauration, ferme puis rouvre Godot sans enregistrer l’ancien script. Relance **Mise facile** pour terminer les mises à jour en attente. Si elle installe la 109f, rouvre encore le projet.
4. Dans **Menu IA**, touche **Vérifier et réarmer Guardian**, puis **Démarrer**.

Le bouton contrôle la version de Diagnostic47, le journal d’installation et l’empreinte de la copie de secours. Il restaure uniquement la version attendue du script. Une copie de tout fichier remplacé est conservée dans `.temple_modules/secours109g-…/Recherche109c.gd.bak`. Aucun changement des clés Guardian, des brouillons ou des sauvegardes de jeu. Si un autre nom de fichier apparaît, relève ce nom et le message de Mise facile.

Tests sous Godot 4.4.1 sur Linux. Installation sur téléphone à confirmer.
