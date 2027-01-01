# Relais Termux 140a • suite pour Codex

Repars du dernier main de peps8787/Ovni-updates. Lis AGENTS.md et la passation 140. Le joueur veut qu’Alina invente des gestes sur pistes vierges pour Ahsoka avec Qwen 32B puis le 3B local en secours. Il a déjà installé la 140 et Termux. Évite de lui faire recommencer.

Workers AI a répondu deux fois. L’ancien installateur a refusé la forme du geste et annoncé « Jeton non enregistré ». Une tentative ultérieure a ignoré ce contrôle initial. Son résultat est inconnu. Ne déduis ni le format exact du JSON ni une activation réussie de ces messages. Deux jetons ont été exposés. Recommande leur révocation et une nouvelle clé limitée au compte saisie dans Termux. Ne collecte aucun secret, historique, capture de terminal ou contenu du fichier privé.

## Utilisation avec le jeu 140

Le [relais 140a](alina140a.sh) est indépendant du ZIP. Il sait lire un objet, une chaîne JSON, du texte autour d’un objet simple, des tableaux de chiffres et certaines enveloppes de chat. Il conserve le contrôle des 14 courbes, du saut et du rythme. Vérification hors ligne avec `python3 -B tests/140/lecture.py`. Sept formats acceptés, huit refus, transport, annulation, quota UTC, chaleur et secours simulés. Aucun succès distant réel confirmé sur 140a.

Après arrêt du relais précédent, sur Workers Free, coller une seule fois dans Termux.

```bash
cd "$HOME" && curl -fsS https://raw.githubusercontent.com/peps8787/Ovni-updates/555b26830ccd20e3613c84b75328e17b98df5ecc/docs/alina140a.sh -o alina140a.sh.part && echo '3c015fd809b1ae3f4fec870a4eea32e9c42e8110706c120edd8a63795dd51324  alina140a.sh.part' | sha256sum -c - && mv alina140a.sh.part alina140a.sh && bash ~/alina140a.sh
```

Le relais réutilise la configuration privée, l’association et le GGUF disponibles. Si la configuration manque, il propose la saisie locale. Pour remplacer un accès révoqué, utiliser `bash ~/alina140a.sh --cloudflare`. Relance normale avec `bash ~/alina140a.sh`. Le bouton Copier 32B de la 140 installe encore le relais historique.

## Mission suivante

Intègre la commande épinglée ci-dessus dans Copier 32B via un nouveau correctif Mise facile dépendant de 140-cloudflare-22f41cf833de. Conserve la 140 publiée, les sauvegardes, Guardian, STOP, les deux parcours standard et 121y-bis, le secours par essai et le quota UTC. Vérifie les deux installations et la publication. Teste le trajet complet de la réponse jusqu’au carnet. Si la lecture échoue encore, distingue enveloppe, troncature et piste refusée par des motifs anonymes sans afficher le corps. Ne fabrique aucune piste manquante. Distingue réponse du service, geste lisible, validation au banc et impact en combat. Sur Android, seul un essai marqué Qwen 32B dans Gestes confirme la réception dans le jeu.
