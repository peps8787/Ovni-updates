# 151 · Flotte d’Alina sur Iska

Construire avec `python3 outils/151/build.py`. Le constructeur lit les ZIP 149 et 150 puis vérifie l’identifiant 150a. Aucun modèle n’est redistribué. Les fichiers B et C conservent leurs crédits sous `renfort123/Credits.txt` dans le jeu.

Depuis une copie importée 150a, avec REPO et PROFILS absolus et un profil jetable neuf, lancer sous Godot 4.4.1 les commandes suivantes. Rejouer sur les deux versions de Guardian, dont la 52e avec le duel 121y.

```bash
export PROFILE=installation
bash "$REPO/tests/137b/banc/godot-test" --quit-after 600 -s "$REPO/tests/137b/banc/Installation.gd" -- "$REPO/correctifs" 151-Flotte-Iska.zip
PROFILE=vol bash "$REPO/tests/137b/banc/godot-test" --quit-after 1800 -s "$REPO/tests/151/Flotte.gd"
PROFILE=local bash "$REPO/tests/137b/banc/godot-test" --quit-after 1800 -s "$REPO/tests/150/Iska.gd"
```

Attendre une installation, quatre sauvegardes, « Jeu à jour », FLOTTE_OK et LOCAL_OK sans erreur. Vérifier les quatre modèles, le rappel, les 30 premiers soldats, le déclenchement anticipé à 24 pertes, les 16 renforts, les positions de dépose et la sortie des appareils. Les tests sans écran ne mesurent pas la fluidité Android. Le pilote du joueur conserve son appareil. Les décisions de vol sont calculées localement à partir des plans existants et de la situation de la bataille.
