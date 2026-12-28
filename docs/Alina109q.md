# Alina 109q · Analyse et récupération des combats

## Installer dans le projet Godot

1. Si Termux calcule encore, attends la fin du calcul. Garde le projet et ses données utilisateur. Lance **Mise facile**. La 109q s’installe après la 109p.
2. Ferme et rouvre Godot sans enregistrer d’anciens onglets de scripts. Si Guardian le demande, touche **Vérifier et réarmer Guardian**, puis **Démarrer**. Le laboratoire doit afficher **109q**.
3. **Mets aussi à jour le relais**. Mise facile ne peut pas écrire dans le dossier privé de Termux. Dans **Menu IA → Alina → Relais Termux**, touche **Copier la commande**. Dans la session du relais, après la fin du calcul, fais **Ctrl+C** puis colle la commande. Elle vérifie le nouveau [script](alina109q.sh) et le place dans `~/alina109i.sh`. Le nom de lancement, le code privé et le dossier des brouillons sont conservés.
4. Si le jeu indique « associé », garde ton association. Sinon, saisis les douze chiffres affichés dans Termux et touche **Associer**. Garde ce code privé. Les lancements suivants se font toujours avec `bash ~/alina109i.sh`. Le modèle [Chronos 70](Chronos70.md) doit être installé.

## Analyser un combat

Dans **Alina → Mes corrections**, choisis le combat puis touche **Analyser le combat**. Le mode rapide limite les choix du modèle et la longueur de sa réponse. Décoche la case pour demander un rapport détaillé. Une analyse peut se terminer sans proposition.

- **Transmission** signifie que le jeu attend la prise en charge. Garde le jeu au premier plan jusqu’à **Termux analyse**.
- **Termux analyse** indique que le relais a reçu le combat. Tu peux ensuite passer dans Termux. Le relais utilise le port 18771 et le modèle le port 18770. Chacun peut être disponible indépendamment.
- **Récupérer** vérifie une seule fois le ticket en attente. Si le calcul continue, attends « brouillon enregistré » dans Termux puis réessaie. Le retour au premier plan ne relance aucun calcul. La récupération exige que le bilan correspondant soit encore parmi les seize derniers combats. Le résultat reste dans Termux si la sauvegarde locale échoue.
- **Brouillon enregistré** signifie que tu peux examiner la ligne. Vérifie le numéro du combat dans le journal. **Copier cette fiche** copie la proposition, son contexte, le risque et le suivi disponible pour demander un avis. Tu choisis où coller le texte. Aucun envoi automatique.
- **Valider pour le prochain combat** enregistre ton choix, relit la sauvegarde et vérifie la ligne compilée. La ligne est utilisée en mémoire dès le prochain combat avec Alina. Le fichier d’origine reste protégé par Guardian. **Refuser** classe la proposition. **Rétablir la ligne d’origine** annule son effet au prochain combat et garde les bilans.

**Mes progrès** compare jusqu’à cinq combats avant et après validation. Pense à comparer les touches et les tentatives à activité similaire. Les apprentissages et les décisions sont locaux. Ces résultats servent aux choix d’Alina et à ses analyses suivantes. Les poids du modèle restent inchangés.

## En cas de coupure

Le relais 109q gère la fermeture de la connexion pendant l’envoi de la réponse. Le suivi dans le jeu est limité à 300 secondes avec un contrôle de 10 secondes par échange lorsque Godot s’exécute. Le calcul du relais garde sa limite de 300 secondes. Android peut suspendre ou arrêter les deux applications. Un calcul interrompu avant sauvegarde peut nécessiter une nouvelle analyse.

**STOP**, **Annuler l’analyse** et **Abandonner** demandent l’arrêt du calcul et retirent le ticket du jeu. Si le relais est hors ligne, l’ordre peut ne pas arriver. Les fichiers déjà enregistrés dans Termux restent disponibles. Un simple passage en arrière-plan ne demande pas l’annulation du calcul confié au relais.

Tests effectués sous Linux avec Godot 4.4.1 et 4.7.2, relais Python local et données de test. Vérification du modèle Qwen2.5 Coder 3B Q4_K_M sur Linux. La stabilité, les délais réels et la gestion de l’arrière-plan dépendent du téléphone.
