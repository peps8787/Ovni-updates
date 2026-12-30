# 121x • Combat en équipe

Installer après la 121w via Mise facile, puis relancer le projet.

## Combat
Le ciblage ordinaire est évalué à chaque occasion de tir, y compris hors des vagues. Alina doit être présente, vivante, visible depuis le tir et à portée. Le joueur, Rex et les autres alliés restent des cibles. Les cinq poursuivants de la comparaison V188 restent un sous-groupe distinct. Le réglage « Poursuite spéciale » ne coupe que cette poursuite. Les bilans de ce groupe ne comptent pas tous les tirs. Les PV, les protections, les ordres et les choix du réseau restent inchangés.

Le duel ajoute des pas latéraux, une bulle lors de la riposte de zone et des projections vers un autre soldat disponible. La collision dépend de la physique. Statique et Pause immobilisent toujours le boss.

## Veille facultative
Après association du relais 121h, activer Connexion auto. Dans Relais Termux, toucher Copier veille et coller dans une nouvelle session Termux. Ce petit service Python écoute uniquement sur 127.0.0.1:18772 et vérifie une demande signée avec le code local. Il démarre uniquement les scripts déjà installés alina121h.sh ou chronos70.sh si le service correspondant manque. Aucun code à communiquer.

Garder la session ouverte. Si Android arrête Termux, relancer avec `python3 ~/reveil121x.py`. Pour couper la veille, Ctrl+C dans sa session. Le mode privé et le choix Sans modèle empêchent la reconnexion automatique. Le mode Réflexion reste indépendant.

## Test
Construire avec `python3 -B outils/121x/build.py correctifs/121x-Combat.zip`. Exécuter tests/121x/Combat.gd avec Godot 4.4.1 en mode headless depuis une copie du jeu et un profil temporaire. Le test saute au parvis final, simule un encerclement et isole douze tireurs. Il ne mesure pas les performances sur Android.
