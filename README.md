# Ovni-updates
Fichiers et manifeste de mises à jour du jeu Godot Ovni

## Mise facile

**Retour à Alina 109j** • Lance **Mise facile** une fois, ferme Godot et rouvre le projet sans enregistrer les anciens scripts. Pour consulter les fiches, ouvre **Alina → Mes corrections**. Pour relancer le serveur déjà installé, tape `bash ~/alina109i.sh` dans Termux. [Première association du relais](docs/Alina109i.md).

Les paquets 109L, 109m et 109N sont archivés et exclus de Mise facile. Le retour conserve le lanceur installé, le secours Guardian 109k, les combats et les brouillons. Pour retirer une ligne déjà acceptée, ouvre sa fiche puis touche **Rétablir la ligne d’origine**.

[Secours 109k • Réparer Atelier109.gd et vérifier Guardian](docs/Secours109k.md)

[Alina 109j • Choisir le combat à corriger](docs/Alina109j.md)

[Alina 109i • Enregistrer les brouillons dans Termux pendant la suspension du jeu](docs/Alina109i.md)

[Alina 109h • Analyse dans Termux et en fenêtre flottante](docs/Alina109h.md)

[Secours 109g • Restaurer Recherche109c.gd dans le Menu IA](docs/Secours109g.md)

[Alina 109f • Brouillons, pistolet et fin du hangar](docs/Alina109f.md)

[109 corrigée • Réparer Autonomie107.gd et réarmer Guardian](docs/Guardian109.md)

[Alina 109c • Recherche et rédaction par le modèle local](docs/Alina109c.md)

[Alina 109b • Enregistrer, appliquer et mesurer une correction après le combat](docs/Alina109b.md)

[Débloquer la 107d et la 109 sur le lanceur Play](docs/Compatibilite-107d-109.md)

[Diagnostiquer un correctif en attente • Rapport 52, 52b et 52d](docs/Mise-facile-52.md)

Ajoute chaque nouveau correctif dans correctifs/ sur main avec un nom de fichier simple et un identifiant inédit. Le ZIP public doit contenir manifest.json à la racine avec id et entries. Limite de 32 Mio compressés et 64 Mio décompressés. Les archives publiées restent disponibles. Ne dépose ici aucun projet complet, secret ou fichier privé.

GitHub Actions publie chaque nouvelle archive comme Release. Le gestionnaire Godot vérifie les Releases dès l’activation puis toutes les dix minutes tant qu’il reste ouvert. Le paquet 02 ajoute la garnison de test. Utilise Désactiver et retirer pour le supprimer.
