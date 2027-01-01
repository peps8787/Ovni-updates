# Alina 142

Base GitHub b870880, parent 141-cartes-dc506b5d7a27. [Construction](../outils/142/build.py) depuis les ZIP publics 140d et 141. [Contrôles](../tests/142/README.md).

Le [relais](alina142.sh) épinglé à af4bb26 envoie uniquement des consignes de création construites localement à [GPT-OSS 120B](https://developers.cloudflare.com/workers-ai/models/gpt-oss-120b/). Il conserve le compte Workers AI et le code d’association sur le téléphone. Aucun diagnostic privé à demander. Le modèle reçoit des messages et une limite de sortie de 2048 tokens pour un geste ou 4096 pour une carte. Les réponses Chat et les messages finaux de type output_text passent par les contrôles de la 141.

Un refus du lecteur, un souci réseau ou un moteur indisponible permet un essai Qwen 32B puis le secours 3B. Le code 3036 bloque les deux modèles distants du compte jusqu’au prochain jour UTC. Une carte écartée ensuite dans Godot peut déclencher une nouvelle demande signée limitée au 32B puis au local. Les gestes restent soumis au banc de nouveauté et de contact. Une réponse lisible peut donc être écartée.

Le port 18771 conserve les tickets signés. La façade locale sur 18770 répond aux sondes du jeu sans lancer llama-server. Une inférence locale, y compris dans les autres ateliers, peut le lancer sur 18772 via chronos142.sh. Le premier usage peut nécessiter le téléchargement du GGUF. Le compteur d’utilisateurs protège les calculs en cours. Arrêt après 60 secondes sans inférence locale. Conserver les protections Guardian et le format des archives 141.

Valider sur téléphone le premier appel réel de chaque type, la durée de démarrage à froid et les reprises après veille Android. Ne jamais présenter le rejeu de la réponse historique du 32B comme une génération réelle du 120B.
