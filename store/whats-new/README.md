# Nouveautés App Store (« What’s New »)

Source de vérité du champ **Nouveautés** d’App Store Connect. **Pas dans le bundle** : Apple ne lit jamais ce texte depuis l’IPA.

**Mode de travail** : à chaque version marketing, rédiger et traduire les **6** fichiers **dans le même lot** que `DOCS/CHANGELOG.md`. Fastlane les pousse vers ASC (`bundle exec fastlane metadata` ou `release`) — le champ est vide à la création de version ; description et captures ne sont **pas** renvoyées.

Limite Apple : **4000** caractères / langue. Puces courtes, bénéfice joueur — pas le changelog interne. Noms Magix **non traduits**. Même ordre et même nombre de puces dans les 6 fichiers.

Si un lot change encore le bénéfice joueur de **cette** version : rafraîchir les 6 fichiers tout de suite.

## Locales ASC ↔ langues BLOMIX

| Fichier | App Store Connect | `lproj` |
|---|---|---|
| `en-US.txt` | English (U.S.) | `en` |
| `fr-FR.txt` | French | `fr` |
| `de-DE.txt` | German | `de` |
| `es-ES.txt` | Spanish (Spain) | `es` |
| `it-IT.txt` | Italian | `it` |
| `pt-BR.txt` | Portuguese (Brazil) | `pt` |

## Release

1. Vérifier que les 6 fichiers correspondent à `MARKETING_VERSION`.
2. `bundle exec fastlane validate` puis `metadata` ou `release` (`DOCS/DEVELOPMENT.md`).
3. Contrôler les 6 locales dans ASC. Description et captures ne sont pas touchées.

Procédure agents / l10n : `DOCS/LOCALIZATION.md`, `AGENTS.md` (volet 2b).

Le **popup in-app** (accueil, après le splash) est un autre texte, dans `BlomixWhatsNew` + `lproj`. Chaque mise en vente embarque un nouvel `campaignID`. Ses puces racontent l’écart depuis la version marketing précédente, pas le texte de ce dossier recopié tel quel d’une version à l’autre. Un brief qui dit de sauter le popup ne suffit pas ; en cas de doute, demander avant d’archiver. La 8.8 est sortie avec `7.1_daily_duel`, la 9.2 (170) avec la campagne `9.1`. La 9.5 (174) est en vente et embarque la campagne `9.5`. La 9.6 (175) est en vente et embarque la campagne `9.6` (écran Scores, zones et périodes, liste ouverte sur le score). Les fichiers de ce dossier disent l’écart depuis la 10.2 : les trois missions du jour donnent une seule bombe. Ils vont sur la fiche 10.3. Le binaire 10.3 (build 184) est en review (review `2e20174c-d11b-4bd0-aa13-ffe7dc9847e1`, fiche `1418bcc7-16fe-40aa-90eb-3d3974f55f41`, build `8bd0d7ac-160f-4184-bae1-964331b52223`, envoyée le 29 décembre 2026, publication automatique) et embarque la campagne `10.3`. Ne pas renvoyer 184. Le binaire 10.2 (183) est en vente et embarque la campagne `10.2` (review `b1ecf7b4-9c2c-4523-a537-55655131d351`, envoyée le 28 décembre 2026, publication automatique). Le binaire 10.1 (182) est en vente et embarque la campagne `10.1`. Le binaire 10.0 (181) est en vente et embarque la campagne `10.0`. Le binaire 9.9 (180) embarquait la campagne `9.9`. Le binaire 9.8 (177) embarquait la campagne `9.8` (cartes de Scores). La 9.7 (176) embarquait la campagne `9.7` (parties encore en cours). La 9.4 (173) est en vente.

Le **texte promotionnel** (stable, 170 car.) n’est **pas** ici : voir `store/promotional-text/`.
