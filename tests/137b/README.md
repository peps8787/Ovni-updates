# Vérifier la 137b de Mise facile

Le [paquet](../../correctifs/137b-Programme-Termux.zip) porte l’identifiant `137b-programme-eea6fe19f1b9` et exige `137a-liaison-c7d5aaf349d3`. Son SHA-256 est `ac53806110e5b2a0615b799dc5451d02866990e442f06271e7178eb0a65ca9d9`. Les anciens résultats du prototype sont décrits dans la [passation](../../docs/Passation137b.md).

## Résultats sur copies de test sous Linux

| Scénario | Observation |
| --- | --- |
| [137a standard issue de 121p, Godot 4.7.2](resultats/137b-121p.log) | Une installation, puis « Jeu à jour ». Les 11 empreintes et les 7 sauvegardes concordent. Menu, Guardian, trois secours, carnet et essais des compagnons validés. |
| [137a issue de 121y-bis, Godot 4.4.1](resultats/137b-121y-bis.log) | Même résultat. Le lanceur a également installé toute la chaîne depuis la 136c, après sélection de la variante compatible de 137a. |
| [Qwen 2.5 3B Instruct Q4_K_M et relais 137b](resultats/qwen3b.log) | Cartes en pause, tactiques à 112,62 points et 6/6. Godot fermé de force après la première proposition puis relancé avec la même association. Une seule série, trois réponses évaluées une fois chacune, un geste conservé en v7, un doublon et une trajectoire trop proche écartés. |
| [TEST 188 et TEST V188 bis](resultats/qwen3b.log) | Le même profil a chargé le geste retenu dans chaque scène. Un départ et un impact supplémentaires dans chaque rencontre avec une cible placée sur le parvis. Compteurs relus dans le carnet. |
| [STOP et Suspendre auto](resultats/annulations.log) | Modèle HTTP simulé, relais 137b réel. Dans chaque cas, une série annulée chez le relais et aucune reprise en attente sur disque. |

Le lanceur du jeu a traité les vrais ZIP à partir de réponses de téléchargement locales. Les copies de test ont été reconstituées à partir de la base Temple 4.4.1 et des correctifs historiques. Les essais ciblent le laboratoire et des rencontres courtes. L’import sans rendu sous 4.4.1 signale des textures nulles dans le moteur factice. La fluidité, le rendu et la survie du processus Termux sous Android restent à mesurer sur l’appareil.

## Reproduire

Depuis la racine du dépôt, choisir la version de Godot dans le PATH. Définir `BASE` comme chemin d’une copie importée en 137a et `SORTIE` comme chemin neuf hors de cette copie. Le banc crée une copie du jeu et des profils jetables. L’installation modifie uniquement cette nouvelle copie.

```bash
python3 outils/137b/build.py
bash tests/137b/banc/verifier137b.sh "$BASE" "$SORTIE"
PROJET="$SORTIE/jeu"
python3 tests/137a/liaison.py "$PROJET" --ecole --trois --stop
python3 tests/137a/liaison.py "$PROJET" --ecole --trois --suspendre
python3 tests/137a/liaison.py "$PROJET" --ecole --trois --relance
```

Pour l’essai réel, libérer les ports locaux 18770 et 18771, mettre `llama-server` dans le PATH et définir `GGUF_3` comme chemin du fichier officiel vérifié par [le lanceur](../../docs/alina137b.sh). Le test ci-dessous a utilisé Godot 4.4.1 et llama.cpp b13880. Les résultats varient selon les propositions. Le test exige au moins une validation 3D pour poursuivre vers les deux combats.

```bash
python3 tests/137a/liaison.py "$PROJET" --ecole --trois --relance --temple --gguf "$GGUF_3"
```

[Reprise.gd](Reprise.gd) vérifie hors ligne le changement d’association, la désactivation de la connexion automatique, une reprise altérée et la suppression du suivi après déconnexion. [Liaison.gd](Liaison.gd) vérifie la réception et la persistance. [Temple.gd](Temple.gd) utilise le carnet du même essai, sans insérer de poses de test.
