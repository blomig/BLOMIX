# Néon Arcade — direction artistique

> **Statut** : version **10.3**, build **184**, popup campagne `10.3`, en review (`2e20174c-d11b-4bd0-aa13-ffe7dc9847e1`, publication automatique). La 10.2 (build 183) est en vente (popup campagne `10.2`). La 10.1 (build 182) est en vente.  
> **Code** : `BlomixNeon.swift`, branches `visualStyleForRun == .neon` dans `GameScene`.  
> Encre, Sombre et Clair ne passent pas par ces branches.

---

## Références

`docs/design/neon-arcade/` (NA-1 accueil, NA-2 partie, NA-3 bombe, NA-4 détails, planche). Elles fixent l’ambiance, les couleurs et les effets.

La grille **de jeu** reste plate, vue de face, comme en Classique. La grille en perspective des images est seulement le décor du fond.

## Intention

Quatrième apparence, à l’opposé de l’Encre. Papier noir (`#07060D`), blox qui remplissent la case : verre teinté de leur couleur (sombre au centre, plus lisible vers le bord) et bord néon épais du skin, halo vers l’intérieur, lettres en tube creux. Pas de flou en temps réel. Pas de lampe blanche, pas de barres entre les blox. Les chiffres de Brix sont clairs.

| | Classique | Encre | Néon Arcade |
|---|---|---|---|
| Style | `.old` | `.new` | `.neon` |
| Thème | sombre ou clair | toujours clair | toujours sombre |
| Titres | Changa One | Chelsea Market | **Tilt Neon**. Écrans : aplat + halo. Accueil : tube creux |
| Chiffres | Changa One | Chelsea Market | **Orbitron**, case fixe (largeur du 0) |
| Texte | Nunito | Pangolin | **Orbitron**, sans halo |
| Sons | communs | communs | banque `neon_*.wav`, plus un frétillement léger. Musique et Magix procéduraux communs |

Le Watch reste sur l’anneau géométrique.

Choisir Néon ne change pas le skin en silence. Si ce n’est pas déjà Alea, le dialogue du jeu propose Alea, plus contrasté. Accepter mémorise le skin d’avant et le remet au retour vers Encre, Sombre ou Clair. Choisir un autre skin pendant Néon garde ce nouveau choix. Le bouton ↺ régénère Alea sans annuler ce retour.

## Typographie

Deux fichiers variables OFL, seulement si le réglage courant est `.neon`. Classique et Encre ne les demandent pas. `BlomixNeonTypography` centralise les noms, le repli système, et le Dynamic Type.

| Rôle | Fichier | PostScript | Où |
|---|---|---|---|
| Titres | `TiltNeon-Variable.ttf` | `TiltNeon-Regular` | Logo BLOMIX, RECORD, COMBO, CONNECT, boutons-enseignes, écran de fin, guide |
| Chiffres et texte | `Orbitron-Variable.ttf` | `Orbitron-Regular` | Gros score, record, série, ligne, minuteurs, rang de course, Brix, `+N`, ligne de score de fin. Aussi menus, réglages, descriptions, petites légendes, accroche sous le logo |

Google Sans reste dans le bundle. Le marcheur le traite encore comme un ancien titre, pour une partie déjà en mémoire.

**Chasse.** Orbitron n’a pas de chiffres tabulaires (`tnum` ne change pas le « 1 »). Le score pose quand même chaque chiffre dans la largeur du « 0 », pour que le défilement ne danse pas. `monospacedDigit()` est demandé ; s’il remplaçait le visage, on garde Orbitron.

**Dynamic Type.** UIKit passe par `UIFontMetrics` et `Font.custom(_:size:relativeTo:)`, plafonné à 1,35×, pour que l’allemand ne sorte pas des rangées. La grille SpriteKit reste à la taille dessinée : une case fait 40 pt. Le gros score Néon est à 44 pt (Classique et Encre restent à 52) : quatre chiffres Orbitron et leur halo tiennent entre LIGNE et TEMPS. Le centre du score ne bouge pas. Les titres et les lignes de score de fin rétrécissent jusqu’à tenir dans la largeur de l’écran moins 36 pt (plancher 16 pt). Les titres du guide tiennent sur une ligne (`minimumScaleFactor` 0,7).

**Halo.** Tilt Neon : trois couches cuites (lueur, tube, cœur blanc). Réduire les animations : une couche serrée. Orbitron, sur le score : une lueur, plus petite. Le texte courant en Orbitron n’a pas de halo. Les boutons UIKit n’allument que le `titleLabel`, pas le puits.

**Titres d’écran.** Salon, Scores, Réglages et les autres `BlomixCutoutTitleView` : en Néon le canal du tube est bouché (trait de 1,8 pt à 26 pt, qui suit la taille), la lèvre noire disparaît, le dégradé du skin reste dans la lettre, et le halo magenta est celui des autres titres (rayon 8, ou 3 si Réduire les animations). Les contreformes (o, e, a) restent ouvertes. Le mot BLOMIX de l’accueil et les boutons SpriteKit restent des tubes. Classique et Encre gardent la lèvre.

**Accents.** É, è, ü, ß, ñ, ç, ã sont dans les deux fichiers. Le ẞ majuscule (U+1E9E) manque à Orbitron ; les chaînes du jeu utilisent ß.

**Crédits.** The Tilt Project (Tilt Neon), Matt McInerney (Orbitron, nom réservé). Licences : `TiltNeon-OFL.txt`, `Orbitron-OFL.txt`.

---

## Sons

Vingt fichiers `neon_*.wav` dans `Sounds/`. En partie, `playMatchSound` les choisit si le style gelé est `.neon`. À l’accueil, le cling du mot suit le réglage affiché. Le volume reste celui du fichier Classique du même événement : Réglages ne gagne pas de ligne. Un fichier absent rejoue le Classique. `cleanx` et `scrumblx` n’ont pas de variante et ne sont toujours pas joués. SAINTX, SCRUMBLX et les autres ticks Magix restent `BlomixProceduralSFX`. La musique (Puzzle Game 2, calm) ne change pas. La Watch n’embarque pas ces fichiers. `00-enchainement.wav` reste un essai, hors de l’app.

`neon_frizzle.wav` n’est pas dans cette banque. C’est le frétillement des éclairs (danielpodlovics, Freesound 530356, CC0, à partir de 0,075 s). Le lecteur de la banque restait muet : le clip est joué par le moteur des Magix (`BlomixProceduralSFX`), au douzième du volume maître, sans curseur. La coupe à 0,075 s ne gardait qu’une queue à crête 0,24 : le fichier du jeu est nivelé à 0,80. Un second départ dans les 0,20 s est ignoré. Il part avec la décharge d’une chaîne, le préavis d’un groupe de 2 à 4, l’impact d’une pose, et chaque arc que l’accueil crée (boutons, pastilles, icônes, lettres). Le voile record, les orbites et les vols vers le score ne le jouent pas.

`neon_line_preview.wav` (l’aperçu en bas, pas l’injection) est deux octaves plus bas que l’esquisse `09-ligne-apercu.wav`. La durée reste ~0,62 s, la crête ~0,72. `neon_line.wav` reste l’esquisse `10-ligne-arrivee.wav`.

L’arrivée d’un Magix dans la grille, en Néon, est `neon_magix.wav` : Powerup/success (GabrielAraujo, Freesound 242501, CC0), 0,90 s. La source culminait à 0,27 : le fichier du jeu est ramené à 0,72, comme les autres sons Néon. Un Magix posé juste après un autre joue le même clip. Le curseur reste celui de `magix.wav` ou de `magix_follow.wav`. Classique et Encre gardent les accords de Repeal. Les ticks d’effet (CHROMAX, SAINTX, etc.) ne changent pas.

Tant qu’un Magix est dans la file, en Néon, `neon_magix_queue.wav` tourne en boucle. C’est 8 s (2:22–2:30) de Deep Territory Exploration (Unknown_Audio, Freesound 841915, CC BY 4.0), mono 44,1 kHz, crête 0,80, avec un fondu de boucle de 80 ms. Pas de curseur. Le volume est 0,10 du maître en 3ᵉ position (case de gauche), 0,25 en 2ᵉ (case de droite), 0,50 quand c’est la pièce visée. Le plus proche l’emporte. L’entrée fond en 0,35 s, un changement de niveau en 0,30 s, la sortie en 0,25 s. Le lancer avance la file tout de suite : s’il reste un Magix, le volume le suit ; sinon la nappe s’éteint. L’arrivée dans la grille reste `neon_magix.wav`. Classique, Encre, l’accueil et la Watch ne la jouent pas. La musique ne change pas.

Le clic des boutons, en Néon, est `neon_button.wav` : un caoutchouc sourd, 0,22 s, qui descend puis rebondit deux fois. Le curseur reste celui de `connect_E.wav`, doublé. L’esquisse culmine à 0,58 ; le fichier du jeu est à 0,80. Au réglage par défaut (0,55), le volume atteint le plafond. Le groupe de 2 joue `neon_connect_e.wav`, pas ce clic. Classique et Encre gardent `connect_E.wav`.

Les groupes de 2, 3 et 4 et les chaînes sont les chimes de flipper `24` à `29` (crête 0,55). La pose reste `neon_place.wav`. Classique et Encre gardent `connect_E/F/Gb.wav` et `chain_new`.

| Événement | Fichier Néon | À la place de |
|---|---|---|
| Pose isolée | `neon_place.wav` | `place.wav` |
| Groupe de 2 / 3 / 4 | `neon_connect_e.wav`, `neon_connect_f.wav`, `neon_connect_gb.wav` | `connect_E/F/Gb.wav` |
| Chaîne 5 / 6–8 / ≥ 9 | `neon_chain.wav`, `neon_chain_1.wav`, `neon_chain_2.wav` | `chain_new.wav` et `-1` / `-2` |
| Bombe / armement | `neon_bomb.wav`, `neon_bomb_load.wav` | `bomb.wav`, `gun_load.wav` |
| Aperçu / arrivée de ligne | `neon_line_preview.wav`, `neon_line.wav` | le bloopa, `line.mp3` |
| Arrivée d’un Magix | `neon_magix.wav` | `magix.wav`, `magix_follow.wav` |
| Magix dans la file | `neon_magix_queue.wav` | — |
| Brix à 0 | `prix.wav` | `prix.wav` |
| Colonne pleine / colonne vide | `neon_wrong.wav`, `neon_empty.wav` | `wrong.wav`, `empty_coll.wav` |
| Début / stage / fin / victoire | `neon_begin.wav`, `neon_transition.wav`, `neon_end.wav`, `neon_victory.wav` | `begin.wav`, `transition.wav`, `end.wav`, `victory.mp3` |
| Frétillement des arcs | `neon_frizzle.wav` | — |
| Clic de bouton | `neon_button.wav` | `connect_E.wav` |

---

## Déblocage

Seuil : **1 000 000** points cumulés, tous modes, une fois débloqué pour de bon.

| Clé | Rôle |
|---|---|
| `blomix_total_points` | somme locale |
| `blomix_neon_unlocked` | cadenas ouvert |
| `blomix_total_points_seeded` | le semis ne se refait pas |

**Initialisation.** Au premier lancement de ce binaire, `BlomixNeonUnlock.seedIfNeeded` copie `BlomixAvgTotalScore` (somme Arcade de `ScoreManager`, jamais effacée par les migrations de score). Si cette somme est déjà ≥ 1 000 000, le cadenas s’ouvre tout de suite et l’accueil propose de l’activer, une seule fois.

Ce qui entre dans le semis : les parties Arcade terminées qui sont déjà passées par `recordGameScore`, y compris le Défi Arcade.

Ce qui n’y entre pas, parce que le jeu ne garde que le **record**, pas la somme : Zen, Five, Super, Défi Five, Défi Super, Duel, et les quittés d’avant ce binaire. À partir de ce binaire, chaque partie finie (game over, ou quitter avant le game over) ajoute son score. Le tutoriel ne compte pas. Une partie déjà comptée au game over n’est pas recomptée si on quitte ensuite.

DEBUG seulement : débloquer, remettre à zéro, poser 412 350 points. Arguments : `-BlomixNeonPoints`, `-BlomixLook neon|ink|light|dark`, `-BlomixSkin`, `-BlomixOpenSettings`, `-BlomixNeonChainDemo`.

---

## Rendu

Textures cuites (`UIGraphicsImageRenderer`), teintées par le skin, cache mémoire. Émetteurs `SKEmitterNode` courts. Le halo est cuit dans le bitmap, pas un flou de scène.

| Élément | Effet | Réduire les animations |
|---|---|---|
| Fond | Rayons violets qui se rejoignent à 58 % de la hauteur. Écart angulaire constant sur tout le tour (2π/n, n choisi pour ~36 pt au bord le plus proche). Horizontales seulement au-dessus. Halo magenta. Bandes : elles descendent sous le point de fuite et montent au-dessus (16 s). Bande pâle inchangée, alpha 0,05 | pas de défilement |
| Blox | La case entière (40 pt), y compris la pièce à tirer et les deux prochains. Verre sombre transparent, bord néon du skin d’environ 4,6 pt, halo cuit vers l’intérieur (lèvre ~4 pt, queue ~8 pt). Le centre du verre reste sombre. Pas de lampe, pas de barres de côté ni de diagonales. Chiffre Brix blanc. L’aperçu de la ligne entrante (demi-case du bas) place le haut du tube dans la fenêtre : le trait du haut reste visible. La montée part de ce centre. Scintillement : alpha 0,86 pendant 0,08 s, toutes les 4,5–8 s | pas de scintillement |
| Chaîne | Trois brins de la couleur du blox suivent le même trajet et se rejoignent au centre de chaque blox. Le trait parcourt les cases en 150–250 ms, puis un flash, et des arcs de la même couleur rampent sur le contour. 1 à 2 arcs par case, plafond 24 partagé. Parfois un arc court entre deux cases voisines. Les brins et les arcs se redessinent toutes les 50–90 ms. Tout est retiré en 0,7 s au plus | un flash, un arc fixe par blox (0,15 s), pas de trait, pas de rampe |
| Début de chaîne | À la pose, au compactage ou à la ligne entrante, un groupe de 2, 3 ou 4 blox de la même couleur (8-connexité) reçoit un arc de surface, de la couleur de ces blox. À 4, deux arcs, un peu plus longs. Une chaîne de 5 garde la décharge, sans ce préavis | un arc fixe par blox, plus long si le groupe est plus grand |
| Bombe | Stock, pièce armée et pose : disque de verre sombre, anneau rouge. L’explosion garde l’anneau et ajoute 3 à 5 arcs collés au contour (0,25–0,35 s), plus 4 étincelles au plus, et au plus un arc sur chaque blox voisin touché (6 au plus). Le tremblement et l’haptique déjà là restent | pas de tremblement, anneau court, pas d’arcs |
| Paillettes | Le vol vers le score garde sa durée. Au départ d’une chaîne ou d’un Brix, une mini-explosion disperse des petits arcs vivants de la couleur du blox, qui filent ensuite vers le score en laissant un sillage. À l’arrivée, 1 ou 2 arcs rampent sur le contour de certains chiffres (0,2–0,35 s), sans retarder le roulement. Le gros score, cyan à cœur blanc, prend la couleur de ces arcs le temps de leur vie, puis y revient. Pose, gerbe et palier rampent sur le contour. Le slam de stage n’a pas d’arc de cadre. Magix et bombe : un arc sur le bord du disque, plus un ou deux méridiens qui traversent la face. Traînée sur la pièce : 1 ou 2 arcs, éteints en 0,15 s à la pose. Derrière un blox, un Brix ou un Magix en vol, trois arcs plus longs (environ 32–58 pt) de leur couleur tiennent sur 1 ou 2 cases. Chaque arc derrière une pièce qui monte est vertical : le bout est sous le départ, et une dizaine de courts segments cassent seulement sur les côtés. Les arcs qui filent vers le score ont les mêmes segments ; pendant l’éclat radial ils tournent pour suivre la droite vers le score, traînée derrière la tête. La bombe n’a pas ce sillage. Plafond 24 arcs de surface en partie | un arc fixe (alpha 0,35), pas de rampe. Magix et bombe : le bord seulement. Le sillage de vol suit quand même la pièce. L’explosion vers le score ne se redessine pas. Les comptes déjà coupés restent coupés |
| Record | « RECORD » lettre par lettre (0,07 s). 2 à 4 arcs rampent sur les boutons du game over et sur les glyphes du mot. Une place du jour ou mondiale n’a pas de cadre autour du titre. Les grains qui dérivent et la pluie d’arcs ne partent plus. Un feu d’artifice reste, avec deux fois moins d’étincelles. Les arcs montants du fond sont moitié moins nombreux et plus faibles | un arc fixe sur un bouton. Feu d’artifice réduit |
| Score | Le défilement existant. Tous les chiffres sont le même tube cyan, cœur blanc. À l’arrivée des arcs ils prennent leur couleur, puis reviennent au cyan | inchangé |
| Boutons | Enseigne d’une seule couleur (magenta, cyan ou rose), lettres en tube. Appui : scale + flash 0,12 s | le flash reste un seul éclair |
| Accueil | Plus d’arcs qui montent, ni dans les puits. Des arcs rampent sur le contour des boutons (anneau réduit de 4 pt), des icônes (disque 44 pt), des pastilles (le disque, pas le mot) et de chaque lettre de BLOMIX (tracé du glyphe). 1 arc par élément, 8 au plus, 0,6–1,4 s, puis 0,15 s de fondu. Ils commencent après l’entrée et partent avec l’accueil. Scores, Réglages et les autres écrans UIKit n’ont plus d’éclairs qui traversent : le fond y est le papier plat | un arc fixe (alpha 0,35), pas de rampe |

Pas de clignotement rapide. Les scanlines ne bougent pas.
