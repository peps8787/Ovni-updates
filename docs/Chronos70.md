# Chronos dans Alina • Mise facile 70

## Rencontrer Alina

1. Dans Temple / Assaut, active **Mise facile au lancement**. La 70 puis son complément 70b viennent après la 69. Attends la fin de l’installation et relance le projet dans Godot.
2. Lance **la bataille du Temple**. Dans **Menu IA**, active **Guardian**, puis démarre **CHRONOS** si ces boutons affichent OFF.
3. Choisis **Discuter avec Alina**. Par défaut, Chronos explore avec le corps d’Alina déjà présent sur le parvis. Tu gardes ton personnage. Tu peux demander « Que vois-tu ? », « Suis-moi », « Attends », « Salue » ou « Explore ». **Reprendre** ferme le dialogue et reprend le combat si le dialogue l’avait mis en pause.

Le mode **Libre** laisse Chronos choisir ses déplacements selon la zone ouverte, les obstacles et ce qu’elle voit. Le suivi s’arrête quand elle te perd de vue. **Deux mains** a la priorité tant que tu l’utilises. **STOP** rend le personnage au jeu et efface les échanges de la session côté jeu. Le mode créateur ne lance pas cette exploration.

## Discuter librement et demander du code sur Android

Le jeu seul propose des commandes et des prototypes. Pour rédiger des réponses inédites, le téléphone doit aussi faire tourner un modèle de langage. Voici une option locale, sans abonnement ni clé. Prévois le Wi-Fi et au moins 3 Go d’espace libre pour le téléchargement du modèle de 2,1 Go et ses outils. Le jeu et le modèle occupent aussi plusieurs Go de mémoire vive. Si Android ferme une application, essaie le dialogue depuis le menu avant de lancer la bataille.

1. Installe [Termux pour Android 64 bits](https://f-droid.org/packages/com.termux/) et ouvre-le.
2. Copie ce bloc dans Termux. Il télécharge [le lanceur](chronos70.sh), contrôle son empreinte et le démarre. Il installe llama.cpp et récupère le modèle [Qwen2.5 Coder 3B Instruct Q4_K_M](https://huggingface.co/Qwen/Qwen2.5-Coder-3B-Instruct-GGUF) sous la licence indiquée par Qwen.

```bash
pkg install -y curl coreutils &&
curl -fsSL https://raw.githubusercontent.com/peps8787/Ovni-updates/9710e214d73e87532fa76cd62490c5a86770f135/docs/chronos70.sh -o "$HOME/chronos70.sh" &&
echo "eea8ef18aaf592cb3c8fbf19c8d80a8b35de777307434b14281ec7faae9f1ab5  $HOME/chronos70.sh" | sha256sum -c - &&
bash "$HOME/chronos70.sh"
```

3. Laisse Termux tourner. Quand le modèle est chargé, ouvre le jeu. Dans **Discuter avec Alina**, appuie sur **Sans modèle** en bas à gauche pour passer à **Dialogue IA**. Appuie de nouveau pour **Code avancé**. Un troisième appui revient à **Sans modèle**.
4. Pour arrêter le modèle, reviens dans Termux et appuie sur **Ctrl+C**. Pour le redémarrer, tape simplement `bash ~/chronos70.sh`. Le modèle déjà vérifié sera réutilisé après contrôle.

Si « Modèle local indisponible » apparaît, vérifie que Termux est toujours actif. [Ce lien de contrôle](http://127.0.0.1:18770/health) doit indiquer `ok` sur ce téléphone. Si la réponse est trop longue, demande une fonction à la fois ou ajoute « réponse courte ». Le premier chargement peut prendre du temps. Le mode sans modèle fonctionne même si le serveur est arrêté.

## Créer et réviser

Dès que **CHRONOS / 70b** apparaît, deux demandes fonctionnent même sans modèle. Écris **Code caméra** ou **Code personnage**, puis appuie sur **Copier**. Ces exemples ont été testés dans Godot 4.7.2 sur ordinateur.

- Le script de caméra s’attache à une Camera3D. Appelle `lancer(Vector3(0, 3, 5))` pour faire un aller-retour ou `annuler()` pour revenir immédiatement. La durée par trajet est de deux secondes par défaut.
- Le script de personnage s’attache à un CharacterBody3D doté d’une capsule, par exemple l’éclaireur créé dans l’atelier. Prévois un sol avec collision. Sans cible, il patrouille sur l’axe X. Pour le faire suivre un personnage, indique ce dernier dans le champ Cible de l’inspecteur. L’exemple n’inclut pas de navigation autour des murs.

**Pour aller plus loin**

- En **Code avancé**, demande par exemple « Écris un contrôleur Godot 4 pour une caméra qui suit un personnage, évite les murs puis revient à sa position de départ. Ajoute trois tests. » Avec **Joindre code**, tu peux ajouter un extrait copié de 12 000 caractères maximum au message suivant. **Retirer code** annule la pièce jointe avant l’envoi.
- Le modèle rédige puis relit sa proposition. **Copier** récupère la dernière réponse. **Exporter** enregistre le dernier brouillon dans un fichier texte. Vérifie le code et teste-le sur une copie de ton projet. Aucun script généré ne se lance dans la bataille.
- Avec **Sans modèle**, écris « Crée un personnage orange » pour préparer un éclaireur mécanique simple, ou « Crée une cinématique de 8 secondes » pour préparer un travelling avec zoom. Appuie sur **Exporter** après chaque création. Tu obtiens une scène Godot `.tscn` dans `user://AtelierChronos`. Sur mobile avec presse-papiers disponible, le texte de la scène est aussi copié. Tu peux le coller dans un nouveau fichier `.tscn` de ton projet de test.

## Confidentialité et limites

Seuls les modes IA sollicitent le serveur local sur `127.0.0.1:18770`. La requête comprend ton texte, un historique récent limité, l’observation d’Alina et les extraits que tu joins. Utilise uniquement un serveur de confiance. Le port local n’est pas protégé par mot de passe. Ne colle aucune clé, donnée personnelle ou information confidentielle. **Effacer** vide la conversation dans le jeu. Les fichiers exportés, le presse-papiers et le processus Termux sont séparés. Ferme le serveur après utilisation. Les réponses et le code peuvent comporter des erreurs. La qualité et la vitesse dépendent du modèle et du téléphone.
