//
//  BlomixDailyMissions.swift
//  Blomix
//
//  Trois missions par jour UTC (facile, moyenne, dure). Même trio pour tout le monde.
//  La progression reste sur l’appareil. Les trois missions remplies créditent
//  un seul BOMBX, même file que les trophées à 3 étoiles.
//

import SpriteKit
import UIKit

@MainActor
enum BlomixDailyMissions {

    static let homeRowName = "startScreenDailyMissions"

    /// Couloir d’une partie finie. Le Défi (Arcade, Five ou Super) est `.daily`,
    /// pas le mode libre du même nom.
    enum Lane: Equatable {
        case any
        case arcade
        case zen
        case five
        case daily
        case duel
    }

    struct Card {
        var text: String
        var progress: Int
        var target: Int
        var done: Bool
        /// Barre seulement si la cible dépasse 1. Un fait / pas fait n’en a pas.
        var showsBar: Bool
    }

    // MARK: - Notes (hors tutoriel : les appelants filtrent déjà)

    static func noteGameFinished(lane: Lane, score: Int) {
        apply { spec in
            switch spec.kind {
            case .games(let wanted) where wanted == .any || wanted == lane:
                return .add(1)
            case .score(let wanted) where wanted == .any || wanted == lane:
                return .best(score)
            default:
                return nil
            }
        }
    }

    /// Meilleur score vu dans une partie encore en cours. Ne compte pas une partie jouée.
    static func noteRunningScore(lane: Lane, score: Int) {
        apply { spec in
            guard case .score(let wanted) = spec.kind else { return nil }
            guard wanted == .any || wanted == lane else { return nil }
            return .best(score)
        }
    }

    /// Reprend les sauvegardes écrites aujourd’hui (UTC), pour une partie déjà quittée.
    static func adoptScoresFromSavesWrittenToday() {
        let today = BlomixDailySeed.utcDayString()
        let solos = BlomixSoloSaveManager.shared
        if let save = solos.loadArcade() {
            noteSavedScore(save, lane: .arcade, today: today)
        }
        if let save = solos.loadZen() {
            noteSavedScore(save, lane: .zen, today: today)
        }
        if let save = solos.loadFive() {
            noteSavedScore(save, lane: .five, today: today)
        }
        for kind in BlomixDailyKind.allCases {
            guard let run = BlomixDailyChallenge.service(kind).loadRun() else { continue }
            noteSavedScore(run.game, lane: .daily, today: today)
        }
    }

    private static func noteSavedScore(_ save: BlomixSoloGameSave, lane: Lane, today: String) {
        guard BlomixDailySeed.utcDayString(from: save.savedAt) == today else { return }
        noteRunningScore(lane: lane, score: save.score)
    }

    static func noteDuelFinished(didWin: Bool) {
        apply { spec in
            switch spec.kind {
            case .games(let wanted) where wanted == .any || wanted == .duel:
                return .add(1)
            case .duelWins where didWin:
                return .add(1)
            default:
                return nil
            }
        }
    }

    /// `count` = composantes ≥ 5 de la vague. `maxSize` = la plus grande.
    static func noteChains(maxSize: Int, count: Int) {
        guard maxSize >= 5, count > 0 else { return }
        apply { spec in
            switch spec.kind {
            case .chainSize: return .best(maxSize)
            case .chainCount: return .add(count)
            default: return nil
            }
        }
    }

    static func noteCombo() {
        apply { spec in
            spec.kind == .combos ? .add(1) : nil
        }
    }

    /// 5ᵉ vague d’une même résolution (`chainSeriesLevel == 4`).
    static func noteComboDeep() {
        apply { spec in
            spec.kind == .comboDeep ? .add(1) : nil
        }
    }

    static func noteMagix(_ kind: MagixKind) {
        apply { spec in
            guard case .magix(let wanted) = spec.kind else { return nil }
            guard wanted == nil || wanted == kind else { return nil }
            return .add(1)
        }
    }

    static func noteBomb() {
        apply { spec in
            spec.kind == .bombs ? .add(1) : nil
        }
    }

    static func noteBoardEmpty() {
        apply { spec in
            spec.kind == .boardEmpty ? .add(1) : nil
        }
    }

    static func noteColorClears(_ count: Int) {
        guard count > 0 else { return }
        apply { spec in
            spec.kind == .colorClears ? .add(count) : nil
        }
    }

    static func noteBrixLine() {
        apply { spec in
            spec.kind == .brixLines ? .add(1) : nil
        }
    }

    static func notePure(_ streak: Int) {
        apply { spec in
            spec.kind == .pure ? .best(streak) : nil
        }
    }

    static func noteGhost() {
        apply { spec in
            spec.kind == .ghost ? .add(1) : nil
        }
    }

    /// Meilleur stock vu aujourd’hui (chiffre du HUD, bombe armée déjà sortie).
    static func noteBombStock(_ count: Int) {
        apply { spec in
            spec.kind == .bombStock ? .best(count) : nil
        }
    }

    // MARK: - Jour

    static func homeCards() -> [Card] {
        let today = BlomixDailySeed.utcDayString()
        let state = rolledState(today: today)
        return specs(for: today).map { spec in
            let value = min(spec.target, state.values[spec.id] ?? 0)
            return Card(
                text: BlomixL10n.dailyMission(spec.id),
                progress: value,
                target: spec.target,
                done: value >= spec.target,
                showsBar: spec.target > 1
            )
        }
    }

    static func storedDay() -> String {
        rolledState(today: BlomixDailySeed.utcDayString()).day
    }

    // MARK: - Rangée d’accueil

    /// Trois cartes. Le puits est le skin, la capsule et la police sont le style courant.
    static func makeHomeRow(width: CGFloat, height: CGFloat) -> SKNode {
        let row = SKNode()
        row.name = homeRowName
        row.userData = NSMutableDictionary()
        row.userData?["day"] = storedDay()

        let gap: CGFloat = 8
        let cardW = max(72, (width - gap * 2) / 3)
        let cards = homeCards()
        let phases: [Float] = [0.11, 0.37, 0.63]
        let span = CGFloat(max(cards.count - 1, 0)) * (cardW + gap)
        for (index, card) in cards.enumerated() {
            let node = makeCard(
                card,
                size: CGSize(width: cardW, height: height),
                phase: phases[index % phases.count]
            )
            node.position = CGPoint(x: -span / 2 + CGFloat(index) * (cardW + gap), y: 0)
            row.addChild(node)
        }
        return row
    }

    static func refreshWells(in row: SKNode) {
        for card in row.children {
            guard let crop = card.childNode(withName: "blomixWell") as? SKCropNode else { continue }
            let offset = (crop.userData?["timeOffset"] as? NSNumber)?.floatValue ?? 0
            BlomixSkinGradient.refreshWellNode(card, timeOffset: offset)
        }
    }

    // MARK: - Catalogue

    private struct Spec {
        var id: String
        var kind: Kind
        var target: Int
    }

    private enum Kind: Equatable {
        case games(Lane)
        case score(Lane)
        case chainSize
        case chainCount
        case magix(MagixKind?)
        case bombs
        case combos
        case comboDeep
        case boardEmpty
        case colorClears
        case brixLines
        case pure
        case ghost
        case duelWins
        case bombStock
    }

    private enum Update {
        case add(Int)
        case best(Int)
    }

    /// 23, 24 et 25 sont premiers entre eux : le trio ne se répète qu’au bout de 13 800 jours.
    private static let epochDay = "2026-01-01"

    private static let easy: [Spec] = [
        Spec(id: "e_game", kind: .games(.any), target: 1),
        Spec(id: "e_chain", kind: .chainCount, target: 1),
        Spec(id: "e_score300", kind: .score(.any), target: 300),
        Spec(id: "e_score500", kind: .score(.any), target: 500),
        Spec(id: "e_score800", kind: .score(.any), target: 800),
        Spec(id: "e_magix1", kind: .magix(nil), target: 1),
        Spec(id: "e_magix2", kind: .magix(nil), target: 2),
        Spec(id: "e_bomb1", kind: .bombs, target: 1),
        Spec(id: "e_bomb2", kind: .bombs, target: 2),
        Spec(id: "e_arcade", kind: .games(.arcade), target: 1),
        Spec(id: "e_zen", kind: .games(.zen), target: 1),
        Spec(id: "e_five", kind: .games(.five), target: 1),
        Spec(id: "e_daily", kind: .games(.daily), target: 1),
        Spec(id: "e_duel", kind: .games(.duel), target: 1),
        Spec(id: "e_chain6", kind: .chainSize, target: 6),
        Spec(id: "e_chain7", kind: .chainSize, target: 7),
        Spec(id: "e_chains2", kind: .chainCount, target: 2),
        Spec(id: "e_games2", kind: .games(.any), target: 2),
        Spec(id: "e_combo", kind: .combos, target: 1),
        Spec(id: "e_colorx", kind: .magix(.colorx), target: 1),
        Spec(id: "e_chromax", kind: .magix(.chromax), target: 1),
        Spec(id: "e_crosx", kind: .magix(.crosx), target: 1),
        Spec(id: "e_slashx", kind: .magix(.slashx), target: 1),
    ]

    private static let medium: [Spec] = [
        Spec(id: "m_score1500", kind: .score(.any), target: 1_500),
        Spec(id: "m_score3000", kind: .score(.any), target: 3_000),
        Spec(id: "m_zen1200", kind: .score(.zen), target: 1_200),
        Spec(id: "m_five1000", kind: .score(.five), target: 1_000),
        Spec(id: "m_arcade2500", kind: .score(.arcade), target: 2_500),
        Spec(id: "m_daily1500", kind: .score(.daily), target: 1_500),
        Spec(id: "m_chain9", kind: .chainSize, target: 9),
        Spec(id: "m_chain11", kind: .chainSize, target: 11),
        Spec(id: "m_magix4", kind: .magix(nil), target: 4),
        Spec(id: "m_chains5", kind: .chainCount, target: 5),
        Spec(id: "m_games3", kind: .games(.any), target: 3),
        Spec(id: "m_twistx", kind: .magix(.twistx), target: 1),
        Spec(id: "m_empty", kind: .boardEmpty, target: 1),
        Spec(id: "m_combo3", kind: .combos, target: 3),
        Spec(id: "m_bomb3", kind: .bombs, target: 3),
        Spec(id: "m_ghost", kind: .ghost, target: 1),
        Spec(id: "m_colors3", kind: .colorClears, target: 3),
        Spec(id: "m_scrumblx", kind: .magix(.scrumblx), target: 1),
        Spec(id: "m_brixed", kind: .magix(.brixed), target: 1),
        Spec(id: "m_pure6", kind: .pure, target: 6),
        Spec(id: "m_duel", kind: .duelWins, target: 1),
        Spec(id: "m_chromax2", kind: .magix(.chromax), target: 2),
        Spec(id: "m_colorx2", kind: .magix(.colorx), target: 2),
        Spec(id: "m_brix2", kind: .brixLines, target: 2),
    ]

    private static let hard: [Spec] = [
        Spec(id: "h_score8000", kind: .score(.any), target: 8_000),
        Spec(id: "h_score15000", kind: .score(.any), target: 15_000),
        Spec(id: "h_zen5000", kind: .score(.zen), target: 5_000),
        Spec(id: "h_five3000", kind: .score(.five), target: 3_000),
        Spec(id: "h_arcade10000", kind: .score(.arcade), target: 10_000),
        Spec(id: "h_daily4000", kind: .score(.daily), target: 4_000),
        Spec(id: "h_chain14", kind: .chainSize, target: 14),
        Spec(id: "h_chain16", kind: .chainSize, target: 16),
        Spec(id: "h_magix8", kind: .magix(nil), target: 8),
        Spec(id: "h_chains10", kind: .chainCount, target: 10),
        Spec(id: "h_games5", kind: .games(.any), target: 5),
        Spec(id: "h_cleanx", kind: .magix(.cleanx), target: 1),
        Spec(id: "h_bombx", kind: .magix(.bombx), target: 1),
        Spec(id: "h_empty2", kind: .boardEmpty, target: 2),
        Spec(id: "h_deep", kind: .comboDeep, target: 1),
        Spec(id: "h_bomb5", kind: .bombs, target: 5),
        Spec(id: "h_ghost2", kind: .ghost, target: 2),
        Spec(id: "h_colors6", kind: .colorClears, target: 6),
        Spec(id: "h_pure10", kind: .pure, target: 10),
        Spec(id: "h_duel2", kind: .duelWins, target: 2),
        Spec(id: "h_twistx2", kind: .magix(.twistx), target: 2),
        Spec(id: "h_stock8", kind: .bombStock, target: 8),
        Spec(id: "h_scrumblx2", kind: .magix(.scrumblx), target: 2),
        Spec(id: "h_brixed2", kind: .magix(.brixed), target: 2),
        Spec(id: "h_combo6", kind: .combos, target: 6),
    ]

    private static func specs(for day: String) -> [Spec] {
        let index = dayIndex(day)
        return [
            easy[index % easy.count],
            medium[index % medium.count],
            hard[index % hard.count],
        ]
    }

    private static func dayIndex(_ day: String) -> Int {
        guard let start = BlomixDailySeed.startOfUtcDay(day),
              let epoch = BlomixDailySeed.startOfUtcDay(epochDay) else { return 0 }
        let days = BlomixDailySeed.utcCalendar().dateComponents([.day], from: epoch, to: start).day ?? 0
        return max(0, days)
    }

    // MARK: - Persistance

    private static let defaultsKey = "blomix_daily_missions_v1"

    private struct DayState: Codable {
        var day: String
        var values: [String: Int]
        var paid: [String]
        /// Les trois missions ne paient qu’une fois. Absent des saves 10.2 :
        /// si des missions étaient déjà payées une par une, la bombe du jour est partie.
        var setRewarded: Bool

        init(day: String, values: [String: Int] = [:], paid: [String] = [], setRewarded: Bool = false) {
            self.day = day
            self.values = values
            self.paid = paid
            self.setRewarded = setRewarded
        }

        private enum CodingKeys: String, CodingKey {
            case day, values, paid, setRewarded
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            day = try c.decode(String.self, forKey: .day)
            values = try c.decodeIfPresent([String: Int].self, forKey: .values) ?? [:]
            paid = try c.decodeIfPresent([String].self, forKey: .paid) ?? []
            if let known = try c.decodeIfPresent(Bool.self, forKey: .setRewarded) {
                setRewarded = known
            } else {
                setRewarded = !paid.isEmpty
            }
        }

        func encode(to encoder: Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(day, forKey: .day)
            try c.encode(values, forKey: .values)
            try c.encode(paid, forKey: .paid)
            try c.encode(setRewarded, forKey: .setRewarded)
        }
    }

    private static func apply(_ updates: (Spec) -> Update?) {
        let today = BlomixDailySeed.utcDayString()
        var state = rolledState(today: today)
        var credits = 0
        var changed = false
        for spec in specs(for: today) {
            guard let update = updates(spec) else { continue }
            let old = state.values[spec.id] ?? 0
            let next: Int
            switch update {
            case .add(let n):
                guard n > 0 else { continue }
                next = min(spec.target, old + n)
            case .best(let n):
                guard n > 0 else { continue }
                next = min(spec.target, max(old, n))
            }
            guard next != old else { continue }
            state.values[spec.id] = next
            changed = true
            if next >= spec.target, !state.paid.contains(spec.id) {
                state.paid.append(spec.id)
            }
        }
        let todaySpecs = specs(for: today)
        let allDone = todaySpecs.allSatisfy { spec in
            (state.values[spec.id] ?? 0) >= spec.target
        }
        if allDone, !state.setRewarded {
            state.setRewarded = true
            credits = 1
            changed = true
        }
        guard changed else { return }
        write(state)
        if credits > 0 {
            BlomixTrophyStore.shared.creditDailyMissionBomb()
        }
    }

    private static func rolledState(today: String) -> DayState {
        var state = read() ?? DayState(day: today, values: [:], paid: [])
        if state.day != today {
            state = DayState(day: today, values: [:], paid: [], setRewarded: false)
            write(state)
        }
        return state
    }

    private static func read() -> DayState? {
        guard let data = UserDefaults.standard.data(forKey: defaultsKey) else { return nil }
        return try? JSONDecoder().decode(DayState.self, from: data)
    }

    private static func write(_ state: DayState) {
        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: defaultsKey)
    }

    // MARK: - Carte

    private static func makeCard(_ card: Card, size: CGSize, phase: Float) -> SKNode {
        let node = SKNode()
        node.name = "dailyMissionCard"
        node.isAccessibilityElement = true
        node.accessibilityLabel = card.text
        if card.showsBar {
            node.accessibilityValue = "\(card.progress)/\(card.target)"
        }

        let corner: CGFloat = 14
        let well = BlomixSkinGradient.makeWellNode(size: size, cornerRadius: corner, timeOffset: phase)
        well.zPosition = 0
        node.addChild(well)

        let inset: CGFloat = 4
        let capSize = CGSize(
            width: max(8, size.width - inset * 2),
            height: max(8, size.height - inset * 2)
        )
        let capRadius = max(4, corner - inset * 0.45)
        let capRect = CGRect(
            x: -capSize.width / 2,
            y: -capSize.height / 2,
            width: capSize.width,
            height: capSize.height
        )
        let chip = SKShapeNode(path: CGPath(
            roundedRect: capRect,
            cornerWidth: capRadius,
            cornerHeight: capRadius,
            transform: nil
        ))
        chip.fillColor = BlomixAppearance.chipFillSK
        chip.strokeColor = .clear
        chip.lineWidth = 0
        chip.zPosition = 1
        node.addChild(chip)

        let bevel = SKSpriteNode(
            texture: BlomixButtonRelief.capsuleBevelTexture(size: capSize, cornerRadius: capRadius),
            size: capSize
        )
        bevel.zPosition = 1.5
        node.addChild(bevel)

        let checkReserve: CGFloat = card.done ? 16 : 4
        let label = SKLabelNode(text: card.text)
        label.fontName = BlomixTypography.fontName(.chrome)
        label.fontSize = 10
        label.fontColor = BlomixAppearance.chipTitleSK
        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center
        label.numberOfLines = 3
        label.preferredMaxLayoutWidth = max(36, capSize.width - checkReserve - 8)
        label.position = CGPoint(x: card.done ? -6 : 0, y: card.showsBar ? 5 : 0)
        label.zPosition = 3
        node.addChild(label)

        if card.showsBar {
            let barW = capSize.width - 12
            let barH: CGFloat = 4
            let barY = -capSize.height / 2 + 8
            let track = SKShapeNode(rectOf: CGSize(width: barW, height: barH), cornerRadius: 2)
            track.fillColor = BlomixAppearance.progressTrackSK
            track.strokeColor = .clear
            track.position = CGPoint(x: 0, y: barY)
            track.zPosition = 3
            node.addChild(track)

            let fraction = CGFloat(card.progress) / CGFloat(max(card.target, 1))
            let fillW = max(0, barW * min(1, fraction))
            if fillW > 0.5 {
                let fill = SKShapeNode(rectOf: CGSize(width: fillW, height: barH), cornerRadius: 2)
                fill.fillColor = checkColor
                fill.strokeColor = .clear
                fill.position = CGPoint(x: -barW / 2 + fillW / 2, y: barY)
                fill.zPosition = 3.1
                node.addChild(fill)
            }
        }

        if card.done {
            let side: CGFloat = 15
            let mark = SKSpriteNode(
                texture: BlomixAppearance.chromeSymbolTexture(
                    systemName: "checkmark.circle.fill",
                    pointSize: 12,
                    canvasSide: side,
                    tint: checkUIColor
                )
            )
            mark.size = CGSize(width: side, height: side)
            mark.position = CGPoint(x: size.width / 2 - side / 2 - 2, y: size.height / 2 - side / 2 - 2)
            mark.zPosition = 4
            node.addChild(mark)
        }
        return node
    }

    /// Vert clair sur Sombre et Néon, vert profond sur Clair et Encre.
    private static var checkUIColor: UIColor {
        BlomixAppearance.isDark
            ? UIColor(red: 0.36, green: 0.86, blue: 0.49, alpha: 1)
            : UIColor(red: 0.09, green: 0.45, blue: 0.22, alpha: 1)
    }

    private static var checkColor: SKColor { SKColor(cgColor: checkUIColor.cgColor) }
}
