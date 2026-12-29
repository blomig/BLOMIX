# Blomix — Documentation du projet

> **Version de référence** : 8.6  
> **Plateforme** : iOS (UIKit + SpriteKit), Swift  
> **Langues** : Français, Anglais, Allemand, Espagnol, Italien, Portugais (Brésil)

---

## Table des matières

1. [Vue d'ensemble](#1-vue-densemble)
2. [Grille et types de blocs](#2-grille-et-types-de-blocs)
3. [Génération aléatoire](#3-génération-aléatoire)
4. [Placement et gravité](#4-placement-et-gravité)
5. [Chaînes et cascades](#5-chaînes-et-cascades)
6. [Brix (Priks)](#6-brix-priks)
7. [Blocs Magix](#7-blocs-magix)
8. [Bombe](#8-bombe)
9. [Ligne entrante](#9-ligne-entrante)
10. [Scoring](#10-scoring)
11. [Modes de jeu](#11-modes-de-jeu)
12. [Tutoriel interactif](#12-tutoriel-interactif)
13. [Analyse des coups](#13-analyse-des-coups)
14. [Graphisme et police](#14-graphisme-et-police)
15. [Localisation](#15-localisation)
16. [Architecture des fichiers clés](#16-architecture-des-fichiers-clés)

---

## 1. Vue d'ensemble

Blomix est un jeu de puzzle combinatoire 8×8. Le joueur place des blox colorés pour former des chaînes de 5+ blocs de même couleur (8-connexité). Des Brix résistants, des blocs Magix aux effets variés, des bombes et une ligne entrante tous les 10 coups créent une montée en pression progressive.

Le mode solo principal (**stagé**) impose un timer par coup et un multiplicateur de score croissant. Un mode **Zen** sans contrainte temporelle, un mode **Five** (sans timer, ligne tous les 5) et un mode **PvP** Game Center complètent l'offre.

---

## 2. Grille et types de blocs

| Paramètre | Valeur |
|---|---|
| Dimensions | 8 lignes × 8 colonnes |
| Taille d'une case | 40 pts (`GridLayout.cellPoints`) |
| Ligne du haut | `topRowIndex = 0` |
| Ligne du bas | `bottomRowIndex = 7` |

**Coordonnées** : `grid[row][col]` — `row = 0` = haut, `row = 7` = bas.

**Types de cellule (`BlockType`)**

| Type | Description |
|---|---|
| `.empty` | Case vide |
| `.color("nom")` | Blox coloré (6 couleurs) |
| `.priks(n)` | Brix, `n` coups restants |
| `.magix(MagixKind)` | Bloc Magix (9 variantes, dont BOMBX et SLASHX) |

---

## 3. Génération aléatoire

Fonction centrale : `randomNextPlayableBlock()` dans `GameScene.swift`.

Ordre de tirage (`randomNextPlayableBlock`) :
1. **Magix** si `r < MagixRules.spawnProbability` (~**2,9 %** cumulé) — tirage pondéré par variante, voir `MagixRules.spawnProbabilityByKind`
2. **Brix** si `r < spawnMagix + 1/8` — donc **exactement 12,5 %** du tirage total
3. **Couleur** — le reste (~84,6 %), uniforme parmi les 6

Ce n’est **pas** « 7/8 couleur + 1/8 Brix, plus 3 % Magix par-dessus ».

**File d'attente** (3 blocs visibles) :

| Variable | Rôle |
|---|---|
| `currentBlock` | P0 — bloc en cours |
| `blockAfterCurrent` | P1 |
| `blockTwoAhead` | P2 |

En PvP : RNG partagé via `BlomixPvPMatchCoordinator` (canaux GK / Local / `.bot`). Duel vs bots : `BlomixPvPBotEngine` (file `blomix.pvpBot`), Elo bot `BlomixPvPBotEloStore` (`BotEloEvent`). [BOT_DUEL.md](BOT_DUEL.md).  
En tutoriel : séquence scriptée (`tutorialBlockQueue`).  
En **Défi Arcade** : File LCG (`BlomixDailyFileRNG`, seed `hash("blomix-daily-v1"+YYYY-MM-DD)` FNV-1a 64). En **Défi Five** : même pipeline, sel `blomix-five-v1` / fx `blomix-five-fx-v1`. En **Défi Super** : sel `blomix-super-v1` / fx `blomix-super-fx-v1`, règles Zen, `bombCount` 0. Effets Magix via `BlomixDailyEffectRNG` (hash d’événement, ne consomme pas la File). Auto-drop **non seedé**.

**Restrictions lignes entrantes** (`nextBottomLineRowForSession`) : tirage identique à la file, **puis** tout `.magix` est remplacé par une couleur ; en tutoriel, les `.priks` aussi. En Duel, le RNG partagé **ne tire jamais** de Magix (`BlomixPvPSeededBlockRNG` : 1/8 Brix sinon couleur).

---

## 4. Placement et gravité

1. Tap sur colonne → bloc posé dans `highestEmptyRow` (première case vide depuis le haut).
2. Ghost preview après appui ≥ 120 ms.
3. Après toute suppression : `compactGridTowardTop()` — blocs remontent, vides en bas. Au repos, si un vide est resté au-dessus d’un bloc, `repairGravityHolesIfNeeded()` tasse avant la ligne entrante (et au retour au premier plan si la partie est idle).

**Mode bombe** : tap direct sur une case (`placeBombAtCell`), pas de gravité pour le placement.

---

## 5. Chaînes et cascades

- Détection flood-fill 8-connexe, taille ≥ 5, couleur uniquement.
- Séquence : animation dissolution → décrément Brix adjacents → vidage grille → compactage animé → bonus colonne vidée → re-scan (`resolveChains`).
- `chainSeriesLevel` : 0 pour la première vague, +1 à chaque cascade.
- `chainClearWaveCount` : compteur de vagues avec chaîne (persisté en sauvegarde, historique).

**Score chaîne** (`chainClearScorePoints`) :

| Taille | Base |
|---|---|
| 5 | 5 |
| 6 | 7 |
| 7 | 10 |
| 8 | 13 |
| 9 | 15 |
| 10+ | 20 |

Bonus cascade : `+ chainSeriesLevel × 10`.  
**CONNECT** : si la composante touche col 0 et col 7, `+100` (puis × stage Arcade). Pas de `+10 × cascade` extra sur ce 100.

---

## 6. Brix (Priks)

| Paramètre | Valeur |
|---|---|
| Compteur initial | `PriksRules.initialHitsRemaining = 5` |
| Probabilité | 1/8 |
| Décrément | −1 par vague si 8-adjacent à une case effacée (max 1/vague) |
| Disparition | +20 pts, son `priksVanish` |
| Bombe | destruction instantanée (+20 pts), pas de décrément |
| Rendu chiffre | Mix `prikstext` → fond `priks` : n ≥ 4 = 100 % glyphe ; 3 = 80 % ; 2 = 60 % ; 1 = 40 % |

BRIXED (Magix) : crée un Brix(9), **détruit** tous les autres Brix (+20 chacun).  
SAINTX : laisse un Brix valant le nombre de cases effacées.

---

## 7. Blocs Magix

Définis dans `MagixKind` et `MagixRules` (`GameScene.swift`). Catalogue joueur + pistes : [MAGIX.md](MAGIX.md).

| Kind | Label popup | Effet principal |
|---|---|---|
| `.chromax` | CHROMAX | Chemin ≤ 15 cases → couleur unique → `resolveChains()` |
| `.brixed` | BRIXED | Devient Priks(9) ; **détruit tous les autres Brix** (+20 chacun). `brixedGlobalDecrement` (ancienne règle −2) n’est plus appliqué |
| `.crosx` | CROSSX | Ligne + colonne → couleur aléatoire → chaînes |
| `.slashx` | SLASHX | Deux diagonales → couleur aléatoire → chaînes (cousin CROSSX) |
| `.scrumblx` | SCRUMBLX | Décalage horizontal par ligne ; −1 Brix global |
| `.colorx` | COLORX | Roulette → efface une couleur (score chaîne) |
| `.cleanx` | SAINTX | Vide la grille → Brix(N) ; +200 pts **via `addScore`** (donc × stage en Arcade) |
| `.twistx` | TWISTX | Échange **automatique** (pas de tap joueur) : une couleur présente ↔ tous les Brix (valeur = min Brix, défaut 3) |
| `.bombx` | BOMBX | Tâche 3 rangs sur cases occupées → chaînes → **+1 bombe** au stock (`grantBombxStockBonus`). Pas en Duel. Le Défi Super part de 0 bombe et en gagne aussi |

Fractions de spawn (`MagixRules.spawnProbabilityByKind`) :

| Kind | p |
|---|---|
| `.twistx` / `.chromax` / `.brixed` | 1/324 chacun |
| `.colorx` / `.scrumblx` | 1/180 chacun |
| `.crosx` / `.slashx` | 1/432 chacun (ensemble = ancien 1/216 CROSSX) |
| `.cleanx` / `.bombx` | 1/500 chacun |

Cumul ≈ **2,9 %** (inchangé : SLASHX prend la moitié du budget CROSSX).

Rendu : shader dégradé animé + halo + particules orbitales (`applyMagixShader`).

Le lookahead (`BlomixMoveAnalyzer`) **ignore** les Magix **et les bombes** (effets non simulables).

---

## 8. Bombe

| Paramètre | Arcade / Zen / Five | Duel |
|---|---|---|
| Stock initial | 5 | 3 |
| Gain en partie | **BOMBX** : +1 (garanti), Défi Super compris | Pas de Magix |
| Zone | Arcade : 3×3 + croix selon stage ; Zen / Five : 3×3 | Toujours 3×3 |

`bombCrossArmLength` = `currentStageIndex` en solo stagé (0 au L1 … 5 à l’Ultime) ; 0 hors Arcade. Texture HUD `nuke` dès que `arm > 0`.

**Une bombe n’est pas un coup** : `shouldRunPostPlacementHooks` n’est posé que par `dropBlock`. `moveCount` / ligne des 10 n’avancent pas.

**Timer :** `stageTimerTick` et `blomixPvP_shouldRunTurnTimer` **sautent** tant que `isBombMode` (le chrono Duel est gelé pendant la visée).

**Flux :**
1. Tap icône → `isBombMode = true`, `bombCount -= 1`
2. Tap case → tremblement 0,3 s → explosion (`bombAffectedCells`)
3. +10 pts, Brix détruits +20 pts chacun
4. `chainSeriesLevel = 1` → cascades
5. Annulation possible (restitue la bombe)

---

## 9. Ligne entrante

- `moveCount` s'incrémente **une fois**, dans la branche idle de `resolveChains`, si `shouldRunPostPlacementHooks` (après **toutes** les cascades d’une pose). Une bombe ne pose pas ce flag.
- Injection quand `moveCount % 10 == 0` via `addRandomLinePushingGridUp()`.
- Preview visible quand `moveCount % 10 == 9`.
- 8 tirages indépendants via `randomNextPlayableBlock()`, **puis** strip Magix (et Brix en tuto).
- Game Over si colonne pleine avant injection.

**PvP** : `consumeNextIncomingAttackLineIfAny()` pour les attaques (palier score/50).

---

## 10. Scoring

| Action | Points |
|---|---|
| Chaîne | Table base + cascade |
| Brix disparu / bombe | 20 par Brix |
| Bombe utilisée | 10 |
| Colonne vidée | 10 par colonne |
| SAINTX | 200 (via `addScore` → × stage en Arcade) |
| Grille 100 % vide (Arcade / Zen / Five) | **500** (`fullyClearedBoardBonusPoints`, × stage en Arcade via `addScore`) — en plus des +10 / colonne |

**Multiplicateur stage** : appliqué dans `addScore()` si `isInStagedSoloMode`.

**Game Over** : `finalScore = score` (pas de bonus de fin Brix). Second voile (`buildCelebrationOverlay`) si record personnel **ou** si ce score est 1er, 2e ou 3e — un seul voile si les deux. Arcade, Zen, Five : rang mondial de ce score via `fetchGlobalRankInsertingScore` (1 + autres du top 100 strictement au-dessus, joueur local exclu — pas `localEntry.rank`). Défi : top 3 = rang du jour. La place est le titre (couleur skin) ; « Record personnel » passe en légende. Hors top 3 : titre record + « classé #N » quand Game Center répond. Paillettes skin jusqu’à OK. Trophée `*_pb` seulement s’il y a record.

**Leaderboards Game Center** :
- Solo : score principal `BlomixMainScore_v3` + moyenne `BlomixAverageScore_v1` (encore soumise, plus affichée) + total `BlomixArcadeTotal_v1` (somme des parties Arcade, Game Center garde le max, `context` = nombre de parties)
- Zen : `ZenMode`
- Five : `FiveMode` (pas de moyenne ni de total Arcade)
- PvP : Elo (`elotype`) — pas de zone
- Défi Arcade : points podium cumulés — écran Scores = somme CloudKit des jours clos ; GC `dailywins_arc` = submit du joueur local (le score de la run va **aussi** sur Arcade, moyenne et total)
- Défi Five : idem, GC `dailywin_five` ; le score de la run va **seulement** sur `FiveMode`
- Défi Super : podium GC `dailywin_super` ; le score de la run va sur `SuperMode` seulement (pas `ZenMode`, pas le record Zen local)
- Zones (record Arcade / Five / Zen / Super, et total Arcade) : le même score part aussi sur le board du pays App Store, suffixe `_eu` `_na` `_sa` `_af` `_as` `_oc`. Mexique, Amérique centrale et Caraïbes = `_na`. Turquie, Russie, Caucase, Kazakhstan, Israël = `_as`. Chypre = `_eu`. Code inconnu : monde seulement. Pas de GPS. Les boards régionaux, `BlomixArcadeTotal_v1` et les boards période (`_period`, monde et zones, records seulement) existent dans App Store Connect (classique, entier, tri décroissant, meilleur score). Leurs 59 versions sont en vente avec la 9.6. Ne pas les renommer. Ne pas supprimer la moyenne.

---

## 11. Modes de jeu

### Solo stagé

`isInStagedSoloMode = pvpCoordinator == nil && !isTutorialMode && !isZenMode && !isFiveMode`  
`isUntimedSoloMode = isZenMode || isFiveMode`  
`incomingLinePeriod` = **5** si Five, **10** sinon.

6 stages (`soloStages`) : timer décroissant, multiplicateur croissant.  
Timer relancé **à fond** après chaque coup stable et après overlay de stage. Timeout → `autoDropColumnForTimeout()` : visée encore maintenue (colonne jouable) → sinon ghost figé à ≤ 2 s → sinon `autoDropPreferredColumn()` (hasard parmi `grid[0][col] == .empty`, sinon toute colonne jouable).

**Reprise de save :** `resumeStageTimerKeepingRemaining()` avec les secondes persistées, clamp `[1 … durée du stage]`. Un flush mid-anim relance aussi sur le reste.

### Mode Zen

`isZenMode = true` : pas de timer, pas de stages, leaderboard Zen séparé.

### Mode Five

`isFiveMode = true` : pas de timer, pas de stages, ligne tous les **5**, leaderboard `FiveMode`. Slot **`blomix_five_save_v1`**. Magix oui, bombe 3×3, stock 5, auto-drop non. Scoring ×1. **Pas** un habillage de Zen (`isZenMode` reste faux).

### Défi du jour

`isDailyChallengeMode` + `BlomixDailyKind` (`.arcade` | `.five` | `.superDaily`). Hub paramétré `BlomixDailyHubViewController(kind:)`. Graines **indépendantes**. Défi Arcade : même pipeline stage/timer/bombe qu’Arcade (`isInStagedSoloMode` reste vrai), slot **`blomix_daily_save_v1`**, CK `DailyScore`, GC `dailywins_arc` ; le score de la run va **aussi** sur Arcade, la moyenne et le total Arcade. Défi Five : `isFiveMode`, slot **`blomix_five_daily_save_v1`**, CK `FiveDailyScore` (Production), GC `dailywin_five` ; le score de la run va **seulement** sur `FiveMode`. Défi Super : `isZenMode` + `dailyChallengeKind == .superDaily`, slot **`blomix_super_daily_save_v1`**, `kindRaw` sur la save, CK `SuperDailyScore` (Production, champ `day`), podium GC `dailywin_super` ; le score de la run va sur `SuperMode` et **n’écrit pas** Zen. L’accueil n’a plus de pastilles de rang : la bulle Scores ouvre l’écran Scores (Normal / Défi / Duel). Le record Super est sous Normal → Super, et reste aussi sous Défi → Super → Record. S DÉFI reste le podium (Défi → Super → Podium). Déblocage : 7 jours UTC avec Arcade et Five finis (`BlomixSuperUnlock`), clés locales, pas de KVS. Les slots solo et défi **coexistent**. Accueil : porte Jouer (pastilles rondes Arcade, Five, Zen) ; porte Défis (pastilles rondes Arcade, Five, Super) ; porte Duel. **Pas** d’abandon croisé. Duel depuis l’accueil = lobby (slots intacts). Entrée PvP **en run** : snapshot dans le slot du mode en cours. Hub UIKit (liste du **jour affiché** : save X pendant la grâce de 2 h après minuit UTC, sinon aujourd’hui). Les parties sauvegardées des autres joueurs viennent de `DailyLiveScore` (gris, « En cours ») ; les scores finis restent sur les trois types historiques. Voir [DAILY_CHALLENGE.md](DAILY_CHALLENGE.md).

### Missions du jour

Pas les trois Défis. `BlomixDailyMissions` tire chaque jour UTC une facile, une moyenne et une dure (`jour % 23`, `% 24`, `% 25` depuis le 2026-01-01). Les trois cartes sont sur l’accueil, entre le nom et le titre : puits du skin, capsule et police du style. Coche verte si c’est fait. Barre si la cible est > 1. La progression est locale (`blomix_daily_missions_v1`) et retombe à zéro au jour suivant. Les trois missions du jour remplies appellent `creditDailyMissionBomb()` une fois : +1 dans `blomix_trophy_magix_b_v1`, la même file que les trophées 3 étoiles. `setRewarded` empêche un second crédit. Une save 10.2 qui avait déjà payé une mission est traitée comme déjà récompensée. Une carte de score prend le meilleur du jour, y compris une partie quittée et sauvegardée (`noteRunningScore`). Une partie Arcade, Zen ou Five neuve n’en consomme qu’un. Le reste s’affiche à côté du nom (« B ×N », `mission.stock_count`). Sous les cartes, `mission.prompt`. Le tutoriel ne passe pas par les hooks. Un Défi compte comme Défi, pas comme la partie libre du même nom. SAINTX et BOMBX ne sont que dans le lot dur.

### Sauvegarde solo

`BlomixSoloGameSave` (version **8**, `minReadableVersion` **7**) — slots iPhone :
- Arcade : `blomix_solo_save_v2` (`isZenMode == false`, `isFiveMode == false`)
- Zen : `blomix_zen_save_v1` (`isZenMode == true`) ; migration 7.5 : une Zen encore dans `v2` est déplacée
- Five : `blomix_five_save_v1` (`isFiveMode == true`)
- Défi Arcade : `blomix_daily_save_v1` (enveloppe + graine)
- Défi Five : `blomix_five_daily_save_v1`
- Défi Super : `blomix_super_daily_save_v1` (`kindRaw` = `super` ; une vieille enveloppe sans ce champ reste Arcade ou Five)
- Grille, file P0/P1/P2, `moveCount`, `nextBottomLine`
- Bombes, score, `chainSeriesLevel`, `chainClearWaveCount`
- Stage, timer, `moveRecords`, `hintsRemaining`, `isZenMode`, `isFiveMode`
- `activePlaySeconds` (optionnel, défaut 0, pas de bump) : temps de jeu actif déjà accumulé, pour la télémétrie. Voir [TELEMETRY.md](TELEMETRY.md)
- Auto-save en arrière-plan ; au lancement, **toujours l’accueil** : porte **Jouer** (pastille Arcade, Five ou Zen ; Continuer si le slot de cette pastille a une save ; Découvrir sous Arcade si le tuto n’a pas été vu), porte **Défis** (pastille Arcade, Five ou Super ; Super grisé tant qu’il n’est pas débloqué ; heure de clôture ou Classement), porte Duel
- Avant persistance : flush des états transitoires (`pendingGridWrite`, `pendingScoredChainClearCells`) **puis toujours** `compactGridTowardTop` + resolve synchrone (évite de sauver des trous mid-vague)
- Encre : au retour au premier plan, les textures UIGraphics (pièces, cases, papier, disques, score, repères, 64 tampons d’adresse) sont jetées et repeintes. SpriteKit ne réuploade pas un masque mis en cache : le rectangle de la pièce redevient opaque (trous peints, Brix couvert par le blox). Même famille que la visée fantôme (texture blanche jusqu’au prochain lancement). Les tampons d’adresse repartent hors du fil ; les poser ensuite ne peint rien.
- À la reprise : même légalisation gravité / chaînes **avant** `drawGrid()` (répare les anciennes saves illégales)

### PvP

`BlomixPvPNetworking.swift` + `BlomixPvPUI.swift` + `BlomixPvPLocalSession.swift` :
- Canaux : **online** (`GKMatch`) ou **local** Multipeer (`serviceType` `blomix-pvp`) via le même coordinateur
- Handshake RNG partagé (`helloSeed` + `protocolVersion`) ; file d’envoi + ack pour messages critiques
- Heartbeat / grace déco mid-game (online ~4 s ; local ~45 s + rebuild session / re-invite)
- Local : découverte maintenue mid-match, `onTransportRestored`, silence → `forceTransportReset` (voir `PVP_MATCHING.md`)
- **Série de revanches** : compteur session local ; HUD après 1ʳᵉ revanche ; overlay fin si ≥ 1 partie (voir `PVP_MATCHING.md`)
- **H2H** : 0 CloudKit en match ; affichage = **dernier stamp CLOUD-JUDGE** + Δ de la série en cours (plus de max/plancher/grâce, plus de préférence `A:_`) ; juge Elo / accueil ; query `pairKey` `A:_`×`A:_` + IDs match du dernier adversaire, filet `winnerID`
- Attaque : `score / 50` → **une** ligne chez l’adverse par `addScore` (reste `score % 50` ; HUD et pile montrent ce reste)
- Timer tour : 10 s ; **gelé** tant que `isBombMode` (`blomixPvP_shouldRunTurnTimer`). Timeout : `autoDropColumnForTimeout()` (visée maintenue si jouable, sinon hasard)
- Elo : `BlomixEloManager` (défaut 800 local, K adaptatif) — **pas** d’écriture GC 800/0 à l’init ; 1 update **par partie**
- **Vs bots** (spec, non joué) : [BOT_DUEL.md](BOT_DUEL.md) — canal coordinateur `.bot` loopback, 0 filaire, 0 `elotype` bot ; isolation : au pire le match bot est lent
- Lobby : Partie rapide (**Local** / **En ligne**), défis CloudKit / récents / classement
- Overlay attente match sur **grille vide** (pas sur l’accueil)
- Dialogs d’erreur / timeout : style in-app BLOMIX (`BlomixInAppDialogView`)
- Fin : victoire/défaite/déconnexion → retour solo sauvegardé

### Classement Elo (UI)

`LeaderboardViewController` — onglet Elo :
- Chargement **multipage** des entrées Game Center (fenêtre top 100 souvent remplie de 800/0)
- Filtre applicatif : conserve les joueurs ayant joué (`context > 0` ou score ≠ 800)
- Snapshots Sendable dans les callbacks GK (pas de `GKLeaderboard.Entry` hors callback)

---

## 12. Tutoriel interactif

Machine à états `TutorialStep` :

| Étape | Déclencheur |
|---|---|
| Intro | Démarrage |
| Chaîne | Après 2 poses |
| Célébration chaîne | Chaîne réalisée (auto 2,8 s) |
| Ligne | 1ère injection |
| Brix | 1er Brix en P0 |
| Célébration Brix | Brix décrémenté (auto 2,8 s) |
| Bombe | Après 2 poses libres (`tutorialBombUnlocked`) |
| Magix | Après bombe posée — overlay tous les Magix ; tap **ou** 3 s → célébration |
| Célébration finale | « Tu sais tout » auto 3 s → `exitTutorial` (reprise save solo si présente) |

Contraintes : bombe verrouillée jusqu'à l'étape ; Brix/Magix absents des lignes ; bouton Passer.  
L’overlay UIKit paginé (`GameTutorialOverlayView` / `hasSeenGameTutorial`) n’est plus sur le chemin joueur.

---

## 13. Analyse des coups

`BlomixMoveAnalyzer.swift` — moteur pure Swift, sans SpriteKit.

- Lookahead 3 niveaux (P0, P1, P2) : 512 simulations max
- `evalEnabled = true`, `realtimeFeedbackEnabled = false`
- Stats fin de partie : **justesse** % , pire coup (`worstMistakeSnapshot`) — plus de hint en cours de partie (v6.1). Magix / bombes non simulés → le % ne les compte pas.
- **Référence BLOMIX** (`BlomixDailyGhost.swift`) : run fantôme de la seed du défi (lookahead 3 `computeOptimal` avec ligne `linePeriod` connue, Magix visés, bombes souples ciblant les Brix des colonnes hautes, 0 timer). Deux contrôleurs (Arcade / Five). Score affiché en gris sous la date du hub. Pause CPU dès qu’une partie commence. `engineVersion` **5**.

Voir [EVAL.md](EVAL.md).

---

## 14. Graphisme et police

### Thème chrome Sombre / Clair (`BlomixAppearance`)

Orthogonal aux skins de couleurs des blox. Persistance `UserDefaults` (`BlomixAppearanceMode`) ; notification `.blomixAppearanceDidChange`. Le joueur ne choisit pas ce thème seul : Réglages montre `BlomixLook`, dans l’ordre Encre, Sombre, Clair. Sombre et Clair écrivent le Classique plus ce thème. Encre écrit le clair plus le style `.new`. Une installation neuve est semée en Encre une fois (`BlomixLook.seedDefaultIfNeeded`, avant ScoreManager). Une installation déjà là garde son choix. Sans clé, le repli reste le Classique sombre. Néon Arcade est `.neon` plus le sombre, débloqué à 1 000 000 points. À l’activation, si le skin n’est pas Alea, le dialogue du jeu le propose (puits du skin, police du style). L’acceptation écrit `BlomixNeonSkinRestoreId` et le remet en quittant Néon. Un skin choisi à la main pendant Néon efface cette clé.

| | Sombre *(repli sans clé)* | Clair |
|---|---|---|
| Fond scène | Noir | `#F5EEDF` |
| Textes | Blanc / gris clairs | Gris foncé / moyens |
| Cases vides | `#1F1F1F` approx. | `#F0E6D2` + barre haute 2 pt `#E4D8C2` (grille seule) |
| Halos Magix / bombes / disques | Blanc | Noir |
| Ombre chips | Gris clair | Noir |
| Transitions (contour) | Blanc | Gris foncé |
| Game over / pire coup | Voile noir + textes clairs | Voile `#F5EEDF` @ 0,94 + textes foncés |

- Apparence dans **Réglages** : trois boutons Encre, Sombre, Clair. Le chrome de la ligne suit le mode déjà choisi. Pas de soleil / lune à l’accueil. Pas de suivi du mode système iOS. Une partie Encre déjà lancée reste claire jusqu’au retour accueil, même si Sombre est choisi entre-temps. Le pire coup en Encre reprend le papier et les taches ; le voile reste celui du Clair. En Néon, la mini-grille, la ligne et la file reprennent les tubes de la partie ; le voile reste celui du sombre.
- Splash studio : toujours noir ; thème appliqué après
- Boutons : puits (dégradé skin) + capsule chrome (`BlomixSKButtonNode`, `BlomixUIButton`) — voir [SPEC_6.7.md](SPEC_6.7.md)
- Transitions stage / Zen / PvP / tutoriel : fill **orange skin** inchangé ; **contour seul** via `transitionOutlineColor` (pas de halo)

### Accueil — liens utilitaires & crédits

Rangée de six **icônes** en haut de l’accueil (`makeStartScreenChromeIcon`), légende 8 pt. `makeStartScreenUtilityLinks` (libellés texte) n’est plus branché :

| Icône | Action |
|---|---|
| **Réglages** | `gearshape.fill` → `SettingsViewController` |
| **Tutoriel** | `book.fill` → partie guidée (tuto interactif grille, pas l’overlay paginé UIKit) |
| **Partager** | `paperplane.fill` |
| **Salon** | `trophy.fill` → `BlomixTrophySalonViewController` (1ʳᵉ version test). Toast palier : overlay scène (même Y qu’accueil), tap → Salon. Étoiles post-III sous la cible (1× / 2× / 3× s3, fill gouttière). |
| **Scores** | `laurel.leading` → `showLeaderboard()` (Normal, Arcade, Record, Monde). |
| **Crédits** | `info.circle.fill` → `BlomixCreditsViewController` |

- Rangée d’icônes SF Symbols, teinte `primaryText`, légende 8 pt sous chaque puits de 44 pt. Ordre : Réglages, Tutoriel, Partager, Salon, Scores, Crédits. Si une légende dépasse la largeur utile, seul le pas se resserre.
- Trois portes sous BLOMIX, un peu moins larges que l’ancien hero, centrées : **Jouer**, **Défis**, **Duel**. Sous Jouer, trois pastilles rondes (Arcade, Five, Zen). Sous Défis, deux (Arcade, Five). Le rond a la hauteur d’encre du mot. Les rangées sont centrées sur l’écran, écart fixe, sans remplir la largeur du bouton. Le mot est en Pangolin 13, à droite du rond : encre sur la pastille choisie, gris sur les autres. Pastille active : disque plein, matière de la gouttière (dégradé du skin, creusé). Les autres : disque gris plein (`progressTrack`). Pas de capsule au centre. La pastille ne lance pas. Jouer lance le mode de la pastille (Arcade par défaut) : même chemins qu’avant (reprise, tuto Découvrir, partie neuve, Five, Zen). Défis ouvre `showDailyHub(kind:)` de la pastille. Duel ouvre le lobby. Caption sous la porte, le titre reste : Continuer, Découvrir, deadline, Classement. Duel : bonhomme `person.fill` vert si CloudKit liste ≥ 1 pair. Le choix de pastille tient le temps de la scène, il n’est pas enregistré. Détail défi : [DAILY_CHALLENGE.md](DAILY_CHALLENGE.md).
- Écran Scores : portes **Normal** (Arcade / Five / Zen / Super, record, et total pour Arcade), **Défi** (Arcade / Five / Super, podium, record en plus pour Super), **Duel** (Elo). Les listes montrent tous les joueurs. Période (Toujours / Semaine / Aujourd’hui) sur les records seulement. Toujours lit les boards historiques, y compris les zones. Aujourd’hui et Semaine lisent des boards à part, suffixe `_period`, monde et zones : ils ne reçoivent que le score d’une partie terminée. À l’ouverture, le record de toujours est copié une fois vers la zone de l’App Store, pas vers `_period` et pas une seconde fois vers le monde. Zones Monde + six continents sur record et total, selon le pays de l’App Store. Les lieux sont des cartes (silhouette, nom, rang déjà lu), Monde en tête. Le podium et l’Elo gardent une seule carte Monde. Record / Total et la période tiennent sur une ligne. Le menu de période est un panneau du jeu (fond, bord, police), pas le menu système. À l’ouverture, la liste se cale sur le rang du joueur s’il a un score, sinon elle part du 1er. Podium = carrière CloudKit, sans zone. L’accueil n’affiche plus les rangs. **5 DÉFI** = Défi → Five → Podium (`dailywin_five` / `FiveDailyScore`).
- Cold launch accueil : intro wordmark d’abord (`playPunchIntro`, six poinçons L→R, son `place`) ; à `punchIntroChromeDelay`, tagline + Jouer et ses trois pastilles, tenue 0,85 s, puis nom, icônes (0,05 s), Défis, ses pastilles et Duel. Retours ☰ / GO : Jouer d’abord.
- Modaux Salon / scores / réglages / guide / crédits / sondage / hub Défi : montée 0,25 s depuis le bas, sortie vers le bas (`RiseModalTransition`). Réduire les animations : 0,01 s.
- En partie : air de gravité, jusqu’à 6 grains lents dans les trous (z 0,4, sous les blox), sans score. Un grain figé repart. Absent si Réduire les animations. Toast de palier = anneau + point + Nunito (même Y).
- Accueil layout : icônes → nom → BLOMIX centré → Jouer + pastilles Arcade/Five/Zen, Défis + pastilles Arcade/Five, Duel → conseils 10 %. Le plafond du mot et de Jouer est le bas du nom. Sur un écran court, les écarts et les pastilles se resserrent.
- Accueil : blox ambiants en fantômes (α 0,20) + copies clipées dans les puits / wordmark (α 0,70), enfants du crop **seulement le temps de traverser le puits**. Game Over et écrans UIKit : mêmes fantômes, sans copies gouttière.
- Réglages Sons / Musique : tirette gouttière 6 pt (`BlomixGridSoundSlider`) — dégradé skin à gauche du curseur, `progressTrack` à droite.
- Réglages palettes : swatches 16 pt de la peau **sélectionnée** en gouttière (couleur fixe + ombre interne).
- Titres Réglages / Guide / Crédits / Score / Multijoueur / Joueurs disponibles : `BlomixCutoutTitleView` (même trou dégradé que BLOMIX). Duel Accueil → liste directe (Local + toggle en pied).
- Modal crédits : fond scène + blox ambiants + **Fermer** ; header BLOMIX + tagline + version marketing/build
- Cartes `panelFill` / bordure chrome ; titres de section en **accent skin** (orange blox)
- Contenu structuré via `BlomixL10n.creditsSections` (FR/EN/DE/ES/IT/PT) ; `credits.txt` legacy non branché UI
- Crédits : bouton chrome **Laisser un avis** → `?action=write-review` (pas de pop-up custom, guideline 5.6.1)
- **Sondage 8.8** (`BlomixPlayerSurvey`) : compteur local `blomix_survey_8_8_*`, seuil 10 parties solo (Arcade / Zen / Five / Défi Arcade / Défi Five — pas Duel, pas tuto). Amorcé une fois avec le compteur avis Arcade/Zen/Five. Offre à l’accueil (après GO, pas pendant splash / Nouveautés / autre modal). Oui → Q1 modes multi, Q2 texte 200, Q3 barre 0…10 + texte 200 ; Plus tard → +10 ; Ne plus demander / réponses envoyées → plus jamais. Record Public `PlayerSurvey` `survey88_{gamePlayerID}`, campagne `"8.8"`. Pas de `displayName`. Échec CK : JSON pending, retry au prochain accueil. Schéma Production à créer avant la vente (voir [RELEASE_8.8.md](RELEASE_8.8.md)).
- GO Arcade/Zen : après ≥ 3 parties terminées, 1× par `MARKETING_VERSION`, `AppStore.requestReview` (pause 2,5 s, pas pendant overlay record) ; hors tuto / Duel
- **Conseil du jour** : ancré à 10 % de la hauteur. Si l’iTunes Lookup signale une MAJ, ce slot devient la même rangée que Duel : un bouton puits + capsule (« Mettre à jour », police display, légende chrome « Version x disponible ») et un disque `xmark`. Sombre, Clair, Encre et Néon passent par `BlomixSKButtonNode`. Le disque ferme pour la session et rend les conseils. Pas de souffle sur la rangée.

### Partage (accueil + game over)

`BlomixShareComposer` + share sheet système (`UIActivityViewController` via `GameViewController`).

| Entrée | Contenu |
|---|---|
| Accueil | Icône avion en papier (`paperplane.fill`) → texte challenge + URL App Store `id6762053543` |
| Game over Solo/Zen/Five | 3ᵉ bouton sous Classement → **carte 1:1** (grille finale, skin + thème chrome, score, badge ZEN/FIVE, bandeau record si PB) + texte + URL |
| PvP | Hors scope v1 |

- Score accueil : best Solo, sinon Zen, sinon message sans score ; mention « Zen » seulement si Zen
- Messages localisés FR/EN/DE/ES/IT/PT (`share.*`)
- Icône : dessin vectoriel custom (`BlomixAppearance.shareButtonTexture`), pas le glyphe système `square.and.arrow.up`

### Police (`BlomixTypography`)

Visages figés (plus de picker joueur). Néon Arcade en ajoute deux, seulement si le style courant est `.neon` :

| Rôle | Police | Usage |
|---|---|---|
| Display / grille | Changa One, ou Chelsea Market si le style est Encre | Titres, gros score, overlays, record, Brix, Magix, COMBO, `+N` |
| Chrome | Nunito Regular / Medium / SemiBold, ou Pangolin Regular si le style est Encre | Micro-captions / corps / chips |
| Néon, titres | Tilt Neon (`TiltNeon-Regular`) | Logo, RECORD, COMBO, CONNECT, boutons, fin, guide |
| Néon, chiffres et texte | Orbitron (`Orbitron-Regular`) | Score, records, minuteurs, ligne, Brix, `+N`. Case = largeur du 0. Menus, réglages, légendes : même visage, pas de halo |

Licences lues dans la table `name` des fichiers (13 nov. 2026), pas d’un catalogue externe :

| Fichier | Rôle | Licence |
|---|---|---|
| `ChangaOne-Regular.ttf` | PostScript `ChangaOne`, enregistré à la main (`GameViewController`) | SIL OFL 1.1. Copyright 2011 Eduardo Tunni. Reserved Font Name « Changa ». |
| `ChangaOne-Italic.ttf` | `UIAppFonts` | SIL OFL 1.1, même auteur et même nom réservé. |
| `Nunito-Regular.ttf`, `Nunito-Medium.ttf`, `Nunito-SemiBold.ttf` | `UIAppFonts`. Corps : Regular sous 13 pt, SemiBold si graisse ≥ semibold, sinon Medium | SIL OFL 1.1. Copyright 2014 The Nunito Project Authors. Vernon Adams. |
| `GoogleSans-Regular.ttf` | `UIAppFonts`. Plus le visage Néon. Le marcheur le reconnaît encore comme un ancien titre | SIL OFL 1.1. Copyright 2025 The Google Sans Project Authors (`github.com/googlefonts/googlesans`). |
| `TiltNeon-Variable.ttf` | `UIAppFonts` + enregistrement manuel. Titres **seulement** en Néon Arcade. PostScript `TiltNeon-Regular` | SIL OFL 1.1. Copyright 2019 The Tilt Project Authors. Licence : `TiltNeon-OFL.txt`. |
| `Orbitron-Variable.ttf` | `UIAppFonts` + enregistrement manuel. Chiffres et texte **seulement** en Néon. PostScript `Orbitron-Regular`. Pas de `tnum` : la case est la largeur du 0 | SIL OFL 1.1. Copyright 2018 The Orbitron Project Authors. Nom réservé « Orbitron ». Matt McInerney. Licence : `Orbitron-OFL.txt`. |
| `ChelseaMarket-Regular.ttf` | PostScript `ChelseaMarket-Regular`, enregistré à la main (`GameViewController`). Display et grille **seulement** si `BlomixVisualStyle.current == .new` | SIL OFL 1.1. Copyright 2011 Font Diner (Tart Workshop). Crystal Kluge. Nom réservé « Chelsea Market ». Licence copiée : `ChelseaMarket-OFL.txt`. |
| `Pangolin-Regular.ttf` | PostScript `Pangolin-Regular`, enregistré à la main. Chrome **seulement** en Encre (les trois graisses Nunito). Un seul Regular | SIL OFL 1.1. Copyright 2016 The Pangolin Project Authors. Kevin Burke. Licence copiée : `Pangolin-OFL.txt`. |

Exo 2 (`Exo2-Variable.ttf`, `Exo2-OFL.txt`) est sorti du target : le texte Néon est Orbitron. Retirés plus tôt du target et du dépôt, parce qu’aucun code, aucun `UIAppFonts` et aucun `BlomixTypography` ne les chargeait : Alfa Slab One, Bitcount Grid Single Ink, DynaPuff (ils étaient encore copiés dans le bundle), Londrina Shadow et Early GameBoy (`gameboy.ttf`, absents du projet Xcode). L’archive `old_web_code/priks.html` cite encore `gameboy.ttf` à côté d’elle ; ce fichier n’y est pas. Les clés `settings.font.*` restent : plus aucun écran ne les lit.

### Skins couleur

`color_skins.json` — skin Default + Perso (couleurs custom). Indépendant du thème chrome.

Skin **Alea** (`BlomixSkinCatalog.writeRandomAleaColorsToDefaults`, bouton ↺) : 6 teintes à 60° (jitter ±14°), saturation 0,62–0,90, **L selon la teinte** (jaune/orange plus clairs, sinon kaki). Brix : fond plutôt sombre (parfois clair) ; chiffre blanc / noir / or choisi par **luminance WCAG** (contraste ≥ 4,5).

### HUD en jeu

- Score animé (rolling counter, milestones 100/1000) ; **Duel** : affichage `score % 50` (total inchangé)
- Plus de sous-titre sous BLOMIX en partie (tagline d’accueil inchangée)
- Ghosts RECORD / N°1 figés par rapport à la grille. Gros score + LIGNE + TEMPS remontés (air sous les chiffres RECORD ÷ 2). Jauge : 30 % plus proche de BLOMIX. Grille / badge / bombes / file inchangés.
- Ghosts **au-dessus** du gros score :
  - Arcade / Zen / Five : **RECORD** perso à gauche, **N°1** all-time à droite. Vert live (`#33D959`) + chiffre = run si `score > baseline`. N°1 battu : jaune `#ffb200` jusqu’à la fin.
  - **Défi du jour** : **À BATTRE** centré = leader CloudKit du jour ; suit la run en jaune si en tête
  - Masqué en **tutoriel** et **Duel** (Duel : caption **attaque** + nom adverse au même Y que l’ancien titre RECORD)
- **Jauge 0→N°1** (`scoreRaceSnapshot`, figée au lancement, zéro réseau en jeu) : ligne largeur de grille entre BLOMIX et les titres RECORD / N°1. Autres scores encore devant = ticks verticaux 1×4 pt (Sombre blanc 48 %, Clair blanc 36 %) ; déjà dépassés masqués. Prochain devant le curseur = rose `#FF5A9A`. Losange, rose, vert et jaune ont le même rayon **5**. En Encre ces quatre repères sont des taches d’aquarelle ; Sombre et Clair restent des aplats. Sillage = gouttière 3 pt, même matière (shader peau) que le wordmark BLOMIX, de 0 au curseur ; ligne grise restante 1 pt. Vert = RECORD (absent au Défi sans score du jour). Jaune = N°1 à droite. Losange = run (couleur du gros score) ; fusion au RECORD (cercle vert) puis au N°1 (jaune calé). Rang live au-dessus du curseur. Passage d’un rang : le chiffre gonfle et défile ±1 jusqu’à la nouvelle place, plus paillettes rose / chrome. Pas en tuto / Duel.
- Compteur LIGNE x/10 (gauche)
- Duel : barre continue 0…50 à **droite** du gros score (puits fixe, gouttière peau clipée depuis le bas, même shader que BLOMIX) ; le chiffre HUD est `score % 50` (flash couleur des `+N` sur le chiffre seulement)
- Timer stage ou PvP (droite)
- Arcade / Défi : overlay `L1`…`L★` + `Ns · ×M` (slam) ; badge LX (bas gauche) grow ×2 / swap / settle calés sur le slam
- File P1/P2, icône bombe + compteur
- Maison ronde en haut à droite (même puits que les icônes d’accueil). Arcade, Zen, Five, défis : pause, sauvegarde, coche, accueil. Duel : confirmation d’abandon. Le tutoriel sort sans sauvegarder.

### Chips boutons

Puits (dégradé vivant du skin, plus lent que Magix) + capsule chrome (fill / titre Sombre ↔ Clair). Radius 14 pt, gouttière **6 pt** (4 pt compact). Liseré haut + ombre bas sur la capsule ; ombre de rebord et de contact dans le puits. Police **Changa One**. Appui : scale 0,90 de la capsule seule. `BlomixSkinGradient` + `BlomixSKButtonNode` / `BlomixUIButton`.

SpriteKit : **un** `SKShader` puits (et un Magix), décalage de phase via `SKAttribute` `a_timeOffset` — pas un programme Metal par bouton. Masque de crop = texture rectangle arrondi (pas `SKShapeNode`). Échos ambiants : trajet **local** dans le puits (jamais un enfant full-screen du `SKCropNode`, sinon cible GPU ~écran × N puits → jetsam `highwater` ~2 Go sur iPhone 13). La maison en jeu est un seul puits, comme les icônes d’accueil. Il n’y a plus de menu déroulant.

UIKit : une bitmap 48×48 partagée (`BlomixSkinGradientClock`, ~12 fps). Le Salon des trophées y ajoute une bande de phase par id (atlas 16×48, `contentsRect`) : disque, arc et étoiles d’un même trophée bougent ensemble. Pas une image par cible.

---

## 15. Localisation

| Langue | Dossier |
|---|---|
| Français | `fr.lproj/` |
| Anglais | `en.lproj/` |
| Allemand | `de.lproj/` |
| Espagnol | `es.lproj/` |
| Italien | `it.lproj/` |
| Portugais (Brésil) | `pt.lproj/` |

| Fichier | Contenu |
|---|---|
| `Localizable.strings` | Clés UI (`BlomixL10n`) |
| `tips_of_day.json` | Conseils du jour |
| `gameover_quotes.json` | Citations fin de partie |
| `InfoPlist.strings` | Chaînes système (`NSGKFriendListUsageDescription`, etc.) |
| `rules.txt` | Anciennes règles statiques (legacy ; non exposé par l’UI) |
| `credits.txt` | Legacy ; l’UI crédits utilise `BlomixL10n.creditsSections` |

---

## 16. Architecture des fichiers clés

```
Blomix/Blomix/
├── GameScene.swift               # Logique principale, UI SpriteKit, Magix, stages
│   ├── GridLayout                # Constantes grille
│   ├── PriksRules / MagixRules   # Constantes Brix et Magix
│   ├── BlomixSoloSaveManager     # Sauvegarde UserDefaults
│   └── BlomixSkinCatalog         # Skins couleur
├── BlomixMoveAnalyzer.swift      # Évaluation des coups (récap / pire coup)
├── BlomixL10n.swift              # Pont typé localisation
├── BlomixTypography.swift        # Police joueur
├── BlomixAppearance.swift        # Thème chrome Sombre / Clair (+ icône partage custom)
├── BlomixSkinGradient.swift      # Dégradé skin des puits (SK shader + bitmap UIKit)
├── BlomixSKButtonNode.swift      # Boutons SpriteKit (puits + capsule)
├── BlomixUIButtonStyle.swift     # Boutons UIKit (même grammaire)
├── BlomixShareComposer.swift     # Messages + carte 1:1 + items share sheet (accueil: texte+URL ; GO: +image)
├── BlomixPvPNetworking.swift     # GKMatch / Multipeer, RNG, attaques
├── BlomixPvPLocalSession.swift   # PvP Local (MultipeerConnectivity)
├── BlomixPvPUI.swift             # Lobby, résultats, dialogues in-app, adversaires récents
├── BlomixEloManager.swift        # Elo PvP + cache identité GC + pending offline
├── ScoreManager.swift            # GC Solo/Zen/Five/moyenne ; pas de renvoi du record à l’ouverture ; n°1 HUD ; reconcile si GC < local
├── BlomixCreditsViewController.swift  # Crédits en cartes (tagline, version, sections)
├── BlomixTrophyStore.swift            # Catalogue + JSON local `blomix_trophies_v1`
├── BlomixTrophyCibleView.swift        # Pastille-cible (tours, peau, paillettes)
├── BlomixTrophySalonViewController.swift  # Salon des trophées (modal famille Crédits)
├── BlomixPlayerSurvey.swift               # Sondage 8.8 : compteur 10 parties, CK `PlayerSurvey`
├── BlomixPlayerSurveyViewController.swift # Invitation + 3 questions (modal famille Crédits)
├── BlomixRulesGuideViewController.swift  # Guide règles + Magix (6.4)
├── BlomixPvPH2HManager.swift     # H2H PvP CloudKit (multi-ID game/team + alias, isolé)
├── BlomixPublicCloudGate.swift   # Robinet Public DB (503 / Retry-After) H2H + lobby
├── BlomixAvailablePlayersManager.swift  # Joueurs dispo + défis `chfrom_*`
├── BlomixDailyRNG.swift              # File seedée + effets Magix hashés (Défi Arcade / Five)
├── BlomixDailyChallenge.swift        # `BlomixDailyKind` Arcade/Five, CK `DailyScore` / `FiveDailyScore`, podium GC
├── BlomixDailyMissions.swift         # 3 missions UTC, cartes accueil, crédit BOMBX local
├── BlomixDailyHubViewController.swift # Hub du jour paramétré (`kind:`)
├── BlomixDailyGhost.swift            # Fantôme seedé — Référence BLOMIX (ligne /10 ou /5)
├── GameViewController.swift      # Root VC, tutoriel, share sheet UIKit
├── LeaderboardViewController.swift  # Classements Elo H2H + défis ; crédits plain-text legacy
├── BlomixProceduralSFX.swift     # Sons procéduraux (Magix, etc.)
├── BlomixMusicPlayer.swift       # Musique par stage
├── color_skins.json
├── en.lproj/ / fr.lproj/ / de.lproj/ / es.lproj/ / it.lproj/
└── Assets.xcassets/WebImages/
```

---

*Document aligné sur le code v6.4 (build 118) — à maintenir lors des évolutions majeures.*
