//
//  BlomixL10n.swift
//  Blomix
//
//  Chaînes UI : tables `en` / `fr` / `de` / `es` / `it` / `pt` → Localizable.strings.
//

import Foundation

/// Points d’entrée pour `Localizable.strings` (clés dynamiques → `NSLocalizedString`, pas `String(localized:)` réservé aux littéraux).
enum BlomixL10n {

    private static func tr(_ key: String, comment: String) -> String {
        NSLocalizedString(key, tableName: nil, bundle: .main, value: key, comment: comment)
    }

    // MARK: - Commun

    static var close: String { tr("common.close", comment: "Dismiss full-screen modal") }
    static var cancel: String { tr("common.cancel", comment: "Cancel action (alerts)") }
    static var loading: String { tr("common.loading", comment: "Generic loading label") }

    static var quitConfirmTitle:   String { tr("quit_confirm.title",   comment: "Alert: quit solo game?") }
    static var quitConfirmMessage: String { tr("quit_confirm.message", comment: "Alert: game can be resumed from home") }
    /// Message de sortie Zen (même idée : reprise depuis l’accueil).
    static var quitConfirmMessageZen: String {
        tr("quit_confirm.message_zen", comment: "Alert: game can be resumed from home (Zen)")
    }
    /// Duel (humain ou bot) : abandon = défaite + Elo.
    static var quitConfirmMessagePvp: String {
        tr("quit_confirm.message_pvp", comment: "Alert: quitting an active Duel counts as a loss")
    }
    static var quitConfirmQuit:    String { tr("quit_confirm.quit",    comment: "Alert: confirm quit button") }

    // MARK: - Accueil & jeu (SpriteKit)

    static var gameTagline: String { tr("game.tagline", comment: "Subtitle under BLOMIX title") }
    static var startButton: String { tr("start.button", comment: "Start game on welcome screen") }
    static var startPlay: String { tr("start.play", comment: "Home — launches Arcade, Five or Zen, whichever pill is selected") }
    static var startChallenges: String { tr("start.challenges", comment: "Home — launches the Arcade or Five daily, whichever pill is selected") }
    static var startContinue: String { tr("start.continue", comment: "Home — caption under Arcade / Zen when a save exists") }
    static var startDiscover: String { tr("start.discover", comment: "Home hero — first launch tutorial") }
    static var startDaily: String { tr("start.daily", comment: "Home chip title — Daily Challenge (Défi)") }
    static var startDailyRanking: String { tr("start.daily_ranking", comment: "Home chip title after finishing today's challenge") }
    static var startHeroModeDaily: String { tr("start.hero_mode_daily", comment: "Tiny subtitle under Daily chip when a run is in progress") }
    static var fiveButton: String { tr("start.five", comment: "Five mode button — untranslated brand name") }
    static var homeIconSettings: String { tr("home.icon.settings", comment: "8pt caption under home settings icon") }
    static var homeIconTutorial: String { tr("home.icon.tutorial", comment: "8pt caption under home tutorial icon") }
    static var homeIconShare: String { tr("home.icon.share", comment: "8pt caption under home share icon") }
    static var homeIconCredits: String { tr("home.icon.credits", comment: "8pt caption under home credits icon") }
    static var homeIconSalon: String { tr("home.icon.salon", comment: "8pt caption under home trophy salon icon") }
    static var homeIconScores: String { tr("home.icon.scores", comment: "8pt caption under home scores icon") }
    static var settings: String { tr("start.settings", comment: "Settings link on welcome") }
    static var credits: String { tr("start.credits", comment: "Credits link on welcome") }
    static var zenButton: String { tr("start.zen", comment: "Zen mode button on welcome screen") }
    static var startScreenPlayerUnknown: String { tr("start.player_unknown", comment: "Start screen fallback player name") }
    static func startScreenPlayerName(_ name: String) -> String {
        String(format: tr("start.player_name_format", comment: "Start screen player name; %@ = display name"), name)
    }
    static func startScreenPlayerElo(_ elo: Int) -> String {
        String(format: tr("start.player_elo_format", comment: "Start screen Elo; %lld = rating"), elo)
    }
    static var startScreenPlayerEloUnavailable: String { tr("start.player_elo_unavailable", comment: "Start screen Elo unavailable") }

    static var menuNewGame: String { tr("menu.new_game", comment: "Bottom bar during play") }
    static var menuScores: String { tr("menu.scores", comment: "Bottom bar — leaderboard") }
    static var menuRules: String { tr("menu.rules", comment: "Bottom bar") }
    static var menuSettings: String { tr("menu.settings", comment: "Bottom bar") }
    static var menuMultiplayer: String { tr("menu.multiplayer", comment: "Bottom bar placeholder") }
    static var homeSaveMessage: String {
        tr("home_save.message", comment: "Overlay while the in-progress game is saved before returning home")
    }

    static var gameOverTitle: String { tr("game_over.title", comment: "Game over heading") }
    static var gameOverFocusTitle: String { tr("game_over.focus_title", comment: "Animated Game Over title before overlay") }
    static func gameOverScore(_ score: Int) -> String {
        String(format: tr("game_over.score_format", comment: "Game over score line; %lld = points"), score)
    }
    static var gameOverRestart: String { tr("game_over.restart", comment: "Game over — back home") }
    static var gameOverReplay: String { tr("game_over.replay", comment: "Game over — play again same mode") }
    static var gameOverRecordTitle: String { tr("game_over.record_title", comment: "Personal best overlay title") }
    static func gameOverRecordScore(_ score: Int) -> String {
        String(format: tr("game_over.record_score_format", comment: "Personal best score; %lld = points"), score)
    }
    static func gameOverRecordRankSolo(_ rank: Int) -> String {
        String(format: tr("game_over.record_rank_solo_format", comment: "New solo rank; %lld = rank"), rank)
    }
    static func gameOverRecordRankZen(_ rank: Int) -> String {
        String(format: tr("game_over.record_rank_zen_format", comment: "New zen rank; %lld = rank"), rank)
    }
    static func gameOverRecordRankFive(_ rank: Int) -> String {
        String(format: tr("game_over.record_rank_five_format", comment: "New Five rank; %lld = rank"), rank)
    }
    /// Légende sous la place, quand le même voile est aussi un record.
    static var gameOverRecordCaption: String {
        tr("game_over.record_caption", comment: "Personal best caption under a podium place")
    }
    static func gameOverPlaceOrdinal(_ place: Int) -> String {
        switch place {
        case 1: return tr("game_over.place_ordinal_1", comment: "1st, podium veil")
        case 2: return tr("game_over.place_ordinal_2", comment: "2nd, podium veil")
        default: return tr("game_over.place_ordinal_3", comment: "3rd, podium veil")
        }
    }
    static func gameOverPlaceArcade(_ place: Int) -> String {
        String(format: tr("game_over.place_arcade_format", comment: "Podium place in Arcade; %@ = ordinal"), gameOverPlaceOrdinal(place))
    }
    static func gameOverPlaceZen(_ place: Int) -> String {
        String(format: tr("game_over.place_zen_format", comment: "Podium place in Zen; %@ = ordinal"), gameOverPlaceOrdinal(place))
    }
    static func gameOverPlaceFive(_ place: Int) -> String {
        String(format: tr("game_over.place_five_format", comment: "Podium place in Five; %@ = ordinal"), gameOverPlaceOrdinal(place))
    }
    static func gameOverDailyPlace(_ place: Int) -> String {
        String(format: tr("game_over.daily_place_format", comment: "Live daily podium place; %@ = ordinal"), gameOverPlaceOrdinal(place))
    }
    static var gameOverLeaderboard: String { tr("game_over.leaderboard", comment: "Game over — open rankings") }
    static var gameOverPersonalBest: String { tr("game_over.personal_best", comment: "Shown when new high score") }
    static var gameOverOptimalityLabel: String { tr("game_over.optimality_label", comment: "Subtitle under placement-quality % on game over (justesse / placement)") }
    static var gameOverOptimalityExcludes: String { tr("game_over.optimality_excludes", comment: "Game over — line under the accuracy percent: Magix moves are not scored") }
    static func gameOverMoveStats(excellent: Int, mistakes: Int) -> String {
        String(format: tr("game_over.move_stats_format", comment: "%lld excellent, %lld mistakes"), excellent, mistakes)
    }
    static var gameOverViewWorstMove: String { tr("game_over.view_worst_move", comment: "Game over button to open worst-move overlay") }
    static var gameOverWorstMoveTitle: String { tr("game_over.worst_move_title", comment: "Worst-move overlay title") }
    static var gameOverTapToClose: String { tr("game_over.tap_to_close", comment: "Worst-move overlay dismiss hint") }
    static var gameOverBestMoveLegend: String { tr("game_over.best_move_legend", comment: "Worst-move overlay legend for star marker") }
    static var gameOverWorstMoveLegend: String { tr("game_over.worst_move_legend", comment: "Worst-move overlay legend for skull marker") }
    static var gameOverIncomingLineLabel: String { tr("game_over.incoming_line_label", comment: "Worst-move overlay pending line caption") }
    static var hudBestScoreTitle: String { tr("hud.best_score_title", comment: "HUD best score caption") }
    static var hudDailyToBeatTitle: String { tr("hud.daily_to_beat_title", comment: "HUD caption — today's daily leader to beat") }
    static var hudLeaderScoreTitle: String { tr("hud.leader_score_title", comment: "HUD caption — all-time leaderboard #1 (Arcade / Zen / Five)") }
    static var hudBonusTitle: String { tr("hud.bonus_title", comment: "HUD score multiplier caption (solo)") }
    static func hudBestScore(_ score: Int) -> String {
        String(format: tr("hud.best_score_format", comment: "HUD best score; %lld = score"), score)
    }

    static var hudNextBlox: String { tr("hud.next_blox", comment: "Queue caption above upcoming pieces") }
    static var hudNextLine: String { tr("hud.next_line", comment: "Progress HUD label") }
    static var hudNextBomb: String { tr("hud.next_bomb", comment: "Bomb progress HUD label") }
    static var hudTimeCaption: String { tr("hud.time_caption", comment: "HUD timer caption (solo stage / PvP)") }
    static var hudTimeAimingCaption: String { tr("hud.time_aiming_caption", comment: "HUD timer caption while bomb aim is active") }
    static var hudLineCaption: String { tr("hud.line_caption", comment: "HUD incoming-line counter caption") }
    static var hudAttackCaption: String { tr("hud.attack_caption", comment: "Duel HUD — 0…50 attack meter caption") }

    static var gcStatusChecking: String { tr("gc.status.checking", comment: "Game Center HUD before known state") }
    static var gcStatusOk: String { tr("gc.status.ok", comment: "Game Center authenticated") }
    static var gcStatusOff: String { tr("gc.status.off", comment: "Game Center not signed in") }

    static var skinDisplayPerso: String { tr("skin.display.perso", comment: "Custom skin row name") }
    static var skinDisplayPerso2: String { tr("skin.display.perso2", comment: "Second custom skin row name") }
    static var skinDisplayDefault: String { tr("skin.display.default", comment: "Built-in default skin name") }
    static var skinDisplayAlea: String { tr("skin.display.alea", comment: "Random-generated skin row name") }

    // MARK: - Règles / crédits (fallback si fichier txt absent)

    static var rulesMissingBody: String { tr("rules.missing_file", comment: "Placeholder when rules.txt empty") }
    static var creditsMissingBody: String { tr("credits.missing_file", comment: "Placeholder when credits.txt empty") }

    static var modalRulesTitle: String { tr("modal.rules_title", comment: "Rules screen title") }
    static var modalCreditsTitle: String { tr("modal.credits_title", comment: "Credits screen title") }

    /// Sous-titre header écran Crédits.
    static var creditsTagline: String {
        tr("credits.tagline", comment: "Credits header tagline under BLOMIX")
    }
    static func creditsVersionLine(marketing: String, build: String) -> String {
        String(
            format: tr("credits.version_format", comment: "Credits version; %@ marketing, %@ build"),
            marketing, build
        )
    }

    static var creditsReviewHint: String {
        tr("credits.review_hint", comment: "Credits — why a store review helps")
    }
    static var creditsReviewButton: String {
        tr("credits.review_button", comment: "Credits — open App Store write-review")
    }

    /// Sections structurées de l’écran Crédits (titres + lignes corps).
    static var creditsSections: [BlomixCreditsSection] {
        [
            BlomixCreditsSection(
                title: tr("credits.section.studio.title", comment: "Credits section — studio"),
                lines: bodyLines(tr("credits.section.studio.body", comment: "Credits section body — studio"))
            ),
            BlomixCreditsSection(
                title: tr("credits.section.code.title", comment: "Credits section — code"),
                lines: bodyLines(tr("credits.section.code.body", comment: "Credits section body — code"))
            ),
            BlomixCreditsSection(
                title: tr("credits.section.fonts.title", comment: "Credits section — fonts"),
                lines: bodyLines(tr("credits.section.fonts.body", comment: "Credits section body — fonts"))
            ),
            BlomixCreditsSection(
                title: tr("credits.section.sounds.title", comment: "Credits section — sounds"),
                lines: bodyLines(tr("credits.section.sounds.body", comment: "Credits section body — sounds"))
            ),
            BlomixCreditsSection(
                title: tr("credits.section.music.title", comment: "Credits section — music"),
                lines: bodyLines(tr("credits.section.music.body", comment: "Credits section body — music"))
            ),
            BlomixCreditsSection(
                title: tr("credits.section.palette.title", comment: "Credits section — palette"),
                lines: bodyLines(tr("credits.section.palette.body", comment: "Credits section body — palette"))
            ),
            BlomixCreditsSection(
                title: tr("credits.section.beta.title", comment: "Credits section — beta"),
                lines: bodyLines(tr("credits.section.beta.body", comment: "Credits section body — beta"))
            ),
        ]
    }

    /// Découpe un corps multiligne (`\n` dans Localizable.strings) en lignes non vides.
    private static func bodyLines(_ body: String) -> [String] {
        body
            .replacingOccurrences(of: "\\n", with: "\n")
            .components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    // MARK: - Classement (UIKit)

    static var leaderboardTitle: String { tr("leaderboard.title", comment: "Leaderboard screen title") }
    static var leaderboardSubtitle: String { tr("leaderboard.subtitle", comment: "Under title — leaderboard id") }
    static var leaderboardLoading: String { tr("leaderboard.loading", comment: "Status while fetching") }
    static var leaderboardGcSignIn: String { tr("leaderboard.gc_sign_in", comment: "Prompt when not authenticated") }
    static func leaderboardGcError(_ message: String) -> String {
        String(format: tr("leaderboard.gc_error_format", comment: "Error prefix; %@ = system message"), message)
    }
    static var leaderboardNotFound: String { tr("leaderboard.not_found", comment: "Leaderboard id missing") }
    static func leaderboardLoadError(_ message: String) -> String {
        String(format: tr("leaderboard.load_error_format", comment: "Load failure; %@ = message"), message)
    }
    static var leaderboardEmpty: String { tr("leaderboard.empty", comment: "No scores yet") }
    static func leaderboardTopCount(_ n: Int) -> String {
        String(format: tr("leaderboard.top_count_format", comment: "e.g. Top 12; %lld = count"), n)
    }
    static func leaderboardRankWindow(from first: Int, to last: Int) -> String {
        String(
            format: tr("leaderboard.rank_window_format", comment: "Visible ranks when the list does not start at 1; first %lld, last %lld"),
            first,
            last
        )
    }
    static func leaderboardPoints(_ score: Int) -> String {
        String(format: tr("leaderboard.points_format", comment: "Row secondary; %lld = score"), score)
    }
    static func leaderboardElo(_ score: Int) -> String {
        String(format: tr("leaderboard.elo_format", comment: "Row secondary for Elo leaderboard; %lld = rating"), score)
    }
    static var leaderboardMainTab: String { tr("leaderboard.main_tab", comment: "Main score leaderboard tab") }
    static var leaderboardEloTab:  String { tr("leaderboard.elo_tab",  comment: "Elo leaderboard tab") }
    static var leaderboardAvgTab:  String { tr("leaderboard.avg_tab",  comment: "Average score leaderboard tab") }
    static var leaderboardZenTab:  String { tr("leaderboard.zen_tab",  comment: "Zen mode leaderboard tab") }
    static var leaderboardDailyTab: String { tr("leaderboard.daily_tab", comment: "Daily challenge career points tab") }
    static var leaderboardFiveTab: String { tr("leaderboard.five_tab", comment: "Five mode leaderboard tab") }
    static var leaderboardSuperTab: String { tr("leaderboard.super_tab", comment: "Super best-score leaderboard tab") }
    static var leaderboardFiveDailyTab: String { tr("leaderboard.five_daily_tab", comment: "Five daily career points tab") }
    static var leaderboardSuperDailyTab: String { tr("leaderboard.super_daily_tab", comment: "Super daily career points tab") }
    static func leaderboardAverage(_ score: Int) -> String {
        String(format: tr("leaderboard.avg_format", comment: "Row secondary for avg leaderboard; %lld = avg score"), score)
    }
    static func leaderboardAvgGameCount(_ count: Int) -> String {
        String(format: tr("leaderboard.avg_game_count", comment: "Game count shown on avg leaderboard row; %lld = count"), count)
    }
    static var leaderboardDoorNormal: String { tr("leaderboard.door.normal", comment: "Scores group — free play") }
    static var leaderboardDoorDaily: String { tr("leaderboard.door.daily", comment: "Scores group — daily challenges") }
    static var leaderboardDoorDuel: String { tr("leaderboard.door.duel", comment: "Scores group — duel") }
    static var leaderboardModeArcade: String { tr("leaderboard.mode.arcade", comment: "Scores mode chip") }
    static var leaderboardMetricRecord: String { tr("leaderboard.metric.record", comment: "Best score metric") }
    static var leaderboardMetricTotal: String { tr("leaderboard.metric.total", comment: "Lifetime Arcade point sum") }
    static var leaderboardMetricPodium: String { tr("leaderboard.metric.podium", comment: "Daily career podium points") }
    static var leaderboardMetricElo: String { tr("leaderboard.metric.elo", comment: "Duel rating metric") }
    static var leaderboardZoneWorld: String { tr("leaderboard.zone.world", comment: "World leaderboard zone") }
    static var leaderboardZoneEurope: String { tr("leaderboard.zone.europe", comment: "Europe zone") }
    static var leaderboardZoneNorthAmerica: String { tr("leaderboard.zone.north_america", comment: "North America zone, includes Mexico, Central America and the Caribbean") }
    static var leaderboardZoneSouthAmerica: String { tr("leaderboard.zone.south_america", comment: "South America zone") }
    static var leaderboardZoneAfrica: String { tr("leaderboard.zone.africa", comment: "Africa zone") }
    static var leaderboardZoneAsia: String { tr("leaderboard.zone.asia", comment: "Asia zone, includes Turkey and Russia") }
    static var leaderboardZoneOceania: String { tr("leaderboard.zone.oceania", comment: "Oceania zone") }
    static var leaderboardPeriodAll: String { tr("leaderboard.period.all", comment: "All-time record period") }
    static var leaderboardPeriodWeek: String { tr("leaderboard.period.week", comment: "This week record period") }
    static var leaderboardPeriodToday: String { tr("leaderboard.period.today", comment: "Today record period") }
    static var leaderboardStorefrontCaption: String { tr("leaderboard.storefront_caption", comment: "Zone follows the App Store country, not GPS") }
    static var leaderboardZoneEmpty: String { tr("leaderboard.zone_empty", comment: "Regional board has no scores yet") }

    static func leaderboardCardRank(_ rank: Int) -> String {
        String(format: tr("leaderboard.card_rank", comment: "Rank on a Scores zone card; %lld = rank"), rank)
    }

    static func leaderboardZoneTitle(_ zone: BlomixScoreZone) -> String {
        switch zone {
        case .world: return leaderboardZoneWorld
        case .europe: return leaderboardZoneEurope
        case .northAmerica: return leaderboardZoneNorthAmerica
        case .southAmerica: return leaderboardZoneSouthAmerica
        case .africa: return leaderboardZoneAfrica
        case .asia: return leaderboardZoneAsia
        case .oceania: return leaderboardZoneOceania
        }
    }

    // MARK: - Réglages (UIKit)

    static var settingsTitle: String { tr("settings.title", comment: "Settings screen title") }
    static var settingsSoundSection: String         { tr("settings.section_sound",       comment: "Settings section heading") }
    static var settingsAppearanceSection: String     { tr("settings.section_appearance",  comment: "Settings section heading — chrome theme") }
    static var settingsAppearanceDark: String        { tr("settings.appearance.dark",     comment: "Dark chrome theme") }
    static var settingsAppearanceLight: String       { tr("settings.appearance.light",    comment: "Light chrome theme") }
    static var settingsVisualStyle: String           { tr("settings.visual_style",        comment: "Settings row — Classic or Ink block render") }
    static var settingsVisualStyleOld: String        { tr("settings.visual_style.old",    comment: "Classic render, the current look") }
    static var settingsVisualStyleNew: String        { tr("settings.visual_style.new",    comment: "Ink render") }
    static var settingsVisualStyleNeon: String      { tr("settings.visual_style.neon",  comment: "Neon Arcade render") }
    static var neonProgressFormat: String           { tr("neon.progress_format",        comment: "Locked Neon progress; %1$@ current, %2$@ goal") }
    static var neonLockedMessage: String            { tr("neon.locked_message",         comment: "How to unlock Neon Arcade") }
    static var neonUnlockedTitle: String            { tr("neon.unlocked_title",         comment: "Neon Arcade just unlocked") }
    static var neonUnlockedMessage: String          { tr("neon.unlocked_message",       comment: "Offer to turn Neon Arcade on") }
    static var neonActivate: String                 { tr("neon.activate",               comment: "Turn Neon Arcade on now") }
    static var neonNotNow: String                   { tr("neon.not_now",                comment: "Keep the current look") }
    static var neonAleaOfferTitle: String           { tr("neon.alea_offer_title",       comment: "Title of the offer to use Alea colors in Neon") }
    static func neonAleaOfferMessage(_ skinName: String) -> String {
        String(format: tr("neon.alea_offer_message", comment: "Alea is more contrasted in Neon; %@ is the skin that returns"), skinName)
    }
    static var neonAleaOfferAccept: String          { tr("neon.alea_offer_accept",      comment: "Switch the color skin to Alea while Neon is on") }
    static var neonAleaOfferKeep: String            { tr("neon.alea_offer_keep",        comment: "Keep the current color skin in Neon") }
    static var neonRecordWord: String               { tr("neon.record_word",            comment: "Neon personal-best title, letter by letter") }
    static var settingsFontSection: String           { tr("settings.section_font",        comment: "Settings section heading (legacy)") }
    static var settingsColorsSection: String         { tr("settings.section_colors",      comment: "Settings section heading") }
    static var settingsAdjustSounds: String          { tr("settings.adjust_sounds",       comment: "Settings button to open sound mix screen") }
    static var settingsSoundsSliderLabel: String     { tr("settings.sounds_slider_label", comment: "Label above the master SFX volume slider") }
    static var settingsMusicSliderLabel: String      { tr("settings.music_slider_label",  comment: "Label above the master music volume slider") }
    static var settingsSoundMixTitle: String { tr("settings.sound_mix_title", comment: "Sound mix screen title") }
    static var settingsFontPreview: String { tr("settings.font_preview", comment: "Font choice sample text") }
    static var settingsFontNameBitcount: String { tr("settings.font.bitcount", comment: "Font choice name") }
    static var settingsFontNameGoogleSans: String { tr("settings.font.google_sans", comment: "Font choice name") }
    static var settingsFontNameDynaPuff: String { tr("settings.font.dynapuff", comment: "Font choice name") }
    static var settingsFontNameAlfaSlabOne: String { tr("settings.font.alfa_slab_one", comment: "Font choice name") }
    static var settingsFontNameChangaOne: String   { tr("settings.font.changa_one",    comment: "Font choice name") }
    static func settingsSoundPercent(_ percent: Int) -> String {
        String(format: tr("settings.sound_percent_format", comment: "Sound relative volume percent; %lld = integer percent"), percent)
    }
    static func settingsSoundName(forSoundNamed soundName: String) -> String {
        switch soundName {
        case "Puzzle Game 2.mp3": return tr("settings.sound.music", comment: "Sound row label — background music")
        case "begin.wav": return tr("settings.sound.begin", comment: "Sound row label")
        case "place.wav": return tr("settings.sound.place", comment: "Sound row label")
        case "bomb.wav": return tr("settings.sound.bomb", comment: "Sound row label")
        case "connect_E.wav": return tr("settings.sound.connect_e", comment: "Sound row label")
        case "connect_F.wav": return tr("settings.sound.connect_f", comment: "Sound row label")
        case "connect_Gb.wav": return tr("settings.sound.connect_gb", comment: "Sound row label")
        case "chain_new.wav": return tr("settings.sound.chain_basic", comment: "Sound row label")
        case "chain_new-1.wav": return tr("settings.sound.chain_cascade_1", comment: "Sound row label")
        case "chain_new-2.wav": return tr("settings.sound.chain_cascade_2", comment: "Sound row label")
        case "line.mp3": return tr("settings.sound.line", comment: "Sound row label")
        case "end.wav": return tr("settings.sound.end", comment: "Sound row label")
        case "victory.mp3": return tr("settings.sound.victory", comment: "Sound row label")
        case "wrong.wav": return tr("settings.sound.wrong", comment: "Sound row label")
        case "empty_coll.wav": return tr("settings.sound.empty_column", comment: "Sound row label")
        case "5251__noisecollector__bloopa01.aiff": return tr("settings.sound.pending_line", comment: "Sound row label")
        case "prix.wav": return tr("settings.sound.priks_vanish", comment: "Sound row label")
        default: return soundName
        }
    }

    // MARK: - Tutoriel (overlay + règles)

    static var tutorialGotIt: String { tr("tutorial.got_it", comment: "Dismiss tutorial overlay") }
    static var tutorialDontShowAgain: String { tr("tutorial.dont_show_again", comment: "Next to switch on tutorial overlay") }
    static var tutorialHintScore: String { tr("tutorial.hint_score", comment: "Tutorial — score callout") }
    static var tutorialHintGrid: String { tr("tutorial.hint_grid", comment: "Tutorial — grid / chains") }
    static var tutorialHintBrix: String { tr("tutorial.hint_brix", comment: "Tutorial — special numbered brix block") }
    static var tutorialHintQueue: String { tr("tutorial.hint_queue", comment: "Tutorial — upcoming blocks + line every 10") }
    static var tutorialHintBomb: String { tr("tutorial.hint_bomb", comment: "Tutorial — bomb HUD") }
    static var rulesShowGuidesAtStart: String { tr("rules.show_guides_at_start", comment: "Rules screen — show tutorial toggle label") }

    static var tutorialPage1Title: String { tr("tutorial.page1_title", comment: "Tutorial page 1 heading") }
    static var tutorialPage1Body: String { tr("tutorial.page1_body", comment: "Tutorial page 1 main text") }
    static var tutorialPage1ChainCaption: String { tr("tutorial.page1_chain_caption", comment: "Tutorial page 1 chain visual caption") }
    static var tutorialPage2Title: String { tr("tutorial.page2_title", comment: "Tutorial page 2 heading") }
    static var tutorialPage2Body: String { tr("tutorial.page2_body", comment: "Tutorial page 2 main text") }
    static var tutorialPage3Title: String { tr("tutorial.page3_title", comment: "Tutorial page 3 heading") }
    static var tutorialPage3Body: String { tr("tutorial.page3_body", comment: "Tutorial page 3 main text") }

    // MARK: - Multijoueur PvP

    static var startPvPButton: String { tr("start.pvp", comment: "Start screen — Duel") }
    static var pvpLobbyTitle: String { tr("pvp.lobby_title", comment: "PvP lobby title") }
    static var pvpLobbyPlayFriend: String { tr("pvp.lobby_play_friend", comment: "PvP lobby — invite friend") }
    static var pvpLobbyInvitePlayers: String { tr("pvp.lobby_invite_players", comment: "PvP lobby — invite players") }
    static var pvpLobbyFindOpponent: String { tr("pvp.lobby_find_opponent", comment: "PvP lobby — automatch") }
    static var pvpLobbyFindOpponentPromptTitle: String { tr("pvp.lobby_find_opponent_prompt_title", comment: "PvP lobby — choose matchmaking mode") }
    static var pvpLobbyRandomOpponent: String { tr("pvp.lobby_random_opponent", comment: "PvP lobby — random opponent option") }
    static var pvpLobbyChooseFriendFromFind: String { tr("pvp.lobby_choose_friend_from_find", comment: "PvP lobby — pick a friend from find flow") }
    static var pvpLobbyPickFriendTitle: String { tr("pvp.lobby_pick_friend_title", comment: "PvP lobby — friend picker title") }
    static var pvpLobbyNoFriends: String { tr("pvp.lobby_no_friends", comment: "PvP lobby — empty friends list") }
    static var pvpLobbyStatusInvite: String { tr("pvp.lobby_status_invite", comment: "PvP lobby status — opening invite UI") }
    static var pvpLobbyStatusSearching: String { tr("pvp.lobby_status_searching", comment: "PvP lobby status — searching") }
    static var pvpLobbyStatusConnectingFriend: String { tr("pvp.lobby_status_connecting_friend", comment: "PvP lobby status — connecting to invited friend") }
    static var pvpLobbyPreparingBoards: String { tr("pvp.lobby_preparing_boards", comment: "PvP lobby status — preparing boards") }
    static var pvpLobbyMatchFailed: String { tr("pvp.lobby_match_failed", comment: "PvP lobby — no match") }
    static var pvpLobbyNoPlayersAvailable: String { tr("pvp.lobby_no_players_available", comment: "PvP lobby — nobody available") }
    static var pvpLobbyPreparationTimeout: String { tr("pvp.lobby_preparation_timeout", comment: "PvP lobby — boards preparation watchdog expired") }
    static var pvpAutoSearchActiveHint: String { tr("pvp.auto_search_active_hint", comment: "PvP lobby — auto search toggle is ON, hint text") }
    static var pvpModeQuickDesc: String { tr("pvp.mode_quick_desc", comment: "PvP lobby — quick match / random opponent button") }

    // MARK: - Partie rapide — Local / En ligne
    static var pvpQuickMatchTitle: String {
        tr("pvp.quick_match.title", comment: "Partie rapide — choose Local or Online")
    }
    static var pvpQuickMatchLocalTitle: String {
        tr("pvp.quick_match.local_title", comment: "Partie rapide — Local option title")
    }
    static var pvpQuickMatchLocalSubtitle: String {
        tr("pvp.quick_match.local_subtitle", comment: "Partie rapide — Local subtitle (Bluetooth / local Wi-Fi)")
    }
    static var pvpQuickMatchOnlineTitle: String {
        tr("pvp.quick_match.online_title", comment: "Partie rapide — Online option title")
    }
    static var pvpQuickMatchOnlineSubtitle: String {
        tr("pvp.quick_match.online_subtitle", comment: "Partie rapide — Online subtitle (Game Center)")
    }
    static var pvpLocalSearching: String {
        tr("pvp.local.searching", comment: "Local Multipeer — searching nearby")
    }
    static var pvpLocalConnecting: String {
        tr("pvp.local.connecting", comment: "Local Multipeer — connecting to peer")
    }
    static var pvpLocalTimeout: String {
        tr("pvp.local.timeout", comment: "Local Multipeer — no peer found")
    }
    static var pvpLocalConnectionFailed: String {
        tr("pvp.local.connection_failed", comment: "Local Multipeer — connection failed")
    }
    static var pvpLocalIdentityFailed: String {
        tr("pvp.local.identity_failed", comment: "Local Multipeer — identity exchange failed")
    }
    static var pvpLocalGCRequiredTitle: String {
        tr("pvp.local.gc_required_title", comment: "Local PvP — need prior Game Center sign-in")
    }
    static var pvpLocalGCRequiredMessage: String {
        tr("pvp.local.gc_required_message", comment: "Local PvP — explain one-time GC auth needed")
    }
    static var pvpLocalPickPeerTitle: String {
        tr("pvp.local.pick_peer_title", comment: "Local Multipeer — several peers nearby")
    }
    static var pvpLocalPickPeerMessage: String {
        tr("pvp.local.pick_peer_message", comment: "Local Multipeer — choose who to play")
    }

    static var pvpProtocolMismatchMessage: String {
        tr("pvp.protocol_mismatch.message", comment: "Shown when peer app protocol version mismatches")
    }
    static var pvpReconnectingMessage: String {
        tr("pvp.reconnecting.message", comment: "Brief overlay while waiting for peer reconnect mid-match")
    }
    static var pvpAvailableInviteAppOpenHint: String {
        tr("pvp.available_invite_app_open_hint", comment: "Mode A — invitation is in-app only, peer must have BLOMIX open")
    }
    static var pvpChallengeKeepAppOpen: String {
        tr("pvp.challenge_keep_app_open", comment: "Incoming challenge banner — stay in app, 60 s")
    }
    static func pvpLobbyActivePlayersHint(_ count: Int) -> String {
        String(format: tr("pvp.lobby_active_players_hint_format", comment: "PvP lobby — active player count hint"), count)
    }
    static var pvpUnknownOpponent: String { tr("pvp.unknown_opponent", comment: "Fallback opponent display name") }
    /// Overlay de lancement PvP affiché pendant le handshake et la fermeture du lobby.
    static var pvpMatchFoundLaunching: String { tr("pvp.match_found_launching", comment: "PvP connecting overlay — match found, launching") }

    /// Phrases affichées en rotation dans l'overlay de préparation PvP (attente du handshake).
    static var pvpWaitingPhrases: [String] {
        [
            tr("pvp.waiting_phrase_1", comment: "PvP prep overlay phrase 1"),
            tr("pvp.waiting_phrase_2", comment: "PvP prep overlay phrase 2"),
            tr("pvp.waiting_phrase_3", comment: "PvP prep overlay phrase 3"),
            tr("pvp.waiting_phrase_4", comment: "PvP prep overlay phrase 4"),
        ]
    }
    static var pvpRemoteFillLabelLine1: String { tr("pvp.remote_fill_label_line1", comment: "HUD fill indicator label — line 1") }
    static var pvpRemoteFillLabelLine2: String { tr("pvp.remote_fill_label_line2", comment: "HUD fill indicator label — line 2") }
    static func pvpLobbyOpponentFound(_ name: String) -> String {
        String(format: tr("pvp.lobby_opponent_found_format", comment: "PvP lobby — opponent found; %@ = display name"), name)
    }
    static var pvpLobbySearchHint: String { tr("pvp.lobby_search_hint", comment: "PvP search hint for Elo matchmaking") }
    static func pvpLobbyMatchmakingError(_ message: String) -> String {
        String(format: tr("pvp.lobby_matchmaking_error_format", comment: "PvP matchmaking error; %@ = message"), message)
    }

    static var pvpResultYouWon: String { tr("pvp.result_you_won", comment: "PvP result title win") }
    static var pvpResultYouLost: String { tr("pvp.result_you_lost", comment: "PvP result title lose") }
    static func pvpResultVictoryAgainst(_ name: String) -> String {
        String(format: tr("pvp.result_victory_against_format", comment: "PvP result title win; %@ = display name"), name)
    }
    static func pvpResultDefeatAgainst(_ name: String) -> String {
        String(format: tr("pvp.result_defeat_against_format", comment: "PvP result title loss; %@ = display name"), name)
    }
    static var pvpResultWinSubtitle: String { tr("pvp.result_win_subtitle", comment: "PvP result subtitle win") }
    static var pvpResultLoseSubtitle: String { tr("pvp.result_lose_subtitle", comment: "PvP result subtitle lose") }
    static var pvpResultEloLoading: String { tr("pvp.result_elo_loading", comment: "PvP result — Elo update in progress") }
    static var pvpResultEloUnavailable: String { tr("pvp.result_elo_unavailable", comment: "PvP result — Elo unavailable") }
    static func pvpResultEloCurrent(_ value: Int) -> String {
        String(format: tr("pvp.result_elo_current_format", comment: "PvP result — current Elo; %lld = value"), value)
    }
    static func pvpResultEloDelta(_ delta: Int) -> String {
        String(format: tr("pvp.result_elo_delta_format", comment: "PvP result — Elo delta; %+lld = value"), delta)
    }
    static func pvpResultEloNew(_ value: Int) -> String {
        String(format: tr("pvp.result_elo_new_format", comment: "PvP result — new Elo; %lld = value"), value)
    }
    // MARK: - Mode choice + Récents
    static var pvpModeChoiceHint: String { tr("pvp.mode_choice_hint", comment: "PvP mode selection subtitle") }
    static var pvpModeAutoDesc: String { tr("pvp.mode_auto_desc", comment: "PvP mode — random matchmaking button") }
    static var pvpModeRecentDesc: String { tr("pvp.mode_recent_desc", comment: "PvP mode — recent opponent button") }
    static var pvpRecentTitle: String { tr("pvp.recent_title", comment: "Recent opponents screen title") }
    static var pvpRecentNoPlayers: String { tr("pvp.recent_no_players", comment: "Recent opponents — empty state") }
    static var pvpRecentChallenge: String { tr("pvp.recent_challenge", comment: "Recent opponents — challenge button") }
    static var pvpRecentEloLoading: String { tr("pvp.recent_elo_loading", comment: "Recent opponents — Elo loading") }
    static var pvpRecentEloUnavailable: String { tr("pvp.recent_elo_unavailable", comment: "Recent opponents — Elo unavailable") }
    static func pvpRecentInviteSent(_ name: String) -> String {
        String(format: tr("pvp.recent_invite_sent_format", comment: "Recent opponents — invite sent; %@ = name"), name)
    }
    static var pvpRecentInviteHint: String { tr("pvp.recent_invite_hint", comment: "Recent opponents — waiting for response") }
    static var pvpRecentInviteFailed: String { tr("pvp.recent_invite_failed", comment: "Recent opponents — invite failed") }
    static func pvpInviteChallenge(_ name: String) -> String {
        String(format: tr("pvp.invite_challenge_format", comment: "In-app invite banner — challenger; %@ = name"), name)
    }
    static var pvpInviteAccept: String { tr("pvp.invite_accept", comment: "In-app invite banner — accept") }
    static var pvpInviteDecline: String { tr("pvp.invite_decline", comment: "In-app invite banner — decline") }

    static var pvpResultBackHome: String { tr("pvp.result_back_home", comment: "PvP result — back to home") }
    static var pvpResultRematchAsk: String { tr("pvp.result_rematch_ask", comment: "PvP result — rematch button initial state") }
    static var pvpResultRematchWaiting: String { tr("pvp.result_rematch_waiting", comment: "PvP result — waiting for opponent to confirm rematch") }
    static var pvpResultRematchOpponentReady: String { tr("pvp.result_rematch_opponent_ready", comment: "PvP result — opponent wants rematch, tap to confirm") }
    static var pvpResultRematchLaunching: String { tr("pvp.result_rematch_launching", comment: "PvP result — both confirmed, rematch launching") }
    static func pvpHudMatchAgainst(_ name: String) -> String {
        String(format: tr("pvp.hud_match_against_format", comment: "PvP HUD above timer; %@ = display name"), name)
    }

    /// HUD série revanches : préfixe local, wins local, wins remote, préfixe remote.
    static func pvpHudSeriesScore(localPrefix: String, localWins: Int, remoteWins: Int, remotePrefix: String) -> String {
        String(
            format: tr(
                "pvp.hud_series_score_format",
                comment: "PvP HUD series; %@ local prefix, %lld local wins, %lld remote wins, %@ remote prefix"
            ),
            localPrefix, localWins, remoteWins, remotePrefix
        )
    }

    static var pvpSeriesEndTitle: String {
        tr("pvp.series_end_title", comment: "PvP series end overlay title")
    }
    static var pvpSeriesEndYouLead: String {
        tr("pvp.series_end_you_lead", comment: "PvP series end — local ahead")
    }
    static var pvpSeriesEndYouTrail: String {
        tr("pvp.series_end_you_trail", comment: "PvP series end — local behind")
    }
    static var pvpSeriesEndTied: String {
        tr("pvp.series_end_tied", comment: "PvP series end — draw")
    }
    static func pvpSeriesEndGames(_ count: Int) -> String {
        String(format: tr("pvp.series_end_games_format", comment: "PvP series end — games played; %lld = count"), count)
    }
    static var pvpSeriesEndOK: String {
        tr("pvp.series_end_ok", comment: "PvP series end — dismiss button")
    }
    static var pvpSeriesEndSeriesCaption: String {
        tr("pvp.series_end_series_caption", comment: "PvP series end — label above session score")
    }
    static var pvpSeriesEndTotalCaption: String {
        tr("pvp.series_end_total_caption", comment: "PvP series end — label for all-time H2H (below OK)")
    }

    // MARK: - Start screen tip
    static var startScreenTipHeader: String { tr("start_screen.tip_header", comment: "Start screen — small header above the daily tip") }

    // MARK: - Apparence (Sombre / Clair)
    static var appearanceToggleAccessibility: String {
        tr("appearance.toggle_a11y", comment: "VoiceOver — appearance toggle on home screen")
    }
    static var appearanceDark: String { tr("appearance.dark", comment: "Dark appearance mode label") }
    static var appearanceLight: String { tr("appearance.light", comment: "Light appearance mode label") }

    // MARK: - Partage (accueil + game over)
    static var shareButton: String { tr("share.button", comment: "Share button label on home and game over") }
    static var shareAccessibility: String { tr("share.a11y", comment: "VoiceOver — share BLOMIX") }
    static var shareCardRecordBadge: String {
        tr("share.card.record_badge", comment: "Badge on game-over share card when personal best")
    }
    static func shareHomeScore(_ score: String) -> String {
        String(format: tr("share.home.score_format", comment: "Home share with Solo best; %@ = formatted score"), score)
    }
    static func shareHomeScoreZen(_ score: String) -> String {
        String(format: tr("share.home.score_zen_format", comment: "Home share with Zen best; %@ = formatted score"), score)
    }
    static var shareHomeNoScore: String {
        tr("share.home.noscore", comment: "Home share when player has no stored best score yet")
    }
    static func shareGameOverScore(_ score: String) -> String {
        String(format: tr("share.gameover.score_format", comment: "Game over share; %@ = run score"), score)
    }
    static func shareGameOverScoreZen(_ score: String) -> String {
        String(format: tr("share.gameover.score_zen_format", comment: "Game over Zen share; %@ = run score"), score)
    }
    static func shareGameOverScoreFive(_ score: String) -> String {
        String(format: tr("share.gameover.score_five_format", comment: "Game over Five share; %@ = run score"), score)
    }
    static func shareGameOverRecord(_ score: String) -> String {
        String(format: tr("share.gameover.record_format", comment: "Game over new personal best share; %@ = score"), score)
    }
    static func shareGameOverRecordZen(_ score: String) -> String {
        String(format: tr("share.gameover.record_zen_format", comment: "Game over new Zen PB share; %@ = score"), score)
    }
    static func shareGameOverRecordFive(_ score: String) -> String {
        String(format: tr("share.gameover.record_five_format", comment: "Game over new Five PB share; %@ = score"), score)
    }

    static var rankDiscSolo: String { tr("rank_disc.solo", comment: "Start screen rank disc — Arcade leaderboard") }
    static var rankDiscAvg: String { tr("rank_disc.avg", comment: "Start screen rank disc — average score") }
    static var rankDiscZen: String { tr("rank_disc.zen", comment: "Start screen rank disc — zen mode") }
    static var rankDiscDuel: String { tr("rank_disc.duel", comment: "Start screen rank disc — Duel / Elo") }
    static var rankDiscDaily: String { tr("rank_disc.daily", comment: "Start screen rank disc — daily career points") }
    static var rankDiscFive: String { tr("rank_disc.five", comment: "Start screen rank disc — Five mode") }
    static var rankDiscSuper: String { tr("rank_disc.super", comment: "Start screen rank disc — Super best score") }
    static var rankDiscFiveDaily: String { tr("rank_disc.five_daily", comment: "Start screen rank disc — Five daily career") }
    static var rankDiscSuperDaily: String { tr("rank_disc.super_daily", comment: "Start screen rank disc — Super daily career") }

    // MARK: - Défi du jour

    static var dailyHubTitle: String { tr("daily.hub_title", comment: "Daily challenge hub title (legacy / Arcade)") }
    static var dailyHubTitleArcade: String { tr("daily.hub_title_arcade", comment: "Arcade daily hub title") }
    static var dailyHubTitleFive: String { tr("daily.hub_title_five", comment: "Five daily hub title") }
    static func dailyHubTitle(for kind: BlomixDailyKind) -> String {
        switch kind {
        case .arcade: return dailyHubTitleArcade
        case .five: return dailyHubTitleFive
        case .superDaily: return dailySuperTitle
        }
    }
    static var dailySuperTitle: String { tr("daily.super.title", comment: "Super daily hub and in-game title") }
    static var dailySuperChip: String { tr("daily.super.chip", comment: "Super daily home chip") }
    static var dailySuperLocked: String { tr("daily.super.locked", comment: "Why the Super chip stays locked") }
    static func dailySuperProgress(_ days: Int) -> String {
        String(format: tr("daily.super.progress", comment: "Unlock streak; %d = days out of 7"), Int32(days))
    }
    static var dailySuperUnlocked: String { tr("daily.super.unlocked", comment: "Alert when Super unlocks") }
    static var dailySuperRule: String { tr("daily.super.rule", comment: "Super daily rules, one sentence") }
    static var dailyCTAPlay: String { tr("daily.cta_play", comment: "Hub CTA — start today's run") }
    static var dailyCTAContinue: String { tr("daily.cta_continue", comment: "Hub CTA — resume today's run") }
    static func dailyCTAContinueScore(_ score: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = .current
        let safe = max(0, score)
        let text = formatter.string(from: NSNumber(value: safe)) ?? "\(safe)"
        return String(
            format: tr("daily.cta_continue_score", comment: "Hub CTA resume; %@ = saved score, grouped"),
            text
        )
    }
    static var dailyHubInProgress: String {
        tr("daily.hub.in_progress", comment: "Gray daily-hub row: label beside the saved score")
    }
    static var dailyCTATomorrow: String { tr("daily.cta_tomorrow", comment: "Hub CTA after finishing — greyed") }
    static var dailyHubEmpty: String { tr("daily.hub_empty", comment: "No CloudKit scores yet today") }
    static var dailyHubError: String { tr("daily.hub_error", comment: "CloudKit ranking unavailable") }
    static func dailyGameOverRank(_ rank: Int) -> String {
        String(format: tr("daily.game_over_rank_format", comment: "Live rank on daily GO; %lld = rank"), rank)
    }
    static var dailyGameOverRankFirst: String {
        tr("daily.game_over_rank_first", comment: "Daily GO when player is currently 1st")
    }
    static var dailyGameOverRankUnavailable: String {
        tr("daily.game_over_rank_unavailable", comment: "Daily GO when CloudKit rank failed")
    }
    static func dailyCareerPoints(_ points: Int) -> String {
        String(format: tr("daily.career_points_format", comment: "GC tab secondary; %lld = career podium points"), points)
    }
    static func dailyHubYesterdayPodium(_ names: String) -> String {
        String(format: tr("daily.hub_yesterday_podium_format", comment: "Hub box above CTA; %@ = yesterday's top 3 names"), names)
    }
    static var dailyHubYesterdayOpen: String {
        tr("daily.hub_yesterday_open", comment: "Hub box during the 2h grace after UTC midnight")
    }
    static func dailyDeadline(_ stamp: String) -> String {
        String(format: tr("daily.deadline_format", comment: "Hub line; %@ = local date+time of ranking close"), stamp)
    }
    static func dailyDeadlineShort(_ stamp: String) -> String {
        String(format: tr("daily.deadline_short_format", comment: "Home chip caption when a daily run is in progress; %@ = local date+time"), stamp)
    }
    static func dailyDeadlineCompleteBy(_ time: String) -> String {
        String(format: tr("daily.deadline_complete_by_format", comment: "Hub under BLOMIX reference; %@ = local hh:mm of ranking close"), time)
    }
    static var dailyGhostTitle: String {
        tr("daily.ghost_title", comment: "Hub line under the date — BLOMIX reference score")
    }
    static var dailyGhostComputing: String {
        tr("daily.ghost_computing", comment: "Hub wait while the daily ghost run is computing")
    }
    static func dailyGhostAccessibility(_ score: Int) -> String {
        String(format: tr("daily.ghost_a11y_format", comment: "VoiceOver; %lld = reference score"), score)
    }
    static var dailyGhostAccessibilityComputing: String {
        tr("daily.ghost_a11y_computing", comment: "VoiceOver while the reference is computing")
    }

    // MARK: - Tutoriel interactif
    static var menuTutorial: String { tr("menu.tutorial", comment: "Tutorial button on home screen and overflow menu") }
    static var tutorialSkip: String { tr("tutorial.skip", comment: "Skip tutorial button (always visible)") }

    // Overlays contextuels
    static var tutorialIntroText: String      { tr("tutorial.intro_text",         comment: "Tuto step 1 — main text") }
    static var tutorialChainPrompt: String    { tr("tutorial.chain_prompt",        comment: "Tuto step 2 — main text") }
    static var tutorialChainHint: String      { tr("tutorial.chain_hint",          comment: "Tuto step 2 — hint text") }
    static var tutorialQueueHint: String     { tr("tutorial.queue_hint",          comment: "Tuto — callout on the upcoming blox queue") }
    static var tutorialChainSuccess: String   { tr("tutorial.chain_success",       comment: "Tuto step 2b — celebration") }
    static var tutorialBrixPrompt: String     { tr("tutorial.brix_prompt",         comment: "Tuto step 3 — main text") }
    static var tutorialBrixHint: String       { tr("tutorial.brix_hint",           comment: "Tuto step 3 — hint text") }
    static var tutorialBrixSuccess: String    { tr("tutorial.brix_success",        comment: "Tuto step 3b — celebration") }
    static var tutorialBombPrompt: String     { tr("tutorial.bomb_prompt",         comment: "Tuto step 4 — main text") }
    static var tutorialBombHint: String       { tr("tutorial.bomb_hint",           comment: "Tuto step 4 — hint text") }
    static var tutorialBombSuccess: String    { tr("tutorial.bomb_success",        comment: "Tuto step 4b — final celebration") }
    static var tutorialMagixIntro: String     { tr("tutorial.magix_intro",         comment: "Tuto step 5 — Magix will be explained when they arrive") }
    static var tutorialMagixExample: String   { tr("tutorial.magix_example",       comment: "Tuto step 5 — one concrete Magix, COLORX") }
    // NOTE: popup labels for Magix are defined in MagixRules.label(for:) directly in GameScene.
    static var tutorialLineArrival: String    { tr("tutorial.line_arrival",        comment: "Tuto informational — first bottom line push") }
    static var tutorialFinish: String        { tr("tutorial.finish",             comment: "Tuto end button — start the first real game") }
    static var guidedFirstSubtitle: String   { tr("guided.first_subtitle",       comment: "First Arcade after the tuto — no per-move timer") }
    static var guidedHintLine: String        { tr("guided.hint.line",            comment: "Coach — first incoming line has landed") }
    static var guidedHintCascade: String     { tr("guided.hint.cascade",         comment: "Coach — first cascade") }
    static var guidedHintBrix: String        { tr("guided.hint.brix",            comment: "Coach — first Brix that reaches 0") }
    static var magixIntroChromax: String    { tr("magix.intro.chromax",         comment: "First time CHROMAX is in the queue") }
    static var magixIntroBrixed: String     { tr("magix.intro.brixed",          comment: "First time BRIXED is in the queue") }
    static var magixIntroCrosx: String      { tr("magix.intro.crosx",           comment: "First time CROSSX is in the queue") }
    static var magixIntroSlashx: String     { tr("magix.intro.slashx",          comment: "First time SLASHX is in the queue") }
    static var magixIntroScrumblx: String   { tr("magix.intro.scrumblx",        comment: "First time SCRUMBLX is in the queue") }
    static var magixIntroColorx: String     { tr("magix.intro.colorx",          comment: "First time COLORX is in the queue") }
    static var magixIntroCleanx: String     { tr("magix.intro.cleanx",          comment: "First time SAINTX is in the queue") }
    static var magixIntroTwistx: String     { tr("magix.intro.twistx",          comment: "First time TWISTX is in the queue") }
    static var magixIntroBombx: String      { tr("magix.intro.bombx",           comment: "First time BOMBX is in the queue") }

    // MARK: - Music track picker
    static var musicPickerLabel: String { tr("settings.music_picker_label", comment: "Sound settings — music track picker label") }
    static var musicTrackPuzzleGame2: String { tr("settings.music_track_puzzle_game2", comment: "Music track name — Puzzle Game 2") }
    static var musicTrackCalm: String { tr("settings.music_track_calm", comment: "Music track name — Calm") }

    // MARK: - Leaderboard — invite
    /// Affiché quand GC refuse l'invitation car les joueurs n'ont pas récemment joué ensemble (code 5121).
    static var pvpLeaderboardInviteNotRecentPlayer: String {
        tr("pvp.leaderboard_invite_not_recent_player",
           comment: "Leaderboard challenge — GC error 5121: can only invite recent opponents")
    }

    // MARK: - App update banner
    static func updateBannerAvailable(_ version: String) -> String {
        String(format: tr("update.banner_available", comment: "Update banner caption under the button; %@ = App Store version"), version)
    }

    static var updateBannerAction: String {
        tr("update.banner_action", comment: "Update banner button — opens the App Store")
    }

    // MARK: - Transition overlays
    static var transitionLevelPrefix: String { tr("transition.level_prefix", comment: "Stage transition overlay — Level / Niveau") }
    static func stageOverlayStats(seconds: Int, multiplier: Int) -> String {
        String(format: tr("stage.overlay.stats_format", comment: "%llds · ×%lld — seconds per move and score multiplier"), seconds, multiplier)
    }
    static func stageOverlayMultiplier(_ multiplier: Int) -> String {
        String(format: tr("stage.overlay.multiplier_format", comment: "×%lld — score multiplier only, no per-move seconds"), multiplier)
    }
    static var zenOverlayLevelPrefix: String { tr("zen.overlay.level_prefix", comment: "Zen intro overlay small header") }
    static var zenOverlayStageText: String { tr("zen.overlay.stage_text", comment: "Zen intro overlay large text") }
    static var zenOverlayLine1: String { tr("zen.overlay.line1", comment: "Zen intro overlay tagline") }
    static var fiveOverlayLevelPrefix: String { tr("five.overlay.level_prefix", comment: "Five intro overlay small header") }
    static var fiveOverlayStageText: String { tr("five.overlay.stage_text", comment: "Five intro overlay large text") }
    static var fiveOverlayLine1: String { tr("five.overlay.line1", comment: "Five intro overlay tagline") }
    static var transitionTutorialTitle:    String { tr("transition.tutorial.title",    comment: "Tutorial intro transition line 1") }
    static var transitionTutorialSubtitle: String { tr("transition.tutorial.subtitle", comment: "Tutorial intro transition line 2") }
    static var transitionTutorialEndTitle:    String { tr("transition.tutorial_end.title",    comment: "Tutorial end transition line 1") }
    static var transitionTutorialEndSubtitle: String { tr("transition.tutorial_end.subtitle", comment: "Tutorial end transition line 2") }

    // MARK: - PvP invite error
    static var pvpInviteErrorTitle: String {
        tr("pvp.invite_error.title", comment: "Alert title when match(for:invite) fails")
    }
    static func pvpInviteErrorMessage(_ senderName: String) -> String {
        String(format: tr("pvp.invite_error.message", comment: "Alert message when invite match creation fails; %@ = player name"), senderName)
    }

    // MARK: - PvP disconnect dialog
    static var pvpDisconnectTitle: String {
        tr("pvp.disconnect.title", comment: "Overlay title when opponent disconnects during a match")
    }
    static var pvpDisconnectMessage: String {
        tr("pvp.disconnect.message", comment: "Overlay message when opponent disconnects — player wins")
    }
    static var pvpDisconnectNeutralMessage: String {
        tr("pvp.disconnect.neutral_message", comment: "Overlay when opponent leaves from result screen")
    }
    static var pvpConnectionFailedTitle: String {
        tr("pvp.connection_failed.title", comment: "Overlay title when PvP connection/handshake fails")
    }
    static var pvpConnectionFailedMessage: String {
        tr("pvp.connection_failed.message", comment: "Overlay message when PvP connection/handshake fails")
    }

    // MARK: - Joueurs disponibles (CloudKit)

    static var pvpModeAvailableDesc: String  { tr("pvp.mode_available_desc",  comment: "PvP lobby — available players button") }
    static var pvpAvailableToggleLabel: String { tr("pvp.available_toggle_label", comment: "PvP lobby — be-challenged toggle button") }
    static var pvpAvailableTitle: String     { tr("pvp.available_title",       comment: "Available players screen title") }
    static var pvpAvailableEmpty: String     { tr("pvp.available_empty",       comment: "Available players screen — empty state") }
    static var pvpAvailableEmptyHint: String { tr("pvp.available_empty_hint",  comment: "Available players — empty state hint") }
    static var pvpAvailableYouAreVisible: String    { tr("pvp.available_you_visible",     comment: "Available players — local player is visible badge") }
    static var pvpAvailableYouAreNotVisible: String { tr("pvp.available_you_not_visible", comment: "Available players — local player not visible badge") }
    static var pvpPlayerInMatch: String             { tr("pvp.player_in_match",           comment: "Available players — player currently in a PvP match") }
    static var pvpBotsSectionTitle: String          { tr("pvp.bots.section_title",        comment: "Duel list — Bots section header") }
    static var pvpBotsBadge: String                 { tr("pvp.bots.badge",                comment: "Badge on a bot row (Elo / Duel list) — robot emoji") }
    static var pvpBotsPlay: String                  { tr("pvp.bots.play",                 comment: "Duel vs bot — launch match button") }
    static func pvpBotsThinkSeconds(_ seconds: Int) -> String {
        String(format: tr("pvp.bots.think_seconds_format", comment: "Bot think time; %d = seconds"), seconds)
    }
    static func pvpBotsThinkAlwaysRandom(seconds: Int) -> String {
        String(
            format: tr("pvp.bots.think_always_random_format", comment: "Bot think; every move random; %d = seconds"),
            seconds
        )
    }
    static func pvpBotsThinkAlwaysWorst(seconds: Int) -> String {
        String(
            format: tr("pvp.bots.think_always_worst_format", comment: "Bot think; every move worst; %d = seconds"),
            seconds
        )
    }
    static func pvpBotsThinkFractionWorst(seconds: Int, hits: Int, outOf: Int) -> String {
        String(
            format: tr("pvp.bots.think_fraction_worst_format", comment: "Bot think; k/n worst; %1$d seconds, %2$d hits, %3$d out of"),
            seconds,
            hits,
            outOf
        )
    }
    static func pvpAvailableError(_ message: String) -> String {
        String(format: tr("pvp.available_error_format", comment: "Available players — load error; %@ = message"), message)
    }
    static func pvpCloudBusyRetry(_ seconds: Int) -> String {
        String(format: tr("pvp.cloud_busy_retry_format", comment: "CloudKit throttled; %d = seconds to wait"), seconds)
    }
    static var pvpGcNotConnected: String { tr("pvp.gc_not_connected", comment: "PvP lobby — Game Center not signed in") }
    static func pvpGcConnected(_ displayName: String) -> String {
        String(format: tr("pvp.gc_connected_format", comment: "PvP lobby — GC OK; %@ = display name"), displayName)
    }
    static var pvpAvailabilitySending: String { tr("pvp.availability_sending", comment: "PvP lobby — publishing availability to CloudKit") }
    static func pvpAvailabilityCloudKitError(_ message: String) -> String {
        String(format: tr("pvp.availability_cloudkit_error_format", comment: "CloudKit publish error; %@ = message"), message)
    }

    // MARK: - Guide règles (modal 6.4)

    static var guideTitle: String { tr("guide.title", comment: "Rules / Magix guide screen title") }
    static var guideReplayTutorial: String { tr("guide.replay_tutorial", comment: "Guide footer — replay interactive tutorial") }
    static var guideMagixIntro: String {
        tr("guide.section.magix.intro", comment: "Guide — Magix never in Duel or incoming lines")
    }
    static var guideSections: [BlomixCreditsSection] {
        [
            BlomixCreditsSection(
                title: tr("guide.section.blox.title", comment: "Guide section title"),
                lines: bodyLines(tr("guide.section.blox.body", comment: "Guide section body"))
            ),
            BlomixCreditsSection(
                title: tr("guide.section.brix.title", comment: "Guide section title"),
                lines: bodyLines(tr("guide.section.brix.body", comment: "Guide section body"))
            ),
            BlomixCreditsSection(
                title: tr("guide.section.line.title", comment: "Guide section title"),
                lines: bodyLines(tr("guide.section.line.body", comment: "Guide section body"))
            ),
            BlomixCreditsSection(
                title: tr("guide.section.bombs.title", comment: "Guide section title"),
                lines: bodyLines(tr("guide.section.bombs.body", comment: "Guide section body"))
            ),
            BlomixCreditsSection(
                title: tr("guide.section.magix.title", comment: "Guide section title"),
                lines: bodyLines(tr("guide.section.magix.body", comment: "Guide section body"))
            ),
            BlomixCreditsSection(
                title: tr("guide.section.score.title", comment: "Guide section title"),
                lines: bodyLines(tr("guide.section.score.body", comment: "Guide section body"))
            ),
            BlomixCreditsSection(
                title: tr("guide.section.duel.title", comment: "Guide section title"),
                lines: bodyLines(tr("guide.section.duel.body", comment: "Guide section body"))
            ),
            BlomixCreditsSection(
                title: tr("guide.section.five.title", comment: "Guide section title — Five mode"),
                lines: bodyLines(tr("guide.section.five.body", comment: "Guide section body — Five mode"))
            ),
        ]
    }

    // MARK: - What's new (accueil, après splash)

    static var whatsNewTitle: String { tr("whatsnew.title", comment: "Version changes dialog title on home") }
    static var whatsNewTwistx: String { tr("whatsnew.twistx", comment: "TWISTX new glyph §") }
    static var whatsNewSlashx: String { tr("whatsnew.slashx", comment: "SLASHX introduction") }
    static var whatsNewChrome: String { tr("whatsnew.chrome", comment: "6.7 — buttons in colored wells") }
    static var whatsNewMagixRound: String { tr("whatsnew.magix_round", comment: "6.7 — Magix are round") }
    static var whatsNewHome: String { tr("whatsnew.home", comment: "6.8 — home punch + centered title") }
    static var whatsNewSaintx: String { tr("whatsnew.saintx", comment: "6.8 — SAINTX counts up as Brix") }
    static var whatsNewLayout: String { tr("whatsnew.layout", comment: "6.10 — home icons top, title center") }
    static var whatsNewCutoutTitles: String { tr("whatsnew.cutout_titles", comment: "6.10 — Settings/Guide/Credits cutout titles") }
    static var whatsNewEmptyGrid: String { tr("whatsnew.empty_grid", comment: "7.0 — empty-board 500 × Arcade stage") }
    static var whatsNewAlea: String { tr("whatsnew.alea", comment: "7.0 — vivid random palette, readable Brix digit") }
    static var whatsNewPunch: String { tr("whatsnew.punch", comment: "7.0 — BLOMIX punch sparkles on home") }
    static var whatsNewDaily: String { tr("whatsnew.daily", comment: "7.1 — Daily Challenge: same Arcade game for everyone") }
    static var whatsNewDuelPresence: String { tr("whatsnew.duel_presence", comment: "7.1 — green person badge on Duel when peers are listed") }
    /// Campagne 8.9, plus affichées. Réécrire avec `BlomixWhatsNew.campaignID`.
    static var whatsNewSalonPhase: String { tr("whatsnew.salon_phase", comment: "8.9 — each trophy has its own skin gradient") }
    static var whatsNewSalonDot: String { tr("whatsnew.salon_dot", comment: "8.9 — home trophy dot turns off once every new card is opened") }
    /// Campagne 9.1.
    static var whatsNewDuelPips: String { tr("whatsnew.duel_pips", comment: "9.1 — green Duel dots for lines you sent") }
    static var whatsNewInkWorstMove: String { tr("whatsnew.ink_worst_move", comment: "9.1 — Ink worst-move screen matches the paper") }
    static var whatsNewSuperChallenge: String { tr("whatsnew.super_challenge", comment: "9.3 — Super daily challenge, a Zen with no starting bomb") }
    static var whatsNewSuperBest: String { tr("whatsnew.super_best", comment: "9.3 — home disc and Scores tab for the best Super score") }
    /// Campagne 9.4. Écart depuis la 9.3 seulement.
    static var whatsNewHomeScores: String { tr("whatsnew.home_scores", comment: "9.4 — rank discs leave home, a Scores bubble opens the leaderboards") }
    static var whatsNewTagline: String { tr("whatsnew.tagline", comment: "9.4 — the line under the logo") }
    static var whatsNewInkBrixDigit: String { tr("whatsnew.ink_brix_digit", comment: "9.4 — Ink Brix digit erases, then the new one is brushed") }
    /// Campagne 9.5. Écart depuis la 9.4 seulement.
    static var whatsNewHomeHouse: String { tr("whatsnew.home_house", comment: "9.5 — in-game house saves and returns home; Duel still confirms") }
    static var whatsNewDailyResume: String { tr("whatsnew.daily_resume", comment: "9.5 — paused daily shows the saved score and a gray row") }
    static var whatsNewScoresDoors: String { tr("whatsnew.scores_doors", comment: "9.6 — Scores grouped into Normal, Challenge, and Duel; Arcade point total") }
    static var whatsNewScoresPlaces: String { tr("whatsnew.scores_places", comment: "9.6 — world, six continents, Today and Week lists") }
    static var whatsNewScoresFocus: String { tr("whatsnew.scores_focus", comment: "9.6 — the list opens on the player score") }
    static var whatsNewDailyLive: String { tr("whatsnew.daily_live", comment: "9.7 — other players’ saved Challenge games appear gray, labeled in progress") }
    /// Campagne 9.8. Écart depuis la 9.7 seulement. Reste dans les lproj, plus affichée.
    static var whatsNewScoresCards: String { tr("whatsnew.scores_cards", comment: "9.8 — Scores places are large cards, World first, rank on the card") }
    /// Campagne 9.9, plus affichée. Écart depuis la 9.8 seulement.
    static var whatsNewLiveOnce: String { tr("whatsnew.live_once", comment: "9.9 — an in-progress Challenge score no longer appears twice, once as an unknown player") }
    /// Campagne 10.0. Écart depuis la 9.9 seulement.
    static var whatsNewNeonLook: String { tr("whatsnew.neon_look", comment: "10.0 — Neon Arcade, tinted glass tubes, unlocked at one million points") }
    static var whatsNewNeonVoice: String { tr("whatsnew.neon_voice", comment: "10.0 — Neon lightning and sounds, a waiting Magix grows louder") }
    static var whatsNewNeonRest: String { tr("whatsnew.neon_rest", comment: "10.0 — Classic, Ink, and Dark stay the same") }
    /// Campagne 10.1. Écart depuis la 10.0 seulement.
    static var whatsNewSalonSuper: String { tr("whatsnew.salon_super", comment: "10.1 — Super trophy category, Score and Energy; Damnation on the wild wall") }
    static var whatsNewScoresSuper: String { tr("whatsnew.scores_super", comment: "10.1 — Normal Scores gains a Super tab beside Arcade, Five, and Zen") }
    static var whatsNewNeonAlea: String { tr("whatsnew.neon_alea", comment: "10.1 — Neon offers Alea colors and restores the previous skin on leave") }
    static var whatsNewUpdateBanner: String { tr("whatsnew.update_banner", comment: "10.1 — the update banner matches the game buttons") }
    /// Campagne 10.2.
    static var whatsNewMissions: String { tr("whatsnew.missions", comment: "10.2 — daily missions between the name and the title") }
    static var whatsNewMissionBomb: String { tr("whatsnew.mission_bomb", comment: "10.2 — a finished mission adds a BOMBX; one B opens the next new game") }
    static var whatsNewNeonDialog: String { tr("whatsnew.neon_dialog", comment: "10.2 — Neon dialogs match the game style") }
    /// Campagne 10.3.
    static var whatsNewMissionSet: String { tr("whatsnew.mission_set", comment: "10.3 — the three daily missions together give one bomb") }
    /// Campagne 9.0, plus affichées.
    static var whatsNewInk: String { tr("whatsnew.ink", comment: "9.0 — Ink look, watercolor on paper, beside Dark and Light") }
    static var whatsNewHomeDoors: String { tr("whatsnew.home_doors", comment: "9.0 — home has Play, Challenges, and Duel, mode chosen underneath") }
    static var whatsNewMagixCard: String { tr("whatsnew.magix_card", comment: "9.0 — first time a Magix arrives, a bubble explains it") }
    static var whatsNewFirstGame: String { tr("whatsnew.first_game", comment: "9.0 — after the tutorial, the first game has no timer") }
    static var whatsNewAchievements: String { tr("whatsnew.achievements", comment: "9.0 — Game Center achievements count what the Trophy Lounge already recorded") }
    /// Campagne 8.9b, plus affichées.
    static var whatsNewTrophyCompleted: String { tr("whatsnew.trophy_completed", comment: "8.9b — a completed trophy grants a BOMBX on the next solo game") }
    static var whatsNewMovesMatter: String { tr("whatsnew.moves_matter", comment: "8.9b — long launch spins the block, neighbors react on landing") }
    static var whatsNewGridAir: String { tr("whatsnew.grid_air", comment: "8.9b — small grains rise through holes in the grid") }
    static var whatsNewSalonGradient: String { tr("whatsnew.salon_gradient", comment: "8.9b — each trophy has its own gradient") }
    static var whatsNewDontShow: String { tr("whatsnew.dont_show", comment: "Don't show this version dialog again") }

    // MARK: - Salon des trophées

    static var trophySalonTitle: String { tr("trophy.salon.title", comment: "Trophy lounge screen title") }
    static var trophySalonAchievements: String { tr("trophy.salon.achievements", comment: "Opens the Game Center achievements screen") }
    static func trophySalonBanner(lit: Int, total: Int, i: Int, ii: Int, iii: Int) -> String {
        String(
            format: tr("trophy.salon.banner_format", comment: "Lit count and ranks I/II/III"),
            lit, total, i, ii, iii
        )
    }
    static func trophySalonLast(name: String, rank: String) -> String {
        String(
            format: tr("trophy.salon.last_format", comment: "Last rank up; %@ name, %@ roman rank"),
            name, rank
        )
    }
    static func trophyWallTitle(_ wall: BlomixTrophyWall) -> String {
        tr("trophy.wall.\(wall.rawValue)", comment: "Trophy wall heading")
    }
    static func trophyTitle(_ id: String) -> String {
        tr("trophy.title.\(id)", comment: "Trophy pastille title")
    }
    static func trophyMaster(_ id: String) -> String {
        tr("trophy.master.\(id)", comment: "Trophy caption at 3 stars")
    }
    static func trophyBody(_ id: String) -> String {
        tr("trophy.body.\(id)", comment: "Trophy fiche sentence")
    }
    static var trophySecretCaption: String { tr("trophy.secret.caption", comment: "Locked secret caption") }
    static var trophySecretTitle: String { tr("trophy.secret.title", comment: "Locked secret fiche title") }
    static var trophySecretHint: String { tr("trophy.secret.hint", comment: "Locked secret fiche body") }
    static func trophyToastFormat(name: String, rank: String) -> String {
        String(
            format: tr("trophy.toast_format", comment: "Home toast; %@ name, %@ roman rank"),
            name, rank
        )
    }
    /// Premier bloc d’une partie solo neuve, après un trophée nouvellement maxé (3 étoiles).
    static var trophyMagixBReward: String {
        tr("trophy.magix_b_reward", comment: "Discreet note: this BOMBX is the reward for a newly maxed trophy")
    }
    /// Carte d’une mission du jour. `id` = clé `mission.<id>`.
    static func dailyMission(_ id: String) -> String {
        tr("mission.\(id)", comment: "Daily mission card, between the player name and the title")
    }
    /// Même BOMBX que le trophée, quand la mission du jour vient d’être créditée.
    static var dailyMissionBombReward: String {
        tr("mission.bomb_reward", comment: "Discreet note: this BOMBX is the reward for finishing all three daily missions")
    }
    /// Compte court à côté du nom. La lettre B ne se traduit pas.
    static func magixBStockCount(_ count: Int) -> String {
        String(format: tr("mission.stock_count", comment: "Home, beside the player name; %lld = pending BOMBX. Letter B stays."), count)
    }
    static func magixBStockAccessibility(_ count: Int) -> String {
        String(format: tr("mission.stock_a11y", comment: "VoiceOver for the pending BOMBX count; %lld = count. BOMBX stays untranslated."), count)
    }
    /// Phrase sous les trois cartes. Le français est fixé par le mainteneur.
    static var dailyMissionPrompt: String {
        tr("mission.prompt", comment: "Line under the three daily mission cards")
    }

    // MARK: - Sondage 8.8
    static var surveyInviteBody: String { tr("survey.invite", comment: "Survey invite body") }
    static var surveyYes: String { tr("survey.yes", comment: "Survey — accept") }
    static var surveyLater: String { tr("survey.later", comment: "Survey — later") }
    static var surveyNever: String { tr("survey.never", comment: "Survey — never again") }
    static var surveyContinue: String { tr("survey.continue", comment: "Survey — next question") }
    static var surveyQ1: String { tr("survey.q1", comment: "Survey Q1 — why come back") }
    static var surveyQ1Hint: String { tr("survey.q1_hint", comment: "Survey Q1 — multi select hint") }
    static var surveyQ2: String { tr("survey.q2", comment: "Survey Q2 — what to improve") }
    static var surveyQ3: String { tr("survey.q3", comment: "Survey Q3 — recommend") }
    static var surveyQ3Why: String { tr("survey.q3_why", comment: "Survey Q3 — optional why") }
    static var surveyRatingLow: String { tr("survey.rating_low", comment: "Survey 0 label") }
    static var surveyRatingHigh: String { tr("survey.rating_high", comment: "Survey 10 label") }
    static var surveyThanksBody: String { tr("survey.thanks", comment: "Survey thank-you") }

    // MARK: - Generic
    static var ok: String { tr("generic.ok", comment: "Generic OK button") }
}
