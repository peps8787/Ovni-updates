# Vérifier Iska et le Temple en 150

Utiliser Godot 4.4.1 sous Linux, Python 3, patch, curl, timeout et flock. Prévoir deux copies de banc importées jusqu’à la 149, une par variante de Guardian. Laisser libres les ports de boucle locale 18770 et 18771. Les profils et les clés d’essai sont temporaires. Aucun compte Workers AI requis.

## Avant publication

```bash
export BASE149=/chemin/vers/jeu-149
bash -n docs/alina150.sh
python3 -B tests/150/Relais.py
python3 -B outils/150/build.py
python3 -B tests/150/publication.py
bash tests/150/verifier.sh "$BASE149" /tmp/verification-150
```

Recommencer avec la seconde variante et un autre dossier de sortie neuf. Avec peu de place, ajouter `RESSOURCES_PARTAGEES=1` devant la commande de vérification. Cela partage les ressources immuables par liens symboliques. Garder la base intacte.

- **Refus** vérifie que le lanceur ne modifie aucun fichier quand le parent manque ou qu’un script local a divergé.
- **Installation** utilise le lanceur avec un catalogue de test et le ZIP complet. Contrôler 16 fichiers, 13 sauvegardes, un journal conforme et une deuxième passe sans modification.
- **Iska** vérifie le plan hors ligne, le journal, le refus simulé d’un format, STOP et le ravitaillement. **strategie.py** lance le serveur du relais avec des sorties Workers AI simulées. Il mesure les requêtes et relit les exports. Les tests précédents vérifient archives, pouvoirs, équipe, visée et victoire à pied, en vol puis en survol.
- **Temple** entre dans les deux missions, pilote, vérifie le refus de dépose dans le vide, le renfort de quatre soldats et la réserve. Le test avance directement à l’étape du duel. Il vérifie l’entrée, les déplacements, les dégâts et les deux issues sans navettes de renfort. Le banc 144 vérifie séparément les attaques.
- **liaison.py** lance le vrai relais de test et simule les sorties du modèle local. On vérifie le choix OFF puis ON, la consultation tactique, la prise en compte d’un geste puis le changement d’un ordre sur Iska et sa présence dans le journal. Ce banc ne mesure ni la pertinence ni le temps de calcul d’un vrai modèle.

## Compatibilité des commandes 52e

`BASE149` reste la référence standard. Pour reproduire la variante, utiliser le fichier d’origine du dépôt du jeu ou un Controls.gd 149 déjà en 52e. Le constructeur vérifie les empreintes des deux parcours. Ne travailler que sur des copies de test.

```bash
git -C "$DEPOT_OVNI" show a13d462f88f4584e0fe7698ffcf0382e98140a7d:play/Controls.gd > /tmp/initial150.gd
python3 -B outils/150/compat52e.py /tmp/initial150.gd
python3 -B tests/150/publication.py
python3 -B tests/148a/copie.py "$BASE149" /tmp/base-52e
PYTHONPATH=outils/150 python3 -B -c 'from compat52e import Path, historique, SCRIPT
(Path("/tmp/base-52e") / SCRIPT).write_bytes(historique(Path("/tmp/initial150.gd").read_bytes()))'
RESSOURCES_PARTAGEES=1 bash tests/150/verifier.sh /tmp/base-52e /tmp/controle-52e
```

Le banc reconnaît la 52e, reproduit le refus de la première archive avec son empreinte exacte, garde le ZIP en cache puis présente les deux archives au lanceur. Attendre une installation, 13 sauvegardes et « Jeu à jour ». Un fichier inconnu doit toujours être refusé. `Controles.gd` exerce directement le panneau FPS et le pilotage de la campagne en complément des deux missions 188. `Reprise.gd` lancé avec le dossier des deux ZIP et le seul nom `150-Iska-Navette.zip` sur une copie standard 149 vérifie aussi que l’arrivée du second ZIP laisse la 150 installée intacte.

## Après publication

```bash
python3 -B tests/150/publication.py /tmp/catalogue-150
bash tests/150/verifier.sh "$BASE149" /tmp/relecture-150 /tmp/catalogue-150
```

La commande vérifie l’ordre public des deux ZIP après la 149, leurs liens et leurs empreintes. Elle compare les deux téléchargements aux fichiers du dépôt, puis vérifie la 150 de référence et les différences de la 52e. Rejouer aussi le banc avec la copie 52e et le même catalogue. Employer un dossier de téléchargement neuf. Pour rejouer depuis la 145 sur une copie de banc, appeler le lanceur de test depuis cette copie avec des chemins absolus pour les trois premières variables.

```bash
export PROFILS=/tmp/profils-145
export PROFILE=migration
bash "$REPO/tests/137b/banc/godot-test" --quit-after 2000 \
  -s "$REPO/tests/137b/banc/Installation.gd" -- "$REPO/correctifs" \
  146-Assaut-Iska.zip 147-Iska-Alina.zip 148-Atelier-Iska.zip \
  148a-Export-Iska.zip 149-Iska-Escouade.zip 150-Iska-Navette.zip
```

Attendre six installations puis « Jeu à jour ». Sur téléphone, suivre le [JT](../../docs/JT-correctifs.md). Contrôler encore le rendu, les gestes tactiles, la température, la reprise Android, le temps de chargement à froid du modèle 3B et les formats obtenus auprès du vrai 120B. Ne pas publier de journal privé.
