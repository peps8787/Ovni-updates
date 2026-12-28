# Alina 109s · Journal des incidents

## Récupérer le rapport de toutes les batailles

1. Termine ton analyse en cours et ouvre **Mise facile**. La 109s s’installe après la 109r.
2. Ferme et rouvre le projet Godot sans enregistrer les anciens scripts. Vérifie que le menu affiche **109s**. Si Guardian le demande, touche **Vérifier et réarmer Guardian** puis **Démarrer**.
3. Ouvre **Menu IA → Alina → Fiche générale → Voir les incidents**. Tu peux aussi toucher **Voir les incidents** directement dans la colonne de gauche.
4. Laisse **Tous les combats** et **Toutes les catégories** sélectionnés, puis touche **Copier les incidents**. Colle le texte dans la conversation de ton choix. La copie inclut toutes les pages du rapport.

Tu peux choisir un seul combat et une catégorie pour cibler ta copie. Les boutons **Précédent** et **Suivant** permettent de parcourir les événements dans l’ordre.

## Enregistrer un fichier

Entre deux batailles, sélectionne **Fichier texte** ou **Données (.json)**. Touche **Exporter tous les combats** ou choisis un combat puis **Exporter ce combat**. Les deux exports incluent toutes les catégories. Choisis Téléchargements dans le sélecteur. Garde le nom unique proposé. L’écran indique le chemin du fichier après relecture. En cas de refus, utilise la copie. Si le texte est trop long, exporte le fichier ou copie un combat à la fois.

## Lire les résultats

- Les totaux viennent des compteurs d’Alina. Les détails correspondent aux événements retrouvés. Si une ancienne sauvegarde n’a conservé que des exemples, les autres heures restent inconnues. Le rapport sépare les tirs bloqués des incidents.
- Une fiche peut concerner plusieurs événements. Son numéro de ligne et son statut permettent de la retrouver dans **Mes corrections**. Une observation ne prouve pas sa cause. Tu gardes la décision de valider, refuser ou retirer une proposition.
- À partir de la 109s, le journal local conserve les nouveaux incidents au-delà des 48 derniers événements et des 16 derniers combats. Une session interrompue sans bilan confirmé figure à part. En cas d’arrêt brutal, le dernier lot en cours peut manquer.
- L’historique reste dans les données du jeu, dans le dossier `user://IncidentsAlina/`. Il fonctionne hors connexion, sans relais ni autorisation spéciale. Effacer les données de l’application peut supprimer l’historique. Garde des exports si tu changes d’appareil.

Le journal n’envoie rien automatiquement. Les rapports excluent les conversations, les identifiants du relais et le code des leçons. Vérifie le contenu avant de le partager. L’association Termux existante, Guardian, STOP et les validations du joueur sont conservés.
