# JT officiel de la bataille d’Iska

**Prompt de référence pour les prochaines IA • Projet OVNI**

Trois batailles. Trois environnements. Une seule grande carte. Une seule campagne continue.

Ce JT fixe la vision du propriétaire et l’ordre de développement. Les scènes décrites sont les objectifs de la campagne. Pour savoir ce qui est déjà jouable, consulter le [journal des correctifs](JT-correctifs.md) et les passations de la version installée.

## 1. Contexte du projet

Tu travailles sur [OVNI](https://github.com/peps8787/Ovni), développé sous Godot 4.4.1 avec Alina, l’intelligence artificielle intégrée au jeu. Récupère la dernière version de [Ovni-updates](https://github.com/peps8787/Ovni-updates). Lis les journaux, les passations et [AGENTS.md](../AGENTS.md).

La [version 153](JK-Iska-153.md) constitue la première base graphique de la plage de Nacre. Repars de la véritable scène de la bataille d’Iska et intègre les évolutions ultérieures.

## 2. Organisation générale de la campagne

| Bataille | Environnement | Objectif |
|---|---|---|
| 1 | Plage de Nacre | Débarquer et conquérir les positions ennemies |
| 2 | Forêt et canopée | Traverser la jungle et briser les défenses |
| 3 | Ville royale | Conquérir la ville et sauver la princesse |

Développe chaque bataille séparément, comme pour la fin de l’histoire déjà produite à part puis intégrée à la campagne. Respecte cet ordre de développement.

1. Terminer entièrement la plage, y compris ses flancs jouables.
2. Développer entièrement la canopée.
3. Développer entièrement la ville.
4. Fusionner les trois environnements sur une seule carte.
5. Harmoniser les transitions, les performances et les combats.

# Bataille 1 — Le débarquement sur la plage

## 3. Géographie et dimensions

Depuis le sol, le joueur doit pouvoir tourner la tête à gauche ou à droite et voir la bataille se poursuivre à perte de vue. La longueur du rivage et la profondeur des plans donnent l’impression de largeur. Au premier plan, ses camarades et les impacts. Plus loin, les lignes qui s’affrontent. Au fond, les blindés, les renforts et les explosions disparaissent progressivement dans la brume.

Prendre comme hypothèse de travail une plage d’environ 1 200 mètres de long sur 150 à 250 mètres de large. Ajuster ces dimensions après essai dans le moteur. Prévoir un rivage légèrement incurvé, l’océan jusqu’à l’horizon, une forêt monumentale qui longe le sable et plusieurs secteurs de combat simultanés.

## 4. Début de mission

Le joueur commence dans une canonnière, comme dans la version originale. Pendant l’approche, il aperçoit les combats au sol, les tirs croisés et les autres appareils en mouvement. La canonnière descend vers le rivage. Il débarque les pieds dans l’eau. Les impacts soulèvent des gerbes autour de lui. Devant lui, la bataille est déjà engagée sur toute la plage.

## 5. Séquence du TRTT

1. Le TRTT arrive ou progresse devant le joueur.
2. Plusieurs soldats en descendent.
3. Laisser au joueur le temps de participer au combat et de tirer sur le véhicule.
4. Montrer les impacts sur le blindage.
5. Déclencher une explosion massive.
6. Projeter le joueur en arrière sous l’effet de l’onde de choc.
7. Faire basculer le véhicule et le laisser se fracasser devant lui.
8. Maintenir les débris, la fumée et les incendies après l’impact.
9. Conserver une carcasse capable de modifier les déplacements et les couvertures.

La séquence fait partie du gameplay. Le joueur doit pouvoir agir avant l’explosion.

## 6. Une bataille dynamique dès l’arrivée

**Supprimer les vagues successives.** Les deux armées sont engagées dès le débarquement. Reprendre le principe des renforts du Temple et l’adapter aux pertes de chaque camp.

Les canonnières alliées arrivent en fonction des besoins et déposent des soldats. Les escouades progressent de façon autonome, utilisent les couvertures et se soutiennent avec l’aide des véhicules terrestres et aériens.

Les droïdes occupent les barricades, défendent les positions et les accès à la forêt, exploitent le terrain et contre-attaquent. Ils reçoivent des renforts à mesure qu’ils subissent des pertes et peuvent changer de secteur. Les réserves et les pertes doivent peser sur l’issue du combat.

## 7. Plusieurs fronts indépendants

```text
                     CANOPÉE
=================================================
     SECTEUR A       SECTEUR B       SECTEUR C
     Résistance      Percée          Défaite
     ennemie         du joueur       alliée
                         ↑              │
                         └──────────────┘
                          Contre-attaque
=================================================
                      PLAGE
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
                      OCÉAN
```

Le joueur perce au centre pendant que les alliés du flanc droit se font éliminer. Les droïdes victorieux à droite se rabattent vers le centre et peuvent le prendre de côté ou à revers. Des renforts alliés peuvent tenter de stabiliser le flanc perdu. À gauche, la résistance continue.

Chaque secteur évolue même hors du champ de vision du joueur. Une percée locale ne déclenche jamais automatiquement la victoire des secteurs voisins.

## 8. Liberté tactique

Laisser le joueur attaquer de face, longer le rivage, soutenir une escouade en difficulté, contourner les barricades ou s’infiltrer sous la canopée pour déboucher derrière les défenseurs. Les accès latéraux à la forêt sont jouables dès cette bataille. Le détour est plus dangereux, avec une visibilité réduite, des ennemis dissimulés et des embuscades.

## 9. Premier objectif militaire

Conquérir et sécuriser la position défendue par les droïdes. Les barricades protègent réellement les accès. Les défenseurs peuvent tenter de reprendre une position perdue. Une fois l’objectif principal sécurisé, ouvrir la progression vers la grande traversée de la forêt.

# Bataille 2 — La grande canopée

## 10. Environnement

La jungle entrevue depuis la plage devient un champ de bataille entièrement modélisé en 3D et explorable. Créer des arbres gigantesques aux troncs irréguliers, des racines monumentales, des lianes, des fougères et plusieurs couches de feuillage. Le sol est humide et accidenté. Les rayons du soleil traversent les branches et la brume locale. Des passerelles suspendues et des installations militaires dissimulées offrent plusieurs niveaux de hauteur.

## 11. Gameplay de la forêt

La traversée doit être particulièrement difficile. Le joueur passe au milieu des feuillages et entre les racines, avec une visibilité limitée. Les patrouilles se cachent, attaquent à courte distance ou depuis les hauteurs et utilisent des positions fortifiées. Les ennemis exploitent les chemins pour tendre des embuscades et tenter d’encercler le joueur. Celui-ci doit briser leurs défenses pour rejoindre la ville.

## 12. Transition vers la ville

À travers les dernières trouées, révéler progressivement les premières constructions. Puis la végétation s’ouvre sur une immense cité lumineuse. Cette découverte doit marquer un temps fort de la campagne.

# Bataille 3 — La ville royale

## 13. Direction artistique

Créer une cité royale originale inspirée de l’architecture monumentale et méditerranéenne de Naboo. Prévoir un palais monumental, de grandes coupoles, des façades en pierre claire, des colonnes, des arches et de vastes escaliers. Relier jardins suspendus, fontaines, cascades, aqueducs, ponts et places. Alterner grandes avenues, ruelles, bâtiments accessibles, balcons et terrasses.

## 14. Participation d’Alina à la construction 3D

Aider Alina à exploiter et améliorer les modules 3D existants. Elle doit pouvoir manipuler et assembler des éléments architecturaux, composer des bâtiments et des quartiers cohérents, organiser les rues et les avenues, placer les décors et les positions militaires, créer des passages accessibles et vérifier les déplacements. L’associer à l’amélioration graphique. Examiner les ressources GitHub supplémentaires selon leur compatibilité et leurs licences.

## 15. Bataille urbaine

Le joueur progresse dans une cité occupée. Organiser des affrontements dans les rues et à l’intérieur des bâtiments, des barricades, des ennemis sur les balcons, des véhicules dans les grandes avenues et des positions à conquérir. Les deux camps reçoivent des renforts pendant la progression vers le palais.

## 16. Objectif final

Atteindre le palais royal, franchir les dernières défenses et récupérer la princesse. Son sauvetage termine la mission.

## 17. Carte générale définitive

```text
                 PALAIS ROYAL
           Sauvetage de la princesse
                       ↑
              VILLE ROYALE • 3
                       ↑
               Entrée de la ville
                       ↑
             GRANDE CANOPÉE • 2
             Traversée de la jungle
                       ↑
              Positions fortifiées
                       ↑
   Flanc A         Centre B         Flanc C
   ←────────── PLAGE DE NACRE • 1 ──────────→
      Blindés, infanterie et barricades
        Renforts, explosions et TRTT
                       ↑
            Débarquement dans l’eau
~~~~~~~~~~~~~~~~~~~~ OCÉAN ~~~~~~~~~~~~~~~~~~~~
                       ↑
             Arrivée des canonnières
                DÉBUT DE MISSION
```

## 18. Objectif de qualité graphique

Prendre les images fournies par le propriétaire comme références visuelles. Rechercher le meilleur réalisme possible avec Godot, en jugeant d’abord le résultat à hauteur de joueur.

- **Eau** — Vagues dynamiques, écume naturelle, transparence dans les faibles profondeurs, reflets, réfraction, variations de profondeur, projections au passage des soldats et sable mouillé.
- **Terrain** — Textures haute définition, matériaux PBR, relief naturel, empreintes de pas, traces de véhicules, cratères et déformation visuelle du sable.
- **Éclairage** — Ombres réalistes, lumière naturelle, occlusion ambiante, diffusion atmosphérique, brume de profondeur, éclairs des explosions et rayons solaires dans la végétation.
- **Effets de bataille** — Explosions volumétriques si les performances le permettent, fumée persistante, étincelles, débris physiques, poussière, impacts de projectiles, ondes de choc et destruction progressive des véhicules.
- **Personnages et véhicules** — Améliorer les modèles existants, les animations, les déplacements et les réactions aux impacts. Détailler les armures, les salissures et l’usure. Conserver les carcasses.

## 19. Optimisation technique

Maintenir la compatibilité avec les appareils ciblés, notamment Android. Étudier MultiMesh, LOD et HLOD, chargement progressif des secteurs, élimination des objets occultés ou hors champ, réutilisation des objets et particules, navigation 3D, qualité adaptative et maîtrise de la mémoire GPU et CPU.

Les combats éloignés continuent à évoluer même si leur simulation et leur rendu sont simplifiés. La carte finale doit assurer une transition aussi transparente que possible entre les trois batailles.

## 20. Instructions aux prochaines IA

- Récupérer la dernière version sur GitHub. Lire ce JT officiel, les journaux JK et JT, les passations et les consignes du dépôt.
- Travailler directement sur la véritable carte d’Iska. Prioriser les endroits traversés par le joueur et les vues depuis les rangs. Éviter de consacrer le travail aux rochers lointains inaccessibles.
- Préserver Alina, Guardian, les protections thermiques, les sauvegardes et les anciennes versions de Mise facile.
- Documenter les modifications importantes. Préparer les mises à jour au format Mise facile et les publier sur GitHub quand le propriétaire le demande.
- Respecter les références visuelles. Fournir des captures réelles du moteur. Identifier clairement les images conceptuelles et ne jamais les présenter comme des captures du jeu.
- Ne déclarer une fonctionnalité terminée qu’avec une preuve de fonctionnement. Indiquer les limites des tests.

## 21. Priorité de développement après la 153

À chaque reprise, comparer cette liste au dernier état du jeu et poursuivre les éléments encore ouverts dans cet ordre.

1. Agrandir et approfondir la plage.
2. Améliorer considérablement la qualité de l’eau.
3. Améliorer les textures et le relief du sable.
4. Développer la végétation accessible sur les côtés.
5. Améliorer l’éclairage et l’atmosphère.
6. Organiser plusieurs fronts de combat indépendants.
7. Remplacer les vagues par des renforts dynamiques.
8. Développer la séquence de débarquement.
9. Développer la destruction spectaculaire du TRTT.
10. Finaliser la conquête des positions ennemies.
11. Optimiser et stabiliser la première bataille.
12. Commencer ensuite la grande canopée.

**Le joueur participe à une guerre qui évolue autour de lui, depuis son débarquement dans l’océan jusqu’au sauvetage de la princesse dans le palais royal.**
