//
//  LeaderboardViewController.swift
//  Blomix
//
//  Écran classement custom (in-app) alimenté par Game Center.
//

@preconcurrency import GameKit
import UIKit

// MARK: - Filtres de l'écran Scores

private enum ScoreDoor: String, CaseIterable, Sendable {
    case normal
    case daily
    case duel

    var title: String {
        switch self {
        case .normal: return BlomixL10n.leaderboardDoorNormal
        case .daily: return BlomixL10n.leaderboardDoorDaily
        case .duel: return BlomixL10n.leaderboardDoorDuel
        }
    }

    var modes: [ScoreMode] {
        switch self {
        case .normal: return [.arcade, .five, .zen, .superMode]
        case .daily: return [.arcade, .five, .superMode]
        case .duel: return []
        }
    }

    func metrics(for mode: ScoreMode) -> [ScoreMetric] {
        switch self {
        case .normal:
            return mode == .arcade ? [.record, .total] : [.record]
        case .daily:
            return mode == .superMode ? [.podium, .record] : [.podium]
        case .duel:
            return [.elo]
        }
    }
}

private enum ScoreMode: String, Sendable {
    case arcade, five, zen, superMode

    var title: String {
        switch self {
        case .arcade: return BlomixL10n.leaderboardModeArcade
        case .five: return BlomixL10n.leaderboardFiveTab
        case .zen: return BlomixL10n.leaderboardZenTab
        case .superMode: return BlomixL10n.leaderboardSuperTab
        }
    }
}

private enum ScoreMetric: String, Sendable {
    case record, total, podium, elo

    var title: String {
        switch self {
        case .record: return BlomixL10n.leaderboardMetricRecord
        case .total: return BlomixL10n.leaderboardMetricTotal
        case .podium: return BlomixL10n.leaderboardMetricPodium
        case .elo: return BlomixL10n.leaderboardMetricElo
        }
    }

    var allowsZone: Bool { self == .record || self == .total }
    var allowsPeriod: Bool { self == .record }
}

private enum ScorePeriod: String, CaseIterable, Sendable {
    case allTime, week, today

    var title: String {
        switch self {
        case .allTime: return BlomixL10n.leaderboardPeriodAll
        case .week: return BlomixL10n.leaderboardPeriodWeek
        case .today: return BlomixL10n.leaderboardPeriodToday
        }
    }

    var timeScope: GKLeaderboard.TimeScope {
        switch self {
        case .allTime: return .allTime
        case .week: return .week
        case .today: return .today
        }
    }
}

private struct ScoreBrowse: Equatable, Sendable {
    var door: ScoreDoor
    var mode: ScoreMode
    var metric: ScoreMetric
    var zone: BlomixScoreZone
    var period: ScorePeriod

    static func from(initialTab: LeaderboardViewController.InitialTab) -> ScoreBrowse {
        var browse = ScoreBrowse(
            door: .normal,
            mode: .arcade,
            metric: .record,
            zone: .world,
            period: .allTime
        )
        switch initialTab {
        case .mainScore:
            break
        case .averageScore:
            browse.metric = .total
        case .zenScore:
            browse.mode = .zen
        case .fiveScore:
            browse.mode = .five
        case .superScore:
            browse.door = .normal
            browse.mode = .superMode
            browse.metric = .record
        case .elo:
            browse.door = .duel
            browse.metric = .elo
        case .dailyWins:
            browse.door = .daily
            browse.mode = .arcade
            browse.metric = .podium
        case .fiveDailyWins:
            browse.door = .daily
            browse.mode = .five
            browse.metric = .podium
        case .superDailyWins:
            browse.door = .daily
            browse.mode = .superMode
            browse.metric = .podium
        }
        browse.clamp()
        return browse
    }

    mutating func clamp() {
        if door == .duel {
            metric = .elo
            return
        }
        let availableModes = door.modes
        if !availableModes.contains(mode), let first = availableModes.first {
            mode = first
        }
        let availableMetrics = door.metrics(for: mode)
        if !availableMetrics.contains(metric), let first = availableMetrics.first {
            metric = first
        }
    }

    var showsZone: Bool { metric.allowsZone }
    var showsPeriod: Bool { metric.allowsPeriod }
    var effectiveZone: BlomixScoreZone { showsZone ? zone : .world }
    var effectivePeriod: ScorePeriod { showsPeriod ? period : .allTime }

    var emptyStatus: String {
        if showsZone, zone != .world { return BlomixL10n.leaderboardZoneEmpty }
        return BlomixL10n.leaderboardEmpty
    }

    var boardID: String? {
        switch metric {
        case .record:
            let world: String
            switch mode {
            case .arcade: world = ScoreManager.mainLeaderboardID
            case .five: world = ScoreManager.fiveLeaderboardID
            case .zen: world = ScoreManager.zenLeaderboardID
            case .superMode: world = ScoreManager.superLeaderboardID
            }
            return BlomixRecordBoards.browseBoardID(
                worldID: world,
                zone: effectiveZone,
                allTime: effectivePeriod == .allTime
            )
        case .total:
            return effectiveZone.boardID(worldID: ScoreManager.arcadeTotalLeaderboardID)
        case .elo:
            return "elotype"
        case .podium:
            return nil
        }
    }

    var dailyKind: BlomixDailyKind? {
        guard metric == .podium else { return nil }
        switch mode {
        case .arcade: return .arcade
        case .five: return .five
        case .superMode: return .superDaily
        case .zen: return nil
        }
    }

    var podiumFallbackID: String? {
        guard metric == .podium else { return nil }
        switch mode {
        case .arcade: return ScoreManager.dailyLeaderboardID
        case .five: return ScoreManager.fiveDailyLeaderboardID
        case .superMode: return ScoreManager.superDailyLeaderboardID
        case .zen: return nil
        }
    }

    func secondaryText(for score: Int) -> String {
        switch metric {
        case .record, .total:
            return BlomixL10n.leaderboardPoints(score)
        case .elo:
            return BlomixL10n.leaderboardElo(score)
        case .podium:
            return BlomixL10n.dailyCareerPoints(score)
        }
    }
}

/// Fenêtre de rangs demandée à Game Center. 100 entrées maximum par appel.
struct LeaderboardEntryWindow: Equatable, Sendable {
    static let pageSize = 100

    /// Rang du premier joueur affiché. Les rangs Game Center commencent à 1.
    let startRank: Int
    let length: Int

    var range: NSRange { NSRange(location: startRank, length: length) }

    /// Sans rang (`nil` ou ≤ 0) : départ au 1er. Avec un rang : fenêtre d'au plus
    /// `pageSize` centrée dessus, calée dans 1…`total`. `nil` si le classement est vide.
    static func centered(rank: Int?, total: Int, pageSize: Int = pageSize) -> LeaderboardEntryWindow? {
        guard total > 0, pageSize > 0 else { return nil }
        let length = min(pageSize, total)
        let maxStart = max(total - length + 1, 1)
        let start: Int
        if let rank, rank > 0 {
            start = min(max(rank - length / 2, 1), maxStart)
        } else {
            start = 1
        }
        return LeaderboardEntryWindow(startRank: start, length: length)
    }
}

/// Snapshot Sendable d'une entrée Game Center. Jamais de `GKLeaderboard.Entry` hors du callback.
private struct LeaderboardEntrySnap: Sendable {
    let rank: Int
    let playerName: String
    let gamePlayerID: String
    let teamPlayerID: String
    let teamOrGameID: String
    let score: Int
    let gameCount: Int
}

private enum LeaderboardEntrySnaps {
    static func make(from entries: [GKLeaderboard.Entry], showsGameCount: Bool) -> [LeaderboardEntrySnap] {
        entries.map { make($0, showsGameCount: showsGameCount) }
    }

    static func make(_ entry: GKLeaderboard.Entry, showsGameCount: Bool) -> LeaderboardEntrySnap {
        let gid = entry.player.gamePlayerID
        let tid = entry.player.teamPlayerID
        let ctx = Int(entry.context)
        return LeaderboardEntrySnap(
            rank: entry.rank,
            playerName: entry.player.displayName,
            gamePlayerID: gid,
            teamPlayerID: tid,
            teamOrGameID: tid.isEmpty ? gid : tid,
            score: Int(entry.score),
            gameCount: showsGameCount && ctx > 0 ? ctx : 0
        )
    }

    /// Ajoute le joueur local s'il a un score et qu'il manque à la page, à sa place de rang.
    static func merging(_ local: LeaderboardEntrySnap?, into page: [LeaderboardEntrySnap]) -> [LeaderboardEntrySnap] {
        guard let local, local.score > 0 else { return page }
        let listed = page.contains { snap in
            if !local.teamOrGameID.isEmpty, snap.teamOrGameID == local.teamOrGameID { return true }
            return !local.gamePlayerID.isEmpty && snap.gamePlayerID == local.gamePlayerID
        }
        guard !listed else { return page }
        var merged = page
        merged.append(local)
        guard local.rank > 0 else { return merged }
        merged.sort { lhs, rhs in
            let left = lhs.rank > 0 ? lhs.rank : Int.max
            let right = rhs.rank > 0 ? rhs.rank : Int.max
            if left != right { return left < right }
            return lhs.score > rhs.score
        }
        return merged
    }
}

/// Évite « captured var self » dans les callbacks GameKit `@Sendable`.
private struct WeakLeaderboardVC: @unchecked Sendable {
    weak var value: LeaderboardViewController?
    init(_ value: LeaderboardViewController?) { self.value = value }
}

private struct HeldLeaderboard: @unchecked Sendable {
    let board: GKLeaderboard
}

/// Petit chevron dessiné, pour ne pas poser un SF Symbol sur l’onglet de période.
private final class ScorePeriodChevronView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isAccessibilityElement = false
        contentMode = .redraw
    }

    required init?(coder: NSCoder) { nil }

    override var intrinsicContentSize: CGSize { CGSize(width: 9, height: 6) }

    override func draw(_ rect: CGRect) {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 1, y: 1))
        path.addLine(to: CGPoint(x: bounds.midX, y: bounds.maxY - 1))
        path.addLine(to: CGPoint(x: bounds.maxX - 1, y: 1))
        path.lineWidth = 1.5
        path.lineCapStyle = .round
        path.lineJoinStyle = .round
        BlomixAppearance.primaryText.setStroke()
        path.stroke()
    }
}

/// Bouton « Toujours ▾ ». La largeur vient du mot, pas d’un menu système.
private final class ScorePeriodMenuButton: UIControl {
    private let titleLabel = UILabel()

    init(title: String) {
        super.init(frame: .zero)
        titleLabel.text = title
        titleLabel.font = BlomixTypography.uiFont(size: 14, weight: .semibold)
        titleLabel.textColor = BlomixAppearance.primaryText
        titleLabel.isAccessibilityElement = false
        let chevron = ScorePeriodChevronView()
        let row = UIStackView(arrangedSubviews: [titleLabel, chevron])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 5
        row.isUserInteractionEnabled = false
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)
        let bar = UIView()
        bar.backgroundColor = BlomixAppearance.primaryText
        bar.isUserInteractionEnabled = false
        bar.translatesAutoresizingMaskIntoConstraints = false
        addSubview(bar)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 2),
            row.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -2),
            row.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -1),
            bar.heightAnchor.constraint(equalToConstant: 2),
            bar.bottomAnchor.constraint(equalTo: bottomAnchor),
            bar.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 2),
            bar.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -2),
        ])
        isAccessibilityElement = true
        accessibilityTraits = .button
        accessibilityLabel = title
        setContentHuggingPriority(.required, for: .horizontal)
        setContentCompressionResistancePriority(.required, for: .horizontal)
    }

    required init?(coder: NSCoder) { nil }

    override var intrinsicContentSize: CGSize {
        let title = titleLabel.intrinsicContentSize
        return CGSize(width: ceil(2 + title.width + 5 + 9 + 2), height: 30)
    }

    override var isHighlighted: Bool {
        didSet { alpha = isHighlighted ? 0.55 : 1 }
    }
}

/// Panneau de période : même fond, même bord et même police que les dialogues du jeu.
@MainActor
private final class ScorePeriodMenuOverlay: UIView {
    private let panel = UIView()
    private let onPick: (ScorePeriod) -> Void
    private let onDismiss: () -> Void

    init(
        anchor: UIView,
        host: UIView,
        selected: ScorePeriod,
        onPick: @escaping (ScorePeriod) -> Void,
        onDismiss: @escaping () -> Void
    ) {
        self.onPick = onPick
        self.onDismiss = onDismiss
        super.init(frame: .zero)
        accessibilityViewIsModal = true

        let dim = UIControl()
        dim.translatesAutoresizingMaskIntoConstraints = false
        dim.backgroundColor = .clear
        dim.isAccessibilityElement = false
        dim.addTarget(self, action: #selector(outsideTapped), for: .touchUpInside)
        addSubview(dim)

        panel.backgroundColor = BlomixAppearance.panelFill
        panel.layer.cornerRadius = 14
        panel.layer.borderWidth = 1
        panel.layer.borderColor = BlomixAppearance.panelStroke.cgColor
        panel.layer.shadowColor = BlomixAppearance.chipShadowColor.cgColor
        panel.layer.shadowOpacity = BlomixAppearance.chipShadowOpacity
        panel.layer.shadowRadius = 10
        panel.layer.shadowOffset = CGSize(width: 0, height: 4)
        panel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(panel)

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 2
        stack.translatesAutoresizingMaskIntoConstraints = false
        panel.addSubview(stack)
        for period in ScorePeriod.allCases {
            stack.addArrangedSubview(makeRow(period, selected: period == selected))
        }

        let font = BlomixTypography.uiFont(size: 15, weight: .semibold)
        let widest = ScorePeriod.allCases.map { period in
            (period.title as NSString).size(withAttributes: [.font: font]).width
        }.max() ?? 0
        let panelWidth = max(148, ceil(widest) + 36)
        let anchorFrame = anchor.convert(anchor.bounds, to: host)
        let opensDown = host.bounds.height - anchorFrame.maxY > 150
        let vertical: NSLayoutConstraint = opensDown
            ? panel.topAnchor.constraint(equalTo: topAnchor, constant: anchorFrame.maxY + 6)
            : panel.bottomAnchor.constraint(equalTo: topAnchor, constant: anchorFrame.minY - 6)
        let alignedTrailing = panel.trailingAnchor.constraint(equalTo: leadingAnchor, constant: anchorFrame.maxX)
        alignedTrailing.priority = UILayoutPriority(999)

        NSLayoutConstraint.activate([
            dim.topAnchor.constraint(equalTo: topAnchor),
            dim.bottomAnchor.constraint(equalTo: bottomAnchor),
            dim.leadingAnchor.constraint(equalTo: leadingAnchor),
            dim.trailingAnchor.constraint(equalTo: trailingAnchor),
            vertical,
            alignedTrailing,
            panel.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -12),
            panel.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 12),
            panel.widthAnchor.constraint(equalToConstant: panelWidth),
            stack.topAnchor.constraint(equalTo: panel.topAnchor, constant: 6),
            stack.bottomAnchor.constraint(equalTo: panel.bottomAnchor, constant: -6),
            stack.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 6),
            stack.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -6),
        ])
        alpha = 0
    }

    required init?(coder: NSCoder) { nil }

    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        guard superview != nil else { return }
        UIView.animate(withDuration: 0.16, delay: 0, options: .curveEaseOut) {
            self.alpha = 1
        }
    }

    func hide(animated: Bool) {
        let remove = { self.removeFromSuperview() }
        guard animated else {
            remove()
            return
        }
        UIView.animate(withDuration: 0.12, animations: { self.alpha = 0 }, completion: { _ in remove() })
    }

    override func accessibilityPerformEscape() -> Bool {
        outsideTapped()
        return true
    }

    private func makeRow(_ period: ScorePeriod, selected: Bool) -> UIControl {
        let row = UIControl()
        row.backgroundColor = selected ? BlomixAppearance.tableRowHighlight : .clear
        row.layer.cornerRadius = 10
        row.accessibilityIdentifier = "period.\(period.rawValue)"
        row.accessibilityLabel = period.title
        var traits: UIAccessibilityTraits = .button
        if selected { traits.insert(.selected) }
        row.accessibilityTraits = traits
        row.isAccessibilityElement = true
        let label = UILabel()
        label.text = period.title
        label.font = BlomixTypography.uiFont(size: 15, weight: selected ? .semibold : .medium)
        label.textColor = selected ? BlomixAppearance.primaryText : BlomixAppearance.secondaryText
        label.textAlignment = .center
        label.isAccessibilityElement = false
        label.translatesAutoresizingMaskIntoConstraints = false
        row.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 12),
            label.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -12),
            label.topAnchor.constraint(equalTo: row.topAnchor, constant: 8),
            label.bottomAnchor.constraint(equalTo: row.bottomAnchor, constant: -8),
        ])
        row.addAction(UIAction { [weak self] _ in self?.onPick(period) }, for: .touchUpInside)
        return row
    }

    @objc private func outsideTapped() {
        onDismiss()
    }
}

/// Présenté depuis `GameScene.showLeaderboard()` : écran in-app listant les scores.
@MainActor
final class LeaderboardViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    /// Onglet affiché à l'ouverture (disques de rang sur l'accueil, etc.).
    /// Même grille 4+4 que les pastilles accueil.
    enum InitialTab {
        case mainScore
        case averageScore
        case zenScore
        case fiveScore
        case superScore
        case elo
        case dailyWins
        case fiveDailyWins
        case superDailyWins
    }

    var initialTab: InitialTab = .mainScore

    @MainActor
    private enum FontTheme {
        static func gameFont(size: CGFloat, fallbackWeight: UIFont.Weight = .regular) -> UIFont {
            BlomixTypography.uiFont(size: size, weight: fallbackWeight)
        }
    }

    private struct LeaderboardRow: Sendable {
        let rank: Int
        let playerName: String
        /// `GKPlayer.gamePlayerID` (souvent format différent du match / H2H).
        let gamePlayerID: String
        /// `GKPlayer.teamPlayerID` — souvent la clé qui rejoint l’ID match `A:_…`.
        let teamPlayerID: String
        let score: Int
        let isLocalPlayer: Bool
        /// Nombre de parties (total Arcade, ou contexte Elo).
        let gameCount: Int
        /// Non-nil = ligne bot (tap ≠ `GKInvite`).
        var botKind: BlomixPvPBotKind? = nil

        /// IDs à croiser avec le cache H2H (game + team, non vides). Jamais un id `bot:`.
        var h2hLookupIDs: [String] {
            guard botKind == nil else { return [] }
            return [gamePlayerID, teamPlayerID]
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty && $0 != "GKPlayerIDUnknown" }
        }
    }

    // MARK: - Callback PvP
    /// Appelé quand un match GK est établi depuis le leaderboard. GameScene le branche sur `beginPvPWithMatch`.
    var onMatch: ((GKMatch) -> Void)?
    /// Duel vs bot depuis l’onglet Elo. Pas un `GKInvite`.
    var onBotMatch: ((BlomixPvPBotKind) -> Void)?

    // MARK: - UI principale
    private let titleView = BlomixCutoutTitleView(text: BlomixL10n.leaderboardTitle, fontSize: 28)
    private let closeButton = BlomixUIButton()
    private let tabsStack = UIStackView()
    private let groupRow = UIStackView()
    private let modeRow = UIStackView()
    private let zoneScroll = UIScrollView()
    private let zoneRow = UIStackView()
    private let choiceRow = UIStackView()
    private let metricChoices = UIStackView()
    private let periodChoices = UIStackView()
    private let choiceSpacer = UIView()
    private let storefrontCaption = UILabel()
    private let statusLabel = UILabel()
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let spinner = BlomixPvPSearchBlocksView()
    private var browse = ScoreBrowse(
        door: .normal,
        mode: .arcade,
        metric: .record,
        zone: .world,
        period: .allTime
    )

    private var rows: [LeaderboardRow] = [] {
        didSet {
            tableView.reloadData()
            rememberDisplayedRank()
        }
    }
    /// Rang déjà lu pour une carte (porte, mode, mesure, lieu, période). Vide tant que la liste ne l’a pas donné.
    private var cardRanks: [String: Int] = [:]
    /// Après un rebuild, amène la carte sélectionnée dans le carrousel.
    private var pinSelectedZoneCard = false
    /// Panneau de période ouvert. Refermé avant de recharger la liste.
    private var periodMenu: ScorePeriodMenuOverlay?
    /// Recale la liste sur le joueur dès que le tableau a une hauteur.
    private var focusLocalPlayerOnNextLayout = false
    /// Le joueur a fait défiler : on ne le ramène plus au milieu après l'arrivée des bots.
    private var userAdjustedLeaderboardScroll = false
    /// Cache des GKPlayer de l'onglet Elo, indexés par gamePlayerID.
    /// Évite tout appel à `GKPlayer.loadPlayers(forIdentifiers:)` (source de l'erreur 5005).
    private var eloGKPlayers: [String: GKPlayer] = [:]
    /// H2H précalculé une fois (clé = IDs joints). `cellForRow` = lookup O(1), 0 UserDefaults.
    private var eloH2HByLookupKey: [String: BlomixPvPH2HTotals] = [:]

    // MARK: - État invitation sortante
    private var pendingInviteMatch: GKMatch?
    private let rosterWatcher = BlomixPvPRosterReadyWatcher()
    private var inviteTimer: Timer?
    private let inviteOverlay        = UIView()
    private let inviteAmbientBg      = BlomixAmbientBlocksView()
    private let inviteSpinner        = BlomixPvPSearchBlocksView()
    private let inviteStatusLabel    = UILabel()
    private let inviteHintLabel      = UILabel()
    private let inviteCountdownLabel = UILabel()
    private let cancelInviteBtn      = BlomixUIButton()
    private var countdownTick:        Timer?
    private var countdownSecondsLeft = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = BlomixAppearance.sceneBackground
        addAmbientBlocksBackground(density: .low)

        browse = ScoreBrowse.from(initialTab: initialTab)
        setupUI()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleH2HCacheDidChange),
            name: .blomixH2HCacheDidChange,
            object: nil
        )
        loadLeaderboard()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if pinSelectedZoneCard {
            pinSelectedZoneCard = false
            scrollSelectedZoneCardIntoView()
        }
        focusLocalPlayerRowIfReady(forceLayout: false)
    }

    @objc private func handleH2HCacheDidChange() {
        guard browse.metric == .elo, !rows.isEmpty else { return }
        applyLocalH2HCacheToEloRows(rows, scheduleCloudJudge: false)
        tableView.reloadData()
    }

    private func setupUI() {
        view.addSubview(titleView)

        tabsStack.axis = .vertical
        tabsStack.spacing = 8
        tabsStack.distribution = .fill
        tabsStack.alignment = .fill
        tabsStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tabsStack)

        [groupRow, modeRow].forEach { row in
            row.axis = .horizontal
            row.spacing = 6
            row.distribution = .fillEqually
            row.translatesAutoresizingMaskIntoConstraints = false
        }
        zoneScroll.showsHorizontalScrollIndicator = false
        zoneScroll.alwaysBounceHorizontal = true
        zoneScroll.translatesAutoresizingMaskIntoConstraints = false
        zoneRow.axis = .horizontal
        zoneRow.spacing = 10
        zoneRow.alignment = .fill
        zoneRow.translatesAutoresizingMaskIntoConstraints = false
        zoneScroll.addSubview(zoneRow)
        storefrontCaption.text = BlomixL10n.leaderboardStorefrontCaption
        storefrontCaption.textColor = BlomixAppearance.tertiaryText
        storefrontCaption.font = FontTheme.gameFont(size: 11, fallbackWeight: .regular)
        storefrontCaption.textAlignment = .center
        storefrontCaption.numberOfLines = 1
        choiceRow.axis = .horizontal
        choiceRow.alignment = .fill
        choiceRow.spacing = 8
        choiceRow.translatesAutoresizingMaskIntoConstraints = false
        [metricChoices, periodChoices].forEach { row in
            row.axis = .horizontal
            row.spacing = 14
            row.alignment = .fill
            row.translatesAutoresizingMaskIntoConstraints = false
        }
        choiceSpacer.setContentHuggingPriority(UILayoutPriority(1), for: .horizontal)
        choiceSpacer.setContentCompressionResistancePriority(UILayoutPriority(1), for: .horizontal)
        metricChoices.setContentHuggingPriority(.required, for: .horizontal)
        periodChoices.setContentHuggingPriority(.required, for: .horizontal)
        choiceRow.addArrangedSubview(metricChoices)
        choiceRow.addArrangedSubview(choiceSpacer)
        choiceRow.addArrangedSubview(periodChoices)
        tabsStack.addArrangedSubview(groupRow)
        tabsStack.addArrangedSubview(modeRow)
        tabsStack.addArrangedSubview(zoneScroll)
        tabsStack.addArrangedSubview(storefrontCaption)
        tabsStack.addArrangedSubview(choiceRow)
        NSLayoutConstraint.activate([
            groupRow.heightAnchor.constraint(equalToConstant: 34),
            modeRow.heightAnchor.constraint(equalToConstant: 30),
            zoneScroll.heightAnchor.constraint(equalToConstant: 84),
            choiceRow.heightAnchor.constraint(equalToConstant: 30),
            zoneRow.topAnchor.constraint(equalTo: zoneScroll.contentLayoutGuide.topAnchor),
            zoneRow.bottomAnchor.constraint(equalTo: zoneScroll.contentLayoutGuide.bottomAnchor),
            zoneRow.leadingAnchor.constraint(equalTo: zoneScroll.contentLayoutGuide.leadingAnchor),
            zoneRow.trailingAnchor.constraint(equalTo: zoneScroll.contentLayoutGuide.trailingAnchor),
            zoneRow.heightAnchor.constraint(equalTo: zoneScroll.frameLayoutGuide.heightAnchor),
        ])
        rebuildFilterChips()

        closeButton.setTitle(BlomixL10n.close, for: .normal)
        BlomixUIDestinationButtonStyle.applyNavigationButtonStyle(to: closeButton)
        BlomixUIDestinationButtonStyle.applyContentInsets(UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12), to: closeButton)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(closeButton)

        statusLabel.textColor = BlomixAppearance.secondaryText
        statusLabel.font = FontTheme.gameFont(size: 14, fallbackWeight: .regular)
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statusLabel)

        tableView.backgroundColor = .clear
        tableView.separatorColor = UIColor(white: 0.2, alpha: 1)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "LeaderboardCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        spinner.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(spinner)

        // ── Overlay invitation ─────────────────────────────────────────────────
        // Fond thème chrome (Sombre/Clair) — pas de noir opaque « Nuit » en mode Jour.
        inviteOverlay.backgroundColor = BlomixAppearance.sceneBackground
        inviteOverlay.translatesAutoresizingMaskIntoConstraints = false
        inviteOverlay.isHidden = true
        view.addSubview(inviteOverlay)

        // Fond animé (mini-blox montants) interne à l'overlay.
        inviteAmbientBg.translatesAutoresizingMaskIntoConstraints = false
        inviteOverlay.insertSubview(inviteAmbientBg, at: 0)

        inviteSpinner.translatesAutoresizingMaskIntoConstraints = false
        inviteOverlay.addSubview(inviteSpinner)

        inviteStatusLabel.textColor = BlomixAppearance.secondaryText
        inviteStatusLabel.font = FontTheme.gameFont(size: 18, fallbackWeight: .regular)
        inviteStatusLabel.textAlignment = .center
        inviteStatusLabel.numberOfLines = 0
        inviteStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        inviteOverlay.addSubview(inviteStatusLabel)

        inviteHintLabel.textColor = BlomixAppearance.tertiaryText
        inviteHintLabel.font = FontTheme.gameFont(size: 13, fallbackWeight: .regular)
        inviteHintLabel.textAlignment = .center
        inviteHintLabel.numberOfLines = 0
        inviteHintLabel.translatesAutoresizingMaskIntoConstraints = false
        inviteOverlay.addSubview(inviteHintLabel)

        inviteCountdownLabel.textColor = BlomixAppearance.primaryText
        inviteCountdownLabel.font = FontTheme.gameFont(size: 52, fallbackWeight: .regular)
        inviteCountdownLabel.textAlignment = .center
        inviteCountdownLabel.translatesAutoresizingMaskIntoConstraints = false
        inviteOverlay.addSubview(inviteCountdownLabel)

        cancelInviteBtn.setTitle(BlomixL10n.close, for: .normal)
        BlomixUIDestinationButtonStyle.applyNavigationButtonStyle(to: cancelInviteBtn)
        BlomixUIDestinationButtonStyle.applyContentInsets(UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12), to: cancelInviteBtn)
        cancelInviteBtn.translatesAutoresizingMaskIntoConstraints = false
        cancelInviteBtn.addTarget(self, action: #selector(cancelInviteTapped), for: .touchUpInside)
        inviteOverlay.addSubview(cancelInviteBtn)

        NSLayoutConstraint.activate([
            inviteOverlay.topAnchor.constraint(equalTo: view.topAnchor),
            inviteOverlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            inviteOverlay.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            inviteOverlay.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            inviteAmbientBg.topAnchor.constraint(equalTo: inviteOverlay.topAnchor),
            inviteAmbientBg.leadingAnchor.constraint(equalTo: inviteOverlay.leadingAnchor),
            inviteAmbientBg.trailingAnchor.constraint(equalTo: inviteOverlay.trailingAnchor),
            inviteAmbientBg.bottomAnchor.constraint(equalTo: inviteOverlay.bottomAnchor),

            // Spinner remonté pour laisser de la place aux labels dessous.
            inviteSpinner.centerXAnchor.constraint(equalTo: inviteOverlay.centerXAnchor),
            inviteSpinner.centerYAnchor.constraint(equalTo: inviteOverlay.centerYAnchor, constant: -80),

            inviteStatusLabel.topAnchor.constraint(equalTo: inviteSpinner.bottomAnchor, constant: 20),
            inviteStatusLabel.leadingAnchor.constraint(equalTo: inviteOverlay.leadingAnchor, constant: 24),
            inviteStatusLabel.trailingAnchor.constraint(equalTo: inviteOverlay.trailingAnchor, constant: -24),

            inviteHintLabel.topAnchor.constraint(equalTo: inviteStatusLabel.bottomAnchor, constant: 8),
            inviteHintLabel.leadingAnchor.constraint(equalTo: inviteOverlay.leadingAnchor, constant: 26),
            inviteHintLabel.trailingAnchor.constraint(equalTo: inviteOverlay.trailingAnchor, constant: -26),

            inviteCountdownLabel.topAnchor.constraint(equalTo: inviteHintLabel.bottomAnchor, constant: 20),
            inviteCountdownLabel.centerXAnchor.constraint(equalTo: inviteOverlay.centerXAnchor),

            cancelInviteBtn.topAnchor.constraint(equalTo: inviteOverlay.safeAreaLayoutGuide.topAnchor, constant: 8),
            cancelInviteBtn.trailingAnchor.constraint(equalTo: inviteOverlay.safeAreaLayoutGuide.trailingAnchor, constant: -16),
        ])

        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            closeButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),

            titleView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            titleView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleView.trailingAnchor.constraint(lessThanOrEqualTo: closeButton.leadingAnchor, constant: -12),

            tabsStack.topAnchor.constraint(equalTo: titleView.bottomAnchor, constant: 12),
            tabsStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tabsStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            statusLabel.topAnchor.constraint(equalTo: tabsStack.bottomAnchor, constant: 14),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            tableView.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 12),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8),

            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    @objc private func closeTapped() {
        NotificationCenter.default.post(name: .blomixModalWillDismiss, object: nil)
        dismiss(animated: true) {
            NotificationCenter.default.post(name: .blomixModalDidDismiss, object: nil)
        }
    }

    private func rebuildFilterChips() {
        fill(groupRow, with: ScoreDoor.allCases.map { door in
            makeTextChip(title: door.title, identifier: "door.\(door.rawValue)", selected: browse.door == door)
        })
        let modes = browse.door.modes
        modeRow.isHidden = modes.isEmpty
        fill(modeRow, with: modes.map { mode in
            makeTextTab(title: mode.title, identifier: "mode.\(mode.rawValue)", selected: browse.mode == mode)
        })
        let metrics = browse.door.metrics(for: browse.mode)
        let showMetrics = metrics.count > 1
        metricChoices.isHidden = !showMetrics
        fill(metricChoices, with: showMetrics ? metrics.map { metric in
            makeTextTab(title: metric.title, identifier: "metric.\(metric.rawValue)", selected: browse.metric == metric)
        } : [])
        periodChoices.isHidden = !browse.showsPeriod
        if browse.showsPeriod, showMetrics {
            fill(periodChoices, with: [makePeriodMenu()])
        } else if browse.showsPeriod {
            fill(periodChoices, with: ScorePeriod.allCases.map { period in
                makeTextTab(title: period.title, identifier: "period.\(period.rawValue)", selected: browse.period == period)
            })
        } else {
            fill(periodChoices, with: [])
        }
        choiceSpacer.isHidden = metricChoices.isHidden || periodChoices.isHidden
        choiceRow.isHidden = metricChoices.isHidden && periodChoices.isHidden
        let zones: [BlomixScoreZone] = browse.showsZone ? Array(BlomixScoreZone.allCases) : [.world]
        fill(zoneRow, with: zones.map { zone in
            let selected = browse.showsZone ? browse.zone == zone : true
            return makeZoneCard(zone, selected: selected, rank: displayedRank(for: zone), enabled: browse.showsZone)
        })
        storefrontCaption.isHidden = !browse.showsZone
        pinSelectedZoneCard = true
    }

    private func fill(_ stack: UIStackView, with views: [UIView]) {
        stack.arrangedSubviews.forEach { view in
            stack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
        views.forEach { stack.addArrangedSubview($0) }
    }

    private func makeTextChip(title: String, identifier: String, selected: Bool) -> BlomixUIButton {
        let button = BlomixUIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.accessibilityIdentifier = identifier
        BlomixUIDestinationButtonStyle.apply(to: button, fontSize: 14, weight: .semibold)
        BlomixUIDestinationButtonStyle.applyContentInsets(UIEdgeInsets(top: 4, left: 6, bottom: 4, right: 6), to: button)
        BlomixUIDestinationButtonStyle.applySelectionChrome(to: button, selected: selected)
        button.titleLabel?.adjustsFontSizeToFitWidth = true
        button.titleLabel?.minimumScaleFactor = 0.65
        button.titleLabel?.lineBreakMode = .byClipping
        button.addTarget(self, action: #selector(filterChipTapped(_:)), for: .touchUpInside)
        return button
    }

    /// Carte de lieu. Sans classement régional, une seule carte Monde, même hauteur, inactive.
    private func makeZoneCard(_ zone: BlomixScoreZone, selected: Bool, rank: Int?, enabled: Bool) -> UIButton {
        let button = UIButton(type: .custom)
        button.accessibilityIdentifier = "zone.\(zone.rawValue)"
        button.isAccessibilityElement = true
        var traits: UIAccessibilityTraits = .button
        if selected { traits.insert(.selected) }
        button.accessibilityTraits = traits
        button.backgroundColor = BlomixAppearance.chipFill
        button.layer.cornerRadius = 16
        button.layer.borderWidth = selected ? 2 : 1
        button.layer.borderColor = (selected ? BlomixAppearance.primaryText : BlomixAppearance.chipBorder).cgColor
        button.alpha = selected ? 1 : 0.72
        button.clipsToBounds = true
        button.widthAnchor.constraint(equalToConstant: 156).isActive = true

        let icon = UIImageView(image: zone.templateIcon(pointSize: 36))
        icon.contentMode = .scaleAspectFit
        icon.tintColor = selected ? BlomixAppearance.primaryText : BlomixAppearance.secondaryText
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.isAccessibilityElement = false

        let title = UILabel()
        title.text = BlomixL10n.leaderboardZoneTitle(zone)
        title.font = FontTheme.gameFont(size: 13, fallbackWeight: .semibold)
        title.textColor = BlomixAppearance.primaryText
        title.textAlignment = .center
        title.numberOfLines = 1
        title.adjustsFontSizeToFitWidth = true
        title.minimumScaleFactor = 0.7
        title.isAccessibilityElement = false

        let rankLabel = UILabel()
        rankLabel.tag = Self.zoneCardRankTag
        rankLabel.font = FontTheme.gameFont(size: 12, fallbackWeight: .medium)
        rankLabel.textColor = BlomixAppearance.secondaryText
        rankLabel.textAlignment = .center
        rankLabel.isAccessibilityElement = false
        applyRank(rank, to: rankLabel, named: title.text ?? "", on: button)

        let column = UIStackView(arrangedSubviews: [icon, title, rankLabel])
        column.axis = .vertical
        column.alignment = .center
        column.spacing = 2
        column.isUserInteractionEnabled = false
        column.translatesAutoresizingMaskIntoConstraints = false
        button.addSubview(column)
        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 36),
            icon.heightAnchor.constraint(equalToConstant: 36),
            rankLabel.heightAnchor.constraint(equalToConstant: 15),
            column.leadingAnchor.constraint(equalTo: button.leadingAnchor, constant: 8),
            column.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -8),
            column.centerYAnchor.constraint(equalTo: button.centerYAnchor),
        ])
        if enabled {
            button.addTarget(self, action: #selector(filterChipTapped(_:)), for: .touchUpInside)
        } else {
            button.accessibilityTraits = .staticText
        }
        return button
    }

    private static let zoneCardRankTag = 71

    private func applyRank(_ rank: Int?, to label: UILabel, named name: String, on button: UIButton) {
        if let rank, rank > 0 {
            let text = BlomixL10n.leaderboardCardRank(rank)
            label.text = text
            button.accessibilityLabel = "\(name), \(text)"
        } else {
            label.text = nil
            button.accessibilityLabel = name
        }
    }

    private func makeTextTab(title: String, identifier: String, selected: Bool) -> UIButton {
        let button = UIButton(type: .custom)
        var config = UIButton.Configuration.plain()
        config.title = title
        config.baseForegroundColor = selected ? BlomixAppearance.primaryText : BlomixAppearance.tertiaryText
        config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 2, bottom: 4, trailing: 2)
        let font = FontTheme.gameFont(size: 14, fallbackWeight: selected ? .semibold : .medium)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = font
            return outgoing
        }
        button.configuration = config
        button.accessibilityIdentifier = identifier
        var traits: UIAccessibilityTraits = .button
        if selected { traits.insert(.selected) }
        button.accessibilityTraits = traits
        button.titleLabel?.adjustsFontSizeToFitWidth = true
        button.titleLabel?.minimumScaleFactor = 0.7
        button.titleLabel?.lineBreakMode = .byClipping
        let bar = UIView()
        bar.isUserInteractionEnabled = false
        bar.backgroundColor = selected ? BlomixAppearance.primaryText : .clear
        bar.translatesAutoresizingMaskIntoConstraints = false
        button.addSubview(bar)
        NSLayoutConstraint.activate([
            bar.heightAnchor.constraint(equalToConstant: 2),
            bar.bottomAnchor.constraint(equalTo: button.bottomAnchor),
            bar.leadingAnchor.constraint(equalTo: button.leadingAnchor, constant: 2),
            bar.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -2),
        ])
        button.addTarget(self, action: #selector(filterChipTapped(_:)), for: .touchUpInside)
        return button
    }

    /// Menu de période, à droite de Record / Total, pour tenir sur une seule ligne.
    private func makePeriodMenu() -> UIControl {
        let button = ScorePeriodMenuButton(title: browse.period.title)
        button.accessibilityIdentifier = "period.\(browse.period.rawValue)"
        button.addTarget(self, action: #selector(periodMenuTapped(_:)), for: .touchUpInside)
        return button
    }

    @objc private func periodMenuTapped(_ sender: UIControl) {
        if periodMenu != nil {
            dismissPeriodMenu(animated: true)
            return
        }
        let menu = ScorePeriodMenuOverlay(
            anchor: sender,
            host: view,
            selected: browse.period,
            onPick: { [weak self] period in
                self?.dismissPeriodMenu(animated: false)
                self?.applyFilterChange { $0.period = period }
            },
            onDismiss: { [weak self] in
                self?.dismissPeriodMenu(animated: true)
            }
        )
        periodMenu = menu
        menu.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(menu)
        NSLayoutConstraint.activate([
            menu.topAnchor.constraint(equalTo: view.topAnchor),
            menu.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            menu.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            menu.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
    }

    private func dismissPeriodMenu(animated: Bool) {
        guard let menu = periodMenu else { return }
        periodMenu = nil
        menu.hide(animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        dismissPeriodMenu(animated: false)
    }

    @objc private func filterChipTapped(_ sender: UIButton) {
        guard let id = sender.accessibilityIdentifier else { return }
        let parts = id.split(separator: ".", maxSplits: 1).map(String.init)
        guard parts.count == 2 else { return }
        applyFilterChange { next in
            switch parts[0] {
            case "door":
                guard let door = ScoreDoor(rawValue: parts[1]) else { return }
                next.door = door
            case "mode":
                guard let mode = ScoreMode(rawValue: parts[1]) else { return }
                next.mode = mode
            case "metric":
                guard let metric = ScoreMetric(rawValue: parts[1]) else { return }
                next.metric = metric
            case "zone":
                guard let zone = BlomixScoreZone(rawValue: parts[1]) else { return }
                next.zone = zone
            case "period":
                guard let period = ScorePeriod(rawValue: parts[1]) else { return }
                next.period = period
            default:
                break
            }
        }
    }

    private func applyFilterChange(_ mutate: (inout ScoreBrowse) -> Void) {
        var next = browse
        mutate(&next)
        next.clamp()
        guard next != browse else { return }
        browse = next
        rows = []
        eloGKPlayers = [:]
        rebuildFilterChips()
        loadLeaderboard()
    }

    private func rankCacheKey(for browse: ScoreBrowse) -> String {
        let zone = browse.showsZone ? browse.zone.rawValue : BlomixScoreZone.world.rawValue
        let period = browse.showsPeriod ? browse.period.rawValue : ScorePeriod.allTime.rawValue
        return "\(browse.door.rawValue)|\(browse.mode.rawValue)|\(browse.metric.rawValue)|\(zone)|\(period)"
    }

    private func displayedRank(for zone: BlomixScoreZone) -> Int? {
        var probe = browse
        if browse.showsZone {
            probe.zone = zone
        }
        return cardRanks[rankCacheKey(for: probe)]
    }

    private func rememberDisplayedRank() {
        let key = rankCacheKey(for: browse)
        if let local = rows.first(where: { $0.isLocalPlayer && $0.score > 0 && $0.rank > 0 }) {
            cardRanks[key] = local.rank
        } else if !rows.isEmpty {
            cardRanks.removeValue(forKey: key)
        }
        updateVisibleCardRanks()
    }

    private func updateVisibleCardRanks() {
        for case let button as UIButton in zoneRow.arrangedSubviews {
            guard let id = button.accessibilityIdentifier,
                  id.hasPrefix("zone."),
                  let zone = BlomixScoreZone(rawValue: String(id.dropFirst("zone.".count))),
                  let label = button.viewWithTag(Self.zoneCardRankTag) as? UILabel else { continue }
            applyRank(displayedRank(for: zone), to: label, named: BlomixL10n.leaderboardZoneTitle(zone), on: button)
        }
    }

    private func scrollSelectedZoneCardIntoView() {
        let raw = browse.showsZone ? browse.zone.rawValue : BlomixScoreZone.world.rawValue
        guard let card = zoneRow.arrangedSubviews.first(where: { $0.accessibilityIdentifier == "zone.\(raw)" }) else { return }
        let rect = card.convert(card.bounds, to: zoneScroll).insetBy(dx: -12, dy: 0)
        zoneScroll.scrollRectToVisible(rect, animated: false)
    }

    private func setLoading(_ loading: Bool) {
        if loading {
            spinner.isHidden = false
            spinner.startAnimating()
            statusLabel.text = BlomixL10n.leaderboardLoading
        } else {
            spinner.stopAnimating(settle: false) { [weak self] in
                self?.spinner.isHidden = true
            }
        }
    }

    private func loadLeaderboard() {
        focusLocalPlayerOnNextLayout = false
        userAdjustedLeaderboardScroll = false
        guard GKLocalPlayer.local.isAuthenticated else {
            statusLabel.text = BlomixL10n.leaderboardGcSignIn
            rows = []
            return
        }

        setLoading(true)
        let token = browse

        // Elo : multi-pages (le top 100 est saturé de 800/0 qui poussent les Elo < 800 hors fenêtre).
        if token.metric == .elo {
            Task { @MainActor [weak self] in
                await self?.loadEloLeaderboardMultiPage(token: token)
            }
            return
        }

        // Défi Arcade / Five / Super : carrière podium CloudKit (2e/3e visibles sans ouvrir l’app le lendemain).
        if let dailyKind = token.dailyKind {
            Task { @MainActor [weak self] in
                await self?.loadDailyCareerLeaderboard(kind: dailyKind, token: token)
            }
            return
        }

        guard let boardID = token.boardID else {
            setLoading(false)
            statusLabel.text = BlomixL10n.leaderboardNotFound
            rows = []
            return
        }
        loadLeaderboardEntries(boardID: boardID, token: token)
    }

    /// Podiums clos agrégés (`DailyScore` / `FiveDailyScore` / `SuperDailyScore`) — lecture seule.
    private func loadDailyCareerLeaderboard(kind: BlomixDailyKind, token: ScoreBrowse) async {
        let localID = GKLocalPlayer.local.gamePlayerID
        switch await BlomixDailyChallenge.service(kind).fetchCareerStandings() {
        case .unavailable:
            if let fallback = token.podiumFallbackID {
                loadLeaderboardEntries(boardID: fallback, token: token)
            } else {
                guard browse == token else { return }
                setLoading(false)
                statusLabel.text = BlomixL10n.leaderboardNotFound
                rows = []
            }
        case .loaded(let entries):
            guard browse == token else { return }
            let rows: [LeaderboardRow] = entries.map { e in
                LeaderboardRow(
                    rank: BlomixDailyChallenge.denseCareerRank(of: e.gamePlayerID, in: entries) ?? 0,
                    playerName: e.displayName,
                    gamePlayerID: e.gamePlayerID,
                    teamPlayerID: "",
                    score: e.score,
                    isLocalPlayer: BlomixDailyChallenge.samePlayer(e.gamePlayerID, localID)
                        || e.gamePlayerID == "local",
                    gameCount: 0
                )
            }
            setLoading(false)
            self.rows = rows
            statusLabel.text = loadedStatus(for: rows, token: token)
            applyLeaderboardFocus(to: rows)
        }
    }

    // MARK: - Elo multi-pages

    /// Charge jusqu’à `eloMaxPages` × 100 rangs GC pour dépasser le mur des init 800/0.
    private static let eloPageSize = 100
    private static let eloMaxPages = 5

    private func loadEloLeaderboardMultiPage(token: ScoreBrowse) async {
        let boardID = token.boardID ?? "elotype"
        let playerScope: GKLeaderboard.PlayerScope = .global
        let pageLimit = Self.eloMaxPages
        let eloStartRating = BlomixEloManager.shared.defaultRating
        let localPlayer = GKLocalPlayer.local
        let localStableID = localPlayer.teamPlayerID.isEmpty ? localPlayer.gamePlayerID : localPlayer.teamPlayerID

        struct LeaderboardBox: @unchecked Sendable { let board: GKLeaderboard }
        /// Snapshot Sendable — **jamais** de `GKLeaderboard.Entry` à travers une continuation.
        struct EntrySnapshot: Sendable {
            let rank: Int
            let score: Int
            let context: Int
            let playerName: String
            let gamePlayerID: String
            let teamPlayerID: String
            let teamOrGameID: String
        }
        /// Map joueurs + page : non-Sendable encapsulé (`GKPlayer` n'est pas Sendable).
        struct PageBundle: @unchecked Sendable {
            let snapshots: [EntrySnapshot]
            let players: [String: GKPlayer]
            let rawCount: Int
        }

        do {
            let boardBox: LeaderboardBox = try await withCheckedThrowingContinuation { cont in
                GKLeaderboard.loadLeaderboards(IDs: [boardID]) { leaderboards, error in
                    if let error {
                        cont.resume(throwing: error)
                        return
                    }
                    guard let board = leaderboards?.first else {
                        cont.resume(throwing: NSError(
                            domain: "LeaderboardViewController",
                            code: 1,
                            userInfo: [NSLocalizedDescriptionKey: "Leaderboard introuvable"]
                        ))
                        return
                    }
                    cont.resume(returning: LeaderboardBox(board: board))
                }
            }

            var snapshots: [EntrySnapshot] = []
            var playerMap: [String: GKPlayer] = [:]
            var seenIDs = Set<String>()

            for page in 0..<pageLimit {
                let startRank = 1 + page * Self.eloPageSize
                // Conversion Entry → snapshot **dans** le callback GK (évite data race Sendable).
                let pageBundle: PageBundle = await withCheckedContinuation { cont in
                    boardBox.board.loadEntries(
                        for: playerScope,
                        timeScope: .allTime,
                        range: NSRange(location: startRank, length: Self.eloPageSize)
                    ) { _, rankedEntries, _, _ in
                        let raw = rankedEntries ?? []
                        var pageSnaps: [EntrySnapshot] = []
                        var pagePlayers: [String: GKPlayer] = [:]
                        pageSnaps.reserveCapacity(raw.count)
                        for entry in raw {
                            let gid = entry.player.gamePlayerID
                            let tid = entry.player.teamPlayerID
                            // Indexer le GKPlayer sous les deux IDs (défi / H2H).
                            if !gid.isEmpty { pagePlayers[gid] = entry.player }
                            if !tid.isEmpty { pagePlayers[tid] = entry.player }
                            let teamOrGame = tid.isEmpty ? gid : tid
                            pageSnaps.append(EntrySnapshot(
                                rank: entry.rank,
                                score: Int(entry.score),
                                context: Int(entry.context),
                                playerName: entry.player.displayName,
                                gamePlayerID: gid,
                                teamPlayerID: tid,
                                teamOrGameID: teamOrGame
                            ))
                        }
                        cont.resume(returning: PageBundle(
                            snapshots: pageSnaps,
                            players: pagePlayers,
                            rawCount: raw.count
                        ))
                    }
                }

                let scores = pageBundle.snapshots.map(\.score)
                let minS = scores.min().map(String.init) ?? "—"
                let maxS = scores.max().map(String.init) ?? "—"
                print("[Elo LB] page=\(page + 1) range=\(startRank)–\(startRank + Self.eloPageSize - 1) count=\(pageBundle.rawCount) min=\(minS) max=\(maxS)")

                for (key, player) in pageBundle.players {
                    playerMap[key] = player
                }
                for snap in pageBundle.snapshots {
                    let dedupeKey = snap.teamOrGameID.isEmpty ? snap.gamePlayerID : snap.teamOrGameID
                    guard seenIDs.insert(dedupeKey).inserted else { continue }
                    snapshots.append(snap)
                    // Pas de registerAliases ici (N× UserDefaults sur MainActor = freeze scroll).
                }

                if pageBundle.rawCount < Self.eloPageSize { break }
            }

            if snapshots.isEmpty {
                print("[Elo LB] multi-page total unique=0")
            } else {
                let allScores = snapshots.map(\.score)
                print("[Elo LB] multi-page total unique=\(snapshots.count) min=\(allScores.min() ?? 0) max=\(allScores.max() ?? 0)")
            }

            let played = snapshots.filter { $0.context > 0 || $0.score != eloStartRating }
            print("[Elo LB] after app filter: kept=\(played.count) dropped=\(snapshots.count - played.count)")

            var rows: [LeaderboardRow] = played.map { snap in
                LeaderboardRow(
                    rank: snap.rank,
                    playerName: snap.playerName,
                    gamePlayerID: snap.gamePlayerID,
                    teamPlayerID: snap.teamPlayerID,
                    score: snap.score,
                    isLocalPlayer: snap.teamOrGameID == localStableID,
                    gameCount: max(0, snap.context)
                )
            }

            // Entrée locale — snapshot Sendable uniquement.
            let localBundle: PageBundle = await withCheckedContinuation { cont in
                boardBox.board.loadEntries(for: [localPlayer], timeScope: .allTime) { _, entries, _ in
                    let raw = entries ?? []
                    var pageSnaps: [EntrySnapshot] = []
                    var pagePlayers: [String: GKPlayer] = [:]
                    for entry in raw {
                        let gid = entry.player.gamePlayerID
                        let tid = entry.player.teamPlayerID
                        if !gid.isEmpty { pagePlayers[gid] = entry.player }
                        if !tid.isEmpty { pagePlayers[tid] = entry.player }
                        let teamOrGame = tid.isEmpty ? gid : tid
                        pageSnaps.append(EntrySnapshot(
                            rank: entry.rank,
                            score: Int(entry.score),
                            context: Int(entry.context),
                            playerName: entry.player.displayName,
                            gamePlayerID: gid,
                            teamPlayerID: tid,
                            teamOrGameID: teamOrGame
                        ))
                    }
                    cont.resume(returning: PageBundle(
                        snapshots: pageSnaps,
                        players: pagePlayers,
                        rawCount: raw.count
                    ))
                }
            }

            if let localSnap = localBundle.snapshots.first {
                print("[Elo LB] local entry score=\(localSnap.score) context=\(localSnap.context) gcRank=\(localSnap.rank) gid=\(String(localSnap.gamePlayerID.prefix(12))) tid=\(String(localSnap.teamPlayerID.prefix(12)))")
                if localSnap.context > 0 || localSnap.score != eloStartRating {
                    let localRow = LeaderboardRow(
                        rank: localSnap.rank,
                        playerName: localSnap.playerName,
                        gamePlayerID: localSnap.gamePlayerID,
                        teamPlayerID: localSnap.teamPlayerID,
                        score: localSnap.score,
                        isLocalPlayer: true,
                        gameCount: max(0, localSnap.context)
                    )
                    if let idx = rows.firstIndex(where: { $0.isLocalPlayer }) {
                        rows[idx] = localRow
                    } else {
                        rows.append(localRow)
                    }
                    for (key, player) in localBundle.players {
                        playerMap[key] = player
                    }
                }
            } else {
                print("[Elo LB] local entry: none")
            }

            rows.sort { lhs, rhs in
                if lhs.score != rhs.score { return lhs.score > rhs.score }
                return lhs.playerName.localizedCaseInsensitiveCompare(rhs.playerName) == .orderedAscending
            }
            rows = rows.enumerated().map { index, row in
                LeaderboardRow(
                    rank: index + 1,
                    playerName: row.playerName,
                    gamePlayerID: row.gamePlayerID,
                    teamPlayerID: row.teamPlayerID,
                    score: row.score,
                    isLocalPlayer: row.isLocalPlayer,
                    gameCount: row.gameCount,
                    botKind: row.botKind
                )
            }

            print("[Elo LB] final UI rows=\(rows.count) scores=\(rows.map(\.score))")

            guard browse == token else { return }
            eloGKPlayers = playerMap
            applyLocalH2HCacheToEloRows(rows, scheduleCloudJudge: true)
            setLoading(false)
            self.rows = rows
            statusLabel.text = loadedStatus(for: rows, token: token)
            applyLeaderboardFocus(to: rows)
            await mergeBotRowsIntoEloIfPossible(token: token)
            guard browse == token, !userAdjustedLeaderboardScroll else { return }
            applyLeaderboardFocus(to: self.rows)
        } catch {
            guard browse == token else { return }
            setLoading(false)
            statusLabel.text = BlomixL10n.leaderboardLoadError(error.localizedDescription)
            rows = []
            print("[Elo LB] multi-page error: \(error.localizedDescription)")
        }
    }

    /// Fusionne tous les bots par rating. Échec CloudKit sans cache → liste humaine inchangée.
    private func mergeBotRowsIntoEloIfPossible(token: ScoreBrowse) async {
        guard browse == token, token.metric == .elo else { return }
        var profiles = BlomixPvPBotEloStore.shared.cachedProfilesIfAny()
        if let fresh = await BlomixPvPBotEloStore.shared.refreshFromCloudBestEffort() {
            profiles = fresh
        }
        guard !profiles.isEmpty else { return }
        guard browse == token, token.metric == .elo else { return }

        var merged = rows.filter { $0.botKind == nil }
        for kind in BlomixPvPBotKind.allCases {
            let profile = profiles[kind] ?? BlomixPvPBotEloStore.shared.cachedProfile(for: kind)
            merged.append(LeaderboardRow(
                rank: 0,
                playerName: kind.displayName,
                gamePlayerID: kind.rawValue,
                teamPlayerID: "",
                score: profile.rating,
                isLocalPlayer: false,
                gameCount: profile.completedMatchCount,
                botKind: kind
            ))
        }
        merged.sort { lhs, rhs in
            if lhs.score != rhs.score { return lhs.score > rhs.score }
            return lhs.playerName.localizedCaseInsensitiveCompare(rhs.playerName) == .orderedAscending
        }
        merged = merged.enumerated().map { index, row in
            LeaderboardRow(
                rank: index + 1,
                playerName: row.playerName,
                gamePlayerID: row.gamePlayerID,
                teamPlayerID: row.teamPlayerID,
                score: row.score,
                isLocalPlayer: row.isLocalPlayer,
                gameCount: row.gameCount,
                botKind: row.botKind
            )
        }
        applyLocalH2HCacheToEloRows(merged, scheduleCloudJudge: false)
        rows = merged
        statusLabel.text = loadedStatus(for: merged, token: token)
    }

    /// « Top N » quand la page part du 1er. Sinon la plage de rangs réellement affichée.
    private func loadedStatus(for rows: [LeaderboardRow], token: ScoreBrowse) -> String {
        if rows.isEmpty { return token.emptyStatus }
        let others = rows.filter { !$0.isLocalPlayer }
        if others.isEmpty, token.showsZone, token.zone != .world {
            return BlomixL10n.leaderboardZoneEmpty
        }
        let ranks = rows.map(\.rank).filter { $0 > 0 }
        if let first = ranks.min(), let last = ranks.max(), first > 1 {
            return BlomixL10n.leaderboardRankWindow(from: first, to: last)
        }
        return BlomixL10n.leaderboardTopCount(rows.count)
    }

    /// Centre le joueur s'il a un score. Sinon la liste reste en haut.
    private func applyLeaderboardFocus(to rows: [LeaderboardRow]) {
        let focus = rows.contains { $0.isLocalPlayer && $0.score > 0 }
        focusLocalPlayerOnNextLayout = focus
        if focus {
            focusLocalPlayerRowIfReady(forceLayout: true)
        } else if tableView.contentOffset.y != 0 {
            tableView.setContentOffset(.zero, animated: false)
        }
    }

    private func focusLocalPlayerRowIfReady(forceLayout: Bool) {
        guard focusLocalPlayerOnNextLayout, !rows.isEmpty else { return }
        guard let index = rows.firstIndex(where: { $0.isLocalPlayer && $0.score > 0 }) else {
            focusLocalPlayerOnNextLayout = false
            return
        }
        if forceLayout {
            tableView.layoutIfNeeded()
        }
        guard tableView.bounds.height > 1, tableView.numberOfRows(inSection: 0) > index else { return }
        focusLocalPlayerOnNextLayout = false
        tableView.scrollToRow(at: IndexPath(row: index, section: 0), at: .middle, animated: false)
    }

    private func showLeaderboardFailure(_ status: String) {
        focusLocalPlayerOnNextLayout = false
        setLoading(false)
        statusLabel.text = status
        rows = []
    }

    private func makeRows(
        from snaps: [LeaderboardEntrySnap],
        showsGameCount: Bool,
        localAvgGameCount: Int,
        localGameID: String,
        localStableID: String
    ) -> [LeaderboardRow] {
        snaps.map { snap in
            let isLocal = snap.teamOrGameID == localStableID
                || (!snap.gamePlayerID.isEmpty && snap.gamePlayerID == localGameID)
            let count: Int
            if showsGameCount, snap.gameCount == 0, isLocal {
                count = localAvgGameCount
            } else {
                count = snap.gameCount
            }
            return LeaderboardRow(
                rank: snap.rank,
                playerName: snap.playerName,
                gamePlayerID: snap.gamePlayerID,
                teamPlayerID: snap.teamPlayerID,
                score: snap.score,
                isLocalPlayer: isLocal,
                gameCount: count
            )
        }
    }

    private func publishEntrySnaps(
        _ snaps: [LeaderboardEntrySnap],
        token: ScoreBrowse,
        showsGameCount: Bool,
        localAvgGameCount: Int,
        localGameID: String,
        localStableID: String
    ) {
        guard browse == token else { return }
        let mapped = makeRows(
            from: snaps,
            showsGameCount: showsGameCount,
            localAvgGameCount: localAvgGameCount,
            localGameID: localGameID,
            localStableID: localStableID
        )
        setLoading(false)
        statusLabel.text = loadedStatus(for: mapped, token: token)
        rows = mapped
        applyLeaderboardFocus(to: mapped)
    }

    private func loadLeaderboardEntries(boardID: String, token: ScoreBrowse) {
        // Valeurs MainActor lues *avant* les callbacks non-isolés GameKit.
        let showsGameCount = token.metric == .total
        let playerScope: GKLeaderboard.PlayerScope = .global
        let timeScope = token.effectivePeriod.timeScope
        let localAvgGameCount = showsGameCount ? ScoreManager.shared.localGameCount() : 0
        let localPlayer = GKLocalPlayer.local
        let localGameID = localPlayer.gamePlayerID
        let localStableID = localPlayer.teamPlayerID.isEmpty ? localGameID : localPlayer.teamPlayerID

        let weakVC = WeakLeaderboardVC(self)

        GKLeaderboard.loadLeaderboards(IDs: [boardID]) { leaderboards, error in
            if let error {
                let message = error.localizedDescription
                Task { @MainActor in
                    guard let vc = weakVC.value, vc.browse == token else { return }
                    vc.showLeaderboardFailure(BlomixL10n.leaderboardGcError(message))
                }
                return
            }

            guard let leaderboard = leaderboards?.first else {
                Task { @MainActor in
                    guard let vc = weakVC.value, vc.browse == token else { return }
                    vc.showLeaderboardFailure(BlomixL10n.leaderboardNotFound)
                }
                return
            }

            let boardBox = HeldLeaderboard(board: leaderboard)
            // Le premier appel donne le rang local même s'il est hors du top 100.
            boardBox.board.loadEntries(
                for: playerScope,
                timeScope: timeScope,
                range: NSRange(location: 1, length: LeaderboardEntryWindow.pageSize)
            ) { localEntry, rankedEntries, totalPlayerCount, loadError in
                if let loadError {
                    let message = loadError.localizedDescription
                    Task { @MainActor in
                        guard let vc = weakVC.value, vc.browse == token else { return }
                        vc.showLeaderboardFailure(BlomixL10n.leaderboardLoadError(message))
                    }
                    return
                }

                let page = LeaderboardEntrySnaps.make(from: rankedEntries ?? [], showsGameCount: showsGameCount)
                let local = localEntry.map { LeaderboardEntrySnaps.make($0, showsGameCount: showsGameCount) }
                Task { @MainActor in
                    guard let vc = weakVC.value else { return }
                    vc.presentCenteredEntries(
                        board: boardBox,
                        playerScope: playerScope,
                        timeScope: timeScope,
                        firstPage: page,
                        local: local,
                        totalPlayerCount: totalPlayerCount,
                        token: token,
                        showsGameCount: showsGameCount,
                        localAvgGameCount: localAvgGameCount,
                        localGameID: localGameID,
                        localStableID: localStableID,
                        weakVC: weakVC
                    )
                }
            }
        }
    }

    /// Affiche la page 1 si elle contient déjà le joueur au milieu, sinon recharge la fenêtre centrée.
    private func presentCenteredEntries(
        board: HeldLeaderboard,
        playerScope: GKLeaderboard.PlayerScope,
        timeScope: GKLeaderboard.TimeScope,
        firstPage: [LeaderboardEntrySnap],
        local: LeaderboardEntrySnap?,
        totalPlayerCount: Int,
        token: ScoreBrowse,
        showsGameCount: Bool,
        localAvgGameCount: Int,
        localGameID: String,
        localStableID: String,
        weakVC: WeakLeaderboardVC
    ) {
        guard browse == token else { return }
        let localRank = (local?.score ?? 0) > 0 ? local?.rank : nil
        let total = max(totalPlayerCount, firstPage.count, (local?.score ?? 0) > 0 ? 1 : 0)
        guard let window = LeaderboardEntryWindow.centered(
            rank: localRank,
            total: total,
            pageSize: LeaderboardEntryWindow.pageSize
        ) else {
            publishEntrySnaps(
                [],
                token: token,
                showsGameCount: showsGameCount,
                localAvgGameCount: localAvgGameCount,
                localGameID: localGameID,
                localStableID: localStableID
            )
            return
        }

        let publishFirstPage = {
            self.publishEntrySnaps(
                LeaderboardEntrySnaps.merging(local, into: firstPage),
                token: token,
                showsGameCount: showsGameCount,
                localAvgGameCount: localAvgGameCount,
                localGameID: localGameID,
                localStableID: localStableID
            )
        }
        guard window.startRank > 1 else {
            publishFirstPage()
            return
        }

        board.board.loadEntries(
            for: playerScope,
            timeScope: timeScope,
            range: window.range
        ) { localEntry, rankedEntries, _, loadError in
            let fallback = LeaderboardEntrySnaps.merging(local, into: firstPage)
            let page: [LeaderboardEntrySnap]
            if loadError != nil {
                page = fallback
            } else {
                let loaded = LeaderboardEntrySnaps.make(from: rankedEntries ?? [], showsGameCount: showsGameCount)
                let kept = localEntry.map { LeaderboardEntrySnaps.make($0, showsGameCount: showsGameCount) } ?? local
                page = loaded.isEmpty ? fallback : LeaderboardEntrySnaps.merging(kept, into: loaded)
            }
            Task { @MainActor in
                guard let vc = weakVC.value else { return }
                vc.publishEntrySnaps(
                    page,
                    token: token,
                    showsGameCount: showsGameCount,
                    localAvgGameCount: localAvgGameCount,
                    localGameID: localGameID,
                    localStableID: localStableID
                )
            }
        }
    }

    /// H2H Elo : **un** decode cache, puis lookups. `cellForRow` / scroll = 0 CloudKit.
    /// Le juge cloud (1 vague idle) n’est lancé qu’à l’arrivée des lignes, pas au reload cache.
    private func applyLocalH2HCacheToEloRows(_ rows: [LeaderboardRow], scheduleCloudJudge: Bool) {
        eloH2HByLookupKey = BlomixPvPH2HManager.shared.precomputedLightTotals(
            idGroups: rows.map(\.h2hLookupIDs),
            displayNames: rows.map(\.playerName)
        )
        guard scheduleCloudJudge else { return }
        let remoteRows = rows.filter { !$0.isLocalPlayer && $0.botKind == nil }
        BlomixPvPH2HManager.shared.scheduleEloIdleReconcile(
            idGroups: remoteRows.map(\.h2hLookupIDs),
            displayNames: remoteRows.map(\.playerName)
        )
    }

    // MARK: - UITableViewDataSource

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        userAdjustedLeaderboardScroll = true
        focusLocalPlayerOnNextLayout = false
    }

    func scrollViewDidScrollToTop(_ scrollView: UIScrollView) {
        userAdjustedLeaderboardScroll = true
        focusLocalPlayerOnNextLayout = false
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        rows.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let row = rows[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "LeaderboardCell", for: indexPath)
        cell.backgroundColor = row.isLocalPlayer ? BlomixAppearance.tableRowHighlight : UIColor.clear
        cell.selectionStyle = .none
        cell.accessoryView = nil

        let h2hForRow: BlomixPvPH2HTotals? = {
            guard browse.metric == .elo, !row.isLocalPlayer else { return nil }
            let key = BlomixPvPH2HManager.lightLookupKey(forRemoteIDs: row.h2hLookupIDs)
            return eloH2HByLookupKey[key]
        }()

        var content = UIListContentConfiguration.subtitleCell()
        if row.botKind != nil {
            content.text = "#\(row.rank)  \(row.playerName)  \(BlomixL10n.pvpBotsBadge)"
            cell.accessibilityLabel = "#\(row.rank) \(row.playerName), BOT"
        } else {
            content.text = "#\(row.rank)  \(row.playerName)"
            cell.accessibilityLabel = nil
        }
        // 2ᵉ ligne : score Elo uniquement — le H2H `X - Y` est à côté de « Défier ».
        content.secondaryText = browse.secondaryText(for: row.score)
        content.textProperties.color = BlomixAppearance.primaryText
        content.secondaryTextProperties.color = row.isLocalPlayer
            ? BlomixAppearance.primaryText
            : BlomixAppearance.secondaryText
        // Podium : même visage que le classement du jour (Changa, ou Chelsea en Encre), taille décroissante.
        switch row.rank {
        case 1: content.textProperties.font = BlomixTypography.displayFont(size: 24)
        case 2: content.textProperties.font = BlomixTypography.displayFont(size: 21)
        case 3: content.textProperties.font = BlomixTypography.displayFont(size: 18)
        default:
            content.textProperties.font = FontTheme.gameFont(size: 16, fallbackWeight: row.isLocalPlayer ? .bold : .regular)
        }
        content.secondaryTextProperties.font = FontTheme.gameFont(size: 13, fallbackWeight: .medium)
        cell.contentConfiguration = content

        // Nombre de parties du total Arcade — affiché à droite de la ligne.
        if browse.metric == .total && row.gameCount > 0 {
            let countLabel = UILabel()
            countLabel.text = BlomixL10n.leaderboardAvgGameCount(row.gameCount)
            countLabel.font = FontTheme.gameFont(size: 12, fallbackWeight: .regular)
            countLabel.textColor = row.isLocalPlayer ? BlomixAppearance.primaryText : BlomixAppearance.tertiaryText
            countLabel.textAlignment = .right
            countLabel.sizeToFit()
            cell.accessoryView = countLabel
            return cell
        }

        // Bouton "Défier" (+ score H2H ou « - » à gauche) sur l'onglet Elo.
        if browse.metric == .elo && !row.isLocalPlayer {
            if row.botKind != nil {
                cell.accessoryView = makeEloBotPlayAccessory(rowIndex: indexPath.row)
            } else if onMatch != nil {
                cell.accessoryView = makeEloChallengeAccessory(rowIndex: indexPath.row, h2h: h2hForRow)
            }
        }
        return cell
    }

    private func makeEloBotPlayAccessory(rowIndex: Int) -> UIView {
        let btn = BlomixUIButton(type: .system)
        btn.setTitle(BlomixL10n.pvpBotsPlay, for: .normal)
        BlomixUIDestinationButtonStyle.applyNavigationButtonStyle(to: btn)
        BlomixUIDestinationButtonStyle.applyContentInsets(UIEdgeInsets(top: 6, left: 14, bottom: 6, right: 14), to: btn)
        btn.titleLabel?.font = FontTheme.gameFont(size: 14, fallbackWeight: .semibold)
        btn.tag = rowIndex
        btn.addTarget(self, action: #selector(challengeTapped(_:)), for: .touchUpInside)
        btn.sizeToFit()
        let btnW = ceil(btn.bounds.width * 1.5)
        let btnH = btn.bounds.height
        btn.frame = CGRect(origin: .zero, size: CGSize(width: btnW, height: btnH))
        return btn
    }

    /// Accessory Elo : `[ X - Y ][ Défier ]` si historique H2H, sinon bouton seul.
    private func makeEloChallengeAccessory(rowIndex: Int, h2h: BlomixPvPH2HTotals?) -> UIView {
        let btn = BlomixUIButton(type: .system)
        btn.setTitle(BlomixL10n.pvpRecentChallenge, for: .normal)
        BlomixUIDestinationButtonStyle.applyNavigationButtonStyle(to: btn)
        BlomixUIDestinationButtonStyle.applyContentInsets(UIEdgeInsets(top: 6, left: 14, bottom: 6, right: 14), to: btn)
        btn.titleLabel?.font = FontTheme.gameFont(size: 14, fallbackWeight: .semibold)
        btn.tag = rowIndex
        btn.addTarget(self, action: #selector(challengeTapped(_:)), for: .touchUpInside)
        btn.sizeToFit()
        let btnW = ceil(btn.bounds.width * 1.5)
        let btnH = btn.bounds.height
        btn.frame = CGRect(origin: .zero, size: CGSize(width: btnW, height: btnH))

        guard let totals = h2h, totals.hasHistory else {
            return btn
        }

        let scoreLabel = UILabel()
        scoreLabel.font = FontTheme.gameFont(size: 13, fallbackWeight: .semibold)
        scoreLabel.textAlignment = .right
        scoreLabel.text = "\(totals.localWins) - \(totals.remoteWins)"
        if totals.localWins > totals.remoteWins {
            scoreLabel.textColor = UIColor(red: 0.22, green: 0.72, blue: 0.37, alpha: 1)
        } else if totals.localWins < totals.remoteWins {
            scoreLabel.textColor = UIColor(red: 0.90, green: 0.28, blue: 0.28, alpha: 1)
        } else {
            scoreLabel.textColor = BlomixAppearance.secondaryText
        }
        scoreLabel.sizeToFit()
        let scoreW = max(ceil(scoreLabel.bounds.width), 18)

        let gap: CGFloat = 8
        let h = max(scoreLabel.bounds.height, btnH, 34)
        let w = scoreW + gap + btnW
        let container = UIView(frame: CGRect(x: 0, y: 0, width: w, height: h))
        container.isUserInteractionEnabled = true
        scoreLabel.frame = CGRect(
            x: 0,
            y: (h - scoreLabel.bounds.height) / 2,
            width: scoreW,
            height: scoreLabel.bounds.height
        )
        btn.frame = CGRect(
            x: scoreW + gap,
            y: (h - btnH) / 2,
            width: btnW,
            height: btnH
        )
        container.addSubview(scoreLabel)
        container.addSubview(btn)
        return container
    }

    // MARK: - Invitation sortante

    /// Réapplique tokens chrome sur l’overlay d’invitation (au cas où le thème a changé depuis le load).
    private func applyInviteOverlayAppearance() {
        inviteOverlay.backgroundColor = BlomixAppearance.sceneBackground
        inviteStatusLabel.textColor = BlomixAppearance.secondaryText
        inviteHintLabel.textColor = BlomixAppearance.tertiaryText
        inviteCountdownLabel.textColor = BlomixAppearance.primaryText
        BlomixUIDestinationButtonStyle.applyNavigationButtonStyle(to: cancelInviteBtn)
    }

    @objc private func challengeTapped(_ sender: UIButton) {
        guard sender.tag < rows.count else { return }
        let row = rows[sender.tag]
        if let kind = row.botKind {
            onBotMatch?(kind)
            return
        }
        let player = eloGKPlayers[row.gamePlayerID]
            ?? (!row.teamPlayerID.isEmpty ? eloGKPlayers[row.teamPlayerID] : nil)
        guard let player else { return }
        showInviteOverlay(playerName: row.playerName, targetPlayerID: player.gamePlayerID)
        sendInvitation(to: player)
    }

    private func showInviteOverlay(playerName: String, targetPlayerID: String) {
        applyInviteOverlayAppearance()
        inviteStatusLabel.text = BlomixL10n.pvpRecentInviteSent(playerName)
        inviteHintLabel.text   = BlomixL10n.pvpRecentInviteHint
        inviteHintLabel.isHidden      = false
        inviteCountdownLabel.isHidden = false
        inviteOverlay.isHidden = false
        inviteSpinner.startAnimating()
        startCountdown(seconds: 60)
        NotificationCenter.default.post(
            name: .blomixPvPOutgoingInviteStateChanged,
            object: nil,
            userInfo: ["active": true, "targetPlayerID": targetPlayerID]
        )
    }

    private func hideInviteOverlay() {
        stopCountdown()
        inviteSpinner.stopAnimating(settle: false)
        inviteOverlay.isHidden = true
        notifyInviteEnded()
    }

    private func startCountdown(seconds: Int) {
        stopCountdown()
        countdownSecondsLeft = seconds
        inviteCountdownLabel.text    = "\(countdownSecondsLeft)"
        inviteHintLabel.isHidden     = false
        inviteCountdownLabel.isHidden = false
        countdownTick = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.countdownSecondsLeft = max(0, self.countdownSecondsLeft - 1)
                self.inviteCountdownLabel.text = "\(self.countdownSecondsLeft)"
            }
        }
    }

    private func stopCountdown() {
        countdownTick?.invalidate()
        countdownTick = nil
        inviteHintLabel.isHidden      = true
        inviteCountdownLabel.isHidden = true
    }

    private func notifyInviteEnded() {
        NotificationCenter.default.post(
            name: .blomixPvPOutgoingInviteStateChanged,
            object: nil,
            userInfo: ["active": false]
        )
    }

    @objc private func cancelInviteTapped() {
        inviteTimer?.invalidate()
        inviteTimer = nil
        GKMatchmaker.shared().cancel()
        pendingInviteMatch?.delegate = nil
        pendingInviteMatch?.disconnect()
        pendingInviteMatch = nil
        hideInviteOverlay()
    }

    private func sendInvitation(to player: GKPlayer) {
        let request = GKMatchRequest()
        request.minPlayers = 2
        request.maxPlayers = 2
        request.recipients = [player]

        inviteTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: false) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                GKMatchmaker.shared().cancel()
                self.pendingInviteMatch?.delegate = nil
                self.pendingInviteMatch?.disconnect()
                self.pendingInviteMatch = nil
                self.hideInviteOverlay()
                self.inviteStatusLabel.text = BlomixL10n.pvpRecentInviteFailed
                self.inviteOverlay.isHidden = false
            }
        }

        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                let match = try await GKMatchmaker.shared().findMatch(for: request)
                self.pendingInviteMatch = match
                match.delegate = self
                self.startRosterWatch(on: match)
            } catch {
                self.inviteTimer?.invalidate()
                self.inviteTimer = nil
                let msg = Self.inviteErrorMessage(from: error)
                self.hideInviteOverlay()
                self.inviteStatusLabel.text = msg
                self.inviteOverlay.isHidden = false
            }
        }
    }

    private func startRosterWatch(on match: GKMatch) {
        rosterWatcher.onReady = { [weak self] ready in
            self?.completeOutgoingInvite(ready)
        }
        rosterWatcher.onTimeout = { [weak self] in
            guard let self else { return }
            self.rosterWatcher.stop()
            self.inviteTimer?.invalidate()
            self.inviteTimer = nil
            self.pendingInviteMatch?.delegate = nil
            self.pendingInviteMatch = nil
            self.hideInviteOverlay()
            self.inviteStatusLabel.text = BlomixL10n.pvpRecentInviteFailed
            self.inviteOverlay.isHidden = false
        }
        rosterWatcher.start(match: match)
    }

    private func completeOutgoingInvite(_ match: GKMatch) {
        rosterWatcher.stop()
        inviteTimer?.invalidate()
        inviteTimer = nil
        pendingInviteMatch?.delegate = nil
        pendingInviteMatch = nil
        hideInviteOverlay()
        GKMatchmaker.shared().finishMatchmaking(for: match)
        onMatch?(match)
        if !isBeingDismissed, presentingViewController != nil {
            dismiss(animated: false)
        }
    }

    /// Traduit une erreur `findMatch` en message utilisateur.
    /// Détecte spécifiquement le code 5121 (joueurs n'ayant jamais joué ensemble) pour
    /// afficher un message explicatif plutôt que le message générique de GK.
    private static func inviteErrorMessage(from error: Error?) -> String {
        guard let nsError = error as NSError? else { return BlomixL10n.pvpRecentInviteFailed }
        // Erreur racine : code 8 "invalidPlayer" de GKErrorDomain
        // Cause sous-jacente : GKServerStatusCode 5121 "never played together"
        let isNeverPlayed: Bool = {
            if let underlying = nsError.userInfo[NSUnderlyingErrorKey] as? NSError,
               underlying.code == 5121 { return true }
            return nsError.domain == GKErrorDomain && nsError.code == 8
        }()
        if isNeverPlayed { return BlomixL10n.pvpLeaderboardInviteNotRecentPlayer }
        return BlomixL10n.pvpLobbyMatchmakingError(nsError.localizedDescription)
    }

}

// MARK: - GKMatchDelegate (invitation sortante depuis leaderboard)

extension LeaderboardViewController: GKMatchDelegate {
    nonisolated func match(_ match: GKMatch, didReceive data: Data, fromRemotePlayer player: GKPlayer) {}

    nonisolated func match(_ match: GKMatch, player: GKPlayer, didChange state: GKPlayerConnectionState) {
        let box = BlomixPvPGKMatchBox(match: match)
        Task { @MainActor [weak self] in
            guard let self else { return }
            if state == .connected {
                self.rosterWatcher.noteConnected()
            }
        }
    }

    nonisolated func match(_ match: GKMatch, didFailWithError error: Error?) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.inviteTimer?.invalidate()
            self.inviteTimer = nil
            self.pendingInviteMatch = nil
            self.hideInviteOverlay()
            let msg = error.map { BlomixL10n.pvpLobbyMatchmakingError($0.localizedDescription) }
                ?? BlomixL10n.pvpRecentInviteFailed
            self.inviteStatusLabel.text = msg
            self.inviteOverlay.isHidden = false
        }
    }
}

// MARK: - Règles / crédits (texte long, modal comme Settings)

/// Texte brut multiligne (`rules.txt`, `credits.txt`) : même présentation que les autres écrans UIKit plein écran.
@MainActor
final class BlomixPlainTextModalViewController: UIViewController {

    private let screenTitle: String
    private let body: String
    private let showStartupGuideToggle: Bool

    @MainActor
    private enum FontTheme {
        static func gameFont(size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
            BlomixTypography.uiFont(size: size, weight: weight)
        }
    }

    private let closeButton = BlomixUIButton()
    private let titleLabel = UILabel()
    private let textView = UITextView()
    private let guideFooter = UIStackView()
    private let guideSwitch = UISwitch()
    private let guideLabel = UILabel()

    init(screenTitle: String, body: String, showStartupGuideToggle: Bool = false) {
        self.screenTitle = screenTitle
        self.body = body
        self.showStartupGuideToggle = showStartupGuideToggle
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:)") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = BlomixAppearance.sceneBackground
        addAmbientBlocksBackground(density: .low)

        titleLabel.text = screenTitle
        titleLabel.textColor = BlomixAppearance.primaryText
        titleLabel.font = FontTheme.gameFont(size: 28, weight: .bold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        closeButton.setTitle(BlomixL10n.close, for: .normal)
        BlomixUIDestinationButtonStyle.applyNavigationButtonStyle(to: closeButton)
        BlomixUIDestinationButtonStyle.applyContentInsets(UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12), to: closeButton)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(closeButton)

        textView.text = body
        textView.textColor = BlomixAppearance.primaryText
        textView.font = FontTheme.gameFont(size: 14, weight: .regular)
        textView.backgroundColor = .clear
        textView.isEditable = false
        textView.isSelectable = true
        textView.isScrollEnabled = true
        textView.showsVerticalScrollIndicator = true
        // Sombre → indicateur clair ; Clair → indicateur sombre (lisibilité sur fond crème).
        textView.indicatorStyle = BlomixAppearance.isDark ? .white : .black
        textView.dataDetectorTypes = []
        textView.textContainerInset = UIEdgeInsets(top: 8, left: 4, bottom: 16, right: 4)
        textView.textContainer.lineFragmentPadding = 0
        textView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(textView)

        var constraints: [NSLayoutConstraint] = [
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            closeButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),

            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: closeButton.leadingAnchor, constant: -12),

            textView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            textView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            textView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
        ]

        if showStartupGuideToggle {
            guideSwitch.onTintColor = UIColor(red: 0.72, green: 0.53, blue: 0.04, alpha: 1)
            guideSwitch.isOn = !UserDefaults.standard.hasSeenGameTutorial
            guideSwitch.addTarget(self, action: #selector(guideSwitchChanged(_:)), for: .valueChanged)

            guideLabel.text = BlomixL10n.rulesShowGuidesAtStart
            guideLabel.textColor = BlomixAppearance.secondaryText
            guideLabel.font = FontTheme.gameFont(size: 14, weight: .regular)
            guideLabel.numberOfLines = 0

            guideFooter.axis = .horizontal
            guideFooter.spacing = 12
            guideFooter.alignment = .center
            guideFooter.translatesAutoresizingMaskIntoConstraints = false
            guideFooter.addArrangedSubview(guideSwitch)
            guideFooter.addArrangedSubview(guideLabel)
            view.addSubview(guideFooter)

            constraints += [
                guideFooter.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
                guideFooter.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16),
                guideFooter.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
                textView.bottomAnchor.constraint(equalTo: guideFooter.topAnchor, constant: -12),
            ]
        } else {
            constraints.append(textView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12))
        }

        NSLayoutConstraint.activate(constraints)
    }

    override var keyCommands: [UIKeyCommand]? {
        [UIKeyCommand(input: UIKeyCommand.inputEscape, modifierFlags: [], action: #selector(closeTapped))]
    }

    @objc private func closeTapped() {
        NotificationCenter.default.post(name: .blomixModalWillDismiss, object: nil)
        dismiss(animated: true) {
            NotificationCenter.default.post(name: .blomixModalDidDismiss, object: nil)
        }
    }

    @objc private func guideSwitchChanged(_ sender: UISwitch) {
        UserDefaults.standard.hasSeenGameTutorial = !sender.isOn
    }
}

// MARK: - Settings (écran réglages : volume + skins)

extension UIColor {
    /// Hex `#RRGGBB` pour persistance du skin Perso (sRGB).
    func blomixHexForPersoSave(traitCollection: UITraitCollection) -> String? {
        let c = resolvedColor(with: traitCollection)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard c.getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
        return String(
            format: "#%02X%02X%02X",
            Int(max(0, min(255, round(r * 255)))),
            Int(max(0, min(255, round(g * 255)))),
            Int(max(0, min(255, round(b * 255))))
        )
    }
}

fileprivate func blomixSettingsHexUIColor(_ raw: String) -> UIColor? {
    var s = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    if s.hasPrefix("#") { s.removeFirst() }
    guard s.count == 6, let v = UInt32(s, radix: 16) else { return nil }
    let r = CGFloat((v >> 16) & 0xff) / 255
    let g = CGFloat((v >> 8) & 0xff) / 255
    let b = CGFloat(v & 0xff) / 255
    return UIColor(red: r, green: g, blue: b, alpha: 1)
}

@MainActor
final class BlomixGridSoundSlider: UIView {

    var value: Float = 1 {
        didSet { setNeedsLayout(); updateThumb(animated: false); updateFill() }
    }

    var onValueChange: ((Float) -> Void)?

    private let trackHeight: CGFloat = 6
    private let thumbW: CGFloat = 22
    private let thumbH: CGFloat = 22

    private let track = UIView()
    private let gradient = BlomixSkinGradientLayer()
    private let grayFill = CALayer()
    private let lip = CALayer()
    private let thumb = UIView()
    private var lastLipSize: CGSize = .zero

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear

        track.isUserInteractionEnabled = false
        track.clipsToBounds = true
        track.layer.addSublayer(gradient)
        grayFill.backgroundColor = BlomixAppearance.progressTrack.cgColor
        grayFill.actions = ["position": NSNull(), "bounds": NSNull(), "frame": NSNull()]
        track.layer.addSublayer(grayFill)
        lip.contentsGravity = .resize
        lip.actions = ["contents": NSNull()]
        track.layer.addSublayer(lip)
        BlomixSkinGradientClock.shared.register(gradient)
        addSubview(track)

        thumb.backgroundColor = BlomixSkinCatalog.shared.bloxUIColor(forNormalizedKey: "orange")
            ?? blomixSettingsHexUIColor("#F4A261")
            ?? .orange
        thumb.layer.cornerRadius = 4
        thumb.layer.borderWidth = 1
        thumb.layer.borderColor = BlomixAppearance.chipBorder.cgColor
        addSubview(thumb)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        thumb.addGestureRecognizer(pan)
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTrackTap(_:)))
        addGestureRecognizer(tap)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:)") }

    override func layoutSubviews() {
        super.layoutSubviews()
        let cy = bounds.midY
        track.frame = CGRect(x: 0, y: cy - trackHeight / 2, width: bounds.width, height: trackHeight)
        let cap = trackHeight / 2
        track.layer.cornerRadius = cap
        gradient.frame = track.bounds
        lip.frame = track.bounds
        let lipKey = CGSize(width: track.bounds.width.rounded(), height: track.bounds.height.rounded())
        if lipKey != lastLipSize, track.bounds.width > 1, track.bounds.height > 1 {
            lastLipSize = lipKey
            lip.contents = BlomixButtonRelief.wellInnerShadowImage(
                size: track.bounds.size,
                cornerRadius: cap
            ).cgImage
        }
        updateFill()
        updateThumb(animated: false)
        bringSubviewToFront(thumb)
    }

    private func thumbX(for value: Float) -> CGFloat {
        let t = CGFloat(min(1, max(0, value)))
        let inset = thumbW / 2
        return inset + (bounds.width - thumbW * 2) * t + thumbW / 2
    }

    private func updateThumb(animated: Bool) {
        let tx = thumbX(for: value)
        let r = CGRect(x: tx - thumbW / 2, y: bounds.midY - thumbH / 2, width: thumbW, height: thumbH)
        if animated {
            UIView.animate(withDuration: 0.12) { self.thumb.frame = r }
        } else {
            thumb.frame = r
        }
    }

    /// Gauche du curseur : puits dégradé skin. Droite : gouttière `progressTrack`.
    private func updateFill() {
        let split = min(max(thumbX(for: value), 0), track.bounds.width)
        grayFill.frame = CGRect(
            x: split,
            y: 0,
            width: max(0, track.bounds.width - split),
            height: trackHeight
        )
    }

    func refreshChrome() {
        grayFill.backgroundColor = BlomixAppearance.progressTrack.cgColor
        thumb.layer.borderColor = BlomixAppearance.chipBorder.cgColor
        lastLipSize = .zero
        setNeedsLayout()
    }

    private func valueFromSceneX(_ x: CGFloat) -> Float {
        let inset = thumbW / 2
        let usable = bounds.width - thumbW * 2
        guard usable > 1 else { return 0 }
        let t = (x - inset) / usable
        return Float(min(1, max(0, t)))
    }

    @objc private func handlePan(_ g: UIPanGestureRecognizer) {
        let x = g.location(in: self).x
        value = valueFromSceneX(x)
        onValueChange?(value)
        setNeedsLayout()
    }

    @objc private func handleTrackTap(_ g: UITapGestureRecognizer) {
        let x = g.location(in: self).x
        value = valueFromSceneX(x)
        onValueChange?(value)
        setNeedsLayout()
    }
}

@MainActor
private final class RelativeSoundMixRowView: UIView {

    private let titleLabel = UILabel()
    private let percentLabel = UILabel()
    private let slider = BlomixGridSoundSlider()
    private let soundName: String

    init(soundName: String) {
        self.soundName = soundName
        super.init(frame: .zero)

        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = BlomixAppearance.panelFill
        layer.cornerRadius = 8
        layer.borderWidth = 0.5
        layer.borderColor = BlomixAppearance.chipBorder.cgColor
        directionalLayoutMargins = NSDirectionalEdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12)

        titleLabel.text = BlomixL10n.settingsSoundName(forSoundNamed: soundName)
        titleLabel.textColor = BlomixAppearance.primaryText
        titleLabel.font = BlomixTypography.uiFont(size: 15, weight: .medium)
        titleLabel.numberOfLines = 2

        percentLabel.textColor = BlomixAppearance.secondaryText
        percentLabel.font = BlomixTypography.uiFont(size: 13, weight: .regular)
        percentLabel.textAlignment = .right

        slider.translatesAutoresizingMaskIntoConstraints = false
        slider.value = BlomixAudioMixSettings.shared.relativeVolume(forSoundNamed: soundName)
        slider.onValueChange = { [weak self] value in
            BlomixAudioMixSettings.shared.setRelativeVolume(value, forSoundNamed: soundName)
            self?.updatePercentLabel(value)
        }
        slider.heightAnchor.constraint(equalToConstant: 44).isActive = true

        let headerStack = UIStackView(arrangedSubviews: [titleLabel, percentLabel])
        headerStack.axis = .horizontal
        headerStack.alignment = .center
        headerStack.spacing = 12
        headerStack.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [headerStack, slider])
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: layoutMarginsGuide.topAnchor),
            stack.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: layoutMarginsGuide.bottomAnchor),
            percentLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 52),
        ])

        updatePercentLabel(slider.value)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:)") }

    private func updatePercentLabel(_ value: Float) {
        percentLabel.text = BlomixL10n.settingsSoundPercent(Int(round(value * 100)))
    }
}

// MARK: -

@MainActor
final class SoundMixSettingsViewController: UIViewController {

    @MainActor
    private enum FontTheme {
        static func gameFont(size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
            BlomixTypography.uiFont(size: size, weight: weight)
        }
    }

    private let closeButton = BlomixUIButton()
    private let titleLabel = UILabel()
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = BlomixAppearance.sceneBackground
        addAmbientBlocksBackground(density: .low)

        titleLabel.text = BlomixL10n.settingsSoundMixTitle
        titleLabel.textColor = BlomixAppearance.primaryText
        titleLabel.font = BlomixTypography.displayFont(size: 28, weight: .bold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        closeButton.setTitle(BlomixL10n.close, for: .normal)
        BlomixUIDestinationButtonStyle.applyNavigationButtonStyle(to: closeButton)
        BlomixUIDestinationButtonStyle.applyContentInsets(UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12), to: closeButton)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(closeButton)

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.spacing = 12
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        for soundName in BlomixAudioMixSettings.adjustableSoundNames {
            contentStack.addArrangedSubview(RelativeSoundMixRowView(soundName: soundName))
        }

        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            closeButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),

            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: closeButton.leadingAnchor, constant: -12),

            scrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
        ])
    }

    override var keyCommands: [UIKeyCommand]? {
        [UIKeyCommand(input: UIKeyCommand.inputEscape, modifierFlags: [], action: #selector(closeTapped))]
    }

    @objc private func closeTapped() {
        dismiss(animated: true)
    }
}

/// Ligne de réglage de volume maître (Sons ou Musique) : carte grise, label, % et tirette.
@MainActor
private final class BlomixMasterVolumeRowView: UIView {
    private let titleLabel   = UILabel()
    private let percentLabel = UILabel()
    private let slider       = BlomixGridSoundSlider()

    var onValueChange: ((Float) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = BlomixAppearance.panelFill
        layer.cornerRadius = 8
        layer.borderWidth = 0.5
        layer.borderColor = BlomixAppearance.chipBorder.cgColor
        directionalLayoutMargins = NSDirectionalEdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12)

        titleLabel.textColor = BlomixAppearance.primaryText
        titleLabel.font = BlomixTypography.displayFont(size: 15)

        percentLabel.textColor = BlomixAppearance.secondaryText
        percentLabel.font = BlomixTypography.uiFont(size: 13, weight: .regular)
        percentLabel.textAlignment = .right

        slider.translatesAutoresizingMaskIntoConstraints = false
        slider.onValueChange = { [weak self] value in
            self?.updatePercent(value)
            self?.onValueChange?(value)
        }
        slider.heightAnchor.constraint(equalToConstant: 36).isActive = true

        let headerStack = UIStackView(arrangedSubviews: [titleLabel, percentLabel])
        headerStack.axis = .horizontal
        headerStack.alignment = .center
        headerStack.spacing = 12
        headerStack.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [headerStack, slider])
        stack.axis = .vertical
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: layoutMarginsGuide.topAnchor),
            stack.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: layoutMarginsGuide.bottomAnchor),
            percentLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 52),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:)") }

    func configure(title: String, value: Float) {
        titleLabel.text = title
        slider.value = value
        updatePercent(value)
    }

    func refreshChrome() {
        backgroundColor = BlomixAppearance.panelFill
        layer.borderColor = BlomixAppearance.chipBorder.cgColor
        titleLabel.textColor = BlomixAppearance.primaryText
        titleLabel.font = BlomixTypography.displayFont(size: 15)
        percentLabel.textColor = BlomixAppearance.secondaryText
        percentLabel.font = BlomixTypography.uiFont(size: 13, weight: .regular)
        slider.refreshChrome()
    }

    private func updatePercent(_ value: Float) {
        percentLabel.text = BlomixL10n.settingsSoundPercent(Int(round(value * 100)))
    }
}

// MARK: -

@MainActor
final class SettingsViewController: UIViewController, UIColorPickerViewControllerDelegate {

    @MainActor
    private enum FontTheme {
        static func gameFont(size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
            BlomixTypography.uiFont(size: size, weight: weight)
        }
    }

    private let closeButton       = BlomixUIButton()
    private let titleView         = BlomixCutoutTitleView(text: BlomixL10n.settingsTitle, fontSize: 28)
    private let scrollView        = UIScrollView()
    private let contentStack      = UIStackView()
    private let soundsVolumeRow   = BlomixMasterVolumeRowView()
    private let musicVolumeRow    = BlomixMasterVolumeRowView()
    private let soundSectionLabel = UILabel()
    private let appearanceSectionLabel = UILabel()
    private let colorsSectionLabel = UILabel()
    private let appearanceStack = UIStackView()
    private let neonHost = UIStackView()
    private let skinsStack = UIStackView()
    private var persoPickerSlot: BlomixPersoColorSlot?
    private var persoPickerSkinId: String = BlomixSkinCatalog.persoSkinId

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = BlomixAppearance.sceneBackground
        addAmbientBlocksBackground(density: .low)

        view.addSubview(titleView)

        closeButton.setTitle(BlomixL10n.close, for: .normal)
        BlomixUIDestinationButtonStyle.applyNavigationButtonStyle(to: closeButton)
        BlomixUIDestinationButtonStyle.applyContentInsets(UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12), to: closeButton)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(closeButton)

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.spacing = 18
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        configureSectionHeading(soundSectionLabel, text: BlomixL10n.settingsSoundSection)
        contentStack.addArrangedSubview(soundSectionLabel)

        soundsVolumeRow.configure(
            title: BlomixL10n.settingsSoundsSliderLabel,
            value: BlomixMatchAudioSettings.shared.masterVolume
        )
        soundsVolumeRow.onValueChange = { v in
            BlomixMatchAudioSettings.shared.masterVolume = v
        }
        contentStack.addArrangedSubview(soundsVolumeRow)

        musicVolumeRow.configure(
            title: BlomixL10n.settingsMusicSliderLabel,
            value: BlomixMatchAudioSettings.shared.masterMusicVolume
        )
        musicVolumeRow.onValueChange = { v in
            BlomixMatchAudioSettings.shared.masterMusicVolume = v
        }
        contentStack.addArrangedSubview(musicVolumeRow)

        configureSectionHeading(appearanceSectionLabel, text: BlomixL10n.settingsAppearanceSection)
        contentStack.addArrangedSubview(appearanceSectionLabel)

        appearanceStack.axis = .horizontal
        appearanceStack.spacing = 10
        appearanceStack.distribution = .fillEqually
        contentStack.addArrangedSubview(appearanceStack)
        neonHost.axis = .vertical
        neonHost.spacing = 6
        contentStack.addArrangedSubview(neonHost)
        rebuildAppearanceRow()

        configureSectionHeading(colorsSectionLabel, text: BlomixL10n.settingsColorsSection)
        contentStack.addArrangedSubview(colorsSectionLabel)

        skinsStack.axis = .vertical
        skinsStack.spacing = 10
        contentStack.addArrangedSubview(skinsStack)
        rebuildSkinRows()
        #if DEBUG
        installSuperUnlockDebugRows()
        #endif
        refreshTypography()

        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-BlomixOpenSettings") {
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                let rect = self.neonHost.convert(self.neonHost.bounds, to: self.scrollView)
                self.scrollView.scrollRectToVisible(rect.insetBy(dx: 0, dy: -24), animated: false)
            }
        }
        #endif

        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            closeButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),

            titleView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            titleView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleView.trailingAnchor.constraint(lessThanOrEqualTo: closeButton.leadingAnchor, constant: -12),

            scrollView.topAnchor.constraint(equalTo: titleView.bottomAnchor, constant: 20),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
        ])
    }

    private func configureSectionHeading(_ label: UILabel, text: String) {
        label.text = text
        label.textColor = BlomixAppearance.secondaryText
        label.font = BlomixTypography.displayFont(size: 16)
    }

    private func refreshTypography() {
        view.backgroundColor = BlomixAppearance.sceneBackground
        configureSectionHeading(soundSectionLabel, text: BlomixL10n.settingsSoundSection)
        configureSectionHeading(appearanceSectionLabel, text: BlomixL10n.settingsAppearanceSection)
        configureSectionHeading(colorsSectionLabel, text: BlomixL10n.settingsColorsSection)
        BlomixUIDestinationButtonStyle.applyNavigationButtonStyle(to: closeButton)
    }

    #if DEBUG
    /// Absent du binaire Release. Force le déblocage, ou remet la série à zéro sans re-seeder.
    private func installSuperUnlockDebugRows() {
        let heading = UILabel()
        configureSectionHeading(heading, text: "DEBUG")
        contentStack.addArrangedSubview(heading)
        contentStack.addArrangedSubview(makeSuperDebugButton(title: "Débloquer le Défi Super") {
            BlomixSuperUnlock.debugForceUnlock()
        })
        contentStack.addArrangedSubview(makeSuperDebugButton(title: "Remettre la série Super à 0") {
            BlomixSuperUnlock.debugReset()
        })
        contentStack.addArrangedSubview(makeSuperDebugButton(title: "Débloquer Néon Arcade") { [weak self] in
            BlomixNeonUnlock.debugForceUnlock()
            self?.rebuildAppearanceRow()
        })
        contentStack.addArrangedSubview(makeSuperDebugButton(title: "Remettre Néon à zéro") { [weak self] in
            BlomixNeonUnlock.debugReset()
            self?.refreshTypography()
            self?.rebuildAppearanceRow()
            self?.rebuildSkinRows()
        })
        contentStack.addArrangedSubview(makeSuperDebugButton(title: "Néon : 412 350 points") { [weak self] in
            BlomixNeonUnlock.debugSetTotal(412_350)
            self?.refreshTypography()
            self?.rebuildAppearanceRow()
        })
    }

    private func makeSuperDebugButton(title: String, action: @escaping () -> Void) -> UIButton {
        let btn = BlomixUIButton()
        btn.setTitle(title, for: .normal)
        BlomixUIDestinationButtonStyle.apply(to: btn, fontSize: 16, weight: .medium)
        BlomixUIDestinationButtonStyle.applyContentInsets(UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16), to: btn)
        btn.addAction(UIAction { _ in action() }, for: .touchUpInside)
        return btn
    }
    #endif

    /// Une ligne : Encre (Encre clair), Sombre (Classique sombre), Clair (Classique clair).
    /// Le chrome de chaque pastille suit le mode déjà choisi, pas sa place dans la ligne.
    private func rebuildAppearanceRow() {
        appearanceStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let look = BlomixLook.current
        appearanceStack.addArrangedSubview(makeAppearanceChip(
            title: BlomixL10n.settingsVisualStyleNew,
            selected: look == .ink,
            look: .ink
        ))
        appearanceStack.addArrangedSubview(makeAppearanceChip(
            title: BlomixL10n.settingsAppearanceDark,
            selected: look == .classicDark,
            look: .classicDark
        ))
        appearanceStack.addArrangedSubview(makeAppearanceChip(
            title: BlomixL10n.settingsAppearanceLight,
            selected: look == .classicLight,
            look: .classicLight
        ))
        rebuildNeonRow(look: look)
    }

    /// Deuxième ligne : Néon ne compresse pas Encre, Sombre et Clair.
    private func rebuildNeonRow(look: BlomixLook) {
        neonHost.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let unlocked = BlomixNeonUnlock.isUnlocked()
        let chip = makeAppearanceChip(
            title: BlomixL10n.settingsVisualStyleNeon,
            selected: look == .neon,
            look: .neon,
            locked: !unlocked
        )
        if unlocked {
            neonHost.addArrangedSubview(chip)
            return
        }
        chip.alpha = 0.45
        chip.setImage(UIImage(systemName: "lock.fill"), for: .normal)
        chip.tintColor = BlomixAppearance.secondaryText
        let progress = UIProgressView(progressViewStyle: .default)
        progress.progress = Float(BlomixNeonUnlock.progressFraction())
        progress.trackTintColor = UIColor(white: 1, alpha: 0.12)
        progress.progressTintColor = UIColor(hexRGB: 0xFF4AD8)
        progress.heightAnchor.constraint(equalToConstant: 6).isActive = true
        let caption = UILabel()
        caption.text = BlomixNeonUnlock.progressText()
        caption.textColor = BlomixAppearance.secondaryText
        caption.font = BlomixTypography.uiFont(size: 13, weight: .medium)
        caption.textAlignment = .center
        neonHost.addArrangedSubview(chip)
        neonHost.addArrangedSubview(progress)
        neonHost.addArrangedSubview(caption)
    }

    private func presentNeonLockedAlert() {
        let alert = UIAlertController(
            title: BlomixL10n.settingsVisualStyleNeon,
            message: BlomixL10n.neonLockedMessage,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: BlomixL10n.ok, style: .default))
        present(alert, animated: true)
    }

    private func makeAppearanceChip(title: String, selected: Bool, look: BlomixLook, locked: Bool = false) -> UIButton {
        let btn = BlomixUIButton()
        btn.setTitle(title, for: .normal)
        BlomixUIDestinationButtonStyle.apply(to: btn, fontSize: 16, weight: .medium)
        BlomixUIDestinationButtonStyle.applyContentInsets(UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16), to: btn)
        BlomixUIDestinationButtonStyle.applySelectionChrome(to: btn, selected: selected && !locked)
        btn.titleLabel?.adjustsFontSizeToFitWidth = true
        btn.titleLabel?.minimumScaleFactor = 0.7
        btn.accessibilityLabel = title
        if locked {
            btn.addAction(UIAction { [weak self] _ in
                self?.presentNeonLockedAlert()
            }, for: .touchUpInside)
        } else {
            btn.addAction(UIAction { [weak self] _ in
                self?.applyLook(look)
            }, for: .touchUpInside)
        }
        return btn
    }

    private func applyLook(_ look: BlomixLook) {
        guard BlomixLook.current != look else { return }
        let wasLight = BlomixAppearance.mode == .light
        BlomixLook.apply(look)
        if !wasLight, BlomixAppearance.mode == .light {
            BlomixTrophyHooks.noteThemeLight()
        }
        refreshTypography()
        rebuildAppearanceRow()
        rebuildSkinRows()
        soundsVolumeRow.refreshChrome()
        musicVolumeRow.refreshChrome()
        if let gameVC = presentingViewController as? GameViewController {
            gameVC.applyBlomixAppearanceChrome()
        } else {
            view.window?.rootViewController?.setNeedsStatusBarAppearanceUpdate()
        }
        guard look == .neon else { return }
        BlomixNeonSkinOffer.presentIfNeeded(from: self) { [weak self] in
            self?.rebuildSkinRows()
        }
    }

    private func rebuildSkinRows() {
        skinsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let catalog = BlomixSkinCatalog.shared
        let selected = catalog.selectedSkinId
        for skin in catalog.allSkins() {
            let isPerso = skin.id == BlomixSkinCatalog.persoSkinId || skin.id == BlomixSkinCatalog.persoSkin2Id
            let persoTap: ((BlomixPersoColorSlot) -> Void)? = isPerso
                ? { [weak self, skinId = skin.id] slot in
                    let changing = BlomixSkinCatalog.shared.selectedSkinId != skinId
                    BlomixSkinCatalog.shared.selectedSkinId = skinId
                    if changing { BlomixNeonSkinOffer.keepUserSkinChoice() }
                    self?.presentPersoColorPicker(slot: slot, skinId: skinId)
                }
                : nil
            let aleaTap: (() -> Void)? = skin.id == BlomixSkinCatalog.aleaSkinId
                ? { [weak self] in
                    BlomixSkinCatalog.shared.generateAndSaveAleaColors()
                    BlomixSkinCatalog.shared.selectedSkinId = BlomixSkinCatalog.aleaSkinId
                    self?.rebuildSkinRows()
                }
                : nil
            let row = SkinChoiceRowView(
                skin: skin,
                isSelected: skin.id == selected,
                onSelect: { [weak self] id in
                    let changing = BlomixSkinCatalog.shared.selectedSkinId != id
                    BlomixSkinCatalog.shared.selectedSkinId = id
                    if changing { BlomixNeonSkinOffer.keepUserSkinChoice() }
                    self?.rebuildSkinRows()
                },
                onPersoSwatchTapped: persoTap,
                onAleaNewTapped: aleaTap
            )
            skinsStack.addArrangedSubview(row)
        }
    }

    private func presentPersoColorPicker(slot: BlomixPersoColorSlot, skinId: String = BlomixSkinCatalog.persoSkinId) {
        persoPickerSlot   = slot
        persoPickerSkinId = skinId
        let picker = UIColorPickerViewController()
        picker.delegate = self
        picker.selectedColor = BlomixSkinCatalog.shared.uiColorForPersoSlot(slot, skinId: skinId)
        picker.supportsAlpha = false
        present(picker, animated: true)
    }

    func colorPickerViewControllerDidFinish(_ viewController: UIColorPickerViewController) {
        defer {
            persoPickerSlot   = nil
            persoPickerSkinId = BlomixSkinCatalog.persoSkinId
        }
        guard let slot = persoPickerSlot else {
            viewController.dismiss(animated: true)
            return
        }
        let c = viewController.selectedColor.resolvedColor(with: view.traitCollection)
        if let hex = c.blomixHexForPersoSave(traitCollection: view.traitCollection) {
            BlomixSkinCatalog.shared.applyPersoColorSave(hex: hex, slot: slot, skinId: persoPickerSkinId)
        }
        viewController.dismiss(animated: true)
        rebuildSkinRows()
    }

    @objc private func closeTapped() {
        NotificationCenter.default.post(name: .blomixModalWillDismiss, object: nil)
        dismiss(animated: true) {
            NotificationCenter.default.post(name: .blomixModalDidDismiss, object: nil)
        }
    }

}

@MainActor
private final class SkinChoiceRowView: UIView {

    private let skinId: String
    private let onSelect: (String) -> Void
    private let onPersoSwatchTapped: ((BlomixPersoColorSlot) -> Void)?
    private let onAleaNewTapped: (() -> Void)?
    private let radio = UIImageView()
    private let nameLabel = UILabel()
    private let swatchStack = UIStackView()

    init(
        skin: BlomixSkinDefinition,
        isSelected: Bool,
        onSelect: @escaping (String) -> Void,
        onPersoSwatchTapped: ((BlomixPersoColorSlot) -> Void)? = nil,
        onAleaNewTapped: (() -> Void)? = nil
    ) {
        self.skinId = skin.id
        self.onSelect = onSelect
        self.onPersoSwatchTapped = onPersoSwatchTapped
        self.onAleaNewTapped = onAleaNewTapped
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        layer.cornerRadius = 8
        layer.borderWidth = isSelected ? 1.5 : 0.5
        layer.borderColor = (isSelected ? BlomixAppearance.primaryText : BlomixAppearance.chipBorder).cgColor
        backgroundColor = BlomixAppearance.panelFill

        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .regular)
        let img = UIImage(systemName: isSelected ? "largecircle.fill.circle" : "circle", withConfiguration: config)
        radio.image = img
        radio.tintColor = BlomixAppearance.tertiaryText
        radio.translatesAutoresizingMaskIntoConstraints = false
        addSubview(radio)

        nameLabel.text = skin.displayName
        nameLabel.textColor = BlomixAppearance.primaryText
        nameLabel.font = BlomixTypography.uiFont(size: 15, weight: .medium)
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(nameLabel)

        swatchStack.axis = .horizontal
        swatchStack.spacing = 4
        swatchStack.alignment = .center
        swatchStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(swatchStack)

        if (skin.id == BlomixSkinCatalog.persoSkinId || skin.id == BlomixSkinCatalog.persoSkin2Id),
           onPersoSwatchTapped != nil {
            var lastPriksFill: UIView?
            for slot in BlomixPersoColorSlot.displayOrdered {
                let hex: String?
                switch slot {
                case .priks: hex = skin.priks
                case .prikstext: hex = skin.prikstext
                default: hex = skin.blox[slot.rawValue]
                }
                guard let h = hex, let c = blomixSettingsHexUIColor(h) else { continue }
                let dot = Self.makeSwatch(color: c, recessed: isSelected, hairline: slot == .prikstext)
                dot.accessibilityIdentifier = slot.rawValue
                let tap = UITapGestureRecognizer(target: self, action: #selector(persoSwatchTapped(_:)))
                dot.addGestureRecognizer(tap)
                dot.isUserInteractionEnabled = true
                swatchStack.addArrangedSubview(dot)
                if slot == .priks { lastPriksFill = dot }
                if slot == .prikstext, let priV = lastPriksFill {
                    swatchStack.setCustomSpacing(5, after: priV)
                }
            }
        } else {
            for key in BlomixSkinCatalog.bloxDisplayOrder {
                if let hex = skin.blox[key.lowercased()],
                   let c = blomixSettingsHexUIColor(hex) {
                    swatchStack.addArrangedSubview(Self.makeSwatch(color: c, recessed: isSelected))
                }
            }
            let pri = Self.makeSwatch(
                color: blomixSettingsHexUIColor(skin.priks) ?? UIColor(white: 0.45, alpha: 1),
                recessed: isSelected
            )
            swatchStack.addArrangedSubview(pri)
            let priTextColor: UIColor
            if let raw = skin.prikstext, let c = blomixSettingsHexUIColor(raw) {
                priTextColor = c
            } else {
                priTextColor = .white
            }
            swatchStack.addArrangedSubview(Self.makeSwatch(color: priTextColor, recessed: isSelected, hairline: true))
            swatchStack.setCustomSpacing(5, after: pri)
        }

        // Bouton ↺ pour le skin Alea : inséré entre le nom et les swatches.
        if skin.id == BlomixSkinCatalog.aleaSkinId, let handler = onAleaNewTapped {
            let btn = UIButton(type: .system)
            btn.setTitle("↺", for: .normal)
            btn.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .medium)
            btn.setTitleColor(UIColor(white: 0.72, alpha: 1), for: .normal)
            btn.setTitleColor(BlomixAppearance.primaryText, for: .highlighted)
            btn.translatesAutoresizingMaskIntoConstraints = false
            addSubview(btn)
            btn.addAction(UIAction { _ in handler() }, for: .touchUpInside)

            NSLayoutConstraint.activate([
                heightAnchor.constraint(greaterThanOrEqualToConstant: 48),
                radio.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
                radio.centerYAnchor.constraint(equalTo: centerYAnchor),
                nameLabel.leadingAnchor.constraint(equalTo: radio.trailingAnchor, constant: 10),
                nameLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
                btn.leadingAnchor.constraint(equalTo: nameLabel.trailingAnchor, constant: 6),
                btn.centerYAnchor.constraint(equalTo: centerYAnchor),
                btn.trailingAnchor.constraint(lessThanOrEqualTo: swatchStack.leadingAnchor, constant: -6),
                swatchStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
                swatchStack.centerYAnchor.constraint(equalTo: centerYAnchor),
            ])
        } else {
            NSLayoutConstraint.activate([
                heightAnchor.constraint(greaterThanOrEqualToConstant: 48),
                radio.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
                radio.centerYAnchor.constraint(equalTo: centerYAnchor),
                nameLabel.leadingAnchor.constraint(equalTo: radio.trailingAnchor, constant: 10),
                nameLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
                swatchStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
                swatchStack.centerYAnchor.constraint(equalTo: centerYAnchor),
                nameLabel.trailingAnchor.constraint(lessThanOrEqualTo: swatchStack.leadingAnchor, constant: -8),
            ])
        }

        if skin.id == BlomixSkinCatalog.persoSkinId {
            radio.isUserInteractionEnabled = true
            nameLabel.isUserInteractionEnabled = true
            let pickRow = UITapGestureRecognizer(target: self, action: #selector(tapped))
            radio.addGestureRecognizer(pickRow)
            nameLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped)))
        } else {
            let tap = UITapGestureRecognizer(target: self, action: #selector(tapped))
            addGestureRecognizer(tap)
            isUserInteractionEnabled = true
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:)") }

    /// Carré 16 pt. Palette active : même teinte, ombre interne gouttière (trou).
    private static let swatchSize: CGFloat = 16
    private static let swatchRadius: CGFloat = 3

    private static func makeSwatch(color: UIColor, recessed: Bool, hairline: Bool = false) -> UIView {
        let dot = UIView()
        dot.translatesAutoresizingMaskIntoConstraints = false
        dot.backgroundColor = color
        dot.layer.cornerRadius = swatchRadius
        dot.clipsToBounds = true
        dot.widthAnchor.constraint(equalToConstant: swatchSize).isActive = true
        dot.heightAnchor.constraint(equalToConstant: swatchSize).isActive = true
        if hairline {
            dot.layer.borderWidth = 1
            dot.layer.borderColor = UIColor(white: 1, alpha: 0.22).cgColor
        }
        if recessed {
            let size = CGSize(width: swatchSize, height: swatchSize)
            let lip = CALayer()
            lip.frame = CGRect(origin: .zero, size: size)
            lip.contentsGravity = .resize
            lip.actions = ["contents": NSNull()]
            lip.contents = BlomixButtonRelief.wellInnerShadowImage(
                size: size,
                cornerRadius: swatchRadius
            ).cgImage
            dot.layer.addSublayer(lip)
        }
        return dot
    }

    @objc private func tapped() {
        onSelect(skinId)
    }

    @objc private func persoSwatchTapped(_ g: UITapGestureRecognizer) {
        guard let id = g.view?.accessibilityIdentifier,
              let slot = BlomixPersoColorSlot(rawValue: id) else { return }
        onPersoSwatchTapped?(slot)
    }
}


