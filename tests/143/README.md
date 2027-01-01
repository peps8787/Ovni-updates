# 143 · Durée libre des mouvements

[Mode d’emploi sur téléphone](../../docs/JT-correctifs.md) · [Code du relais](../../docs/alina143.sh) · [Générateur du paquet](../../outils/143/build.py)

Base 142 du commit `05d04c2`. Le correctif `143-duree-4d7344d21d82` exige `142-alina-0f83202e4582`. Son SHA-256 est `47e73549ce131574d08e1cbbfa26ef7eada74fe1fe24cfe89660154e4c7b812b`. La commande de copie vérifie le lanceur du commit `e8b06dc`.

## Fonctionnement

- La demande de pistes vierges signale la prise en charge de la durée. Pour ces gestes, le relais demande au 120B ou au 32B une ligne R contenant le nombre de secondes. Le 3B reçoit le champ numérique `duree` par son schéma local. Les 17 lignes d’origine restent lisibles. Un ancien relais ne demande pas la nouvelle consigne. Les cartes conservent leur protocole, le quota partagé et le secours à la demande.
- La durée est un nombre fini strictement positif. Les mouvements enregistrés sans ce champ conservent leur horloge. Les quatorze courbes et le rythme s’étendent à la durée voulue en préservant les transitions et la vitesse maximale des articulations. La longueur de l’animation est libre, le nombre de clés par piste reste de deux à six. Changer la durée seule ne crée pas un nouveau geste.
- Le contrôle 3D d’un mouvement long échantillonne chaque intervalle, les transitions et le saut. Son coût ne croît pas avec le nombre de secondes. Le jeu garde ses propres tests d’impact et d’obstacle. La perte de cible interrompt le geste et libère la recharge résiduelle. Les gestes de repos restent interruptibles.
- Les contrôles n’autorisent aucun script fourni par le modèle. Aucun changement de compte, de facturation ou de validation manuelle.

## Résultats et reprise

[Parcours standard](resultats/std.log) · [Protection 121y-bis](resultats/bis.log) · [Protocole des trois moteurs](resultats/relais.log)

Godot 4.4.1 sous Linux, profils temporaires. Installation sur deux copies 142, huit fichiers sauvegardés, refus sur base divergente, relance « Jeu à jour », Guardian, STOP, migration de 768 gestes de test, deux immersions 3D et contrôles de l’interface. Les ressources importées immuables sont partagées entre les copies de test. L’essai [Duree.gd](Duree.gd) a été exécuté séparément sur les deux installations puis inclus dans le script de vérification.

Les sorties des modèles sont simulées, avec la vraie liaison et les contrôles du jeu. Après rechargement, les acteurs du banc ont exécuté un geste de repos de 12,75 s et une attaque de 8,5 s avec un unique impact à 7,71 s. Une trajectoire sans durée explicite de 8,35 s franchit désormais le contrôle. Le cas de 1 234 567,89 s vérifie l’horloge et l’échantillonnage, sans lecture en temps réel sur toute cette période. Restent à vérifier sur téléphone la réponse des moteurs réels, la fluidité et la reprise Android. Ne jamais collecter de jeton ou de code du joueur.

Pour reproduire, utiliser deux dossiers de sortie neufs et une base 142 déjà importée, avec Python 3 et Godot 4.4.1 dans le PATH. Relancer le banc sur l’autre variante avec une nouvelle sortie.

```bash
python3 -B outils/143/build.py
python3 -B tests/143/duree.py
python3 -B tests/143/cascade.py
python3 -B tests/143/publication.py "$PUBLIC"
bash tests/143/verifier.sh "$BASE_142" "$SORTIE" "$(realpath "$PUBLIC")"
```

## Publication contrôlée

Le [ZIP de Mise facile](https://github.com/peps8787/Ovni-updates/releases/tag/maj-47e73549ce131574) a été téléchargé et comparé octet par octet. La commande copiée vérifie le relais public et refuse le fichier altéré du test. Sur deux nouvelles copies 142, l’installation publique, la relance et les essais de durée ont réussi. L’aperçu à demi-vitesse montre encore la pose après 16 secondes de lecture pour un geste de 15,25 secondes, puis revient au repos après 30,5 secondes. La liaison avec le relais 142 reste compatible avec les mouvements sans durée explicite.

[Journal de publication](resultats/publication.log) · [Test de l’aperçu](Ecran.gd)
