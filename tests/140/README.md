# Vérifier la 140

[Installation sur téléphone](../../docs/JT-correctifs.md) · [Lanceur](../../docs/alina140.sh) · [Construction](../../outils/140/build.py) · [ZIP](../../correctifs/140-Cloudflare-32B.zip)

La 140 exige la 139 (`139-invention-681e94117e59`). L’identifiant du correctif est `140-cloudflare-22f41cf833de`. Son SHA-256 est `afc011887b7a5dd15cd54f22be87ff26d4c984cd57b790dc92e12ac5a3c34013`. La commande de configuration vérifie aussi le lanceur du commit `bd8ced6dd5ca59521fd0bf4491d7c02a423964c1`.

## Résultats Linux avec Godot 4.4.1

[Nouvelle vérification de la 140 publique, activation et écran](resultats/activation.log). Sur les deux parcours, le menu et les trois aperçus fonctionnent avec les ressources importées par Godot 4.4.1. Si l’aperçu du B2 échoue après un changement de version de Godot, vérifier l’import de `B2-109t.glb` dans la copie de test. Un cache de la 4.7.2 a fait échouer le contrôle sur la 4.4.1.

Après fermeture forcée à 1/3, le relais a repris le même ticket. Le premier geste « Onde libre » et le code 3036 provenaient du simulateur. Le vrai 3B a créé **BladeWhirl** et **CrescentMoon** sans geste de référence. Les deux ont passé le banc de contact. Après sauvegarde et relecture, **CrescentMoon** a porté un coup dans chaque mode du Temple en situation contrôlée. Les noms et les résultats varient selon la série.

- [Activation dans Termux](activation.py). Le test exécute la partie Python de [l’installateur](../../outils/140/activer.sh) dans un dossier jetable. Les saisies et le transport sont simulés. Il vérifie le refus d’un fichier altéré, les ports occupés, le refus du forfait, la confusion entre compte et jeton, les permissions du fichier, la conservation de l’ancien accès après échec, les codes 3036 et 3040 et la reprise un autre jour UTC. Le relais chargé dans ce test est celui de la 140, contrôlé par son empreinte.
- [Bilan sur écran étroit](Ecran.gd). Le test ouvre le panneau Gestes avec un bilan mixte simulé aux formats 1280 × 720, 800 × 360, 640 × 360 et 800 × 600. Il vérifie la position du bouton et du lecteur, les trois lignes du bilan et la fin du défilement. Les contrôles de géométrie sous Godot sans écran ne mesurent ni le confort de lecture ni les interactions tactiles sur Android.

[Catalogue public, empreintes et réinstallation](resultats/publication.log) · [Passation Codex](../../docs/Passation140.md) · [Série complémentaire avec les deux moteurs simulés](resultats/simulation.log)

- [Installation standard](resultats/standard.log) et [parcours de compatibilité 121y-bis](resultats/compat.log). Huit fichiers installés dont cinq remplacés avec sauvegarde. Relance « Jeu à jour », menu, secours et contrôle des profils. Le parcours standard comprend aussi les anciens essais de combat, de suspension et de nouveauté. La compatibilité porte sur les scripts protégés du laboratoire. Les copies locales de test partagent les ressources importées immuables par liens physiques.
- [Relais](resultats/relais.log). Les réponses Workers AI sont simulées, avec et sans quota, avant et après le changement de jour UTC. Vérifications du transport sans jeton réel, des codes 3036 et 3040, du repli sans accès, des formats invalides et de la chaleur. Aucun compte n’est nécessaire au banc.
- [Série mixte](resultats/mixte.log). Le test remplace uniquement l’accès distant et la configuration dans une copie temporaire. « Onde libre » provient du banc 138. Après la première réponse, fermeture forcée de Godot puis relance avec le même relais. Au deuxième essai, le banc renvoie HTTP 429 et le code 3036. Le vrai Qwen 2.5 3B Instruct Q4_K_M local a ensuite créé **VortexSwipe**, une attaque, et **BladeSentry**, un geste de repos. Trois essais sur un seul ticket, trois origines relues après sauvegarde. Le bilan reste disponible même quand le journal de 24 lignes a évincé le premier événement. Une rencontre contrôlée au Temple a donné un départ et un impact de VortexSwipe dans chaque mode. Les gestes du modèle peuvent varier à chaque essai.
- [Arrêts et compatibilité](resultats/interruptions.log). STOP et suspension ont chacun annulé un ticket en cours. Un ancien relais 139 a repris une série après fermeture du jeu et traité le troisième essai après une réponse tronquée.
- [Atelier](Atelier.gd) et [mise à couvert](resultats/abris.log). Composition locale de 144 séquences, conservation de 16, lecture sur les deux modèles, sauvegarde et refus d’écraser un carnet endommagé. Le banc [Abri.gd](Abri.gd) fixe la menace, le côté de départ et la géométrie des obstacles sur le parvis. Pour les deux compagnons, déplacement d’environ 1,07 m par le moteur du jeu, occultation vérifiée à deux hauteurs, flexion puis sortie de couverture après retrait de l’obstacle. Cette situation contrôlée ne mesure pas un taux de réussite en partie libre.

Le 32B distant est réservé aux pistes libres d’Ahsoka. Les créations du duo viennent du générateur local, qui module ses choix de côté à partir des réussites mesurées. Aucun poids de modèle de langage n’est modifié. Une série en cours peut continuer si seul Godot ferme et que Termux reste actif. La prochaine série exige le retour du jeu. Aucun appel authentifié au compte Cloudflare du joueur, test sur son téléphone, relevé de consommation ou mesure de FPS Android n’a été réalisé.

## Reproduire sur des copies

Utiliser Python 3, Godot 4.4.1 dans le PATH et une copie de la 139 déjà importée. Pour préparer la base standard et la variante 121y-bis, voir [le banc 139](../139/README.md). Indiquer des dossiers de sortie neufs. Le test du vrai modèle exige aussi llama-server dans le PATH et le fichier GGUF du lanceur. Laisser libres les ports locaux 18770 et 18771. Exécuter les essais de liaison un à un.

```bash
python3 outils/140/build.py
python3 tests/140/activation.py
python3 tests/140/relais.py
bash tests/140/verifier.sh "$BASE_139" "$SORTIE"
python3 tests/140/mixte.py "$SORTIE/jeu" --gguf "$GGUF_3" --temple
python3 tests/140/mixte.py "$SORTIE/jeu" --stop
python3 tests/140/mixte.py "$SORTIE/jeu" --suspendre
python3 tests/137a/liaison.py "$SORTIE/jeu" --ecole --trois --relais139 --relance
python3 tests/140/publication.py "$PUBLIC"
bash tests/140/verifier.sh "$BASE_139" "$SORTIE-public" "$(realpath "$PUBLIC")"
```
