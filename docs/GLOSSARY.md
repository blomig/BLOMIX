# Blomix — Glossaire

> Terminologie canonique pour aligner la documentation, le code et l'UI.  
> **Version de référence** : 8.6

---

## Règle d'usage

| Contexte | Convention |
|---|---|
| **Documentation joueur** (`RULES.md`) | Noms d'affichage (Blox, Brix, CHROMAX…) |
| **Documentation technique** | Identifiants code + nom d'affichage entre parenthèses |
| **Code Swift** | Identifiants anglais (`priks`, `MagixKind.chromax`) |
| **UI localisée** | Chaînes `BlomixL10n` / `Localizable.strings` |

---

## Éléments de la grille

| Terme doc | Code | Description |
|---|---|---|
| **Blox** | `BlockType.color(String)` | Bloc coloré standard (6 couleurs) |
| **Brix** | `BlockType.priks(Int)` | Bloc résistant numéroté ; le compteur = coups restants avant disparition |
| **Bloc Magix** | `BlockType.magix(MagixKind)` | Bloc spécial déclenchant un effet à l'atterrissage |
| **Case vide** | `BlockType.empty` | Cellule sans contenu |
| **Grille** | `grid[row][col]` | 8×8 ; `row 0` = haut, `row 7` = bas |
| **Chaîne** | — | Groupe 8-connexe de ≥ 5 blox de même couleur |
| **CONNECT** | `LateralConnectBonus` | Chaîne qui touche les deux bords latéraux ; +100 + popup CONNECT + trait chrome sur le plus court pont |
| **Cascade** | — | Résolutions en chaîne après gravité (plusieurs vagues) |
| **Salon des trophées** | `BlomixTrophySalonViewController` | Cabinet personnel de pastilles-cibles (local, pas Game Center) |
| **Gravité inversée** | — | Les blocs remontent vers le haut ; les vides restent en bas |

### Couleurs des blox

| Nom logique (code) | Couleur |
|---|---|
| `red` | Rouge |
| `blue` | Bleu |
| `green` | Vert |
| `yellow` | Jaune |
| `purple` | Violet |
| `orange` | Orange |

---

## Variantes Magix

| Nom UI (RULES) | `MagixKind` | Symbole HUD |
|---|---|---|
| **CHROMAX** | `.chromax` | ? |
| **BRIXED** | `.brixed` | 9 |
| **CROSSX** | `.crosx` | + |
| **SLASHX** | `.slashx` | X |
| **SCRUMBLX** | `.scrumblx` | = |
| **COLORX** | `.colorx` | O |
| **SAINTX** | `.cleanx` | ∞ |
| **TWISTX** | `.twistx` | § |
| **BOMBX** | `.bombx` | B |

> **Note** : le code utilise `crosx` (pas `crossx`) et `cleanx` (affiché SAINTX en UI). Les Magix n’apparaissent **pas** en Duel, ni dans les lignes du bas. **BRIXED** détruit tous les autres Brix (il ne les décrémente plus de 2). Catalogue + pistes : [MAGIX.md](MAGIX.md).

---

## Mécaniques

| Terme | Description |
|---|---|
| **File d'attente** | 3 prochains blocs jouables : P0 (courant), P1, P2 |
| **Ligne entrante** | Nouvelle rangée injectée en bas tous les 10 **coups de pose** (une bombe n’est pas un coup) ; jamais de Magix |
| **Bombe** | Stock (5 Arcade/Zen/Five, 3 Duel) ; explosion sur une case ciblée. Arcade : zone 3×3 puis croix nuke selon le stage. Duel/Zen/Five/tuto : 3×3 |
| **Nuke** | Bombe Arcade à partir du stage 2 : 3×3 + bras cardinaux (`bombCrossArmLength` = index de stage) |
| **Placement** | Le joueur choisit une colonne ; le bloc remonte (gravité inversée) |
| **Toucher un Brix** | 8-connexité avec un Brix pendant une vague → compteur −1 (max 1/vague) |
| **Stage** | Palier solo (1–6) avec timer et multiplicateur de score croissant |
| **LX / L★** | Badge HUD et overlay Arcade/Défi : `L1`…`L5`, Ultime `L★` |
| **Multiplicateur** | Bonus de score lié au stage atteint |
| **Justesse / pire coup** | Qualité des placements en fin de partie (`BlomixMoveAnalyzer`) — plus de hint en jeu (v6.1) |
| **BABYBOT / MINIBOT / BOBBOT / BOT10 / BOTSUPREME / BOT1** | Adversaires Duel locaux (`bot:baby` … `bot:supreme`). Noms non traduits. [BOT_DUEL.md](BOT_DUEL.md) |

---

## Modes de jeu

| Mode | Code / flag | Particularités |
|---|---|---|
| **Arcade** (solo stagé) | Mode par défaut | Timer par coup, 6 stages, lignes entrantes, bombes |
| **Zen** | `isZenMode` | Pas de timer, pas de stages, classement dédié |
| **Five** | `isFiveMode` | Pas de timer, pas de stages, ligne tous les **5**, classement `FiveMode`. Nom non traduit. |
| **Défi Arcade** | `isDailyChallengeMode` + Arcade | Même Arcade, file seedée UTC (`blomix-daily-v1`), 1 run / jour, clôture minuit UTC + 2 h, hub CloudKit + points podium GC `dailywins_arc` |
| **Défi Five** | `isDailyChallengeMode` + `isFiveMode` | Même Five, file seedée UTC (`blomix-five-v1`), 1 run / jour, CK `FiveDailyScore`, podium `dailywin_five` |
| **Défi Super** | `isDailyChallengeMode` + `isZenMode` + `dailyChallengeKind == .superDaily` | Zen seedé (`blomix-super-v1`), 0 bombe au départ, 1 run / jour, CK `SuperDailyScore`, podium `dailywin_super`, record de run `SuperMode`. Pas de score sur `ZenMode`. Débloqué après 7 jours UTC Arcade+Five. |
| **Référence BLOMIX** | `BlomixDailyGhost` | Score Arcade d’une run fantôme (lookahead 3 `computeOptimal`, Magix visés, bombes souples / Brix, sans timer). Ligne grise sous la date du hub : **Référence BLOMIX** + score — **pas** un joueur CloudKit, **pas** un optimum. |
| **Partie de défi en cours** | `DailyLiveScore`, `isProvisional` | Score sauvegardé, pas fini. Gris dans le hub du jour, mention **En cours**. Pas de +5 / +3 / +1. |
| **Duel** (PvP) | `BlomixPvPMatchCoordinator` | 1 vs 1 Game Center, RNG partagé, attaques |
| **BABYBOT / MINIBOT / BOBBOT / BOT10 / BOTSUPREME / BOT1** | spec `BOT_DUEL.md` | Adversaires Duel locaux. Classement Elo **in-app**, pas des `GKPlayer`. **Non joué**. |
| **Tutoriel** | `tutorialBlockQueue` | Séquence scriptée au premier lancement |

---

## Scoring (termes)

| Terme | Description |
|---|---|
| **Score de chaîne** | Points pour une chaîne (taille, couleur, multiplicateur) |
| **Bonus Brix** | +20 pts quand un Brix atteint 0 |
| **Bonus SAINTX** | +200 pts (× stage en Arcade) en plus du Brix laissé sur la grille |
| **Bonus grille vide** | +500 pts (× stage en Arcade) si une vague vide toute la grille — Arcade / Zen / Five |
| **Milestone** | Seuils HUD 100 / 1000 (animation score) |
| **Best score** | Record personnel (Game Center + local) |
| **Elo** | Classement compétitif Duel (`BlomixEloManager`) |
| **Arcade** | Mode solo stagé (UI ; code : mode défaut / `isInStagedSoloMode`) |
| **Duel** | Mode 1v1 (UI ; code : PvP) |

---

## Technique et architecture

| Terme | Fichier / type | Rôle |
|---|---|---|
| **SimGrid** | `BlomixMoveAnalyzer` | Copie de grille pour simulation |
| **Lookahead** | `BlomixMoveAnalyzer` | Exploration 3 niveaux (P0→P1→P2) |
| **Solo save v8** | `BlomixSoloSaveManager` | Arcade `blomix_solo_save_v2` + Zen `blomix_zen_save_v1` + Five `blomix_five_save_v1` (`isFiveMode`). `minReadableVersion` **7**. |
| **Skin** | `BlomixSkinCatalog` / `color_skins.json` | Palette de couleurs des blox (indépendant du thème chrome) |
| **Apparence** | `BlomixLook` | Les trois choix du joueur, dans cet ordre : **Encre** (toujours le clair), **Sombre** et **Clair** (Classique). Une installation neuve démarre en Encre. Une installation déjà là garde son choix. Sans clé, le repli reste le Classique sombre. Le thème chrome (`BlomixAppearance`) et le style (`.old` / `.new`) restent en dessous. |
| **Puits / capsule** | `BlomixSKButtonNode`, `BlomixUIButton` | Bouton 6.7 : creux dégradé skin + face chrome |
| **Juice / VFX** | `GameScene.swift` | Particules, animations, sons de feedback |
| **SFX procédural** | `BlomixProceduralSFX` | Sons générés en code (Magix, UI) |
| **L10n** | `BlomixL10n.swift` | Pont typé vers `Localizable.strings` |

---

## Abréviations HUD

| Abrév. | Signification |
|---|---|
| **P0 / P1 / P2** | Positions dans la file de blocs à venir |
| **LIGNE x/10** | Compteur avant prochaine ligne entrante |
| **Pile Duel** | Barre 0…50 à **droite** du gros score (`score % 50`) : puits fixe, gouttière peau |
| **GC** | Game Center |
| **GK** | GameKit (framework Apple) |

---

## Synonymes historiques (à éviter dans la doc)

| Ancien / alternatif | Terme canonique |
|---|---|
| Priks (seul) | **Brix** (nom joueur) ; `priks` reste l'identifiant code |
| Bloc spécial | **Bloc Magix** |
| Mode classique | **Solo stagé** |
| Multi | **PvP** |

---

*Mettre à jour ce glossaire lors de l'ajout d'un nouveau terme gameplay ou d'une variante Magix.*
