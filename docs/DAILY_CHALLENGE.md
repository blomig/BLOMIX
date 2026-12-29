# BLOMIX — Défi du jour (graine)

> **Statut** : la source est **10.3 / 184** (popup campagne `10.3`, en review : `2e20174c-d11b-4bd0-aa13-ffe7dc9847e1`, envoyée le 29 décembre 2026, publication automatique). La **10.2 / 183** est en vente (popup campagne `10.2`, review `b1ecf7b4-9c2c-4523-a537-55655131d351`, envoyée le 28 décembre 2026, publication automatique). La **10.1 / 182** est en vente (popup campagne `10.1`, review `02a8ff81-2c85-4bf5-9b81-659b62ca5065`, envoyée le 20 décembre 2026, publication automatique). Le binaire d’avant est **10.0 / 181** (Néon Arcade, popup campagne `10.0`, review `e42ecab2-4b65-4f70-b7eb-291014c62dfa`, envoyée le 18 décembre 2026, en vente au 20 décembre 2026). **9.9 / 180** (popup campagne `9.9`, envoyée le 15 décembre 2026, review `5ec17ff7-61f8-409d-a88d-e76c5e0d0723`, publication automatique). **9.8 / 177** était la version d’avant.  
> **CloudKit** : `DailyScore`, `FiveDailyScore` et `SuperDailyScore` en **Production**. Parties sauvegardées : `DailyLiveScore` est en **Production** (déployé le 13 décembre 2026).  
> **Game Center** : `dailywins_arc`, `dailywin_five`, `dailywin_super`, et `SuperMode` (record de run, en vente avec la 9.3).  
> **Version de référence** : 10.3  
> Voir aussi [MODE_PISTES.md](MODE_PISTES.md) § Graine du jour, [MAGIX.md](MAGIX.md), [RULES.md](RULES.md).

Objectif : **tout le monde joue la même partie** ce jour-là (file, Magix, lignes). **Trois défis indépendants** : Arcade (ligne /10), Five (ligne /5, sans timer), Super (Zen, 0 bombe au départ). UX simple. Classement du **jour** à l’écran Game Over + un classement Game Center des **points podium** cumulés **par défi**.

Les **missions du jour** (accueil, 10.2) ne sont pas ces trois défis. Elles partagent seulement le jour UTC. Pas de file seedée, pas de CloudKit, pas de classement. Voir [RULES.md](RULES.md).

### Défi Super (9.2)

Même pipeline que les deux autres (`BlomixDailyKind.superDaily`, raw value `super`) : hub, save du jour, fantôme, podium +5/+3/+1 après minuit UTC + 2 h. La partie est un **Zen** (pas de timer, bombe 3×3, score ×1, ligne /10) avec `bombCount = 0` au départ. Les bombes gagnées en jeu restent. La file suit `blomix-super-v1` ; les effets Magix suivent `blomix-super-fx-v1`. Le score de la run **n’écrit pas** `ZenMode` ni `BlomixLocalZenHighScore`. Il va sur le classement `SuperMode` (`BlomixLocalSuperHighScore`, file `BlomixPendingSuperGCScore`). La pastille accueil **SUPER** et l’écran Scores (Normal → Super, et Défi → Super → Record) lisent ce classement. **S DÉFI** reste le podium (Défi → Super → Podium).

| | Défi Super |
|---|---|
| Règles | Zen, stock de bombes **0** |
| Graine | `blomix-super-v1` / fx `blomix-super-fx-v1` |
| Save | `blomix_super_daily_save_v1` (`kindRaw` = `super`) |
| Jour fini | `blomix_super_daily_finished_day` / `_score` |
| Record de run | `BlomixLocalSuperHighScore`, pending `BlomixPendingSuperGCScore`, drapeau de rattrapage `blomix_super_mode_best_seeded` |
| Crédit podium | `credited_super_{YYYY-MM-DD}` |
| Carrière locale | `blomix_super_daily_career_points`, pending `blomix_super_daily_pending_gc_points` |
| Rang pastille | `blomix_super_daily_career_rank` / `_pid` |
| Fantôme | `blomix_super_daily_ghost_day` / `_score` / `_ver` (même `engineVersion` 5) |
| Game Center | `dailywin_super` (podium) et `SuperMode` (meilleur score de run) |
| CloudKit | `SuperDailyScore`, recordName `super_{YYYY-MM-DD}_{gamePlayerID}` |
| Télémétrie | `daily_super` |
| Salon | `play_daily_super` (pas de réalisation Game Center) |

**Déblocage.** Puce grisée + cadenas tant que Arcade **et** Five ne sont pas finis le même jour UTC, **7 jours UTC d’affilée**.

- `blomix_super_complete_days` : set des jours où les deux défis sont finis. Un jour n’y entre qu’une fois, au GO du second.
- `blomix_super_unlock_streak` : marche arrière depuis aujourd’hui s’il est complet, sinon depuis hier s’il est complet, sinon 0. Un jour révolu absent remet la série à 0. Aujourd’hui encore ouvert ne casse pas la série.
- `blomix_super_unlocked` : posé à 7, **définitif**.
- Rattrapage (`blomix_super_unlock_bootstrapped`) : si `blomix_daily_finished_day` et `blomix_five_daily_finished_day` sont le même jour, ce jour seul est repris. Il n’existe pas d’historique multi-jours avant la 9.2. Les clés `credited_*` ne servent pas : un jour non joué peut y être marqué.
- Pas de `NSUbiquitousKeyValueStore` : les autres progressions ne sont pas synchronisées non plus.
- Puce grisée : bulle avec `daily.super.locked` et `daily.super.progress`. Le gros bouton DÉFIS ne lance pas le hub.
- Déblocage : au retour accueil, pulse de la puce (sauf Réduire les animations) et panneau `daily.super.unlocked`.
- DEBUG seulement : Réglages, « Débloquer le Défi Super » et « Remettre la série Super à 0 ».

**CloudKit Dashboard** — Public DB, Production, type `SuperDailyScore` (déjà en Production) :

| Champ | Type | Index |
|---|---|---|
| `day` | String | Queryable |
| `score` | Int(64) | Sortable |
| `displayName` | String | — |
| `gamePlayerID` | String | — |

`day` est en **minuscules**, comme Arcade. Five reste `Day`. `recordName` n’est pas queryable : ne pas l’indexer. `displayName` et `gamePlayerID` ne sont pas indexés. Requête : type `SuperDailyScore`, filtre `day` == `YYYY-MM-DD`, pas de tri sur `recordName`. Déployer Development → Production avant qu’un ⌘R écrive (l’entitlement est déjà Production).

### Parties sauvegardées (`DailyLiveScore`)

Les scores **finis** restent sur `DailyScore`, `FiveDailyScore`, `SuperDailyScore`. Une partie seulement sauvegardée (maison, arrière-plan, départ en Duel) s’écrit en plus sur **`DailyLiveScore`**, Public DB, un record par joueur, par défi et par jour. Les versions déjà en vente ne requêtent pas ce type : elles ne le voient pas et ne lui donnent aucun point.

| Champ | Type | Index |
|---|---|---|
| `kind` | String | Queryable — `arcade`, `five` ou `super` |
| `day` | String | Queryable — `YYYY-MM-DD` UTC, minuscules |
| `score` | Int(64) | — (tri en mémoire) |
| `displayName` | String | — |
| `gamePlayerID` | String | — |
| `updatedAt` | Date/Time | — |

`recordName` = `live_{kind}_{YYYY-MM-DD}_{gamePlayerID}` (le `/` du player ID devient `_`). Pas un champ, pas d’index. Permissions : défaut Public, **World read · Authenticated create · Creator write**. Ne pas donner l’écriture Authenticated sur les records des autres. Le type est en **Production** depuis le 13 décembre 2026. Ne pas toucher aux trois types de scores finis.

Le hub du jour fusionne ces lignes avec la sauvegarde locale. Gris, mention **En cours** à côté du score, sans +5 / +3 / +1. À égalité, après les scores finis. Le joueur local garde le score de son appareil. S’il a déjà une ligne finie, la ligne live est masquée. `gamePlayerID` et `teamPlayerID` sont la même personne : les deux sont masqués.

Avant l’authentification, `gamePlayerID` est une chaîne de **64 hex** et le nom est vide. La 9.7 et la 9.8 écrivent alors un `DailyLiveScore` « Joueur inconnu », puis le vrai score sous `A:_…`. Les deux restent. Le hub n’affiche pas les identifiants de 64 hex. À l’ouverture, l’appareil tente de les supprimer : CloudKit n’accepte que les records de cet iCloud. L’écriture attend que Game Center soit authentifié, que `scopedIDsArePersistent` soit vrai, et que le nom affiché soit connu. Le hub retire de l’affichage, et supprime, les records `DailyLiveScore` créés par cet iCloud. Le créateur se reconnaît au **nom** du record utilisateur : comparer `CKRecord.ID` en entier rate ces lignes, parce que la zone n’a pas le même propriétaire. Partie encore ouverte : on garde le record du `gamePlayerID` courant. Partie finie : on les retire tous. Il réécrit le record courant si le nom manquait. Au game over, le score fini est écrit d’abord, puis tous les records live de cet iCloud pour ce jour sont supprimés, pas seulement celui du `gamePlayerID` courant. Si une suppression échoue, le drapeau local reste et le prochain lancement réessaie. À l’expiration (jour clos, partie plus à l’écran), même suppression. Une requête filtrée sur le jour affiché cache un record oublié le lendemain. Podium d’hier, carrière, jauge **À battre** et fantôme restent sur les scores finis.

**Game Center** : podium classique entier, identifiant **`dailywin_super`** (déjà en Production). Record de run : classement **`SuperMode`**, meilleur score, plus haut = mieux, créé comme `FiveMode` et joint à la review 9.3. Il passe en ligne avec l’approbation.

---

## 1. Ce que le joueur voit (cible)

**Deux classements distincts** (ne pas les fusionner dans un seul écran) :

| | Aujourd’hui (scores) | Carrière (points podium) |
|---|---|---|
| Contenu | Scores de **ce** jour UTC | Cumul +5/+3/+1 |
| Entrée | Chip accueil **Défi Arcade**, **Défi Five** ou **Super** → hub du jour de ce kind | Disques **DÉFI** / **5 DÉFI** / **S DÉFI** → onglets carrière |

### Hub unique (un seul écran « jour »)

Tap chip accueil → **toujours** le hub (date du jour **Changa One centrée**, Référence BLOMIX, **Défi à compléter avant hh:mm** en heure locale — toujours visible — puis liste CloudKit + un CTA) :

| État | Libellé du chip accueil | CTA du hub |
|---|---|---|
| Pas encore joué | **Défi du jour** | **Défi !** (lance) |
| Run en cours (save, y compris jour X pendant la grâce) | **Défi du jour** + caption **Avant le …** (clôture **locale**) | **Continuer (score)** — score de la sauvegarde |
| GO déjà fait aujourd’hui (UTC) | **Classement du défi** | **Revenez demain** (grisé, non lancable) |

Tap CTA grisé : rien (déjà sur le classement). Tap chip grisé/renommé : **même hub**.

Dans la liste : noms 1 / 2 / 3 en **Changa One** (1er plus grand) ; à droite, **+5 / +3 / +1** en gouttière (`BlomixCutoutTitleView`) pour les places du jour (égalités = mêmes points, places sautées). Calcul **client**, pas un champ CloudKit. Les lignes finies viennent des trois types de scores finis. Une partie sauvegardée est grise, avec **En cours** à côté du score (`daily.hub.in_progress`, six langues). La sienne est lue sur l’appareil. Celles des autres viennent de `DailyLiveScore`. Pas de +5 / +3 / +1 sur ces lignes : les pastilles restent celles des scores finis. À égalité, la ligne grise passe après les scores finis. Un joueur déjà fini n’est pas doublé. CTA **Revenez demain** : grisé, non cliquable.

Sous la liste, au-dessus du CTA : petite boîte **Podium d’hier** (`DailyScore` du jour UTC précédent). Jusqu’à 3 noms, ordre du classement, ceux qui ont gagné +5/+3/+1 — **seulement une fois le jour clos** (minuit UTC + 2 h). Pendant la grâce : texte seul **« Classement d’hier encore ouvert »** (pas de noms, pas de +5). Si personne n’a joué la veille (ou CloudKit KO) : la boîte est masquée. Un fetch de la veille ne masque pas le cache HUD du jour affiché (cache **par jour**).

**En partie** : au-dessus du gros score, **À BATTRE** + le meilleur score **fini** CloudKit du jour (pas le record Arcade, pas une partie seulement sauvegardée). Liste du jour lue **avant** la grille (accueil / hub), snapshot figé — pas de CloudKit pendant la run. Si le score dépasse le leader, le chiffre **suit la run en jaune** (`#ffb200`) jusqu’à la fin. Jauge 0→N°1 : gouttière peau 0→curseur (3 pt) ; ticks 1×4 encore devant ; déjà dépassés masqués ; prochain en rose ; pas de vert si aucun score perso du jour ; jaune = leader du jour. Rang live au-dessus du curseur ; le chiffre gonfle et défile au passage d’un rang, plus paillettes.

**Game Over** (court, après `end.wav`) : **ton score** + rang live + **Accueil** + **Classement** (→ hub, où tu te vois dans la liste). Pas de récap justesse.

**Quitter une run en cours** (maison, en haut à droite) : pause, overlay de sauvegarde, coche, accueil. Le slot du mode est écrit (Arcade **ou** Zen **ou** Five **ou** le défi en cours). Hero Continuer = Arcade, chip Zen = Zen, chip Five = Five, hub = Défi — **sans** confirmation oui/non, **sans** écrasement croisé. La moyenne n’est pas incrémentée.

**Duel depuis l’accueil** : lobby joueurs, **sans** abandonner Arcade/Zen ni le défi. **Duel pendant une run** : snapshot dans le slot du mode en cours ; au retour, reprise de cette grille.

**Disque défi** : rang GC **carrière** (points), pas la liste du jour — comme les 4 autres disques.

### Pourquoi ce chemin

- Un seul endroit pour « les scores d’aujourd’hui ».
- On **voit** le défi (et les scores) **avant** de jouer — c’est un défi, pas une surprise.
- Après la partie, le chip **change de métier** (jouer → consulter) sans nouveau menu.
- On ne mélange pas « qui a gagné aujourd’hui » et « qui a le plus de points depuis toujours ».

Pas de Duel, pas de film, pas de 2 grilles.

---

## 2. « La même partie » — ce que ça impose au hasard

Aujourd’hui le solo tire avec `Double.random` / `randomElement()` (`randomNextPlayableBlock`, lignes, remplacement Magix → couleur). Le Duel a déjà un RNG **seedé** (`BlomixPvPSeededBlockRNG`) mais **sans Magix**.

Pour que deux joueurs qui jouent **les mêmes colonnes** voient **la même chose**, il faut **deux flux** distincts :

| Flux | Contenu | Ne doit PAS dépendre |
|---|---|---|
| **File** (seed du jour uniquement) | Blox / Brix / **kind** Magix de la file à 3 ; chaque ligne des 10 (8 cases, **sans Magix** comme aujourd’hui) | Des colonnes jouées, des bombes, du juice |
| **Effets** (seed + événement) | Chemin CHROMAX, couleur CROSSX/SLASHX/COLORX, décalages SCRUMBLX, hops BOMBX, couleur TWISTX, etc. | De la file (ne pas avancer le flux File) |

Si on mélange les deux dans un seul compteur : un CHROMAX posé plus tôt **décale** toute la file suivante → ce n’est plus la même partie.

Les effets Magix **dépendent de la case d’atterrissage** (CROSSX = cette ligne + colonne). C’est voulu : le skill, c’est *où* tu poses. Deux joueurs identiques jusqu’au Magix → même effet. Deux colonnes différentes → grilles différentes, **file encore identique**.

**Timer Arcade :** ce n’est pas du hasard, c’est du skill (tu poses avant 0). Deux joueurs qui timeout à des moments différents ont **divergé** comme s’ils avaient choisi des colonnes différentes. La **file** reste la même.

**Auto-drop :** si le joueur maintient une visée, cette colonne est posée (comme Arcade). Sinon la colonne auto **peut différer** d’un joueur à l’autre (décision produit : sans importance). Pas besoin de le seeder. La file, elle, reste identique.

Lignes des 10 : aujourd’hui `generateNextRandomLineRowIndependentCells()` puis on **remplace** les Magix par une couleur **non seedée**. En Défi : tirer la ligne **déjà** sans Magix, tout depuis le flux File (Brix dans la ligne : **oui**, comme Arcade, sauf si on décide le contraire).

Skin Alea / thème chrome : **visuel**, pas dans la graine.

---

## 3. Reco règles de partie (à figer avant code)

| Sujet | Reco | Pourquoi |
|---|---|---|
| Base | **Arcade** (timer, stages 1…Ultime, ×1…×6, bombe qui grandit, auto-drop) | Demandé : même accélération |
| Magix | **Oui**, mêmes raretés | Demandé ; catalogue actuel |
| Lignes | Tous les 10 coups, seedées, pas de Magix | Comme Arcade |
| Bombes | 5 au départ, **zone selon le stage** (comme Arcade) | Pas le 3×3 Zen |
| Grille vide +500 | Oui, **× le stage** | Comme Arcade |
| SAINTX +200 | Oui, **× le stage** | Comme Arcade |
| Auto-drop | Hasard **OK** (comme Arcade) | Colonne différente sans importance |
| Retry | **1 seule partie** / jour UTC | Bouton grisé « revenez demain » après GO |
| Fuseau | **UTC** | Un seul jour mondial ; clôture = minuit UTC + **2 h** |
| Continuer Arcade / Zen / Défi | Trois slots ; pas d’abandon croisé | Duel accueil = lobby, sans clear |

---

## 4. Graine calendaire

- Clé jour : `YYYY-MM-DD` en **UTC** (tranché). Pas de seed par fuseau : Tokyo, Paris et Los Angeles jouent la **même** partie ce jour UTC-là.
- `seed = hash("blomix-daily-v1" + date)` → `UInt64` (algorithme **documenté**, reproductible).
- La partie **verrouille** la date/seed au **lancement**.
- **Clôture** : `00:00 UTC du lendemain + 2 h` (instant mondial unique). L’heure **affichée** est cet instant en fuseau **local** (date + heure, jamais « 02:00 UTC »).
- **Pendant la grâce** (00:00–02:00 UTC) :
  - save X encore valable → hub / jauge / fantôme = **X**, CTA Continuer, pas de run Y ;
  - pas de save X → hub **Y** (Défi ! / Revenez demain) ; boîte d’hier = « encore ouvert » ;
  - liste CloudKit de X peut encore bouger ; **aucun** +5/+3/+1 ni submit `dailywins_arc` pour X.
- **Après la clôture** : save X hors grille → **effacée**, pas d’upsert. Grille **encore ouverte** (jamais revenu à l’accueil) → le GO est **classé** sur X (décision au `triggerGameOver`). Puis hub Y.
- Reprendre **le lendemain matin** (France) = trop tard : voulu, d’où la deadline sur le chip.
- Version de format `v1` dans le hash : si on change le tirage Magix plus tard, les vieux scores ne se mélangent pas.

---

## 5. Points podium et les deux classements

**Tranché.** Podium **UTC, à la clôture du jour** (minuit UTC + 2 h, pas au Game Over, pas à 00:00 UTC pile) :

| Place du jour (score) | Points GC |
|---|---|
| 1er | **+5** |
| 2e | **+3** |
| 3e | **+1** |
| 4e et plus | **0** |

Moins de 3 joueurs : on attribue quand même 5 / 3 (s’il y a un 2e) / 1.  
Le board GC **`dailywins_arc`** (nom ASC `DailyWin_arc`) est un **cumul** de ces points (on soumet le total).

Le rang affiché **au GO** est le rang **live** (parmi ceux qui ont déjà fini). Il **n’est pas** encore les +5/+3/+1 : quelqu’un peut te passer après.

**Attribution :** pas de serveur BLOMIX, et Game Center **interdit** d’écrire le score d’un autre joueur.

| Surface | Source | Écriture | Doublon |
|---|---|---|---|
| Onglet in-app **Défi** + pastille accueil | Recalcul +5/+3/+1 sur `DailyScore` des jours **clos** | **Aucune** (lecture) | Idempotent : 1 record CK / joueur / jour ; 1 podium / joueur / jour. Pastille accueil : le rang Défi part dans la **vague des 5** (pas d’affichage isolé) ; cache 20 s accélère le fetch. |
| Board GC `dailywins_arc` | `submitScore` **du joueur local** seulement | Local UserDefaults `credited_{day}` + total GC | Pas d’écriture du score d’un pair |

Ouvrir l’app (toi ou un autre) **ne rajoute pas** de points sur l’onglet in-app : chacun recalcule la même somme. Le 2e qui ouvre soumet **son** +3 à Game Center, ça ne touche pas tes +5.

Après clôture (accueil / foreground / auth GC), le client parcourt les **14** derniers jours **clos** (horloge reculée de 2 h) : s’il est 1/2/3 et n’a pas encore crédité ce `day`, il ajoute 5/3/1 **chez lui** puis `submitScore` du total GC. Pas de serveur : un client 8.3 peut encore écrire un `DailyScore` après freeze (best-effort, comme le reste de CK).

| | Classement **du jour** (GO + bouton) | Classement **points défi** (GC, disque accueil) |
|---|---|---|
| Question | Mon **score** aujourd’hui | Mes **points podium** cumulés |
| Reset | Chaque jour UTC | Jamais (sauf board `_v2`) |
| Stockage | CloudKit `DailyScore` | Game Center `dailywins_arc` |

**Égalité de score (tranché) :** même score = même place, **mêmes points** (deux 1ers → +5 chacun ; le suivant est 3e +1, pas de 2e).

---

## 6. Architecture proposée (sans code)

```
Accueil ──Défi du jour──► GameScene (flag daily, RNG seedé)
                              │
                         Game Over daily
                              ├─ score local
                              ├─ Arcade : submitScore + moyenne + total (comme une partie Arcade)
                              ├─ CloudKit upsert score du jour (best-effort)
                              ├─ fetch rang (query date = jour verrouillé)
                              └─ (points 5/3/1 : au passage du jour UTC, voir §5)
```

- **Pas** de `protocolVersion` Duel.
- CloudKit : nouveau type (ex. `DailyScore`) — **schéma Public DB à créer en prod** (comme `AvailablePlayer`). Champs minimaux : `day` (String queryable), `score`, `displayName`, `won` (0/1), `gamePlayerID` dans le `recordName` (`daily_{day}_{gamePlayerID}`) pour que chacun n’écrive **que son** record.
- Permissions : même leçon PvP — on n’écrit que **son** record.
- Gate 503 (`BlomixPublicCloudGate`) : le GO s’affiche **quand même** (score local) ; rang = « — » si CK ko.
- GC non connecté : on joue, on stocke pending wins/score, flush à l’auth (comme Solo/Zen).

Eval (`BlomixMoveAnalyzer`) : ignore déjà les Magix. Recap GO **off** en Défi (écran simple).

---

## 7. Impact produit / technique

| Zone | Impact |
|---|---|
| `GameScene` | Flag mode daily + **même pipeline stage/timer/bombe qu’Arcade** ; file + lignes seedées ; auto-drop inchangé ; effets Magix hashés ; GO dédié |
| Accueil | Chip **Défi du jour** : sous Arcade, mêmes dimensions / style que le hero Arcade. 5ᵉ disque de rang (sous-titre défi), chiffres/libellés **même taille**, rangée un peu resserrée |
| Save | **Slot dédié** `blomix_daily_save_v1` (ne pas écraser Arcade `v2` ni Zen `blomix_zen_save_v1`) ; Duel en cours de run → `saveRun`, pas l’Arcade |
| `ScoreManager` / `LeaderboardViewController` | Score de la run → **aussi** Arcade (highscore `BlomixMainScore_v3` + moyenne). Onglet `dailywins_arc` = **uniquement** les points podium |
| CloudKit | Nouveau record type + index `day` ; Dashboard prod **et** dev |
| ASC | Créer le leaderboard victoires ; **pas** une version magasin tant qu’on reste en TF |
| l10n | Bouton, GO, vide, erreur CK, nom d’onglet — **6 langues** |
| Juice | Réutiliser tel quel |
| PvP / pastille Duel | Défi en cours : capture slot défi + reprise post-match (pas l’Arcade) |

---

## 8. Décisions

### Figées

1. **Points** : 1er +5, 2e +3, 3e +1, le reste 0 ; égalité = mêmes points ; cumul GC. Crédit **après clôture UTC** (§5).  
2. **Retry** : une seule partie. Hub CTA **Revenez demain** après GO.  
3. **Fuseau** : UTC, clôture = minuit UTC + 2 h ; deadline affichée en heure locale.  
4. **Layout accueil** : Arcade sous BLOMIX, chip Défi en dessous, style hero Arcade. 5ᵉ disque **défi** (carrière GC).  
5. **Chemin** : chip → **hub** (liste du jour + CTA Défi ! / Continuer / Revenez demain). Après GO, chip = **Classement du défi** → même hub. Disque ≠ hub.

### Figées (suite)

- Brix dans les lignes seedées : **comme Arcade**.  
- Magix effets : **hash d’événement** (ne consomme pas la file).  
- Chip **en cours** : même pattern qu’Arcade / Zen — titre = **mode**, caption **Continuer**.  
- Score de la run : **aussi** une partie Arcade (highscore + moyenne). Les deux classements défi (jour CK / podium GC) restent à part.  
- Look & feel : hub / GO = chrome existant (puits, capsules, cutout, Sombre/Clair). **Grille = `GameScene` habituelle** (pas une mini-grille).  
- ID GC : **`dailywins_arc`** (nom ASC `DailyWin_arc`). Classic, Integer, **Meilleur score**, plus haut = mieux.

---

## 9. Risques

| Risque | Mitigation |
|---|---|
| Un `Double.random` oublié (file, lignes, CHROMAX, remplacement Magix→couleur) | Inventaire unique : **file + effets Magix** seedés ; auto-drop hors de ça |
| Minuit / voyageur | Seed figée au start ; grâce 2 h ; save hors grille expirée à la clôture |
| Triche (rejouer, outil) | 7.1 : best-effort comme le reste ; pas d’anti-cheat serveur |
| GC « victoires » soumis dans le désordre | Toujours envoyer le **max** connu localement |
| Liste du jour vide au GO | Afficher le score + « 1er pour l’instant » / « rang indisponible » |
| Save Arcade écrasée | Clé séparée, Continuer Arcade inchangé |
| Layout accueil | Hero Défi + hero Arcade empilés + 5 disques : à valider visuellement (surtout iPhone mini / largeur) |

---

## 10. Implémentation (7.1)

Fichiers :

| Fichier | Rôle |
|---|---|
| `BlomixDailyRNG.swift` | File LCG + effets hashés (`blomix-daily-v1` FNV-1a 64) |
| `BlomixDailyChallenge.swift` | Slot `blomix_daily_save_v1`, CK `DailyScore`, podium +5/+3/+1, GC `dailywins_arc` |
| `BlomixDailyHubViewController.swift` | Hub du jour (liste + CTA) |

**CloudKit Dashboard (à faire une fois)** — Public DB, type `DailyScore` :

| Champ | Type | Index |
|---|---|---|
| `day` | String | Queryable |
| `score` | Int(64) | Sortable |
| `displayName` | String | — |
| `gamePlayerID` | String | — |

`recordName` = `daily_{YYYY-MM-DD}_{gamePlayerID}`. Déployer le schéma **Development → Production** (comme `AvailablePlayer`).

Type `FiveDailyScore` (même champs, **sauf** le jour) :

| Champ | Type | Index |
|---|---|---|
| `Day` | String | Queryable (D majuscule — Dashboard ; le code Five lit `Day`, Arcade reste `day`) |
| `score` | Int(64) | Sortable |
| `displayName` | String | — |
| `gamePlayerID` | String | — |

`recordName` = `five_{YYYY-MM-DD}_{gamePlayerID}`.  
Entitlement `com.apple.developer.icloud-container-environment` = **Production** : un ⌘R Xcode voit la **même** Public DB que le magasin (sans ça, même config Release reste en Development — toi seul au classement). Une partie défi lancée depuis Xcode **écrit** donc en prod.

**Prochaines étapes magasin** : 7.3 / 138 en vente. 7.4 / 139 (Watch). Détail : [DEVELOPMENT.md](DEVELOPMENT.md) § Déploiement.

---

## 11. Ordre d’attaque (historique)

1. Figer §8 (surtout victoire + retry + fuseau).  
2. Maquette accueil + GO.  
3. RNG File + lignes + Magix kind ; test déterminisme **sans** UI.  
4. Brancher effets Magix sur hash d’événement ; même test avec CHROMAX/COLORX.  
5. Mode + save dédiée, GO minimal (score + Accueil).  
6. CloudKit rang du jour.  
7. Board GC victoires + onglet.  
8. l10n 5 langues, RULES, CHANGELOG, whats-new, Dashboard CK prod.

Lot 3–4 est le vrai risque « ce n’est pas la même partie ». Le reste est du chrome et de l’infra déjà vue (dispo CloudKit, ScoreManager).
