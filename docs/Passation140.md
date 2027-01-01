> **Mise à jour** · La suite de cette note décrit la situation de départ en 139. Pour la 140, voir le [mode d’emploi](JT-correctifs.md) et les [tests](../tests/140/README.md).

# Passation 140 · Alina, Qwen 32B distant et secours 3B

**Dernière version publiée et contrôlée au moment de la passation — 139.** La 140 reste à programmer, tester et publier. Cette note regroupe les travaux livrés, les recherches et le plan de reprise. Aucun lanceur 140, correctif 140 ou essai Cloudflare réel n’a été produit à ce stade.

## Mission du joueur

Repartir du dernier `main` de `peps8787/Ovni-updates`. Alina doit inventer seule les mouvements d’Ahsoka à partir de pistes vierges, en privilégiant le Qwen 32B de Cloudflare Workers AI sur l’offre gratuite. Quand le quota est épuisé, poursuivre automatiquement sur le Qwen 3B local, même en pleine série. Revenir au 32B dès le renouvellement du quota. Publier la 140 via **Mise facile** après vérification.

**Premier test à écrire** — Le premier essai est créé par le 32B. Au deuxième, Cloudflare renvoie le code 3036. Le 3B termine le deuxième et crée le troisième. Le carnet doit indiquer les vraies origines des propositions, dans l’ordre 32B, 3B, 3B. Fermer puis relancer Godot après le premier résultat. Vérifier un seul ticket, trois essais au total, aucune proposition perdue ou comptée deux fois et aucun nouvel appel distant avant le prochain jour UTC.

## Travaux livrés sur la 139

| Étape | Travail et preuves |
| --- | --- |
| [73187db](https://github.com/peps8787/Ovni-updates/commit/73187db) | Isolation des trois demandes de mouvement dans le [relais Termux](alina139.sh). Un message par création, sans exemple de pose ni réponse précédente. |
| [c7504b0](https://github.com/peps8787/Ovni-updates/commit/c7504b0) | Correction après interruption à 1/3 sur réponse tronquée. Le protocole reçoit 230 jetons et le relais accorde 320 en sortie pour les pistes libres. Une réponse illisible garde son emplacement et le calcul suivant continue. |
| [f86ecef](https://github.com/peps8787/Ovni-updates/commit/f86ecef) | [Constructeur](../outils/139/build.py), [consigne et schéma](../outils/139/Demande.gdpart), [filtre de nouveauté](../outils/139/Invention.gd), [ZIP du jeu](../correctifs/139-Inventions-3B.zip) et [publication Mise facile](https://github.com/peps8787/Ovni-updates/releases/tag/maj-8b92519e32995d3b). |
| [3188360](https://github.com/peps8787/Ovni-updates/commit/3188360) | Vérification du téléchargement public et de la réinstallation. [Tous les essais, commandes et limites](../tests/139/README.md), [journaux complets](../tests/139/resultats/) et [mode d’emploi sur téléphone](JT-correctifs.md). |

Le ZIP 139 porte l’identifiant `139-invention-681e94117e59`. Son SHA-256 est `8b92519e32995d3bde32c9b68af6ebccdc1c219d98208398efeeaf388315da3e`. Il contient huit scripts dont sept remplacés avec sauvegarde. Conserver cette archive et les anciens lanceurs intacts.

### Fonctionnement à préserver

- Le 3B écrit le nom, les 14 courbes articulaires indépendantes, le saut et le rythme. L’ordre de rédaction varie. Le jeu ne fournit aucune trajectoire de départ. Le modèle 3D existe déjà dans la 135. Les poids du modèle de langage restent inchangés.
- Le contrôle exige quatre courbes mobiles distinctes sur au moins deux zones et refuse la même courbe mobile sur six pistes. Il compare neuf échantillons par piste après centrage et normalisation, y compris en miroir et à rebours. Trois trajectoires au minimum doivent diverger sur deux zones. Mémoire de 12 gestes et jusqu’à 48 créations libres archivées. Ce filtre réduit les variantes sans garantir une originalité absolue.
- Le banc 3D contrôle le mouvement sur le squelette. Les gestes qui touchent la cible peuvent servir en combat. Les autres sont rejoués au repos. Conserver Guardian, STOP, suspension, déconnexion volontaire, sauvegardes, seuil thermique et reprise des tickets signés.
- La 139 fonctionne hors combat avec Auto actif, Termux ouvert et la vue des cartes fermée. Les cartes peuvent rester en pause. Le bouton « Créer avec Qwen » reste facultatif.

### Résultats effectivement obtenus sous Linux

- [Vrai Qwen 2.5 3B Instruct Q4_K_M](../tests/139/resultats/qwen3b.log) avec Godot 4.7.2. Après fermeture forcée à 1/3, reprise de la même série. BustleBlast conservé au repos, VortexSwipe et GlimpseThroughTwist en attaque. Relecture des trois gestes après sauvegarde. Un départ et un impact du troisième sur une cible de test dans chacun des deux modes TEST 188 et TEST V188 bis.
- [Relais et modèles simulés](../tests/139/resultats/relais.log) et [isolation des contextes](../tests/139/resultats/contextes.log). STOP et suspension annulent le ticket. Le troisième essai survit à la troncature du deuxième. Le relais 137b garde son premier essai indépendant, les deux suivants avec historique sont écartés. Le 1,5B sur 130i conserve ses variantes.
- [Installation publique 4.4.1](../tests/139/resultats/publication.log), [variante protégée 121y-bis](../tests/139/resultats/compat441.log) et [parcours 4.7.2](../tests/139/resultats/parcours47.log). Le ZIP et le lanceur publics correspondaient aux fichiers testés. Aucun essai Android réel. La fluidité, la chauffe et le maintien de Termux en arrière-plan restent à mesurer.

## Recherches effectuées pour la 140

Le choix distant évite de charger les poids du 32B sur le téléphone. À quatre bits, les seuls poids de 32 milliards de paramètres représentent déjà environ 16 Go avant les surcoûts du moteur, du contexte et du jeu. La mémoire virtuelle ne garantit pas les performances de la RAM physique. Garder le 3B prêt localement pour le secours.

- [Modèle Cloudflare](https://developers.cloudflare.com/workers-ai/models/qwen2.5-coder-32b-instruct/) vérifié dans le catalogue — `@cf/qwen/qwen2.5-coder-32b-instruct`. [Accès REST](https://developers.cloudflare.com/workers-ai/get-started/rest-api/) par POST HTTPS sur `https://api.cloudflare.com/client/v4/accounts/{ACCOUNT_ID}/ai/run/@cf/qwen/qwen2.5-coder-32b-instruct`. Authentification Bearer via jeton Workers AI limité au compte concerné.
- [Tarification consultée](https://developers.cloudflare.com/workers-ai/platform/pricing/) — 10 000 neurones par jour pour le compte, renouvelés à 00 h 00 UTC. Pour ce modèle, 60 000 neurones par million de jetons d’entrée et 90 909 par million en sortie. Le nombre d’essais dépend des longueurs et des autres usages du compte. Prévoir **Workers Free**. Le forfait Workers Paid peut facturer les dépassements. Ne déclencher aucun abonnement et revérifier ces conditions avant livraison.
- [Erreurs officielles](https://developers.cloudflare.com/workers-ai/platform/errors/) — HTTP 429 avec code **3036** indique le quota journalier épuisé. Le code **3040** sous le même statut indique une saturation temporaire. Distinguer ces cas. Un 429 seul ne prouve pas l’épuisement journalier.
- [Mode JSON](https://developers.cloudflare.com/workers-ai/features/json-mode/) — la prise en charge stricte du schéma par ce modèle reste à confirmer. Décrire précisément les champs dans la consigne, sans exemples de mouvements. Vérifier la réponse localement. La documentation a été consultée sans requête authentifiée de génération.

## Plan technique proposé pour la reprise

1. **Relais** — Partir de [docs/alina139.sh](alina139.sh) pour créer `docs/alina140.sh`. Réutiliser le GGUF vérifié, le serveur local sur 127.0.0.1:18770, le relais signé sur 18771 et l’association existante. Ajouter une configuration volontaire dans Termux, une option locale et une commande pour oublier le jeton. Saisie masquée, dossier privé 0700, fichier 0600, écriture atomique. Aucune clé dans Godot, Git, les arguments du processus, les journaux ou les tickets. Ne jamais demander au joueur de coller son jeton dans le chat.
2. **Périmètre** — Dans `auto134/ProgrammeTermux.gd`, réserver un indicateur tel que `cloudflare140` aux mouvements libres d’Ahsoka avec secours 3B. Dans `commencer` du relais, vérifier cet indicateur, `pistes_vierges`, le schéma et l’activation locale. Garder les analyses de combat et les autres compagnons en local. Construire une consigne distante dédiée, sans transmettre sauvegardes, code, identifiants de liaison, texte arbitraire ou anciennes poses.
3. **Calcul** — Dans `experiences`, choisir le moteur à chaque tour des trois essais. Envoyer un seul message neuf, `stream=false`, une limite de sortie adaptée et une température variable ou celle du relais. Borner délais et taille, vérifier TLS, interdire les redirections et permettre à STOP d’annuler l’appel en cours. Lire `success`, `errors` et `result.response`. Valider le titre, le saut, le rythme et les quatorze pistes selon le schéma 139. Le banc local reste décisionnaire pour la nouveauté et la sécurité.
4. **Bascule** — Si 3036, mémoriser le jour UTC du blocage par compte, y compris après relance du relais. Rejouer aussitôt la même position sur le 3B, conserver les résultats précédents et réessayer le 32B au premier essai du jour suivant. Sur 3040, panne, délai, réponse invalide ou accès refusé, privilégier le 3B avec une temporisation adaptée et un motif lisible. Sans configuration, rester local. Après STOP ou surchauffe, ne lancer aucun calcul de secours.
5. **Attribution** — Enregistrer dans chaque ticket signé un tableau `origines` aligné avec `essais` et un motif de bascule borné. À la relecture, valider taille et valeurs avant de transmettre le vrai moteur à `e.proposition`. Dans `Ecole.gd`, accepter « Qwen 32B » uniquement pour les gestes libres, lors de la création et du rechargement. Conserver le profil local 3B pour la reprise et la compatibilité des anciens relais. Garder les contrôles de `PartitionLibre.gd`, `Invention.gd` et `BancLibre.gd`.
6. **Interface** — Dans `Labo.gd` et `Modeles.gd`, conserver « Copier 3B », ajouter « Copier 32B » et expliquer la configuration unique dans Termux. Afficher l’origine de chaque geste, le motif du secours et l’heure de reprise UTC si le quota est épuisé. Vérifier la lisibilité sur écran étroit.
7. **Construction** — Extraire les sources du ZIP 139 sous `payloads/<chemin>.bin` en contrôlant le manifeste et les empreintes. Adapter [le constructeur](../outils/139/build.py) sous `outils/140/`. Mettre à jour les deux titres de `atelier128/Extension.gd`. Ne toucher ni à `Depart.gd`, ni à `Diagnostic47.gd`, ni à `Atelier109.gd`. Utiliser un identifiant neuf, le prérequis 139 ci-dessus si toujours applicable et des entrées avec sauvegarde pour les scripts remplacés.

## Vérifications et publication restantes

- Repartir de `git fetch origin main` puis vérifier les changements intervenus depuis cette note. Lire [AGENTS.md](../AGENTS.md). Les [commandes reproductibles de la 139](../tests/139/README.md#reproduire-sur-des-copies) permettent de reconstituer les bases du banc sur des copies jetables.
- Adapter [le banc d’installation](../tests/139/verifier.sh), [le pilote de liaison](../tests/137a/liaison.py), [la reprise](../tests/137b/Liaison.gd) et [les contrôles de nouveauté](../tests/139/Original.gd). Tester 32B seul, série mixte, quota persistant, minuit UTC, 3040, réseau coupé, jeton absent ou invalide, JSON tronqué, ancien relais, STOP, suspension et surchauffe. Simuler Cloudflare dans le banc uniquement. Vérifier le secours avec un vrai GGUF 3B et distinguer clairement simulation, appel réel et test Android.
- Vérifier le menu encore chargé pendant Mise facile puis le redémarrage, « Jeu à jour », les sauvegardes, le journal, les secours et Guardian sur les deux parcours standard et 121y-bis. Tester la relecture et les deux scènes du Temple.
- Publier le lanceur dans un premier commit, contrôler son téléchargement à l’URL épinglée au SHA complet et son SHA-256 dans la commande copiée. Après les tests, pousser `correctifs/140-Cloudflare-32B.zip` sur `main`. Le [workflow](../.github/workflows/publier.yml) publie les ZIP. Adapter [publication.py](../tests/139/publication.py) pour vérifier le catalogue, le tag, l’ordre après la 139, les empreintes et le contenu du ZIP public. Le réinstaller sur une copie de la 139 et déposer les résultats dans `tests/140/` avant d’annoncer la livraison.
