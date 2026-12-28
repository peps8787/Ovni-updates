# Consignes pour les prochaines IA — ALINA et CHRONOS

Objectif du joueur : choisir son serveur une fois, puis laisser ALINA analyser les combats, tester ses corrections, conserver les améliorations vérifiées et revenir en arrière en cas de régression. Préserver la déconnexion volontaire, STOP, Guardian et les sauvegardes. Éviter les validations répétitives. Distinguer reconnexion, analyse, brouillon et application effective. Ne pas annoncer une capacité sans test.

## Incident récurrent 109i → 109j puis 109j → 109L

Lire docs/Reprise109k.md. Après Mise facile, CHRONOS affichait encore 109j avec « Mise à jour détectée » et « Secours 109g ». Le menu chargé différait du fichier sur disque. Le titre seul ne prouve ni échec d’installation ni corruption.

Tester chaque transition avec l’ancien menu chargé, puis au démarrage suivant. Vérifier la paire Diagnostic47.gd / Atelier109.gd, SCRIPTS70, les secours, le journal et l’accès à ALINA. Un second passage « Jeu à jour » ne suffit pas. Éviter d’ouvrir l’ancien menu après remplacement des scripts. Ne jamais désactiver Guardian pour masquer un conflit.

Si ce message apparaît, fermer puis rouvrir le projet sans enregistrer les anciens scripts. Si le problème persiste, contrôler chemin, empreintes et journal. Ne pas refaire l’association Termux ni répéter Mise facile en boucle. Préciser les limites des tests Android.
