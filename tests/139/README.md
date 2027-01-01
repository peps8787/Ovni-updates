# Vérifier la création autonome de la 139

Le [ZIP de Mise facile](../../correctifs/139-Inventions-3B.zip) exige `138-libre-e5cd12a84075`. Identifiant `139-invention-681e94117e59`, SHA-256 `8b92519e32995d3bde32c9b68af6ebccdc1c219d98208398efeeaf388315da3e`. Huit scripts, dont sept remplacés avec sauvegarde. Aucun mouvement préenregistré, poids ou modèle 3D dans le ZIP.

## Comment reconnaître une invention

Chaque demande de mouvement du [relais 139](../../docs/alina139.sh) utilise un seul message et aucune pose précédente. Le relais varie l’ordre de rédaction des pistes sans donner de valeurs. Le 3B choisit un nom et compose les quatorze courbes, le saut et le rythme. Le jeu valide les valeurs puis teste le mouvement sur le squelette existant. Ce mécanisme fonctionne sans entraînement des poids.

Le [contrôle de nouveauté](../../outils/139/Invention.gd) requiert au moins quatre courbes mobiles distinctes sur deux zones du corps et refuse une courbe mobile recopiée sur six pistes ou plus. Alina compare neuf échantillons par piste après centrage et normalisation d’amplitude. Elle teste aussi le miroir et la lecture à rebours. Au moins trois trajectoires doivent diverger sur deux zones parmi l’axe du corps, les appuis et les deux bras. Le banc 138 conserve ses vérifications de distance, de vitesse et de position des lames. Ce filtre peut rejeter des gestes expressifs proches ou laisser passer des ressemblances. Il compare le carnet et jusqu’à 48 créations libres archivées sur cet appareil.

## Vérifications sous Linux

* [Parution sur Mise facile](https://github.com/peps8787/Ovni-updates/releases/tag/maj-8b92519e32995d3b) au commit `f86ecef`. Le catalogue public place la 139 après la 138. Le ZIP et le lanceur récupérés sur GitHub correspondent octet pour octet aux fichiers testés. [Réinstallation du ZIP public](resultats/publication.log) sur copie standard, sous Godot 4.4.1. Une installation, puis « Jeu à jour », menu 139, sept sauvegardes et contrôles 3D réussis.
* [Relais réels avec modèle HTTP simulé](resultats/relais.log). STOP et Suspendre auto ont annulé le ticket. Après relance, le relais 139 a traité une réponse tronquée en deuxième position puis évalué la troisième. Le relais 137b a fourni deux réponses avec historique que le jeu a écartées. Le relais 130i a conservé le mode variante du 1,5B.
* [ZIP final et vrai Qwen 2.5 3B](resultats/qwen3b.log) sous Godot 4.7.2. La série automatique a repris à 1/3 après fermeture forcée de Godot. Le jeu a conservé BustleBlast au repos, VortexSwipe et GlimpseThroughTwist en attaque. Les trois affichent 1,35 s avec des pistes et des intervalles différents. Le troisième a ajouté un départ et un impact sur une cible de test dans TEST 188, puis dans TEST V188 bis. Les trois mouvements ont été relus après sauvegarde. Ces deux contacts ne mesurent pas la performance générale en bataille.
* [Parcours Godot 4.7.2](resultats/parcours47.log) sur une copie de la 138 standard. Le lanceur a installé un correctif puis affiché « Jeu à jour ». Contrôles de Guardian, des secours et des profils, des pauses et reprises, des compagnons, du contact avec la cible et de l’obstacle. Les cartes peuvent rester en pause.

* [Essai initial avec le vrai Qwen 2.5 3B Instruct Q4_K_M](resultats/prototype.log), llama.cpp b13880 et Godot 4.7.2. Le prototype à 230 jetons a produit trois gestes de 1,81 s, 1,10 s et 1,60 s. Une cible placée sur le parvis a reçu un impact de VortexTilt dans chacun des deux modes. Sur une autre série, une réponse tronquée a interrompu les essais après 1/3. Le relais final prévoit 320 jetons en sortie et conserve la place de chaque réponse invalide pour poursuivre la série.
* [Contrôle des contextes](resultats/contextes.log). Une réponse sentinelle ne se retrouve dans aucune demande suivante du 3B. Une troncature simulée au milieu laisse le troisième essai disponible. Les autres ateliers gardent leur historique.
* [Installation 4.4.1 avec les protections 121y-bis](resultats/compat441.log). Le lanceur refuse d’abord la 137a standard comme prévu puis applique la bonne variante, la 137b et la 138. La 139 s’installe seule au passage suivant. Vérification des sept sauvegardes, des huit empreintes, de Guardian, des trois secours, de l’ancien carnet et des contacts au banc. Les copies de test ont été reconstituées à partir des fichiers du jeu et des archives de correctifs. La branche 121y-bis porte ici sur les scripts protégés du laboratoire.
* [Exemples de refus](Original.gd). Le contrôle écarte notamment les trois jeux de pistes du journal de la 138 et retrouve un mouvement après sa sortie des douze cases et une relance.

Les essais utilisent des profils jetables et des scènes contrôlées. Le résultat varie à chaque série. Aucun test sur un téléphone Android. La fluidité du rendu, la consommation et le maintien de Termux en arrière-plan restent à mesurer sur appareil.

## Reproduire sur des copies

Placer la version de Godot choisie dans le PATH. Utiliser une base 138 importée, un dossier de sortie neuf hors du projet et des ports 18770 et 18771 libres.

```bash
python3 outils/139/build.py
python3 tests/139/relais.py
bash tests/139/verifier.sh "$BASE" "$SORTIE"
bash tests/139/liaison.sh "$SORTIE/jeu"
```

Pour le test réel, placer llama-server dans le PATH et choisir le GGUF vérifié par le lanceur. Le test des scènes nécessite au moins une attaque validée.

```bash
python3 tests/137a/liaison.py "$SORTIE/jeu" --ecole --trois --relais139 --relance --temple --gguf "$GGUF_3"
```

Pour le parcours 121y-bis, partir de la 138 standard avec ses sauvegardes. Le commit historique `44fc9cafeac7305daf4cf10cedc591af4830bc54` doit être disponible. Le script crée une nouvelle copie de test pour rejouer la file.

```bash
REPO="$PWD"
python3 tests/139/compat.py "$BASE" "$BIS"
(cd "$BIS" && PROFILS="$BIS-profils" PROFILE=inst bash "$REPO/tests/137b/banc/godot-test" --quit-after 350 -s "$REPO/tests/137b/banc/Installation.gd" -- "$REPO/correctifs" 137a-Liaison-Alina.zip 137a-Compat-121y-bis.zip 137b-Programme-Termux.zip 138-Mouvements-Libres.zip)
bash tests/139/verifier.sh "$BIS" "$SORTIE-bis"
```

Pour comparer les téléchargements publics et tester le ZIP public dans une nouvelle copie de la 138, indiquer deux dossiers de sortie neufs.

```bash
python3 tests/139/publication.py "$PUBLIC"
bash tests/139/verifier.sh "$BASE" "$SORTIE-public" "$(realpath "$PUBLIC")"
```
