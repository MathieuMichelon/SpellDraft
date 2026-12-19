# SpellDraft V2.1 — La carrière, arène FFA pour cinq

Document de reprise pour Codex • G5 • 17 décembre 2026

## A. Règles de la manche

**Demandes retenues.** Cinq joueurs en chacun pour soi. Arène pentagonale, un départ à chaque pointe, trois vies par joueur et retour aléatoire sur un des cinq points. Les kills rapportent de l’XP. Chaque niveau offre une amélioration à choisir. Minerais et monstres sont tous les deux présents pour les premiers tests.

**Hypothèses de prototype.** Une vie est consommée par mort, donc deux retours possibles. Le dernier joueur ayant encore une vie gagne. Compter les joueurs en attente de retour comme encore en lice. Pas de score de victoire par kill. Réglages modifiables dans match_rules du JSON. Garder les autres modes pour plus tard.

1. Attendre cinq joueurs prêts ayant chacun choisi leur attaque. L’hôte mélange les cinq points de départ sans répétition. Décompte de 3 s puis départ simultané, ressources ordinaires disponibles. La maquette saute directement au départ.
2. Traiter toutes les morts du même pas ensemble. Attribuer une récompense par victime au dernier coup mortel adverse validé. Pas d’XP pour suicide, mort contre un monstre ou décor. Retirer une vie, effacer les dangers du défunt et ses effets temporaires. Garder XP, progression du niveau, choix déjà faits, offres en attente et relances restantes.
3. À une ou deux vies restantes, revenir après 4 s à pleine vie, recharge des sorts réinitialisée, sans perte de progression. Tirage uniforme sur les cinq spawns, sauf point physiquement occupé à moins de 1,6 m. Autoriser le point précédent. En cas de retours simultanés, réserver le point déjà tiré. Réessayer au pas suivant si tous les points sont bloqués. Ne pas tirer les retours côté client.
4. Protection pendant 2 s après le retour. Marcher et esquiver restent possibles. Suspendre les effets offensifs automatiques. Lever la protection avant une attaque volontaire ou une extraction. Rendre l’état visible avec une bulle et un décompte. À la troisième mort, passer spectateur, sans interaction ni possibilité de revenir.
5. Contrôler la victoire après le lot entier. Si les derniers participants perdent leur dernière vie ensemble, les déclarer ex æquo. Pour éviter les parties bloquées, limite proposée de 10 min. Départager alors sur les vies restantes, puis les kills, puis l’XP totale acquise. Égalité exacte = victoire partagée. Au prochain départ, remettre tous les compteurs à zéro.

## B. Implantation

Utiliser le plan SpellDraft_Arene.png, fourni dans le pack. Les coordonnées complètes sont dans arena du JSON. Unité Godot de 1 m, sol Y = 0, centre (X,Z) = (0,0), nord vers −Z. Pour chaque secteur i de 0 à 4, angle de base 72° × i. À distance r et décalage d, calculer X = r sin(angle + d) et Z = −r cos(angle + d), après conversion en radians.

| Point | Distance au centre | Décalage dans chaque secteur |
|---|---:|---:|
| Sommet du pentagone | 48 m | 0° |
| Spawn | 42 m | 0° |
| Gisement extérieur et camp extérieur | 32 m | −12° et +12° |
| Gisement intérieur et camp intérieur | 21 m | +26° et +46° |
| Piliers de couverture | 16 et 29 m | 0° et +36° |
| Filon central unique | 0 m | Centre |

Le pentagone mesure environ 91,3 × 86,8 m. Les 6 m de retrait aux pointes évitent de coincer le personnage. À 6 m/s, compter 7 s en ligne droite du départ au centre et 8,2 s entre deux départs voisins, hors détours. Chaque départ propose à environ 12 m le même choix immédiat entre minerai et combat contre trois monstres. Les zones intérieures sont partagées avec le voisin. Les dix piliers de rayon 2,2 m et hauteur 3,5 m bloquent marche, projectiles et rayons. Les colonnes passent par-dessus. L’enceinte extérieure est infranchissable, même en sautant. Pas de chute mortelle dans cette version.

## C. Économie commune

| Source | XP de base | Condition et délai |
|---|---:|---|
| Kill PvP | 100 | Dès chaque mort adverse attribuée, y compris les deux premières |
| Monstre | 25 | 30 monstres, retour individuel 28 s après la mort |
| Gisement ordinaire | 50 | 10 points, retour 28 s après extraction |
| Filon central | 100 | Disponible à 45 s, puis 45 s après chaque extraction |

100 XP = un niveau. Le surplus est conservé. Un kill vaut deux minerais ou quatre monstres. Un camp complet vaut 75 XP. Un camp et un minerai donnent un choix et 25 XP d’avance. Le bonus Savoir s’applique à toutes les sources. Tant que le joueur n’est pas niveau 30, mettre en file un choix distinct pour chaque seuil franchi, sans jamais en perdre deux sur un même gain. Aucun niveau n’est donné en plus de l’XP du kill.

**Extraction.** Maintenir Interagir à 2,1 m ou moins pendant 1,2 s, ou 2,5 s au centre. Annuler à la sortie, au relâchement, à la mort ou aux dégâts. Afficher la progression aux adversaires proches et signaler le filon central 5 s avant sa disponibilité. En cas de concurrence, l’hôte accorde le filon au premier achèvement validé, identifiant le plus bas si même pas. Désactiver le nœud immédiatement.

**Monstres.** Trois par camp, triangle de rayon 1,15 m. 24 PV chacun, vitesse 3,5 m/s, détection à 6 m du monstre, poursuite limitée à 9 m du centre du camp. Cibler le joueur vivant non protégé le plus proche. À portée de 1,6 m, annoncer une frappe basse de rayon 1,6 m pendant 0,45 s puis infliger 6 dégâts. Délai de 1,5 s entre attaques. Si la cible sort, retourner au camp et reprendre tous les PV à l’arrivée. Récompenser le dernier coup. Les monstres ne bloquent pas les spawns. Un monstre à lui seul ne doit pas immobiliser le joueur.

**Attribution.** XP de kill immédiate pour que la récompense soit sensible. Pour le farm, réserver l’orbe au bénéficiaire, rayon de collecte 3 m, attribution automatique après 4 s ou au décès avant décompte des vies. Éviter les doubles crédits par identifiant de récompense. Dans la maquette, les gains sont directs. En intégration, déplacer le crédit de harvest à la collecte ou à l’expiration et garder la consommation du nœud immédiate.

## D. Intégration et essais

Le pack contient une scène autonome de mesure, un modèle logique de manche et deux scripts de test. Les actions simulées de la maquette sont décrites dans README.md. Dans le projet principal, isoler la maquette du code de production. Connecter round.gd à l’hôte, les ressources au système de combat et choices à l’interface de draft. Décrémenter choices seulement à la validation serveur de la carte. Copier le rang Savoir du build dans growth. Le JSON V2.1 conserve les dix sorts et les 56 cartes de V2. Adapter le chemin res:// si le dossier est déplacé.

Tester sur la même carte avec les deux sources, puis seulement les minerais, puis seulement les monstres. Les deux interrupteurs désactivent leurs sources, le filon central suit les minerais. Relever durée, délai du premier choix, niveau au premier duel, part de l’XP PvP, temps spectateur et morts dans les dix secondes suivant un retour. Si les morts précoces dominent, agir sur les conditions de retour ou les dégâts avant d’augmenter le nombre de vies. Les valeurs sont des hypothèses, sans simulation d’équilibrage à cinq humains.

---

# Arsenal et draft intégrés

## 1. Ce que voit le joueur

Choisir une attaque de départ, viser à la souris et maintenir le clic pour la répéter. Deux emplacements vides accueillent des sorts automatiques au fil de la partie. Le joueur peut aussi investir dans sa seule attaque. Aucune touche pour déclencher un combo. Chaque niveau offre trois cartes au choix. Les pouvoirs restent jusqu’à la fin de la manche.

**Exemple en cours de partie** — Faille niveau 3, Météore niveau 1, aucun boost.

| Fourche | Pluie | Surface |
|---|---|---|
| Faille | Météore | Tous les sorts compatibles |
| 1 → 2 fronts | 1 → 2 météores | +8 % de largeur et de rayon |
| Niveau 3 → 4 | Niveau 1 → 2 | Prépare Ressac au niveau 6 de Faille |

Chaque carte locale augmente de 1 le niveau du sort concerné. Le rang initial est 1. À partir du niveau 6 du sort, posséder un seul rang de sa stat partenaire déclenche définitivement son évolution. L’ordre ne compte pas. L’évolution est gratuite et les améliorations continuent après. Une statistique générale ne monte pas le niveau du sort. Afficher la progression à côté du sort, par exemple « Ressac • Faille 4/6 • Surface ✓ ».

**Deux formes de synergie.** La seule recette à mémoriser est sort + stat. Les associations entre sorts proviennent de leurs effets ordinaires. Nova pousse dans Sillage, les zones du Météore gênent l’esquive de Faille et les Satellites couvrent l’approche du Gantelet. Aucune exception à programmer entre ces paires.

## 2. Tirage et rythme

- Niveau joueur 1 au départ, 30 maximum. Aucun palier imposé. Se référer à la section C pour les montants d’XP et le rythme. Viser un choix toutes les 15 à 20 s en moyenne en phase de farm.
- Construire trois groupes avant chaque choix. A contient les améliorations non plafonnées des sorts équipés. B contient les stats non plafonnées et compatibles. C contient les nouveaux sorts automatiques non équipés tant qu’il reste une place.
- Tirer une carte A, une B, puis une C avec 50 % de probabilité si disponible, sinon une carte parmi A et B réunis. Au premier choix, garantir C en troisième position. Si Fortune est acquise, compléter par une carte au hasard dans tous les groupes restants. Tirage uniforme dans chaque groupe, sans doublons d’identifiant pour une offre. Si un groupe est vide, compléter dans l’union des groupes disponibles. Mélanger les positions.
- Si un sort atteint le niveau 5 ou plus sans sa stat, garantir cette stat à la prochaine offre dans B, une fois par sort. Traiter les attentes dans l’ordre d’arrivée. La garantie survit à la relance de cette offre. Refuser ce choix laisse la stat disponible au hasard.
- Deux relances de l’offre par manche. Le jeu continue. Les cartes peuvent être réduites et rouvertes. Les niveaux en attente sont traités un par un. L’hôte contrôle graine, proposition et validation unique. Un nouveau sort part avec sa pleine recharge. Pas de remplacement ni de revente en V2.
- Savoir quitte les offres après le niveau 18 du joueur. Les restrictions requires_any utilisent les identifiants des sorts équipés. Une liste vide signifie toujours éligible sous réserve du plafond. Une stat compte aussi pour les sorts acquis plus tard.

## 3. Règles communes pour Codex

Utiliser SpellDraft_V21.json pour initialiser le catalogue. Chaque carte locale applique step au champ field de son propre sort pour chaque rang acheté. Toutes les valeurs en pourcentage s’additionnent en points sur la base de départ. Conserver la définition initiale intacte et recalculer à partir des rangs. Les textes indiquent les comportements à coder. Les évolutions sont identifiées par le sort propriétaire, sans moteur de recettes.

- Dégâts = (dégâts de départ + bonus locaux + bonus d’évolution) × (1 + Puissance/100) × coefficient de la frappe × critique × (1 − Armure adverse/100). Arrondir au plus proche à la fin, demi vers le haut. Critique normal ×1,75, chance de départ 0 %. Un seul jet par victime et par phase, côté hôte.
- Intervalle = intervalle initial / (1 + (Tempo local + Cadence globale)/100). Les temps d’annonce et les seuils de touche par cible restent fixes. Ne jamais raccourcir la préparation sous prétexte de cadence. Le lancement suivant attend au minimum la fin de la préparation du précédent pour le même sort. Les autres sorts fonctionnent indépendamment.
- Dimensions = (dimension initiale + bonus locaux) × (1 + bonus global/100). Surface modifie width et radius, y compris le rayon d’un orbe, jamais la distance orbitale. Portée modifie range, y compris la portée du Gantelet. Horizon fixe ensuite la portée à 72 m.
- Même salve, même victime, une seule touche par phase même si plusieurs projectiles se superposent. Une vague de retour ou d’éruption constitue sa propre phase. Les critiques et les nouveaux effets ne se réappliquent pas en boucle. Utiliser un identifiant de salve commun et un ensemble de victimes par phase. Les ralentissements se chevauchent sans se cumuler, le plus fort s’applique.
- Départ à 120 PV, vitesse 6 m/s. Saut de 0,8 s et 1,6 m de haut, trajectoire parabolique. Le second saut repart de la hauteur actuelle avec la même impulsion et gravité. Roulade de 4,2 m en 0,32 s, recharge de 2,8 s divisée par (1 + Agilité/100). Aucun dégât évité automatiquement en roulade.
- Bas touche si les pieds sont à 0,65 m ou moins. Tir à 1,1 m évitable au milieu de la roulade (15 à 85 % de sa durée) ou au sommet du saut. Colonne frappe quelle que soit la hauteur. Contact à hauteur du mage si les volumes verticaux se chevauchent, hauteur debout 1,8 m, roulade basse 0,8 m. Vérifier les trajectoires entre deux pas de simulation.
- Indiquer le bas par une crête dentelée, les tirs par un trait et les colonnes par un disque qui se remplit. Les cercles de zone sont testés au centre des pieds. Aucun tir allié. Murs bloquants pour projectiles et tirs, zones verticales indépendantes des murs. Les attaques automatiques ciblées visent les ennemis vivants les plus proches, joueurs et monstres confondus, égalité départagée par identifiant réseau. Sans cible, attendre sans dépenser la recharge, sauf Orage. Le premier lancement d’Orage après évolution compte pour 1.
- Ne pas réserver de touche aux évolutions. Sur chaque acquisition, recalculer les prérequis, déclencher un seul effet visuel par nouvelle évolution et mettre à jour le descriptif. À la mort, conserver les choix et supprimer les dangers du joueur. À la réapparition, recréer les satellites et repartir avec les délais complets. À la manche suivante, tout réinitialiser.

## 4. Fiches des pouvoirs

Les quatre premiers sont les attaques principales. Les six suivants sont automatiques. Chaque ligne de carte ci-dessous peut être reprise jusqu’au nombre de rangs indiqué. Distances en mètres, temps en secondes. Les valeurs de référence spécifiques sont aussi dans params du JSON.


### Faille · Principal

**12 dégâts • 1.3 s** · width = 2.6 · range = 13 · speed = 11 · count = 1

Front bas qui avance dans la direction du curseur. Traverse les ennemis, s’arrête au mur. Les fronts supplémentaires partent en éventail avec 24° entre voisins.

| Carte | Gain par choix | Rangs max |
|---|---|---:|
| Impact | +4 dégâts | 5 |
| Largeur | +0.6 m | 3 |
| Fourche | +1 front | 2 |
| Allonge | +3 m | 3 |

**Ressac** · Faille niv. 6 + Surface niv. 1. Chaque front revient sur sa trajectoire pour 50 % des dégâts. Une seule touche au retour par cible, au moins 0,55 s après l’aller.

**Pour l’éviter** — Sauter au passage. Les intervalles entre fronts s’élargissent avec la distance.

### Gantelet · Principal

**14 dégâts • 0.65 s** · range = 2.5 · angle = 100 · push = 0 · windup = 0.18

Frappe devant soi dans un arc au sol, hauteur du mage. Les cibles dans l’arc sont touchées une fois.

| Carte | Gain par choix | Rangs max |
|---|---|---:|
| Impact | +4 dégâts | 5 |
| Tempo | +12 % | 4 |
| Bras long | +0.4 m | 3 |
| Balayage | +25 ° | 3 |

**Colosse** · Gantelet niv. 6 + Vitalité niv. 1. Ajouter à chaque coup 10 % des PV max au-delà des 120 de départ. Le bonus suit les prochains gains de PV.

**Pour l’éviter** — Rester hors de portée ou rouler dans son dos.

### Palet · Principal

**11 dégâts • 0.92 s** · range = 20 · speed = 15 · bounces = 1 · count = 1 · radius = 0.32

Tir à hauteur de poitrine. Rebond miroir sur les murs, disparition au premier ennemi. Portée totale trajet compris. Éventail de 15° entre tirs.

| Carte | Gain par choix | Rangs max |
|---|---|---:|
| Impact | +3 dégâts | 5 |
| Tempo | +10 % | 4 |
| Ricochet | +1 rebond | 3 |
| Salve | +1 palet | 3 |

**Billard** · Palet niv. 6 + Chance critique niv. 1. Tout palet ayant rebondi inflige un critique garanti. Aucun double critique.

**Pour l’éviter** — Rouler sous le disque. Ne pas rester dans un angle.

### Rayon · Principal

**20 dégâts • 1.9 s** · range = 25 · width = 0.65 · windup = 0.65 · pierce = 0

À chaque tir, figer un trait visible depuis la position de départ. Tir instantané à la fin de la visée, arrêté par un mur. Chaque rang de traversée permet de toucher une cible de plus derrière la première.

| Carte | Gain par choix | Rangs max |
|---|---|---:|
| Impact | +5 dégâts | 5 |
| Tempo | +10 % | 4 |
| Calibre | +0.22 m | 3 |
| Traversée | +1 cible | 3 |

**Horizon** · Rayon niv. 6 + Portée niv. 1. Portée 72 m et traversée de tous les ennemis. Conserver les murs. Le trait est annoncé pendant 1 s avec une alerte hors champ.

**Pour l’éviter** — Quitter la ligne annoncée ou rouler sous le tir.

### Météore · Automatique

**19 dégâts • 4 s** · range = 17 · radius = 2.1 · count = 1 · delay = 0.95

Viser la position actuelle de l’ennemi le plus proche. Chaque météore supplémentaire tombe décalé en alternant droite puis gauche du premier sur l’axe perpendiculaire à la visée, aux positions +3,5, −3,5 puis +7 m. Impacts simultanés.

| Carte | Gain par choix | Rangs max |
|---|---|---:|
| Impact | +5 dégâts | 5 |
| Tempo | +12 % | 4 |
| Cratère | +0.35 m | 3 |
| Pluie | +1 météore | 3 |

**Éruption** · Météore niv. 6 + Puissance niv. 1. Chaque impact libère une vague basse qui s’étend du centre à 5 m à 6 m/s et inflige 40 % des dégâts. Saut possible. Une touche de vague par salve.

**Pour l’éviter** — Sortir des cercles fixes. Sauter sur place ne protège pas.

### Éclair · Automatique

**12 dégâts • 3 s** · range = 12 · radius = 1.35 · targets = 1 · delay = 0.7

Marquer les positions des ennemis distincts les plus proches à portée puis frapper verticalement. Un seul cercle par cible sélectionnée.

| Carte | Gain par choix | Rangs max |
|---|---|---:|
| Impact | +4 dégâts | 5 |
| Tempo | +10 % | 4 |
| Arc | +1 cible | 3 |
| Conducteur | +4 m | 3 |

**Orage** · Éclair niv. 6 + Cadence niv. 1. À chaque troisième activation, remplacer la frappe normale par une frappe sous tous les joueurs ennemis de la carte. Annonce de 1,3 s. En l’absence de cible proche, le compteur continue tant que des joueurs ennemis sont vivants.

**Pour l’éviter** — Bouger après le marquage.

### Aura de braise · Automatique

**5 dégâts • 1.2 s** · radius = 2.6 · slow = 0 · windup = 0.3

Pulsation circulaire autour du porteur. Suit le porteur jusqu’à résolution. Touche les ennemis à sa hauteur. Le ralentissement éventuel dure 0,6 s et ne se cumule pas.

| Carte | Gain par choix | Rangs max |
|---|---|---:|
| Impact | +2 dégâts | 5 |
| Tempo | +10 % | 4 |
| Rayonnement | +0.45 m | 3 |
| Engourdissement | +5 % | 3 |

**Fournaise** · Aura de braise niv. 6 + Armure niv. 1. Chaque pulsation gagne 1 dégât par tranche complète de 5 points d’armure. Le bonus est recalculé en continu.

**Pour l’éviter** — Garder ses distances. Le cercle lumineux indique la prochaine pulsation.

### Sillage · Automatique

**10 dégâts • 1.6 s** · radius = 1.4 · duration = 3 · slow = 0 · arm = 0.45

Laisser une flaque fixe au sol sous le joueur. Une touche par ennemi par flaque, délai partagé de 0,8 s entre flaques du même joueur. Le ralentissement dure 0,7 s. Suspendre la pose en vol.

| Carte | Gain par choix | Rangs max |
|---|---|---:|
| Impact | +3 dégâts | 5 |
| Empreinte | +0.3 m | 3 |
| Persistance | +1 s | 3 |
| Goudron | +8 % | 3 |

**Traînée vive** · Sillage niv. 6 + Vitesse niv. 1. Chaque roulade dépose aussi trois flaques au départ, au milieu et à l’arrivée. Conserver le délai partagé.

**Pour l’éviter** — Sauter les traces ou cesser de suivre le même trajet.

### Satellite · Automatique

**9 dégâts • 1.4 s** · radius = 0.42 · orbit = 2.4 · count = 1

Orbes espacés régulièrement, à 1,1 m du sol, qui tournent autour du mage. L’intervalle est la durée d’un tour. Une touche par cible toutes les 0,6 s pour l’ensemble des orbes.

| Carte | Gain par choix | Rangs max |
|---|---|---:|
| Impact | +3 dégâts | 5 |
| Lune | +1 orbe | 3 |
| Tempo | +12 % | 4 |
| Volume | +0.12 m | 3 |

**Système solaire** · Satellite niv. 6 + Aimant niv. 1. Ajouter une deuxième couronne à 4 m tournant en sens inverse, même nombre d’orbes à 50 % des dégâts. Garder le délai partagé.

**Pour l’éviter** — Passer sous un orbe en roulant ou se glisser au centre.

### Nova · Automatique

**15 dégâts • 4.5 s** · radius = 4 · speed = 7 · push = 0.5 · windup = 0.45

Après un flash, un cercle bas part de la position du mage à la résolution et s’étend jusqu’au rayon indiqué. Repousse à la touche.

| Carte | Gain par choix | Rangs max |
|---|---|---:|
| Impact | +4 dégâts | 5 |
| Tempo | +12 % | 4 |
| Expansion | +1 m | 3 |
| Recul | +0.6 m | 3 |

**Réplique** · Nova niv. 6 + Agilité niv. 1. La fin de chaque roulade déclenche aussi une petite Nova de rayon 3 m à 50 % des dégâts et sans poussée. Même flash de 0,45 s.

**Pour l’éviter** — Sauter la vague ou sortir de portée.

## 5. Les 16 stats communes

| Carte | Gain par choix | Rangs max |
|---|---|---:|
| Puissance | +10 % de dégâts sur tous les sorts. | 6 |
| Cadence | +8 % de fréquence des attaques et des sorts automatiques. | 6 |
| Surface | +8 % aux rayons et largeurs offensives. Les trajectoires et les portées restent identiques. | 5 |
| Vitesse | +6 % en déplacement normal. | 5 |
| Vitalité | +20 PV max et actuels. | 6 |
| Armure | −5 % de dégâts reçus. | 5 |
| Chance critique | +6 points de chance de critique. Un critique inflige 175 % des dégâts. | 5 |
| Régénération | +1 PV/s après 3 s sans subir de dégâts. | 4 |
| Agilité | +12 % à la vitesse de recharge de roulade. | 4 |
| Ressort | Un second saut possible en vol, rechargé à la réception. | 1 |
| Aimant | +2 m de ramassage des orbes d’XP. | 4 |
| Fortune | Les prochains choix proposent quatre cartes au lieu de trois. | 1 |
| Savoir | +10 % d’XP gagnée. Retirer des offres après le niveau 18. | 3 |
| Portée | +10 % aux portées de tir, de frappe ou de ciblage. | 4 |
| Vampirisme | +2 PV sur une touche contre un joueur, une fois par seconde tous sorts confondus. | 4 |
| Réserve | +1 charge de roulade, recharge séquentielle. Attendre 0,55 s entre deux départs. | 1 |

## 6. Exemples et vérifications

| Style | Départ | Automatiques | Investissement |
|---|---|---|---|
| Tank de contact | Gantelet | Aura de braise, Nova | Vitalité et Armure augmentent aussi les dégâts après évolution. |
| Coureur | Palet | Sillage, Nova | Vitesse, Agilité, Réserve. Chaque roulade laisse des pièges et lance une Nova. |
| Artillerie | Rayon | Éclair, Météore | Portée, Cadence, Puissance. Les avertissements restent toujours esquivables. |
| Contrôle | Faille | Météore, Satellite | Surface et Aimant. Couvrir les trajectoires de fuite et garder les adversaires à distance. |

**Tests d’acceptation**

1. Faille au niveau 1. Prendre deux Fourches, deux Impacts et une Largeur. Résultat au niveau 6, trois fronts, 20 dégâts, largeur 3,2 m. Avec Surface 1, largeur 3,456 m et retour à 10 dégâts avant armure. Vérifier les deux ordres d’acquisition et l’absence de troisième Fourche.
2. Gantelet niveau 6 avec quatre Tempos et un Bras long. Avec Vitalité 3, 180 PV et 20 dégâts. Avec Vitalité 6, 240 PV et 26 dégâts. Aucun cumul si le calcul est relancé.
3. Météore avec trois Pluies et deux Impacts. Quatre impacts de 29 dégâts avant bonus, une seule touche par cible. Puissance 1 active Éruption, dégâts directs 32 et vague 13 sur cible sans armure.
4. Cadence 2 et Tempo local total de 24 %. Un sort de 4 s revient après 4 / 1,40, soit environ 2,86 s. L’avertissement du Météore reste de 0,95 s.
5. Les niveaux 2 à 30 offrent toujours des cartes distinctes. Aucun nouveau sort après deux automatiques. Laisser passer une évolution au niveau 6 puis l’obtenir plus tard fonctionne. La troisième activation d’Orage peut toucher une cible hors écran et manque une cible sortie du cercle.
6. Mesurer en duel puis à cinq le temps avant première évolution, la lisibilité et la durée des combats en fin de partie. Si les combats deviennent trop courts, essayer une réduction générale des dégâts contre les joueurs avant de retirer des choix de draft.
