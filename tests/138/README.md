# Vérifier les mouvements libres de la 138

Le [paquet](../../correctifs/138-Mouvements-Libres.zip) exige `137b-programme-eea6fe19f1b9`. Il porte l’identifiant `138-libre-e5cd12a84075` et le SHA-256 `fb8e976189923d48347bfd06cb003d5978451dc1b728b96f3664dd06e19eda60`. Il ne contient aucun exemple de mouvement, poids de modèle ou nouveau fichier de personnage.

## Ce qui a été observé sous Linux

* Avec le [vrai Qwen 2.5 3B Instruct Q4_K_M](resultats/qwen3b.log), Godot 4.7.2 et llama.cpp b13880, Alina a lancé une série automatiquement, cartes en pause. Après une fermeture forcée de Godot, la même série a repris à 1/3. Trois séquences ont été enregistrées et relues. Leurs pistes sont visibles dans le journal. Certaines se ressemblent et les trois ont la même durée de 3,11 s. La troisième a touché une cible placée sur le parvis dans TEST 188 puis dans TEST V188 bis. Chaque scène a ajouté un départ et un impact. Les propositions varient et une série peut ne contenir aucune attaque exploitable.
* Les contrôles déterministes [4.4.1](resultats/libre441.log) et [4.7.2](resultats/libre47.log) utilisent des entrées réservées au test. Pendant la lecture, changer le programme de base, la marche, la main et la hauteur de visée conserve les neuf points suivis. Modifier le bras gauche déplace sa pointe de plus de 35 cm sans déplacer la droite. Une frappe tardive touche à 80,1 % du geste, une seule fois. Un mur bloque le coup. Une menace interrompt le geste de repos.
* Sur les deux bases 137b, issues de 121p et 121y-bis, le lanceur a appliqué le ZIP par téléchargement simulé, vérifié les dix fichiers et huit sauvegardes puis affiché « Jeu à jour ». Contrôle de Guardian, des trois secours et des anciens gestes après relance. Aucun test sur appareil Android.
* Les [essais du relais](resultats/relais.log) avec modèle HTTP simulé couvrent STOP, Suspendre auto et la reprise de série pour les deux tailles de modèle. [Parcours 4.4.1](resultats/parcours441.log) et [parcours 4.7.2](resultats/parcours47.log).
* Le [ZIP publié sur GitHub](https://github.com/peps8787/Ovni-updates/releases/tag/maj-fb8e976189923d48) correspond octet pour octet au paquet testé. [Nouvelle installation depuis le fichier téléchargé](resultats/publication.log) sur une copie de la 137b sous Godot 4.4.1, puis vérification du menu CHRONOS / 138 et du lecteur.

La première demande de chaque série part de pistes vides. Pour les deux réponses suivantes, le relais 137b montre au modèle sa proposition précédente en lui demandant une idée différente. Le moteur de lecture ne superpose aucune attaque à ces données. Deux réponses peuvent se ressembler. Le banc rejette notamment un geste déjà connu dont seul le tempo change.

## Reproduire sur des copies

Utiliser une copie importée en 137b pour `BASE`, un chemin neuf pour `SORTIE` et la version de Godot souhaitée dans le PATH. Les profils sont isolés.

```bash
python3 outils/138/build.py
python3 tests/138/publication.py "$SORTIE-public"
bash tests/138/verifier.sh "$BASE" "$SORTIE"
PROJET="$SORTIE/jeu"
python3 tests/137a/liaison.py "$PROJET" --ecole --trois --stop
python3 tests/137a/liaison.py "$PROJET" --ecole --trois --suspendre
python3 tests/137a/liaison.py "$PROJET" --ecole --trois --relance
python3 tests/137a/liaison.py "$PROJET" --ecole --relance
```

Sans GGUF, le relais utilise un modèle HTTP simulé. Pour l’essai réel, libérer les ports 18770 et 18771, rendre `llama-server` accessible dans le PATH et choisir le GGUF vérifié par [le lanceur](../../docs/alina137b.sh). Le test des scènes exige une attaque retenue par le banc.

```bash
python3 tests/137a/liaison.py "$PROJET" --ecole --trois --relance --temple --gguf "$GGUF_3"
```
