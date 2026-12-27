# 109 corrigée • Guardian et Autonomie107.gd

Si Guardian signale « fichier absent ou modifié » pour `Autonomie107.gd`, utilise le correctif **109 corrigée**. Il fonctionne sur les installations de la 107 à la 109c. Certaines versions du menu affichent encore « CHRONOS / 105 ». Le correctif identifie la version à partir du journal de Mise facile et des empreintes des scripts.

1. Lance **Mise facile** et attends la fin de la vérification. Ferme et rouvre le projet Godot sans réenregistrer les anciens scripts.
2. Ouvre **Menu IA**. Si un bouton **Restaurer** apparaît, vérifie le nom du fichier et touche le bouton. Rouvre ensuite le projet. Si le redémarrage seul a suffi, passe à l’étape suivante.
3. Touche **Vérifier et réarmer Guardian**, puis **Démarrer**. Si des mises à jour restent en attente, relance **Mise facile** et rouvre le projet après leur installation.

La restauration remet la copie vérifiée de `Autonomie107.gd` correspondant à la version installée. Si une ancienne version connue de `Diagnostic47.gd` a été réenregistrée sur une 109c dont le script d’autonomie est correct, le bouton propose de restaurer ce menu à la place. Une copie de tout fichier remplacé est conservée dans `.temple_modules/secours109-…/` avec l’extension `.bak`.

Le correctif laisse les brouillons, les corrections acceptées et les souvenirs d’Alina en place. Il ne réarme pas Guardian et ne démarre pas CHRONOS. Si la version ou la copie de secours ne peut pas être vérifiée, le correctif laisse les scripts intacts.

Installation, restauration et réarmement testés sous Godot 4.7.2 sur ordinateur. Le comportement sur téléphone reste à vérifier.
