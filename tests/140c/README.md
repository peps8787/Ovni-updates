# Vérifications de la 140c

[Installation sur téléphone](../../docs/JT-correctifs.md#140c--réponses-chat-du-32b) · [Publication GitHub](https://github.com/peps8787/Ovni-updates/actions/runs/53163291631) · [ZIP public](https://github.com/peps8787/Ovni-updates/releases/tag/maj-5d48736a54d581b7) · [Constructeur](../../outils/140c/build.py)

| Élément | Valeur |
| --- | --- |
| Prérequis | `140b-relais-8c6bf8a388ce` |
| Correctif | `140c-chat-c396f5221f49` |
| Commit de publication | `7f8e76e356e85d6a38aa2d03548a2f967d2edc85` |
| SHA-256 du ZIP | `5d48736a54d581b7b08f198fd3babf084597511ee38cec24e592c6e351325642` |
| Relais | [b15ff40](https://github.com/peps8787/Ovni-updates/blob/b15ff406ef5883923fa51370e34713533e471839/docs/alina140c.sh) |
| SHA-256 du lanceur | `af35845796a92db3a4e85cb71d1b0f8772441fc381caee503b5f6719c8f79d7e` |

## Ce qu’on a pu reproduire

La 140b identifiait une réponse « chat » par la présence de `result.choices`. Sa reprise sans schéma excluait ces réponses. Le journal du téléphone ne contient pas la sortie brute du modèle. La cause exacte du refus sur le téléphone reste donc inconnue.

Dans le [Playground public de Cloudflare](https://playground.ai.cloudflare.com/models?model=%40cf%2Fqwen%2Fqwen2.5-coder-32b-instruct), les trois essais sur ce 32B ont affiché des fragments doublés, y compris les chiffres. Ce phénomène peut dépendre de l’affichage en continu. Les deux textes obtenus après introduction de repères de A à Q sont dans [chat.py](chat.py). Ils sont rejoués dans des enveloppes HTTP synthétiques. La 140b les refuse avec « enveloppe • chat ». La 140c les décode. Aucun appel authentifié avec le compte du joueur et aucun test Android.

La 140c utilise `messages` comme dans les [exemples du modèle](https://developers.cloudflare.com/workers-ai/models/qwen2.5-coder-32b-instruct/). En cas d’incompatibilité de format, une reprise par session est possible avec `prompt` du [schéma synchrone](https://developers.cloudflare.com/workers-ai/models/qwen2.5-coder-32b-instruct/sync-input.json). La consigne fixe et l’ordre des pistes restent les mêmes pendant la reprise. Le relais n’envoie ni le texte du jeu ni la réponse rejetée.

La lecture par paires exige 17 repères doublés dans l’ordre et des valeurs entièrement composées de paires identiques. Les repères simples préservent les chiffres répétés, y compris les zéros initiaux. Le relais accepte aussi les anciens objets JSON complets. Il contrôle toujours les 17 champs avant de déclarer l’origine 32B. Les essais suivants peuvent utiliser le secours local et le code 3036 conserve le blocage par compte jusqu’au prochain jour UTC.

## Contrôles

- [Relais](resultats/relais.log). Deux exemples publics, contenus texte en plusieurs blocs, refus, limites, STOP, chaleur et quota. Une série simulée commence par un chat illisible puis reçoit trois propositions distantes, sans lancer le calcul local. Le test vérifie l’association des valeurs aux 14 pistes de chaque demande. Les réponses répétées servent à tester le transport uniquement.
- [Publication](resultats/publication.log). Le ZIP téléchargé depuis le catalogue de Mise facile correspond aux 11 908 octets du ZIP local. Le test de la commande de Termux télécharge le vrai script épinglé, simule son lancement et vérifie qu’un téléchargement altéré ne le remplace pas.
- [Installation standard](resultats/normal.log) et [variante 121y-bis](resultats/bis.log). Godot 4.4.1 sous Linux sur deux copies ciblées de la 140b avec les fichiers Guardian des deux variantes. Installation du ZIP public par le lanceur du jeu, trois sauvegardes, vérification des empreintes, second passage « Jeu à jour ». Aucun fichier du répertoire ovni modifié. Les tests de refus couvrent un prérequis absent et un script local divergent. Le démarrage complet du jeu et l’exécution intégrale de Guardian restent à vérifier sur appareil.
- [Carnet](Carnet.gd). Le deuxième texte du Playground est décodé par le relais, accepté par le banc 3D existant, enregistré et relu sous Qwen 32B dans le profil de test. La seconde présentation du même geste est refusée. Les 14 parades du profil restent intactes.
- [Liaison Godot](liaison.py). Client installé et serveur du relais en HTTP signé sur la boucle locale avec profil jetable. Les moteurs et l’hôte du client sont simulés. Deux échecs de lecture, reprise du ticket, une réponse 32B, quota simulé, délai sur le deuxième essai, puis secours local au troisième. Test de relance de STOP sur le même ticket.

## Reproduire sur des copies

Utiliser Godot 4.4.1 dans le PATH, des copies 140b déjà importées avec les fichiers de la 135 et des dossiers de sortie neufs. Le téléchargement public est facultatif. Pour utiliser le ZIP local, omettre le dernier argument de verifier.sh.

```bash
bash -n docs/alina140c.sh
python3 -B tests/140c/chat.py
python3 -B outils/140c/build.py
python3 -B tests/140c/publication.py /tmp/public140c
bash tests/140c/verifier.sh /chemin/140b-standard /tmp/controle-standard /tmp/public140c
bash tests/140c/verifier.sh /chemin/140b-bis /tmp/controle-bis /tmp/public140c
```
