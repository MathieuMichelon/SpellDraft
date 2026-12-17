# G5 · SpellDraft

SpellDraft V2.1 est un prototype d’arène 3D pour cinq mages. Choisis Faille, Gantelet, Palet ou Rayon, puis **Jouer avec 4 bots** pour une manche immédiate ou **Partie en réseau** pour réunir cinq personnes.

Chaque mage dispose de trois vies. Le dernier en lice gagne. À dix minutes, les vies, les éliminations puis l’XP départagent les survivants. À égalité exacte, la victoire est partagée.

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
| Réduire ou rouvrir les cartes | T |
| Examiner une évolution | Survoler le nom du sort à gauche |
| Plan de l’arène | C |
| Classement | Maintenir Tab |
| Changer de mage après élimination | V |
| Menu et aide | Échap ou bouton de pause. En réseau, la partie continue |
| Plein écran | F11 |

### Essai en une minute

Prends Faille. Sur le plan, suis les points bleus des gisements ou les groupes rouges des monstres. Un minerai donne 50 XP, chaque monstre 25 XP et chaque élimination adverse 100 XP. Mine un cristal et bats deux monstres pour obtenir un choix. Le filon doré au centre apparaît à 45 secondes.

Les cartes laissent le temps s’écouler. Deux sorts automatiques peuvent compléter ton attaque. Un sort au niveau 6 évolue dès que tu possèdes la statistique associée. La mort conserve tes choix et l’XP. Après 4 secondes, tu reviens avec 2 secondes de protection, annulées par une attaque ou une extraction.

Saute par-dessus une crête basse, roule sous un tir et sors des disques qui se remplissent. La mobilité conserve les valeurs du prototype original, dont la course à 6,35 m/s et la recharge de roulade de 1,15 s. Le terrain d’entraînement d’origine reste disponible dans Godot en ouvrant `game/arena.tscn` puis F6.

## À cinq sur un réseau privé

1. Utiliser la même version du projet sur les cinq PC. L’hôte choisit son attaque et les sources d’XP, puis **Partie en réseau → Héberger**.
2. Les quatre autres choisissent leur attaque, ouvrent **Partie en réseau**, saisissent l’IPv4 privée de l’hôte (par exemple son adresse Tailscale), puis cliquent sur **Rejoindre**. Chacune de ces actions vaut validation du choix. À cinq, le décompte démarre.
3. Le jeu utilise ENet en UDP sur le port 24721. Réserver les essais aux membres autorisés du réseau privé. Il n’y a ni mot de passe de salon ni reconnexion en cours de manche. Un bot remplace un client déconnecté. Le départ de l’hôte ferme le salon. Revenir au menu pour ouvrir une nouvelle partie.

## Repères pour les tests

Le compte rendu de la dernière manche locale ou hébergée se trouve dans `%APPDATA%\Godot\app_userdata\SpellDraft\derniere_manche.json`. Il indique la durée, le premier choix, le niveau du premier duel, la part d’XP issue des éliminations adverses, le temps spectateur et les morts dans les dix secondes après retour. Les identifiants internes commencent à 0, les numéros affichés à 1.

Voir le [cahier des charges V2.1](docs/ffa.md), le [plan](docs/plan.png) et le [catalogue](game/SpellDraft_V21.json). Les paramètres sont provisoires. Les essais à cinq humains restent nécessaires pour juger la latence et l’équilibrage.

Avec Godot 4.8 dans le terminal, lancer depuis la racine du projet les commandes suivantes. Le dernier test simule trois manches supplémentaires avec les deux sources de récolte puis chacune isolée.

```powershell
godot_console --headless --path game --script res://tests/mobility.gd
godot_console --headless --path game --script res://tests/round.gd
godot_console --headless --path game --script res://tests/combat.gd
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
