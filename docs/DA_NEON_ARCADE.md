# Néon Arcade — direction artistique

> **Statut** : local, pas une version App Store. `MARKETING_VERSION` reste **9.9** (build 180, en review).  
> **Code** : `BlomixNeon.swift`, branches `visualStyleForRun == .neon` dans `GameScene`.  
> Encre, Sombre et Clair ne passent pas par ces branches.

---

## Intention

Quatrième apparence, à l’opposé de l’Encre. Papier noir (`#07060D`), tubes néon aux couleurs du skin, décharges courtes. Le plateau reste lisible : cœur clair dans le tube, chiffres de Brix presque noirs, pas de flou en temps réel.

| | Classique | Encre | Néon Arcade |
|---|---|---|---|
| Style | `.old` | `.new` | `.neon` |
| Thème | sombre ou clair | toujours clair | toujours sombre |
| Display | Changa One | Chelsea Market | **Google Sans Regular** (`GoogleSans-Regular`, OFL, déjà dans le bundle) |
| Chrome | Nunito | Pangolin | Nunito (le marcheur de polices ne confond pas Google Sans avec Nunito) |
| Sons | communs | communs | communs — pas de banque par style, donc **aucun son ajouté** |

Le Watch reste sur l’anneau géométrique.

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

Textures cuites (`UIGraphicsImageRenderer`), teintées par le skin, cache mémoire. Émetteurs `SKEmitterNode` courts. Le halo du tube est une ombre Core Graphics de 6 pt dans le bitmap, pas un flou de scène.

| Élément | Effet | Réduire les animations |
|---|---|---|
| Fond | Grille en perspective fixe, halo magenta à l’horizon, bandes qui défilent vers le bas (16 s), scanlines statiques alpha 0,05 | pas de défilement |
| Blox | Tube + cœur clair. Scintillement : alpha 0,86 pendant 0,08 s, toutes les 4,5–8 s, une fois par cycle | pas de scintillement |
| Chaîne | Trait qui parcourt les cases en 150–250 ms, un flash, étincelles du skin. Plus la chaîne est longue, plus il y a d’étincelles | un flash, 4 étincelles, pas de trait |
| Bombe | Anneau qui s’élargit, étincelles. Le tremblement et l’haptique déjà là restent | pas de tremblement, anneau court, pas d’étincelles |
| Record | « RECORD » lettre par lettre (0,07 s), un grésillement d’alpha, pas de boucle | titre d’un coup, couleur néon |
| Score | Le défilement des chiffres existant, teinté cyan | inchangé |
| Boutons | Contour dégradé du skin, fond noir. Appui : scale Classique + flash du contour 0,12 s | le flash reste un seul éclair |
| Accueil | Étincelles à la place des micro-blox. Le masque de gouttière Classique les montre dans le bouton | moins d’étincelles, plus espacées |

Pas de clignotement rapide. Les scanlines ne bougent pas.
