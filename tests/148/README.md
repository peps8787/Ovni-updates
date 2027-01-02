# Vérifier l’atelier 148

Le [constructeur](../../outils/148/build.py) relit les ZIP de la 147 et de la 145 sans les modifier. Le ZIP 148-Atelier-Iska.zip remplace sept fichiers et exige la 147 (`147-iska-ba6214ae6a13`). Identifiant `148-iska-9d6781570d36`, SHA-256 `74c68e8f28b28c85271e00ff05423fadf80604e39631a1be928129d017383179`.

## Reproduction

Utiliser Python 3, Godot 4.4.1 sous Linux, curl, flock et des copies de test 147 déjà importées. Les ports 18770 et 18771 doivent être libres. Exécuter depuis la racine du dépôt.

```bash
bash -n docs/alina148.sh
python3 -B outils/148/build.py
python3 -B tests/148/protocole.py
python3 -B tests/148/relais.py
python3 -B tests/148/publication.py
bash tests/148/verifier.sh "$BASE_147" "$SORTIE_NEUVE"
python3 -B tests/148/parcours.py "$SORTIE_NEUVE/jeu"
```

Refaire le banc sur la variante 121y-bis, dans un autre dossier neuf. Après diffusion, `python3 -B tests/148/publication.py "$TELECHARGEMENT_NEUF"` vérifie le catalogue public et télécharge le ZIP sans authentification. Passer ce dossier en troisième argument de verifier.sh. Le mode facultatif RESSOURCES_PARTAGEES=1 réserve les liens physiques aux gros fichiers de ressources sur le même volume.

## Portée

- Le relais HTTP et ses signatures sont réels avec une association temporaire. Les réponses Workers AI sont simulées, y compris les refus et erreurs de quota. Les propositions d’exemple restent dans les tests. Les tests de régression couvrent les gestes, les cartes et l’action historique de la 147.
- Le jeu ouvre la scène par le menu, lance deux essais avec retour numérique sans avance artificielle de l’horloge, puis une partie sur le projet validé. Les contrôles portent sur les lots de rendu, les volumes, les effectifs, les tirs, les règles, une défaite, le retour du bilan réel de cette partie, la reprise du meilleur, STOP et le rejeu hors ligne. Le pilotage automatisé vérifie aussi la victoire sur un projet synthétique.
- Archives.gd charge une sauvegarde 147, interrompt le banc, compare l’empreinte de la sauvegarde et vérifie que la mission originale reste sans abris supplémentaires. Le lanceur vérifie les prérequis, le refus des divergences, les sauvegardes et la relance. Les essais utilisent des profils neufs.
- Les contrôles sans écran ne mesurent ni la qualité visuelle sur Android, ni les performances du téléphone, ni les neurones consommés ou la qualité des réponses en direct. Voir la [passation](../../docs/Passation148.md) et le [guide téléphone](../../docs/JT-correctifs.md).
