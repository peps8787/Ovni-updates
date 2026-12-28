# Secours 109k pour Atelier109.gd

La 109k ajoute un outil au **Menu IA**. L’en-tête CHRONOS continue d’indiquer **109j** ou **109i** selon la version installée.

1. Garde une sauvegarde du projet avec son dossier caché `.temple_modules`. Lance **Mise facile • vérifier maintenant** et attends la fin de l’installation. Ferme complètement Godot puis rouvre le projet **sans réenregistrer les anciens scripts**.
2. Ouvre **Menu IA**. Si le menu propose **Restaurer Atelier109.gd**, touche le bouton, puis ferme et rouvre Godot. Si CHRONOS est active, touche d’abord **STOP** et rouvre le menu. Sur une installation conforme, le bouton reste caché.
3. Si la **109j** était en attente, relance **Mise facile**. Après son installation, ferme et rouvre Godot pour charger le nouveau menu.
4. Touche **Vérifier et réarmer Guardian** en cas d’incident, ou **Activer** si Guardian est simplement désactivé. Puis touche **Démarrer**. La sélection des combats est dans **Alina → Mes corrections** sur la 109j.

Si le menu indique que le fichier correspond déjà à la version sur le disque, seul le redémarrage de Godot est nécessaire avant la vérification. Si un autre fichier est signalé, relève son nom et le message exact de Mise facile. Conserve les journaux.

Le secours vérifie la version et le journal avant de proposer une restauration. Il copie tout fichier remplacé dans `.temple_modules/secours109k-…/Atelier109.gd.bak`. Il ne modifie ni les clés Guardian, ni les combats, ni les brouillons, ni le relais Termux.

[Note de reprise pour la prochaine IA](Reprise109k.md)
