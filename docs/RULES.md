# Blomix — Règles du jeu

> **Version de référence** : 8.6  
> Aligné sur le comportement du binaire (build 118).

## 1. La grille

La grille est de **8 colonnes × 8 rangées**.  
Les rangées sont indexées **de 0 (haut) à 7 (bas)**.  
Les colonnes sont indexées de **0 (gauche) à 7 (droite)**.

La **gravité est inversée** : les blocs se compactent **vers le haut**. Quand des blocs sont supprimés, les blocs restants remontent pour occuper les rangées les plus hautes disponibles dans leur colonne. Les cases vides se retrouvent **en bas** de chaque colonne.

---

## 2. Les blocs jouables

Chaque tirage de la file (P0 / P1 / P2) suit **cet ordre** :

1. **Magix** — ~**3 %** cumulé (voir §2c)  
2. **Brix** — **1/8** du tirage (12,5 %)  
3. **Blox couleur** — le reste (~84,5 %), uniforme parmi les 6 couleurs  

Les Magix sont donc tirés **en premier** : ils ne s’ajoutent pas « par-dessus » un 7/8 couleur + 1/8 Brix.

### 2a. Blox (blocs couleur)

6 couleurs : rouge, bleu, vert, jaune, violet, orange.

### 2b. Brix (Priks)

Blocs numérotés. Compteur initial : **5**.  
À chaque chaîne qui **touche** (8-connexité) un Brix, son compteur décrémente de **1** (maximum 1 par vague de résolution).  
Quand le compteur atteint **0**, le Brix disparaît et rapporte **20 pts**.

Les Brix **ne participent jamais** à la formation des chaînes.

### 2c. Blocs Magix

Blocs spéciaux rares (~**3 %** de probabilité cumulée) déclenchant un effet à l'atterrissage. Ils **n'apparaissent jamais** dans les lignes entrantes du bas, ni en **Duel**.

| Variante | Symbole | Effet |
|---|---|---|
| **CHROMAX** | ? | Chemin aléatoire (≤ 15 cases) transformé en une couleur, puis résolution des chaînes |
| **BRIXED** | 9 | Devient un Brix(9) ; **tous les autres Brix sont détruits** (+20 pts chacun) |
| **CROSSX** | + | Ligne + colonne centrées sur la case deviennent une couleur aléatoire, puis chaînes |
| **SLASHX** | X | Les deux diagonales centrées sur la case deviennent une couleur aléatoire, puis chaînes (cousin CROSSX) |
| **SCRUMBLX** | = | Chaque ligne occupée se décale horizontalement (1–7 cases, wrap-around) ; −1 sur tous les Brix |
| **COLORX** | O | Roulette de couleur : efface tous les blocs de la couleur choisie (score chaîne) |
| **SAINTX** (cleanx) | ∞ | Efface toute la grille et laisse un Brix valant le nombre de cases supprimées ; **+200 pts** bonus (en Arcade : × le multiplicateur du stage) |
| **TWISTX** | § | Échange **automatique** : une couleur aléatoire présente sur la grille ↔ tous les Brix (valeur = minimum des Brix existants, défaut 3) |
| **BOMBX** | B | Peint (cases **déjà occupées** seulement) : atterrissage + voisins 8-connexes + 1 hop aléatoire par voisin + **encore 1 hop** (tâche 3 rangs) en une couleur ; chaînes ; puis **+1 bombe** au stock (garanti même sans clear). Rareté ≈ SAINTX. **Pas en Duel.** Le Défi Super part de 0 bombe et en gagne aussi |

Les fractions exactes par variante sont dans [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md) §7. Catalogue et pistes : [MAGIX.md](MAGIX.md).

---

## 3. Pose d'un bloc

Le joueur choisit une **colonne** (tap ou glissement). Le bloc est posé dans la **première case vide depuis le haut** dans cette colonne.

| Situation | Comportement |
|---|---|
| Colonne pleine, d'autres libres | Son d'erreur, pose refusée |
| Toutes les colonnes pleines | Game Over |

Un **ghost preview** (opacité 55 %) montre la position d'atterrissage après un appui maintenu ≥ 120 ms.

---

## 4. File de blocs

Le joueur voit en permanence :

| Slot | Rôle |
|---|---|
| **P0** | Bloc en cours (grand aperçu) |
| **P1** | Prochain bloc |
| **P2** | Bloc d'encore après |

Après chaque pose : P0 ← P1, P1 ← P2, P2 ← tirage aléatoire.

En **Duel**, la séquence est partagée (RNG synchronisé, **sans Magix**).  
En **tutoriel**, la séquence est scriptée puis repasse en aléatoire.

La première fois qu’un Magix est en **position 2** de la file (P1, le prochain bloc, mini de droite), une carte au milieu de la grille donne son nom et son effet en une phrase. Pas quand il est encore en **position 3** (P2, mini de gauche), ni sur le gros aperçu. Hors tutoriel. Une fois par sorte, mémorisé sur l’appareil. Un tap la ferme. Elle ne bloque pas la pose.

---

## 5. Détection des chaînes

Une **chaîne** se forme quand **5 blox ou plus de la même couleur** sont **8-connexes** (horizontal, vertical, diagonal).

Dès qu'une telle configuration existe (après pose, compactage ou effet Magix), elle est détectée et déclenchée.

### Cascades

Après suppression + compactage, la grille est re-scannée. Les nouvelles chaînes forment une **cascade** (combo). Le niveau `chainSeriesLevel` s'incrémente à chaque vague :

- Première chaîne d'une résolution → `chainSeriesLevel = 0`
- Deuxième vague (cascade) → `chainSeriesLevel = 1` → popup **COMBO**
- Troisième → `chainSeriesLevel = 2` → popup **SUPER COMBO**, etc.

### Bombe et cascades

Poser une bombe fixe `chainSeriesLevel = 1` pour les cascades qui suivent.

---

## 6. Scoring

### Chaînes (Blox couleur)

| Taille du groupe | Points de base |
|---|---|
| 5 blox | 5 pts |
| 6 blox | 7 pts |
| 7 blox | 10 pts |
| 8 blox | 13 pts |
| 9 blox | 15 pts |
| 10+ blox | 20 pts |

**Bonus cascade** : `+10 × chainSeriesLevel` pts ajoutés au score de base.

Exemples :
- Chaîne de 6 au niveau 0 → 7 pts
- Chaîne de 6 au niveau 1 → 17 pts
- Chaîne de 6 au niveau 2 → 27 pts

Si plusieurs composantes indépendantes existent dans la même vague, elles partagent le même `chainSeriesLevel`.

**CONNECT** : si une chaîne touche **les deux bords latéraux** de la grille (colonne 0 et colonne 7, n’importe quel chemin 8-connexe), **+100 pts** en plus du score de chaîne. Popup **CONNECT** (même cinématique que COMBO). Pendant la disparition, un trait relie les deux bords le long du pont. Pas de bonus cascade supplémentaire sur ce 100.

En **Arcade**, les points passent par le multiplicateur du stage courant (×1 à ×6), y compris le bonus grille vide et CONNECT.

### Brix

| Action | Points |
|---|---|
| Brix disparu (compteur → 0 via chaîne, SCRUMBLX, etc.) | **20 pts** par Brix |
| Brix détruit par bombe | **20 pts** par Brix |
| Brix détruit par **BRIXED** | **20 pts** par Brix |

### Bombe

| Action | Points |
|---|---|
| Explosion (usage) | **10 pts** |
| Brix détruits dans le rayon | **20 pts** chacun |

### Colonne entièrement vidée

**+10 pts** par colonne qui contenait au moins un bloc avant la vague et se retrouve entièrement vide après.

### Grille entièrement vide (Arcade / Zen / Five)

Si une vague part d’une grille **non vide** et la laisse **entièrement vide** : **+500 pts** (**× le multiplicateur du stage** en Arcade ; plat en Zen et Five), **en plus** des +10 par colonne. Absent en Duel et en tutoriel.

### SAINTX (cleanx)

**+200 pts** bonus à l'activation (en plus du Brix laissé sur la grille).  
En Arcade, ce bonus **est multiplié** par le ×stage (×1 à ×6). En Zen et Five : +200 plat.

---

## 7. La ligne entrante (tous les 10 coups, tous les 5 en Five)

Tous les **10 coups de pose** (`moveCount % period == 0`, period **10** Arcade / Zen / Défi Arcade / Défi Super, period **5** Five / Défi Five), une rangée de 8 blocs **monte depuis le bas** et occupe la première case vide de chaque colonne.

Un **coup** = une pose de bloc (Blox, Brix ou Magix) dont la résolution est terminée. **Poser une bombe n’est pas un coup** : le compteur LIGNE n’avance pas.

- Le compteur **LIGNE x/period** est visible en permanence dans le HUD (**/10** Arcade, **/5** Five).
- La composition est **prévisualisée au coup 9** (demi-cases en bas de grille).
- Chaque case est tirée indépendamment comme un bloc de file, **puis** tout Magix est remplacé par une couleur. En tutoriel, les Brix des lignes sont aussi remplacés par des couleurs.
- Si une colonne est déjà pleine au moment de l'injection → **Game Over**.

En **Duel**, des lignes d'**attaque** supplémentaires peuvent arriver quand un joueur franchit un palier de **50 points** de score. Une **barre continue 0…50** à droite du gros score (gouttière colorée dans un puits fixe ; le chiffre HUD est le reste `score % 50`) montre l’approche du prochain palier ; c’est un indicateur HUD, l’envoi reste inchangé. Entre cette barre et TEMPS, quatre pastilles (le même 2×2 que les puces rouges de LIGNE, en vert) montrent les lignes déjà envoyées et pas encore posées sur la grille adverse. Une pastille s’allume à l’envoi et s’éteint quand l’autre joueur la pose. Au plus quatre sont visibles. Le palier, le tirage et la file ne changent pas.

Invariant Duel : si au **lancement** d’un blox/Brix aucune ligne n’est affichée en bas, ce coup n’injecte pas de ligne (ni pendant le vol, ni à l’atterrissage). La ligne s’affiche **tremblotante** pour le coup suivant. Si le bandeau était déjà là (9/10 ou attaque vue), la ligne part après ce coup.

---

## 8. Les bombes

| Paramètre | Arcade / Zen / Five | Duel |
|---|---|---|
| Stock initial | **5** | **3** |

**Utilisation :**
1. Taper l'icône bombe → mode bombe actif (la bombe sort du stock).
2. Taper **directement une case** de la grille (visée : overlay de la zone).
3. Tremblement 0,3 s, puis explosion.
4. Tous les Blox couleur dans le rayon sont supprimés.
5. Les Brix dans le rayon sont **détruits** (pas décrémentés) → 20 pts chacun.
6. Compactage, puis résolution des cascades (niveau 1).

Taper à nouveau l'icône bombe **annule** le mode et restitue la bombe au stock.

**Ce n’est pas un coup** pour la ligne entrante (voir §7).

### Zone d’explosion

| Mode | Zone |
|---|---|
| Zen, Five, Duel, tutoriel | Toujours **3×3** (8-connexité autour de la case) |
| Arcade stage 1 | **3×3** |
| Arcade stage 2 | 3×3 + **1** case par bras cardinal (croix) |
| Arcade stage 3 | 3×3 + **2** cases par bras |
| Arcade stage 4 | 3×3 + **3** cases par bras |
| Arcade stage 5 | 3×3 + **4** cases par bras |
| Arcade Ultime | 3×3 + **5** cases par bras |

À partir du stage 2, l’icône HUD passe à la texture **nuke**. Les cases hors grille sont ignorées.

En **Duel**, tant que le mode bombe est actif (visée), le **timer de tour (10 s) est gelé**. La visée elle-même est plafonnée à **10 s** après l’enclenchement : au bout, la bombe se pose toute seule (case visée, ou centre de grille). Annuler ou poser relance le décompte de tour. Rester ≥ 8 s puis poser = trophée secret *Temps mort*.

---

## 9. Modes de jeu

### Arcade (défaut)

Partie infinie avec **timer par coup** et **multiplicateur de score** progressif :

| Stage | Score min | Timer | Multiplicateur |
|---|---|---|---|
| 1 | 0 | 32 s | ×1 |
| 2 | 250 | 16 s | ×2 |
| 3 | 1 000 | 8 s | ×3 |
| 4 | 2 000 | 4 s | ×4 |
| 5 | 3 000 | 2 s | ×5 |
| Ultime | 5 000 | 1 s | ×6 |

Quand le timer arrive à 0, le bloc courant est **posé automatiquement**. Si tu **maintiens** une visée (appui long) sur une colonne jouable, c’est **cette** colonne. Sinon : au hasard parmi les colonnes dont **la ligne du haut est encore vide** ; s’il n’y en a aucune, au hasard parmi toutes les colonnes encore jouables. Si plus aucune colonne n’est libre → Game Over.

Sauvegarde automatique à la mise en arrière-plan (reprise : voir [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md) §11).

### Mode Zen

Sans timer, sans stages, bombes **3×3** uniquement. Classement Game Center dédié (`ZenMode`). Multiplicateur ×1. Ligne tous les **10** coups.

### Mode Five

Nom **Five**, non traduit. Sans timer, sans stages, Magix oui, bombes **3×3** (stock 5), auto-drop **non**. Ligne tous les **5** coups (HUD LIGNE x/5, aperçu au coup 4). +500 grille vide et SAINTX +200 **plats**. Classement Game Center dédié (`FiveMode`). Ce n’est **pas** un habillage de Zen : slot save `blomix_five_save_v1`, podium séparé. Une partie Five **n’alimente pas** Arcade ni Zen.

### Défi du jour

Trois défis **indépendants** (graines distinctes). Le Défi Super se débloque après 7 jours UTC d’affilée où Arcade **et** Five sont finis. La puce reste grisée, avec un cadenas, jusque-là.

| | Défi Arcade | Défi Five | Défi Super |
|---|---|---|---|
| Règles | Même accélération qu’Arcade (timer, stages, bombe, Magix, ligne /10) | Même règles que Five (sans timer, ligne /5) | Même règles que Zen (sans timer, ligne /10, bombe 3×3), **0 bombe** au départ |
| Graine | `blomix-daily-v1` | `blomix-five-v1` | `blomix-super-v1` |
| Score de la run | Arcade + moyenne + total Arcade | `FiveMode` seulement | `SuperMode` seulement (pas Zen) |
| Carrière podium | `dailywins_arc` | `dailywin_five` | `dailywin_super` |
| CloudKit | `DailyScore` | `FiveDailyScore` (Production) | `SuperDailyScore` (Production) |

Tout le monde joue la **même file** ce jour-là (UTC) pour **ce** défi. Une seule partie par défi et par jour. Tu peux **finir** une partie commencée jusqu’à **2 h après minuit UTC**. Après ça, la partie non terminée n’est plus classée. Après la partie : score + rang du jour ; les points podium (+5 / +3 / +1) sont crédités **à la clôture**. Une partie sauvegardée et pas finie apparaît dans le classement du jour, en gris, avec la mention **En cours** à côté du score. Elle ne donne pas de points podium. Au game over elle devient un score fini. Détail : [DAILY_CHALLENGE.md](DAILY_CHALLENGE.md).

### Duel (1 vs 1)

Via **Game Center** (en ligne), **Multipeer** (Local) ou **bots** (BABYBOT / MINIBOT / BOBBOT / BOT10 / BOTSUPREME / BOT1) :
- RNG partagé → mêmes blocs pour les deux joueurs (**pas de Magix**)
- **3 bombes** au départ, zone **3×3**
- Attaque : ligne chez l'adversaire à chaque palier **score / 50**
- Le score affiché est le reste **0–49** avant le prochain palier (le total n’est pas montré)
- Timer de tour : **10 s** par coup ; **geler** tant que le mode bombe est actif. À 0 s, visée blox/brix encore maintenue → cette colonne ; sinon pose au hasard.
- **Elo** : rating initial 800, K adaptatif selon le nombre de matchs. Un match bot **fait bouger** ton Elo (`elotype`) ; l’Elo du bot est global (CloudKit).
- Victoire = adversaire en Game Over ; le score le plus élevé l'emporte
- **Quitter** (maison, en haut à droite) : overlay de confirmation. Si tu confirmes, tu **perds** le match (humain ou bot) et l’**Elo** est mis à jour. Annuler reprend la partie. Le timer de tour est gelé tant que l’overlay est ouvert.
- Bots : même règles, une seule grille (la tienne), **3 bombes**. BABYBOT : tous les coups = pire coup. MINIBOT : tous au hasard. BOBBOT : 2 coups sur 5 = pire coup. BOT10 : 10 s, 1 coup sur 2 = pire coup. BOTSUPREME / BOT1 : `computeOptimal`, 5 s / 1 s. Noms non traduits. Pas de H2H CloudKit.

Détail appariement / défis : [PVP_MATCHING.md](PVP_MATCHING.md). Bots : [BOT_DUEL.md](BOT_DUEL.md).

### Tutoriel interactif

- Pas automatique. Au premier lancement, l’accueil s’ouvre. Sous **Jouer**, tant que le tuto n’a pas été vu et que la pastille Arcade est choisie (c’est le défaut), la légende est **Découvrir** et le bouton lance le tutoriel. Five et Zen partent directement. L’icône Tutoriel de l’accueil le relance.
- Séquence de blocs scriptée, bombe verrouillée jusqu'à l'étape dédiée
- Pas de Brix/Magix dans les lignes injectées
- Bouton **Passer** toujours disponible. Il ramène à l’accueil.
- Le bouton **C’est parti** (fin du script) lance une première Arcade **sans chrono par coup**, seulement s’il n’y avait pas de sauvegarde Arcade, Zen ou Five au début du tuto, et si cette partie guidée n’a pas déjà été lancée. Sinon il ramène à l’accueil, comme Passer. Les stages et le ×score restent ceux de l’Arcade. Une partie lancée depuis l’accueil garde le chrono.
- Pendant cette partie seulement, trois bulles, une fois chacune : la première ligne qui s’est posée, la première cascade, le premier Brix arrivé à 0. Elles ne bloquent pas le jeu. Un tap ferme celle qui est ouverte. Le × les coupe pour les suivantes (clé locale). Réduire les animations raccourcit le fondu, le texte reste.

---

## 10. Analyse des coups

En fin de partie Arcade / Zen / Five, un récapitulatif indique la **justesse** des placements et permet de revoir le **pire coup**. Il n’y a plus de bouton hint en cours de partie. Absent en Défi. En **Encre**, cette revue (mini-grille, ligne entrante, trois blocs de la file) reprend le papier et les taches de la partie. Le voile et les textes restent ceux du Clair. En **Néon**, la même revue reprend les tubes, les cases vides sombres et les disques Magix ; l’aperçu de ligne montre le haut du tube. Le voile et les textes restent ceux du sombre. En Classique, les aplats de cette revue ne changent pas.

Le pourcentage **ne compte pas** les Magix ni les bombes : seuls les placements de Blox / Brix sont évalués, sur un horizon de 3 blocs visibles (P0, P1, P2). Sous le chiffre, la phrase affichée est « Les Magix ne sont pas notés » (les bombes sont aussi hors calcul, la phrase ne les cite pas).

### Récompense d’un trophée maxé

Un trophée qui **atteint 3 étoiles pour la première fois** après la 8.9 donne **une fois** un BOMBX. Il est le **premier bloc** de la prochaine **nouvelle** partie Arcade, Zen ou Five. Les trophées déjà à 3 étoiles avant ce premier lancement ne donnent rien. Rien en Duel, au tutoriel, au Défi du jour (la file du jour reste la même pour tout le monde), ni sur une partie reprise. La rareté des Magix dans la file ne change pas. Détail : [TROPHIES.md](TROPHIES.md).

**Missions du jour.** Trois cartes sur l’accueil, entre le nom et le titre. Une facile, une moyenne, une dure. Le jour est UTC : tout le monde a le même trio, la progression reste sur l’appareil. Les trois missions remplies ensemble ajoutent **un** BOMBX au même stock que le Salon. Une mission seule n’en donne pas. Une partie Arcade, Zen ou Five neuve n’en pose qu’**un**, en B, comme premier bloc. Le reste reste en stock. S’il en reste au moins un, le compte s’affiche à côté du nom (« B ×N »). Sous les cartes : « Remplissez les 3 missions et gagnez une bombe ! ». Une mission de score prend le meilleur atteint aujourd’hui, game over ou partie seulement sauvegardée. Une mission quantitative montre une barre ; une mission faite montre une coche verte. Le tutoriel ne compte pas. Le Défi ne compte pas comme une partie Arcade, Five ou Zen libre. Minuit UTC remet les trois cartes à zéro. Les bombes déjà en file restent.

Voir [EVAL.md](EVAL.md) pour l’algorithme.

---

## 11. Game Over

Le jeu se termine quand :
- Le joueur tente de poser un bloc dans une colonne **pleine** alors qu'**aucune autre colonne** n'est disponible
- Une ligne entrante (ou d’attaque) provoque un débordement (colonne pleine)
- En Arcade, le timer expire alors qu’aucune colonne n’est jouable

L'écran Arcade / Zen / Five affiche le **score final**, une citation aléatoire, le récapitulatif d'optimalité, et les boutons Rejouer / Accueil / Classement (plus Partager et, le cas échéant, le pire coup).

En **Défi Arcade**, **Défi Five** et **Défi Super** : score + rang live du jour + Accueil + Classement (hub du jour). Pas de récap justesse ni de Rejouer. Le Défi Super ouvre le voile « Record personnel » sur son propre record (`SuperMode`), pas sur Zen, et sans ligne de rang mondial.

Un second voile (OK pour le fermer) s'ouvre si le score est un **record personnel**, ou s'il place le joueur **1er, 2e ou 3e** du jeu joué — les deux ensemble ne font qu'un voile. Arcade, Zen et Five : le top 3 est le rang mondial de ce score. Défi : le top 3 est le rang du jour (« pour l'instant »). La place est le titre (couleur du skin) ; **Record personnel** passe en légende. Hors top 3, le voile de record reste « Record personnel ! » plus le rang mondial quand Game Center répond. Des paillettes aux couleurs du skin tournent tant que le voile est là. Le voile et les textes suivent le thème Sombre / Clair.

---

## 12. Analyse des coups (feedback interne)

Un moteur interne évalue chaque coup sur un horizon de 3 blocs (P0, P1, P2). En fin de partie, un pourcentage d'**optimalité** résume la qualité globale des choix.

Seuils de feedback (si activé en temps réel — **désactivé** en production) :
- Écart ≤ 50 pts vs optimal → **!!** (excellent, si spread ≥ 900)
- Écart > 900 pts → **?** (mauvais)

Voir [EVAL.md](EVAL.md).
