# Vérifications de la 140b

[Installation sur téléphone](../../docs/JT-correctifs.md#140b--relais-et-progression) · [Publication GitHub](https://github.com/peps8787/Ovni-updates/actions/runs/53161155752) · [ZIP public](https://github.com/peps8787/Ovni-updates/releases/tag/maj-4fd85fe8636791b8) · [Constructeur](../../outils/140b/build.py)

| Élément | Valeur |
| --- | --- |
| Prérequis | `140a-relais-fb9f31476c31` |
| Correctif | `140b-relais-8c6bf8a388ce` |
| Commit publié | `1400e76f7bef84e5de3e0acea5899eccb4e311b3` |
| SHA-256 du ZIP | `4fd85fe8636791b832f92998343896ec81b8b7a29ff4d1a3ade3b9b8c750f7df` |
| Relais | [fdc42db](https://github.com/peps8787/Ovni-updates/blob/fdc42dbda39126cc8ba08e109febfcf731e617b2/docs/alina140b.sh) |
| SHA-256 du lanceur | `4b65639d96b800686acb7f731f7d3d7ac663700670c8ab0c2c267bf8b8732095` |

## Résultats

- [Publication](resultats/publication.log). Le ZIP téléchargé depuis le catalogue de Mise facile correspond aux 28 443 octets de la construction locale. Le bouton Copier 32B télécharge le script épinglé, puis contrôle son empreinte avant remplacement. Un téléchargement altéré a été refusé.
- [Relais](resultats/relais.log). Onze formats de réponse lus, quinze refus. Le [schéma synchrone de Qwen 32B](https://developers.cloudflare.com/workers-ai/models/qwen2.5-coder-32b-instruct/sync-input.json) spécifie `prompt`. Le relais l'utilise sans reprendre le texte du jeu. Si le mode structuré échoue, une bascule sans schéma est permise par session. Le contrôle final des 17 champs reste obligatoire. Aucune valeur manquante n’est inventée. Le code 3036 bloque les appels par compte jusqu'au jour UTC suivant.
- [Installation standard](resultats/normal.log) et [variante 121y-bis](resultats/bis.log). Sous Linux avec Godot 4.4.1, deux copies ciblées reconstituées à partir des archives, avec les fichiers protégés des deux variantes de la 137a et les dépendances graphiques nécessaires de Ovni. Le lanceur du jeu a traité le ZIP public avec un catalogue local de test. Six sauvegardes, six empreintes vérifiées, puis « Jeu à jour ». Aucun fichier du répertoire ovni modifié. Le prérequis absent et le dernier script divergent ont chacun empêché toute installation. Ces contrôles ne couvrent pas le démarrage du jeu complet ni l’exécution intégrale de Guardian.
- [Progression](Progres.gd). Un profil de test v7 sur la 140a avait un geste, 137 m, 14 parades, six décisions réussies et 112,62 points. La 140b lui reconnaît deux défis déjà réussis, soit 114,62 points. Après 60 recherches locales avec graine fixe, les six défis sont réussis, soit 118,62 points. Relecture du carnet et des mesures intactes. Les gains sont des décisions simulées. Les coups au Temple ne sont jamais crédités par ces tests.
- [Liaison Godot](Liaison.gd) et [serveur local](liaison.py). Le client du ZIP et le relais réel utilisent des requêtes HTTP signées avec un profil jetable. Les modèles et l’hôte du client sont simulés. Deux échecs de lecture successifs, même ticket, une réponse 32B, quota simulé, délai isolé au deuxième essai et réponse 3B au troisième. Le double du banc accepte les deux réponses non vides. Nouvelle tentative d’arrêt après échec d’envoi. Le test Python vérifie aussi la perte de l’accusé après annulation effective.
- Le flux local des gestes libres accepte uniquement une fin complète, avec un délai de faible débit de 420 s et une durée maximale de 1 200 s au lieu de la limite unique de 300 s. Les autres ateliers gardent leur durée initiale. Un flux local synthétique a également été relu avec curl. Un test sur pseudo-terminal a vérifié la rotation d'un code jetable, son refus pendant l'écoute du relais et les droits privés du nouveau fichier.

La forme exacte des réponses précédemment refusées reste inconnue. Aucun accès au compte Workers AI du joueur, aucun appel authentifié au 32B, aucun calcul avec les poids réels ni essai sur Android pour cette version. Le résultat de chaque demande reste visible dans Gestes. Les avertissements de llama-server sur les emplacements du cache ne prouvent pas à eux seuls un échec.

## Reproduire sur des copies

Placer Godot 4.4.1 dans le PATH et choisir une copie 140a déjà importée pour chaque variante. Les dossiers de sortie doivent être neufs. Les essais créent leurs profils temporaires. Le téléchargement public est facultatif pour un test local.

```bash
bash -n docs/alina140b.sh
python3 -B outils/140b/build.py
python3 -B tests/140b/relais.py
python3 -B tests/140b/publication.py "$PUBLIC"
bash tests/140b/verifier.sh "$BASE_140A" "$SORTIE" "$PUBLIC"
bash tests/140b/verifier.sh "$BASE_140A_BIS" "$SORTIE_BIS" "$PUBLIC"
```
