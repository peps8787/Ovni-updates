# Atelier d’Iska 148

La 148 part de la 147 publiée sur main à b1dbbf0. Son [constructeur](../outils/148/build.py) relit la 147 et l’observateur de la 145. Il produit sept remplacements contrôlés par empreintes. Le [relais](alina148.sh) est épinglé au commit 708b84ccf4a7b619b42915dad123c862306a786f, SHA-256 `38c1cf06817b34774e8a50693d4ab37addcfbbdd18225cec63d4d24dc50af231`. Conserver les anciens paquets et scripts.

## Création et budget

L’utilisateur souhaite qu’Alina travaille sur la plage et corrige son projet sans attendre dix minutes. L’action signée `atelier148` remplace `iska147` dans le jeu. Le joueur choisit un, deux ou trois appels par séance, deux par défaut. Chaque essai a son propre ticket. Les lectures, reprises du même ticket et simulations locales n’ajoutent aucun appel. Une nouvelle séance peut commencer immédiatement. L’ancienne action conserve son budget pour les clients 147.

Le 120B reçoit un relevé des collisions fixes, le projet en cours et, si disponibles, les nombres du dernier Test 3D et du dernier banc. Les identifiants locaux, noms de plans, légendes, scènes et sauvegardes restent sur l’appareil. Le modèle renvoie au plus 2 048 jetons. Un format refusé peut être corrigé dans le budget restant. STOP, quota commun 3036, surchauffe ou indisponibilité du 120B interrompent la séance. Un appel déjà expédié peut être facturé en neurones. Les gestes et les cartes libres conservent leurs secours 32B et 3B à la demande. Iska réutilise le dernier projet jouable hors ligne.

## Ce que le modèle modifie

Chaque réponse propose des ordres par camp et par vague, un horaire de renfort, les effectifs des vagues, de deux à douze abris et de une à dix règles. Les valeurs sont contrôlées dans le relais puis dans [l’atelier Godot](../outils/148/atelier.txt). La légende est du texte simple. Aucun programme arbitraire du modèle ne s’exécute.

- Le [terrain](../outils/148/terrain.txt) superpose les abris à la scène de base. Si nécessaire, un centre est déplacé d’au plus cinq mètres pour éviter les obstacles, les renforts et le passage central. Les volumes entrent dans le même Front146 pour la marche, les lignes de tir et la descente. La mission originale enlève le calque.
- Les [règles](../outils/148/ordres.txt) sont évaluées à 10 Hz dans les deux modes de simulation. Une condition sur le temps de vague, les pertes du camp ou les adversaires présents change l’axe, l’avance, la cadence ou l’écartement. La dernière règle applicable à une propriété a priorité. Les ordres de départ sont conservés.
- Le banc indépendant avance de 900 pas sans le joueur. Les troupes et tirs visibles pendant le banc proviennent de ces calculs. La vue Plan suit les positions. Il faut trois vagues, les 46 débarquements, des échanges de tirs, une perte adverse au moins et des survivants alliés. Le résultat ne garantit aucune victoire.
- Le retour numérique fournit le statut, les deux compteurs de pertes, les tirs des troupes, le nombre de règles déclenchées et les abris déplacés. Pour départager les projets valides d’une séance, le score favorise un combat disputé autour de 140 adversaires éliminés en 90 secondes, moins de pertes alliées, plus de règles utilisées et moins de corrections géométriques. Ce réglage est une heuristique de jeu.
- La sauvegarde `user://iska147.cfg` reste compatible avec les plans à trois champs. Chaque meilleur candidat de la séance est enregistré immédiatement. Test 3D arrête une éventuelle recherche et lance le projet validé. Meilleur plan retrouve la meilleure partie terminée, classée d’abord par victoire. Les futures consignes utilisent les mesures sans réentraîner le modèle.

Lire les [contrôles et limites](../tests/148/README.md) et la [procédure téléphone](JT-correctifs.md).

## Publication

Le [workflow 53220491831](https://github.com/peps8787/Ovni-updates/actions/runs/53220491831) a publié le [correctif 148](https://github.com/peps8787/Ovni-updates/releases/tag/maj-74c68e8f28b28c85) du commit 984b793 sur Mise facile. ZIP de 27 849 octets, SHA-256 `74c68e8f28b28c85271e00ff05423fadf80604e39631a1be928129d017383179`. L’installation depuis la 147 sur les deux variantes et l’enchaînement depuis la 142 standard ont abouti. Voir les [résultats du banc](../tests/148/resultats/).

Les anciens écrans du téléphone confirment l’accès au 120B pour les gestes. Ils ne constituent pas une mesure de la 148. Les réponses aux essais de création d’Iska sur Linux ont été simulées. Vérifier la première séance réelle sur Android avec le nouveau relais. Ne demander aucun jeton ni code d’association.
