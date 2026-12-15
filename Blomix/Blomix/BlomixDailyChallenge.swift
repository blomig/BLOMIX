//
//  BlomixDailyChallenge.swift
//  Blomix
//
//  Défi du jour (Arcade, Five ou Super) : slot save dédié, scores CloudKit,
//  points podium +5/+3/+1 après clôture (minuit UTC + 2 h), cumul Game Center.
//

import CloudKit
import Foundation
@preconcurrency import GameKit
import UIKit

/// Une ligne du classement CloudKit du jour (ou de la veille).
struct BlomixDailyScoreEntry: Sendable {
    let gamePlayerID: String
    let displayName: String
    let score: Int
    /// Partie sauvegardée, pas finie. Grise dans le hub, hors +5/+3/+1.
    /// Locale, ou lue dans `DailyLiveScore` — jamais dans les types de scores finis.
    var isProvisional: Bool = false
}

/// Snapshot persisté (clé séparée de l’Arcade `blomix_solo_save_v2` et du Zen `blomix_zen_save_v1`).
struct BlomixDailyRunSave: Codable {
    static let currentVersion = 1
    let version: Int
    let utcDay: String
    let seed: UInt64
    let fileRNGState: UInt64
    let game: BlomixSoloGameSave
    /// `.superDaily` est une partie Zen : `isFiveMode` ne suffit pas à le reconnaître.
    /// Absent des saves d’avant 9.2 (`decodeIfPresent`).
    let kindRaw: String?

    init(
        version: Int,
        utcDay: String,
        seed: UInt64,
        fileRNGState: UInt64,
        game: BlomixSoloGameSave,
        kindRaw: String? = nil
    ) {
        self.version = version
        self.utcDay = utcDay
        self.seed = seed
        self.fileRNGState = fileRNGState
        self.game = game
        self.kindRaw = kindRaw
    }

    var dailyKind: BlomixDailyKind {
        if let kindRaw, let kind = BlomixDailyKind(rawValue: kindRaw) { return kind }
        return game.isFiveMode ? .five : .arcade
    }
}

enum BlomixDailyHubCTA {
    case play
    case resume
    case finished
}

enum BlomixDailyScoresLoad {
    case loaded([BlomixDailyScoreEntry])
    case unavailable
}

/// Trois défis quotidiens indépendants : Arcade (ligne /10), Five (ligne /5), Super (Zen, 0 bombe).
enum BlomixDailyKind: String, CaseIterable, Sendable {
    case arcade
    case five
    /// Raw value `super` (le mot-clé Swift `super` ne peut pas nommer le cas).
    case superDaily = "super"

    var recordType: String {
        switch self {
        case .arcade: return "DailyScore"
        case .five: return "FiveDailyScore"
        case .superDaily: return "SuperDailyScore"
        }
    }

    /// Champ CK queryable du jour UTC. Arcade et Super : `day`. Five : `Day` (Dashboard).
    var ckDayKey: String {
        switch self {
        case .arcade, .superDaily: return "day"
        case .five: return "Day"
        }
    }

    var recordNamePrefix: String {
        switch self {
        case .arcade: return "daily"
        case .five: return "five"
        case .superDaily: return "super"
        }
    }

    var saveKey: String {
        switch self {
        case .arcade: return "blomix_daily_save_v1"
        case .five: return "blomix_five_daily_save_v1"
        case .superDaily: return "blomix_super_daily_save_v1"
        }
    }

    var finishedDayKey: String {
        switch self {
        case .arcade: return "blomix_daily_finished_day"
        case .five: return "blomix_five_daily_finished_day"
        case .superDaily: return "blomix_super_daily_finished_day"
        }
    }

    var finishedScoreKey: String {
        switch self {
        case .arcade: return "blomix_daily_finished_score"
        case .five: return "blomix_five_daily_finished_score"
        case .superDaily: return "blomix_super_daily_finished_score"
        }
    }

    var careerPointsKey: String {
        switch self {
        case .arcade: return "blomix_daily_career_points"
        case .five: return "blomix_five_daily_career_points"
        case .superDaily: return "blomix_super_daily_career_points"
        }
    }

    var pendingGCKey: String {
        switch self {
        case .arcade: return "blomix_daily_pending_gc_points"
        case .five: return "blomix_five_daily_pending_gc_points"
        case .superDaily: return "blomix_super_daily_pending_gc_points"
        }
    }

    /// Arcade : `blomix_daily_credited_{day}` ; Five : `credited_five_{day}` ; Super : `credited_super_{day}`.
    var creditedPrefix: String {
        switch self {
        case .arcade: return "blomix_daily_credited_"
        case .five: return "credited_five_"
        case .superDaily: return "credited_super_"
        }
    }

    var careerRankKey: String {
        switch self {
        case .arcade: return "blomix_daily_career_rank"
        case .five: return "blomix_five_daily_career_rank"
        case .superDaily: return "blomix_super_daily_career_rank"
        }
    }

    var careerRankPlayerKey: String {
        switch self {
        case .arcade: return "blomix_daily_career_rank_pid"
        case .five: return "blomix_five_daily_career_rank_pid"
        case .superDaily: return "blomix_super_daily_career_rank_pid"
        }
    }

    var leaderboardID: String {
        switch self {
        case .arcade: return "dailywins_arc"
        case .five: return "dailywin_five"
        case .superDaily: return "dailywin_super"
        }
    }

    var seedSalt: String {
        switch self {
        case .arcade: return BlomixDailySeed.arcadeSalt
        case .five: return BlomixDailySeed.fiveSalt
        case .superDaily: return BlomixDailySeed.superSalt
        }
    }

    var fxSalt: String {
        switch self {
        case .arcade: return "blomix-daily-fx-v1"
        case .five: return "blomix-five-fx-v1"
        case .superDaily: return "blomix-super-fx-v1"
        }
    }

    var linePeriod: Int {
        switch self {
        case .arcade, .superDaily: return 10
        case .five: return 5
        }
    }

    /// Five et Super : pas de timer. Arcade garde les stages.
    var isUntimed: Bool { self != .arcade }

    /// Super part à 0. Arcade et Five gardent le stock solo de 5.
    var startingBombCount: Int { self == .superDaily ? 0 : 5 }

    var telemetryMode: String {
        switch self {
        case .arcade: return "daily_arcade"
        case .five: return "daily_five"
        case .superDaily: return "daily_super"
        }
    }

    var ghostCacheDayKey: String {
        switch self {
        case .arcade: return "blomix_daily_ghost_day"
        case .five: return "blomix_five_daily_ghost_day"
        case .superDaily: return "blomix_super_daily_ghost_day"
        }
    }

    var ghostCacheScoreKey: String {
        switch self {
        case .arcade: return "blomix_daily_ghost_score"
        case .five: return "blomix_five_daily_ghost_score"
        case .superDaily: return "blomix_super_daily_ghost_score"
        }
    }

    var ghostCacheVerKey: String {
        switch self {
        case .arcade: return "blomix_daily_ghost_ver"
        case .five: return "blomix_five_daily_ghost_ver"
        case .superDaily: return "blomix_super_daily_ghost_ver"
        }
    }
}

/// Où un game over écrit le record local et Game Center.
/// Le Défi Super se joue comme un Zen, sans toucher `ZenMode` ni le record Zen.
enum BlomixRunRecordSink: Equatable {
    case none
    case zen
    case five
    case superMode
    case arcade

    static func forGameOver(isSuperDaily: Bool, isFive: Bool, isZen: Bool) -> BlomixRunRecordSink {
        if isSuperDaily { return .superMode }
        if isFive { return .five }
        if isZen { return .zen }
        return .arcade
    }
}

@MainActor
final class BlomixDailyChallenge {

    static let arcade = BlomixDailyChallenge(kind: .arcade)
    static let five = BlomixDailyChallenge(kind: .five)
    static let superDaily = BlomixDailyChallenge(kind: .superDaily)
    /// Alias historique = Défi Arcade.
    static var shared: BlomixDailyChallenge { arcade }

    static func service(_ kind: BlomixDailyKind) -> BlomixDailyChallenge {
        switch kind {
        case .arcade: return arcade
        case .five: return five
        case .superDaily: return superDaily
        }
    }

    let kind: BlomixDailyKind
    /// Évite deux rattrapages SuperMode en parallèle (accueil + auth).
    private var isSeedingSuperBest = false
    var leaderboardID: String { kind.leaderboardID }
    private var recordType: String { kind.recordType }
    /// Parties sauvegardées, pas finies. Les versions déjà en vente ne lisent pas ce type.
    private static let liveRecordType = "DailyLiveScore"
    /// Jour UTC du record live déjà publié par cet appareil. Sert à l’effacer au GO ou à l’expiration.
    private var livePublishedDayKey: String { "blomix_\(kind.rawValue)_live_published_day" }
    private var ckDayKey: String { kind.ckDayKey }
    private var saveKey: String { kind.saveKey }
    private var finishedDayKey: String { kind.finishedDayKey }
    private var finishedScoreKey: String { kind.finishedScoreKey }
    private var careerPointsKey: String { kind.careerPointsKey }
    private var pendingGCKey: String { kind.pendingGCKey }
    private var creditedPrefix: String { kind.creditedPrefix }
    /// Dernier rang carrière CloudKit affiché sur la pastille accueil.
    private var careerRankKey: String { kind.careerRankKey }
    private var careerRankPlayerKey: String { kind.careerRankPlayerKey }
    private static let careerStandingsFreshInterval: TimeInterval = 20

    private let ckContainer = CKContainer(identifier: "iCloud.blomig.BLOMIX")
    private var publicDB: CKDatabase { ckContainer.publicCloudDatabase }
    private var didSetup = false
    private var isClaimingPodium = false
    /// Jauge HUD / « À battre » : une entrée par jour fetché (X pendant la grâce ≠ Y).
    private var cachedEntriesByDay: [String: [BlomixDailyScoreEntry]] = [:]
    private var cachedLeaderByDay: [String: Int] = [:]
    /// Run encore à l’écran : la clôture n’expire pas cette save (GO encore classable).
    private var activeSessionDay: String?
    /// Dernier classement carrière (pastille + onglet) — évite de re-attendre les 60 jours CK.
    private var cachedCareerStandings: [BlomixDailyScoreEntry]?
    private var careerStandingsFetchedAt: Date?
    private var careerStandingsInFlight: Task<BlomixDailyScoresLoad, Never>?
    private var cachedCloudUserRecordID: CKRecord.ID?

    private init(kind: BlomixDailyKind) {
        self.kind = kind
    }

    func setup() {
        guard !didSetup else { return }
        didSetup = true
        NotificationCenter.default.addObserver(
            forName: .blomixGameCenterAuthDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.expireStaleRunIfNeeded()
                self?.syncLiveScoreIfNeeded()
                self?.flushPendingCareerPoints()
                self?.claimPodiumIfNeeded()
            }
        }
        NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.expireStaleRunIfNeeded()
                self?.syncLiveScoreIfNeeded()
                self?.flushPendingCareerPoints()
                self?.claimPodiumIfNeeded()
            }
        }
        expireStaleRunIfNeeded()
        syncLiveScoreIfNeeded()
        print("[Daily:\(kind.rawValue)] utcToday=\(utcToday) hierClos=\(BlomixDailySeed.isUtcDayClosed(BlomixDailySeed.previousUtcDayString()))")
        flushPendingCareerPoints()
        claimPodiumIfNeeded()
        Task { [weak self] in
            _ = await self?.fetchCareerStandings()
        }
    }

    // MARK: - État local

    var utcToday: String { BlomixDailySeed.utcDayString() }

    var hasInProgressRun: Bool { loadRun() != nil }

    /// Score de la sauvegarde du jour affiché. `nil` s’il n’y a pas de partie en cours ce jour-là.
    func inProgressScoreEntry(forDay day: String) -> BlomixDailyScoreEntry? {
        expireStaleRunIfNeeded()
        guard let run = loadRun(), run.utcDay == day else { return nil }
        let rawID = GKLocalPlayer.local.gamePlayerID
        let playerID = (rawID.isEmpty || rawID == "GKPlayerIDUnknown") ? "local" : rawID
        let name = GKLocalPlayer.local.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        let display = name.isEmpty ? BlomixL10n.startScreenPlayerUnknown : name
        return BlomixDailyScoreEntry(
            gamePlayerID: playerID,
            displayName: display,
            score: max(0, run.game.score),
            isProvisional: true
        )
    }

    func hasFinished(day: String) -> Bool {
        UserDefaults.standard.string(forKey: finishedDayKey) == day
    }

    /// Jour affiché par le hub : save encore valable (même X pendant la grâce), sinon aujourd’hui.
    var displayedHubDay: String {
        expireStaleRunIfNeeded()
        if let run = loadRun() { return run.utcDay }
        return utcToday
    }

    var hubCTA: BlomixDailyHubCTA {
        expireStaleRunIfNeeded()
        if hasInProgressRun { return .resume }
        if hasFinished(day: utcToday) { return .finished }
        return .play
    }

    func noteActiveSession(day: String?) {
        activeSessionDay = day
    }

    /// Save d’un jour déjà clos, hors session à l’écran → effacée, pas d’upsert.
    func expireStaleRunIfNeeded() {
        guard let run = loadRun() else { return }
        if activeSessionDay == run.utcDay { return }
        guard BlomixDailySeed.isUtcDayClosed(run.utcDay) else { return }
        let day = run.utcDay
        print("[Daily] save \(day) expirée après clôture.")
        clearRun()
        Task { await deleteLiveScore(day: day) }
    }

    /// Tampon date+heure locales de la clôture (chip accueil). `nil` si jour illisible.
    func localizedClosureStamp(forDay day: String) -> String? {
        guard let date = BlomixDailySeed.closureDate(afterUtcDay: day) else { return nil }
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.timeZone = TimeZone.current
        formatter.setLocalizedDateFormatFromTemplate("dMMMjmm")
        return formatter.string(from: date)
    }

    /// Heure locale seule (`hh:mm`) de la clôture — ligne permanente du hub.
    func localizedClosureTime(forDay day: String) -> String? {
        guard let date = BlomixDailySeed.closureDate(afterUtcDay: day) else { return nil }
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.timeZone = TimeZone.current
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    var careerPoints: Int {
        get { max(0, UserDefaults.standard.integer(forKey: careerPointsKey)) }
        set { UserDefaults.standard.set(max(0, newValue), forKey: careerPointsKey) }
    }

    func seedForNewRun() -> (day: String, seed: UInt64) {
        let day = utcToday
        return (day, BlomixDailySeed.seed(forDay: day, salt: kind.seedSalt))
    }

    func saveRun(_ run: BlomixDailyRunSave) {
        guard let data = try? JSONEncoder().encode(run) else { return }
        UserDefaults.standard.set(data, forKey: saveKey)
        let day = run.utcDay
        let score = max(0, run.game.score)
        Task { await upsertLiveScore(day: day, score: score) }
    }

    func loadRun() -> BlomixDailyRunSave? {
        guard let data = UserDefaults.standard.data(forKey: saveKey),
              let run = try? JSONDecoder().decode(BlomixDailyRunSave.self, from: data),
              run.version == BlomixDailyRunSave.currentVersion else {
            clearRun()
            return nil
        }
        return run
    }

    func clearRun() {
        UserDefaults.standard.removeObject(forKey: saveKey)
    }

    /// GO : vide le slot, mémorise le jour/score, pousse CloudKit (best-effort).
    /// Session encore à l’écran → classé même après clôture. Sinon, jour clos → pas d’upsert.
    func finishRun(day: String, score: Int) {
        let submit = (activeSessionDay == day) || !BlomixDailySeed.isUtcDayClosed(day)
        noteActiveSession(day: nil)
        clearRun()
        guard submit else {
            print("[Daily] GO \(day) après clôture — non classé.")
            Task { await deleteLiveScore(day: day) }
            return
        }
        UserDefaults.standard.set(day, forKey: finishedDayKey)
        UserDefaults.standard.set(max(0, score), forKey: finishedScoreKey)
        Task {
            let ranked = await upsertScore(day: day, score: score)
            if ranked {
                await deleteLiveScore(day: day)
            }
        }
    }

    // MARK: - Classement du jour (CloudKit)

    func fetchScores(day: String) async -> BlomixDailyScoresLoad {
        var entries: [BlomixDailyScoreEntry] = []
        var cloudFailed = false
        if BlomixPublicCloudGate.shared.isBlocked {
            cloudFailed = true
        } else {
            do {
                try BlomixPublicCloudGate.shared.throwIfBlocked()
                let records = try await queryScores(day: day)
                BlomixPublicCloudGate.shared.noteSuccess()
                entries = records.map { entry(from: $0) }
            } catch {
                cloudFailed = true
                BlomixPublicCloudGate.shared.noteError(error)
                print("[Daily] fetchScores(\(day)) : \(error.localizedDescription)")
            }
        }
        mergeLocalFinishedScore(day: day, into: &entries)
        entries.sort { $0.score > $1.score }
        if entries.isEmpty, cloudFailed { return .unavailable }
        rememberHUDCache(day: day, entries: entries)
        return .loaded(entries)
    }

    private func rememberHUDCache(day: String, entries: [BlomixDailyScoreEntry]) {
        cachedEntriesByDay[day] = entries
        cachedLeaderByDay[day] = entries.first?.score ?? 0
        if cachedEntriesByDay.count > 16 {
            let keep = Set(cachedEntriesByDay.keys.sorted().suffix(16))
            cachedEntriesByDay = cachedEntriesByDay.filter { keep.contains($0.key) }
            cachedLeaderByDay = cachedLeaderByDay.filter { keep.contains($0.key) }
        }
    }

    /// Scores du jour déjà vus (jauge HUD). Vide si pas encore de fetch pour ce jour.
    func cachedDayScoreValues(forDay day: String) -> [Int] {
        cachedEntriesByDay[day]?.map(\.score) ?? []
    }

    /// Meilleur score déjà vu pour ce jour (hub / fetch précédent). `nil` si pas encore de fetch.
    func leaderScore(forDay day: String) -> Int? {
        cachedLeaderByDay[day]
    }

    /// Si le joueur a fini ce jour (UserDefaults), sa ligne est toujours là — même sans GC / CK.
    private func mergeLocalFinishedScore(day: String, into entries: inout [BlomixDailyScoreEntry]) {
        guard hasFinished(day: day) else { return }
        let rawID = GKLocalPlayer.local.gamePlayerID
        let playerID = (rawID.isEmpty || rawID == "GKPlayerIDUnknown") ? "local" : rawID
        let score = max(0, UserDefaults.standard.integer(forKey: finishedScoreKey))
        let name = GKLocalPlayer.local.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        let display = name.isEmpty ? BlomixL10n.startScreenPlayerUnknown : name
        if let index = entries.firstIndex(where: { $0.gamePlayerID == playerID || $0.gamePlayerID == "local" }) {
            if score > entries[index].score {
                entries[index] = BlomixDailyScoreEntry(
                    gamePlayerID: playerID, displayName: display, score: score
                )
            }
        } else if let index = entries.firstIndex(where: { $0.displayName == display }) {
            if score > entries[index].score {
                entries[index] = BlomixDailyScoreEntry(
                    gamePlayerID: playerID, displayName: display, score: score
                )
            }
        } else {
            entries.append(
                BlomixDailyScoreEntry(gamePlayerID: playerID, displayName: display, score: score)
            )
        }
    }

    /// Rang dense (égalités = même place). `nil` si le joueur n’est pas dans la liste.
    static func denseRank(of gamePlayerID: String, in entries: [BlomixDailyScoreEntry]) -> Int? {
        guard !gamePlayerID.isEmpty else { return nil }
        var place = 1
        var index = 0
        while index < entries.count {
            let score = entries[index].score
            var end = index
            while end < entries.count, entries[end].score == score { end += 1 }
            let group = entries[index..<end]
            if group.contains(where: { samePlayer($0.gamePlayerID, gamePlayerID) }) {
                return place
            }
            place += group.count
            index = end
        }
        return nil
    }

    /// Rang dense de la ligne `index` dans une liste triée par score. Les égalités partagent la place.
    nonisolated static func denseRank(at index: Int, in entries: [BlomixDailyScoreEntry]) -> Int {
        guard entries.indices.contains(index) else { return index + 1 }
        var place = 1
        var cursor = 0
        while cursor < entries.count {
            let score = entries[cursor].score
            var end = cursor
            while end < entries.count, entries[end].score == score { end += 1 }
            if index < end { return place }
            place += end - cursor
            cursor = end
        }
        return index + 1
    }

    /// Place le score local encore en cours dans une liste déjà triée (score décroissant).
    /// À score égal, la ligne grise reste après les scores finis. Un joueur déjà dans
    /// la liste n’est pas doublé. Le podium se calcule sur `finished`, pas sur le résultat.
    nonisolated static func insertingInProgressEntry(
        _ provisional: BlomixDailyScoreEntry?,
        into finished: [BlomixDailyScoreEntry]
    ) -> [BlomixDailyScoreEntry] {
        guard let provisional else { return finished }
        if finished.contains(where: { isSameListedPlayer($0, provisional) }) {
            return finished
        }
        let row = BlomixDailyScoreEntry(
            gamePlayerID: provisional.gamePlayerID,
            displayName: provisional.displayName,
            score: provisional.score,
            isProvisional: true
        )
        var result = finished
        let index = result.firstIndex { $0.score < row.score } ?? result.count
        result.insert(row, at: index)
        return result
    }

    /// Liste du hub : scores finis, puis parties sauvées (autres joueurs + sauvegarde locale).
    /// Le joueur local garde son score sur l’appareil. Un joueur déjà fini n’est pas doublé.
    /// `localPlayerIDs` relie `gamePlayerID` et `teamPlayerID` : Game Center en donne deux
    /// pour la même personne. `finished` reste la source des +5/+3/+1.
    nonisolated static func mergingLiveScores(
        finished: [BlomixDailyScoreEntry],
        remoteLive: [BlomixDailyScoreEntry],
        local: BlomixDailyScoreEntry?,
        localPlayerIDs: [String] = []
    ) -> [BlomixDailyScoreEntry] {
        var bestRemote: [String: BlomixDailyScoreEntry] = [:]
        for remote in remoteLive {
            // 64 hex : identifiant Game Center d’avant l’auth. La 9.7 / 9.8 l’a publié
            // avec « Joueur inconnu ». Ce n’est pas un autre joueur.
            if isUnstableLivePlayerID(remote.gamePlayerID) { continue }
            if let local, isSameListedPlayer(remote, local) { continue }
            if matchesAnyPlayerID(remote.gamePlayerID, localPlayerIDs) { continue }
            let key = canonicalPlayerID(remote.gamePlayerID)
            guard !key.isEmpty else { continue }
            if let existing = bestRemote[key], existing.score >= remote.score { continue }
            bestRemote[key] = remote
        }
        var shown = finished
        if let local {
            shown = insertingInProgressEntry(local, into: shown)
        }
        let remotes = bestRemote.values.sorted { a, b in
            if a.score != b.score { return a.score > b.score }
            return a.gamePlayerID < b.gamePlayerID
        }
        for remote in remotes {
            shown = insertingInProgressEntry(remote, into: shown)
        }
        return shown
    }

    nonisolated private static func isSameListedPlayer(
        _ a: BlomixDailyScoreEntry,
        _ b: BlomixDailyScoreEntry
    ) -> Bool {
        if !a.gamePlayerID.isEmpty, a.gamePlayerID == b.gamePlayerID { return true }
        return samePlayer(a.gamePlayerID, b.gamePlayerID)
    }

    nonisolated static func samePlayer(_ a: String, _ b: String) -> Bool {
        let x = canonicalPlayerID(a)
        let y = canonicalPlayerID(b)
        guard !x.isEmpty, !y.isEmpty else { return false }
        if x == y { return true }
        if x == "local" || y == "local" { return false }
        return false
    }

    nonisolated static func matchesAnyPlayerID(_ id: String, _ ids: [String]) -> Bool {
        ids.contains { samePlayer(id, $0) }
    }

    /// Le nom du record utilisateur suffit. L’identifiant complet ne matche pas :
    /// `userRecordID` et `creatorUserRecordID` n’ont pas le même propriétaire de zone.
    nonisolated static func isSameCloudUser(creatorRecordName: String?, userRecordName: String) -> Bool {
        let creator = creatorRecordName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let user = userRecordName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !creator.isEmpty, !user.isEmpty else { return false }
        return creator == user
    }

    /// Valeur que `gamePlayerID` renvoie tant que Game Center n’est pas prêt : 64 hex, sans `A:_` ni `T:_`.
    nonisolated static func isUnstableLivePlayerID(_ id: String) -> Bool {
        let trimmed = id.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count == 64 else { return false }
        return trimmed.allSatisfy(\.isHexDigit)
    }

    /// `live_{kind}_{YYYY-MM-DD}_{playerID}`. L’identifiant peut contenir des `_`.
    nonisolated static func playerID(fromLiveRecordName name: String, kind raw: String) -> String? {
        let marker = "live_\(raw)_"
        guard name.hasPrefix(marker) else { return nil }
        let rest = name.dropFirst(marker.count)
        guard rest.count > 11, rest.dropFirst(10).first == "_" else { return nil }
        let day = rest.prefix(10)
        guard day.allSatisfy({ $0.isNumber || $0 == "-" }) else { return nil }
        let id = String(rest.dropFirst(11))
        return id.isEmpty ? nil : id
    }

    private static func isUsablePlayerID(_ id: String) -> Bool {
        let trimmed = id.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed != "GKPlayerIDUnknown"
    }

    /// Clé stable (slash CloudKit / Game Center).
    nonisolated static func canonicalPlayerID(_ id: String) -> String {
        id.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "/", with: "_")
    }

    /// Une ligne par joueur (meilleur score). Évite un double podium si deux records CK.
    static func collapsedEntries(_ entries: [BlomixDailyScoreEntry]) -> [BlomixDailyScoreEntry] {
        var best: [String: BlomixDailyScoreEntry] = [:]
        var order: [String] = []
        for e in entries {
            let key = canonicalPlayerID(e.gamePlayerID)
            guard !key.isEmpty else { continue }
            if let existing = best[key] {
                if e.score > existing.score {
                    best[key] = BlomixDailyScoreEntry(
                        gamePlayerID: existing.gamePlayerID,
                        displayName: e.displayName.isEmpty ? existing.displayName : e.displayName,
                        score: e.score
                    )
                }
            } else {
                best[key] = e
                order.append(key)
            }
        }
        return order.compactMap { best[$0] }
    }

    /// Rang carrière (même formule que l’onglet Défi) : égalités = même place, places sautées.
    static func denseCareerRank(of gamePlayerID: String, in entries: [BlomixDailyScoreEntry]) -> Int? {
        var place = 1
        var index = 0
        while index < entries.count {
            let points = entries[index].score
            var end = index
            while end < entries.count, entries[end].score == points { end += 1 }
            if entries[index..<end].contains(where: {
                samePlayer($0.gamePlayerID, gamePlayerID) || $0.gamePlayerID == "local"
            }) {
                return place
            }
            place += (end - index)
            index = end
        }
        return nil
    }

    /// Points podium : 1er +5, 2e +3, 3e +1 ; égalité = mêmes points, places sautées.
    static func podiumPoints(for gamePlayerID: String, in entries: [BlomixDailyScoreEntry]) -> Int {
        guard let rank = denseRank(of: gamePlayerID, in: entries) else { return 0 }
        switch rank {
        case 1: return 5
        case 2: return 3
        case 3: return 1
        default: return 0
        }
    }

    /// Noms du podium (ordre du classement, max `limit`). Une entrée par joueur.
    static func podiumDisplayNames(in entries: [BlomixDailyScoreEntry], limit: Int = 3) -> [String] {
        let ranked = collapsedEntries(entries).sorted { $0.score > $1.score }
        var names: [String] = []
        var seen = Set<String>()
        for entry in ranked {
            let key = canonicalPlayerID(entry.gamePlayerID)
            guard seen.insert(key).inserted else { continue }
            guard podiumPoints(for: entry.gamePlayerID, in: ranked) > 0 else { break }
            let trimmed = entry.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
            names.append(trimmed.isEmpty ? BlomixL10n.startScreenPlayerUnknown : trimmed)
            if names.count >= limit { break }
        }
        return names
    }

    /// `true` si le score fini est en CloudKit (déjà égal ou meilleur, ou vient d’être écrit).
    func upsertScore(day: String, score: Int) async -> Bool {
        let playerID = GKLocalPlayer.local.gamePlayerID
        guard !playerID.isEmpty, playerID != "GKPlayerIDUnknown" else { return false }
        if BlomixPublicCloudGate.shared.isBlocked { return false }
        let recordName = recordName(day: day, gamePlayerID: playerID)
        let recID = CKRecord.ID(recordName: recordName)
        do {
            try BlomixPublicCloudGate.shared.throwIfBlocked()
            let record: CKRecord
            if let existing = try? await publicDB.record(for: recID) {
                let previous = (existing["score"] as? Int) ?? Int(existing["score"] as? Int64 ?? 0)
                if score <= previous { return true }
                record = existing
            } else {
                record = CKRecord(recordType: recordType, recordID: recID)
            }
            record[ckDayKey] = day as CKRecordValue
            record["score"] = score as CKRecordValue
            record["displayName"] = displayName() as CKRecordValue
            record["gamePlayerID"] = playerID as CKRecordValue
            _ = try await publicDB.save(record)
            BlomixPublicCloudGate.shared.noteSuccess()
            return true
        } catch {
            BlomixPublicCloudGate.shared.noteError(error)
            print("[Daily] upsertScore : \(error.localizedDescription)")
            return false
        }
    }

    /// Republie la sauvegarde ouverte, ou retire le record live une fois la partie finie ou expirée.
    func syncLiveScoreIfNeeded() {
        if let run = loadRun() {
            let day = run.utcDay
            let score = max(0, run.game.score)
            Task { await upsertLiveScore(day: day, score: score) }
            return
        }
        guard let day = UserDefaults.standard.string(forKey: livePublishedDayKey), !day.isEmpty else { return }
        let finished = hasFinished(day: day)
        let score = max(0, UserDefaults.standard.integer(forKey: finishedScoreKey))
        Task {
            if finished {
                let ranked = await upsertScore(day: day, score: score)
                guard ranked else { return }
            }
            await deleteLiveScore(day: day)
        }
    }

    /// Scores sauvegardés des autres joueurs pour ce défi et ce jour. Vide si CloudKit ne répond pas.
    /// N’entre pas dans le cache « À battre ».
    func fetchLiveScores(day: String) async -> [BlomixDailyScoreEntry] {
        guard !day.isEmpty else { return [] }
        if BlomixPublicCloudGate.shared.isBlocked { return [] }
        do {
            try BlomixPublicCloudGate.shared.throwIfBlocked()
            let records = try await queryLiveScores(day: day)
            BlomixPublicCloudGate.shared.noteSuccess()
            let visible = await repairingOwnLiveRecords(day: day, records: records)
            return visible.compactMap { liveEntry(from: $0, day: day) }
        } catch {
            BlomixPublicCloudGate.shared.noteError(error)
            print("[Daily:\(kind.rawValue)] live fetch \(day) : \(error.localizedDescription)")
            return []
        }
    }

    /// Retire les records live créés par cet iCloud.
    /// Partie encore ouverte : on garde celui du `gamePlayerID` courant.
    /// Partie finie : on les retire tous, y compris celui de l’identifiant courant.
    private func repairingOwnLiveRecords(day: String, records: [CKRecord]) async -> [CKRecord] {
        let userID = await cloudUserRecordID()
        let keepID = stableLivePublishIdentity()?.playerID
        let hasRun = loadRun()?.utcDay == day
        var kept: [CKRecord] = []
        var ownKept: CKRecord?
        for record in records {
            if Self.isUnstableLivePlayerID(livePlayerID(of: record)) {
                _ = await deleteFetchedLiveRecord(record)
                continue
            }
            guard let userID else {
                kept.append(record)
                continue
            }
            guard await isOwnCloudRecord(record, userRecordName: userID.recordName) else {
                kept.append(record)
                continue
            }
            let id = livePlayerID(of: record)
            if hasRun, let keepID, Self.samePlayer(id, keepID) {
                kept.append(record)
                ownKept = record
                continue
            }
            _ = await deleteFetchedLiveRecord(record)
        }
        if hasRun, let run = loadRun(), run.utcDay == day {
            let storedName = (ownKept?["displayName"] as? String)?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let realName = stableLivePublishIdentity()?.displayName ?? ""
            if !realName.isEmpty, ownKept == nil || storedName != realName {
                _ = await writeLiveScore(day: day, score: max(0, run.game.score))
            }
        }
        return kept
    }

    /// `true` si ce record public a été créé par l’iCloud courant.
    /// On compare le nom : l’égalité de `CKRecord.ID` échoue, la zone n’a pas le même propriétaire.
    private func isOwnCloudRecord(_ record: CKRecord, userRecordName: String) async -> Bool {
        if let creator = record.creatorUserRecordID?.recordName, !creator.isEmpty {
            return Self.isSameCloudUser(creatorRecordName: creator, userRecordName: userRecordName)
        }
        guard let full = try? await publicDB.record(for: record.recordID) else { return false }
        return Self.isSameCloudUser(
            creatorRecordName: full.creatorUserRecordID?.recordName,
            userRecordName: userRecordName
        )
    }

    private func deleteFetchedLiveRecord(_ record: CKRecord) async -> Bool {
        do {
            try BlomixPublicCloudGate.shared.throwIfBlocked()
            try await publicDB.deleteRecord(withID: record.recordID)
            BlomixPublicCloudGate.shared.noteSuccess()
            return true
        } catch {
            let code = (error as? CKError)?.code
            if code == .unknownItem { return true }
            // Record d’un autre iCloud : la suppression est refusée, la ligne reste masquée.
            if code == .permissionFailure || code == .serverRejectedRequest { return false }
            BlomixPublicCloudGate.shared.noteError(error)
            print("[Daily:\(kind.rawValue)] live delete \(record.recordID.recordName) : \(error.localizedDescription)")
            return false
        }
    }

    /// Au game over : plus aucun record live de cet iCloud pour ce jour, quel que soit l’identifiant.
    private func deleteEveryOwnLiveRecord(day: String) async -> Bool {
        if BlomixPublicCloudGate.shared.isBlocked { return false }
        guard let userID = await cloudUserRecordID() else { return false }
        let records: [CKRecord]
        do {
            try BlomixPublicCloudGate.shared.throwIfBlocked()
            records = try await queryLiveScores(day: day)
            BlomixPublicCloudGate.shared.noteSuccess()
        } catch {
            BlomixPublicCloudGate.shared.noteError(error)
            print("[Daily:\(kind.rawValue)] live delete query \(day) : \(error.localizedDescription)")
            return false
        }
        var failed = false
        for record in records {
            if Self.isUnstableLivePlayerID(livePlayerID(of: record)) {
                if await deleteFetchedLiveRecord(record) == false {
                    let creator = record.creatorUserRecordID?.recordName
                    if Self.isSameCloudUser(creatorRecordName: creator, userRecordName: userID.recordName) {
                        failed = true
                    }
                }
                continue
            }
            guard await isOwnCloudRecord(record, userRecordName: userID.recordName) else { continue }
            if await deleteFetchedLiveRecord(record) == false {
                failed = true
            }
        }
        return !failed
    }

    private func cloudUserRecordID() async -> CKRecord.ID? {
        if let cachedCloudUserRecordID { return cachedCloudUserRecordID }
        do {
            try BlomixPublicCloudGate.shared.throwIfBlocked()
            let id = try await ckContainer.userRecordID()
            cachedCloudUserRecordID = id
            return id
        } catch {
            BlomixPublicCloudGate.shared.noteError(error)
            return nil
        }
    }

    /// Une fois : le meilleur score Super déjà joué (dernier jour fini + records
    /// `super_{jour}_{joueur}` des jours crédités) devient le record `SuperMode`.
    /// Ne marque pas le drapeau si CloudKit n’a pas répondu : on réessaie au prochain passage.
    func seedSuperModeBestIfNeeded() async {
        guard kind == .superDaily else { return }
        let defaults = UserDefaults.standard
        let flag = "blomix_super_mode_best_seeded"
        if defaults.bool(forKey: flag) || isSeedingSuperBest { return }
        isSeedingSuperBest = true
        defer { isSeedingSuperBest = false }

        let localFinished = max(0, defaults.integer(forKey: kind.finishedScoreKey))
        if localFinished > 0 {
            _ = ScoreManager.shared.updateLocalSuperHighScoreIfBetter(localFinished)
        }

        guard GKLocalPlayer.local.isAuthenticated else { return }
        let playerID = GKLocalPlayer.local.gamePlayerID
        guard !playerID.isEmpty, playerID != "GKPlayerIDUnknown" else { return }
        if BlomixPublicCloudGate.shared.isBlocked { return }

        var days = Set<String>()
        let prefix = kind.creditedPrefix
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix(prefix) {
            let day = String(key.dropFirst(prefix.count))
            if day.count == 10 { days.insert(day) }
        }
        if let finishedDay = defaults.string(forKey: kind.finishedDayKey), finishedDay.count == 10 {
            days.insert(finishedDay)
        }
        if days.isEmpty {
            defaults.set(true, forKey: flag)
            if localFinished > 0 {
                ScoreManager.shared.syncScoresWithGameCenterIfPossible(reason: "super_best_seed")
            }
            return
        }

        var best = localFinished
        for day in days {
            let recID = CKRecord.ID(recordName: recordName(day: day, gamePlayerID: playerID))
            do {
                try BlomixPublicCloudGate.shared.throwIfBlocked()
                let record = try await publicDB.record(for: recID)
                let score = (record["score"] as? Int) ?? Int(record["score"] as? Int64 ?? 0)
                best = max(best, score)
                BlomixPublicCloudGate.shared.noteSuccess()
            } catch let error as CKError where error.code == .unknownItem {
                continue
            } catch {
                if best > 0 {
                    _ = ScoreManager.shared.updateLocalSuperHighScoreIfBetter(best)
                }
                if (error as NSError).domain != "BlomixPublicCloudGate" {
                    BlomixPublicCloudGate.shared.noteError(error)
                }
                print("[Daily] seed SuperMode : \(error.localizedDescription)")
                return
            }
        }
        if best > 0 {
            _ = ScoreManager.shared.updateLocalSuperHighScoreIfBetter(best)
        }
        defaults.set(true, forKey: flag)
        if best > 0 {
            ScoreManager.shared.syncScoresWithGameCenterIfPossible(reason: "super_best_seed")
        }
    }

    // MARK: - Podium (après clôture UTC)

    /// Jours UTC déjà clos, du plus récent au plus ancien.
    /// Clôture = minuit UTC du lendemain + grâce : on recule l’horloge de `G` avant de lister.
    func closedUtcDays(lookback: Int) -> [String] {
        let cal = BlomixDailySeed.utcCalendar()
        var date = BlomixDailySeed.now().addingTimeInterval(-BlomixDailySeed.graceAfterUtcMidnight)
        var days: [String] = []
        days.reserveCapacity(max(0, lookback))
        for _ in 0..<max(0, lookback) {
            date = cal.date(byAdding: .day, value: -1, to: date) ?? date.addingTimeInterval(-86_400)
            days.append(BlomixDailySeed.utcDayString(from: date))
        }
        return days
    }

    func claimPodiumIfNeeded() {
        guard !isClaimingPodium else { return }
        isClaimingPodium = true
        Task { @MainActor [weak self] in
            defer { self?.isClaimingPodium = false }
            guard let self else { return }
            self.expireStaleRunIfNeeded()
            for day in self.closedUtcDays(lookback: 14) {
                if UserDefaults.standard.bool(forKey: creditedPrefix + day) { continue }
                if let run = self.loadRun(), run.utcDay == day { continue }
                await self.claimPodium(for: day)
            }
        }
    }

    private func claimPodium(for day: String) async {
        if UserDefaults.standard.bool(forKey: creditedPrefix + day) { return }
        let playerID = GKLocalPlayer.local.gamePlayerID
        guard !playerID.isEmpty, playerID != "GKPlayerIDUnknown" else { return }
        let entries: [BlomixDailyScoreEntry]
        switch await fetchScores(day: day) {
        case .loaded(let rows):
            entries = rows
        case .unavailable:
            return
        }
        guard !entries.isEmpty else { return }
        guard let mine = entries.first(where: { Self.samePlayer($0.gamePlayerID, playerID) }) else {
            if hasFinished(day: day) { return }
            UserDefaults.standard.set(true, forKey: creditedPrefix + day)
            return
        }
        let gained = Self.podiumPoints(for: mine.gamePlayerID, in: entries)
        if gained > 0 {
            careerPoints += gained
            BlomixTrophyHooks.noteDailyPodium()
            print("[Daily] Podium \(day) : +\(gained) (total \(careerPoints)).")
        }
        UserDefaults.standard.set(true, forKey: creditedPrefix + day)
        submitCareerPoints(careerPoints)
    }

    /// Rang pastille déjà connu (session précédente ou fetch réussi). `nil` si autre joueur / jamais chargé.
    func cachedLocalCareerRank() -> Int? {
        let pid = GKLocalPlayer.local.gamePlayerID
        guard !pid.isEmpty, pid != "GKPlayerIDUnknown" else { return nil }
        let storedPid = UserDefaults.standard.string(forKey: careerRankPlayerKey) ?? ""
        guard storedPid == pid else { return nil }
        let rank = UserDefaults.standard.integer(forKey: careerRankKey)
        return rank > 0 ? rank : nil
    }

    private func rememberLocalCareerRank(_ rank: Int?) {
        let pid = GKLocalPlayer.local.gamePlayerID
        guard !pid.isEmpty, pid != "GKPlayerIDUnknown", let rank, rank > 0 else { return }
        UserDefaults.standard.set(rank, forKey: careerRankKey)
        UserDefaults.standard.set(pid, forKey: careerRankPlayerKey)
    }

    /// Carrière podium = **recalcul** des +5/+3/+1 sur les `DailyScore` des jours clos.
    /// Lecture seule : n’écrit ni CloudKit ni Game Center. Idempotent (ouvrir l’app N fois
    /// ou à N joueurs ne change pas les totaux).
    /// Coalescé + cache 20 s : la pastille accueil n’attend plus un aller-retour CK à chaque retour.
    func fetchCareerStandings(lookbackDays: Int = 60) async -> BlomixDailyScoresLoad {
        if let inFlight = careerStandingsInFlight {
            return await inFlight.value
        }
        if let cached = cachedCareerStandings,
           let fetchedAt = careerStandingsFetchedAt,
           Date().timeIntervalSince(fetchedAt) < Self.careerStandingsFreshInterval {
            return .loaded(cached)
        }
        let task = Task { @MainActor [weak self] in
            guard let self else { return BlomixDailyScoresLoad.unavailable }
            let load = await self.performFetchCareerStandings(lookbackDays: lookbackDays)
            switch load {
            case .loaded(let entries):
                self.cachedCareerStandings = entries
                self.careerStandingsFetchedAt = Date()
                self.rememberLocalCareerRank(
                    Self.denseCareerRank(of: GKLocalPlayer.local.gamePlayerID, in: entries)
                )
            case .unavailable:
                break
            }
            self.careerStandingsInFlight = nil
            return load
        }
        careerStandingsInFlight = task
        return await task.value
    }

    private func performFetchCareerStandings(lookbackDays: Int) async -> BlomixDailyScoresLoad {
        let days = closedUtcDays(lookback: lookbackDays)
        var records: [CKRecord] = []
        var cloudFailed = false
        if BlomixPublicCloudGate.shared.isBlocked {
            cloudFailed = true
        } else {
            do {
                try BlomixPublicCloudGate.shared.throwIfBlocked()
                records = try await queryScores(days: days)
                BlomixPublicCloudGate.shared.noteSuccess()
            } catch {
                print("[Daily] fetchCareerStandings IN : \(error.localizedDescription)")
                do {
                    try BlomixPublicCloudGate.shared.throwIfBlocked()
                    for day in days.prefix(14) {
                        records.append(contentsOf: try await queryScores(day: day))
                    }
                    BlomixPublicCloudGate.shared.noteSuccess()
                } catch {
                    cloudFailed = true
                    BlomixPublicCloudGate.shared.noteError(error)
                    print("[Daily] fetchCareerStandings : \(error.localizedDescription)")
                }
            }
        }
        var byDay: [String: [BlomixDailyScoreEntry]] = [:]
        for rec in records {
            let day = (rec[ckDayKey] as? String) ?? day(fromRecordName: rec.recordID.recordName) ?? ""
            guard !day.isEmpty, days.contains(day) else { continue }
            byDay[day, default: []].append(entry(from: rec))
        }
        var totals: [String: (name: String, points: Int)] = [:]
        for (_, raw) in byDay {
            let entries = Self.collapsedEntries(raw).sorted { $0.score > $1.score }
            var awarded = Set<String>()
            for e in entries {
                let key = Self.canonicalPlayerID(e.gamePlayerID)
                guard awarded.insert(key).inserted else { continue }
                let pts = Self.podiumPoints(for: e.gamePlayerID, in: entries)
                guard pts > 0 else { continue }
                var cur = totals[key] ?? (e.displayName, 0)
                cur.points += pts
                if !e.displayName.isEmpty { cur.name = e.displayName }
                totals[key] = cur
            }
        }
        var standings = totals.map { id, v in
            BlomixDailyScoreEntry(gamePlayerID: id, displayName: v.name, score: v.points)
        }
        standings.sort { $0.score > $1.score }
        if standings.isEmpty, cloudFailed { return .unavailable }
        print("[Daily] carrière CloudKit : \(standings.count) joueur(s).")
        return .loaded(standings)
    }

    /// Rang accueil = même source que l’onglet (CloudKit), pas le board GC.
    /// Si CloudKit est KO, renvoie le dernier rang persisté plutôt que `nil`.
    func fetchLocalCareerRank() async -> Int? {
        let localID = GKLocalPlayer.local.gamePlayerID
        switch await fetchCareerStandings() {
        case .unavailable:
            return cachedLocalCareerRank()
        case .loaded(let entries):
            return Self.denseCareerRank(of: localID, in: entries)
        }
    }

    func submitCareerPoints(_ points: Int) {
        let value = max(0, points)
        careerPoints = max(careerPoints, value)
        UserDefaults.standard.set(max(value, pendingCareerPoints()), forKey: pendingGCKey)
        guard GKLocalPlayer.local.isAuthenticated else { return }
        GKLeaderboard.submitScore(
            value,
            context: 0,
            player: GKLocalPlayer.local,
            leaderboardIDs: [leaderboardID]
        ) { [weak self] error in
            Task { @MainActor in
                guard let self else { return }
                if let error {
                    print("[Daily] submitCareerPoints : \(error.localizedDescription)")
                } else {
                    print("[Daily] Points \(value) soumis sur \(self.leaderboardID).")
                    if value >= self.pendingCareerPoints() {
                        UserDefaults.standard.set(0, forKey: self.pendingGCKey)
                    }
                }
            }
        }
    }

    private func flushPendingCareerPoints() {
        let pending = max(careerPoints, pendingCareerPoints())
        guard pending > 0 else { return }
        submitCareerPoints(pending)
    }

    private func pendingCareerPoints() -> Int {
        max(0, UserDefaults.standard.integer(forKey: pendingGCKey))
    }

    // MARK: - CloudKit helpers

    private func recordName(day: String, gamePlayerID: String) -> String {
        let safeID = gamePlayerID.replacingOccurrences(of: "/", with: "_")
        return "\(kind.recordNamePrefix)_\(day)_\(safeID)"
    }

    private func liveRecordName(day: String, gamePlayerID: String) -> String {
        let safeID = gamePlayerID.replacingOccurrences(of: "/", with: "_")
        return "live_\(kind.rawValue)_\(day)_\(safeID)"
    }

    private func upsertLiveScore(day: String, score: Int) async {
        let published = await writeLiveScore(day: day, score: score)
        if published {
            UserDefaults.standard.set(day, forKey: livePublishedDayKey)
        }
    }

    /// Identifiants Game Center du joueur local, une fois qu’ils survivent au prochain lancement.
    /// `gamePlayerID` et `teamPlayerID` désignent la même personne.
    func localLiveIdentityIDs() -> [String] {
        let local = GKLocalPlayer.local
        guard local.isAuthenticated, local.scopedIDsArePersistent() else { return [] }
        return [local.gamePlayerID, local.teamPlayerID].filter { Self.isUsablePlayerID($0) }
    }

    /// Pas d’écriture tant que l’identifiant est provisoire ou que le nom n’est pas là.
    /// Sinon le record part sous un autre ID, avec « Joueur inconnu », et le game over ne le retrouve pas.
    private func stableLivePublishIdentity() -> (playerID: String, displayName: String)? {
        let local = GKLocalPlayer.local
        guard local.isAuthenticated, local.scopedIDsArePersistent() else { return nil }
        let playerID = local.gamePlayerID
        guard Self.isUsablePlayerID(playerID) else { return nil }
        let name = local.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return nil }
        return (playerID, name)
    }

    /// Écrit le record du joueur. Ne baisse pas un score déjà publié. Met le nom à jour.
    /// `true` si le record est à jour.
    private func writeLiveScore(day: String, score: Int) async -> Bool {
        guard let identity = stableLivePublishIdentity(), !day.isEmpty else { return false }
        let playerID = identity.playerID
        let name = identity.displayName
        if BlomixPublicCloudGate.shared.isBlocked { return false }
        let recID = CKRecord.ID(recordName: liveRecordName(day: day, gamePlayerID: playerID))
        for attempt in 0..<2 {
            do {
                try BlomixPublicCloudGate.shared.throwIfBlocked()
                let record: CKRecord
                if let existing = try? await publicDB.record(for: recID) {
                    let previous = (existing["score"] as? Int) ?? Int(existing["score"] as? Int64 ?? 0)
                    let storedName = (existing["displayName"] as? String)?
                        .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                    if score <= previous, storedName == name { return true }
                    record = existing
                    record["score"] = max(score, previous) as CKRecordValue
                } else {
                    record = CKRecord(recordType: Self.liveRecordType, recordID: recID)
                    record["score"] = score as CKRecordValue
                }
                record["kind"] = kind.rawValue as CKRecordValue
                record["day"] = day as CKRecordValue
                record["displayName"] = name as CKRecordValue
                record["gamePlayerID"] = playerID as CKRecordValue
                record["updatedAt"] = Date() as CKRecordValue
                _ = try await publicDB.save(record)
                BlomixPublicCloudGate.shared.noteSuccess()
                return true
            } catch {
                let retry = (error as? CKError)?.code == .serverRecordChanged && attempt == 0
                if retry { continue }
                BlomixPublicCloudGate.shared.noteError(error)
                print("[Daily:\(kind.rawValue)] live upsert \(day) : \(error.localizedDescription)")
                return false
            }
        }
        return false
    }

    private func deleteLiveScore(day: String) async {
        let swept = await deleteEveryOwnLiveRecord(day: day)
        let named = await removeLiveRecord(day: day)
        // Un échec laisse le drapeau : le prochain passage (lancement, hub) réessaie.
        guard swept && named else { return }
        if UserDefaults.standard.string(forKey: livePublishedDayKey) == day {
            UserDefaults.standard.removeObject(forKey: livePublishedDayKey)
        }
    }

    private func removeLiveRecord(day: String) async -> Bool {
        let playerID = GKLocalPlayer.local.gamePlayerID
        guard !playerID.isEmpty, playerID != "GKPlayerIDUnknown", !day.isEmpty else { return false }
        if BlomixPublicCloudGate.shared.isBlocked { return false }
        let recID = CKRecord.ID(recordName: liveRecordName(day: day, gamePlayerID: playerID))
        do {
            try BlomixPublicCloudGate.shared.throwIfBlocked()
            try await publicDB.deleteRecord(withID: recID)
            BlomixPublicCloudGate.shared.noteSuccess()
            return true
        } catch {
            if (error as? CKError)?.code == .unknownItem { return true }
            BlomixPublicCloudGate.shared.noteError(error)
            print("[Daily:\(kind.rawValue)] live delete \(day) : \(error.localizedDescription)")
            return false
        }
    }

    private func liveEntry(from record: CKRecord, day: String) -> BlomixDailyScoreEntry? {
        guard (record["kind"] as? String) == kind.rawValue else { return nil }
        guard (record["day"] as? String) == day else { return nil }
        let base = entry(from: record)
        let id = livePlayerID(of: record)
        guard !id.isEmpty else { return nil }
        return BlomixDailyScoreEntry(
            gamePlayerID: id,
            displayName: base.displayName,
            score: base.score,
            isProvisional: true
        )
    }

    /// Champ `gamePlayerID`, sinon la fin du `recordName` live. Jamais le nom complet du record.
    private func livePlayerID(of record: CKRecord) -> String {
        let stored = (record["gamePlayerID"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if Self.isUsablePlayerID(stored) { return stored }
        if let parsed = Self.playerID(
            fromLiveRecordName: record.recordID.recordName,
            kind: kind.rawValue
        ) {
            return parsed
        }
        return ""
    }

    private func displayName() -> String {
        let name = GKLocalPlayer.local.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? BlomixL10n.startScreenPlayerUnknown : name
    }

    private func entry(from record: CKRecord) -> BlomixDailyScoreEntry {
        let stored = (record["gamePlayerID"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let id: String
        if !stored.isEmpty, stored != "GKPlayerIDUnknown" {
            id = stored
        } else {
            id = playerID(fromRecordName: record.recordID.recordName)
                ?? record.recordID.recordName
        }
        let name = (record["displayName"] as? String) ?? BlomixL10n.startScreenPlayerUnknown
        let score: Int
        if let i = record["score"] as? Int {
            score = i
        } else if let i64 = record["score"] as? Int64 {
            score = Int(i64)
        } else {
            score = 0
        }
        return BlomixDailyScoreEntry(gamePlayerID: id, displayName: name, score: score)
    }

    private func playerID(fromRecordName name: String) -> String? {
        let parts = name.split(separator: "_", maxSplits: 2, omittingEmptySubsequences: false)
        guard parts.count >= 3, parts[0] == kind.recordNamePrefix else { return nil }
        let id = parts[2...].joined(separator: "_")
        return id.isEmpty ? nil : String(id)
    }

    private func day(fromRecordName name: String) -> String? {
        let parts = name.split(separator: "_", maxSplits: 2, omittingEmptySubsequences: false)
        guard parts.count >= 2, parts[0] == kind.recordNamePrefix else { return nil }
        let day = String(parts[1])
        return day.count == 10 ? day : nil
    }

    private func queryScores(day: String) async throws -> [CKRecord] {
        try await queryScores(predicate: NSPredicate(format: "%K == %@", ckDayKey, day))
    }

    /// Pas de tri CloudKit : l’index `score` combiné au filtre vide souvent la réponse.
    private func queryLiveScores(day: String) async throws -> [CKRecord] {
        let predicate = NSPredicate(format: "kind == %@ AND day == %@", kind.rawValue, day)
        let query = CKQuery(recordType: Self.liveRecordType, predicate: predicate)
        var all: [CKRecord] = []
        var cursor: CKQueryOperation.Cursor?
        let (first, next) = try await publicDB.records(
            matching: query,
            inZoneWith: nil,
            desiredKeys: nil,
            resultsLimit: 200
        )
        for (_, result) in first {
            if case .success(let rec) = result { all.append(rec) }
        }
        cursor = next
        while let current = cursor {
            let (batch, more) = try await publicDB.records(
                continuingMatchFrom: current,
                desiredKeys: nil,
                resultsLimit: 200
            )
            for (_, result) in batch {
                if case .success(let rec) = result { all.append(rec) }
            }
            cursor = more
        }
        return all
    }

    private func queryScores(days: [String]) async throws -> [CKRecord] {
        guard !days.isEmpty else { return [] }
        if days.count == 1 { return try await queryScores(day: days[0]) }
        return try await queryScores(predicate: NSPredicate(format: "%K IN %@", ckDayKey, days))
    }

    private func queryScores(predicate: NSPredicate) async throws -> [CKRecord] {
        let query = CKQuery(recordType: recordType, predicate: predicate)
        // Pas de sort CloudKit : un index `score` sortable combiné à `day` fait souvent
        // échouer la query (liste vide). Le tri est fait en mémoire.
        var all: [CKRecord] = []
        var cursor: CKQueryOperation.Cursor?
        let (first, next) = try await publicDB.records(matching: query, inZoneWith: nil, desiredKeys: nil, resultsLimit: 200)
        for (_, result) in first {
            if case .success(let rec) = result { all.append(rec) }
        }
        cursor = next
        while let current = cursor {
            let (batch, more) = try await publicDB.records(continuingMatchFrom: current, desiredKeys: nil, resultsLimit: 200)
            for (_, result) in batch {
                if case .success(let rec) = result { all.append(rec) }
            }
            cursor = more
        }
        return all
    }
}

// MARK: - Déblocage Défi Super

/// Série des jours UTC où Arcade ET Five sont finis. Pur : pas de UserDefaults.
enum BlomixSuperUnlockMath {
    static let requiredDays = 7

    static func previousDay(before day: String) -> String? {
        guard let start = BlomixDailySeed.startOfUtcDay(day) else { return nil }
        let cal = BlomixDailySeed.utcCalendar()
        guard let prev = cal.date(byAdding: .day, value: -1, to: start) else { return nil }
        return BlomixDailySeed.utcDayString(from: prev)
    }

    /// Aujourd’hui incomplet ne casse pas la série si hier est complet.
    /// Un jour révolu absent du set remet le compte à 0.
    static func streak(completeDays: Set<String>, today: String) -> Int {
        let anchor: String
        if completeDays.contains(today) {
            anchor = today
        } else if let yesterday = previousDay(before: today), completeDays.contains(yesterday) {
            anchor = yesterday
        } else {
            return 0
        }
        var count = 0
        var cursor: String? = anchor
        while let day = cursor, completeDays.contains(day) {
            count += 1
            cursor = previousDay(before: day)
        }
        return count
    }
}

/// Sept jours UTC d’affilée avec Arcade ET Five terminés débloquent le Défi Super.
/// Les clés restent locales : aucune progression du jeu n’est dans `NSUbiquitousKeyValueStore`.
enum BlomixSuperUnlock {
    static let streakKey = "blomix_super_unlock_streak"
    static let unlockedKey = "blomix_super_unlocked"
    static let daysKey = "blomix_super_complete_days"
    static let bootstrappedKey = "blomix_super_unlock_bootstrapped"
    static let celebrateKey = "blomix_super_unlock_celebrate_pending"

    static var isUnlocked: Bool { UserDefaults.standard.bool(forKey: unlockedKey) }
    static var streak: Int { UserDefaults.standard.integer(forKey: streakKey) }

    static func completeDays(defaults: UserDefaults = .standard) -> Set<String> {
        Set(defaults.stringArray(forKey: daysKey) ?? [])
    }

    /// Au premier passage : un seul jour si les deux `finished_day` coïncident.
    /// L’historique local ne garde que le dernier jour fini de chaque défi.
    static func bootstrapIfNeeded(defaults: UserDefaults = .standard) {
        guard !defaults.bool(forKey: bootstrappedKey) else { return }
        defaults.set(true, forKey: bootstrappedKey)
        let arcade = defaults.string(forKey: BlomixDailyKind.arcade.finishedDayKey)
        let five = defaults.string(forKey: BlomixDailyKind.five.finishedDayKey)
        if let arcade, arcade == five {
            defaults.set([arcade], forKey: daysKey)
        }
        refreshStreak(defaults: defaults)
    }

    /// Après le GO du 2e défi du jour `day`. Un jour déjà noté ne compte pas deux fois.
    static func noteChallengeFinished(kind: BlomixDailyKind, day: String, defaults: UserDefaults = .standard) {
        guard kind == .arcade || kind == .five else { return }
        let other: BlomixDailyKind = kind == .arcade ? .five : .arcade
        guard defaults.string(forKey: other.finishedDayKey) == day else { return }
        var days = completeDays(defaults: defaults)
        if days.insert(day).inserted {
            defaults.set(days.sorted(), forKey: daysKey)
        }
        refreshStreak(today: BlomixDailySeed.utcDayString(), defaults: defaults)
    }

    /// Recalcule la série. Le déblocage, une fois posé, ne revient pas en arrière.
    static func refreshStreak(
        today: String = BlomixDailySeed.utcDayString(),
        defaults: UserDefaults = .standard
    ) {
        let value = BlomixSuperUnlockMath.streak(completeDays: completeDays(defaults: defaults), today: today)
        defaults.set(value, forKey: streakKey)
        guard !defaults.bool(forKey: unlockedKey) else { return }
        if value >= BlomixSuperUnlockMath.requiredDays {
            defaults.set(true, forKey: unlockedKey)
            defaults.set(true, forKey: celebrateKey)
        }
    }

    /// Vrai une seule fois, au retour accueil qui suit le passage à débloqué.
    static func consumeCelebration(defaults: UserDefaults = .standard) -> Bool {
        guard defaults.bool(forKey: celebrateKey) else { return false }
        defaults.set(false, forKey: celebrateKey)
        return true
    }

    #if DEBUG
    static func debugForceUnlock(defaults: UserDefaults = .standard) {
        defaults.set(true, forKey: bootstrappedKey)
        defaults.set(BlomixSuperUnlockMath.requiredDays, forKey: streakKey)
        defaults.set(true, forKey: unlockedKey)
        defaults.set(true, forKey: celebrateKey)
    }

    static func debugReset(defaults: UserDefaults = .standard) {
        defaults.set(true, forKey: bootstrappedKey)
        defaults.set(0, forKey: streakKey)
        defaults.set(false, forKey: unlockedKey)
        defaults.set(false, forKey: celebrateKey)
        defaults.removeObject(forKey: daysKey)
    }
    #endif
}
