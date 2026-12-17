# SpellDraft V2.1 • La carrière

Objectif du chacun pour soi à cinq : être le dernier mage en vie. Chacun a trois vies et garde ses améliorations après une mort.

## Ouvrir la partie

1. Décompresser toute l’archive dans un dossier local. Utiliser Godot 4.8 standard.
2. Sur Windows, si Godot est installé avec WinGet, double-cliquer sur `Lancer-SpellDraft.cmd`. Pour installer cette version, utiliser `winget install -e --id GodotEngine.GodotEngine --version 4.8 --source winget`.
3. Sur une autre installation, dans le gestionnaire de projets Godot, cliquer sur **Importer**, sélectionner `game/project.godot`, ouvrir le projet et appuyer sur **F5**.

## Première manche avec quatre bots

Choisis **Faille** puis **Jouer avec 4 bots**. Sur la minicarte, les points bleus représentent les minerais et les groupes rouges les monstres. Un minerai et deux monstres donnent ensemble les 100 XP du premier choix. Un filon doré apparaît au centre après 45 secondes.

- Bouge avec ZQSD, WASD ou les flèches. Maintiens Maj pour marcher.
- Vise à la souris. Maintiens le clic gauche pour répéter ton attaque.
- Saute avec Espace au-dessus des attaques basses. Roule avec E ou le clic droit sous les tirs. Sors des cercles annoncés avant les impacts verticaux.
- Maintiens F près d’un cristal pour l’extraire. Un coup reçu interrompt la récolte.
- Clique sur une carte ou presse 1, 2, 3 ou 4. T masque et rouvre les cartes. Le combat continue pendant le choix.
- Ajoute jusqu’à deux sorts automatiques. Survole le nom d’un sort pour découvrir son évolution.
- Affiche la carte avec C et maintiens Tab pour voir les résultats. Après élimination, V change le mage suivi. F11 bascule le plein écran. Échap ouvre le menu.

## Jouer à cinq sur un réseau privé

Utilisez tous la même version. L’un de vous héberge la partie. Les quatre autres ont besoin de son adresse IPv4 privée, par exemple celle donnée par `tailscale ip -4` sur le PC hôte.

1. L’hôte choisit son attaque et les sources d’XP, puis **Partie en réseau → Héberger**.
2. Les quatre autres choisissent leur attaque, puis **Partie en réseau**. Chacun saisit l’adresse de l’hôte et clique sur **Rejoindre**.
3. Quand cinq mages sont prêts, la manche démarre après trois secondes. L’hôte arbitre les actions. Un bot remplace un invité qui part. Si l’hôte quitte, le salon ferme. La partie en réseau continue même si un joueur ouvre son menu.

Le salon utilise UDP 24721 sans mot de passe. Réservez-le à un réseau privé de confiance. Il n’est pas destiné à une exposition publique. Pour une nouvelle manche à cinq, revenez au menu et recréez le salon.
