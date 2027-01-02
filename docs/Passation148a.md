# Iska 148a · Export JSON

La demande porte sur l’export du travail d’Alina depuis la plage d’Iska. La 148a part de la 148 au commit 214db2a. Elle remplace deux scripts, la plage et le titre du menu CHRONOS. Le [constructeur](../outils/148a/build.py) relit la 148 publiée et lui ajoute le [code d’export](../outils/148a/export.txt). Aucun changement du relais, de l’association Termux, du budget ou de la simulation. Conserver les protections et les deux variantes de Guardian.

## Utilisation

Le bouton **Export JSON** est à droite de **Copier 120B**. Il s’active hors création quand un projet validé est disponible. **STOP** garde la dernière sélection validée. **Meilleur plan** permet d’exporter le projet correspondant à la meilleure partie. Le bouton écrit uniquement le projet sélectionné pour Test 3D.

Les fichiers portent un horodatage UTC et un suffixe en cas de collision. Ordre des dossiers essayés sur le téléphone, Téléchargements puis projet puis données internes du jeu. Si le premier échoue, une boîte affiche le chemin obtenu ou l’échec et propose de copier le texte si le système le permet. L’export ne sollicite aucun moteur et ne modifie pas le carnet.

## Format OVNI-Iska-1

- `plan` reprend les données validées et corrigées pour le jeu. Les projets 147 conservent leurs trois champs. Les projets 148 incluent aussi l’intention, les abris, les groupes et les règles. `legende` documente les unités, les indices et les colonnes. `effectifs_adverses` donne les trois effectifs réels.
- `banc_3d` correspond au candidat retenu à l’issue de 90 secondes simulées. À partir de la 148a, le jeu mémorise le projet et ses chiffres dans `banc148a` au moment de la sélection. Les mesures du dernier essai peuvent concerner un autre candidat.
- `test_3d` contient le bilan d’une partie terminée sur le même projet. Les valeurs de `banc_record148a` et `bilan_record148a` accompagnent le meilleur plan si le joueur en essaie un autre. Le bilan de la dernière partie correspondante est prioritaire.
- Les données absentes ou étrangères au projet donnent `null`. Ne pas reconstituer les anciens bancs. L’export omet les paramètres de connexion, les tickets, le reste de la sauvegarde, les brouillons et les ressources graphiques. Il n’ajoute pas de fonction d’import.

Voir les [contrôles](../tests/148a/README.md) et la [passation de la création](Passation148.md).
