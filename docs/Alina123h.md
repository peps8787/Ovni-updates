# 123h • Signaler les bugs à Alina

Après Mise facile, fermer et rouvrir le projet Godot pour charger le nouveau module. Garder **Menu IA** activé. Le suivi local fonctionne sans connexion à Termux et sans modifier les poids d’Alina.

1. Jouer normalement. Lorsqu’un problème apparaît, ouvrir **Pause** puis toucher **Marquer un bug**. Ce repère est facultatif. Il aide à retrouver les incidents visuels et les actions sans effet.
2. Choisir **Exporter les bugs** dans Pause, à la fin de la partie ou dans **Alina • Bugs** au menu principal. Le jeu indique le nom et le dossier du fichier `Alina_Bugs_….json`. Il essaie Téléchargements puis le dossier du projet. Si les deux écritures échouent, il propose le contenu dans le presse-papiers lorsque celui-ci est disponible.
3. Vérifier le fichier avant de le partager. L’envoi reste manuel. Au menu, **Rapport précédent** permet de récupérer la dernière sauvegarde locale après une interruption. Le dernier intervalle de jeu peut manquer.

## Ce que contient le rapport

Les erreurs et avertissements reçus de Godot sont regroupés par type, message et emplacement avec le nombre d’occurrences, les horodatages et les appels disponibles. Les relevés incluent la scène, l’objectif, les performances et les données de combat disponibles. Les signalements du joueur, les indices de problèmes en jeu et les hypothèses du suivi de déplacements du Temple sont séparés. Une baisse de fluidité ne suffit pas à prouver un bug.

La collecte conserve les 150 derniers relevés et 80 signalements, 240 types de messages et jusqu’à 64 fiches d’Alina. Le rapport indique les limites atteintes. Les variables locales de la pile, le contenu des conversations et la mémoire d’apprentissage ne sont pas joints. Un filtre réduit le risque de divulgation de chemins personnels et de secrets dans les erreurs.

Godot 4.5 et versions suivantes peuvent transmettre les erreurs directement. Avec Godot 4.4, la lecture dépend du journal de fichiers. Si **Activer le journal local** apparaît, l’utiliser puis rouvrir le projet. Sur un projet accessible en écriture, ce bouton crée un fichier `override.cfg` de journalisation locale, uniquement en l’absence de configuration existante. Si nécessaire, activer **Debug → File Logging → Enable File Logging** dans les paramètres avancés de Godot. Le journal brut de Godot peut contenir des informations privées. Partager uniquement le rapport JSON vérifié.

Le bouton **Suspendre** arrête le diagnostic de la session. STOP et le mode privé suspendent aussi le suivi. Aucune réparation automatique. Les erreurs qui empêchent le chargement du module, les plantages natifs et les problèmes silencieux peuvent échapper au rapport.

## Vérification

Les essais Linux sans rendu couvrent le lanceur de Mise facile, la collecte sur une scène de test avec le script d’observation 121i, les erreurs volontaires, le regroupement des doublons, la pause, la désactivation et l’export. Versions testées 4.4.1, 4.5.1 et 4.7.2. L’accès à Téléchargements et le rendu tactile sur Android restent à vérifier.
