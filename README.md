# G5 · SpellDraft

Nous sommes cinq amis en phase de conception. SpellDraft est le nom de travail d’un jeu d’arène 3D sur PC. Ce premier prototype solo permet de tester les déplacements dans une carrière de cristaux. Le décor et les commandes sont provisoires. Les combats, la progression et le réseau restent à développer.

**Pour jouer sur un poste déjà équipé**, double-cliquer sur [Lancer-SpellDraft.cmd](Lancer-SpellDraft.cmd). Pour ouvrir le projet dans Godot 4.8, utiliser `Ouvrir-Godot.cmd` puis appuyer sur F5.

| Action | Commande |
| --- | --- |
| Courir | ZQSD, WASD ou flèches |
| Marcher | Maintenir Maj en se déplaçant |
| Sauter | Espace |
| Rouler | E ou clic droit, dans la direction du mouvement ou du regard |
| Revenir au centre | R |
| Pause et aide | Échap ou bouton de pause |
| Plein écran | F11 |

### Essai en une minute

Courir en diagonale puis sauter. Le cercle turquoise doit rester au sol à la verticale du mage. Essayer de rouler en l’air, puis au sol. La roulade se déclenche au sol et la jauge se recharge en 1,15 seconde. Longer le bord et revenir au centre avec R.

Pour les vérifications automatiques depuis la racine du dépôt, exécuter `godot_console --headless --path game --script res://tests/mobility.gd` avec Godot 4.8 disponible dans le terminal.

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

Consulter [le guide de coordination et de connexion](docs/equipe.md) avant le premier essai à plusieurs. Pour l’instant, chacun peut tester les déplacements sur son poste et comparer son ressenti avec le groupe.
