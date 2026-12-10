//
//  ScoreManager.swift
//  Blomix
//
//  Singleton centralisant l’authentification Game Center, l’envoi des scores
//  et la lecture optionnelle du meilleur score local (leaderboard App Store Connect).
//

import Foundation
@preconcurrency import GameKit
import StoreKit
import UIKit

/// Gestion Game Center pour les classements Solo / Zen / moyenne.
///
/// - Appelez **`authenticateOnLaunch(from:)`** une seule fois au démarrage (ex. `SceneDelegate` / `AppDelegate`).
/// - **`submitScore`** met toujours à jour le **backup UserDefaults** (Solo ou Zen), puis tente Game Center ;
///   hors ligne ou échec réseau → file d’attente **par leaderboard** (le score de la partie, pas le record déjà en ligne).
/// - **`recordGameScore`** met à jour la moyenne locale ; hors ligne la moyenne est resynchronisée à l’auth GC.
/// - Au succès d’auth / retour foreground : on n’envoie un record que s’il manque sur Game Center,
///   ou une partie en attente sous ce record. Rouvrir l’app ne recopie pas le record dans Aujourd’hui / Semaine.
/// - **`fetchLocalPlayerBestScore`** alimente la comparaison pour **`isNewPersonalBest`** (max local + GC si déjà chargé).
///   L’envoi de rattrapage est décidé ensuite par `BlomixRecordFlush` (pas à chaque ouverture).
/// - **`fetchLeaderboardTopScore`** / **`fetchLeaderboardField`** : n°1 + liste (top 100) pour la jauge HUD ; cache mémoire, **pas d’appel en partie**.
@MainActor
final class ScoreManager {
    // MARK: - Singleton

    static let shared = ScoreManager()

    /// Identifiant du leaderboard configuré dans App Store Connect (doit correspondre exactement).
    nonisolated static let mainLeaderboardID    = "BlomixMainScore_v3"
    /// Leaderboard « score moyen » (Most Recent Score dans App Store Connect).
    /// Toujours soumis, plus affiché : le total le remplace à l’écran.
    nonisolated static let averageLeaderboardID = "BlomixAverageScore_v1"
    /// Somme des parties Arcade terminées (y compris Défi Arcade). Game Center garde le max.
    nonisolated static let arcadeTotalLeaderboardID = "BlomixArcadeTotal_v1"

    /// Identifiants Toujours : le board monde, plus la zone du storefront si elle existe.
    /// L’Elo, la moyenne et les podiums ne sont pas régionalisés.
    /// Aujourd’hui et Semaine sont d’autres boards (`BlomixRecordBoards`), pas ces identifiants.
    nonisolated static func submissionIDs(worldID: String, zone: BlomixScoreZone) -> [String] {
        let regionalBoards: Set<String> = [
            mainLeaderboardID,
            fiveLeaderboardID,
            zenLeaderboardID,
            superLeaderboardID,
            arcadeTotalLeaderboardID
        ]
        guard zone != .world, regionalBoards.contains(worldID) else { return [worldID] }
        return [worldID, zone.boardID(worldID: worldID)]
    }
    /// Leaderboard dédié au mode Zen.
    nonisolated static let zenLeaderboardID     = "ZenMode"
    /// Cumul des points podium du Défi Arcade (`DailyWin_arc` / `dailywins_arc`).
    nonisolated static let dailyLeaderboardID   = BlomixDailyKind.arcade.leaderboardID
    /// Leaderboard dédié au mode Five.
    nonisolated static let fiveLeaderboardID    = "FiveMode"
    /// Meilleur score du Défi Super. Pas `ZenMode` : Super se joue comme un Zen sans y écrire.
    nonisolated static let superLeaderboardID   = "SuperMode"
    /// Cumul des points podium du Défi Five (`DailyWin_five` / `dailywin_five`).
    nonisolated static let fiveDailyLeaderboardID = BlomixDailyKind.five.leaderboardID
    /// Cumul des points podium du Défi Super (`dailywin_super`).
    nonisolated static let superDailyLeaderboardID = BlomixDailyKind.superDaily.leaderboardID

    private init() {
        migrateScoreVersionIfNeeded()
        refreshStorefrontZone()
        NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.syncScoresWithGameCenterIfPossible(reason: "did_become_active")
            }
        }
    }

    /// Réinitialise le meilleur score local si la version du scoring a changé (nouveau leaderboard, nouveau système de points).
    private func migrateScoreVersionIfNeeded() {
        let stored = UserDefaults.standard.integer(forKey: LocalPersistence.scoreVersionKey)
        guard stored < LocalPersistence.currentScoreVersion else { return }
        UserDefaults.standard.set(0, forKey: LocalPersistence.highScoreKey)
        UserDefaults.standard.set(0, forKey: LocalPersistence.pendingGCScoreKey)
        UserDefaults.standard.set(0, forKey: LocalPersistence.pendingZenGCScoreKey)
        UserDefaults.standard.set(LocalPersistence.currentScoreVersion, forKey: LocalPersistence.scoreVersionKey)
        print("[ScoreManager] Migration v\(LocalPersistence.currentScoreVersion) : meilleur score local remis à zéro.")
    }

    // MARK: - État

    /// Indique si le joueur local est authentifié auprès de Game Center (mis à jour après le flux `authenticateHandler`).
    private(set) var isAuthenticated = false

    /// Évite de réinstaller `GKLocalPlayer.local.authenticateHandler` (une seule configuration au lancement).
    private var didStartAuthentication = false

    /// Throttle des réconciliations fetch+upload (auth / foreground / fetch HUD).
    private var lastFullSyncAt: Date?
    private var lastForcedUploadAtByLeaderboard: [String: Date] = [:]
    private let fullSyncMinInterval: TimeInterval = 12
    private let forcedUploadMinInterval: TimeInterval = 45
    private var isSyncingBestScores = false

    /// Zone du storefront déjà lue. `.world` tant qu’on ne l’a pas, ou si le pays est hors carte.
    private var regionalSubmitZone: BlomixScoreZone = .world
    private var storefrontSettled = false
    private var storefrontFetchRunning = false
    /// Parties envoyées au monde avant que le pays App Store soit connu. On les renvoie
    /// telles quelles vers la zone, sans y recopier le record de toujours.
    private var scoresAwaitingZone: [String: Int] = [:]

    /// Le total local peut être plus petit que Game Center (réinstall, second appareil).
    /// Tant que la réconciliation n’a pas fini, on n’envoie pas une somme qui figerait le board.
    private var arcadeTotalBaselineReady = false
    private var arcadeTotalReconcileInFlight = false
    private var arcadeTotalAddedDuringReconcile = 0
    private var arcadeTotalCountAddedDuringReconcile = 0

    // MARK: - High-score local (backup UserDefaults)

    private enum LocalPersistence {
        static let highScoreKey      = "BlomixLocalHighScore"
        /// Meilleur score Zen enregistré localement (indépendant du record Solo).
        static let zenHighScoreKey   = "BlomixLocalZenHighScore"
        /// Meilleur score Solo hors ligne / échec GC — resoumis sur `mainLeaderboardID` à l’auth.
        static let pendingGCScoreKey = "BlomixPendingGCScore"
        /// Meilleur score Zen hors ligne / échec GC — resoumis sur `zenLeaderboardID` à l’auth.
        static let pendingZenGCScoreKey = "BlomixPendingZenGCScore"
        /// Meilleur score Five enregistré localement (indépendant d’Arcade / Zen).
        static let fiveHighScoreKey = "BlomixLocalFiveHighScore"
        /// Meilleur score Five hors ligne / échec GC — resoumis sur `fiveLeaderboardID` à l’auth.
        static let pendingFiveGCScoreKey = "BlomixPendingFiveGCScore"
        /// Meilleur score Défi Super (indépendant de Zen).
        static let superHighScoreKey = "BlomixLocalSuperHighScore"
        /// Meilleur score Super hors ligne / échec GC — resoumis sur `superLeaderboardID` à l’auth.
        static let pendingSuperGCScoreKey = "BlomixPendingSuperGCScore"
        /// Version du système de score. Incrémentée quand les scores ne sont plus comparables (nouveau leaderboard, nouveau système de points…).
        static let scoreVersionKey   = "BlomixScoreVersion"
        static let currentScoreVersion = 3   // v3 : nouveau leaderboard BlomixMainScore_v3 + nouveau système de points

        // ── Statistiques de moyenne (JAMAIS réinitialisées par la migration de version) ──
        /// Somme cumulée de tous les scores de parties solo complètes (de tout temps).
        static let avgTotalScoreKey  = "BlomixAvgTotalScore"
        /// Nombre de parties solo complètes enregistrées dans la moyenne.
        static let avgGameCountKey   = "BlomixAvgGameCount"
    }

    /// Meilleur score enregistré sur l’appareil (synchronisé avec `UserDefaults`, clé **BlomixLocalHighScore**).
    private var localHighScore: Int {
        get { UserDefaults.standard.integer(forKey: LocalPersistence.highScoreKey) }
        set { UserDefaults.standard.set(newValue, forKey: LocalPersistence.highScoreKey) }
    }

    /// Meilleur score Zen enregistré sur l'appareil, indépendant du record Solo.
    private var localZenHighScore: Int {
        get { UserDefaults.standard.integer(forKey: LocalPersistence.zenHighScoreKey) }
        set { UserDefaults.standard.set(newValue, forKey: LocalPersistence.zenHighScoreKey) }
    }

    /// Meilleur score Five enregistré sur l'appareil, indépendant d’Arcade / Zen.
    private var localFiveHighScore: Int {
        get { UserDefaults.standard.integer(forKey: LocalPersistence.fiveHighScoreKey) }
        set { UserDefaults.standard.set(newValue, forKey: LocalPersistence.fiveHighScoreKey) }
    }

    /// Met à jour le high-score Solo **disque** uniquement si `score` est strictement supérieur à la valeur actuelle.
    /// En cas de nouveau record, aligne aussi le pending GC (évite local haut / pending 0 après migration ou clear anticipé).
    @discardableResult
    func updateLocalHighScoreIfBetter(_ score: Int) -> Bool {
        guard score > localHighScore else {
            print("[ScoreManager] Backup local : score \(score) ne dépasse pas le record \(localHighScore) — aucune écriture.")
            return false
        }
        localHighScore = score
        savePendingGCScore(score, leaderboardID: ScoreManager.mainLeaderboardID)
        print("[ScoreManager] Backup local (UserDefaults) mis à jour : nouveau record = \(score).")
        return true
    }

    /// Met à jour le high-score Zen **disque** uniquement si `score` est strictement supérieur à la valeur actuelle.
    /// En cas de nouveau record, aligne aussi le pending GC Zen.
    @discardableResult
    func updateLocalZenHighScoreIfBetter(_ score: Int) -> Bool {
        guard score > localZenHighScore else { return false }
        localZenHighScore = score
        savePendingGCScore(score, leaderboardID: ScoreManager.zenLeaderboardID)
        print("[ScoreManager] Backup Zen local mis à jour : nouveau record Zen = \(score).")
        return true
    }

    /// Retourne le meilleur score Solo persisté localement (0 si aucune partie enregistrée).
    func getLocalHighScore() -> Int { localHighScore }

    /// Retourne le meilleur score Zen persisté localement (0 si aucune partie enregistrée).
    func getLocalZenHighScore() -> Int { localZenHighScore }

    /// Met à jour le high-score Five **disque** uniquement si `score` est strictement supérieur.
    @discardableResult
    func updateLocalFiveHighScoreIfBetter(_ score: Int) -> Bool {
        guard score > localFiveHighScore else { return false }
        localFiveHighScore = score
        savePendingGCScore(score, leaderboardID: ScoreManager.fiveLeaderboardID)
        print("[ScoreManager] Backup Five local mis à jour : nouveau record Five = \(score).")
        return true
    }

    /// Retourne le meilleur score Five persisté localement (0 si aucune partie enregistrée).
    func getLocalFiveHighScore() -> Int { localFiveHighScore }

    /// Meilleur score Défi Super enregistré sur l'appareil. Jamais le record Zen.
    private var localSuperHighScore: Int {
        get { UserDefaults.standard.integer(forKey: LocalPersistence.superHighScoreKey) }
        set { UserDefaults.standard.set(newValue, forKey: LocalPersistence.superHighScoreKey) }
    }

    /// Met à jour le high-score Super **disque** uniquement si `score` est strictement supérieur.
    @discardableResult
    func updateLocalSuperHighScoreIfBetter(_ score: Int) -> Bool {
        guard score > localSuperHighScore else { return false }
        localSuperHighScore = score
        savePendingGCScore(score, leaderboardID: ScoreManager.superLeaderboardID)
        print("[ScoreManager] Backup Super local mis à jour : nouveau record Super = \(score).")
        return true
    }

    /// Retourne le meilleur score Défi Super persisté localement (0 si aucune partie enregistrée).
    func getLocalSuperHighScore() -> Int { localSuperHighScore }

    // MARK: - Référence Game Center (pour comparaisons « record personnel »)

    /// `true` après au moins un **`fetchLocalPlayerBestScore`** réussi (même si le joueur n’a pas encore d’entrée → score 0 côté GC).
    private var hasFetchedGameCenterPersonalBest = false

    /// Dernier meilleur score **Game Center** connu (0 = fetch OK mais aucune entrée sur le classement).
    private var cachedGameCenterPersonalBest: Int = 0

    /// Mémorise le résultat d’un chargement Game Center pour alimenter **`isNewPersonalBest`**.
    private func recordGameCenterPersonalBestFromFetch(_ best: Int?, leaderboardID: String = ScoreManager.mainLeaderboardID) {
        if leaderboardID == ScoreManager.zenLeaderboardID {
            hasFetchedGameCenterZenPersonalBest = true
            cachedGameCenterZenPersonalBest = best ?? 0
        } else if leaderboardID == ScoreManager.fiveLeaderboardID {
            hasFetchedGameCenterFivePersonalBest = true
            cachedGameCenterFivePersonalBest = best ?? 0
        } else if leaderboardID == ScoreManager.superLeaderboardID {
            hasFetchedGameCenterSuperPersonalBest = true
            cachedGameCenterSuperPersonalBest = best ?? 0
        } else if leaderboardID == ScoreManager.mainLeaderboardID {
            hasFetchedGameCenterPersonalBest = true
            cachedGameCenterPersonalBest = best ?? 0
        }
    }

    /// Indique si `score` bat le **meilleur connu** : max entre le backup local et, si déjà chargé, le meilleur score Game Center.
    func isNewPersonalBest(_ score: Int) -> Bool {
        let local = getLocalHighScore()
        let reference: Int
        if hasFetchedGameCenterPersonalBest {
            reference = max(local, cachedGameCenterPersonalBest)
        } else {
            reference = local
        }
        return score > reference
    }

    // ── Cache Game Center Zen (symétrique du cache Solo) ───────────────────────
    private var hasFetchedGameCenterZenPersonalBest = false
    private var cachedGameCenterZenPersonalBest: Int = 0

    /// Indique si `score` bat le **meilleur Zen connu** : max entre backup local et cache GC Zen (si chargé).
    func isNewZenPersonalBest(_ score: Int) -> Bool {
        let local = getLocalZenHighScore()
        let reference = hasFetchedGameCenterZenPersonalBest
            ? max(local, cachedGameCenterZenPersonalBest)
            : local
        return score > reference
    }

    // ── Cache Game Center Five (symétrique Zen) ────────────────────────────────
    private var hasFetchedGameCenterFivePersonalBest = false
    private var cachedGameCenterFivePersonalBest: Int = 0

    func isNewFivePersonalBest(_ score: Int) -> Bool {
        let local = getLocalFiveHighScore()
        let reference = hasFetchedGameCenterFivePersonalBest
            ? max(local, cachedGameCenterFivePersonalBest)
            : local
        return score > reference
    }

    // ── Cache Game Center Super (indépendant de Zen) ───────────────────────────
    private var hasFetchedGameCenterSuperPersonalBest = false
    private var cachedGameCenterSuperPersonalBest: Int = 0

    func isNewSuperPersonalBest(_ score: Int) -> Bool {
        let local = getLocalSuperHighScore()
        let reference = hasFetchedGameCenterSuperPersonalBest
            ? max(local, cachedGameCenterSuperPersonalBest)
            : local
        return score > reference
    }

    // MARK: - Authentification

    /// Lance le flux d’authentification Game Center **une seule fois** pour la durée de vie du processus.
    ///
    /// GameKit peut fournir un `UIViewController` à présenter (connexion / création de compte). Les rappels
    /// du handler peuvent arriver hors thread principal : tout est republié sur le **main actor**.
    ///
    /// - Parameter viewController: Contrôleur racine utilisé pour présenter la feuille Game Center si nécessaire.
    func authenticateOnLaunch(from viewController: UIViewController) {
        guard !didStartAuthentication else { return }
        didStartAuthentication = true

        GKLocalPlayer.local.authenticateHandler = { [weak self, weak viewController] gcAuthViewController, error in
            Task { @MainActor in
                guard let self else { return }

                guard let viewController else {
                    print("[ScoreManager] Authentification : UIViewController indisponible (déréférencé).")
                    self.isAuthenticated = false
                    NotificationCenter.default.post(name: .blomixGameCenterAuthDidChange, object: nil)
                    return
                }

                if let gcAuthViewController {
                    print("[ScoreManager] Présentation de l’interface d’authentification Game Center.")
                    viewController.present(gcAuthViewController, animated: true)
                    return
                }

                if let error {
                    print("[ScoreManager] Échec d’authentification Game Center : \(error.localizedDescription)")
                    self.isAuthenticated = false
                    NotificationCenter.default.post(name: .blomixGameCenterAuthDidChange, object: nil)
                    return
                }

                self.isAuthenticated = GKLocalPlayer.local.isAuthenticated
                let name = GKLocalPlayer.local.displayName
                print("[ScoreManager] Authentification terminée. isAuthenticated=\(self.isAuthenticated), displayName=\(name)")
                NotificationCenter.default.post(name: .blomixGameCenterAuthDidChange, object: nil)
                if self.isAuthenticated {
                    self.syncScoresWithGameCenterIfPossible(reason: "auth_success")
                    // Identité + Elo PvP (Local hors ligne).
                    BlomixEloManager.shared.persistLocalGameIdentityFromGameCenter()
                    BlomixEloManager.shared.flushPendingEloIfNeeded()
                    // Rafraîchit aussi le cache Elo local depuis GC quand possible.
                    Task { @MainActor in
                        _ = try? await BlomixEloManager.shared.fetchLocalPlayerProfile()
                    }
                }
            }
        }
    }

    // MARK: - Scores en attente (hors ligne → synchro GC à la reconnexion)

    /// Clé UserDefaults du pending pour un leaderboard best-score (Solo ou Zen).
    private func pendingKey(forLeaderboardID leaderboardID: String) -> String? {
        if leaderboardID == ScoreManager.zenLeaderboardID {
            return LocalPersistence.pendingZenGCScoreKey
        }
        if leaderboardID == ScoreManager.fiveLeaderboardID {
            return LocalPersistence.pendingFiveGCScoreKey
        }
        if leaderboardID == ScoreManager.superLeaderboardID {
            return LocalPersistence.pendingSuperGCScoreKey
        }
        if leaderboardID == ScoreManager.mainLeaderboardID {
            return LocalPersistence.pendingGCScoreKey
        }
        // Autres leaderboards (moyenne, Elo, carrière défi…) : pas de file « best score » ici.
        return nil
    }

    private func localHighScore(forLeaderboardID leaderboardID: String) -> Int {
        if leaderboardID == ScoreManager.zenLeaderboardID { return getLocalZenHighScore() }
        if leaderboardID == ScoreManager.fiveLeaderboardID { return getLocalFiveHighScore() }
        if leaderboardID == ScoreManager.superLeaderboardID { return getLocalSuperHighScore() }
        if leaderboardID == ScoreManager.mainLeaderboardID { return getLocalHighScore() }
        return 0
    }

    /// Dernier best GC connu pour ce board, ou 0 s’il n’a pas encore été chargé.
    /// Un board inconnu ne relit pas le cache Arcade.
    private func cachedPersonalBest(forLeaderboardID leaderboardID: String) -> Int {
        if leaderboardID == ScoreManager.zenLeaderboardID {
            return hasFetchedGameCenterZenPersonalBest ? cachedGameCenterZenPersonalBest : 0
        }
        if leaderboardID == ScoreManager.fiveLeaderboardID {
            return hasFetchedGameCenterFivePersonalBest ? cachedGameCenterFivePersonalBest : 0
        }
        if leaderboardID == ScoreManager.superLeaderboardID {
            return hasFetchedGameCenterSuperPersonalBest ? cachedGameCenterSuperPersonalBest : 0
        }
        if leaderboardID == ScoreManager.mainLeaderboardID {
            return hasFetchedGameCenterPersonalBest ? cachedGameCenterPersonalBest : 0
        }
        return 0
    }

    private func pendingScore(forLeaderboardID leaderboardID: String) -> Int {
        guard let key = pendingKey(forLeaderboardID: leaderboardID) else { return 0 }
        return max(0, UserDefaults.standard.integer(forKey: key))
    }

    /// Mémorise `score` pour le leaderboard donné. Ne conserve que le **meilleur** score par file (Solo / Zen séparés).
    private func savePendingGCScore(_ score: Int, leaderboardID: String) {
        guard score > 0, let key = pendingKey(forLeaderboardID: leaderboardID) else { return }
        let current = UserDefaults.standard.integer(forKey: key)
        guard score > current else { return }
        UserDefaults.standard.set(score, forKey: key)
        print("[ScoreManager] Score \(score) mis en attente pour « \(leaderboardID) » (hors ligne / échec GC).")
    }

    private func clearPendingGCScore(leaderboardID: String) {
        guard let key = pendingKey(forLeaderboardID: leaderboardID) else { return }
        UserDefaults.standard.removeObject(forKey: key)
    }

    /// Après un submit **réussi** sur un leaderboard Best Score : GC a au moins `score`.
    /// On efface le pending s’il est ≤ score (dette couverte). On ne recrée **pas** une dette
    /// juste parce que le local est plus haut — la réconciliation fetch s’en charge si GC < local.
    private func clearPendingAfterSuccessfulSubmit(score: Int, leaderboardID: String) {
        let pending = pendingScore(forLeaderboardID: leaderboardID)
        guard pending > 0 else { return }
        if pending <= score {
            clearPendingGCScore(leaderboardID: leaderboardID)
            print("[ScoreManager] Pending « \(leaderboardID) » effacé après submit OK (\(score) ≥ pending \(pending)).")
        }
    }

    /// Point d’entrée public : auth, foreground, ou appel manuel.
    /// Une partie en attente sous le record part tout de suite. Le record lui-même
    /// n’est renvoyé qu’après lecture, s’il manque sur Game Center.
    func syncScoresWithGameCenterIfPossible(reason: String) {
        // Aligne l’état app sur GameKit (ex. réseau revenu sans rejouer le handler).
        let gkOK = GKLocalPlayer.local.isAuthenticated
        if gkOK != isAuthenticated {
            isAuthenticated = gkOK
            NotificationCenter.default.post(name: .blomixGameCenterAuthDidChange, object: nil)
        }
        if !UserDefaults.standard.bool(forKey: "blomix_super_mode_best_seeded") {
            Task { @MainActor in
                await BlomixDailyChallenge.superDaily.seedSuperModeBestIfNeeded()
            }
        }
        guard isAuthenticated else { return }

        refreshStorefrontZone()
        if let last = lastFullSyncAt, Date().timeIntervalSince(last) < fullSyncMinInterval {
            // Toujours tenter un flush « best local » léger (pas de fetch) même sous throttle court.
            flushUnsentScoreBelowRecord(reason: "\(reason)_throttled_flush")
            submitArcadeTotalIfBaselineReady()
            return
        }
        lastFullSyncAt = Date()
        flushUnsentScoreBelowRecord(reason: reason)
        flushLocalAverageToGCIfNeeded()
        reconcileArcadeTotalIfNeeded()
        reconcileLocalHighScoresWithGameCenter(reason: reason)
        prefetchScoreRaceFields()
    }

    /// Relit le pays de l’App Store. Les scores déjà envoyés ne changent pas de zone.
    private func refreshStorefrontZone() {
        guard !storefrontFetchRunning else { return }
        storefrontFetchRunning = true
        Task { @MainActor in
            let code = await BlomixStorefrontCountry.currentCode()
            self.storefrontFetchRunning = false
            guard let code else { return }
            let zone = BlomixScoreZone.zone(forStorefrontCode: code) ?? .world
            let changed = !self.storefrontSettled || zone != self.regionalSubmitZone
            self.regionalSubmitZone = zone
            self.storefrontSettled = true
            print("[ScoreManager] Storefront \(code) → \(zone.rawValue).")
            guard self.isAuthenticated else { return }
            if changed, zone != .world {
                let replay = self.scoresAwaitingZone
                self.scoresAwaitingZone.removeAll()
                for (leaderboardID, score) in replay where score > 0 {
                    let ids = BlomixRecordBoards.zoneReplayIDs(worldID: leaderboardID, zone: zone)
                    self.transmit(score: score, leaderboardIDs: ids, completion: nil)
                }
            } else if changed {
                self.scoresAwaitingZone.removeAll()
            }
            self.migrateZoneRecordsIfNeeded()
            if changed {
                self.submitArcadeTotalIfBaselineReady()
            }
        }
    }

    /// Pousse une partie en attente **sous** le record local. Le record lui-même attend
    /// la lecture Game Center : le renvoyer remplirait Aujourd’hui et Semaine avec Toujours.
    private func flushUnsentScoreBelowRecord(reason: String) {
        guard isAuthenticated else { return }
        for leaderboardID in [ScoreManager.mainLeaderboardID, ScoreManager.zenLeaderboardID, ScoreManager.fiveLeaderboardID, ScoreManager.superLeaderboardID] {
            let pending = pendingScore(forLeaderboardID: leaderboardID)
            let local = localHighScore(forLeaderboardID: leaderboardID)
            guard pending > 0, pending < local else { continue }
            print("[ScoreManager] Sync GC (\(reason)) — partie en attente \(pending) → « \(leaderboardID) » (record local \(local)).")
            submitScore(pending, leaderboardID: leaderboardID, completion: nil)
        }
    }

    /// Lit le record Game Center, puis envoie seulement ce qui manque vraiment.
    private func reconcileLocalHighScoresWithGameCenter(reason: String) {
        guard isAuthenticated, !isSyncingBestScores else { return }
        isSyncingBestScores = true
        let group = DispatchGroup()
        for leaderboardID in [ScoreManager.mainLeaderboardID, ScoreManager.zenLeaderboardID, ScoreManager.fiveLeaderboardID, ScoreManager.superLeaderboardID] {
            let local = localHighScore(forLeaderboardID: leaderboardID)
            let pending = pendingScore(forLeaderboardID: leaderboardID)
            guard local > 0 || pending > 0 else { continue }
            group.enter()
            fetchLocalPlayerBestScore(leaderboardID: leaderboardID) { [weak self] result in
                defer { group.leave() }
                guard let self else { return }
                guard case .success(let best) = result else { return }
                self.applyRecordFlush(
                    leaderboardID: leaderboardID,
                    remote: best ?? 0,
                    reason: reason
                )
            }
        }
        group.notify(queue: .main) { [weak self] in
            self?.isSyncingBestScores = false
        }
    }

    /// Envoie le score décidé par `BlomixRecordFlush`, ou efface un pending qui est déjà le record en ligne.
    private func applyRecordFlush(leaderboardID: String, remote: Int, reason: String) {
        let local = localHighScore(forLeaderboardID: leaderboardID)
        let pending = pendingScore(forLeaderboardID: leaderboardID)
        guard let score = BlomixRecordFlush.scoreToSubmit(local: local, pending: pending, remote: remote) else {
            if pending > 0 {
                clearPendingGCScore(leaderboardID: leaderboardID)
                print("[ScoreManager] Pending « \(leaderboardID) » effacé : Game Center a déjà \(remote).")
            }
            return
        }
        if let last = lastForcedUploadAtByLeaderboard[leaderboardID],
           Date().timeIntervalSince(last) < forcedUploadMinInterval {
            return
        }
        lastForcedUploadAtByLeaderboard[leaderboardID] = Date()
        print("[ScoreManager] Réconciliation (\(reason)) envoie \(score) sur « \(leaderboardID) » (local \(local), pending \(pending), GC \(remote)).")
        submitScore(score, leaderboardID: leaderboardID, completion: nil)
    }

    /// Resynchronise le leaderboard moyenne depuis les stats locales (toujours exactes hors ligne).
    private func flushLocalAverageToGCIfNeeded() {
        let count = localGameCount()
        guard count > 0 else { return }
        let average = localAverageScore()
        print("[ScoreManager] Reconnexion GC — resync moyenne locale \(average) (\(count) partie(s)).")
        submitAverageScoreToGC(average, gameCount: count)
    }

    // MARK: - Moyenne des scores (leaderboard BlomixAverageScore_v1)

    /// Enregistre le score d'une partie solo complète, recalcule la moyenne et la soumet à Game Center.
    ///
    /// Les clés UserDefaults utilisées (`BlomixAvgTotalScore` / `BlomixAvgGameCount`) ne sont jamais
    /// effacées par `migrateScoreVersionIfNeeded()` — elles survivent à toutes les mises à jour de l'app.
    /// Hors ligne : la moyenne locale est à jour ; le push GC a lieu au prochain succès d’auth (`flushLocalAverageToGCIfNeeded`).
    ///
    /// - Parameter score: Score final de la partie (ignoré s'il est ≤ 0).
    func recordGameScore(_ score: Int) {
        guard score > 0 else { return }
        let ud = UserDefaults.standard
        let total = max(0, ud.integer(forKey: LocalPersistence.avgTotalScoreKey)) + score
        let count = max(0, ud.integer(forKey: LocalPersistence.avgGameCountKey)) + 1
        ud.set(total, forKey: LocalPersistence.avgTotalScoreKey)
        ud.set(count, forKey: LocalPersistence.avgGameCountKey)
        let average = total / count   // entier, arrondi vers le bas
        print("[ScoreManager] Moyenne mise à jour : \(total) / \(count) = \(average) pts (après \(count) partie(s)).")
        // Soumission directe vers le leaderboard dédié — on ne passe PAS par submitScore()
        // pour ne pas risquer de modifier le high score local (updateLocalHighScoreIfBetter).
        // Le nombre de parties est stocké dans le champ `context` (Int64) pour être
        // visible sur le classement par tous les joueurs.
        submitAverageScoreToGC(average, gameCount: count)
        if arcadeTotalReconcileInFlight {
            arcadeTotalAddedDuringReconcile += score
            arcadeTotalCountAddedDuringReconcile += 1
        }
        submitArcadeTotalIfBaselineReady()
    }

    private func submitArcadeTotalIfBaselineReady() {
        guard arcadeTotalBaselineReady, !arcadeTotalReconcileInFlight else { return }
        let total = max(0, UserDefaults.standard.integer(forKey: LocalPersistence.avgTotalScoreKey))
        let count = localGameCount()
        guard total > 0, count > 0 else { return }
        submitArcadeTotalToGC(total, gameCount: count)
    }

    private func submitArcadeTotalToGC(_ total: Int, gameCount: Int) {
        guard total > 0, gameCount > 0, isAuthenticated else { return }
        let ids = ScoreManager.submissionIDs(worldID: ScoreManager.arcadeTotalLeaderboardID, zone: regionalSubmitZone)
        GKLeaderboard.submitScore(
            total,
            context: gameCount,
            player: GKLocalPlayer.local,
            leaderboardIDs: ids
        ) { error in
            DispatchQueue.main.async {
                if let error {
                    print("[ScoreManager] Erreur soumission total Arcade : \(error.localizedDescription) — retry au prochain auth.")
                } else {
                    print("[ScoreManager] Total Arcade \(total) soumis sur \(ids.joined(separator: ", ")) (context=\(gameCount)).")
                }
            }
        }
    }

    /// Adopte un total Game Center plus haut avant d’ajouter les parties jouées pendant la lecture.
    private func reconcileArcadeTotalIfNeeded() {
        guard isAuthenticated, !arcadeTotalReconcileInFlight else { return }
        arcadeTotalReconcileInFlight = true
        arcadeTotalAddedDuringReconcile = 0
        arcadeTotalCountAddedDuringReconcile = 0
        Task { @MainActor in
            let average = await self.fetchLocalScoreContext(leaderboardID: ScoreManager.averageLeaderboardID)
            let remote = await self.fetchLocalScoreContext(leaderboardID: ScoreManager.arcadeTotalLeaderboardID)
            self.finishArcadeTotalReconcile(average: average, remote: remote)
        }
    }

    private enum LocalEntryRead: Sendable, Equatable {
        case entry(score: Int, context: Int)
        case empty
        case failed
    }

    private func fetchLocalScoreContext(leaderboardID: String) async -> LocalEntryRead {
        await withCheckedContinuation { continuation in
            GKLeaderboard.loadLeaderboards(IDs: [leaderboardID]) { boards, error in
                if error != nil {
                    continuation.resume(returning: .failed)
                    return
                }
                guard let board = boards?.first else {
                    continuation.resume(returning: .empty)
                    return
                }
                board.loadEntries(
                    for: .global,
                    timeScope: .allTime,
                    range: NSRange(location: 1, length: 1)
                ) { local, _, _, entryError in
                    if entryError != nil {
                        continuation.resume(returning: .failed)
                        return
                    }
                    if let local {
                        continuation.resume(returning: .entry(score: Int(local.score), context: Int(local.context)))
                    } else {
                        continuation.resume(returning: .empty)
                    }
                }
            }
        }
    }

    private func finishArcadeTotalReconcile(average: LocalEntryRead, remote: LocalEntryRead) {
        let addedScore = arcadeTotalAddedDuringReconcile
        let addedCount = arcadeTotalCountAddedDuringReconcile
        arcadeTotalAddedDuringReconcile = 0
        arcadeTotalCountAddedDuringReconcile = 0
        arcadeTotalReconcileInFlight = false

        if remote == LocalEntryRead.failed {
            if arcadeTotalBaselineReady {
                submitArcadeTotalIfBaselineReady()
            }
            return
        }

        let liveTotal = max(0, UserDefaults.standard.integer(forKey: LocalPersistence.avgTotalScoreKey))
        let liveCount = localGameCount()
        let baseTotal = max(0, liveTotal - addedScore)
        let baseCount = max(0, liveCount - addedCount)
        if baseTotal == 0, baseCount == 0, average == LocalEntryRead.failed, remote == LocalEntryRead.empty {
            return
        }

        let averageScore: Int?
        let averageContext: Int?
        if case .entry(let score, let context) = average, context > 0 {
            averageScore = score
            averageContext = context
        } else {
            averageScore = nil
            averageContext = nil
        }
        let remoteTotal: Int?
        let remoteContext: Int?
        if case .entry(let score, let context) = remote {
            remoteTotal = score
            remoteContext = context > 0 ? context : nil
        } else {
            remoteTotal = nil
            remoteContext = nil
        }

        let merged = BlomixArcadeTotalMerge.merging(
            liveTotal: liveTotal,
            liveCount: liveCount,
            addedScore: addedScore,
            addedCount: addedCount,
            averageScore: averageScore,
            averageContext: averageContext,
            remoteTotal: remoteTotal,
            remoteContext: remoteContext
        )
        let ud = UserDefaults.standard
        if merged.total != liveTotal {
            ud.set(merged.total, forKey: LocalPersistence.avgTotalScoreKey)
        }
        if merged.count != liveCount {
            ud.set(merged.count, forKey: LocalPersistence.avgGameCountKey)
        }
        if merged.total != liveTotal || merged.count != liveCount, merged.count > 0 {
            submitAverageScoreToGC(merged.total / merged.count, gameCount: merged.count)
        }
        arcadeTotalBaselineReady = true
        submitArcadeTotalIfBaselineReady()
    }

    private func submitAverageScoreToGC(_ average: Int, gameCount: Int) {
        guard gameCount > 0, average >= 0 else { return }
        guard isAuthenticated else {
            // Pas de file séparée : la source de vérité est locale ; flush à l’auth.
            print("[ScoreManager] submitAverageScoreToGC(\(average), games=\(gameCount)) : GC non dispo — moyenne locale conservée, resync à l’auth.")
            return
        }
        GKLeaderboard.submitScore(
            average,
            context: gameCount,
            player: GKLocalPlayer.local,
            leaderboardIDs: [ScoreManager.averageLeaderboardID]
        ) { error in
            DispatchQueue.main.async {
                if let error {
                    // Prochaine auth resoumettra la moyenne locale courante.
                    print("[ScoreManager] Erreur soumission moyenne : \(error.localizedDescription) — retry au prochain auth.")
                } else {
                    print("[ScoreManager] Moyenne \(average) soumise avec succès sur « \(ScoreManager.averageLeaderboardID) » (context=\(gameCount)).")
                }
            }
        }
    }

    /// Retourne la moyenne locale actuelle (0 si aucune partie enregistrée). Lecture seule, sans appel réseau.
    func localAverageScore() -> Int {
        let ud = UserDefaults.standard
        let total = max(0, ud.integer(forKey: LocalPersistence.avgTotalScoreKey))
        let count = max(0, ud.integer(forKey: LocalPersistence.avgGameCountKey))
        guard count > 0 else { return 0 }
        return total / count
    }

    /// Nombre de parties enregistrées dans la moyenne locale (0 si aucune). Utilisé comme fallback
    /// dans le classement quand `entry.context` vaut 0 (entrée soumise avant l'ajout du context).
    func localGameCount() -> Int {
        max(0, UserDefaults.standard.integer(forKey: LocalPersistence.avgGameCountKey))
    }

    // MARK: - Soumission de score

    /// Envoie un score entier au leaderboard **BlomigMainScore_v2** (ou un autre ID si vous le surchargez).
    ///
    /// Utilise l’API moderne `GKLeaderboard.submitScore(_:context:player:leaderboardIDs:completionHandler:)`.
    ///
    /// - Parameters:
    ///   - score: Valeur publiée sur le classement (entier positif attendu par Game Center).
    ///   - leaderboardID: Identifiant App Store Connect du leaderboard.
    ///   - context: Métadonnée entière optionnelle associée au score (0 par défaut).
    ///   - completion: Appelé sur le **main thread** ; `nil` si vous n’avez pas besoin de retour.
    func submitScore(
        _ score: Int,
        leaderboardID: String = ScoreManager.mainLeaderboardID,
        context: Int = 0,
        completion: (@Sendable @MainActor (Result<Void, Error>) -> Void)? = nil
    ) {
        // Backup disque **toujours** tenté en premier (hors ligne, échec réseau Game Center, ou joueur non connecté).
        // Nouveau record local → pending aligné (via updateLocal*).
        let isZen = (leaderboardID == ScoreManager.zenLeaderboardID)
        let isFive = (leaderboardID == ScoreManager.fiveLeaderboardID)
        let isSuper = (leaderboardID == ScoreManager.superLeaderboardID)
        let isBestScoreBoard = isZen || isFive || isSuper || leaderboardID == ScoreManager.mainLeaderboardID
        if isZen {
            _ = updateLocalZenHighScoreIfBetter(score)
        } else if isFive {
            _ = updateLocalFiveHighScoreIfBetter(score)
        } else if isSuper {
            _ = updateLocalSuperHighScoreIfBetter(score)
        } else if leaderboardID == ScoreManager.mainLeaderboardID {
            _ = updateLocalHighScoreIfBetter(score)
        }

        guard isAuthenticated else {
            // Hors ligne : dette = max(score de la partie, hiscore local) pour ne jamais perdre un PB local.
            if isBestScoreBoard {
                savePendingGCScore(score, leaderboardID: leaderboardID)
            }
            let localBackup = localHighScore(forLeaderboardID: leaderboardID)
            let error = NSError(
                domain: "ScoreManager",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Joueur non authentifié : impossible d’envoyer le score."]
            )
            print("[ScoreManager] submitScore(\(score), \(leaderboardID)) : GC non dispo. Backup local = \(localBackup).")
            completion?(.failure(error))
            return
        }

        if isBestScoreBoard, !storefrontSettled {
            let previous = scoresAwaitingZone[leaderboardID] ?? 0
            if score > previous {
                scoresAwaitingZone[leaderboardID] = score
            }
        }

        let zoneForSubmit = storefrontSettled ? regionalSubmitZone : .world
        let allTimeIDs = ScoreManager.submissionIDs(worldID: leaderboardID, zone: zoneForSubmit)
        let periodIDs = BlomixRecordBoards.periodIDs(worldID: leaderboardID, zone: zoneForSubmit)
        print("[ScoreManager] Soumission du score \(score) vers \(allTimeIDs.joined(separator: ", "))…")

        transmit(score: score, leaderboardIDs: allTimeIDs, context: context) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                if isBestScoreBoard {
                    self.savePendingGCScore(score, leaderboardID: leaderboardID)
                }
                let localBackup = self.localHighScore(forLeaderboardID: leaderboardID)
                print("[ScoreManager] Erreur submitScore \(leaderboardID): \(error.localizedDescription) — backup local = \(localBackup).")
                completion?(.failure(error))
            case .success:
                print("[ScoreManager] Score \(score) soumis avec succès sur « \(leaderboardID) ».")
                if isBestScoreBoard {
                    self.clearPendingAfterSuccessfulSubmit(score: score, leaderboardID: leaderboardID)
                    let prev = self.cachedPersonalBest(forLeaderboardID: leaderboardID)
                    self.recordGameCenterPersonalBestFromFetch(max(prev, score), leaderboardID: leaderboardID)
                    if !periodIDs.isEmpty {
                        self.transmit(score: score, leaderboardIDs: periodIDs, context: context, completion: nil)
                    }
                }
                completion?(.success(()))
            }
        }
    }

    /// Envoie un score vers des boards précis. Ne touche ni au record local, ni au pending.
    private func transmit(
        score: Int,
        leaderboardIDs: [String],
        context: Int = 0,
        completion: (@Sendable @MainActor (Result<Void, Error>) -> Void)? = nil
    ) {
        guard score > 0, !leaderboardIDs.isEmpty else {
            completion?(.success(()))
            return
        }
        guard isAuthenticated else {
            let error = NSError(
                domain: "ScoreManager",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Joueur non authentifié : impossible d’envoyer le score."]
            )
            completion?(.failure(error))
            return
        }
        GKLeaderboard.submitScore(
            score,
            context: context,
            player: GKLocalPlayer.local,
            leaderboardIDs: leaderboardIDs
        ) { error in
            Task { @MainActor in
                if let error {
                    print("[ScoreManager] Échec envoi \(score) vers \(leaderboardIDs.joined(separator: ", ")): \(error.localizedDescription)")
                    completion?(.failure(error))
                } else {
                    print("[ScoreManager] Envoi \(score) ok vers \(leaderboardIDs.joined(separator: ", ")).")
                    completion?(.success(()))
                }
            }
        }
    }

    /// Copie le record de toujours vers la zone lue, une fois par zone. Pas vers Aujourd’hui / Semaine,
    /// et pas une seconde fois vers le board monde (déjà rempli).
    private func migrateZoneRecordsIfNeeded() {
        guard isAuthenticated, storefrontSettled, regionalSubmitZone != .world else { return }
        let zone = regionalSubmitZone
        for leaderboardID in [ScoreManager.mainLeaderboardID, ScoreManager.zenLeaderboardID, ScoreManager.fiveLeaderboardID, ScoreManager.superLeaderboardID] {
            let local = localHighScore(forLeaderboardID: leaderboardID)
            guard local > 0 else { continue }
            let key = "BlomixZoneRecordMigrated_v1.\(leaderboardID).\(zone.rawValue)"
            guard !UserDefaults.standard.bool(forKey: key) else { continue }
            let ids = BlomixRecordBoards.zoneHistoryIDs(worldID: leaderboardID, zone: zone)
            guard !ids.isEmpty else { continue }
            transmit(score: local, leaderboardIDs: ids) { result in
                guard case .success = result else { return }
                UserDefaults.standard.set(true, forKey: key)
                print("[ScoreManager] Record \(local) copié vers \(ids.joined(separator: ", ")).")
            }
        }
    }

    // MARK: - Lecture du meilleur score local

    /// Charge le classement puis récupère l’entrée **du joueur local** (meilleur score all-time, portée globale).
    ///
    /// - Parameters:
    ///   - leaderboardID: Identifiant du leaderboard.
    ///   - completion: Appelé sur le **main thread** avec `.success(nil)` si le joueur n’a encore aucune entrée.
    func fetchLocalPlayerBestScore(
        leaderboardID: String = ScoreManager.mainLeaderboardID,
        completion: @escaping @Sendable @MainActor (Result<Int?, Error>) -> Void
    ) {
        guard isAuthenticated else {
            let error = NSError(
                domain: "ScoreManager",
                code: 2,
                userInfo: [NSLocalizedDescriptionKey: "Joueur non authentifié : impossible de charger le classement."]
            )
            print("[ScoreManager] fetchLocalPlayerBestScore annulé : non authentifié.")
            completion(.failure(error))
            return
        }

        print("[ScoreManager] Chargement du leaderboard « \(leaderboardID) » pour le meilleur score local…")

        // Les callbacks GameKit sont `@Sendable` : ne pas faire traverser `GKLeaderboard` / `GKLeaderboard.Entry` vers une autre file ;
        // on extrait des `Int?` / erreurs sur la file du callback, puis on repasse sur le MainActor avec ces types `Sendable`.
        GKLeaderboard.loadLeaderboards(IDs: [leaderboardID]) { leaderboards, loadError in
            if let loadError {
                Task { @MainActor in
                    print("[ScoreManager] Erreur loadLeaderboards : \(loadError.localizedDescription)")
                    completion(.failure(loadError))
                }
                return
            }

            guard let leaderboard = leaderboards?.first else {
                let error = NSError(
                    domain: "ScoreManager",
                    code: 3,
                    userInfo: [NSLocalizedDescriptionKey: "Aucun leaderboard retourné pour l’identifiant « \(leaderboardID) »."]
                )
                Task { @MainActor in
                    print("[ScoreManager] Liste de leaderboards vide pour « \(leaderboardID) ».")
                    completion(.failure(error))
                }
                return
            }

            leaderboard.loadEntries(for: .global, timeScope: .allTime, range: NSRange(location: 1, length: 1)) { localPlayerEntry, _, _, error in
                if let error {
                    Task { @MainActor in
                        print("[ScoreManager] Erreur loadEntries : \(error.localizedDescription)")
                        completion(.failure(error))
                    }
                    return
                }

                let bestScore: Int? = localPlayerEntry.map { Int($0.score) }
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    if let value = bestScore {
                        self.recordGameCenterPersonalBestFromFetch(value, leaderboardID: leaderboardID)
                        print("[ScoreManager] Meilleur score local sur « \(leaderboardID) » : \(value).")
                        completion(.success(value))
                    } else {
                        self.recordGameCenterPersonalBestFromFetch(nil, leaderboardID: leaderboardID)
                        print("[ScoreManager] Aucune entrée locale encore enregistrée sur « \(leaderboardID) ».")
                        completion(.success(nil))
                    }
                }
            }
        }
    }

    // MARK: - N°1 all-time (HUD Arcade / Zen)

    private var cachedMainTopScore: Int = 0
    private var cachedZenTopScore: Int = 0
    private var cachedFiveTopScore: Int = 0
    private var cachedSuperTopScore: Int = 0
    private var hasFetchedMainTopScore = false
    private var hasFetchedZenTopScore = false
    private var hasFetchedFiveTopScore = false
    private var hasFetchedSuperTopScore = false
    private var cachedMainBoardScores: [Int] = []
    private var cachedZenBoardScores: [Int] = []
    private var cachedFiveBoardScores: [Int] = []
    private var cachedSuperBoardScores: [Int] = []

    /// Dernier n°1 connu pour le board (0 si jamais chargé).
    func cachedLeaderboardTopScore(leaderboardID: String) -> Int {
        if leaderboardID == ScoreManager.zenLeaderboardID { return cachedZenTopScore }
        if leaderboardID == ScoreManager.fiveLeaderboardID { return cachedFiveTopScore }
        if leaderboardID == ScoreManager.superLeaderboardID { return cachedSuperTopScore }
        if leaderboardID == ScoreManager.mainLeaderboardID { return cachedMainTopScore }
        return 0
    }

    /// `true` après au moins un fetch n°1 réussi (y compris board vide → 0).
    func hasFetchedLeaderboardTopScore(leaderboardID: String) -> Bool {
        if leaderboardID == ScoreManager.zenLeaderboardID { return hasFetchedZenTopScore }
        if leaderboardID == ScoreManager.fiveLeaderboardID { return hasFetchedFiveTopScore }
        if leaderboardID == ScoreManager.superLeaderboardID { return hasFetchedSuperTopScore }
        if leaderboardID == ScoreManager.mainLeaderboardID { return hasFetchedMainTopScore }
        return false
    }

    private func recordLeaderboardTopScore(_ score: Int, leaderboardID: String) {
        if leaderboardID == ScoreManager.zenLeaderboardID {
            hasFetchedZenTopScore = true
            cachedZenTopScore = max(0, score)
        } else if leaderboardID == ScoreManager.fiveLeaderboardID {
            hasFetchedFiveTopScore = true
            cachedFiveTopScore = max(0, score)
        } else if leaderboardID == ScoreManager.superLeaderboardID {
            hasFetchedSuperTopScore = true
            cachedSuperTopScore = max(0, score)
        } else if leaderboardID == ScoreManager.mainLeaderboardID {
            hasFetchedMainTopScore = true
            cachedMainTopScore = max(0, score)
        }
    }

    /// Scores du board (top 100), 0 si jamais chargé. Pour la jauge HUD.
    func cachedLeaderboardScores(leaderboardID: String) -> [Int] {
        if leaderboardID == ScoreManager.zenLeaderboardID { return cachedZenBoardScores }
        if leaderboardID == ScoreManager.fiveLeaderboardID { return cachedFiveBoardScores }
        if leaderboardID == ScoreManager.superLeaderboardID { return cachedSuperBoardScores }
        if leaderboardID == ScoreManager.mainLeaderboardID { return cachedMainBoardScores }
        return []
    }

    private func recordLeaderboardField(_ scores: [Int], leaderboardID: String) {
        let cleaned = scores.map { max(0, $0) }
        if leaderboardID == ScoreManager.zenLeaderboardID {
            cachedZenBoardScores = cleaned
        } else if leaderboardID == ScoreManager.fiveLeaderboardID {
            cachedFiveBoardScores = cleaned
        } else if leaderboardID == ScoreManager.superLeaderboardID {
            cachedSuperBoardScores = cleaned
        } else if leaderboardID == ScoreManager.mainLeaderboardID {
            cachedMainBoardScores = cleaned
        }
        recordLeaderboardTopScore(cleaned.first ?? 0, leaderboardID: leaderboardID)
    }

    /// Arcade + Zen + Five : liste top 100 (accueil / auth). **Ne pas** appeler en partie.
    func prefetchScoreRaceFields() {
        fetchLeaderboardField(leaderboardID: ScoreManager.mainLeaderboardID) { _ in }
        fetchLeaderboardField(leaderboardID: ScoreManager.zenLeaderboardID) { _ in }
        fetchLeaderboardField(leaderboardID: ScoreManager.fiveLeaderboardID) { _ in }
    }

    /// Charge jusqu’à 100 scores all-time (jauge + n°1).
    func fetchLeaderboardField(
        leaderboardID: String,
        completion: @escaping @Sendable @MainActor (Result<[Int], Error>) -> Void
    ) {
        guard isAuthenticated else {
            completion(.failure(NSError(
                domain: "ScoreManager",
                code: 2,
                userInfo: [NSLocalizedDescriptionKey: "Joueur non authentifié : impossible de charger le classement."]
            )))
            return
        }
        GKLeaderboard.loadLeaderboards(IDs: [leaderboardID]) { leaderboards, loadError in
            if let loadError {
                Task { @MainActor in completion(.failure(loadError)) }
                return
            }
            guard let leaderboard = leaderboards?.first else {
                Task { @MainActor in
                    completion(.failure(NSError(
                        domain: "ScoreManager",
                        code: 3,
                        userInfo: [NSLocalizedDescriptionKey: "Aucun leaderboard pour « \(leaderboardID) »."]
                    )))
                }
                return
            }
            leaderboard.loadEntries(
                for: .global,
                timeScope: .allTime,
                range: NSRange(location: 1, length: 100)
            ) { _, entries, _, error in
                if let error {
                    Task { @MainActor in completion(.failure(error)) }
                    return
                }
                let scores = (entries ?? []).map { Int($0.score) }
                Task { @MainActor [weak self] in
                    self?.recordLeaderboardField(scores, leaderboardID: leaderboardID)
                    completion(.success(scores))
                }
            }
        }
    }

    /// Charge le **n°1** all-time global du leaderboard (pas le joueur local).
    func fetchLeaderboardTopScore(
        leaderboardID: String,
        completion: @escaping @Sendable @MainActor (Result<Int, Error>) -> Void
    ) {
        guard isAuthenticated else {
            let error = NSError(
                domain: "ScoreManager",
                code: 2,
                userInfo: [NSLocalizedDescriptionKey: "Joueur non authentifié : impossible de charger le n°1."]
            )
            completion(.failure(error))
            return
        }

        GKLeaderboard.loadLeaderboards(IDs: [leaderboardID]) { leaderboards, loadError in
            if let loadError {
                Task { @MainActor in completion(.failure(loadError)) }
                return
            }
            guard let leaderboard = leaderboards?.first else {
                let error = NSError(
                    domain: "ScoreManager",
                    code: 3,
                    userInfo: [NSLocalizedDescriptionKey: "Aucun leaderboard pour « \(leaderboardID) »."]
                )
                Task { @MainActor in completion(.failure(error)) }
                return
            }
            leaderboard.loadEntries(
                for: .global,
                timeScope: .allTime,
                range: NSRange(location: 1, length: 1)
            ) { _, entries, _, error in
                if let error {
                    Task { @MainActor in completion(.failure(error)) }
                    return
                }
                let top = entries?.first.map { Int($0.score) } ?? 0
                Task { @MainActor [weak self] in
                    self?.recordLeaderboardTopScore(top, leaderboardID: leaderboardID)
                    completion(.success(top))
                }
            }
        }
    }

    /// Fetches the local player's global rank in `mainLeaderboardID` (BlomixMainScore_v3).
    /// Calls `completion` on the **main thread** with the rank (1-based), or `nil` on failure
    /// or if the player has no entry yet.
    func fetchLocalPlayerMainScoreRank(completion: @escaping @Sendable @MainActor (Int?) -> Void) {
        fetchLocalPlayerRank(leaderboardID: ScoreManager.mainLeaderboardID, completion: completion)
    }

    /// Fetches the local player's global rank in any leaderboard.
    /// Calls `completion` on the **main thread** with the rank (1-based), or `nil` on failure
    /// or if the player has no entry yet. Rank is not capped — the player's actual position
    /// in the full global leaderboard is returned regardless of their standing.
    func fetchLocalPlayerRank(leaderboardID: String, completion: @escaping @Sendable @MainActor (Int?) -> Void) {
        guard GKLocalPlayer.local.isAuthenticated else {
            Task { @MainActor in completion(nil) }
            return
        }

        // Box @unchecked : GKLeaderboard n'est pas Sendable, mais l'API GK reste thread-safe ici.
        struct LeaderboardBox: @unchecked Sendable { let board: GKLeaderboard }

        GKLeaderboard.loadLeaderboards(IDs: [leaderboardID]) { leaderboards, error in
            guard let leaderboard = leaderboards?.first, error == nil else {
                Task { @MainActor in completion(nil) }
                return
            }
            let boardBox = LeaderboardBox(board: leaderboard)
            boardBox.board.loadEntries(for: .global, timeScope: .allTime, range: NSRange(location: 1, length: 1)) { localEntry, _, _, err in
                if err == nil, let rank = localEntry?.rank {
                    Task { @MainActor in completion(rank) }
                    return
                }
                // Secours : entrée explicite du joueur local (comme LeaderboardViewController).
                boardBox.board.loadEntries(for: [GKLocalPlayer.local], timeScope: .allTime) { _, entries, err2 in
                    let rank: Int? = (err2 == nil) ? entries?.first?.rank : nil
                    Task { @MainActor in completion(rank) }
                }
            }
        }
    }

    /// Rang global **si** `score` était déjà le best du joueur (overlay record).
    ///
    /// Ne pas lire `localEntry.rank` juste après un submit : Game Center renvoie souvent
    /// l’ancien rang (2ᵉ) alors que le nouveau score prend la 1ʳᵉ place.
    /// Ici : 1 + nombre d’**autres** joueurs (top 100) dont le score est strictement supérieur.
    func fetchGlobalRankInsertingScore(
        _ score: Int,
        leaderboardID: String,
        completion: @escaping @Sendable @MainActor (Int?) -> Void
    ) {
        guard score > 0, GKLocalPlayer.local.isAuthenticated else {
            Task { @MainActor in completion(nil) }
            return
        }

        struct LeaderboardBox: @unchecked Sendable { let board: GKLeaderboard }
        struct EntrySnap: Sendable {
            let score: Int
            let rank: Int
            let gamePlayerID: String
            let teamPlayerID: String
        }

        let localGID = GKLocalPlayer.local.gamePlayerID
        let localTID = GKLocalPlayer.local.teamPlayerID

        GKLeaderboard.loadLeaderboards(IDs: [leaderboardID]) { leaderboards, error in
            guard let leaderboard = leaderboards?.first, error == nil else {
                Task { @MainActor in completion(nil) }
                return
            }
            let boardBox = LeaderboardBox(board: leaderboard)
            boardBox.board.loadEntries(
                for: .global,
                timeScope: .allTime,
                range: NSRange(location: 1, length: 100)
            ) { localEntry, rankedEntries, _, err in
                if let err {
                    print("[ScoreManager] fetchGlobalRankInsertingScore loadEntries: \(err.localizedDescription)")
                    Task { @MainActor in completion(nil) }
                    return
                }
                func snap(_ entry: GKLeaderboard.Entry) -> EntrySnap {
                    EntrySnap(
                        score: Int(entry.score),
                        rank: entry.rank,
                        gamePlayerID: entry.player.gamePlayerID,
                        teamPlayerID: entry.player.teamPlayerID
                    )
                }
                func isLocal(_ s: EntrySnap) -> Bool {
                    if !localGID.isEmpty, s.gamePlayerID == localGID { return true }
                    if !localTID.isEmpty, s.teamPlayerID == localTID { return true }
                    return false
                }
                let page = (rankedEntries ?? []).map(snap)
                let localSnap = localEntry.map(snap)
                let others = page.filter { !isLocal($0) }
                let above = others.filter { $0.score > score }.count
                let insertionInPage = others.isEmpty
                    || others.contains(where: { $0.score <= score })
                    || page.count < 100
                let computed = above + 1
                let gcAlreadyUpdated = (localSnap?.score ?? 0) >= score
                let rank: Int?
                if insertionInPage {
                    rank = computed
                } else if gcAlreadyUpdated, let gcRank = localSnap?.rank, gcRank > 0 {
                    rank = gcRank
                } else {
                    rank = nil
                }
                print("[ScoreManager] rank inserting \(score) on \(leaderboardID): \(rank.map(String.init) ?? "nil") (above=\(above) page=\(others.count) gcScore=\(localSnap?.score ?? -1))")
                Task { @MainActor in completion(rank) }
            }
        }
    }
}

/// Pays du storefront App Store. `nil` si StoreKit ne répond pas : on n’invente pas une zone.
/// Le file d’achat (Médias et achats) prime sur `Storefront.current`, qui peut répondre
/// un autre pays sur une installation Xcode.
@MainActor
enum BlomixStorefrontCountry {
    static func currentCode() async -> String? {
        func normalized(_ raw: String?) -> String? {
            let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() ?? ""
            return trimmed.isEmpty ? nil : trimmed
        }
        let account = normalized(SKPaymentQueue.default().storefront?.countryCode)
        if let account { return account }
        let modern = await Storefront.current?.countryCode
        return normalized(modern)
    }
}

/// Boards Game Center des records. Toujours et les périodes ne partagent pas les mêmes identifiants.
enum BlomixRecordBoards {
    static func periodWorldID(for worldID: String) -> String? {
        switch worldID {
        case ScoreManager.mainLeaderboardID,
             ScoreManager.fiveLeaderboardID,
             ScoreManager.zenLeaderboardID,
             ScoreManager.superLeaderboardID:
            return worldID + "_period"
        default:
            return nil
        }
    }

    /// Aujourd’hui et Semaine : le board période, plus sa zone.
    static func periodIDs(worldID: String, zone: BlomixScoreZone) -> [String] {
        guard let periodWorldID = periodWorldID(for: worldID) else { return [] }
        guard zone != .world else { return [periodWorldID] }
        return [periodWorldID, zone.boardID(worldID: periodWorldID)]
    }

    /// Copie unique du record historique vers la zone. Pas le monde, pas la période.
    static func zoneHistoryIDs(worldID: String, zone: BlomixScoreZone) -> [String] {
        guard zone != .world, periodWorldID(for: worldID) != nil else { return [] }
        return [zone.boardID(worldID: worldID)]
    }

    /// Partie déjà envoyée au monde, rejouée vers la zone seulement (Toujours + période).
    static func zoneReplayIDs(worldID: String, zone: BlomixScoreZone) -> [String] {
        guard zone != .world, periodWorldID(for: worldID) != nil else { return [] }
        let periodWorldID = worldID + "_period"
        return [zone.boardID(worldID: worldID), zone.boardID(worldID: periodWorldID)]
    }

    /// Board affiché. Toujours lit l’historique. Aujourd’hui et Semaine lisent la période.
    static func browseBoardID(worldID: String, zone: BlomixScoreZone, allTime: Bool) -> String {
        let base = allTime ? worldID : (periodWorldID(for: worldID) ?? worldID)
        return zone.boardID(worldID: base)
    }
}

/// Décide quel score de record renvoyer à Game Center une fois le record en ligne connu.
///
/// On ne renvoie le record de toujours que s’il manque vraiment sur le board monde.
/// Cet envoi passe par `submitScore`, donc il atteint aussi les boards période.
/// Une partie en attente sous ce record part telle quelle, vers Toujours et vers la période.
enum BlomixRecordFlush {
    static func scoreToSubmit(local: Int, pending: Int, remote: Int) -> Int? {
        let local = max(0, local)
        let pending = max(0, pending)
        let remote = max(0, remote)
        if max(local, pending) > remote {
            return max(local, pending)
        }
        if pending > 0, pending < local {
            return pending
        }
        return nil
    }
}
