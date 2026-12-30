# 121z • Rex Phase II

Depuis la 121y-bis, utiliser Mise facile puis fermer et rouvrir le projet Godot sans enregistrer les anciens scripts. Le laboratoire peut toujours afficher 121y-bis. En bataille, vérifier le casque avec deux filtres, les marques latérales et les deux pistolets. Le correctif conserve l’identifiant du prototype local validé pour éviter une seconde installation.

Le modèle de base [Captain Rex par asifsaj](https://sketchfab.com/3d-models/captain-rex-fbc652922a3d47628f72fd102d1908f8), sous [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), a été adapté au squelette des clones avec un casque Phase II et des détails en relief. Le pivot du cou suit le torse. Le mouvement des coudes accompagne les deux pistolets. Le défi Droïdekas vérifie aussi l’empreinte du script des pistolets.

Essais sur une copie de la 121y-bis avec un profil temporaire sous Godot 4.7.2 Linux. Après installation et relance, copier tests/121z/Bras.gd et tests/121r/Defi.gd à la racine de la copie puis exécuter les deux commandes.

```sh
godot --headless -s Bras.gd
godot --headless --fixed-fps 60 -s Defi.gd -- Test188Bis
```

Les deux parcours du clone ont passé les tests du cou et des bras, dont 1 920 contrôles des raccords et 20 tirs alternés. Le défi Droïdekas a passé le test de déploiement, de boucliers et de fin de partie. Les performances Android restent à vérifier.
