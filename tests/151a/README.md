# Iska 151a

Exécuter `python3 outils/151a/build.py` depuis la racine. Sur une copie importée 151, installer le ZIP avec le banc 137b. Utiliser un dossier PROFILS neuf et le chemin absolu du dépôt REPO, depuis la copie du jeu.

```bash
PROFILE=installation bash "$REPO/tests/137b/banc/godot-test" --quit-after 600 -s "$REPO/tests/137b/banc/Installation.gd" -- "$REPO/correctifs" 151a-Creation-Iska.zip
PROFILE=nouveau bash "$REPO/tests/137b/banc/godot-test" --quit-after 3000 -s "$REPO/tests/151a/Creation.gd"
python3 -B "$REPO/tests/150/strategie.py" "$PWD"
```

Le test local déclenche deux créations différentes, interrompt la troisième et vérifie le lancement manuel. Le test distant utilise un relais isolé et un modèle simulé. La première demande de chaque séance doit partir sans brouillon. Une révision conserve le brouillon de la séance et le retour du joueur reste disponible. Contrôler aussi les deux sauvegardes et le deuxième passage sans réinstallation.
