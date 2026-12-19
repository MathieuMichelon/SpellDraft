# Maintenir le kit d’accueil G5

**Demande de revue locale** — Vérifier que les fichiers à transmettre permettent à un nouveau membre d’ouvrir SpellDraft, de situer une tâche et de proposer un correctif. Le code du jeu et la configuration réseau n’ont pas été modifiés pour ce kit.

## Livrables

- `exports/G5-Kit-IA-SpellDraft-2.1.zip` pour une IA qui travaille dans un dossier et pour les personnes qui veulent jouer.
- `exports/G5-Contexte-IA.md` pour une conversation sans accès au dossier. Le même texte est dans `CONTEXTE_IA.md` à la racine du ZIP.

## Fabriquer une nouvelle copie

Depuis la racine du dépôt, exécuter `python kit-ia/assembler.py` avec Python 3 et Git. Le script lit la révision identifiée dans REV et les guides de ce dossier. Il écrit les deux livrables dans exports, dossier ignoré par Git. Il ne publie rien.

Pour une autre version, revoir le commit de référence, les noms de version, la sélection des fichiers, le guide de reprise, les commandes de retour et les tests. La génération est volontairement liée à un commit précis pour éviter d’inclure du travail local inachevé. Pour un autre jeu, reprendre la méthode, les modèles et la fiche de départ de G5, puis rédiger un contexte propre à ce jeu.

## Résultat de la vérification pour a76dff7

- Contrôle de l’intégrité du ZIP, des liens locaux et de la correspondance des sources au jeu.
- Extraction dans un dossier temporaire, création d’une référence Git indépendante et vérification d’un correctif fictif de menu par `git apply --check` sur la branche de départ, sans application.
- Godot 4.8 standard, exécutions sans fenêtre des suites mobility, round, combat et ffa depuis la copie extraite. Vérification du statut Git propre après tests.
- La compatibilité avec chaque IA du groupe et la partie à cinq PC restent à vérifier. Le kit ne donne pas les accès GitHub ou Drive.

## Vérification humaine

Décompresser l’archive dans un dossier vierge. Ouvrir `00-LIRE-ICI.md`, copier le message de prise en main dans une nouvelle conversation et vérifier que l’assistant identifie la V2.1 sans agir sur une tâche fictive. Dans Godot 4.8, importer `SpellDraft/game/project.godot`, puis F5, Faille et Jouer avec 4 bots. Vérifier la lisibilité des chemins et la facilité de retour d’une modification avant de valider le kit.
