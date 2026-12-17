# Guide de l’équipe G5

## Préparer les accès

Le propriétaire invite chaque membre séparément au dépôt GitHub privé et au seul dossier SpellDraft de Drive. Vérifier avec chaque membre que le dépôt s’ouvre et que le document de conception est accessible. Ne pas partager le compte propriétaire. L’accès à un outil ne donne aucun droit dans les autres.

Pour Discord, prévoir un salon de discussion, un fil de coordination des tâches et un vocal de test. L’équipe peut utiliser un serveur existant. Reporter les décisions dans le document commun pour pouvoir les retrouver.

## Proposer une modification

1. Dans GitHub, ouvrir **Issues → New issue**. Choisir le modèle de tâche ou d’anomalie. Indiquer un résultat observable et les étapes pour le contrôler.
2. Annoncer dans le fil de coordination qui travaille sur quels fichiers. Si deux tâches touchent la même scène, choisir leur ordre avant de les confier aux IA.
3. Demander à l’IA de lire AGENTS.md et de vérifier `git status`. S’il reste des modifications, les préserver et clarifier à quelle tâche elles appartiennent avant de changer de branche.
4. Sur une copie propre, partir de la version commune. Adapter le numéro et le nom de branche à la tâche.

   ```powershell
   git switch main
   git pull --ff-only
   git switch -c codex/12-documentation
   ```

5. Tester le résultat, vérifier les fichiers modifiés et enregistrer seulement ceux de la tâche. Envoyer la branche avec `git push -u origin HEAD` depuis la branche dédiée. Ouvrir une pull request sur GitHub et décrire le test.
6. Faire relire et valider par un autre membre avant fusion sur GitHub. L’équipe doit encore désigner les personnes chargées des validations. Les autres membres reviennent sur main et utilisent `git pull --ff-only` sur leur copie propre.

Le blocage local installé par Configurer-Git.cmd s’applique aux envois Git de cette copie. Il ne contrôle ni les modifications faites sur le site GitHub ni les autres clones. Vérifier son activation avec `git config --local --get core.hooksPath`. La réponse attendue est `.githooks`.

## Préparer une connexion entre amis

Tailscale est facultatif pour la conception. Il permet aux cinq PC de se rejoindre sur un réseau privé.

1. Choisir un réseau personnel dédié aux essais. Vérifier le compte et les machines visibles dans [l’administration Tailscale](https://login.tailscale.com/admin/machines) avant d’inviter quiconque. Garder les machines professionnelles et les autres réseaux à l’écart. Définir les droits d’accès avant les invitations.
2. Chaque volontaire installe le client avec `winget install -e --id Tailscale.Tailscale --source winget`, puis se connecte avec son compte personnel et accepte l’invitation du propriétaire.
3. Sur deux PC autorisés, ouvrir un nouveau terminal et exécuter `tailscale status`. Vérifier que chacun voit la machine de l’autre. Exécuter `tailscale ping NOM-DU-PC` en remplaçant le dernier mot par le nom affiché du second PC. Refaire le test dans l’autre sens.
4. Consigner le résultat dans une copie du modèle de test, sans adresse privée ni invitation. Une réponse confirme la liaison Tailscale. Pour vérifier le jeu, suivre ensuite [le guide du salon](../JOUER.md) et comparer les vies, les éliminations et le classement sur les cinq postes.

Aucun port de jeu ni redirection de routeur ne sont nécessaires pour ce contrôle. Vérifier les [conditions de l’offre personnelle](https://tailscale.com/pricing) avant d’inviter le groupe.
