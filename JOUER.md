# SpellDraft V4.0 • La Carrière

Choisis ta classe et **trois cartes parmi huit**. À cinq dans la Carrière, le dernier en vie gagne une couronne. Après cinq rounds, le joueur qui a le plus de couronnes remporte la partie. Les éliminations puis l’XP totale départagent les égalités. Une égalité parfaite partage la victoire.

## Ouvrir la partie

1. Décompresser toute l’archive dans un dossier local. Utiliser Godot 4.8 standard.
2. Sur Windows, si Godot est installé avec WinGet, double-cliquer sur `Lancer-SpellDraft.cmd`. Pour installer cette version, utiliser `winget install -e --id GodotEngine.GodotEngine --version 4.8 --source winget`.
3. Sur une autre installation, dans le gestionnaire de projets Godot, cliquer sur **Importer**, sélectionner `game/project.godot`, ouvrir le projet et appuyer sur **F5**.

## Essayer les cinq ultimes

Dans **Choisir mes 3 améliorations**, sélectionne **Suggestion → Essai libre**. Les quatre cibles reviennent au centre après trois secondes sans dégâts et récupèrent leurs PV. Essaie le clic gauche puis **R**. L’ultime se recharge en 2,5 s dans ce mode. **T** passe à la classe suivante, **H** masque ou réaffiche l’interface et **Échap → Retour au menu** permet de refaire tes choix. En revenant à ta classe avec T, tu retrouves tes trois cartes de départ.

En combat, la jauge de **R** commence à 60 % à chaque round. Elle gagne 4,5 points par seconde et monte aussi quand tu touches un adversaire ou un monstre. Attends que la jauge affiche **PRÊT**. Pour le détail des cartes, survole les icônes sous tes sorts. **M** coupe ou rétablit le son. **I** réduit les lueurs et désactive les secousses de caméra et les flashs d’éclairage.

| Classe | Ultime sur R | Trois cartes à essayer |
| --- | --- | --- |
| Arcaniste | **Cataclysme** fait tomber cinq météores en croix sur l’ennemi le plus proche à 19 m. Sans cible, vise la direction de la pluie. | Pluie astrale, Prisme brisé, Météore |
| Guerrier | **Danse du feu** frappe trois fois tout autour de toi. Avance au milieu du groupe. | Lame solaire, Tourbillon, Nova |
| Assassin | **Étoile noire** envoie deux éventails de rayons. Vise au moment d’appuyer sur R. | Trident noir, Double obscur, Pas fantôme |
| Bastion | **Dôme polaire** réduit les dégâts des attaques pendant 4 s et émet trois vagues. | Séisme, Mur de glace, Aura de braise |
| Rôdeur | **Ouragan** tire trois salves circulaires de huit palets. Essaie près des piliers pour multiplier les rebonds. | Fragmentation, Vents jumeaux, Pluie de lames |

Les deux cartes corail de chaque classe sont des runes uniques. Si tu en laisses une, elle peut revenir entre les rounds. Six autres runes peuvent apparaître à partir du premier niveau gagné. **Paratonnerre** foudroie un voisin, **Dernier éclat** fait exploser tes victimes, **Chute de titan** crée une onde à l’atterrissage, **Zéro absolu** ralentit les cibles, **Surcharge** amplifie l’ultime et **Phénix** te sauve d’un coup fatal une fois par round. Aucune rune ne consomme d’emplacement de sort automatique.

## Première partie avec quatre bots

Choisis **Arcaniste → Choisir mes 3 améliorations → Suggestion → Jouer avec 4 bots**. Pour personnaliser ta sélection, clique sur une carte déjà choisie pour la retirer, puis sur sa remplaçante.

| Classe | PV de base | Attaque et talent |
| --- | ---: | --- |
| Arcaniste | 120 | Faille lance deux fronts de plus toutes les trois attaques. |
| Guerrier | 135 | Gantelet rend 5 PV par frappe réussie, même si tu touches plusieurs ennemis. |
| Assassin | 100 | Lance Rayon dans les deux secondes après une roulade pour garantir un critique. |
| Bastion | 160 | Égide repousse à 360°. Le tank réduit les dégâts des attaques de 10 %. |
| Rôdeur | 115 | Palet rebondit une fois de plus et inflige 30 % de dégâts supplémentaires après rebond. |

Un round dure **deux minutes au maximum**. Dès 30 secondes, le cercle se referme. Reste à l’intérieur pour éviter les dégâts. Si tu es éliminé, utilise **V** pour suivre les survivants. Au chrono, les PV restants, les éliminations du round puis l’XP du round départagent les survivants. Si les derniers joueurs tombent ensemble, chacun reçoit une couronne.

**100 XP = un niveau = un choix entre deux rounds**, jusqu’au niveau 30. Par exemple, avec 250 XP depuis le départ, tu choisis deux cartes et gardes 50 XP. Tu peux dépenser tes choix même après une élimination. Jusqu’à deux sorts automatiques peuvent compléter ton attaque. Un sort au niveau 6 évolue si tu possèdes aussi l’attribut indiqué.

Valide avec **Prêt** ou **Entrée**, même sans carte à dépenser. En solo, prends tout ton temps. En réseau, les choix restants sont automatiques après 45 secondes. Tout le monde repart à pleine santé avec ses cartes et son XP. Au cinquième round, l’XP compte encore pour le classement.

## Dans l’arène

Sur la minicarte, les points bleus représentent les minerais et les groupes rouges les monstres. Un minerai et deux monstres donnent ensemble les 100 XP du premier choix. Un filon doré apparaît au centre après 45 secondes.

- Bouge avec ZQSD, WASD ou les flèches. Maintiens Maj pour marcher.
- Vise à la souris. Maintiens le clic gauche pour répéter ton attaque.
- Saute avec Espace au-dessus des attaques basses. Roule avec E ou le clic droit sous les tirs. Sors des cercles annoncés avant les impacts verticaux.
- Maintiens F près d’un cristal pour l’extraire. Un coup reçu interrompt la récolte.
- Entre les rounds, clique sur une carte ou presse 1, 2, 3 ou 4. Tu disposes de deux relances pour toute la partie.
- Ajoute jusqu’à deux sorts automatiques. Survole le nom d’un sort pour découvrir son évolution.
- Affiche la carte avec C et maintiens Tab pour voir les résultats. Après élimination, V change le mage suivi. F11 bascule le plein écran. Échap ouvre le menu.

## Jouer à cinq sur un réseau privé

Utilisez tous la V4. La V3 est incompatible avec cette version. L’un de vous héberge la partie. Les quatre autres ont besoin de son adresse IPv4 privée, par exemple celle donnée par `tailscale ip -4` sur le PC hôte.

1. L’hôte choisit sa classe, ses trois cartes et les sources d’XP, puis **Partie en réseau → Héberger**.
2. Les quatre autres choisissent leur classe et leurs trois cartes, puis **Partie en réseau**. Chacun saisit l’adresse de l’hôte et clique sur **Rejoindre**.
3. Quand cinq mages sont prêts, la manche démarre après trois secondes. L’hôte arbitre les actions. Un bot remplace un invité qui part. Si l’hôte quitte, le salon ferme. La partie en réseau continue même si un joueur ouvre son menu.

Le salon utilise UDP 24721 sans mot de passe. Réservez-le à un réseau privé de confiance. Il n’est pas destiné à une exposition publique. Pour une nouvelle partie à cinq, revenez au menu et recréez le salon.
