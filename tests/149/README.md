# Vérifier Iska 149

Le ZIP `149-Iska-Escouade.zip` exige la 148a `148a-iska-47024c844913`. Le constructeur vérifie trois archives, applique un diff sans décalage de contexte attendu, remplace sept fichiers vérifiés et ajoute deux scripts. SHA-256 du paquet `f8d5221ab31897f396ca9db9475e5a444a33d0e4b64147f6be5b39ef3461e7ed`.

## Reproduction

Utiliser Python 3, GNU patch, flock et Godot 4.4.1 sous Linux. Pour chaque base importée de test en 148a (standard et 121y-bis), choisir un dossier neuf. Les profils sont isolés du jeu de l’utilisateur. Le mode facultatif RESSOURCES_PARTAGEES=1 reprend les ressources immuables par liens symboliques, uniquement pour le banc. Laisser les ports 18770 et 18771 disponibles.

```bash
python3 -B outils/149/build.py
python3 -B tests/149/publication.py
bash tests/149/verifier.sh "$BASE_148A" "$SORTIE_NEUVE"
```

Après publication, télécharger les octets publics une seule fois puis vérifier chaque base.

```bash
python3 -B tests/149/publication.py "$ZIP_PUBLIC"
python3 -B tests/149/catalogue.py "$BASE_148A" "$ZIP_PUBLIC"
bash tests/149/verifier.sh "$BASE_148A" "$AUTRE_SORTIE_NEUVE" "$ZIP_PUBLIC"
```

## Étendue

- Refus.gd teste un prérequis absent et un fichier divergent. Le banc du lanceur vérifie les empreintes des sauvegardes, les nouvelles écritures et le second passage sans réinstallation.
- Le banc de la 148a couvre la sélection, la sauvegarde, la reprise du meilleur projet, les exports et STOP. Le test de référence utilise **Vol • solo** pour reproduire les effectifs de la 148a à la seconde où l’ordre de la première vague est contrôlé. Les réponses du modèle y sont simulées, avec le protocole local signé.
- Section.gd vérifie les deux formats d’écran, les huit volumes, les tirs avec deux doigts, les deux caméras en vol, la descente au-dessus d’un blindé et le départ au sol. Des cibles contrôlées et une recharge de test isolent les quinze commandes de pouvoir. Les impacts des compagnons sont mesurés avant cette étape, en jeu sans injection de cibles. Le bilan de la variante doit survivre au rechargement sans toucher au carnet original.
- Pied.gd pilote une partie intégrale au sol. parcours.py adapte le pilote 146 à la nouvelle variante pour finir en rappel puis en survol. Il attend la fin de la manœuvre de sortie de la navette si le combat se termine tôt. La prise du poste demande quatre secondes et la présence physique d’Alina en cas de survol.
- Les contrôles inspectent les scripts du jeu et les mesures de simulation. Ils ne mesurent ni les performances du téléphone ni ses autorisations de fichiers. Voir la [passation](../../docs/Passation149.md).
