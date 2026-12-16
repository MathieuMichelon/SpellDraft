# G5 — SpellDraft | Brief de reprise pour Codex

Synthèse des échanges des 15 et 16 décembre 2026 • Document de conception et de coordination • Nom de travail

## 1. Ce que nous voulons créer

Nous sommes cinq amis sans expérience en programmation ou en développement de jeux. G5 est notre projet commun pour créer un ou plusieurs jeux avec l’aide de nos IA respectives. Nous voulons pouvoir proposer une idée, la faire développer, lancer le jeu nous-mêmes et tester ensemble les changements. Nous comptons confier l’essentiel du code aux IA. Nous gardons la direction du jeu, les arbitrages, les tests et la validation.

SpellDraft est le premier concept que nous voulons approfondir. Imagine une arène 3D dans laquelle quatre ou cinq amis s’affrontent en construisant progressivement leur arsenal de sorts. On peut gagner en puissance en chassant les autres joueurs, en affrontant des monstres ou en exploitant les ressources de la carte. Pour survivre, il faut lire la hauteur et la trajectoire des attaques, puis choisir le bon mouvement au bon moment.

**État du projet.** Nous en sommes à la conception. Ce brief restitue les discussions. Il ne confirme ni la création des comptes, du dépôt et du Drive, ni l’existence d’un prototype. Vérifie l’existant avant toute intervention. La lecture de ce document seule ne demande aucune modification.

| Statut | Comment l’utiliser |
|---|---|
| Orientation retenue | Préserver l’intention exprimée par l’équipe au cours des échanges. |
| Piste discutée | Hypothèse à tester. Elle reste modifiable et ne vaut pas décision collective. |
| Recommandation pour Codex | Conseil de mise en œuvre ajouté pour faciliter la reprise. |

## 2. Les orientations retenues

- Petit jeu multijoueur 3D sur PC, jouable entre amis. Prévoir le chacun pour soi (FFA) à quatre ou cinq, le duel et le 2 contre 2. L’ordre de réalisation reste libre.
- Caméra en hauteur, inclinée, permettant de voir les adversaires autour de soi tout en percevant les différences de hauteur.
- Combat en temps réel avec saut et roulade. Certaines attaques doivent pouvoir être évitées en passant au-dessus, d’autres en quittant rapidement leur zone d’impact.
- Progression au cours de la partie par choix successifs d’améliorations. Megabonk est la référence citée pour le principe du draft. Le contenu, les sorts et la présentation seront propres à SpellDraft.
- Plusieurs sources de progression. Les éliminations de joueurs rapportent de l’expérience ou des objets. Les monstres et les minerais offrent d’autres moyens d’en obtenir.
- Trouver une identité forte pour que le jeu soit reconnaissable dès les premières minutes.

## 3. Identité proposée et déroulement d’une partie

**Piste discutée — les prospecteurs-mages.** De petits mages explorent une carrière magique. Les cristaux qu’ils extraient leur permettent de modifier leurs sorts. Un gisement attire les joueurs au même endroit et les expose pendant la récolte. La mine fournit ainsi le décor, les ressources et une raison de se battre. Cet univers reste à valider.

**Exemple de partie** combinant les idées proposées. Un joueur commence par tuer un petit monstre. Il repère un filon plus rentable, mais l’extraction signale sa présence. Un adversaire intervient. Le joueur saute par-dessus une onde, vise la zone de réception de son rival avec un météore, puis profite d’un gain de niveau pour choisir une onde qui revient. Au combat suivant, le premier passage force un saut. Le retour menace l’adversaire à son atterrissage. Au centre, un gros filon apparaît et les joueurs dispersés doivent décider s’ils prennent le risque de le contester.

**Question à tester en priorité.** Après une défaite, le joueur comprend-il quelle attaque l’a touché, quel mouvement aurait pu le sauver et comment adapter son prochain choix de sort ?

### Combat et mobilité

| Attaque envisagée | Information visible | Réponse attendue |
|---|---|---|
| Onde au ras du sol | Front bas qui avance vers le joueur | Sauter assez haut au moment où l’onde passe |
| Météore ou frappe verticale | Zone au sol annoncée avant l’impact | Sortir de la zone à temps, notamment par une roulade |
| Projectile à hauteur du personnage | Direction et trajectoire visibles | Se décaler ou se mettre à couvert |

Le saut donne de la hauteur. La roulade sert à se repositionner rapidement. La durée d’invulnérabilité éventuelle reste ouverte. Pour le premier test, je recommande de commencer par une roulade de déplacement et de vérifier si elle suffit. Un saut sur place ne devrait pas protéger automatiquement d’un impact venu du haut.

La caméra doit permettre de juger où le personnage va retomber. Recommandation pour le prototype, afficher une ombre ou un repère au sol sous le joueur et distinguer nettement les contours des zones dangereuses, même avec plusieurs joueurs à l’écran.

### Récolte, affrontements et mort

| Source proposée | Gain possible | Décision recherchée |
|---|---|---|
| Petits monstres | XP régulière | Progresser en périphérie ou chercher un duel |
| Minerai exposé | Ressource magique ou objet | Accepter le risque de révéler sa position |
| Élimination d’un joueur | XP et fraction de ses ressources non dépensées | Prendre le risque d’un affrontement |
| Événement central | Gros filon ou créature plus rentable | Abandonner une récolte sûre pour disputer un objectif |

La piste évoquée prévoit une réapparition après la mort. Les améliorations choisies restent acquises pour la manche. Seule une partie du stock non dépensé pourrait être perdue. Le but est de conserver l’intérêt d’une partie après deux morts rapides. Le taux de perte, la durée de réapparition et les protections éventuelles restent ouverts.

### Draft et construction du personnage

À chaque palier, la proposition est de présenter trois améliorations et de laisser le joueur en sélectionner une. L’intérêt est de changer la façon de jouer un sort. Exemples déjà discutés pour une même onde au sol :

- Elle revient vers son lanceur et oblige l’adversaire à anticiper un second passage.
- Elle devient plus large et plus lente, ce qui facilite le contrôle d’un passage.
- Elle laisse une traînée dangereuse qui bloque temporairement une trajectoire.

La mobilité peut aussi progresser avec un double saut, une roulade plus longue ou une explosion à l’atterrissage. Cela permet d’imaginer un joueur qui saute pour attaquer pendant qu’un autre cherche à contrôler l’espace à distance.

Il reste à décider si le draft donne également de nouveaux sorts actifs, comment se cumulent les améliorations et comment choisir en plein combat. En multijoueur, prévoir un test où un joueur choisit pendant que les autres continuent à agir. Éviter qu’un choix individuel mette toute la partie en pause sans décision explicite de l’équipe.

### Durée et victoire

Le premier cadrage générique envisageait des manches de 3 à 5 minutes, deux personnages et trois compétences. La proposition plus récente pour SpellDraft envisage 8 à 10 minutes, des réapparitions et une victoire au score, afin de laisser le temps de construire son arsenal. Ces durées sont des hypothèses successives. Tester la plus récente en premier paraît cohérent.

Le barème reste à définir. Distinguer les **gains de puissance** pendant la partie des **points qui font gagner**. Si les deux proviennent surtout des éliminations, le premier joueur en tête risque de devenir intouchable. Si le minerai rapporte trop de points, le meilleur choix risque d’être d’éviter tous les combats.

## 4. Fonctionnement envisagé à cinq

**Organisation proposée au cours des échanges**

| Outil | Usage |
|---|---|
| Discord | Discussions rapides, coordination et tests en vocal |
| Google Drive partagé | Vision du jeu, décisions, références visuelles, comptes rendus de tests et idées futures |
| Google Sheets | Valeurs des sorts, temps de recharge, progression, récompenses et essais d’équilibrage |
| GitHub privé, organisation G5 envisagée | Projet Godot commun, historique, tâches, branches, revue des modifications et consignes pour les IA |
| Godot 4 | Moteur privilégié pour développer et lancer le jeu |
| Codex, Claude Code ou autre IA | Développer une tâche isolée, tester, expliquer les changements et aider à corriger les bugs |

La première étape proposée est de mettre au clair l’identité, les mécaniques et le périmètre jouable dans un document commun avant de travailler à cinq sur le code. Le Drive conserve les discussions de conception. GitHub fait foi pour la version exécutable. Une IA qui n’a pas accès au Drive doit pouvoir retrouver les décisions utiles dans le dépôt.

**Recommandation de synchronisation.** Quand une règle est adoptée, la reporter dans la documentation du dépôt avec la modification correspondante. Une valeur essayée dans Sheets ne devient effective dans le jeu qu’après intégration et test. Ne pas synchroniser le dossier de travail Godot à travers un Drive partagé entre les cinq postes.

### Déroulement proposé pour chaque tâche

1. Un membre décrit un changement dans une issue GitHub. Préciser le résultat attendu et un test simple que n’importe lequel des cinq pourra refaire.
2. Il annonce les fichiers ou scènes concernés et vérifie que personne ne travaille déjà dessus.
3. Son IA récupère la version à jour du projet, lit les instructions communes et crée une branche dédiée à la tâche.
4. L’IA développe le changement sans réécrire les systèmes voisins. Si deux tâches nécessitent la même scène, convenir de l’ordre d’intégration.
5. Elle lance les tests disponibles et explique en français comment vérifier le résultat dans Godot. Elle distingue les vérifications réalisées de celles encore nécessaires.
6. Le membre teste le jeu. Une pull request regroupe le changement, les résultats et les limites connues. Une fois la modification validée, elle est intégrée à la branche principale.
7. Les autres repartent de la version commune mise à jour. Signaler les bugs reproductibles et les décisions de gameplay dans les outils partagés.

Règle de travail proposée pour éviter les conflits : aucune IA ne pousse directement sur main. Utiliser un fichier AGENTS.md commun et, si nécessaire, des fichiers CLAUDE.md et GEMINI.md qui renvoient aux mêmes règles. Les assistants ne partagent pas spontanément leurs conversations.

### Exemple de répartition une fois la base commune stable

| Membre | Chantier possible | Test concret |
|---|---|---|
| 1 | Personnage et caméra | On voit où le mage atterrit après son saut. |
| 2 | Sorts et collisions | Une onde touche au sol et passe sous un mage en l’air. |
| 3 | Monstres et gisements | Un filon épuisé ne verse pas deux fois sa récompense. |
| 4 | Progression et interface | Un choix parmi trois applique exactement une amélioration. |
| 5 | Multijoueur et règles de manche | Deux postes affichent le même score après une élimination. |

Cette répartition est un exemple ajouté pour Codex. Aucun rôle personnel n’est attribué. Avant de lancer cinq tâches en parallèle, convenir des échanges entre les systèmes, notamment qui déclare une touche, une mort, une récompense et une montée de niveau.

## 5. Choix techniques envisagés

- **Moteur.** Godot 4 est la piste principale. Vérifier la version utilisée dans le dépôt et la documenter pour les cinq postes. Pour un projet neuf, GDScript est ma recommandation de départ.
- **Personnage.** Utiliser d’abord un humanoïde provisoire avec marche, course et saut. Le mannequin GDQuest et Godot Plush de Gtibo ont été évoqués comme références de prototype. Vérifier les fichiers, animations, licences et compatibilités avant intégration. La disponibilité d’une roulade reste à vérifier.
- **Réseau entre amis.** Éviter au départ les frais d’un serveur permanent. Un joueur hébergerait la partie et les autres le rejoindraient. Un réseau privé comme Tailscale a été évoqué pour les essais à distance. Vérifier les conditions applicables au groupe avant de choisir.
- **À terme.** Une éventuelle sortie sur Steam a été discutée, avec GodotSteam et Steam Datagram Relay comme pistes. Un serveur dédié pourrait être envisagé plus tard. Une offre gratuite de type Oracle Cloud a également été citée, sans garantie de disponibilité. Aucun hébergement ni engagement commercial n’est arrêté.

**Recommandation pour Codex.** Tester deux instances très tôt. Confier à l’hôte la validation des dégâts, morts, gains d’XP, choix de draft et points. Les clients transmettent leurs actions. Séparer les règles de partie de la manière dont les joueurs se connectent pour garder la possibilité de changer d’hébergement. Ne pas engager d’intégration Steam pour le premier essai.

## 6. Premier prototype jouable

**Périmètre discuté.** Une petite carte, le saut, la roulade, deux sorts, un type de monstre, un type de gisement et une dizaine d’améliorations. L’onde et le météore sont les deux premiers sorts que je recommande pour tester les deux esquives. Le projectile classique et l’événement central peuvent venir ensuite.

**Ordre de développement recommandé pour Codex**

| Étape | Travail | Critère de réussite |
|---|---|---|
| 0. État des lieux | Lire le dépôt, les consignes, les dépendances et la procédure de lancement. | Un membre sait ouvrir la bonne version et lancer la scène de test. |
| 1. Déplacements | Petite arène, mage provisoire, caméra inclinée, marche, saut et roulade. | Le joueur distingue clairement déplacement au sol et hauteur du saut. |
| 2. Combat | Onde basse et impact vertical annoncés, points de vie et cible de test. | Les deux attaques touchent un joueur immobile. Chacune peut être évitée avec le mouvement prévu. |
| 3. Duel réseau | Un hôte et un client, dégâts, mort et réapparition. | Les deux instances s’accordent sur les touches et les éliminations. |
| 4. Progression | Monstre, gisement, récompenses de combat, XP et choix parmi trois options. | Chaque source fait progresser le joueur et le bonus choisi modifie visiblement son action. |
| 5. Manche complète | Chronomètre, score provisoire, fin et relance. Étendre le draft vers dix options. | Les deux joueurs voient le même vainqueur. Une nouvelle manche réinitialise leur progression. |
| 6. Test G5 | FFA à quatre puis cinq, puis équipes de deux. | Vérifier la lisibilité, les performances, le rythme et l’écart entre le premier et le dernier. |

Garder pour plus tard les graphismes définitifs, le catalogue étendu de personnages, le matchmaking public et les services commerciaux. L’objectif du premier essai est de savoir si les déplacements, les combats et les décisions de progression donnent envie de relancer une partie.

## 7. Arbitrages encore ouverts

1. **Identité.** Garder SpellDraft comme nom ? Retenir la carrière de cristaux et les prospecteurs-mages ?
2. **Contrôles.** Comment viser et se déplacer ? Quelle inclinaison de caméra ? Peut-on lancer un sort pendant un saut ou une roulade ?
3. **Draft.** Quels sorts au départ ? Quand déclencher les choix ? Que se passe-t-il si le joueur ne choisit pas immédiatement ?
4. **Économie.** Une jauge d’XP unique suffit-elle ou faut-il en plus un stock de minerai à dépenser ? Que perd-on précisément en mourant ?
5. **Victoire.** Les objectifs donnent-ils directement des points ? Quels critères de départage et quelle durée selon le mode ?
6. **Équipes.** Les alliés peuvent-ils se toucher ? Les gains sont-ils individuels ou partagés ? Le duel nécessite-t-il une carte plus petite ?
7. **Organisation.** Qui valide les changements communs ? Quelle version de Godot utiliser ? Quels outils sont déjà configurés et accessibles à chacun ?

## 8. Consigne de reprise à donner à Codex

> Lis ce brief et les instructions du dépôt G5. Réponds en français pour une équipe débutante. Commence par identifier ce qui existe et ce qui fonctionne déjà. Indique le prochain petit résultat jouable que tu proposes, les fichiers concernés et comment nous pourrons le tester. Préserve les travaux des autres membres. Traite les pistes discutées comme des hypothèses et signale les choix provisoires. Si la tâche demandée est de commencer le prototype sur un dépôt neuf, limite la première intervention à une arène de test avec caméra inclinée, déplacement, saut et roulade. Si le projet est déjà plus avancé, repars du premier critère encore non satisfait. Termine par les commandes ou clics exacts pour lancer le résultat, les contrôles, les tests réellement effectués et les limites restantes.
