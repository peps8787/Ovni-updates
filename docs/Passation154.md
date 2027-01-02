# Iska 154 · Du débarquement à la ville

Le terrain de la 153 garde ses 450 × 448 m. Le nord correspond à −Z. Sur la plage et les plans locaux, le ressac est derrière les troupes vers Z = 29, la forêt commence vers −39 et le poste se trouve devant la porte à −101. Les ordres et les objectifs des opérations générées restent propres à chaque carte. La façade de ville est un décor. Les rues au-delà de la porte restent à construire.

## Pour les prochaines textures

- Conserver les sept lots de la 153 et les UV de l’atlas. Le générateur outils/154/foret.py produit foret154.dat. Les calathéas, herbes et broméliacées sont dans Flore.gdpart. Les nervures utilisent la couleur des sommets.
- Les matériaux de sable, d’eau et de façade se trouvent dans les fonctions rivage et pierre du générateur build.py. La porte et ses tours utilisent le lot 2 au-delà de −99. Travailler le calcaire, les joints, les soubassements et les toits. Les silhouettes de fond sont provisoires.
- Tester le passage central à hauteur des soldats et garder les deux bords dégagés pour les formations. Mesurer le coût sur téléphone avant tout ajout de feuillage.

## Relais

Mise facile requiert la version 153. Après installation et redémarrage, utiliser Copier Groq dans Iska. Arrêter le précédent relais avec Ctrl+C dans Termux puis coller la commande. La première saisie est masquée. Après succès la clé reste dans le dossier privé de Termux. Pour supprimer la copie locale utiliser bash ~/alina154.sh --oublier. Le bouton Création IA utilise GPT-OSS 120B. Conserver un compte gratuit sans facturation. Les limites de Groq s’appliquent.

## Vérification

Depuis la racine, lancer python3 outils/154/build.py puis python3 tests/154/installation.py /chemin/vers/godot et python3 tests/154/demarrage.py. Pour les missions, reprendre le banc de tests/153/README.md avec les fichiers 154 installés et tests/154/Mission.gd. Le test vérifie les axes, la taille du sol, les trois départs, les douze premiers pas et le parcours central à pied. Il ne valide ni une victoire complète ni le débit sur Android.
