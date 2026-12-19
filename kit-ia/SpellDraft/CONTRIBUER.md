# Rendre une modification utilisable par G5

Le kit reprend le jeu du commit `a76dff7`. Au moment de sa préparation, la branche main distante était encore au commit `cce9ed9`, avec un projet vide. Vérifie la révision actuelle avant de choisir une méthode. Cloner main à l’aveugle peut faire perdre le contexte jouable.

## Cas 1 • Travail à partir du ZIP

Le plus simple est de transmettre cette fiche à l’IA du poste. Ouvrir le dossier SpellDraft **dans une copie fraîchement extraite**. Conserver le ZIP original. Le projet peut être exécuté sans Git. Avec Git, l’IA peut produire un seul fichier de différences portable.

**Avant toute modification**, vérifier que le dossier ne fait pas partie d’un autre dépôt avec `git rev-parse --show-toplevel`. L’absence de dépôt est normale pour un ZIP. Si un dépôt est détecté, utiliser le cas 2 ou une copie propre hors de ce dépôt. Si des modifications sont déjà présentes, les garder à part et créer la référence dans une nouvelle extraction.

Dans le dossier SpellDraft propre, sans dépôt parent, copier la base dans un historique purement local. Les commandes suivantes utilisent une identité neutre uniquement pour le premier enregistrement. Aucun compte GitHub n’est requis.

```powershell
git init -b main
git add -- .
git -c user.name=G5 -c user.email=base@example.invalid commit -m "Base locale SpellDraft V2.1 a76dff7"
git tag g5-base-a76dff7
git config --local core.hooksPath .githooks
git switch -c codex/ma-tache
```

Choisir un nom de tâche explicite. Le tag marque le départ du travail pour cette copie, son identifiant Git local sera différent du commit officiel. Les fichiers d’accueil spécifiques à l’archive doivent rester en dehors du correctif de jeu. Aucun dépôt distant n’est configuré.

**Après la tâche**, contrôler `git status --short`, puis ajouter individuellement les fichiers voulus, y compris les nouveaux fichiers et leurs `.uid`. Par exemple, pour une modification qui concerne uniquement le menu, utiliser `git add -- game/ffa/interface.gd`. Vérifier les chemins et le contenu avant de produire le correctif.

```powershell
git diff --cached --stat g5-base-a76dff7
git diff --cached --check g5-base-a76dff7
git diff --cached --binary --output=../ma-tache.patch g5-base-a76dff7
```

Le fichier `ma-tache.patch` apparaît un niveau au-dessus du dossier SpellDraft. Joindre le compte rendu du modèle G5 et indiquer la référence a76dff7. Garder en local les captures brutes contenant des données privées, les clés, les identifiants, les caches et les journaux. Le correctif comprend les changements déjà enregistrés depuis le tag et ceux ajoutés à l’index. Vérifier qu’aucun fichier nécessaire n’est resté oublié.

**Sans Git**, envoyer seulement les fichiers créés ou modifiés, avec leur chemin d’origine, la liste des suppressions et un compte rendu. L’intégrateur compare ces fichiers à la révision d’origine avant toute application. Ne pas remplacer un dossier de travail complet.

## Cas 2 • Dépôt commun accessible

Vérifier l’état local, la branche commune indiquée par G5, la présence du jeu FFA et les tâches ouvertes. Récupérer les références distantes avec `git fetch origin`. Si main contient la version validée, partir de `origin/main` sur une branche dédiée. Si le jeu n’y est pas encore, utiliser le ZIP ou la branche explicitement validée par l’équipe. Ne pas mélanger le dépôt GitHub et le dépôt local créé au cas 1.

Configurer les protections locales avec `Configurer-Git.cmd` depuis une copie du dépôt. Annoncer la tâche, travailler, tester, puis préparer une demande de revue sur la bonne base. Aucun envoi direct sur main. Le partage de branche et la fusion restent soumis aux consignes du membre et du groupe.

## Pour la personne qui reçoit le correctif

Inspecter `git apply --stat chemin/ma-tache.patch` et lire le patch. Vérifier la provenance et les chemins, partir d’une branche de revue propre contenant le bon jeu, puis exécuter `git apply --check chemin/ma-tache.patch`. Si ce contrôle réussit et que la tâche est autorisée, appliquer avec `git apply chemin/ma-tache.patch`, examiner le résultat et relancer les tests. Si la base a changé, résoudre les écarts avec l’auteur sans écraser les autres modifications. Présenter le résultat à un humain avant toute fusion.
