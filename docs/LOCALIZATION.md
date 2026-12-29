# Blomix — Guide de localisation

> **Langues supportées** : Français (`fr`), Anglais (`en`), Allemand (`de`), Espagnol (`es`), Italien (`it`), Portugais (`pt`, brésilien)  
> **Version de référence** : 8.6

---

## Architecture

```
Blomix/Blomix/
├── BlomixL10n.swift          # Pont typé (point d'entrée code)
├── en.lproj/
│   ├── Localizable.strings   # Chaînes UI principales
│   ├── tips_of_day.json
│   ├── gameover_quotes.json
│   └── InfoPlist.strings     # NSGKFriendListUsageDescription
├── fr.lproj/
│   ├── Localizable.strings
│   ├── tips_of_day.json
│   ├── gameover_quotes.json
│   └── InfoPlist.strings
├── de.lproj/
    ├── Localizable.strings
    ├── tips_of_day.json
    ├── gameover_quotes.json
    └── InfoPlist.strings
├── es.lproj/
│   ├── Localizable.strings
│   ├── tips_of_day.json
│   ├── gameover_quotes.json
│   └── InfoPlist.strings
├── it.lproj/
│   ├── Localizable.strings
│   ├── tips_of_day.json
│   ├── gameover_quotes.json
│   └── InfoPlist.strings
└── pt.lproj/
    ├── Localizable.strings
    ├── tips_of_day.json
    ├── gameover_quotes.json
    └── InfoPlist.strings
```

Le `pt.lproj` est du **portugais brésilien** (`você`). iOS s’en sert aussi en repli pour le portugais du Portugal. Fiche App Store : locale **`pt-BR`** (Brésil). Pas de `pt-PT` magasin pour l’instant.

Fichiers legacy (encore référencés en fallback) :
- `rules.txt` — anciennes règles statiques (legacy ; non exposé par l’UI moderne)
- `credits.txt` — legacy (non branché UI) ; crédits via clés `credits.section.*` + `BlomixCreditsViewController`  
- Overlay tutoriel paginé UIKit (`GameTutorialOverlayView`) — legacy ; le chemin joueur est le tuto interactif dans `GameScene`

L'UI moderne utilise `BlomixL10n` pour les chaînes ; le tutoriel remplace l’ancien `rules.txt`.

---

## Ajouter une chaîne UI

### 1. Déclarer dans `BlomixL10n.swift`

```swift
// MARK: - Ma section

static var monBouton: String { tr("ma_section.mon_bouton", comment: "Description pour traducteur") }

static func scoreFormat(_ points: Int) -> String {
    String(format: tr("ma_section.score_format", comment: "%lld = score"), points)
}
```

Conventions de clés : `section.sous_section` en snake_case (ex. `game_over.restart`, `hud.next_blox`).

### 2. Ajouter les traductions

**`en.lproj/Localizable.strings`**
```
"ma_section.mon_bouton" = "My button";
"ma_section.score_format" = "Score: %lld";
```

**`fr.lproj/Localizable.strings`** (et `de` / `es` / `it` / `pt` si la clé est visible dans ces langues)
```
"ma_section.mon_bouton" = "Mon bouton";
"ma_section.score_format" = "Score : %lld";
```

### 3. Utiliser dans le code

```swift
label.text = BlomixL10n.monBouton
scoreLabel.text = BlomixL10n.scoreFormat(1250)
```

> Ne pas utiliser `String(localized:)` pour les clés dynamiques — `BlomixL10n.tr()` utilise `NSLocalizedString` à la place.

---

## Nouveautés App Store (hors bundle)

Le champ **What’s New** d’App Store Connect n’est **pas** une chaîne `lproj` et n’est **pas** lu dans l’IPA. Source de vérité : `store/whats-new/`. **Systématique** à chaque version marketing (même lot que le CHANGELOG) — Fastlane pousse ensuite vers ASC (`metadata` / `release`).

### Fichiers (toujours les 6)

| Fichier | Locale ASC | `lproj` |
|---|---|---|
| `store/whats-new/en-US.txt` | English (U.S.) | `en` |
| `store/whats-new/fr-FR.txt` | French | `fr` |
| `store/whats-new/de-DE.txt` | German | `de` |
| `store/whats-new/es-ES.txt` | Spanish (Spain) | `es` |
| `store/whats-new/it-IT.txt` | Italian | `it` |
| `store/whats-new/pt-BR.txt` | Portuguese (Brazil) | `pt` |

### Rédaction

1. Partir du **bénéfice joueur** de la version (spec / CHANGELOG), pas des noms de fonctions.
2. FR d’abord, puis EN / DE / ES / IT / PT **dans le même lot**. Même nombre de puces, même ordre.
3. Puces courtes (`• …`). Limite Apple : 4000 caractères. Noms Magix **non traduits**.
4. Ne pas recopier `DOCS/CHANGELOG.md`. Ne pas ajouter à `BlomixL10n` ni au target Xcode.
5. Un lot qui change encore le bénéfice joueur **de cette version** : rafraîchir les **6** fichiers.

Détail release : `store/whats-new/README.md`.

### Popup in-app (accueil)

Après le splash, une fois par campagne (`BlomixWhatsNew`). **Ce n’est pas** le champ ASC Nouveautés (`store/whats-new/`). Chaque binaire mis en vente embarque un popup. Les puces racontent **l’écart depuis la version marketing précédente**, pas l’historique et pas le texte de la campagne d’avant. Un brief qui dit de ne pas y toucher ne dispense pas la distribution. En cas de doute sur le texte, demander avant d’archiver. La 8.8 est sortie avec `7.1_daily_duel`. La 9.2 (build 170) est sortie avec la campagne `9.1` : les joueurs ont vu les pastilles vertes et l’Encre, pas le Défi Super.

À chaque `MARKETING_VERSION` qui a une note joueur :

1. Nouvel `BlomixWhatsNew.campaignID` (ex. `9.5`). L’ancienne clé UserDefaults `blomix_whatsnew_dont_show_<id>` ne se réinitialise pas toute seule.
2. Réécrire `factTexts` et les clés des puces en **FR + EN + DE + ES + IT + PT**. Même nombre, même ordre. Seulement ce qui change depuis la version d’avant.
3. Si des testeurs ont déjà tapé « Ne plus montrer » et que les puces changent encore avant la release : nouvel id (ex. `8.9b`).
4. Si la version précédente est encore en review et que celle-ci la remplacerait avant son approbation : demander. Les joueurs qui sautent une version ne voient pas son popup.

Les cartes de mission du jour sont `mission.<id>` (six langues), plus `mission.bomb_reward`. Le compte à côté du nom est `mission.stock_count` (« B ×%lld », la lettre B ne se traduit pas) et `mission.stock_a11y`. La phrase sous les cartes est `mission.prompt`. Les noms Magix ne se traduisent pas. La source **10.3 / 184**, en review (review `2e20174c-d11b-4bd0-aa13-ffe7dc9847e1`, envoyée le 29 décembre 2026, publication automatique), embarque la campagne **`10.3`** : les trois missions du jour, ensemble, donnent une bombe. Clé `whatsnew.mission_set`. Le binaire **10.2 / 183**, en vente, embarque **`10.2`**. Les clés `whatsnew.missions`, `whatsnew.mission_bomb` et `whatsnew.neon_dialog` restent dans les langues et ne s’affichent plus. Le binaire **10.1 / 182**, en vente, embarque **`10.1`**. Les clés `whatsnew.salon_super`, `whatsnew.scores_super`, `whatsnew.neon_alea` et `whatsnew.update_banner` restent dans les langues et ne s’affichent plus. Les clés `neon.alea_offer_title`, `neon.alea_offer_message`, `neon.alea_offer_accept` et `neon.alea_offer_keep` proposent le skin Alea à l’entrée de Néon (six langues). Le binaire **10.0 / 181**, en vente, embarque **`10.0`** (Néon Arcade, tubes de verre teinté, éclairs et sons, Magix en attente de plus en plus audible ; Classique, Encre et Sombre ne changent pas). Le binaire **9.9 / 180** embarquait **`9.9`** (un score de Défi en cours n’apparaît plus deux fois, dont une sous un joueur inconnu). La **9.8 / 177** embarquait **`9.8`** (dans Scores, les lieux sont de grandes cartes, Monde en premier, le rang sur la carte). La **9.7 / 176** embarquait **`9.7`** (parties de Défi encore en cours des autres joueurs, en gris, avec « En cours »). Le binaire **9.6 / 175** embarquait **`9.6`** (écran Scores : portes, zones et périodes, liste ouverte sur le score). La **9.5 / 174** est en vente et embarque **`9.5`**. La **9.4 / 173** est en vente et embarque **`9.4`**. Le binaire **9.3 / 171** embarque **`9.3`**.

| Clé | Usage |
|---|---|
| `whatsnew.title` | Titre |
| `whatsnew.home_house` | 9.5 — en partie, la maison en haut à droite sauvegarde et ramène à l’accueil |
| `whatsnew.daily_resume` | 9.5 — un défi en pause affiche le score sauvé, et le nom en gris |
| `whatsnew.scores_doors` | 9.6 — Scores en Normal, Défi et Duel, et le total Arcade |
| `whatsnew.scores_places` | 9.6 — monde, six continents, Aujourd’hui et Semaine |
| `whatsnew.scores_focus` | 9.6 — la liste s’ouvre sur le score du joueur |
| `whatsnew.daily_live` | 9.7 — les défis encore en cours des autres joueurs, en gris, avec « En cours » |
| `whatsnew.scores_cards` | 9.8 — dans Scores, grandes cartes, Monde en premier, rang sur la carte |
| `whatsnew.live_once` | 9.9 — un score de Défi en cours n’apparaît plus deux fois, dont une sous un joueur inconnu |
| `whatsnew.neon_look` | 10.0 — Néon Arcade, tubes de verre teinté, à 1 000 000 points |
| `whatsnew.neon_voice` | 10.0 — éclairs et sons Néon, un Magix en attente monte |
| `whatsnew.neon_rest` | 10.0 — Classique, Encre et Sombre ne changent pas |
| `whatsnew.salon_super` | 10.1 — catégorie Super (Score, Énergie) et Damnation dans Folie |
| `whatsnew.scores_super` | 10.1 — sous Normal, Super rejoint Arcade, Five et Zen |
| `whatsnew.neon_alea` | 10.1 — couleurs Alea proposées en Néon, rendues en quittant Néon |
| `whatsnew.update_banner` | 10.1 — la bannière de mise à jour suit le style des boutons |
| `whatsnew.missions` | 10.2 — trois missions du jour entre le nom et le titre |
| `whatsnew.mission_bomb` | 10.2 — un BOMBX par mission, un B par partie neuve, stock à côté du nom |
| `whatsnew.neon_dialog` | 10.2 — les dialogues Néon suivent le style du jeu |
| `whatsnew.mission_set` | 10.3 — les trois missions ensemble donnent une bombe |
| `whatsnew.dont_show` | Bouton définitif ; `generic.ok` = cette session seulement |

La clé `9.9` (`whatsnew.live_once`) reste dans les `lproj`. Elle n’est plus affichée.

La clé `9.8` (`whatsnew.scores_cards`) reste dans les `lproj`. Elle n’est plus affichée.

La clé `9.7` (`whatsnew.daily_live`) reste dans les `lproj`. Elle n’est plus affichée.

Les clés `9.6` (`whatsnew.scores_doors`, `whatsnew.scores_places`, `whatsnew.scores_focus`) restent dans les `lproj`. Elles ne sont plus affichées.

Les clés `9.5` (`whatsnew.home_house`, `whatsnew.daily_resume`) restent dans les `lproj`. Elles ne sont plus affichées.

Les clés `9.4` (`whatsnew.home_scores`, `whatsnew.tagline`, `whatsnew.ink_brix_digit`) restent dans les `lproj`. Elles ne sont plus affichées.

Les clés `9.3` (`whatsnew.super_challenge`, `whatsnew.super_best`) restent dans les `lproj`. Elles ne sont plus affichées.

Les clés `9.1` (`whatsnew.duel_pips`, `whatsnew.ink_worst_move`) restent dans les `lproj`. Elles ne sont plus affichées.

Les clés `9.0` (`whatsnew.ink`, `whatsnew.home_doors`, `whatsnew.magix_card`, `whatsnew.first_game`, `whatsnew.achievements`), `8.9b` et les plus anciennes restent dans les `lproj` (historique). Elles ne sont plus affichées.

### Sondage 8.8 (accueil)

Après 10 parties solo, modal `BlomixPlayerSurveyViewController`. Clés `survey.*` (FR/EN/DE/ES/IT/PT). Q1 réutilise les titres de modes (`start.button`, `start.zen`, `start.daily`, `start.pvp`, `start.five`). Five et BLOMIX **non traduits**.

| Clé | Usage |
|---|---|
| `survey.invite` | Invitation (Oui / Plus tard / Ne plus demander) |
| `survey.yes` / `survey.later` / `survey.never` / `survey.continue` | Boutons |
| `survey.q1` / `survey.q1_hint` | Pourquoi revenir — QCM multi |
| `survey.q2` | Champ libre 200 car. (vide OK) |
| `survey.q3` / `survey.q3_why` | Recommander + pourquoi (optionnel) |
| `survey.rating_low` / `survey.rating_high` | Bornes 0 / 10 de la barre |
| `survey.thanks` | Écran merci ; `generic.ok` pour fermer |

---

## Texte promotionnel App Store (hors bundle, **stable**)

Champ ASC **Texte promotionnel** (≤ **170** car.). Ce n’est **pas** une Nouveauté et **pas** une chaîne `lproj`.

- Source : `store/promotional-text/` (`en-US`, `fr-FR`, `de-DE`, `es-ES`, `it-IT`, `pt-BR`)
- **Ne pas** le mettre dans `whats-new/` (réécrit à chaque version) ni dans le target Xcode
- On ne le régénère **pas** à chaque `MARKETING_VERSION` — Fastlane re-pousse les fichiers existants si le champ ASC est vide

Index : `store/README.md`.

---

## Nom et sous-titre de fiche (hors bundle, **7.5**)

Champs ASC **Nom** et **Sous-titre** (≤ **30** car. chacun). Pas le nom sous l’icône (`BLOMIX`).

- Source : `store/name/` et `store/subtitle/` (6 locales)
- Fastlane les pousse avec `metadata` / `release` **à partir de la version 7.5**
- Mots-clés ASC : inchangés (ne pas les dupliquer ici)

---

## Format JSON (tips et citations)

### `tips_of_day.json`

Tableau d'objets affichés en rotation sur l'écran d'accueil :

```json
[
  { "text": "Tip text here." }
]
```

Toutes les langues doivent avoir le **même nombre d'entrées** (même index = même tip).

### `gameover_quotes.json`

Citations affichées à la fin de partie. Même structure que les tips.

---

## Sections `BlomixL10n` existantes

| MARK | Contenu |
|---|---|
| Commun | Fermer, annuler, alertes quitter |
| Accueil & jeu | Boutons start, liens utilitaires (Réglages · Tutoriel · Salon · Crédits), game over, HUD |
| Salon des trophées | `trophy.*` + `home.icon.salon` (FR/EN/DE/ES/IT/PT) |
| Game Center | Statut connexion GC |
| Skins | Noms des palettes couleur |
| Règles / crédits | Titres modals, bouton avis App Store (`credits.review_*`) |
| Paramètres | Audio, police, langue, apparence. Ligne du haut inchangée : Encre, Sombre, Clair (`settings.visual_style.new` / `settings.appearance.dark` / `.light`). Deuxième ligne, local 10.0 : Néon Arcade (`settings.visual_style.neon`, `neon.*` — FR Néon Arcade, EN Neon Arcade, DE Neon-Arcade, ES Neón Arcade, IT Neon Arcade, PT Neon Arcade) |
| PvP | Lobby, invitations, résultats, Elo |
| Partage | Bouton, a11y, messages accueil/GO, badge record (`share.*`) |
| Tutoriel | Étapes guidées |
| Classements | Leaderboard Arcade / moyenne / Zen / Five / Duel / Défi / 5 Défi |

Parcourir `BlomixL10n.swift` avant d'ajouter une clé pour éviter les doublons.

---

## Terminologie à respecter

Utiliser les noms du [GLOSSARY.md](GLOSSARY.md) :

| Français | Anglais |
|---|---|
| Blox | Blox |
| Brix | Brix |
| Bloc Magix | Magix block |
| Ligne entrante | Incoming line |
| Mode Zen | Zen mode |
| Mode Five | Five (non traduit, 6 langues) |
| Défi | Challenge / Challenge / Desafío / Sfida / Desafio |
| Défi Five (pastille) | 5 DÉFI / 5 DAY / 5 TAG / 5 RETO / 5 SFIDA / 5 DIA |
| PvP | PvP |

Noms Magix (**CHROMAX**, **BRIXED**, etc.) : **ne pas traduire** — identiques dans toutes les langues.

---

## Config projet

`Info.plist` :
```xml
<key>CFBundleLocalizations</key>
<array>
    <string>en</string>
    <string>fr</string>
    <string>de</string>
    <string>es</string>
    <string>it</string>
    <string>pt</string>
</array>
```

La langue affichée suit les réglages iOS de l'appareil. Pas de sélecteur in-app dédié actuellement.

---

## Checklist traduction

- [ ] Clé ajoutée dans `BlomixL10n.swift` avec commentaire traducteur
- [ ] Entrées dans `en`, `fr`, `de`, `es`, `it`, `pt` (`Localizable.strings`)
- [ ] Placeholders `%@`, `%lld`, `%d` identiques dans toutes les langues
- [ ] Termes gameplay conformes au glossaire
- [ ] Test visuel sur simulateur (Réglages → Général → Langue) — au minimum FR et EN

---

## Ajouter une nouvelle langue

1. Créer `xx.lproj/` iPhone avec `Localizable.strings`, `tips_of_day.json`, `gameover_quotes.json`, `InfoPlist.strings` ; Watch `Watch/xx.lproj/Localizable.strings`.
2. Ajouter la locale dans `CFBundleLocalizations` (`Info.plist`) et `knownRegions` (`project.pbxproj`).
3. Enregistrer les fichiers dans les `PBXVariantGroup` Xcode (Localizable, tips, quotes, InfoPlist, Watch).
4. Fiche ASC : `store/{whats-new,promotional-text,name,subtitle}/<locale>.txt` + Fastlane `LOCALES`.
5. Mettre à jour ce document et `PROJECT_CONTEXT.md` §15.

---

*Les règles détaillées du jeu pour les joueurs sont dans [RULES.md](RULES.md), pas dans les fichiers de localisation.*
