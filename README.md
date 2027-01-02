# Ovni-updates
Fichiers et manifeste de mises à jour du jeu Godot Ovni

## Mise facile

**[153 · Bataille d’Iska, plage de Nacre](docs/JK-Iska-153.md)** · Vérifie les mises à jour, attends la fin de l’installation et rouvre Godot. Le relais Alina reste en 152b. [Passation](docs/Passation153.md) · [Contrôles](tests/153/README.md)

**[141 · Cartes 3D de zéro](docs/JT-correctifs.md#141--cartes-3d-de-zéro)** · Depuis la 140d, installe la mise à jour et rouvre Godot. Dans **test map à Lina → Copier 32B**, copie la commande du nouveau relais. Après le calcul en cours, fais **Ctrl+C** dans Termux puis colle la commande. Garde la galerie ouverte hors combat. **Test libre 3D** ouvre la nouvelle carte. [Vérifications](tests/141/README.md).

### Versions précédentes

**[140d · Qwen 32B et carnet de gestes](docs/JT-correctifs.md#140d--qwen-32b-et-carnet-de-gestes)** · Depuis la 140c, lance **Mise facile → Vérifier maintenant**, ferme et rouvre Godot. Dans **Gestes → Copier 32B**, copie la commande. Après la série en cours, arrête l’ancien relais dans Termux avec **Ctrl+C** puis colle la commande une fois. Vérifie **Alina 140d** et la nouvelle ligne **Qwen 32B** dans le bilan. Les gestes appris restent consultables après le douzième. [Essais et limites](tests/140d/README.md).

**[140c · Réponses chat du 32B](docs/JT-correctifs.md#140c--réponses-chat-du-32b)** · Depuis la 140b, lance **Mise facile → Vérifier maintenant** et rouvre le projet. Dans **Gestes → Copier 32B**, copie la commande. Après la série en cours, arrête l’ancien relais dans Termux avec **Ctrl+C** et colle la commande une fois. Vérifie **Alina 140c**, puis **Qwen 32B** dans le bilan du nouvel essai. [Essais et limites](tests/140c/README.md).

**[140b · Suivi du 32B et défis tactiques](docs/JT-correctifs.md#140b--relais-et-progression)** · Depuis la 140a, lance **Mise facile → Vérifier maintenant**, ferme et rouvre le projet. Dans **Gestes → Copier 32B**, copie la nouvelle commande. Une fois la série finie, arrête l’ancien relais dans Termux avec **Ctrl+C** et colle la commande. Le bandeau suit le calcul actif. Le bilan de chaque essai indique son origine. [Essais et limites](tests/140b/README.md).

**[140a · Relais 32B corrigé](docs/JT-correctifs.md#140a--relais-32b)** · Depuis la 140, lance **Mise facile → Vérifier maintenant** et rouvre Godot sans enregistrer les anciens scripts. Pour remplacer l’ancien relais, touche une fois **Gestes → Copier 32B** puis colle la commande dans Termux après avoir arrêté l’ancien relais. L’association, le 3B et l’accès privé existants sont réutilisés. [Tests et limites](tests/140a/README.md).

[140 · Première intégration de Workers AI et abris du duo](docs/JT-correctifs.md#140--ahsoka-avec-qwen-32b-et-abris-du-b2-et-du-212) · [Archives des essais](tests/140/README.md).

**[139 · Alina invente de zéro avec le 3B](docs/JT-correctifs.md)** · Lance **Mise facile • vérifier maintenant** et rouvre Godot sans enregistrer les anciens scripts. Vérifie **CHRONOS / 139**. Dans **Mes compagnons → Ahsoka • Auto → Ahsoka → Gestes**, touche **Copier 3B**. Arrête l’ancien relais dans Termux avec **Ctrl+C** puis colle la commande une fois. Le relais 139 réutilise le modèle installé et ton association. Laisse Auto actif hors combat. Le bandeau **pistes vierges** confirme que les trois calculs sont indépendants. [Vérifications et limites](tests/139/README.md).

**[138 · Alina compose les mouvements d’Ahsoka avec Qwen 3B](docs/JT-correctifs.md)** · Touche **Mise facile • vérifier maintenant** puis ferme et rouvre Godot sans enregistrer les anciens scripts. Vérifie **CHRONOS / 138**. Garde le relais 3B ouvert et Auto actif hors combat. **Mes compagnons → Ahsoka • Auto → Ahsoka → Gestes** distingue les créations libres des variantes. [Essais Linux et journal du 3B](tests/138/README.md).

**[137b · Les gestes d’Ahsoka et Qwen 3B](docs/JT-correctifs.md)** · Touche **Mise facile • vérifier maintenant**. Rouvre Godot sans enregistrer les anciens scripts et vérifie **CHRONOS / 137b**. Dans **Mes compagnons → Ahsoka • Auto → Ahsoka → Gestes**, regarde les attaques apprises et leurs impacts au Temple. **Copier 3B** permet de passer au grand modèle dans Termux. La reprise conserve les propositions déjà traitées si Godot se ferme.

**[137a · Compatibilité avec la 121y-bis](docs/JT-correctifs.md)** · Si l’installation s’est arrêtée sur `ovni/Atelier109.gd` avec l’empreinte `64216e89…`, touche **Mise facile • vérifier maintenant**. Après « 1 correctif(s) installé(s) », ferme et rouvre le projet sans enregistrer les anciens scripts. Le correctif suivant porte le menu à **137b**. Conserve ta session Termux.

**[137a · Reconnexion d’Alina à Termux](docs/JT-correctifs.md)** · Lance **Mise facile • vérifier maintenant**, puis ferme et rouvre le projet sans enregistrer les anciens scripts. Garde le relais 130i ouvert. En cas de **HTTP 403**, ouvre **Relais Termux**, saisis le code privé de la session active et touche **Associer**. Alina réessaie automatiquement si le modèle démarre encore.

**[137 · Alina invente des tactiques pour Ahsoka, B2 et le 212](docs/JT-correctifs.md)** · Sur la 136c, installe la 137 puis rouvre Godot sans enregistrer les anciens scripts. Dans **Mes compagnons → Ahsoka • Auto**, choisis un compagnon. **Code** affiche ses consignes et **Programme** affiche ses résultats sur six situations, même au plafond du test d’approche.

**[136c · Pourquoi Qwen attend et ce que vaut la version retenue](docs/JT-correctifs.md)** · Après **Mise facile**, rouvre Godot sans enregistrer les anciens scripts. Dans **Mes compagnons → Ahsoka • Auto**, le bandeau précise quelle tâche retarde Qwen. Le journal compare les scores. Une version différente peut avoir obtenu exactement la même note.

**[136b · Ahsoka continue d’apprendre quand les cartes sont en pause](docs/JT-correctifs.md)** · Touche **Mise facile • vérifier maintenant**, puis ferme et rouvre le projet sans enregistrer les anciens scripts. Vérifie **CHRONOS / 136b**. Dans **Menu IA → Alina → Laboratoire → Mes compagnons → Ahsoka • Auto**, le bandeau indique le motif d’un arrêt ou confirme que les essais locaux sont actifs. Tu peux laisser le créateur de cartes en pause.

**[135 · Ahsoka et l’école d’Alina](docs/Ecole135.md)** · Touche **Mise facile • vérifier maintenant** au lancement, puis ferme et rouvre le projet Godot sans enregistrer les anciens scripts. Vérifie **CHRONOS / 135**. Ouvre **Menu IA → Alina → Laboratoire → Mes compagnons → Ahsoka • Auto → École**. La 135 charge le GLB d’origine et conserve les trois compagnons.

**[133 et 134 · Ahsoka et Mes compagnons](docs/Compagnons134.md)** · Lance **Mise facile**, puis ferme et rouvre Godot sans enregistrer les anciens scripts. Ouvre **Menu IA → Alina → Laboratoire → Mes compagnons → Ahsoka • Auto** pour voir Alina programmer et tester les trois alliés. Dans le Temple, en **Libre** ou **Menaces**, Ahsoka l’accompagne à l’assaut. B2 et 212 avancent, tirent et peuvent la soigner.

**132 et 132a · Tactique adaptative** · Lance **Mise facile** puis ferme et rouvre Godot sans enregistrer les scripts déjà ouverts. Dans **Menu IA → Alina → test map à Lina → Journal**, la tactique adaptative est activée par défaut. En mode **Libre** ou **Menaces**, Alina s’appuie sur les bilans, les impacts en début d’assaut et les résultats confirmés pour choisir entre garde et assaut quand les deux sont permis. Les ordres imposés et la retraite prioritaire sont conservés. La 132a rétablit la lecture des leçons après redémarrage. Le profil de création reste Qwen 1,5B.

**[131 · Alina crée sa mission avec Qwen 1,5B](docs/Studio131.md)** · Lance **Mise facile**, ferme puis rouvre le projet sans enregistrer les anciens scripts. Dans **Alina → test map à Lina**, touche **Créer de zéro**. Le **Journal** montre les essais, les corrections et la comparaison avant/après. Si tu dois changer de modèle, ouvre **Bibliothèque 3D → Copier 1,5B**.

**[130 et 130a · Essais 3D et créations d’Alina](docs/Libre130.md)** · Après la 129, lance **Mise facile**, ferme puis rouvre le projet sans enregistrer les scripts déjà ouverts. Dans **test map à Lina**, choisis une version et touche **Test libre 3D**. Le bouton **Test** reste disponible pour le parcours tactique. La 130a sépare les réflexions sans action des versions de cartes. La 130 ajoute aussi les conditions de victoire programmables, l’édition des volumes du Temple sur copie et les mesures par correction.

**[129 · Mémoire complète d’Alina](docs/Memoire129.md)** · Après la 128, lance **Mise facile** et rouvre le projet. Entre deux combats, choisis **Menu IA → Alina → Mémoire complète → Tout autocorriger**. Si des bilans manquent, utilise **Lire un export JSON**.

**[128 · Les packs de ressources d’Alina](docs/Packs128.md)** · Après la 127, installe la 128 puis ferme et rouvre le projet sans enregistrer les anciens scripts. Ouvre **Alina → Bibliothèque 3D • Packs** pour ajouter tes ressources. Dans **test map à Lina**, utilise **Test**, **Garder** et **Exporter JSON**.

**[123 · Navettes et équipages](docs/Equipage123.md)** · Sur la base 121s, les soldats couvrent le débarquement et prennent la relève après des pertes. Ferme et rouvre le projet après installation.

**[Alina 121k · Victoire au hangar et entraide en V188](docs/Alina121k.md)** · Lance **Mise facile** puis ferme et rouvre le projet Godot sans enregistrer les anciens scripts. Déjoue la défense du hangar pour gagner. Dans **Alina → Mes progrès**, compare les vagues avec ou sans poursuite de cinq adversaires.

**[Alina 121h · Reconnecter Alina à Termux](docs/Alina121h.md)** · Garde ta session Termux ouverte. Après **Mise facile**, ferme puis rouvre le projet sans enregistrer les anciens scripts. Dans **Laboratoire → Relais Termux**, touche **Réactiver tout**. La 121h accepte aussi le relais précédent.

**[Alina 121c · Retrouver ses combats et exporter son travail](docs/Alina121c.md)** · Lance **Mise facile**, puis ferme et rouvre le projet sans enregistrer les anciens scripts. Ouvre **Laboratoire → Mes progrès → Exporter mon travail → Exporter sur le téléphone**. Le réseau utilise aussi les expériences des combats précédents.

**[Alina 121b · Apprendre à commander avec Rex](docs/Alina121b.md)** · Lance **Mise facile**, puis rouvre le projet sans enregistrer les anciens scripts. En combat avec **Menu IA ON**, écris **Observe l’escouade de Rex**. **Bilan Rex** indique les tactiques qu’Alina a reprises avec ses soldats.

**[Alina 121 · Pilotage neuronal et apprentissage auprès de Rex](docs/Alina121.md)** · Depuis la 120, lance **Mise facile**, ferme et rouvre le projet sans enregistrer les anciens scripts. Vérifie **Menu IA ON**. En combat, dis **Observer Rex pour apprendre**, puis **Bilan Rex**.

**[Alina 120 · Réseau neuronal](docs/Alina120.md)** · Après la 119, touche **Mise facile** et rouvre le projet sans enregistrer. Active **Menu IA**, joue un combat puis consulte **Laboratoire → Mes progrès**.

**[Temple 115 · Observation et commandant droïde](docs/Temple115.md)** · En bataille, ouvre **Pause → Statistiques → Observation**. Le char et son escorte peuvent éliminer Alina pour la partie. **Reprendre le combat** permet de lui prêter main-forte.

**[Temple 114 · Tank et embuscade](docs/Temple114.md)** · Après la 113, lance **Mise facile** et rouvre le projet sans enregistrer les anciens scripts. En bataille, ouvre **Menu IA → Nouveautés** pour placer le groupe et comparer les réactions d’Alina.

**[Alina 109u · Leçons et montages du droïde](docs/Alina109u.md)** · Après la 109t, lance **Mise facile**, ferme et rouvre le projet sans enregistrer les anciens scripts. Garde Termux actif et ouvre **Menu IA → Alina → Mes propositions · Droïde** entre deux combats.

**[Alina 109t · Droïde B2 et optimisation du rendu](docs/Alina109t.md)** · Après Mise facile, rouvre le projet et lance Termux. Ouvre **Menu IA → Alina → Mes propositions · Droïde** pour obtenir les deux premières fiches.

**[Alina 109s · Journal des incidents](docs/Alina109s.md)** · Lance **Mise facile**, puis ferme et rouvre le projet sans enregistrer les anciens scripts. Ouvre **Menu IA → Alina → Fiche générale → Voir les incidents → Copier les incidents** pour récupérer toutes les batailles.

**[Alina 109r · Programmation et optimisation](docs/Alina109r.md)** • Lance **Mise facile**, puis ferme et rouvre Godot sans enregistrer les anciens scripts. Ouvre **Menu IA → Alina → Programmation** pour étudier les cinq soldats et retrouver les idées proposées. Un brouillon reste inactif. Les corrections validées s’appliquent au combat suivant.

[Alina 109q · Analyse rapide, récupération et installation du relais Termux](docs/Alina109q.md) • Si ton relais 109q fonctionne déjà, conserve-le et garde ton association.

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
