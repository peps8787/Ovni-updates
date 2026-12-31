# 129 · Mémoire complète d’Alina

## Sur le téléphone

1. Lance **Mise facile**. Si tu pars d’une ancienne version et qu’il reste des correctifs en attente après la mise à jour du lanceur, ferme puis rouvre le projet pour que la file reprenne. Une fois la 129 installée, rouvre le projet sans enregistrer les anciens scripts.
2. Entre deux combats, ouvre **Menu IA → Alina → Mémoire complète**. Le raccourci **Tous les combats** se trouve aussi dans **Mes corrections**. Le compteur indique combien de bilans terminés sont disponibles. La liste donne accès à chaque combat, même ancien.
3. Si des bilans manquent, utilise **Lire un export JSON** avec ton export Alina le plus récent, puis éventuellement un plus ancien du même profil. Les compteurs, les poids et les décisions du joueur restent inchangés. Chaque fiche récupérée reste sur ton appareil.
4. Quand le suivi des bugs et **Analyse et corrections auto** sont actifs, touche **Tout autocorriger**. Laisse la page ouverte. Le résultat indique les règles retenues, les brouillons et les décisions préservées. **Annuler l’analyse** ou **Retour** interrompt les essais avant enregistrement. **STOP immédiat** arrête CHRONOS.
5. Les règles retenues prennent effet au prochain combat. Ouvre **Mes corrections** pour les examiner ou rétablir une ligne d’origine. Un brouillon est inactif.

## Fonctionnement et limites

Le module relit les bilans de Rapport109s, les blocs historiques, les lots d’incidents et les archives locales. La sauvegarde principale garde son format et ses 16 fiches récentes. Le dossier privé `user://Alina129/` conserve aussi les fiches détaillées disponibles quand le suivi est actif entre les combats. Un bilan ancien peut ne contenir qu’une partie des mesures. Les sessions interrompues restent séparées. Aucun combat manquant n’est inventé.

L’import facultatif accepte les exports Alina-115-Tel-1 jusqu’à 32 Mio. Il vérifie les identifiants, les bilans communs et les conflits. Il faut trois bilans identiques, ou tous les bilans si le profil en compte moins de trois. Il ne restaure pas un profil vide. Les faits sont filtrés et rapprochés par type et instant dans la limite des totaux. Aucun code, poids ou choix du JSON n’est appliqué.

Le bouton étudie les cas exploitables sans réseau ni Termux. Seules les règles embarquées de contournement, de parade et de formation peuvent être activées automatiquement. Chaque piste doit apparaître dans au moins deux combats, améliorer les essais appariés et passer les contrôles indépendants. Les simulations simplifient le combat et ne garantissent pas une victoire. Les autres pistes admissibles restent en brouillon. Une décision ou une ligne déjà réservée est conservée. Le journal est compilé et relu après sauvegarde. Relancer la même analyse ne duplique pas les règles.

Les nouvelles règles automatiques de cette page gardent leur combat d’origine. Le jeu mesure jusqu’à cinq combats avant et après. À partir de deux observations après activation, le suivi peut retirer une règle si les incidents par minute augmentent ou si les PV moyens ou la proportion de victoires baissent. Le contrôle utilise les compteurs du journal et les repères locaux `user://suivi129-*.dat`. Le suivi de la 127 reste propriétaire de ses propres essais. STOP, Guardian, la confidentialité, l’état de la mémoire, les autres analyses et la sonde thermique conditionnent les traitements.

## Reprise et vérification

- Construire depuis la racine avec `python3 outils/129/build.py`. Le paquet dépend de `128-packs-63e0d70a3b64`. Il ajoute quatre scripts et l’autoload MemoireAlina129. Neuf ancrages ciblés dans Depot, Bibliotheque et Formats de la 128 remplacent les lectures de taille indisponibles sous Godot 4.4.1. Le lanceur conserve les originaux dans son journal. Les scripts protégés par Guardian et les scènes de bataille restent inchangés.
- Sur une copie importée de la 128, lancer `GODOT=/chemin/godot python3 tests/129/test.py /chemin/jeu128`. Le banc recopie le projet et crée un profil temporaire. Il simule le transport GitHub, appelle le vrai installateur, vérifie le journal et les empreintes, puis relance Godot. Sous 4.4.1, le code 128 déjà chargé peut encore signaler get_size pendant la transition. Contrôler le nouveau démarrage.
- Les options `lots` et `import` suivies des chemins privés d’un export récent et éventuellement d’un ancien testent les deux chemins de récupération. Ne jamais déposer d’export ou de sauvegarde dans Git.
- Essais sans affichage sous Godot 4.4.1 et 4.7.2 sur Linux, dont 150 combats synthétiques, deux observations de régression, reprise du journal, double lancement, suspension thermique, arrêt et relecture. Le sélecteur de fichiers, les autorisations de stockage et les performances Android restent à vérifier sur appareil.
