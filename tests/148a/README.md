# Vérifier l’export Iska 148a

Le paquet `148a-Export-Iska.zip` demande la 148, identifiant `148-iska-9d6781570d36`. Le nouveau module `148a-iska-47024c844913` remplace deux scripts. SHA-256 du paquet attendu `8792d47eda1978f7c52c11a364426a8a753ddc880e27134ed022d74828efe271`.

## Reproduction

Utiliser Godot 4.4.1 sous Linux, Python 3, curl, flock et des profils jetables. Laisser les ports 18770 et 18771 disponibles. Depuis la racine du dépôt, effectuer ces contrôles sur des copies importées de la 148 standard et de la variante 121y-bis.

```bash
python3 -B outils/148a/build.py
python3 -B tests/148a/publication.py
bash tests/148a/verifier.sh "$BASE_148" "$SORTIE_NEUVE"
```

Le mode facultatif `RESSOURCES_PARTAGEES=1` utilise des liens symboliques pour les ressources immuables du banc. Ne pas ouvrir les copies partagées dans l’éditeur. Pour tester la diffusion, choisir des sorties neuves et utiliser le téléchargement public.

```bash
python3 -B tests/148a/publication.py "$ZIP_PUBLIC"
python3 -B tests/148a/catalogue.py "$BASE_148" "$ZIP_PUBLIC"
bash tests/148a/verifier.sh "$BASE_148" "$AUTRE_SORTIE_NEUVE" "$ZIP_PUBLIC"
```

## Portée

- **Export.gd** utilise le bouton du jeu sur deux tailles d’écran. Le profil temporaire contient un plan ancien, des résultats d’un autre plan et un champ privé factice. Vérifications de l’UTF-8, des noms distincts, de la sauvegarde inchangée, de la restauration et de l’affichage du chemin de secours lorsque Téléchargements est absent.
- **strategie.py** rejoue le banc 148 avec le relais HTTP signé dans un profil temporaire et des réponses 120B simulées. Quatre exports couvrent le projet initial, le retour de partie, un nouveau plan et la reprise du meilleur après STOP. Python relit les fichiers, compare les plans aux données du banc et vérifie l’absence de la clé temporaire. Le nombre d’appels au modèle reste celui du banc 148.
- **verifier.sh** vérifie aussi le refus d’une base incompatible, les deux sauvegardes du lanceur, la relance, les archives et la mission initiale. **catalogue.py** rejoue les pages publiques de GitHub dans le lanceur avec un profil connaissant les anciennes versions.

Ces essais sans écran ne valident pas les autorisations de stockage Android ni le presse-papiers de l’appareil. Voir la [passation](../../docs/Passation148a.md).
