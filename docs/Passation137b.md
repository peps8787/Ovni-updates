# Passation 137b · Alina, Ahsoka et Termux

> **Archive de travail** · Pour la 137b diffusée, voir le [guide du joueur](JT-correctifs.md) et les [résultats du 3B](../tests/137b/README.md). Le ZIP candidat ci-dessous est antérieur à la reprise après fermeture de Godot.

**État au transfert** — Le joueur a demandé de remettre les travaux à un autre Codex. La 137b est une version de travail. La dernière version diffusée par Mise facile reste la 137a. Le lanceur Termux 3B est déjà sur `main` au commit `66b082c777912031ca2b5e6f74b19d0ae28795d6`. Le jeu 137b n’a pas été validé sur son téléphone.

## Ce que le joueur attend

Alina doit composer de nouveaux mouvements corporels visibles d’Ahsoka, les lui faire exécuter au Temple et conserver les réussites. Elle doit poursuivre ses essais hors combat lorsque la création de cartes est en pause et indiquer précisément pourquoi elle attend. Le joueur a aussi demandé Qwen 3B. Il veut pouvoir distinguer un geste créé par le modèle, un essai local, une réponse refusée et un mouvement réellement utilisé.

Le joueur a montré une v6 d’origine locale à 112,62 points et 6/6 décisions. Ces mesures concernent les approches et les tactiques. Le bandeau affichait une intention avant la réponse de Qwen. Dans Termux, deux tests signés ont été interrompus avant remise de la réponse. La cause exacte des coupures sur Android reste inconnue. Aucun code privé, fichier d’association ou écran du joueur n’est nécessaire pour reprendre.

## Fichiers à reprendre

- [ZIP candidat](../outils/137b/candidat/137b-Programme-Termux.zip) · identifiant `137b-programme-5f1da05bb377`, dépendance `137a-liaison-c7d5aaf349d3`. SHA-256 `2c7384996178703c647bcab0d1871eb7eaf85acc61026cde15013b0d9e06ac74`. Les onze fichiers du paquet ont été comparés octet par octet aux installations de test.
- [Constructeur et sources](../outils/137b) · `build.py` reconstruit les scripts à partir des paquets publiés et des fragments GDScript. Les deux variantes 137a ont été conservées. Aucun remplacement de Guardian, Atelier109 ou Diagnostic47.
- [Lanceur Qwen 2.5 3B Instruct Q4_K_M](alina137b.sh) · bouton **Copier 3B** dans **Mes compagnons → Ahsoka → Gestes** et **Bibliothèque 3D**. Dans Termux, arrêter le précédent relais avec Ctrl+C avant de coller la commande. Le modèle pèse 2,10 Go. Le script contrôle le fichier et la mémoire disponible si Android expose cette mesure. Pour le relancer, utiliser `bash ~/alina137b.sh`. Le [1,5B](alina130i.sh) reste disponible avec `bash ~/alina130i.sh`. Les deux utilisent les mêmes ports locaux et la même association, un seul modèle à la fois. Les poids GGUF restent hors du dépôt.
- [Tests et résultats](../tests/137b) · le [pilote Python](../tests/137a/liaison.py) accepte maintenant `--ecole`, `--trois` et `--stop`. Les fichiers de `banc/` reproduisent l’environnement temporaire Linux et ses chemins, à adapter sur un autre poste.
- [Comparaison vidéo de 6,4 s](137b/Ahsoka-137b.mp4) · rendu Godot au ralenti, à gauche la frappe de base, à droite une séquence issue d’une première série 1,5B. Le [script et les poses du rendu](../tests/137b/rendu) utilisent le GLB du projet et deux caméras identiques. La comparaison illustre l’effet des poses. Elle ne mesure pas l’efficacité en bataille.
- [Prototype de déplacements](../outils/137b/candidat/prototype-deplacements.zip) · première piste, archivée à part. Elle traitait les alliés dans la ligne de frappe. Le joueur a précisé qu’il voulait des gestes corporels. Cette archive de sources ne s’installe pas et ne fait pas partie du candidat.

## Fonctionnement et limites

1. L’école contrôle le profil via `/v1/models` sur 18770. Le relais local 18771 reçoit une demande signée `creer117`, puis des lectures `lire`. Le jeu vérifie la signature et l’identité de la série. La réception d’un ticket ne prouve pas qu’un geste a été produit.
2. La série d’Ahsoka demande trois propositions. Le modèle écrit trois poses par geste, chacune avec deux hauteurs de bras, deux ouvertures de sabres, un pivot et une flexion. Le moteur interpole ces valeurs et guide le bras actif au contact. Il s’agit d’une bibliothèque de variantes d’attaque à deux sabres. Aucun entraînement des poids ni création libre de nouveaux types d’actions comme un saut ou une roulade. Le rappel, l’aide et les protections du combat restent gérés par le jeu.
3. Le banc 3D contrôle les deux mains sur trois hauteurs. Il refuse les données invalides, les doublons et les trajectoires dont l’écart moyen de pointe est inférieur à 16 cm. Les 12 gestes les plus récents, les départs et les impacts mesurés sont dans `user://compagnons134.json`. Le combat alterne les gestes appris. La réussite sur le banc ne garantit pas une amélioration au Temple.
4. Le ticket en cours vit en mémoire dans le service du jeu. L’aller-retour entre applications a été simulé avec le processus Godot vivant. Si Android tue le processus, la reprise de ce ticket reste à traiter. Suspendre auto et STOP doivent annuler la série. La pause de création des cartes n’empêche pas l’école.
5. Le lanceur 3B et le contrôle de profil sont présents. L’essai réel de génération avec le 3B reste à faire. Le test STOP utilise un serveur de modèle simulé, avec le code du relais 137b. Il ne valide ni le chargement du GGUF 3B ni les ressources disponibles sur Android.

## Vérifications faites sur Linux

| Cas | Résultat et preuve |
| --- | --- |
| 137a avec base 121y-bis, Godot 4.4.1 | [Installation, second passage, menu, sauvegarde et régressions](../tests/137b/resultats/essaiyb-b.log) |
| 137a standard, Godot 4.7.2 | [Même série de tests](../tests/137b/resultats/essaistd-b.log) |
| Relais 130i et vrai Qwen 1,5B, cartes en pause | [Série confirmée, veille simulée, retour, trois gestes retenus et rechargés en v9 sur cette exécution](../tests/137b/resultats/gestes3.log). Les sorties varient entre exécutions. |
| Combat isolé avec la méthode du jeu et une cible de test | [Une touche et un écart de pointe de 26 cm](../tests/137b/resultats/essaiyb-b-Combat.log) |
| Relais 137b et modèle 3B simulé | [STOP reçu et annulation du ticket vérifiée](../tests/137b/resultats/stop3.log) |

Le réseau de téléchargement des mises à jour était simulé par le lanceur de test. Les ZIP, le chargement des scripts et les contrôles d’intégrité étaient réels. Le fichier du lanceur 3B téléchargé depuis GitHub a été comparé au fichier du dépôt.

## Reprise conseillée

Sur une copie du jeu 137a importée par Godot, installer le ZIP candidat avec le banc d’installation, puis relancer le projet. Ne pas utiliser une sauvegarde de joueur pour les essais. Les ports 18770 et 18771 doivent être libres. Prévoir Godot et llama-server dans le PATH. Depuis la racine du dépôt, avec `PROJET` pointant vers la copie mise à jour et les deux variables GGUF vers les fichiers officiels vérifiés, le pilote crée un profil temporaire isolé.

```bash
python3 tests/137a/liaison.py "$PROJET" --ecole --gguf "$GGUF_15"
python3 tests/137a/liaison.py "$PROJET" --ecole --trois --stop
python3 tests/137a/liaison.py "$PROJET" --ecole --trois --gguf "$GGUF_3"
```

Vérifier en priorité la troisième commande, les reprises Android pendant une génération, la perte éventuelle du processus et les mouvements en bataille réelle. Distinguer une proposition rejetée pour manque de nouveauté d’un défaut réseau. Le test de liaison attend au moins un geste accepté et peut donc échouer même avec trois réponses valides. Sur le téléphone, vérifier que le titre du geste indique le modèle détecté, que sa trajectoire change et que le compteur d’utilisation augmente au Temple.

**Publication** — Le ZIP transféré est volontairement placé dans `outils/137b/candidat/`. La commande `python3 outils/137b/build.py` produit le ZIP dans `correctifs/`. Un push sur `main` touchant un ZIP de ce dernier répertoire déclenche la diffusion automatique. Pour poursuivre les essais sans publier, laisser ce ZIP généré hors du commit.
