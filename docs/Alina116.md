# Alina 116 · Performances et optimisation

Depuis la 115a, coche **Mise facile**. Après installation, ferme et rouvre le projet Godot sans enregistrer les anciens scripts. Garde tes réglages Termux. Si Guardian signale encore une différence après redémarrage, arrête l’essai et conserve son message.

1. Active CHRONOS, ouvre **Laboratoire → Performances et optimisation**. Le suivi est actif par défaut. La cadence est réglable entre 0,5 et 1 seconde.
2. Joue une première bataille du Temple avec **A**. Avant la suivante, ouvre **Marches A–F** et touche **C**. Rejoue le même trajet aux mêmes réglages et à la même limite de FPS. Alterne A et C trois fois chacun. Le choix reste enregistré pour les prochains combats. Reviens à A pour retrouver le comportement habituel.
3. Consulte **Chutes et zones**, **Comparer**, **Propositions** et **Historique**. Les groupes de comparaison utilisent la configuration et le départ observé. La graine, le trajet, les interventions et la température peuvent différer. Une piste reste à vérifier.
4. Appuie sur **Exporter le diagnostic** ou utilise **Exporter mon travail → Importer sur le téléphone**. Le JSON dans Téléchargements contient aussi la mémoire privée du jeu. Ne le publie pas.

| Mode | Réservistes | Défense de poste |
|---|---|---|
| A | 40 ensemble | habituelle |
| B | 5 × 8, 4 s | habituelle |
| C | 5 × 8, 5 s | habituelle |
| D | 5 × 8, 6 s | habituelle |
| E | 40 ensemble | déplacements courts limités sous conditions |
| F | 5 × 8, 5 s | comme E |

La première sortie dépend du scénario et des places libres. Les délais sont des minima en temps de jeu. Le passage dans le Temple peut arrêter les renforts extérieurs. Le maintien de poste laisse la visée, les tirs, les ordres et les réactions rapprochées au moteur du combat. Aucun arrêt automatique pour gagner des FPS.

Les relevés excluent les pauses reconnues et le mode Statique. Historique local des 12 dernières sessions mesurées, jusqu’à 6 fenêtres récentes par session. Les cinq secondes avant et après peuvent être incomplètes en début, fin ou interruption. La caméra donne le champ géométrique sans tester les murs. Les temps des scripts instrumentés se recouvrent, ils ne doivent pas être additionnés. Une absence de mesure ne prouve pas une absence de coût. Aucun gain Android annoncé.
