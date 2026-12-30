# 121r • Droïdekas et deux pistolets pour Rex

Mise facile installe un seul correctif depuis la 121p. Il inclut le seuil du Temple de la 121q et accepte aussi les projets déjà passés en 121q. Fermer puis rouvrir le projet sans enregistrer les anciens scripts. Le laboratoire peut garder son numéro de version.

Dans CHRONOS → Nouveautés → Droïdekas, placer deux droïdekas et trois B1 en terrain libre. Les boucliers sont indépendants. Après rupture, la coque reste exposée six secondes. Le joueur peut tirer sur les boucliers. Le bilan conserve les impacts, la première cible et les changements rapides entre assaut et repli. La partie vise Alina et peut être arrêtée.

L’armure de Rex suit les mouvements du clone. Ses deux pistolets alternent. Les crédits et les adaptations des modèles figurent dans LIRE.txt dans le ZIP.

## Vérification

Sur copies isolées de la 121p et de la 121q, avec un profil temporaire, exécuter après installation les deux scripts de tests/121r copiés à la racine du projet. Les essais modifient la partie de test et simulent des dégâts.

- godot --headless -s Bras.gd
- godot --headless --fixed-fps 60 -s Defi.gd -- Test188Bis

Godot 4.7.2 sur Linux a validé les deux chemins, les raccords des bras sur les deux versions de Clone et 20 tirs alternés, le déploiement, les tirs, la rupture et la recharge, la fin du défi et la relecture du bilan. Les essais ne mesurent ni les performances Android ni les progrès en combat réel.
