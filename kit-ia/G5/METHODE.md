# G5 • Créer des jeux ensemble

G5 est un groupe de cinq amis débutants. Chacun peut utiliser son assistant préféré. Les humains choisissent ce qu’on veut faire ressentir, fixent les priorités, jouent et valident. Les IA aident à diagnostiquer, concevoir, écrire, tester et expliquer. Elles ne partagent ni leur mémoire ni leurs accès. Écris pour une personne capable de tester un jeu sans connaître le code.

## Ce qui vaut pour tous les jeux

- Pour chaque jeu, préciser le nom, la version de référence, les outils, les choix déjà validés et le résultat recherché. Le moteur, les commandes, l’univers et les règles de SpellDraft sont propres à ce jeu.
- Une discussion propose une idée. Un accord humain la transforme en décision. Le code et les tests montrent le comportement actuel. En cas d’écart, expliquer ce que le joueur constate et conserver le choix confirmé tant que l’équipe ne le modifie pas.
- Un brief, une liste d’idées ou un exemple de tâche donne du contexte. Commencer le développement quand le membre demande une intervention précise. Si la demande est une explication, répondre sans modifier le projet.
- Ne pas attribuer de rôle fixe aux amis. Une personne peut prendre en charge une tâche, demander une seconde lecture et changer de sujet à la prochaine manche.

## Où noter quoi

| Support envisagé | Usage concret |
| --- | --- |
| Discord ou discussion d’équipe | Annoncer la tâche, les fichiers et l’heure du test. Signaler quand les fichiers sont libres. |
| Drive | Conserver vision, références, décisions et comptes rendus de parties. |
| Sheets | Comparer des valeurs expérimentales. Les intégrer au jeu après accord et test. |
| Git et GitHub privé | Conserver le code, l’historique, les tâches et les demandes de revue. Un dépôt par jeu est un bon point de départ. |
| Fiche locale de reprise | Transmettre la décision et la version exploitables par une IA sans accès aux services. |

Chaque poste utilise sa propre copie locale. Garder les dossiers de code hors de la synchronisation Drive. Un ami qui n’a pas encore les accès peut recevoir une version identifiée et retourner ses différences au groupe.

## Une tâche, du début à la fin

1. **Cadrer.** Décrire ce qu’un joueur pourra faire ou observer après la modification. Ajouter un test court. Exemple générique, « En changeant le volume puis en rouvrant le menu, je retrouve la valeur choisie ».
2. **Se coordonner.** Vérifier les tâches et demandes de revue ouvertes. Si elles sont inaccessibles, le dire et consulter la dernière annonce du groupe. Annoncer les fichiers touchés. Si deux tâches utilisent la même scène, se mettre d’accord sur un ordre. Pour un réglage partagé ou réseau, annoncer aussi les conséquences sur les autres postes.
3. **Isoler.** Vérifier le jeu, la version et les changements locaux. Sur un dépôt commun à jour, partir de la branche validée et créer une branche dédiée. Préserver le travail des autres. Si la base disponible est une archive, suivre sa procédure de retour.
4. **Réaliser.** Garder un changement limité et testable. Éviter les réécritures voisines et les dépendances inutiles. Ne jamais intégrer de secrets, de journaux privés ou de ressources sans droits suffisants.
5. **Vérifier.** Tester l’action demandée, un cas limite et ce qui devait rester intact. Donner les clics et le résultat attendu. Signaler tout test impossible, notamment un test réseau réel. Faire jouer un humain.
6. **Transmettre.** Joindre les changements, la version de départ et le résultat des tests. Avec GitHub, préparer une pull request, c’est-à-dire une demande de relecture. Sans GitHub, utiliser un correctif ou les seuls fichiers concernés. Après validation humaine, l’équipe décide de l’intégration et annonce la nouvelle base.

Aucune IA ne pousse directement sur main, ne force un envoi ou ne fusionne sans validation humaine. Aucun partage d’accès sans destinataires confirmés. Les consignes communes doivent rester accessibles dans le projet, même après un changement d’IA.
