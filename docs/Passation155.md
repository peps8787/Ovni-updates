# Alina 155 · Relais automatique

Dans Mise facile, choisir **Vérifier maintenant** et relancer le jeu. Dans Iska, toucher **Copier relais**. Dans Termux, arrêter l’ancien relais avec Ctrl+C puis coller et exécuter la commande. Laisser Termux ouvert pendant les créations.

Le relais réutilise les accès Cloudflare et Groq enregistrés dans Termux. Si Cloudflare manque, lancer `bash ~/alina155.sh --cloudflare` pour le configurer. Pour enregistrer Groq, utiliser `bash ~/alina155.sh --groq`. Aucune clé dans le correctif.

Pour une création Iska, Alina essaie Cloudflare, puis Groq si nécessaire, puis Qwen 3B sur le téléphone. Elle mémorise les pauses de quota et réessaie le fournisseur prioritaire après expiration. Les données de création peuvent donc être transmises aux deux services. Pour travailler uniquement en local, lancer `bash ~/alina155.sh --local`.

Qwen choisit les paramètres tactiques du plan. Le premier démarrage local peut nécessiter environ 2,1 Go de téléchargement si les poids manquent. En cas d’indisponibilité du modèle, le jeu peut utiliser son générateur intégré. Les arrêts manuels et la protection thermique restent prioritaires.
