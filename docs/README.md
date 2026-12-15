# Blomix — Documentation

> **Version de référence** : 8.6  
> **Plateforme** : iOS (UIKit + SpriteKit), Swift  
> **Langues** : Français, Anglais, Allemand, Espagnol, Italien, Portugais (Brésil)

---

## Contenu

### Joueurs et design

| Fichier | Description |
|---|---|
| [RULES.md](RULES.md) | Règles du jeu (mécaniques, scoring, modes) |
| [MAGIX.md](MAGIX.md) | Catalogue Magix en jeu + pistes non codées |
| [MODE_PISTES.md](MODE_PISTES.md) | Pistes de 4ᵉ mode (Contrats, Graine du jour, Marée, Poche Magix, Duo, Atelier, Défi Zen) |
| [JUICE_PISTES.md](JUICE_PISTES.md) | Pistes juice / physique blox · Brix · Magix (pas la spec en jeu) |
| [DAILY_CHALLENGE.md](DAILY_CHALLENGE.md) | Défi Arcade / Défi Five — graine UTC, hub, CloudKit, points podium |
| [TROPHIES.md](TROPHIES.md) | Salon des trophées — spec + 1ʳᵉ version testable |
| [TROPHY_COPY.md](TROPHY_COPY.md) | Copie trophées (brouillon) : murs, nom + maître, seuils, phrases — pas lu par le jeu |
| [RELEASE_8.8.md](RELEASE_8.8.md) | Jalon 8.8 : calendrier (vente **18 nov. 2026**), actions humaines, nomination featuring |
| [BOT_DUEL.md](BOT_DUEL.md) | Duel vs bots (BABYBOT … BOT1) |
| [VFX_AND_ANIMATIONS.md](VFX_AND_ANIMATIONS.md) | Juice Spec : animations, particules, sons, timings |
| [DA_NEON_ARCADE.md](DA_NEON_ARCADE.md) | Néon Arcade (local 10.0) : rendu, déblocage à 1 000 000 points |
| [GLOSSARY.md](GLOSSARY.md) | Terminologie canonique (code ↔ joueur ↔ UI) |

### Technique

| Fichier | Description |
|---|---|
| [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md) | Référence technique (architecture, HUD, sauvegarde, localisation) |
| [WATCH_ZEN.md](WATCH_ZEN.md) | Spec Apple Watch v1 — compagnon Zen light (7.4) |
| [PVP_MATCHING.md](PVP_MATCHING.md) | Appariement PvP : défis CloudKit, invites GameKit, échecs silencieux |
| [BOT_DUEL.md](BOT_DUEL.md) | Duel vs bots — isolation, Elo in-app, 0 filaire |
| [EVAL.md](EVAL.md) | Fonction d'évaluation des coups (`BlomixMoveAnalyzer`) — récap / pire coup |
| [LOCALIZATION.md](LOCALIZATION.md) | Guide de localisation FR/EN/DE/ES/IT/PT (`BlomixL10n`) |

### Projet et maintenance

| Fichier | Description |
|---|---|
| [DEVELOPMENT.md](DEVELOPMENT.md) | Build, debug, tests manuels, conventions |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Conventions de contribution et maintenance doc |
| [CHANGELOG.md](CHANGELOG.md) | Historique des versions |
| [EVALUATION_EDITEUR.md](EVALUATION_EDITEUR.md) | Évaluation éditeur (12 novembre 2026) : verdict, critique par métier, plan 30/60/90 |
| [PLAN_8.9.md](PLAN_8.9.md) | Plan 8.9 : décisions à valider, lots, builds TestFlight (non lancés) |
| [SPEC_6.4.md](SPEC_6.4.md) | Cahier 6.4 / build 118 (accueil, HUD, guide) |
| [SPEC_6.7.md](SPEC_6.7.md) | Cahier 6.7 / build 127 (chrome tactile : puits + capsule) |
| [privacy-policy.html](privacy-policy.html) | Politique de confidentialité (FR/EN) |
| [TELEMETRY.md](TELEMETRY.md) | Mesure anonyme : schéma CloudKit `TelemetryBatch` et étiquette App Privacy |

---

## Résumé rapide

**Blomix** est un puzzle combinatoire 8×8. Le joueur place des **Blox** colorés pour former des chaînes de 5 blocs ou plus (8-connexité). Des **Brix** résistants, des **blocs Magix** aux effets spéciaux, des **bombes** et une **ligne entrante tous les 10 coups** rendent la gestion de l'espace critique.

**Modes principaux :**
- **Solo stagé** — timer par coup, multiplicateur de score progressif (6 stages)
- **Zen** — sans timer ni stages, classement dédié
- **Défi du jour** — même Arcade, file seedée UTC, 1 run / jour
- **PvP** — 1 vs 1 via Game Center, RNG partagé, attaques par paliers de score (vs bots : [BOT_DUEL.md](BOT_DUEL.md))
- **Tutoriel** — séquence guidée au premier lancement

---

## Carte de lecture

| Je suis… | Commencer par… |
|---|---|
| Nouveau joueur / game designer | `RULES.md` → `MAGIX.md` → `GLOSSARY.md` |
| Développeur rejoignant le projet | `DEVELOPMENT.md` → `PROJECT_CONTEXT.md` |
| Sound / VFX designer | `VFX_AND_ANIMATIONS.md` → `JUICE_PISTES.md` → `GLOSSARY.md` |
| Traducteur | `LOCALIZATION.md` → `GLOSSARY.md` |
| Mainteneur / release | `CHANGELOG.md` → `store/whats-new/` → `DEVELOPMENT.md` § Déploiement (Fastlane) |
| Jalon 8.8 (Five + salon, 18 nov. 2026) | `RELEASE_8.8.md` → `TROPHY_COPY.md` → `TROPHIES.md` |
| Apple Watch (Zen light, 7.4) | `WATCH_ZEN.md` |

---

*Maintenir ces fichiers à jour lors des évolutions majeures du jeu.*
