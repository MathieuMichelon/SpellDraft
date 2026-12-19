# SpellDraft • Reprise de la V2.1

**Base du kit** — Godot 4.8 standard, GDScript, rendu Compatibilité, partie à cinq. Le code est celui de la révision `a76dff7927bb18e0cb486ba270055507fb25952e`, branche locale `codex/carriere-ffa`. Le ZIP contient les sources sans historique Git. Son guide d’accueil est adapté pour fonctionner sans accès privé. Une fois la version commune mise à jour, vérifier ce qui a changé avant toute contribution.

## Ce que l’on veut faire ressentir

Cinq mages s’affrontent dans une carrière de cristaux. Chacun arbitre entre une récolte exposée, un camp de monstres et un duel. Les choix de cartes changent progressivement la manière de jouer. Quand un joueur perd une vie, il doit comprendre quelle attaque l’a touché, comment il aurait pu l’éviter et ce qu’il aimerait essayer au prochain niveau.

**À conserver pour le moment.** Le groupe est parti du premier prototype. Mathieu a demandé de conserver le mouvement du personnage et la direction graphique existante. Garder la silhouette du mage au grand chapeau, les cristaux, la pierre bleue, les détails dorés, la caméra inclinée et le repère au sol. La marche est à 3,25 m/s, la course à 6,35 m/s, la roulade dure 0,34 s et sa recharge de base est de 1,15 s. Le saut utilise une impulsion de 8,6 et une gravité de 22. Ces valeurs viennent de `game/mage.gd` et priment sur les propositions de déplacement du brief et le champ global `move_speed` du JSON.

## Ce qui fonctionne dans cette version

- Le menu propose Faille, Gantelet, Palet et Rayon. Une manche réunit un humain et quatre bots ou cinq humains sur un réseau privé. L’hôte valide les actions. Une session réseau attend cinq joueurs. Un bot remplace un invité parti. La fermeture de l’hôte met fin à la session.
- Le pentagone compte cinq départs, dix piliers, dix gisements et dix camps de trois monstres. Le filon central apparaît à 45 secondes. Les minerais et les monstres sont activables séparément.
- Trois vies par mage. Retour après 4 secondes puis protection pendant 2 secondes, interrompue par une attaque volontaire ou une extraction. Le dernier mage en lice gagne. À 10 minutes, le départage se fait sur les vies, les éliminations puis l’XP totale. Les ex æquo exacts partagent la victoire.
- Un monstre vaut 25 XP, un minerai 50, une élimination adverse ou le filon central 100. Tous les 100 XP, un choix est mis en attente jusqu’au niveau 30. La manche continue pendant les choix. On garde sa progression après une mort.
- Le catalogue contient 4 attaques principales, 6 sorts automatiques, 40 cartes de sort et 16 statistiques communes. Une attaque principale et deux emplacements automatiques au maximum. Trois cartes par offre, quatre avec Fortune, deux relances par manche. Un sort évolue au niveau 6 avec sa statistique associée, dans les deux ordres d’acquisition.
- Les crêtes basses s’évitent en sautant. Les tirs à hauteur de poitrine passent au-dessus du mage pendant le milieu de sa roulade. Les frappes verticales exigent de quitter le cercle. La roulade ne donne aucune invulnérabilité générale.

**Ce qui reste ouvert.** Équilibrage, lisibilité, rythme du draft, qualité du réseau sur cinq PC et identité définitive. Le duel, les équipes, Steam et un serveur dédié sont des pistes à discuter. Aucun de ces sujets n’est une tâche déjà attribuée.

## Où intervenir

Tous les chemins de cette fiche partent du dossier SpellDraft. Dans Godot, `res://` désigne le sous-dossier `game/`.

| Sujet | Premier fichier à lire | Vérification utile |
| --- | --- | --- |
| Démarrage | `game/project.godot`, puis `game/ffa/quarry.tscn` | F5 ouvre le menu FFA. L’ancienne scène `game/arena.tscn` reste un terrain de test. |
| Mouvement et modèle du mage | `game/mage.gd`, `game/shapes.gd` | Vérifier les deux scènes. Saut, repère de réception et roulade doivent rester lisibles. |
| Décor, caméra et obstacles | `game/ffa/view.gd`, `terrain.gd`, `game/arena.gd` | Comparer la vue C au plan. Vérifier aussi les collisions et les lignes de tir. |
| Commandes et réseau | `game/ffa/game.gd` | L’hôte reçoit les intentions, transmet l’état et garde les offres individuelles privées. |
| Règles de manche | `game/ffa/round.gd` | Contrôler les retours simultanés, les vies, les égalités et le chrono. |
| Bots, récolte, monstres et XP | `game/ffa/simulation.gd` | Une récompense par ressource. Tester une extraction interrompue et deux joueurs sur le même filon. |
| Dégâts et esquives | `game/ffa/combat.gd` | Vérifier hauteur, portée, obstacles et absence de double touche par phase. |
| Cartes et évolutions | `game/ffa/draft.gd`, `game/SpellDraft_V21.json` | Recalculer depuis les rangs, contrôler les plafonds et la validation unique du choix. |
| Menu, cartes, minicarte et effets | `game/ffa/interface.gd`, `effects.gd` | Vérifier la lisibilité en mouvement et le mode spectateur. |

Le catalogue contient aussi des descriptions. Modifier un texte ne change pas la physique. Exemple de chemin complet pour une attaque : `game.gd` capte la visée, `simulation.gd` orchestre la manche, `draft.gd` calcule les valeurs, `combat.gd` résout la touche, puis `effects.gd` dessine l’annonce et l’impact. Les scripts aux noms courts dans ce paragraphe se trouvent sous `game/ffa/`.

## Démarrer et vérifier

Dans Godot 4.8, importer `game/project.godot`, puis F5. Choisir Faille et Jouer avec 4 bots. Maintenir F près d’un cristal puis éliminer deux monstres au clic gauche. Vérifier que le premier choix apparaît, le réduire avec T, le rouvrir, choisir une seule carte. ZQSD ou WASD pour courir, Maj pour marcher, Espace pour sauter, E ou clic droit pour rouler. La touche C montre la carte, Tab le classement et V change le mage suivi après élimination.

Depuis SpellDraft, avec Godot 4.8 dans le PATH, adapter le nom de l’exécutable si nécessaire.

```powershell
godot_console --headless --path game --script res://tests/mobility.gd
godot_console --headless --path game --script res://tests/round.gd
godot_console --headless --path game --script res://tests/combat.gd
godot_console --headless --path game --script res://tests/ffa.gd --fixed-fps 60 -- --long
```

Lire les journaux et rechercher aussi les erreurs de script et d’assertion. Un code de sortie nul peut masquer une assertion Godot. Le test réseau `game/tests/network.gd` utilise cinq processus sur la même machine. Le premier reçoit `-- 0` après le nom du script, les quatre autres `-- 1` à `-- 4`. Cette vérification locale ne mesure pas la latence entre amis.

**Déjà testé lors du développement de cette base.** Déplacements, règles sur 100 graines de tirage, dix sorts, 60 progressions jusqu’au niveau 30, extraction concurrente, trois manches simulées et cinq instances locales. Vérifier les régressions après chaque changement. L’essai réel à cinq PC reste à faire. Pour le jeu réseau, lire JOUER.md. Le salon ENet utilise UDP 24721 sur un réseau privé de confiance, sans mot de passe ni reconnexion en cours de manche.

## Documents à interpréter

- `docs/brief.md` restitue les discussions initiales. Le jeu a évolué depuis. L’ancienne hypothèse de victoire au score et l’idée de commencer par une scène vide ne décrivent plus cette version.
- `docs/ffa.md` décrit la cible V2.1. Les commandes de la maquette et les valeurs de mobilité proposées ont été adaptées. Les contrôles actuels sont dans `JOUER.md`.
- `docs/plan.png` donne les emplacements. `game/SpellDraft_V21.json` conserve le catalogue et les coordonnées. Prendre le code testé comme référence du comportement actuel et signaler les écarts avant de les changer.
