# Vérifier la 142

Parent 141-cartes-dc506b5d7a27. ZIP 142-Alina-120B.zip de 27 901 octets. SHA-256 `187372b653723ddca186a254ddd41dd7786f92adeb8d0c1b6f653086c895f82d`.

Depuis la racine, avec Python 3, Godot 4.4.1 et les prérequis du banc 137b, lancer les commandes suivantes. Refaire la dernière sur la variante 121y-bis avec un autre dossier de sortie.

```sh
python3 outils/142/build.py
python3 -B tests/142/cascade.py
python3 -B tests/142/publication.py /tmp/zip142
bash tests/142/verifier.sh /chemin/jeu141 /tmp/controle142 /tmp/zip142
```

Le contrôle de publication sans argument teste le ZIP local et la commande épinglée. Avec un répertoire neuf il télécharge aussi le paquet public. Les tests de liaison simulent les moteurs. La réponse de 17 lignes enregistrée sur le 32B sert de contenu pour simuler un succès du 120B. Le deuxième plan est un rejeu du 3B. Godot exécute réellement les contrôles de signature, carnet, banc, immersion et navigation. Aucun accès au compte Cloudflare du joueur.

Essai local distinct sous Linux avec llama-server et le vrai GGUF. HOME temporaire, GGUF sous .local/share/chronos70, lancement de docs/alina142.sh --local. Les GET /health et /v1/models sur le port 18770 ont répondu sans serveur sur 18772. Un POST /v1/chat/completions de trois tokens a lancé le 3B et renvoyé du texte. Le relais a signalé son déchargement après une minute. La latence et la mémoire sous Android restent à mesurer.

## Diffusion

[Workflow 53189468361](https://github.com/peps8787/Ovni-updates/actions/runs/53189468361) réussi pour le commit 39e3616. [Version publique de Mise facile](https://github.com/peps8787/Ovni-updates/releases/tag/maj-187372b653723ddc). Voir le [contrôle du téléchargement](resultats/publication.log) et les [tests de bascule simulés](resultats/cascade.log).

Pour reproduire le [test du vrai 3B](resultats/memoire.log), libérer les ports locaux 18770 à 18772 sur une machine de test Linux avec llama-server disponible et lancer `python3 -B tests/142/memoire.py /chemin/qwen2.5-3b-instruct-q4_k_m.gguf`. Utiliser le GGUF Q4_K_M attendu par le relais. Ce test démarre un processus local isolé et attend son arrêt.

Les deux installations du ZIP téléchargé ont réussi sur les copies [standard](resultats/public-normal.log) et [121y-bis](resultats/public-bis.log), avec six sauvegardes par installation puis « Jeu à jour ». Les journaux résument les contrôles du banc avec moteurs simulés.
