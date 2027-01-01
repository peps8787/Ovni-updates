# Passation 140d · Lecture de Workers AI et conservation du carnet

## Où reprendre

Lire [les essais et leurs preuves](../tests/140d/README.md), puis [le guide du joueur](JT-correctifs.md#140d--qwen-32b-et-carnet-de-gestes). Vérifier le dernier `main` avant tout nouveau correctif. La [passation 140c](Passation140c.md) décrit le diagnostic Android initial. Ses deux refus restent reproductibles avec [le témoin historique](../tests/140d/diagnostic.py). Conserver le témoin et les versions publiées.

Le [lanceur 140d](alina140d.sh) est épinglé à `6f291b6473875fb41902ccfd369a69b10b8b202c`. Les commandes 32B et 3B vérifient son SHA-256 avant remplacement. Les fichiers d’association, de configuration et de quota existants restent ceux du relais 140. Le mode local volontaire reste `--local`. Ne demander aucun secret ou nouveau diagnostic de la 140c.

## Deux défauts corrigés dans le relais

- `contenu140` accepte les deux champs `response` et `choices` ensemble uniquement si un choix unique contient un message dont le contenu est exactement la même chaîne avant décodage. Une différence, même 8 contre 9, reste un conflit. La branche chat contrôle la fin de génération, les refus, le rôle et les appels d’outil aux différents niveaux. Une réponse lisible compte une seule fois.
- La consigne et `lignes140` donnent à 8 et 9 le sens de maximum pour D à Q. Le contrôle des repères simples ou doublés et des paires brutes précède la conversion. Le titre A, le saut B, le rythme C, les objets JSON natifs, le 3B et les contrôles du jeu gardent leurs propres règles. Le schéma final exige 17 champs.
- Le texte Android est réservé aux tests. Ne jamais le joindre au ZIP ou à la consigne distante. Sa permutation d’origine est inconnue. Dans l’ordre fixe de `PISTES`, le banc 3D accepte une création hors combat. On ne peut en déduire ni la pose exacte sur le téléphone, ni un impact en bataille.
- Conserver la lecture signée, les motifs bornés, la reprise de ticket, STOP, la pause thermique, le quota 3036 par compte jusqu’au prochain jour UTC et le secours local par essai. Après la mise à jour, la nouvelle ligne « Qwen 32B » confirme la réception dans le jeu. Le bandeau de configuration et le modèle du dernier geste appris sont deux indications distinctes.

## Demande complémentaire du joueur

La capture affichait 12 gestes en mémoire. La 140d supprime l’éviction automatique et le refus au chargement au-delà de 12, sans changer les trois essais par série ni les critères de nouveauté. La navigation indique le rang dans le carnet. Les archives héritées restent utilisées pour repérer les variantes. Elles ne contiennent pas toutes les métadonnées des gestes déjà retirés, qui ne sont donc pas recréés.

Le [constructeur](../outils/140d/build.py) assemble les cinq scripts depuis les ZIP vérifiés 138, 140b et 140c. Le [fragment de sauvegarde](../outils/140d/Carnet.gdpart) maintient un unique JSON avec le tableau de gestes, le ticket et les progrès, suivi d’un renommage atomique. Au-delà de 128 gestes, le tableau est découpé en lignes. Les grands fichiers se lisent par blocs bornés à 200 000 octets, avec vérification du nombre et de l’ordre des entrées. Une lecture incomplète garde le carnet verrouillé. Éviter de reformater manuellement les grands fichiers ou de revenir à un ancien lecteur qui refusait plus de 12 gestes.

Les tests de volume portent sur la persistance et la navigation. Les comparaisons de nouveauté et les écritures restent proportionnelles à la taille du carnet. Mesurer leur coût sur Android si de grands carnets ralentissent le jeu. Ne pas réintroduire d’effacement silencieux. Aucun test direct sur l’appareil ni appel au compte Cloudflare du joueur pendant cette livraison.
