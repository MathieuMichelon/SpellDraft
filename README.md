# G5 · SpellDraft

**Prototype V4.0 • La Carrière**

Choisis ta classe et **trois cartes parmi huit**. À cinq dans la Carrière, le dernier en vie gagne une couronne. Après cinq rounds, le joueur qui a le plus de couronnes remporte la partie. Les éliminations puis l’XP totale départagent les égalités. Une égalité parfaite partage la victoire.

**Pour jouer sur un poste déjà équipé**, double-cliquer sur [Lancer-SpellDraft.cmd](Lancer-SpellDraft.cmd). Pour ouvrir le projet dans Godot 4.8, utiliser `Ouvrir-Godot.cmd` puis appuyer sur F5.

| Action | Commande |
| --- | --- |
| Courir | ZQSD, WASD ou flèches |
| Marcher | Maintenir Maj en se déplaçant |
| Sauter | Espace |
| Rouler | E ou clic droit, dans la direction du mouvement ou du regard |
| Attaque principale | Viser à la souris et maintenir le clic gauche |
| Extraire | Maintenir F près du cristal |
| Choisir une carte | Cliquer ou utiliser les touches 1 à 4 |
| Confirmer le prochain round | Entrée |
| Examiner une évolution | Survoler le nom du sort à gauche |
| Plan de l’arène | C |
| Classement | Maintenir Tab |
| Changer de mage après élimination | V |
| Menu et aide | Échap ou bouton de pause. En réseau, la partie continue |
| Plein écran | F11 |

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

## Première partie

Choisis **Arcaniste → Choisir mes 3 améliorations → Suggestion → Jouer avec 4 bots**. Clique de nouveau sur une carte pour la retirer avant le départ. Sur le plan, suis les points bleus des gisements ou les groupes rouges des monstres. Un minerai donne 50 XP, chaque monstre 25 XP et chaque élimination adverse 100 XP. Mine un cristal et bats deux monstres pour obtenir un choix. Le filon doré au centre apparaît à 45 secondes.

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

Saute par-dessus une crête basse, roule sous un tir et sors des disques qui se remplissent. La mobilité conserve les valeurs du prototype original, dont la course à 6,35 m/s et la recharge de roulade de 1,15 s. Le terrain d’entraînement d’origine reste disponible dans Godot en ouvrant `game/arena.tscn` puis F6.

## À cinq sur un réseau privé

1. Utiliser la V4 sur les cinq PC. Les échanges réseau ont changé depuis la V3. L’hôte choisit sa classe, ses trois cartes et les sources d’XP, puis **Partie en réseau → Héberger**.
2. Les quatre autres choisissent leur classe et leurs trois cartes, ouvrent **Partie en réseau**, saisissent l’IPv4 privée de l’hôte (par exemple son adresse Tailscale), puis cliquent sur **Rejoindre**. Chacune de ces actions vaut validation du choix. À cinq, le décompte démarre.
3. Le jeu utilise ENet en UDP sur le port 24721. Réserver les essais aux membres autorisés du réseau privé. Il n’y a ni mot de passe de salon ni reconnexion en cours de manche. Un bot remplace un client déconnecté. Le départ de l’hôte ferme le salon. Revenir au menu pour ouvrir une nouvelle partie.

## Repères pour les tests

Sur le poste hôte ou en solo, `%APPDATA%\Godot\app_userdata\SpellDraft\derniere_manche.json` contient les durées, les gagnants, les niveaux, les sorts et le temps passé en spectateur. Les identifiants internes commencent à 0, les numéros affichés à 1.

Les [règles de partie et les sorts](game/SpellDraft_V4.json) et les [classes et sélections initiales](game/ffa/classes.gd) décrivent la version jouable. Le [brief V2.1](docs/ffa.md) et son [plan](docs/plan.png) documentent la V2.1. Le catalogue V4 augmente les dégâts de base des onze sorts de 21 à 40 % et raccourcit leur intervalle. Les runes, la charge des ultimes et ces valeurs sont des réglages d’essai. Les animations sont calculées dans `mage.gd` et `ffa/spell_fx.gd`. Les bruitages viennent de `ffa/sounds.gd`. L’hôte calcule les coups et les clients affichent les effets à partir de ces résultats. À vérifier entre amis, en particulier le temps passé à attendre après une élimination précoce et l’avantage du Guerrier contre les monstres.

Avec Godot 4.8 dans le terminal, lancer depuis la racine du projet les commandes suivantes. Le dernier test simule trois parties de cinq rounds avec les deux sources de récolte puis chacune isolée.

```powershell
godot_console --headless --path game --script res://tests/mobility.gd
godot_console --headless --path game --script res://tests/round.gd
godot_console --headless --path game --script res://tests/combat.gd
godot_console --headless --path game --script res://tests/ultimes.gd
godot_console --headless --path game --script res://tests/ffa.gd --fixed-fps 60 -- --long
```

## Rejoindre le projet sur Windows

1. Obtenir l’accès au [dépôt privé](https://github.com/MathieuMichelon/SpellDraft) auprès de son propriétaire. Chaque membre utilise son propre compte GitHub.
2. Installer Git pour Windows et Godot 4.8 standard. Les commandes suivantes fonctionnent dans un terminal Windows équipé de WinGet.

   ```powershell
   winget install -e --id Git.Git --source winget
   winget install -e --id GodotEngine.GodotEngine --version 4.8 --source winget
   ```

3. Ouvrir un nouveau terminal dans un dossier local hors Drive et OneDrive. Récupérer le projet une seule fois et se connecter à GitHub si demandé.

   ```powershell
   git clone https://github.com/MathieuMichelon/SpellDraft.git
   cd SpellDraft
   ```

4. Dans le dossier obtenu, double-cliquer sur `Configurer-Git.cmd` une fois par copie. Cela active le blocage local des envois directs sur main et empêche les fusions automatiques lors des mises à jour. Pour une première contribution, vérifier le nom et l’adresse de commit dans Git, de préférence avec l’adresse masquée proposée par GitHub.
5. Ouvrir `Ouvrir-Godot.cmd` ou choisir **Importer** dans Godot et sélectionner [game/project.godot](game/project.godot). La version commune est dans [.godot-version](.godot-version). Le rendu Compatibilité est un réglage initial modifiable.

## Retrouver les informations

| Besoin | Où aller |
| --- | --- |
| Lire le contexte sans accès à Drive | [Brief des 15 et 16 décembre](docs/brief.md) |
| Discuter de l’identité et consigner un accord | [Vision et décisions](https://docs.google.com/document/d/1xjcpDhGvGlN53GSjspKYGC82Ze3v17g4aL7V7YZYc9M/edit?usp=drivesdk) |
| Déposer une référence ou une idée | [Dossier SpellDraft](https://drive.google.com/drive/folders/1YEzhafyfUcGyx7fc-RfDDuuV_VRU1ZNO) |
| Comparer des valeurs d’essai | [Équilibrage](https://docs.google.com/spreadsheets/d/1ACK_39N-TXrdp23HesDUb7eAtaOBmNSiTEMWZv-DoJ4/edit?usp=drivesdk) |
| Préparer une séance | [Modèle de compte rendu à dupliquer](https://docs.google.com/document/d/1cuPK3v0LP6_VNiO6vBlLUvYoKoN_VY7jA40bYg3pwcM/edit?usp=drivesdk) |
| Décrire une tâche ou une anomalie | [Issues GitHub](https://github.com/MathieuMichelon/SpellDraft/issues/new/choose) |
| Faire travailler une IA | [Consignes communes](AGENTS.md) |

Drive et GitHub ont des accès distincts. Le brief est une photographie des discussions initiales. Reporter les nouvelles décisions retenues dans le dépôt. Conserver les hypothèses dans Drive et les valeurs d’essai dans Sheets.

## Travailler à plusieurs

Consulter [le guide de coordination et de connexion](docs/equipe.md) avant le premier essai à plusieurs. Vérifier que chacun lance la même révision avant de comparer les résultats.
