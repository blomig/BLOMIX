# Blomix — Guide de développement

> **Version de référence** : 10.3 (build 184, popup `10.3`, en review) — 10.2 (build 183) en vente — 10.1 (build 182) en vente  
> **Dernière mise à jour** : décembre 2026

---

## Prérequis

| Outil | Version minimale |
|---|---|
| macOS | Compatible Xcode 16 |
| Xcode | 16+ (Swift 6) |
| iOS (cible) | 18.0 (`IPHONEOS_DEPLOYMENT_TARGET`) |
| Compte Apple Developer | Requis pour Game Center, CloudKit et déploiement |
| Ruby + Bundler | Pour Fastlane (`bundle install` à la racine) |

---

## Ouvrir et compiler

```bash
git clone https://github.com/blomig/BLOMIX.git
cd BLOMIX
open Blomix/Blomix.xcodeproj
```

1. Scheme **Blomix** → destination simulateur ou appareil physique.
2. **Signing & Capabilities** : renseigner votre `DEVELOPMENT_TEAM` (le projet référence `blomig.BLOMIX`).
3. `⌘R` pour build et run.

| Paramètre Xcode | Valeur actuelle |
|---|---|
| `MARKETING_VERSION` | 10.3 (iPhone et Watch), en review. Le popup embarqué est `10.3`. La 10.2 est en vente. |
| `CURRENT_PROJECT_VERSION` | 184 (iPhone et Watch). 183 est le build 10.2 en vente. 182 est le build 10.1 en vente. |
| `PRODUCT_BUNDLE_IDENTIFIER` | `blomig.BLOMIX` |
| `SWIFT_VERSION` | 6.0 |
| Orientations | Portrait uniquement |
| Watch | cible `BLOMIX Watch`, bundle `blomig.BLOMIX.watchkitapp`, watchOS 10+ (plancher device ; layout 40 mm) |

Schéma **BLOMIX Watch** pour le simulateur / la montre. Compagnon embarqué dans l’IPA iPhone (`Embed Watch Content`). La source est **10.3 / 184** (iPhone et Watch, popup campagne `10.3`, en review : `2e20174c-d11b-4bd0-aa13-ffe7dc9847e1`, fiche `1418bcc7-16fe-40aa-90eb-3d3974f55f41`, build `8bd0d7ac-160f-4184-bae1-964331b52223`, `submittedDate` 2026-12-29T07:05:00.406Z, publication automatique, un seul item : la version). Ne pas renvoyer 184. La **10.2 / 183** est en vente (popup campagne `10.2`, review `b1ecf7b4-9c2c-4523-a537-55655131d351`, fiche `c9719673-1c20-4c4b-82e9-55710e06c749`, build `be64273a-45df-4a88-9386-25247f0d0157`, `submittedDate` 2026-12-28T17:11:52.822Z, publication automatique, un seul item : la version). La **10.1 / 182** est en vente (envoyée le 20 décembre 2026, `READY_FOR_SALE`, popup campagne `10.1`, review `02a8ff81-2c85-4bf5-9b81-659b62ca5065`, fiche `a4609774-c819-44a7-97dd-710ccbcdb033`, build `dcd47a3e-db70-4c6c-826b-1424a17e16cd`, `submittedDate` 2026-12-20T08:21:28.476Z, publication automatique, un seul item : la version). La **10.0 / 181** est en vente au 20 décembre 2026 (popup campagne `10.0`, review `e42ecab2-4b65-4f70-b7eb-291014c62dfa`, fiche `a0e1b7b2-ad49-4950-b897-fc593de83865`, build `b19cc378-3419-44d8-87c4-ea1bdb1835cc`, envoyée le 18 décembre 2026, publication automatique, un seul item : la version). La **9.9 / 180** était en vente (popup campagne `9.9`, review `5ec17ff7-61f8-409d-a88d-e76c5e0d0723`, fiche `d2201b1f-4181-4d48-8aaa-e28f99b1faa8`, build `dc62f326-6e56-4d41-aeb5-83b122b3b29a`, envoyée le 15 décembre 2026, publication automatique, un seul item : la version). La **9.8 / 177** était en vente depuis le 14 décembre 2026 (popup campagne `9.8`, cartes de Scores, review `eba62255-48a2-4e1e-918a-c89a3ac1d867`, envoyée le 13 décembre 2026, publication automatique). La **9.7 / 176** était la version précédente (popup campagne `9.7`, envoyée le 13 décembre 2026, publication automatique). La **9.6 / 175** (popup campagne `9.6`, envoyée le 10 décembre 2026, publication automatique, 59 classements dans la même soumission). La **9.5 / 174** est en vente (popup campagne `9.5`, envoyée le 5 décembre 2026, publication automatique). La **9.4 / 173** est en vente (popup campagne `9.4`). La review du build 172 a été retirée avant cet envoi. **9.3 / 171** embarquait la campagne `9.3`. Watch : même `MARKETING_VERSION` et même `CURRENT_PROJECT_VERSION` que l’iPhone. Apple refuse l’archive sinon (`altool` 90379). watchOS ne remplace la montre déjà installée que si le build augmente. Les clés de partie Watch ne changent pas. Watch ne reçoit pas le semis Encre.

---

## Capabilities et services

Fichier : `Blomix/Blomix/Blomix.entitlements`

| Capability | Usage |
|---|---|
| **Game Center** | Classements solo/Zen, matchmaking PvP, invitations |
| **CloudKit** | Défis PvP (`AvailablePlayer`) + Défi du jour (`DailyScore` / `FiveDailyScore`) + sondage 8.8 (`PlayerSurvey`) — conteneur `iCloud.blomig.BLOMIX`. Schéma Public **Production** à déployer au Dashboard avant TF / magasin. Entitlement `icloud-container-environment` = **Production** aussi pour un ⌘R Xcode (sinon Development, même en config Release). |
| **Push (APS)** | Debug : `development` (`Blomix.entitlements`). Release / TestFlight / App Store : `production` (`BlomixRelease.entitlements`) |

### Tester le PvP

- Deux appareils ou simulateurs avec des comptes Game Center **distincts**.
- Connexion Game Center active dans Réglages iOS.
- Le RNG partagé et la synchronisation sont gérés par `BlomixPvPNetworking.swift`.
- Logique d’appariement et check-list de debug : [PVP_MATCHING.md](PVP_MATCHING.md).

### Tester les classements

- Authentification Game Center au lancement (`GameCenterManager.swift`, `ScoreManager.swift`).
- Simulateur : se connecter via Réglages → Game Center.

### Tester la clôture du Défi (grâce 2 h)

En **Debug** seulement, décaler l’horloge du Défi sans toucher à l’heure iOS :

```
blomix_debug_daily_now_offset  // UserDefaults, TimeInterval en secondes ajoutées à Date()
```

Exemples (lldb, app en pause, puis continuer et passer l’app en arrière-plan / premier plan) :

```
expr UserDefaults.standard.set(TimeInterval(3 * 3600), forKey: "blomix_debug_daily_now_offset")
```

- Offset qui tombe **0–2 h après minuit UTC** → grâce (save X encore là, hub Y « encore ouvert »).
- Offset **≥ 2 h après minuit UTC** → save hors grille expirée, podium créditable.
- Remettre à 0 : `expr UserDefaults.standard.removeObject(forKey: "blomix_debug_daily_now_offset")`.
- Console : `[Daily] utcToday=… hierClos=…`.

Ne pas committer un offset non nul. Release ignore la clé.

### Tester le sondage 8.8

Compteur séparé de l’avis StoreKit. Solo seulement (Défis inclus). Seuil 10, puis +10 si Plus tard.

lldb (app en pause, puis retour accueil) :

```
expr UserDefaults.standard.set(false, forKey: "blomix_survey_8_8_done")
expr UserDefaults.standard.set(10, forKey: "blomix_survey_8_8_games")
expr UserDefaults.standard.set(10, forKey: "blomix_survey_8_8_next_at")
expr UserDefaults.standard.set(true, forKey: "blomix_survey_8_8_seeded")
```

Type CloudKit Production `PlayerSurvey` (recordName `survey88_{gamePlayerID}`) : champs `campaign` String, `modes` String, `improve` String, `recommend` Int64, `recommendWhy` String, `locale` String, `appVersion` String, `gamePlayerID` String. Sans ça, l’upload échoue silencieusement (pending local, retry). Dashboard → Query records.

Reset définitif : `expr UserDefaults.standard.removeObject(forKey: "blomix_survey_8_8_done")` + mêmes `games` / `next_at` ci-dessus.

---

## Architecture (résumé)

La logique gameplay est centralisée dans `GameScene.swift` (~14,5k lignes) :

```
GameViewController          # Root UIKit, tutoriel, invitations GC
    └── SKView
        └── GameScene       # Grille, placement, Magix, stages, HUD SpriteKit

BlomixMoveAnalyzer          # Évaluation pure Swift (sans SpriteKit)
BlomixPvPNetworking         # GKMatch, état partagé, attaques
BlomixPublicCloudGate       # Throttle CloudKit Public (H2H + lobby)
BlomixPlayerSurvey          # Sondage 8.8 → CK `PlayerSurvey`
BlomixProceduralSFX         # Sons procéduraux Magix / feedback
BlomixL10n                  # Pont typé vers Localizable.strings
```

Détail complet : [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md) §16.

---

## Fichiers de configuration importants

| Fichier | Rôle |
|---|---|
| `color_skins.json` | Skins de couleurs (Default + Perso) |
| `en.lproj/` / `fr.lproj/` | Chaînes UI, tips, citations |
| `Assets.xcassets/WebImages/` | Sprites blox, Magix, HUD, écrans |
| `Info.plist` | Polices embarquées, localisations, Game Center |

---

## Ajouter un son

1. Placer le fichier dans `Blomix/Blomix/Sounds/` (formats `.wav` / `.mp3`).
2. Référencer via l'enum `BlomixMatchSFX` dans `GameScene.swift`.
3. Documenter dans [VFX_AND_ANIMATIONS.md](VFX_AND_ANIMATIONS.md) (déclencheur, timing, volume).

Sons procéduraux : `BlomixProceduralSFX.swift` (pas de fichier audio).

---

## Ajouter une chaîne traduite

Voir [LOCALIZATION.md](LOCALIZATION.md). En bref :

1. Ajouter la propriété dans `BlomixL10n.swift`.
2. Ajouter la clé dans `en.lproj/Localizable.strings` **et** `fr.lproj/Localizable.strings`.
3. Utiliser `BlomixL10n.maCle` dans le code (jamais de chaîne en dur dans l'UI).

---

## Debug et flags utiles

| Flag / constante | Fichier | Effet |
|---|---|---|
| `evalEnabled` | `BlomixMoveAnalyzer.swift` | Active le moteur d'évaluation |
| `realtimeFeedbackEnabled` | `BlomixMoveAnalyzer.swift` | Popups `!!` / `?` en jeu (désactivé en prod) |
| `MagixRules.spawnProbabilityByKind` | `GameScene.swift` | Probabilités de spawn Magix |
| `PriksRules.spawnProbability` | `GameScene.swift` | Probabilité de spawn Brix |

---

## Tests

Deux jeux de références, sans toucher au gameplay de `GameScene` :

```bash
# Moteur Watch (WatchZenRules, WatchMagixResolve) et BlomixDailyRNG, graines fixes.
# Mac, hors app : Package.swift à la racine. 8 tests.
swift test

# BlomixMoveAnalyzer et le chrono actif (`BlomixActivePlaySession`).
# BlockType est dans GameScene.swift, donc la cible
# BlomixReferenceTests est hébergée par l’app (`@testable import BLOMIX`).
# Ne pas passer CODE_SIGNING_ALLOWED=NO : au lancement, GameScene ouvre
# CloudKit et le conteneur exige l’entitlement iCloud. Sans signature,
# l’app s’arrête avant que XCTest se connecte.
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
  xcodebuild test -project Blomix/Blomix.xcodeproj -scheme Blomix \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -only-testing:BlomixReferenceTests
```

Le package ne compile pas l’analyseur : extraire `BlockType` de `GameScene.swift` est hors de ce lot. La compilation de l’app seule (`xcodebuild build … CODE_SIGNING_ALLOWED=NO`) ne lance pas cette cible.

La checklist manuelle reste la validation de partie :

Validation manuelle recommandée :

- [ ] Partie solo complète (6 stages + game over)
- [ ] Mode Zen (pas de timer)
- [ ] Chaque variante Magix (spawn forcé en debug si besoin) — **6.5 : SLASHX** centre / bord / coin
- [ ] Sauvegarde / reprise (`BlomixSoloSaveManager`)
- [ ] PvP invitation + match complet
- [ ] Classements Game Center
- [ ] Changement de langue FR ↔ EN
- [ ] Réglages audio (mix SFX / musique)
- [ ] **6.5** Splash → popup TWISTX § / SLASHX (Ok = session, Ne plus montrer = définitif)
- [ ] **6.5** Guide : 9 Magix, glyphe TWISTX = §
- [ ] **6.5** Game Over : % / justesse au-dessus de la barre

---

## Maintenance de la documentation

Lors d'une évolution majeure du gameplay, mettre à jour **en priorité** :

1. `RULES.md` si les règles joueur changent
2. `PROJECT_CONTEXT.md` pour la référence technique
3. `VFX_AND_ANIMATIONS.md` pour tout effet visuel ou sonore
4. `EVAL.md` si la fonction d'évaluation change
5. `GLOSSARY.md` si un terme est ajouté ou renommé
6. `CHANGELOG.md` à chaque release
7. `store/whats-new/` (6 langues) à chaque **version marketing**
8. Popup in-app `BlomixWhatsNew` : **chaque** mise en vente embarque un nouvel `campaignID` et des puces qui racontent l’écart depuis la version précédente (6 langues). Pas les puces de la campagne d’avant. Un brief qui dit de sauter le popup ne suffit pas. En cas de doute, demander avant d’archiver. La 9.2 (170) est sortie avec la campagne `9.1` ; la 8.8 avec `7.1_daily_duel`.

Voir [CONTRIBUTING.md](CONTRIBUTING.md) pour les conventions de commit et de nommage.

---

## Déploiement App Store Connect

Les champs **Nouveautés**, **Texte promotionnel**, **Nom de fiche** et **Sous-titre** ne sont **pas** dans l’IPA. Source de vérité : `store/whats-new/`, `store/promotional-text/`, `store/name/`, `store/subtitle/` (6 locales : `en-US`, `fr-FR`, `de-DE`, `es-ES`, `it-IT`, `pt-BR`). Fastlane les pousse via l’API ; **ne pas** lancer `fastlane deliver init` (ça duplique toute la fiche et peut écraser description / captures). Nom/sous-titre : poussés avec `release` / `metadata`. Captures : upload manuel (`store/asc-assets/README.md`).

Rédaction : [LOCALIZATION.md](LOCALIZATION.md), `store/README.md`. À chaque `MARKETING_VERSION`, écrire les 6 Nouveautés dans le même lot que le CHANGELOG. Le texte promo est **figé** (≤ 170 car.) — on le re-pousse parce qu’Apple le vide souvent à la création de version.

### Prérequis (une fois)

1. App Store Connect → Users and Access → Integrations → **App Store Connect API** → Team Key, rôle **App Manager**.
2. Enregistrer le `.p8` hors git, ex. `~/.appstoreconnect/AuthKey_XXXXXXXXXX.p8`.
3. `cp .env.example .env` et remplir `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_PATH`.
4. Ruby **≥ 3.2** (pas le Ruby système Apple 2.6) :

```bash
brew install ruby@3.3
echo 'export PATH="/opt/homebrew/opt/ruby@3.3/bin:$PATH"' >> ~/.zshrc
hash -r
ruby -v   # 3.3.x
bundle install
```

`xcode-select` doit pointer sur **Xcode.app** (pas les Command Line Tools), ou exporter :

```bash
export DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"
```

Le Fastfile le pose par défaut si la variable est vide.

La clé n’est pas dans le dépôt. Sans `.env`, `validate` fonctionne ; `metadata` / `beta` / `release` / `submit` s’arrêtent avec un message explicite.

### Lanes

Depuis la racine du dépôt :

```bash
bundle exec fastlane validate    # store/ + entitlements (aucun réseau ASC)
bundle exec fastlane metadata    # Nouveautés + promo, 6 langues
bundle exec fastlane beta        # archive Release → TestFlight interne
bundle exec fastlane release     # archive + binaire + textes — PAS de review
bundle exec fastlane submit      # envoi à la review (irréversible)
```

| Variable | Effet |
|---|---|
| `DRY_RUN=1` | `metadata` : génère `fastlane/metadata/.generated/` sans upload |
| `SKIP_WAIT=1` | `beta` : ne pas attendre la fin du processing |
| `CLEAN=0` | pas de `clean` xcodebuild |
| `EDIT_LIVE=1` | `metadata` : écrit le promo sur la version **en vente** |

`release` et `beta` bumpent `CURRENT_PROJECT_VERSION` **iPhone et Watch** au même numéro : `max(local iPhone, dernier build ASC + 1)`. **Committer le pbxproj** après un bump.

`validate` (fastlane) ne compare pas la Watch. `altool --validate-app` refuse une Watch embarquée dont `CFBundleShortVersionString` ou `CFBundleVersion` diffère de l’app iPhone (erreur 90379). Les deux cibles doivent porter le même marketing et le même build avant l’archive. `archive_release_ipa!` s’arrête si ce n’est pas le cas.

`release` / `metadata` / `submit` **refusent** de tourner si ASC a déjà une version éditable (review, Pending Developer Release, etc.) dont le numéro **diffère** de `MARKETING_VERSION`. `deliver` avec `skip_app_version_update: false` **renomme** cette fiche au lieu d’en créer une nouvelle, et n’attache pas le nouveau binaire (incident 6.9 : fiche 6.8 → 6.9, build 128 conservé).

Apple n’attache un IPA qu’à une fiche dont le `CFBundleShortVersionString` correspond. Un build TestFlight 6.9 ne peut pas servir une fiche 6.10 : retamper (nouveau `CURRENT_PROJECT_VERSION`).

Fastlane nomme l’italien `it` (pas `it-IT`) dans le dossier généré ; les fichiers `store/**/it-IT.txt` restent la source de vérité.

`submit` coche **Mettre en ligne automatiquement** (`automatic_release: true`) : après approbation Apple, la version passe en vente sans bouton Release manuel.

### Checklist release

1. `store/whats-new/` à jour (6 langues, mêmes puces) + CHANGELOG.
1b. Popup accueil : `BlomixWhatsNew.campaignID` nouveau + `factTexts` en 6 langues (`DOCS/LOCALIZATION.md`). Un id inchangé ne réaffiche rien aux joueurs qui ont tapé « Ne plus montrer ».
2. `bundle exec fastlane validate`
3. `bundle exec fastlane release` (ou `beta` puis `metadata`)
4. Vérifier dans ASC : Nouveautés / promo, build **Valid**, APS production.
5. TestFlight interne.
6. `bundle exec fastlane submit` quand le build est traité (`automatic_release: true`).
7. Après approbation Apple : mise en ligne automatique.

Ce que le pipeline **ne** touche **pas** : description, mots-clés, captures, App Preview, age rating, prix.

### Entitlements push

| Config Xcode | Fichier | `aps-environment` |
|---|---|---|
| Debug | `Blomix/Blomix.entitlements` | `development` |
| Release | `Blomix/BlomixRelease.entitlements` | `production` |

Export compliance : `ITSAppUsesNonExemptEncryption = false` dans `Info.plist` (HTTPS / services Apple uniquement).
