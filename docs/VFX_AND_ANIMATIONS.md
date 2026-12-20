# Blomix — Spécification VFX, animations et sons

> **Version de référence** : 8.8  
> **Sources principales** : `GameScene.swift`, `BlomixProceduralSFX.swift`, `BlomixSKButtonNode.swift`, `BlomixAmbientBlocksView.swift`  
> **Dernière mise à jour** : décembre 2026 (Néon Arcade, version 10.0). Le reste de cette spec décrit Classique et Encre.  
> Pistes d’amélioration (pas la spec) : [JUICE_PISTES.md](JUICE_PISTES.md)

---

## Méthodologie (bonne pratique)

Ce document suit le format **Juice Spec** / **VFX Bible**, utilisé en game dev pour documenter le « game feel » :

| Colonne | Rôle |
|---|---|
| **Déclencheur** | Événement gameplay qui lance l'effet |
| **Visuel** | Animation, particules, shader, overlay |
| **Audio** | Fichier `.wav`/`.mp3` ou son procédural |
| **Timing** | Durées, staggers, easings |
| **Paramètres clés** | Constantes nommées dans le code |
| **Réf. code** | Enum / fonction source |

**Organisation** : par **catégorie d'objet / d'événement**, pas par fichier source — plus lisible pour designers, sound designers et développeurs.

**Convention de timing** : toutes les durées sont en secondes sauf mention contraire. Les easings SpriteKit sont indiqués quand ils sont explicites (`easeOut`, `easeIn`, etc.).

---

## Inventaire des sons

### Sons fichiers (`BlomixMatchSFX` → `Sounds/`)

| ID enum | Fichier | Usage principal |
|---|---|---|
| `begin` | `begin.wav` | Début de partie |
| `place` | `place.wav` | Atterrissage blox isolé (groupe < 2) |
| `connectE` | `connect_E.wav` | Atterrissage → groupe de 2 |
| `connectF` | `connect_F.wav` | Atterrissage → groupe de 3 |
| `connectGb` | `connect_Gb.wav` | Atterrissage → groupe de 4 |
| `chainNew` | `chain_new.wav` | Chaîne niveau 0, taille 5 |
| `chainNewCascade1` | `chain_new-1.wav` | Chaîne 6–8 OU cascade niveau 1 |
| `chainNewCascade2` | `chain_new-2.wav` | Chaîne ≥ 9 OU cascade niveau ≥ 2 |
| `line` | `line.mp3` | Injection ligne entrante |
| `end` | `end.wav` | Game Over |
| `victory` | `victory.mp3` | Victoire PvP |
| `wrong` | `wrong.wav` | Colonne pleine (autres libres) |
| `emptyColumnClear` | `empty_coll.wav` | Colonne entièrement vidée |
| `pendingRandomLineBloopa` | `5251__noisecollector__bloopa01.aiff` | Apparition preview ligne (coup 9) |
| `priksVanish` | `prix.wav` | Brix disparaît (compteur → 0) |
| `transition` | `transition.wav` | Overlay de transition (stage, tuto) |
| `magix` | `magix.wav` | Atterrissage Magix (accord voix court, ex-chaîne Trace). Auteur : **Repeal**. Pas les sons d’effet (SAINTX, SCRUMBLX, procéduraux) |
| `magixFollow` | `magix_follow.wav` | Magix posé juste après un autre Magix (accord voix long). Auteur : **Repeal**. Une ligne entre les deux ne compte pas comme un coup |
| `bombLoad` | `gun_load.wav` | Activation mode bombe |
| `bomb` | `bomb.wav` | Explosion bombe |
| `cleanx` | `cleanx.wav` | Animation SAINTX (cleanx) |
| `scrumblx` | `scrumblx.wav` | Déclenchement SCRUMBLX |

En Néon, `playMatchSound` joue le `neon_*.wav` du même événement (`BlomixMatchSFX.neonFilename`). Le curseur de volume reste celui du nom Classique. `cleanx`, `scrumblx` et la disparition d’un Brix n’ont pas de fichier Néon : un Brix à 0 joue `prix.wav`. Un fichier absent rejoue le Classique. La sélection (groupe 2/3/4, taille de chaîne, cascade) ne change pas. Ces six fichiers sont les chimes 24 à 29. La pose reste `neon_place.wav`. `neon_line_preview.wav` (aperçu) est deux octaves plus bas que l’esquisse, durée gardée ; l’injection `neon_line.wav` ne change pas. L’arrivée d’un Magix joue `neon_magix.wav` (Powerup/success, GabrielAraujo, Freesound 242501, CC0, 0,90 s, crête ramenée à 0,72). Le Magix qui suit joue le même clip. Classique et Encre gardent `magix.wav` et `magix_follow.wav`. Tant qu’un Magix est dans la file, `neon_magix_queue.wav` boucle (8 s, 2:22–2:30, Unknown_Audio, Freesound 841915, CC BY 4.0, crête 0,80) : 0,10 / 0,25 / 0,50 du volume maître selon la 3ᵉ place, la 2ᵉ ou la pièce visée. Le lancer éteint la nappe, ou la baisse s’il en reste un. Pas de curseur. Classique, Encre, l’accueil et la Watch ne la jouent pas. `neon_frizzle.wav` est à part : fichier nivelé à 0,80 (la coupe culminait à 0,24), joué par `BlomixProceduralSFX` au douzième du volume maître, sans curseur, coalescence 0,20 s. Chaîne, groupe 2–4, pose, et chaque arc de l’accueil.

### Sons procéduraux (`BlomixProceduralSFX`)

Synthèse PCM en mémoire (44,1 kHz, pool de 14 `AVAudioPlayerNode`). Le frétillement Néon a un quinzième nœud, réservé, qui joue `neon_frizzle.wav` au douzième du volume maître. Les ticks Magix restent au volume maître (`BlomixMatchAudioSettings.shared.masterVolume`).

| Fonction | Déclencheur | Durée | Pitch / timbre | Gain |
|---|---|---|---|---|
| `playChromaxTick(step, total)` | CHROMAX : chaque case transformée | 0,055 s | C5→C6 selon `step/total` | 0,55 |
| `playCrosxPulse(ring)` | CROSSX / SLASHX : chaque anneau | 0,075 s | 700 Hz / 1,07^ring | 0,50 |
| `playBombxStain(rank, indexInRank)` | BOMBX : chaque case peinte (R0…R3) | 0,055–0,095 s | ~195→410 Hz selon rang ; tête de vague +20 % | 0,42–0,74 |
| `playTwistxFlip(index)` | TWISTX : chaque case swappée | 0,038 s | 880 Hz (pair) / 660 Hz (impair) | 0,45 |
| `playColorxRouletteClick(step)` | COLORX : étape roulette (0–4) | 0,055 s | 880→728 Hz (−38/step) | 0,60 |
| `playColorxDissolvePop()` | COLORX : dissolution par bloc | 0,030 s | 340–480 Hz aléatoire | 0,40 |
| `playBrixedImpact()` | BRIXED : flash initial | 0,210 s | Sweep 115→42 Hz + bruit | 0,70 |

Staggers audio Magix alignés sur les animations visuelles :
- CHROMAX : **0,08 s**/case
- CROSSX / SLASHX : **0,06 s**/anneau
- BOMBX : **0,055 s**/case (vagues R0→R3 ; R0 plus présent)
- TWISTX : **0,04 s**/case
- COLORX roulette : durées visuelles `[0,10, 0,15, 0,22, 0,30, 0,50]` s

### Musique (`BlomixMusicPlayer`)

Fichiers `Puzzle Game 2*.mp3` — un par stage solo (voir § Transitions).

---

## Calques z-order (repère scène)

| z | Élément |
|---|---|
| −10 | Fond noir |
| 0–5 | Grille, strip preview ligne, titre |
| 12 | HUD score, timer, compteurs |
| 17 | Hint ghost |
| 18 | Ghost preview (appui long) |
| 20 | Bloc en chute |
| 22 | Bombe en placement |
| 24 | Dissolution chaîne (sprites) |
| 34–38 | Particules score, bombe, milestones |
| 45–47 | Flash bombe, popup Magix |
| 46 | Ondes de choc bombe |
| 160 | Game Over focus rings |
| 200 | Overlay Game Over |
| 220 | Toast trophée (palier, overlay) |
| 250 | Overlay quitter / record perso |
| 300 | Overlay transition stage/tuto |

---

## 1. Placement de bloc (Blox, Brix, Magix)

### 1.1 Chute et atterrissage (`dropBlock`)

| | |
|---|---|
| **Déclencheur** | Tap colonne valide, bloc normal |
| **Réf. code** | `dropBlock`, `LandingBounce`, `FlightStretch`, `BrixLandingBounce`, `BrixFlightStretch` |

**Vol (commun Blox / Brix / Magix) :**
- Départ : position preview → snap instantané bas de colonne (`duration: 0`)
- Vitesse : `cellPoints × 8 / 0,25` ≈ **1280 pts/s** (identique pour tous les types)
- Durée montée : `max(0,07, distance / vitesse)` — `easeOut`
- De-stretch en vol : retour `(1,1)` en `easeIn`

**Tour en vol** (`flightSpinAction`) — Magix toujours, et tout bloc lâché après un appui long qui a montré la colonne ghost (≥ 0,12 s). Pas le ghost du timer ≤ 2 s, pas un tap court, pas la bombe.
- Un tour pile (±2π), sens 1 chance sur 2, sur **la durée de cette montée**
- easeOut quadratique, même famille que la montée : le tour se pose avec le bloc, droit à l’arrivée
- Le sprite de grille qui le remplace est à rotation 0. Chiffre Brix et symbole Magix tournent avec le sprite
- **Réduire les animations** : pas de tour. Vitesse, stretch, traîne et bounce inchangés

**Stretch en vol** (`flightStretchScales(for:)`) :

| Type | xScale | yScale | Enum |
|---|---|---|---|
| Blox / Magix | 0,82 | 1,25 | `FlightStretch` |
| Brix | 0,88 | 1,16 | `BrixFlightStretch` |

**Traînée de particules** (`makeTrailSpawnAction`) — Blox / Brix identiques ; Magix / bombe = palette d’orbite **par grain** :
- Intervalle spawn : **0,04 s** (~25/s)
- 3 traînées (centre + ±9 pt) + 4 micro-dots aléatoires
- Rayon dots : 1,8–3,0 pt (centre), 1,0–2,0 pt (latérales) — pas les rayons d’orbite (lisibilité à 1280 pt/s)
- Fade-out : **0,38 s**
- Couleur : blox = couleur skin ; brix = `priksSolidFillColor()` ; **Magix** = `bloxSKColors` aléatoire ; **bombe** (pose) = rouge / jaune / quasi-noir
- **Néon** : 1 ou 2 arcs rampent sur le contour de la pièce (carré arrondi, disque pour un Magix ou une bombe) et suivent sa position. Ils s’éteignent en 0,15 s à la pose. Derrière un blox, un Brix ou un Magix, trois arcs (environ 32–58 pt, halo 4 pt, âme 1,85 pt) de la couleur des arcs de cette pièce restent dans l’air sur 1 ou 2 cases et fondent avec la distance parcourue. Chaque arc de traînée est vertical (le bout sous le départ) et fait une dizaine de courts segments. La bombe n’a pas ce sillage. La durée de montée ne change pas. Classique et Encre gardent l’intervalle 0,04 s et les ronds

**Atterrissage** (`playLandingBounce`) — profil selon le type posé :

| | Blox / Magix | Brix |
|---|---|---|
| **Enum** | `LandingBounce` | `BrixLandingBounce` |
| **Total** | **0,15 s** | **0,12 s** |
| A — squash | 0,09 s · y + h×0,055 · x 1,32 / y 0,78 | 0,07 s · y + h×0,035 · x 1,18 / y 0,86 |
| B — rebond | 0,03 s · y − h×0,13 · x 0,94 / y 1,15 | 0,025 s · y − h×0,07 · x 0,97 / y 1,08 |
| C — settle | 0,03 s · retour p0 · x/y 1,0 | 0,025 s · idem |

**Particules impact** (`spawnLandingImpactSparkles`) — couleur du bloc ; pose **et** compactage :
- Blox — éjection : 12 ronds, **0,22 s**, rayon 0,8–1,8 pt, drift 12–26 pt
- Brix — éjection : **6–8 micro-carrés**, côté 1,5–2,5 pt, même drift / durée ; **pas** de vol HUD (≠ mort)
- Poudre (les deux) : 38 ronds, **0,80 s**, rayon 0,5–1,2 pt, drift 1–5 pt
- **Néon** : éjection et poudre sont des arcs électriques. Mêmes comptes, mêmes durées. Les étoiles de présence d’un Brix qui meurt restent des étoiles

**Gerbe Magix** (`spawnMagixLandingBurst`) — **à la place** de l’impact blanc, tous Magix identiques :
- 40–48 ronds r **1,0–1,8 pt** (même matière que l’orbite preview)
- Couleur = palette blox du skin, **par** particule
- Spawn sur l’anneau du disque (±4 pt), vol radial **+24–52 pt**, **0,34 s** `easeInEaseOut`
- Fade 0 → 0,85 en 0,05 s puis 0 ; z 37 ; **scène** (pas enfant du sprite)
- Ne retarde pas l’effet Magix (toujours après bounce **0,15 s**)

**Sons d'atterrissage** (`landingFeel`) :

| Groupe formé | Son |
|---|---|
| 1 (isolé) | `place` |
| 2 connexes | `connectE` |
| 3 connexes | `connectF` |
| 4 connexes | `connectGb` |
| ≥ 5 (chaîne) | *(aucun — le son chaîne prend le relais)* |
| Magix | `magix` |
| Brix | `place` |

**Haptique d’arrivée** (même instant que le son ; voir § 12) : pose douce, connect 2/3/4 de plus en plus net, Magix medium, refus de colonne sourd. Une chaîne (≥ 5) ne tape pas ici : les deux impulsions partent au début de la dissolution.

**Voisins** (`nudgeNeighbors`) — pose seule, pas la ligne entrante :
- 8 voisins occupés, diagonales comprises. Pas la case qui rebondit
- Même couleur de Blox : **2 pt vers** la case. Autre Blox, Brix ou Magix : **2 pt loin** d’elle. Même distance en diagonal
- 0,04 s aller + 0,06 s retour (`neighborNudge`)
- Fini avant la dissolution (attente bounce 0,15 s / 0,12 s)
- **Réduire les animations** : pas de coup

**Délai post-bounce** : `landingBounceTotalDuration(for:)` (0,15 s blox / 0,12 s brix) avant `resolveChains()` ou effet Magix. Le coup de voisin n’allonge pas cette attente.

**Ligne entrante** : stretch proportionnel par colonne via `flightStretchScales(for:)` ; bounce et délai post-ligne adaptés au type de chaque case. Encre : Blox et Brix montent sans étirement, à vitesse constante (les colonnes courtes ne ralentissent plus avant la case). Le gonflement part en même temps sur les 8 cases. L’attente avant `resolveChains()` ne change pas.

### 1.2 Preview bloc courant

| Effet | Paramètres |
|---|---|
| Respiration (`previewBreathKey`) | scale 1,0↔1,2, **0,5 s**/phase, `easeInEaseOut`, infini |
| Jitter imminent ligne (`startPreviewJitter`) | cycle **0,85 s**, amplitude X **±1,6**, Y **±0,9** pt, sin/cos ×1,7 fréquence. **Réduire les animations** : la respiration calme reste |
| Stop | snap scale 1,0 en **0,06 s** |

### 1.3 Ghost preview (appui long ≥ 120 ms)

| | |
|---|---|
| **Déclencheur** | `ghostHoldDelay = 0,12 s` maintenu |
| **Visuel** | Colonne : cases vides, sprite couleur du token `ghostColumnHighlight` (sombre ~`#444` α 0,9 ; clair `#E6DCC8` α 0,92). Bloc fantôme α **0,55**, même construction que la grille (`makeSolidGameplayBlockSprite`). Pas de `SKShapeNode`, pas de texture 1×1 partagée : une texture UIGraphics statique reste blanche jusqu’au prochain lancement du processus. |
| **z** | container **18** ; cases **1**, bloc fantôme **2** |
| **Audio** | — |
| **Réf.** | `showGhostPreview`, `ghostHoldTimer`, `hideDropGhostVisuals` |
| **Sortie** | Masqué maison / overlay sauvegarde / overlay quitter / accueil (`clearAutoDropAim`). Colonne auto-drop conservée pendant pause chrome ; réaffichée si ≤ 2 s. Timeout (Arcade / Défi / Duel) : si l’appui est encore là, drop **dans cette colonne**. |

### 1.4 Colonne invalide

| Son | `wrong` |
| Haptique | tap sourd (voir § 12). La colonne pleine sans autre issue passe par le game over, choc lourd. |

---

## 2. Rendu des blocs

### 2.1 Blox couleur

- Sprite plein 36×36 pt (`cellPoints − 4`), coins droits, couleur unie (`SKSpriteNode(color:)`, pas de texture en cache)
- **Jonctions** : barres H 4×36 / V 36×4 / diagonales entre voisins même couleur (`junction_*`, z ≈ 2)
  - **Chaîne / cascade** : la barre fond avec le **premier** des deux blox (`min(index) × 0,04 s`, 0,20 s, z 25, squash dans l’épaisseur du joint). Pas de retrait à t = 0.
  - **Magix peinture, COLORX roulette, bombe, compactage, réarrangements** : `removeBloxJunctionElementsTouching` immédiat (le réseau est cassé, ce n’est pas une mort de groupe).
- Couleurs : skin actif (`BlomixSkinCatalog`)

### 2.2 Brix (Priks)

- Fond couleur `priks` du skin
- Chiffre centré, police joueur ; taille ×0,72 si valeur ≥ 10
- Teinte du glyphe : mix `prikstext` → fond `priks` selon le compteur (`priksDigitSKColor(remainingHits:)`). n ≥ 4 = 100 % glyphe ; 3 = 80 % ; 2 = 60 % ; 1 = 40 %. Swap au pic du −1, même cran que le texte.
- **Encre, −1** : le glyphe s’efface puis se retrace (§4.1). Le Classique garde le pulse. Le bloc ne bouge pas.
- Pas d'animation idle

### 2.3 Blocs Magix (rendu continu)

| Élément | Paramètres |
|---|---|
| Forme | **Disque inscrit** (taille bombe : `cell − 4 pt`) + couronne noire (même recette shader que la bombe). **Encre** : le shader de palette est le même ; la texture est un masque (lavis des Blox au centre, couronne d’encre à épaisseur variable). Classique reste le `smoothstep` circulaire. |
| Shader | Dégradé 6 couleurs animé via `u_time` (GLSL) |
| Halo (`magixGlow`) | Spread **16 pt**, α pulse 0,28↔0,55, cycle **1,2 s**. **Encre** : pas de sprite. Le spread reste la distance de vol des orbites. |
| Particules orbitales | Spawn **0,12 ± 0,06 s**, **2–3** grains/burst (~2/3 petits r 0,40–0,80, le reste 1,0–1,8). Naissance dans la **couronne colorée** (épaisseur = 2 liserés noirs, UV 0,38←0,50). Vol jusqu’au **bord du halo** (spread 16 pt) en **1,55 s** ; opaque pendant le disque + halo interne (fade in 0,25 / hold 0,80) ; fade out **0,50 s** au bout du halo. α 0,82, z 1. Même recette bombe (`SpecialOrbitJuice`). Encre : mêmes grains, sans le voile. |
| Symbole | Police ×0,69 hauteur bloc, noir, z 5 |
| En chute | Même rendu via `makeMagixShaderSprite` |
| Après effet | Blox / Brix restants **carrés** |

### 2.4 Bombe (sprite HUD + chute)

- Disque + couronne noire (shader). **Encre** : même cycle noir → rouge → jaune, lavis au centre, couronne d’encre (autre graine que le Magix). Pas de halo. L’icône de stock est repeinte au gel du style, comme la bombe armée dans la file. Classique : couronne géométrique et halo.
- Shader noir → rouge → jaune (cycle 3 couleurs)
- Orbites : **même géométrie** que Magix (`SpecialOrbitJuice`) ; dots rouge / jaune / quasi-noir. Halo : Classique seulement, même sprite que le Magix.
- Chiffre « nuke » si stage ≥ 2
- Activation : `bombLoad` ; tremblement pré-explosion **0,3 s** (±6 pt, 6 oscillations × 0,05 s)

---

## 3. Chaînes et cascades

### 3.1 Dissolution (`animateWinningChainDisappearance`)

| | |
|---|---|
| **Déclencheur** | Groupe ≥ 5 détecté |
| **Haptique** | deux transients Core Haptics à 0 et 0,04 s (intensité 0,48 → 0,82). Repli : deux `UIImpact` `.light` |
| **Son** | `playChainClearSound` (voir tableau ci-dessous) |
| **Stagger** | Vague 1 : **0,04 s**/case. Vague 2 : **0,028 s**. Vague 3+ : **0,020 s**. Ordre ligne→colonne. **Réduire les animations** : toujours 0,04 s |
| **Shake** | Vague 2 : intensity **1,4** au début de la dissolution. Vague 3+ : **2,0**. Vague 1 (y compris CONNECT seul) : rien. Pas un second shake avec le texte. **Réduire les animations** : pas de shake |
| **Réf.** | `ChainClearFeedback.waveFeel` |

**Par case, Classique (durée totale ≈ 0,50 s) :**

| Étape | Durée | Détail |
|---|---|---|
| Scale up | 0,20 s | ×1,30, `easeOut` |
| Pop dots | instant | `spawnChainPopDots` |
| Scale down + brighten | 0,16 s | lerp blanc 30 %, `easeInEaseOut` |
| Fade | 0,14 s | α → 0 |

**Encre** : mêmes durées, même instant de paillettes. Pas de pop ni d’éclaircissement. La tache se contracte vers le centre de la case (ancre 0,5) : ×0,55 en 0,20 s, ×0,16 en 0,16 s, puis pincement ×0,02 et fondu ensemble sur 0,14 s. Pendant ces 0,36 s de retrait, le contour passe du carré au cercle inscrit (les côtés restent, les coins rentrent, ease smoothstep). Le pincement est déjà rond. La couleur reste saturée. Le placeholder sous le fondu est transparent : le papier apparaît autour de la tache. Dès la séparation, chaque case montre le tampon de son adresse, le même qu’une case seule au repos. Deux cases de même couleur n’ont pas le même motif. Ce n’est pas le tampon de la file. Les 64 tampons sont peints une fois hors du fil, au début de la partie. La séparation ne fait que poser le masque déjà en cache.

**Jonctions** : pas de `remove` à t = 0. Chaque barre H/V/D part avec le premier blox du couple (`dissolveBloxJunctionsWithChainCells`). H : `xScale` → 0,02 ; V : `yScale` → 0,02 ; D : les deux. Fade 0,20 s `easeOut`, z 25 pendant la fonte. Combo / cascade = le même path (le `drawGrid` inter-vague recoud le reste).

**Placeholder gris** (`cell_dissolve_bg_*`) sous le sprite pendant le fondu.

**Particules dissolution** (`spawnChainPopDots`) :
- 7–10 dots : vague 1 r **2,0–3,5** pt ; vague 2 r **2,6–4,4** ; vague 3+ r **3,2–5,2**. + 10 micro-dots r **1,5** pt (inchangés). COLORX / SAINTX / bombe, et **Réduire les animations**, gardent le rayon de la vague 1
- **Vol vers le gros score** à **vitesse constante** (~820 pt/s = 0,25 s du centre de grille au score), `easeIn`, plancher **0,12 s**
- Pas de chute / fondu ; spawn au pic du scale-up
- Couleur = couleur exacte du blox
- HUD : le roulement **part à la première** arrivée et **s’arrête à la dernière**. Compactage / cascade / saisie **n’attendent pas**.
- Dots du `+N` : plus de vol t0. Le glyphe se brise à **t = 0,58 s** (voir § 8.1) ; les paillettes de cases restent indépendantes.
- **Magix** : si la chaîne est née d’un Magix (peinture CHROMAX / CROSSX / SLASHX / TWISTX / BOMBX, ou cascade après COLORX / SAINTX / BRIXED / SCRUMBLX), **+10 grains d’orbite** locaux au même pic (`spawnSpecialOrbitLingerSparks`, palette Magix, pas HUD). Coup joueur ou bombe : pas de linger Magix.

### 3.2 Sons de chaîne (`playChainClearSound`)

| `chainSeriesLevel` | Taille max vague | Son |
|---|---|---|
| 0 | 5 | `chainNew` |
| 0 | 6–8 | `chainNewCascade1` |
| 0 | ≥ 9 | `chainNewCascade2` |
| 1 | * | `chainNewCascade1` |
| ≥ 2 | * | `chainNewCascade2` |

En Néon, les trois lignes deviennent `neon_chain.wav`, `neon_chain_1.wav` et `neon_chain_2.wav` : les chimes `27`, `28` et `29`. Les groupes de 2, 3 et 4 sont les chimes `24`, `25` et `26`. La pose ne change pas. Le débit (`playbackRate` sur `chainNew` seulement) reste disponible.

### 3.3 Compactage (`CompactRiseAnimation`)

| Durée file de jeu | **0,20 s** (premier départ → dernière arrivée) |
| Stagger colonne | Le blox **le plus haut** (près du trou) part le premier, puis celui d’en dessous, etc. **0,018 s**/blox, budget max **0,06 s** (vol min **0,14 s**). Même durée de vol dans la colonne ; tout le monde atterrit à 0,20 s. Colonnes indépendantes. |
| Stretch en montée | Même profil que le lancer (`FlightStretch` 0,82/1,25 ; Brix plus discret) ; destretch pendant le vol (pas pendant l’attente). |
| Bounce + paillettes | À l’arrivée, **cosmétique** (`playCompactLandingJuice`) : squash/stretch/settle + 2 couches d’impact. **N’attend pas** cascade / saisie. Pas de son `place` / `connect`. |
| Voisins immobiles | Après le bounce : **1 pt** vers l’arrivée si même couleur de Blox, sinon loin (8 voisins). Une fois, direction moyenne si plusieurs. Pas les blocs qui rebondissent. **Réduire les animations** : rien. |
| Cascade pendant bounce | La dissolution **annule** le bounce (et le coup de voisin) et recale scale/position. |
| Déclencheur | Après vidage + décrément Brix |
| Encre | La tache montrée pendant la montée garde la teinte posée avant le tassement. On ne relit pas la grille : elle contient déjà le blox qui arrive sur la case de départ. `drawGrid` à l’arrivée reforme les pièces |

### 3.4 Cascade

| Pause entre vagues | `cascadeBeatDuration` = **0,07 s** (le crescendo ne l’allonge pas, ni le compactage 0,20 s) |
| Puis | `chainSeriesLevel += 1` → re-scan |

### 3.5 Popup COMBO (`spawnComboLabelPopup`)

Commentaire, pas la monnaie. Le `+N` (62 pt, grow 0,58 s) reste devant. Le shake est celui de la dissolution (§3.1), pas celui du texte. Jamais de vol vers le HUD.

| Niveau | Texte | Délai |
|---|---|---|
| 1 | COMBO | 0,72 s |
| ≥ 2 | SUPER / COMBO (2 lignes, écart 36 pt) | 0,72 s |

- Police **40** pt (couleur de la plus grande composante)
- Grow scale **0,55→1,0** en **0,36 s** `easeOut`
- Shrink 1,0→**0,82** + fade **0,28 s**
- **Réduire les animations** : même délai, fondu d’entrée **0,12 s** à l’échelle 1, puis fondu de sortie. Pas de scale

### 3.6 CONNECT (pont latéral)

| | |
|---|---|
| **Déclencheur** | Composante chaîne qui touche col 0 **et** col 7 |
| **Score** | +100 (puis × stage Arcade) ; inclus dans le `+N` de la composante |
| **Popup** | **CONNECT**, même cinématique que COMBO (delay 0,72 s, 40 pt, pas de shake). Si COMBO la même vague : CONNECT **52** pt plus haut |
| **Flash** | Point chrome (r 3,6 pt, blanc Sombre / noir Clair) sur la **face externe** d’un blox mur G et d’un blox mur D (paire à plus petit écart de ligne). Départ = stagger de **cette** case ; grow 0,20 s puis fade 0,30 s (fenêtre de dissolution) |
| **Pont** | Trait chrome (même teinte, largeur 3,2 pt) : face G → centres du **plus court chemin 8-connexe dans la composante** → face D. Fade in / hold / fade out dans la fenêtre stagger des blox du chemin (≤ compactage). `z` 25,8 (sous les points). Pas enfant des sprites. |
| **Réf.** | `LateralConnectBonus`, `spawnConnectLabelPopup`, `spawnLateralConnectFlash`, `spawnLateralConnectPath` |

---

## 4. Brix (Priks)

### 4.1 Décrément (compteur > 0)

- Le **bloc** ne bouge pas (pas de scale / colorize), Classique et Encre.
- **Classique** — le **chiffre** : ×1,0 → ×**1,3** en **0,12 s** (`easeOut`) ; **au pic** le texte **et** la teinte passent à n−1 (4 reste le glyphe plein, puis −20 % de glyphe par cran) ; retour ×1,0 en **0,60 s** (`easeInEaseOut`). Pas de SFX.
- **Encre** — même durée **0,72 s**, sans scale. Le glyphe Chelsea s’efface en **0,12 s** (`easeOut` : la fin du contour part la première), puis le nouveau se trace en **0,60 s** (`easeInEaseOut` : le trait part du haut du contour). Le texte et la teinte changent au même instant que le pic Classique. Au repos, le chiffre redevient le label. Pas de SFX. Si le trait ne se prépare pas, le texte change quand même à 0,12 s, sans pulse. À l’ouverture d’une partie Encre (et au retour au premier plan), les masques **0–9** partent hors du fil et un sprite de 2 pt, sous le papier, compile le shader. Le premier chiffre n’attend donc plus cette préparation.
- Plusieurs Brix dans la même vague : stagger **0,04 s**/chiffre, ordre `(ligne, colonne)` (même famille que la dissolution). Le compactage attend le dernier swap (les **0,12 s**), pas la fin du trait.
- **SCRUMBLX** : même anim, **avant** le décalage des lignes (`max(flash 0,18 s, dernier swap)`). Le settle Classique, comme le trait Encre, peut continuer pendant le slide.

### 4.2 Disparition (`animateVanishingPriks`)

| | |
|---|---|
| **Déclencheur** | Compteur → 0 (chaîne adjacente, SCRUMBLX, BRIXED…) |
| **Durée totale** | `BrixVanishFeedback.totalDuration` = **0,20 s** |
| **Réf. code** | `BrixVanishFeedback`, `spawnBrixVanishSquareDots`, `spawnBrixVanishPresenceStars` |

**Séquence par Brix :**

| Phase | Durée | Détail |
|---|---|---|
| Pop | 0,07 s | scale → 1,10, flash blanc 35 %, `easeOut` |
| Paillettes carrées | instant | `spawnBrixVanishSquareDots` (voir ci-dessous) |
| Étoiles de présence | instant | `spawnBrixVanishPresenceStars` — 3 étoiles 4 branches dans la case |
| Implosion | 0,13 s | scale → 0,55, fade α→0, wobble ±54° (`π×0,3`), `easeIn` |
| Chiffre | 0,10 s | fade du label en parallèle de l'implosion |

**Encre** : pas de pop, pas de flash blanc, pas de rotation. Même aspiration que la chaîne (§3.1), y compris le passage du carré au cercle : ×0,55 en 0,20 s, ×0,16 en 0,16 s, puis ×0,02 et fondu sur 0,14 s (0,50 s). Le chiffre rétrécit avec la tache. Paillettes, étoiles et grains d’orbite partent à 0,20 s. Les paillettes sont des ronds dont le diamètre est le côté du carré Classique (4–7 pt, micro 3 pt), même nombre, même vol. L’attente avant le redessin est 0,50 s, et le `+N` part à 0,20 s. Le tableau ci-dessus reste celui du Classique.

**Paillettes carrées** (même vol HUD que les blox, forme carrée en Classique, ronds en Encre) :
- 11–15 pièces principales (côté ou diamètre 4–7 pt) + 15 micro (3 pt). Carrés en Classique, ronds en Encre
- Spawn au pic du pop (t = **0,07 s**) en Classique, à **0,20 s** en Encre, dans la case
- Vol vers le gros score à **~824 pt/s**, `easeIn`, plancher **0,12 s** (pas de chute / fondu)
- Couleur = teinte brix du skin (`priksSolidFillColor()`)

**Étoiles de présence** (restent dans la case, **pas** de vol HUD) :
- **3** étoiles 4 branches, rayon 5–7 pt, spread `±0,42 × case`
- Spawn au pic du pop (même t que les carrés)
- Rotation continue, sens et période tirés au sort (0,55–1,10 s / tour)
- Couleur = fond Brix du skin (`priksSolidFillColor()`), Classique et Encre
- Hold 0,41 s puis fade 0,23 s. Compactage **n’attend pas**. Nœuds scène, pas enfants du sprite.

**Son** : `priksVanish` ; stagger **0,07 s** si plusieurs Brix disparaissent ensemble.

**Score** : `+20` pts / Brix, un `+N` au centroïde (couleur Brix, shatter comme les chaînes), **au pic du pop** (même t que les carrés). Roulement HUD **linéaire** : **première** paillette → **dernière** (+ **0,08 s** de marge). Compactage / cascade **n’attendent pas**.

SCRUMBLX : paillettes + étoiles + `+N` au trou (pas d’aspiration : le slide suit). **Bombe** : mêmes étoiles dans chaque case Brix au pic ×1,25 (explosion inchangée). En Encre, ces paillettes Brix sont des ronds du même diamètre ; le geste SCRUMBLX et le geste de la bombe ne changent pas.

**Magix** : si le Brix → 0 est causé par un Magix (BRIXED, SCRUMBLX, ou décrément adjacent d’une chaîne Magix), **+10 grains d’orbite** Magix au pic du pop (en plus des carrés HUD / étoiles). Chaîne joueur / bombe : pas de linger Magix.

---

## 5. Bombe

### 5.1 Séquence complète (`placeBombAtCell` → `animateBombExplosionAtLanding`)

| Étape | Timing | Détail |
|---|---|---|
| Placement sprite | — | Shader bombe, z 22 |
| Tremblement | **0,3 s** | ±6 pt horizontal |
| Explosion | voir §5.2 | |
| Score | pic scale-up (t ≈ 0,12 s) | +10 pts centre + +20/Brix ; paillettes HUD (ronds blox / carrés Brix) au même pic, stagger 0,02 s/case. **Étoiles de présence** dans chaque case Brix (même recette §4.2). Compactage **n’attend pas** le HUD |
| Compactage | 0,20 s | puis cascades depuis `chainSeriesLevel = 1` |

Zone logique : **3×3** (Zen / Duel / tuto / Arcade L1) ; en Arcade L2+ : 3×3 + bras cardinaux (`bombCrossArmLength` = index de stage), texture HUD **nuke**. L’anim de destruction ci-dessous s’applique à **toutes** les cases de `bombAffectedCells` (le nom « Blocs 3×3 » est historique).

### 5.2 Explosion visuelle (`BombExplosionFeedback`)

**Audio / haptique** : `bomb` + `hapticHeavy()` + `shakeScreen(2,5)`

| Élément | Paramètres |
|---|---|
| Flash central | rayon 28 pt, α 0,9→0, scale→0,1, **0,15 s** |
| Ondes de choc | 5 anneaux, stagger **0,09 s**, durée **0,52 s**/anneau, scale 1→3,5 ; 2 premiers **jaunes**, 3 suivants blancs |
| Particules radiales | 50 dots blancs, v 60–200 pts/s, flight 0,30–0,65 s |
| Blocs 3×3 | stagger **0,02 s**/case ; push radial 12–20 pt (**0,18 s**) ; scale up ×1,25 (**0,12 s**) ; rotation 15–30° (**0,2 s**) ; collapse scale→0,01 + fade (**0,22 s**) |
| Paillettes score | au pic ×1,25 : ronds blox (`spawnChainPopDots`) / carrés Brix (`spawnBrixVanishSquareDots`, ronds du même diamètre en Encre) → HUD ~824 pt/s. Anim des blocs **inchangée**. 50 dots blancs **restent** (pas HUD) |
| Grains d’orbite | **+10** / case occupée, même recette idle (`SpecialOrbitJuice`), palette bombe, vol local ~16 pt **1,55 s**, z 37, nœuds scène. **Pas** vers le score. Compactage n’attend pas. `spawnSpecialOrbitLingerSparks` |

**Emitters SKEmitterNode** (option `spawnEmitter: true`, non utilisé en solo actuel) :
- Gerbe blanche : 72 particules, lifetime 0,32 s, speed 100±60
- Débris colorés : jusqu'à 3 couleurs, 16 particules/couleur
- Durée holder : **0,4 s**

### 5.3 Animation bombe gagnée (`spawnBombEarnedAnimation`)

*Legacy — barre bombe supprimée ; code conservé.*
- Bombe volante 0,52 s vers icône HUD ; 12 dots transfert ; pulse compteur ×1,6

---

## 6. Blocs Magix — effets à l'atterrissage

**Encre — ne pas réécrire le geste.** CHROMAX, CROSSX, SLASHX, BOMBX, TWISTX, BRIXED, la roulette COLORX et SCRUMBLX jouent comme en Classique, pop compris (0,5 → environ ×1,35 ou ×1,40 → 1, puis retour). On ne retire pas ce pop, et on ne le remplace pas par une case à l’échelle 1. Une case ne devient jamais ×3 ou ×4 : poser un masque aquarelle ne change pas `sprite.size` pendant un scale. **Seule la disparition** des blox et des Brix diffère : aspiration vers le centre (`inkCenterSuckAction` — chaîne, Brix à 0, COLORX, SAINTX). Pas le blast bombe, pas le trou SCRUMBLX.

**Pose commune** (avant l’effet) : bounce blox **0,15 s** + gerbe palette §1.1 (`spawnMagixLandingBurst`). Popup nom : `spawnMagixNamePopup` — texte 22 pt, montée **44 pt** en **0,85 s**, fade après **0,38 s**.

**Langue linger** : toute disparition de blox / Brix **causée par un Magix** (wipe direct **ou** chaînes / cascades / Brix → 0 après peinture) reçoit ~10 grains d’orbite Magix (`spawnSpecialOrbitLingerSparks`) au pic, en plus du HUD. Compactage n’attend pas. Bombe : linger sur le blast seulement (§5.2). Flag `magixCausedDisappearLinger` de `applyMagixEffect` jusqu’à la fin des cascades (pas persisté).

### 6.1 CHROMAX

| | |
|---|---|
| **Visuel** | Chemin serpentin ≤ 15 cases → couleur aléatoire. **Case d’atterrissage** : le disque **mue** en blox (strip aura, pulse ×1,18). Autres cases : pop 0,5→1,4→1,0 |
| **Timing** | **0,08 s**/case + pause finale 0,12 s |
| **Audio** | `playChromaxTick` procédural |
| **Suite** | `resolveChains()` — chaînes / Brix → 0 nés de la peinture : linger Magix (§3.1 / §4.2) |

### 6.2 BRIXED

| | |
|---|---|
| **Visuel** | Le disque **mue** en Brix(9) (même sprite, pulse ×1,18) ; flash blanc α 0,85 sur tous les Brix, **0,20 s** |
| **Logique** | Devient Brix(9) ; **détruit** tous les autres Brix (+20 chacun) |
| **Audio** | `playBrixedImpact()` |
| **Orbite locale** | Au pic du pop : +10 grains palette Magix / case (en plus des carrés HUD) |
| **Suite** | Gravité + `resolveChains()` — chaînes / Brix suivants : même linger |

### 6.3 CROSSX

| | |
|---|---|
| **Visuel** | Ligne + colonne → couleur aléatoire ; expansion par distance Manhattan. **Centre** : mue du disque ; autres cases : pop 0,5→1,35→1,0 |
| **Timing** | **0,06 s**/anneau |
| **Audio** | `playCrosxPulse(ring)` |
| **Suite** | `resolveChains()` — chaînes / Brix → 0 nés de la peinture : linger Magix (§3.1 / §4.2) |

### 6.3b SLASHX

Même pipeline que CROSSX (`applyMagixAxisPaint`) : une couleur, pop, `playCrosxPulse`, puis `resolveChains()`. Géométrie = **deux diagonales** ; anneaux = `|Δrow|`.

| | |
|---|---|
| **Visuel** | Diagonales → couleur aléatoire ; expansion depuis le centre. **Centre** : mue du disque |
| **Timing** | **0,06 s**/anneau (identique CROSSX) |
| **Audio** | `playCrosxPulse(ring)` (cousin) |
| **Suite** | `resolveChains()` — chaînes / Brix → 0 nés de la peinture : linger Magix (§3.1 / §4.2) |

### 6.4 SCRUMBLX

| | |
|---|---|
| **Visuel** | Gerbe palette **consommation** + flash blanc sprite ; **chiffres Brix −1** (même anim §4.1) avant le mélange ; décalage horizontal par ligne 1–7 cases, wrap-around ; **0,08 s**/cran, délai **0,3 s** entre lignes ; **placeholders gris** (`white: 0.12`) sur cases vidées (Brix −1→0, atterrissage) pour l’animation. Brix → 0 : carrés HUD + **+10 grains d’orbite Magix** (linger, pas score) |
| **Logique** | −1 tous Brix avant shift |
| **Audio** | `scrumblx` + `priksVanish` staggeré pour Brix à 0 |
| **Fin d’anim** | Attente = **max** sur toutes les lignes de `preShiftHold + idx×0,3 + steps×0,08` (`preShiftHold = max(flash 0,18 s, dernier swap chiffre)`) ; réapplication idempotente des shifts depuis snapshot pré-décalage ; `drawGrid` puis compaction vers le haut |
| **Suite** | compaction animée + `resolveChains()` — chaînes / Brix suivants : linger Magix |

### 6.5 COLORX

| | |
|---|---|
| **Visuel** | Roulette 5 étapes sur sprite ; overlays blancs α 0,70 **taille blox** (`cell.size`) sur la couleur courante ; **jonctions H/V/D retirées avant** le 1er overlay. **Encre** : chaque teinte est une tache (`applyJelly`), et le flash reprend le masque du blox. Classique : aplat. |
| **Timing** | `[0,10, 0,15, 0,22, 0,30, 0,50]` s/étape ; pop scale ×1,25 |
| **Fin du disque** | gerbe palette consommation + fade **0,18 s** (avant la dissolution des blox) |
| **Dissolution** | stagger **0,025 s**/bloc ; max 8 pops audio au départ. Classique : scale 1,30 (0,10 s) → paillettes HUD **et** +10 grains d’orbite Magix → 0,01 + fade 0,14 s ; attente **0,26 s** après le dernier départ. Encre : aspiration §3.1 (0,50 s), paillettes à 0,20 s ; le redessin attend ces 0,50 s. Le voile blanc suit la même fenêtre. |
| **Audio** | `playColorxRouletteClick` + `playColorxDissolvePop` |
| **Score** | Formule chaîne sur le nombre de blocs effacés |
| **Suite** | compaction + `resolveChains()` — cascades suivantes : même linger |

### 6.6 SAINTX (cleanx)

| | |
|---|---|
| **Visuel** | Overlay blanc 0,1→1,0 sur toutes les cases, **2,0 s** ; cycle couleurs 0,40 s/bloc |
| **Dissolution** | Fade overlay 0,20 s. Classique : paillettes et grains d’orbite tout de suite, puis scale 1,30→0,01 ; redessin à 0,30 s. Encre : aspiration §3.1 à la place de ce scale, paillettes à 0,20 s, redessin à 0,50 s. Le pop ×1,25 du Brix déposé et le lavage de 2 s ne changent pas. |
| **Transform** | Dès l’atterrissage : SAINTX → Brix visuel **0** ; le chiffre défile linéairement jusqu’à **N** pile à l’explosion (2,2 s) |
| **Audio** | `cleanx` |
| **Score** | +200 pts (× stage en Arcade) + Brix(N) sur grille. Le gros score part avec le blanchiment, ease-out (exposant 1,5), et atteint le total à la dernière paillette des cases (+ 0,08 s). Le `+N` reste à l’explosion et ne relance pas le chiffre. Durée de l’animation inchangée |
| **Suite** | compaction + `resolveChains()` — cascades suivantes : linger Magix |

### 6.7 TWISTX

| | |
|---|---|
| **Visuel** | Disque **consommé** (gerbe palette + fade 0,18 s) ; swap couleur↔Brix case par case, ordre mélangé |
| **Timing** | stagger **0,04 s** ; scale pop 0,5→1,35→1,0 |
| **Audio** | `playTwistxFlip(index)` |
| **Suite** | `resolveChains()` — chaînes / Brix → 0 nés du swap : linger Magix (§3.1 / §4.2) |

### 6.8 BOMBX

| | |
|---|---|
| **Visuel** | Tâche 3 rangs sur cases occupées. **Rang 0** : mue du disque ; autres : pop 0,5→1,35→1,0 |
| **Timing** | **0,055 s**/case (R0→R1→R2→R3) + pause finale 0,12 s |
| **Audio** | `playBombxStain(rank, indexInRank)` — R0 plus fort/long, pitch monte avec le rang ; pas `bomb.wav` / bombLoad |
| **Suite** | `resolveChains()` ; dots couleur → HUD bombe (+1) ; chaînes / Brix nés de la tâche : linger Magix |

---

## 7. Ligne entrante (tous les 10 coups)

### 7.1 Preview (`refreshPendingBottomLinePreview`)

| | |
|---|---|
| **Déclencheur** | Dernier coup de la période (`% 10 == 9`, ou `% 5 == 4` en Five) ou attaque PvP |
| **Visuel** | 8 demi-cases masquées (crop 50 % bas) sous la grille. Néon : le sprite est descendu pour que le haut du tube reste dans la fenêtre (au centre, seuls les flancs passaient). La montée part de ce centre. Classique et Encre restent au milieu de la demi-case |
| **Jitter** | cycle **0,85 s**, X ±1,6 / Y ±0,9 pt (sin/cos), sur la bande |
| **Respiration** | chaque case 1,0↔**1,08**, **0,21 s**/phase. Le nœud bande reste à l’origine scène (un scale dessus déformerait la ligne) |
| **Réduire les animations** | bande et son inchangés ; pas de jitter, pas de respiration |
| **Son** | `pendingRandomLineBloopa` (une fois par apparition). En Néon, `neon_line_preview.wav` est deux octaves plus bas, durée gardée (~0,62 s) |

### 7.2 Injection (`addRandomLinePushingGridUp`)

| | |
|---|---|
| **Déclencheur** | `moveCount % 10 == 0` (Five : `% 5 == 0`) |
| **Anticipation** | le plateau monte de **2 pt** (0,05 s ease-out) puis revient (0,08 s ease-in). Les sprites, leur traîne et la fin d’injection attendent **0,08 s**. **Réduire les animations** : pas de montée, pas d’attente. L’action est retirée avant `drawGrid` |
| **Visuel** | 8 sprites montent depuis bas grille. Classique : stretch proportionnel à la distance, taille case − 4. Encre : Blox et Brix sans étirement, taille de la case |
| **Vitesse** | Référence ≈ 1280 pts/s (identique chute blox). Classique : une durée commune (la plus longue, plancher 0,10 s) et `easeOut` (vitesse nulle à l’arrivée). Encre : chaque colonne dure `distance / 1280` (plancher une frame), interpolation linéaire jusqu’au centre, puis pose exacte. Les colonnes courtes attendent les longues déjà sur leur case. Une frame de plus est montrée posée avant `drawGrid` : le redessin ne fige pas l’image d’un cran trop bas |
| **Strip fade** | **0,15 s** dès le départ (pendant la montée du plateau) |
| **Son** | `line` + `hapticHeavy()`. En Néon, `neon_line.wav` reste à sa hauteur d’origine. L’aperçu du bas (`neon_line_preview.wav`) est deux octaves plus bas |
| **Bounce** | `playLandingBounce(for:)` par case, stagger **0,018 s**/colonne. Encre : gonflement simultané (le décalage se lisait comme un retard). Délai post-ligne = max bounce selon types présents **+ stagger**, aussi en Encre |
| **Suite** | `resolveChains()` après durée bounce max + stagger. Encre : l’injection attend en plus une frame (1/60 s) après le vol le plus long |

---

## 8. Score et feedback points

### 8.1 Popup flottant `+N` (`spawnFloatingScorePopup`)

Look-and-feel **grille** : même recette dans tous les modes (Arcade, Zen, Défi, Duel, tuto, Magix, bonus colonne, bombe). Flag `ScorePopupFeedback.glyphShatterEnabled` (`false` = recette shrink + dots t0).

| Paramètre | Valeur |
|---|---|
| Font size | 62 pt Changa |
| z | 35 |
| Grow | 0,12→1,0 en **0,58 s** `easeOut` |
| Sortie | **Shatter** : le `+` et les chiffres deviennent les paillettes (plus de shrink) |
| Couleur | couleur de la chaîne (sinon `floatingScoreAccent`) |

### 8.2 Transfert points vers HUD (`ScorePopupFeedback`)

Le glyphe **est** le transfert (plus de dots au t=0 autour du centroïde).

| Paramètre | Valeur |
|---|---|
| Dots | `clamp(points × 0,57, 14, 78)` — **1,5×** l’ancienne formule ; placement = pixels opaques du label |
| Mix taille | comme les cases : ~46 % grosses (r **2,0–3,5**) + micros r **1,5** |
| Répartition | par caractère ; le `+` a un plancher (2), chaque chiffre 1 |
| Dispersion | **0,08 s** `easeOut`, 6–16 pt depuis le centroïde du label |
| Vol vers score | **vitesse constante ~824 pt/s** (même que les paillettes de cases), `easeIn`, plancher **0,12 s** |
| Stagger départ | **0,14 s** (plus proche du HUD → part le premier) |
| Jitter cible | ±26 x, ±12 y pt |

`glyphShatterEnabled = false` : fade-in 0,06 + burst 22–46 pt + vol 0,20 (arrivée **0,34 s**), shrink+fade **0,33 s**.

### 8.3 Rolling counter score

| Paramètre | Valeur |
|---|---|
| Début | arrivée de la **première** paillette (cases **ou** shards du `+N`) |
| Fin | arrivée de la **dernière** paillette (même fenêtre) |
| Durée | `max(0,12, last − first + 0,08)` — plus de 0,40–0,60 s après que tout soit posé |
| Easing | **linéaire** si fenêtre paillettes ; ease-out cubique sinon. **SAINTX** : ease-out exposant **1,5**, du blanchiment jusqu’à la dernière paillette des cases. Le `+N` de l’explosion ne décale pas cette fenêtre. Le chiffre affiché est la partie entière pendant le roll. À la fin de l’action, il se pose sur le total exact (le Game Over lit le même nombre) |
| Flash couleur | lerp couleur chaîne → blanc en **0,30 s** après roll |
| Pulse scale | pic `1,2 + chainLevel×0,03` (max ~1,38), montée **0,33 s**, retour **0,11 s** |

### 8.4 Milestones

| Palier | Particules | Distance |
|---|---|---|
| Centaine (100…) | 22 dots blancs | 28–130 pt, 0,35–0,65 s |
| Millier (1000…) | 220 dots multicolores | 56–260 pt (2× distance) |

### 8.4b Jauge 0→N°1 — sillage, prochain gris, passage de rang

Sillage : `SKCropNode` `hudScoreRaceWake` — gouttière **3 pt** de 0 au curseur, **même shader peau** que le wordmark BLOMIX (`timeOffset` 0,08). Fenêtre qui s’ouvre sur la matière du titre (le fill reste largeur de grille). Ligne grise non parcourue : **1 pt**. Points gris déjà dépassés **masqués** (plus de voile sous les dots).

Prochain gris (`min` des `grayScores` strictement > live) : rose `#FF5A9A`, rayon **5**. RECORD vert, losange et N°1 jaune : même rayon **5** (le losange va de sommet à sommet sur 10 pt). Les autres encore devant : ticks **1×4 pt** centrés sur la ligne, opaque (Sombre blanc **0,48** / `#7A7A7A` ; Clair blanc **0,36** / `#5C5C5C`). Déjà dépassés : masqués. Pas de respiration. En Encre, losange, rose, vert et jaune sont une tache d’aquarelle teintée (la couleur du score ne repeint pas la tache). Sombre et Clair restent un aplat.

Quand le rang logique change (on dépasse un autre score de la ligne figée) :

**Chiffre de place** (plus de `+1` flottant) : gonflement **×1,22** en **0,10 s** easeOut, hold **0,08 s**, retour **0,16 s** easeIn. En parallèle, le label défile **±1** toutes les **0,06 s** jusqu’à la cible (un saut de 3 places = 50→49→48→47). Si la cible recule encore pendant le défilement, on enchaîne sans relancer le burst. Couleur du chiffre inchangée (losange / vert / jaune).

**Paillettes** (une fois par vague, au curseur) : **12** dots (2/3 rose, 1/3 chrome `primaryTextSK`), r **0,7–1,35**, expulsion radiale **10–18 pt**, **0,26 s** easeOut, fade dès 0,03 s, z 20.

Pas de son. Premier layout : pas de burst ni de tick. Échelle de la ligne **linéaire** (0 → N°1 figé).

### 8.5 Colonne vidée (`awardFullyClearedColumnBonuses`)

- Stagger **0,09 s**/colonne (gauche→droite)
- Son : `emptyColumnClear`
- Score : +10 pts/colonne

### 8.6 Feedback qualité coup (`showMoveQualityFeedback`)

*Désactivé* (`realtimeFeedbackEnabled = false`). Si activé :
- `!!` vert, `?` orange-rouge, font 22 pt, montée 22 pt en 0,55 s

### 8.7 Hint ghost

*Retiré en v6.1* (bouton et ghost). L’analyse alimente uniquement le récap / pire coup.

---

## 9. Game Over

### 9.1 Pré-animation focus (`playGameOverFocusAnimation`)

| | |
|---|---|
| **Déclencheur** | Colonne pleine, point focal fourni |
| **Durée totale** | **1,38 s** |
| **Shake** | intensity **2,5**. **Réduire les animations** : pas de shake ici (les autres shakes du jeu restent) |
| **Plateau** | voile noir α **0,46** sur la grille (fondu **0,28 s**, z 12, sous le cadre z 50). La case du focus passe à z **30** et reste en couleur. **Aucune** liaison ne reste au-dessus du voile : H, V, diagonales (`junction_*`, souvent z ≥ 12 après le coup précédent, ou z 25 en fonte), pont CONNECT (`cell_connect_path_`, z 25,8) et point de pont (`cell_connect_flash`, z 26) sont retirés. Une fonte, un pont ou un `drawGrid` encore en file ne les recrée pas ; le redraw remet la case focus à z 30. **Réduire les animations** : fondu **0,01 s**. Pas de focus (pas de point) : pas de voile |
| **Ondes** | 4 anneaux, stagger **0,12 s**, rayon 2,1×cellule → scale 0,18, **0,34 s** |
| **Titre** | fade in + grow 20→40 pt, hold **0,18 s** |
| **Son** | `end` (déclenché avant overlay) |

### 9.2 Overlay (`presentGameOverOverlay`)

| Élément | Paramètre |
|---|---|
| Fond dim | Sombre : noir α **0,72** ; Clair : beige scène `#F5EEDF` α **0,94** |
| Score, citation, boutons | fade séquentiel |
| Blocs ambiants | spawn continu (voir §11) |
| Victoire PvP | `victory` |

### 9.3 Voile record / top 3 (`buildCelebrationOverlay`)

Au-dessus du game over (z 250). Même voile et mêmes textes de thème que §9.2. **OK** retire le voile et les paillettes.

| | |
|---|---|
| **Déclencheur** | Record personnel, ou ce score dans le top 3 (mondial Arcade / Zen / Five ; rang du jour en Défi). Un seul voile si les deux. |
| **Titre** | Place (**40 pt**, couleur skin, pop 0,2→1 en **0,40 s**) ou **Record personnel !** (**32 pt**) |
| **Légende** | **Record personnel** sous la place, seulement si les deux motifs |
| **Rang** | « classé #N » si record hors top 3, ou sous une place de Défi |
| **Arrivée** | fade du voile **0,20 s** |
| **Paillettes** | grains ronds, 6 couleurs du skin, burst continu jusqu’à OK. z sous le texte |
| **Feux** | à l’ouverture seulement : **3** éclatements, départs au hasard sur **1 s**, centres dans la **moitié haute**. Chacun : **200** paillettes skin, côté **3,2…6,8 pt**, disque de diamètre **1/3** de la hauteur en **0,60 s** (ease-out), puis pluie **2,1…3,1 s** (ease-in, −80…170 pt) : opaques la première moitié, fade-out sur la seconde |

---

## 10. Transitions et stages

### 10.1 Overlay transition (`showTransitionOverlay` / préparation PvP)

Pipeline unique pour **stage solo**, **intro Zen**, **tutoriel** (intro / fin) et **préparation PvP** : sticker orange + contour thématisé, **sans halo**, **sans voile**.

#### Rendu texte (toutes variantes)

| | |
|---|---|
| **Fond** | **Aucun** voile — jeu visible derrière |
| **Typo** | Police joueur (`BlomixTypography`) |
| **Rendu texte** | **Orange skin** (identique Sombre/Clair) + **contour** thématisé (`transitionOutlineColor`) — un seul `SKLabelNode` par ligne, sans rasterisation, **sans halo** |
| **Contour** | Épaisseur : ≥ 60 pt → **5 px** ; 30–59 pt → **3,5 px** ; &lt; 30 pt → **2,5 px**. Couleur : **blanc** (Sombre) / **gris foncé** (Clair) |
| **Son** | `transition` (stage / Zen / tuto via `showTransitionOverlay` ; pas dans le path connecting PvP) |

#### Arcade / Défi — slam (`isInStagedSoloMode`)

Stage 1 **conservé** (démarrage) + chaque palier. Copy glyphe, identique au badge HUD.

| | |
|---|---|
| **Titre** | `L1`…`L5` / `L★` (Ultime) — **92 pt** |
| **Stats** | une ligne `16s · ×2` (`stage.overlay.stats_format`) — **28 pt** |
| **Slam** | Scale **×2,4 → ×0,90** en **0,20 s** (`easeIn`), settle **×1,0** en **0,12 s** (`easeOut`) |
| **Impact** | `shakeScreen(2,3)` + `hapticHeavy` + burst (14 dots orange + 4 étoiles 4 branches). Néon : pas de burst, pas d’arc de cadre |
| **Stats** | tick après l’impact (**0,18 s**, 0 → ×1,08 → ×1) |
| **Pause** | **0,50 s** |
| **Fade out** | **0,32 s** |
| **Durée `isProcessing`** | ~**1,14 s** (0,32 + 0,50 + 0,32) |

#### Zen / tutoriel — pop poli

| | |
|---|---|
| **Pop-in** | Scale **0 → ×1,14 → ×0,94 → ×1,0** en **0,45 s** ; stagger **0,07 s** entre blocs de texte |
| **Pause** | **1,0 s** |
| **Fade out** | **0,35 s** |

#### Layouts

| Variante | Tailles | Structure |
|---|---|---|
| Arcade / Défi | titre **92 pt**, stats **28 pt** | `L1`…`L★` slam + 1 ligne |
| Zen | préfixe **34 pt**, titre **76 pt**, infos **26 pt** | Header groupé + 0–2 lignes, pop poli. Défi Super : titre sur deux lignes. La règle tient dans la même marge que les autres lancements (largeur − 48) : deux lignes, corps plus petit s’il le faut. Zen, Five et le slam ne bougent pas |
| Tutoriel | titre **48 pt**, sous-titre **26 pt** | 2 lignes pop-in (stagger) |
| PvP prep | titre **72 pt**, phrases **22 pt** | « Duel » + rotation l10n |

Implémentation : `makeTransitionPopInOutlinedLabel` / `makeTransitionSlamAction` / `setTransitionPopInOutlinedLabelText` dans `GameScene.swift`.

### 10.2 Timer stage

| Stage | Durée/coup | Multiplicateur |
|---|---|---|
| 1 | 32 s | ×1 |
| 2 | 16 s | ×2 |
| 3 | 8 s | ×3 |
| 4 | 4 s | ×4 |
| 5 | 2 s | ×5 |
| Ultime | 1 s | ×6 |

- Grace period preview : **1,5 s** minimum avant premier tick
- Couleur timer : rouge (0–2 s), orange (3–5 s), blanc (6+)
- Auto-drop : `hapticSoft()` + `dropBlock` colonne préférée

### 10.3 Badge LX (`hudStageBadge`)

Visible pendant tout l’overlay de stage (plus de hide). Horloge **slam** §10.1 Arcade (`StageOverlayTiming.slam*`).

| Phase overlay | Badge |
|---|---|
| Slam **0,20 s** | Scale **1,0 → 2,0** (`easeOut`), ancien chiffre |
| Impact | Texte → `L2`… / `L★` |
| Settle + pause **0,62 s** | Tient ×2 |
| Fade **0,32 s** | Scale **2,0 → 1,0** (`easeIn`) |

Stage 1 : `L1` déjà affiché, grow/settle sans swap. Pas de pulse après l’overlay. Couleur = `primaryTextSK` (rafraîchie).

---

## 11. UI et ambiance

### 11.1 Écran d'accueil

**Layout (haut → bas)**

| Zone | Contenu |
|---|---|
| Liens utilitaires | Rangée d’icônes SF en haut (Réglages, Tutoriel, thème, Partager, Crédits) |
| Carte joueur | Nom GC, 4 disques ARC. / MOY. / ZEN / DUEL |
| Branding | `BLOMIX` + tagline, de préférence **50 %** hauteur (clampé entre rangs et hero) |
| Zone de jeu | Bouton hero **Arcade** pleine largeur, puis **Duel** et **Zen** côte à côte |
| Tip | Ancré en bas (`10 %` hauteur) |

**Interactions**

- Disque → `LeaderboardViewController` (onglet Arc. / Moy. / Zen / Duel)
- Icônes → Réglages / Tutoriel (partie guidée) / thème / Partager / **Salon** / Crédits (`BlomixCreditsViewController`)

| Effet | Paramètres |
|---|---|
| Tips rotation | toutes les **5 s**, fade swap texte |
| Titre accueil (cold launch) | **~2,0 s** poinçon L→R : 0,20 s vide, B puis L à cadence régulière (~0,26 s), ensuite O-M-I-X légèrement accélérés (dernier impact inchangé ≈ 1,30 s). Squash **1,18 / 0,86**, settle 0,16 s easeOut. Son `place` + paillettes (14 éjections + 32 poussières, couleur blox du skin) à chaque impact. À `punchIntroChromeDelay` ≈ 1,58 s : tagline, hero (+0,08 s) et blox ambiants. Tenue **0,85 s**, puis le tableau. Retours ☰ / GO : hero d’abord (0,04 s), entrée courte, disques déjà visibles. |
| Wordmark BLOMIX | accueil **60 pt** / jeu 36 pt ; puits clipé sur Changa One |
| Boutons jeu | cold launch : hero avec le mot ; après la tenue, Défi +0,22 / +0,30 s, Duel / Zen / Five +0,40 / +0,48 / +0,56 s. Retour : hero 0,04 s, Défi 0,16 / 0,22, modes 0,28 / 0,34 / 0,40. Slide **14 pt**, scale 0→1,15→1, fade **0,12 s**. **Réduire les animations** : fondu 0,01 s, échelle 1, pas de slide |
| Disques et icônes | cold launch, après la tenue : disques stagger **0,07 s**, icônes **0,05 s**, fondu 0,20 s, scale 0,94→1. Retour : icônes dès 0,18 s ; disques inchangés. **Réduire les animations** : fondu 0,01 s ensemble, sans scale |
| Pastilles rang | chiffre (sans `#`, ×2) + libellé 3 lettres en **trou gouttière** (comme BLOMIX) ; cliquable ; chiffres **après** les 7 fetches, stagger L→R **0,07 s** (fade 0,16 s + scale 0,82→1, 0,18 s) — indépendant de l’entrée des disques |
| Blocs ambiants | démarrent avec le mot (voir §11.3) |
| Toast trophée | au **palier** (pas au retour accueil). Anneau + point (orange skin) + libellé Nunito, pas un chip chrome. Y = `height − safeTop − 92`, z **220**. Fade 0,22 / 3,6 / 0,28. Anneau scale 0,65→1 à l’entrée. **Réduire les animations** : fondu seul. Tap → Salon |
| Nouveautés / sondage | cold launch : après la tenue + 0,85 s (Nouveautés) et + 1,05 s (sondage), pour ne pas couvrir l’entrée. Retour : sondage 0,55 s, toujours bloqué si Nouveautés doit passer |

**Bouton Solo hero** (même puits que Duel/Zen ; se distingue par la taille)

| Propriété | Valeur |
|---|---|
| Empreinte | pleine largeur, hauteur × 1,22 vs secondaires |
| Puits | dégradé skin (`BlomixSkinGradient`) |
| Capsule | chrome `chipFill` |
| Texte | Changa One, ~12 % plus grand que Duel/Zen — **nom du mode** (`Arcade` / `Zen` / `Défi du jour`) |
| Caption save | Nunito 9 pt **Continuer** sous le titre (Arcade, Zen, Défi). Sans save : pas de caption |

### 11.2 Boutons (`BlomixSKButtonNode` / `BlomixUIButton`)

Puits (dégradé skin, `wellTimeScale` 0,035) immobile. Capsule chrome seule animée. Gouttière 6 pt (4 pt compact). Liseré haut + ombre bas sur la capsule ; ombre sous le rebord du puits et ombre de contact sous la capsule (alpha réduite à l’appui). Son `connectE`. En Néon, le clic est `neon_button.wav` (caoutchouc sourd, 0,22 s, deux rebonds, le curseur `connect_E` doublé, fichier à crête 0,80). Le groupe de 2 garde `neon_connect_e`. Classique et Encre gardent `connect_E`. Police Changa One.

Ombre de contact (`BlomixButtonRelief`) : Sombre **0,32** (appui **0,10**). Clair **0,11** (appui **0,04**). Décalage Y **2,5** pt. Le thème chrome ne change pas les skins.

| Phase | Durée | Détail |
|---|---|---|
| Press | `pressAnimDuration` (0,07 s) | capsule scale **0,90** (le puits ne bouge pas) |
| Release phase 1 | `releasePhase1Duration` (0,09 s) | capsule scale **1,04** |
| Settle | `releasePhase2Duration` (0,07 s) | scale 1,0 |
| UIKit | ressort | `CASpringAnimation` sur capsule + titre, pas sur le puits |

**Encre** (`BlomixInkChrome`, style `.new` ou partie Encre en cours). Le Classique ci-dessus ne change pas. Fond papier `#F0E6D2` (grain de la grille, sans crayon). Le tour est une bande de **2,4 pt**, même lavis que les Blox (flaques, plancher 0,58) : le fill shader garde la taille du bouton, le masque est cette bande. Libellé Chelsea Market, gris 0,30. Appui : la surface se colore depuis le point touché, même dégradé et même lavis, disque à plume **2,4 pt**, **0,16 s** pour le rayon entier, vitesse constante. Relâchement : aspiration vers ce point, même vitesse. Pas de scale, rien hors du rectangle. Pas de capsule, pas de biseau, pas d’ombre. La maison en jeu est un seul bouton rond, même matière.

### 11.3 Blocs ambiants (`BlomixAmbientBlocksView` + SpriteKit)

- SpriteKit (accueil, Game Over) et UIKit (réglages, classements, lobby PvP, …)
- Montée bas → haut, courbe linéaire ; **pas** de rotation ni rebond
- Forme : carré plein (UIKit aligné SK : sans coins / bordure)
- Taille aléatoire **9…18** pt ; pas de plafond de présence
- z 0,5 SK (entre fond et contenu) ; UIKit en `insertSubview` index 0

**Accueil SK (hybride gouttières)** — `gutterReveal`

| | |
|---|---|
| Plaque | fantômes alpha **0,20** |
| Puits / wordmark / rangs | copie carrée clipée dans `blomixWell` / `blomixWordmarkWell`, alpha **0,90**, z **0,5** (entre fill et lèvre) |
| Spawn | **0,45…1,3** s |
| Vitesse | multi **1/3…1,6×** |
| Autres écrans | même fantôme α **0,20** ; pas de copies gouttière. Spawn SK `0…1` s, multi **1/3…3×** ; UIKit densité low/high inchangée |
| **Encre** | confettis washi (4 silhouettes). Plaque : filigrane crème, α **0,10…0,18**, rotation lente **±0,35…0,70** rad sur la montée. Dans le tour du bouton / les gouttières révélatrices : même copie, α **0,90**, teinte du skin. Pas dans la surface colorée à l’appui. **Réduire les animations** : pas de rotation ; la montée reste (comme le Classique). Menus UIKit : filigrane seul, pas de copie |

### 11.4 Compteur LIGNE x/10

| Valeur | Couleur | Effet |
|---|---|---|
| 0–5 | gris `#A3A3A3` | — |
| 6–8 | orange `#F4A261` | — |
| 9–10 | rouge | shake ±**1** pt, cycle 0,05 s. **Réduire les animations** : le rouge reste, le shake non |

Five (période 5) : gris 0–2, orange 3, rouge 4–5. Le shake est sur le dernier cran (4/5), même amplitude.

### 11.5 Pile d’attaque Duel (`hudAttackPile`)

Indicateur **HUD uniquement** (Duel). À **droite du gros score** (écart 8 pt, largeur calée sur « 50 »). Arcade / Zen : absent.

| | |
|---|---|
| **Déclencheur** | Arrivée des `+N` (`applyDisplayedScoreIncrement`) — **même horloge** que le chiffre |
| **Visuel** | Puits **hauteur fixe** ; gouttière peau (`BlomixSkinGradient`, même matière que BLOMIX) clipée depuis le bas (`SKCropNode` masque, pas `yScale` du fill) |
| **Largeur** | ≈ un digit du gros score (`"0"` en Changa 52) ; pulse `xScale` **1,20** pendant le fill ; tick à chaque palier de 10 |
| **Couleur fill** | Shader peau (pas chrome Sombre/Clair). Flash couleur des `+N` : **chiffre seulement** |
| **Envoi** | Roll chiffre+barre → **50** en **0,22 s**, puis reste (ex. +80 → 50 puis 30) |
| **Réf. code** | `applyDuelHudMeter` / `applyAttackPileMeter` |

### 11.6 Modaux, planche Clair, air de gravité

**Modaux qui montent** (`RiseModalTransition`, `presentFullScreenModal`)

Salon, scores, réglages, guide, crédits, sondage, hub Défi. Depuis le bas, **0,25 s** easeOut ; sortie vers le bas, **0,25 s** easeIn. `.overFullScreen` : l’animateur ajoute la vue. **Réduire les animations** : **0,01 s**. Lobby PvP, Game Center et feuille de partage restent en fondu.

**Cases vides, thème Clair**

| | Sombre | Clair |
|---|---|---|
| Trou | blanc 0,12 | `#F0E6D2` |
| Barre haute | aucune | **2 pt** `#E4D8C2`, ancre en haut, z 0,2, **grille principale seulement** |
| Surbrillance visée | inchangée | `#E6DCC8` |

File upcoming, file d’attente et autres fonds vides prennent le trou plus chaud, sans la barre.

**Air de gravité** (`syncGravityAir`, préfixe `gravityAirGrain`)

En partie seulement. Enfants du conteneur de grille, z **0,4** (sur le trou, sous les blox z 1). Max **6** (avant 4). Spawn **1,1…2,2 s** (avant 1,6…3,2). Trajet bas → haut **4,5…7,5 s**, côté **2,2…3,6** pt, alpha **0,18…0,32**, couleur skin. Densité moyenne environ **3,5** grains au lieu de **2,5**. Ils ne scorent pas et ne sont pas retirés par `drawGrid`. Un grain sans action de montée (SCRUMBLX vide les actions de la grille ; retour au premier plan) repart, ou revient en bas s’il est déjà sorti. Accueil, fin de partie, **Réduire les animations** : rien.

**Encre** (partie `.new` seulement) : mêmes confettis que l’accueil, crème, côté **4…7** pt, trajet **9…16 s**, alpha **0,08…0,16**, rotation lente. Le plafond, le spawn et le z ne changent pas. **Réduire les animations** : rien, comme le Classique.

---

## 12. Haptique et screen shake

**Core Haptics** (`FeelHaptic`, `CHHapticEngine`) pour la matière des coups. Si le téléphone n’a pas de Taptic Engine, repli `UIImpact` (pas le vocabulaire bombe / ligne). **Réduire les animations** ne coupe pas ces retours.

| Moment | Transient (intensité, netteté) | Repli |
|---|---|---|
| Pose isolée, Brix | 0,32 / 0,20 | `.light` 0,40 |
| Groupe de 2 | 0,42 / 0,36 | `.light` 0,55 |
| Groupe de 3 | 0,55 / 0,50 | `.medium` 0,50 |
| Groupe de 4 | 0,70 / 0,66 | `.medium` 0,75 |
| Magix | 0,60 / 0,55 | `.medium` 0,65 |
| Colonne pleine, une autre libre | 0,36 / 0,06 (sourd) | `.light` 0,35 |
| Début de chaîne | deux coups, 0 et 0,04 s : 0,48/0,40 puis 0,82/0,78 | deux `.light` |

| Fonction | Style UIKit | Usage inchangé |
|---|---|---|
| `hapticSoft()` | `.medium` | Démarrage, auto-drop |
| `hapticHeavy()` | `.heavy` | Bombe, ligne entrante, slam de stage, game over, défi reçu |

**Screen shake** (`shakeScreen`) :
- `CAKeyframeAnimation` position.x, durée **0,14 s**
- Valeurs : `[0, v, −v, 0,55v, −0,55v, 0,2v, −0,2v, 0]`
- Intensités courantes : cascade vague 2 **1,4**, vague 3+ **2,0** (au début de la dissolution), bombe/GO **2,5**

---

## 13. Néon Arcade (local 10.0)

Uniquement si `BlomixNeonChrome.isActive` ou `visualStyleForRun == .neon`. Classique et Encre ne lisent pas ces branches. Le pire coup reprend les tubes, les cases vides sombres et les disques Magix ; la ligne entrante montre le haut du tube. Les événements de partie jouent la banque `neon_*.wav` (flipper doux). Le frétillement `neon_frizzle.wav` est nivelé à 0,80 et joué par `BlomixProceduralSFX` au douzième du volume maître, sans curseur. Un Magix dans la file lance la boucle `neon_magix_queue.wav` (0,10 / 0,25 / 0,50 du maître) ; le lancer l’éteint ou la baisse. Les titres d’écran UIKit sont un aplat : le canal Tilt Neon est bouché, sans lèvre noire, avec le halo magenta. Le mot BLOMIX reste un tube. L’aperçu du bas est deux octaves plus bas ; l’arrivée de ligne Néon ne change pas. La musique n’a pas de variante par style. La grille de jeu reste plate. La perspective et les étoiles sont le fond (`docs/design/neon-arcade/`).

| Déclencheur | Visuel | Audio | Timing | Réduire les animations |
|---|---|---|---|---|
| Accueil / partie | Fond : rayons violets réunis à 58 % de la hauteur, écart angulaire constant sur 360°. Horizontales au-dessus seulement. Étoiles fixes, halo magenta. Bandes qui descendent sous le point de fuite et montent au-dessus. Bande pâle alpha 0,05. Grille de jeu inchangée, vue de face | — | défilement 16 s, boucle, même vitesse dans les deux sens | pas de défilement |
| Blox / Brix | Case entière. Verre teinté de la couleur du blox, sombre au centre et plus lisible vers le bord, bord néon du skin ~4,6 pt, halo cuit vers l’intérieur. Pas de barres H/V ni de diagonales. L’aperçu en demi-case montre le haut du tube, pas seulement les flancs | — | scintillement alpha 0,86 / 0,08 s toutes les 4,5–8 s | pas de scintillement. Chiffre Brix blanc 0,96 |
| Lettres | Tilt Neon en tube creux, halo 3 couches (1 si Réduire les animations) : mot BLOMIX cyan, boutons une couleur, COMBO / CONNECT, RECORD or. Chiffres et texte courant en Orbitron. Halo serré sur les chiffres, pas sur le texte | — | mot : 0,18 s par lettre à l’accueil | halo serré, mot déjà allumé |
| Chaîne | Trois brins de la couleur du blox, âme 2,2 pt sur halo 7 pt, irréguliers, qui se rejoignent au centre de chaque blox. Puis un flash et des arcs de couronne de la même couleur (halo 4–5 pt, âme 1,2–1,6 pt). 1 à 2 par blox, plafond 24 partagé, parfois un pont entre voisins. Pas d’émetteur | `neon_chain` / `_1` / `_2`, plus `neon_frizzle` léger | trajet 150–250 ms, brins redessinés toutes les 50–80 ms, arcs 0,25–0,45 s, effet ≤ 0,7 s, fondu des cases 0,16 s | un flash, un arc fixe 0,15 s, pas de trait |
| Début de chaîne | Pose, compactage ou ligne entrante : groupe 8-connexe de 2, 3 ou 4 blox, un arc de surface de leur couleur (deux à 4, plus longs). Une chaîne de 5 ne reçoit pas ce préavis | haptique connect déjà là, plus `neon_frizzle` léger | 0,32–0,42 s à 2, jusqu’à 0,48–0,62 s à 4 | un arc fixe, plus long si le groupe est plus grand |
| Paillettes | Chaîne et Brix : mini-explosion radiale de petits arcs vivants, couleur du blox ou du Brix, puis vol vers le score avec un sillage du même genre que la traînée de vol. La durée du vol ne change pas. 1 ou 2 arcs rampent sur le contour de certains chiffres à l’arrivée (0,2–0,35 s) sans retarder le roulement. Le score, un seul tube cyan à cœur blanc, prend la couleur de ces arcs pendant leur vie, puis y revient en 0,30 s. Pose, gerbe et palier rampent sur le contour. Le slam de stage n’a pas d’arc de cadre. Magix et bombe : bord du disque plus un ou deux méridiens sur la face. En vol, trois arcs plus longs (32–58 pt) derrière la pièce, verticaux, une dizaine de courts segments. Pendant l’éclat radial, chaque arc vers le score tourne pour suivre sa droite de vol ; les miettes gardent cet axe. Les grains figés qui volent encore s’effacent par l’alpha du halo et de l’âme. Un grain encore là après 6 s est retiré | pose : `neon_frizzle` léger | horloges de vol inchangées. Éclat radial inclus dans la durée, pas ajouté. Pose 0,35–0,5 s, palier 0,4–0,6 s | explosion sans redessin, un sillage. Arc fixe (alpha 0,35), pas de rampe. Magix et bombe : le bord seulement |
| Bombe | Icône, pièce armée et pose : disque de verre sombre, anneau rouge, halo magenta cuit. L’explosion ajoute un anneau magenta, un anneau blanc, 3 à 5 arcs collés au contour, au plus 4 étincelles, et au plus un arc sur chaque blox voisin touché (6 au plus). Tremblement 2,5 et haptique déjà présents | `neon_bomb`, armement `neon_bomb_load` | anneaux 0,32 s, arcs 0,25–0,35 s | pas de tremblement, anneau court, pas d’arcs |
| Record perso | « RECORD » en tubes or, lettre par lettre, alpha 1 → 0,7 → 1, une fois. 2 à 4 arcs rampent sur les boutons du game over et sur les glyphes du mot. Une place du jour ou mondiale n’a pas de cadre autour du titre. Les grains qui dérivent et la pluie d’arcs ne partent plus. Un feu reste, avec deux fois moins d’étincelles. Les arcs montants du fond sont moitié moins nombreux et plus faibles | — | 0,07 s par lettre. Arcs 0,6–1,4 s | un arc fixe sur un bouton. Feu réduit |
| Score | Le défilement existant. Tous les chiffres : un tube cyan, cœur blanc. 44 pt (Classique et Encre restent à 52). Le centre ne bouge pas. L’arrivée d’arcs teinte ce tube, puis retour au cyan | — | teinte = vie de l’arc, retour 0,30 s | inchangé |
| Bouton | Enseigne d’une couleur, fond `#07060D`, lettres en tube. Appui : scale + flash du contour | `neon_button`, caoutchouc sourd | flash 0,04 + 0,08 s | un seul éclair |
| Accueil | Plus d’arcs qui montent, ni dans les puits. Des arcs rampent sur les boutons (anneau réduit de 4 pt), les icônes (disque 44 pt), les pastilles (le disque) et chaque lettre de BLOMIX. 1 par élément, 8 au plus. Scores, Réglages et les autres écrans UIKit n’ont plus d’éclairs qui traversent : papier plat | `neon_frizzle` à chaque arc posé | après l’entrée. 0,6–1,4 s, fondu 0,15 s | un arc fixe (alpha 0,35), pas de rampe |

Textures : `BlomixNeonChrome` (tube, arc, âme, anneau, sol, scanlines). Pas de `glowWidth`, pas de flou de scène. Classique, Encre et la Watch gardent leurs points.

---

## Annexe — Enums de constantes (référence rapide)

```
LandingBounce          squash 0,09 | stretch 0,03 | settle 0,03
FlightStretch          x 0,82 | y 1,25
BrixLandingBounce      squash 0,07 | stretch 0,025 | settle 0,025
MagixLandingBurst      40–48 dots palette | r 1,0–1,8 | +24–52 pt | 0,34 s easeInEaseOut
Magix consume / morph  18–24 dots +12–28 pt / 0,22 s ; fade 0,18 ; mue pulse ×1,18
BrixFlightStretch      x 0,88 | y 1,16
Brix chiffre −1        Classique ×1,30 en 0,12 s puis retour 0,60 s | Encre efface 0,12 s puis pinceau 0,60 s | stagger 0,04 | compact attend le swap
BrixVanishFeedback     pop 0,07 + implode 0,13 | carrés 11–15 + 15 micro → score ~824 pt/s | 3 étoiles présence 0,64 s
Encre Brix/COLORX/SAINTX  même aspiration que la chaîne (×0,55, ×0,16, ×0,02+fondu, 0,50 s) | carré → cercle inscrit sur 0,36 s | paillettes Brix rondes, même diamètre | étoiles couleur du fond Brix
CompactRiseAnimation   duration 0,20 | stagger 0,018 / col (budget 0,06, vol min 0,14)
NeighborNudge          pose 2 pt | compact 1 pt | 0,04 + 0,06 s | 8 voisins | même couleur vers l’arrivée, le reste loin | pas le sprite qui bounce
FeelHaptic             place / connect 2–4 / magix / refus / chaîne 2× à 40 ms
Reduce Motion          voisin + jitter/respiration de ligne + montée 2 pt + shake cascade/GO + slide/scale accueil + montée modale + grains + scale toast + tour de vol coupés | pose, chaîne, score, haptiques, rouge LIGNE, bande, anneaux GO gardés
FlightSpin             1 tour ±2π sur riseDuration | easeOut | Magix toujours | appui long ghost | pas tap court ni timer ≤ 2 s
StartScreenEntrance    tenue hero 0,85 | disques 0,07 | icônes 0,05 | hero cold t+0,08 | retour hero 0,04
RiseModalTransition    0,25 s montée easeOut / descente easeIn | Réduire les animations 0,01
GravityAir             max 6 | spawn 1,1–2,2 s | trajet 4,5–7,5 s | côté 2,2–3,6 | α 0,18–0,32 | z 0,4 | grain sans action relancé | Encre : confetti 4–7 pt, 9–16 s, α 0,08–0,16, crème
ChainClearFeedback     dissolve 0,20+0,16+0,14 | stagger 0,04 / 0,028 / 0,020 | grains 2,0–3,5 / 2,6–4,4 / 3,2–5,2 | shake 1,4 puis 2,0 | sparkles → score ~820 pt/s | cascade 0,07
ChainCommentaryPopup   delay 0,72 | 40 pt | scale 0,55→1 en 0,36 | shrink 0,82 + fade 0,28 | pas de vol HUD
BrixLandingSparkles    éjection 6–8 carrés 1,5–2,5 pt (pose / compact) ; poudre ronde inchangée
PendingLinePreview     jitter X 1,6 Y 0,9 | cycle 0,85 | breath 1,08 / 0,21 s
IncomingLinePush       plateau +2 pt | 0,05 + 0,08 s | sprites attendent 0,08 s
ScorePopupFeedback     grow 0,58 + shatter burst 6–16 pt / 0,08 + vol ~824 pt/s + stagger 0,14 | dots 14–78 (×1,5) mix cases
GameOverFocus          total 1,38 | rings 4 | stagger 0,12 | voile α 0,46 | case fatale z 30
BombExplosionFeedback  shock 0,52×5 | flash 0,15 | block stagger 0,02
ghostHoldDelay         0,12
```

---

*Ce document doit être mis à jour à chaque modification des enums `*Feedback`, des sons `BlomixMatchSFX`, ou des effets Magix dans `GameScene.swift`.*
