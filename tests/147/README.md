# Vérifier Iska 147

Le [constructeur](../../outils/147/build.py) relit les paquets historiques. Le ZIP `147-Iska-Alina.zip` contient huit remplacements et exige `146-iska-f420a71adc99`. SHA-256 `d257820188b6a01c593c1c8a494d503ca6b94e796ef79d4a1021258634fc877a`. Le [relais 147](../../docs/alina147.sh) est épinglé à 2780cbd.

## Reproduction

Utiliser Godot 4.4.1 sous Linux, Python 3, curl, flock et des copies de test 146 déjà importées. Les ports 18770 et 18771 doivent être libres. Exécuter depuis la racine du dépôt.

```bash
python3 outils/147/build.py
python3 -B tests/147/protocole.py
python3 -B tests/147/publication.py
bash tests/147/verifier.sh "$BASE_146" "$SORTIE_NEUVE"
python3 -B tests/147/parcours.py "$SORTIE_NEUVE/jeu"
```

Refaire le banc sur la variante 121y-bis, dans un autre dossier neuf. Après diffusion, `python3 -B tests/147/publication.py "$TELECHARGEMENT_NEUF"` récupère le ZIP anonyme et vérifie le catalogue. Passer ce dossier en troisième argument de verifier.sh. Le mode facultatif RESSOURCES_PARTAGEES=1 réserve les liens physiques aux gros fichiers de ressources sur le même volume.

## Portée

Les réponses Cloudflare sont simulées, avec contrôle de l’ordre des appels et de la consigne. Il n’y a pas d’accès au compte du joueur. Les tests emploient le vrai relais HTTP signé avec une association temporaire, la scène et la simulation du jeu. L’horloge de budget est avancée artificiellement dans le banc pour autoriser une seconde création. Le test d’intégration couvre l’arrivée de la navette, une défaite réelle, le retour à la plage, la transmission des mesures numériques et un deuxième plan. Il vérifie le rappel du meilleur, la limite de demandes, STOP et le lancement du plan mémorisé. Le test de pilotage réutilise le scénario de la 146 avec des ordres synthétiques jusqu’à la prise de l’avant-poste.

Les contrôles ne mesurent ni les performances du téléphone ni la quantité de neurones consommés par le fournisseur. Confirmer en direct que le nom de la stratégie suit GPT-OSS 120B puis que Test 3D démarre sa bataille. Voir le [guide](../../docs/JT-correctifs.md) et la [passation](../../docs/Passation147.md).

## Résultats de diffusion

Le [workflow 53216227945](https://github.com/peps8787/Ovni-updates/actions/runs/53216227945) a réussi sur [4816344](https://github.com/peps8787/Ovni-updates/commit/4816344166e9e5d13fd2f758650031c0259d127a). Le [ZIP public](https://github.com/peps8787/Ovni-updates/releases/tag/maj-d257820188b6a01c) de 29 633 octets a passé le [contrôle de publication](resultats/publication.log). Le [parcours depuis la 142](resultats/chaine.log) a installé les cinq versions suivantes dans le même passage. Les copies [standard](resultats/public-normal.log) et [121y-bis](resultats/public-bis.log) de la 146 ont chacune reçu le correctif public puis indiqué « Jeu à jour ». Aucun fichier du répertoire ovni ni project.godot modifié.

Les extraits du banc couvrent le [protocole et l’annulation](resultats/protocole.log) et la [victoire pilotée sur plan synthétique](resultats/victoire.log). Une défaite sur le même plan a validé le retour à la plage, la conservation du bilan et sa réutilisation par la requête suivante. Les deux appels distants de ce scénario sont simulés.
