//
//  BlomixTrophySalonViewController.swift
//  Blomix
//
//  Salon des trophées — modal famille Crédits : murs, grille de cibles, fiche.
//

import GameKit
import UIKit

@MainActor
final class BlomixTrophySalonViewController: UIViewController {

    private let closeButton = BlomixUIButton()
    private let achievementsButton = BlomixUIButton()
    private let achievementsRow = UIStackView()
    private var achievementsWired = false
    private let titleView = BlomixCutoutTitleView(text: BlomixL10n.trophySalonTitle, fontSize: 26, pad: 6)
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let bannerLabel = UILabel()
    private let lastLabel = UILabel()
    private var cellByID: [String: TrophyCell] = [:]
    private let focusID: String?

    private var dimView: UIView?
    private var ficheView: UIView?
    private var ficheID: String?

    init(focusID: String? = nil) {
        self.focusID = focusID
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = BlomixAppearance.sceneBackground
        addAmbientBlocksBackground(density: .low)
        buildChrome()
        rebuildContent()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(trophiesDidChange),
            name: .blomixTrophiesDidChange,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(gameCenterAuthDidChange),
            name: .blomixGameCenterAuthDidChange,
            object: nil
        )
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if let focusID {
            DispatchQueue.main.async { [weak self] in
                self?.openFiche(id: focusID, scroll: true)
            }
        }
    }

    // MARK: - Chrome

    private func buildChrome() {
        closeButton.setTitle(BlomixL10n.close, for: .normal)
        BlomixUIDestinationButtonStyle.applyNavigationButtonStyle(to: closeButton)
        BlomixUIDestinationButtonStyle.applyContentInsets(UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12), to: closeButton)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(closeButton)

        titleView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleView)

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = true
        scrollView.indicatorStyle = BlomixAppearance.isDark ? .white : .black
        view.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.alignment = .fill
        contentStack.spacing = 18
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            closeButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),

            titleView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            titleView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleView.trailingAnchor.constraint(lessThanOrEqualTo: closeButton.leadingAnchor, constant: -12),

            scrollView.topAnchor.constraint(equalTo: titleView.bottomAnchor, constant: 12),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 4),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -28),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -32),
        ])
    }

    private func rebuildContent() {
        contentStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        cellByID.removeAll()

        bannerLabel.font = BlomixTypography.uiFont(size: 13, weight: .regular)
        bannerLabel.textColor = BlomixAppearance.secondaryText
        bannerLabel.textAlignment = .center
        bannerLabel.numberOfLines = 2
        refreshBanner()
        contentStack.addArrangedSubview(bannerLabel)

        lastLabel.font = BlomixTypography.uiFont(size: 12, weight: .regular)
        lastLabel.textColor = BlomixAppearance.tertiaryText
        lastLabel.textAlignment = .center
        lastLabel.numberOfLines = 1
        refreshLast()
        contentStack.addArrangedSubview(lastLabel)

        installAchievementsButtonIfNeeded()
        contentStack.addArrangedSubview(achievementsRow)
        refreshAchievementsButton()

        for wall in BlomixTrophyWall.allCases {
            contentStack.addArrangedSubview(makeWallBlock(wall))
        }
    }

    private func refreshBanner() {
        let store = BlomixTrophyStore.shared
        let ranks = store.rankCounts()
        bannerLabel.text = BlomixL10n.trophySalonBanner(
            lit: store.litVisibleCount,
            total: store.visibleTotal,
            i: ranks.i,
            ii: ranks.ii,
            iii: ranks.iii
        )
    }

    private func refreshLast() {
        if let promo = BlomixTrophyStore.shared.lastPromotion,
           let def = BlomixTrophyCatalog.def(id: promo.id) {
            lastLabel.text = BlomixL10n.trophySalonLast(
                name: Self.displayTitle(def),
                rank: promo.rank.roman
            )
        } else {
            lastLabel.text = " "
        }
    }

    private func makeWallBlock(_ wall: BlomixTrophyWall) -> UIView {
        let wrap = UIStackView()
        wrap.axis = .vertical
        wrap.alignment = .fill
        wrap.spacing = 10

        let heading = UILabel()
        heading.text = BlomixL10n.trophyWallTitle(wall)
        heading.font = BlomixTypography.displayFont(size: 18)
        heading.textColor = BlomixAppearance.primaryText
        wrap.addArrangedSubview(heading)

        let trophies = BlomixTrophyCatalog.trophies(on: wall)
        let columns = 4
        var row = UIStackView()
        row.axis = .horizontal
        row.alignment = .top
        row.distribution = .fillEqually
        row.spacing = 8

        func flushRow() {
            while row.arrangedSubviews.count < columns {
                row.addArrangedSubview(UIView())
            }
            wrap.addArrangedSubview(row)
            row = UIStackView()
            row.axis = .horizontal
            row.alignment = .top
            row.distribution = .fillEqually
            row.spacing = 8
        }

        for (i, def) in trophies.enumerated() {
            let cell = TrophyCell(def: def)
            cell.onTap = { [weak self] in self?.openFiche(id: def.id, scroll: false) }
            cellByID[def.id] = cell
            row.addArrangedSubview(cell)
            if (i + 1) % columns == 0 {
                wrap.addArrangedSubview(row)
                row = UIStackView()
                row.axis = .horizontal
                row.alignment = .top
                row.distribution = .fillEqually
                row.spacing = 8
            }
        }
        if !row.arrangedSubviews.isEmpty {
            flushRow()
        }
        return wrap
    }

    // MARK: - Fiche

    private func openFiche(id: String, scroll: Bool) {
        guard let def = BlomixTrophyCatalog.def(id: id) else { return }
        if scroll, let cell = cellByID[id] {
            let rect = cell.convert(cell.bounds, to: scrollView)
            scrollView.scrollRectToVisible(rect.insetBy(dx: 0, dy: -40), animated: true)
        }
        let store = BlomixTrophyStore.shared
        let progress = store.progress(for: id)
        let lockedSecret = def.isSecret && progress.value <= 0
        store.markSeen(id)

        dimView?.removeFromSuperview()
        ficheView?.removeFromSuperview()

        let dim = UIView()
        dim.backgroundColor = UIColor.black.withAlphaComponent(BlomixAppearance.isDark ? 0.55 : 0.28)
        dim.translatesAutoresizingMaskIntoConstraints = false
        dim.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(dismissFiche)))
        view.addSubview(dim)
        NSLayoutConstraint.activate([
            dim.topAnchor.constraint(equalTo: view.topAnchor),
            dim.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dim.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dim.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        dimView = dim

        let card = UIView()
        card.backgroundColor = BlomixAppearance.panelFill
        card.layer.cornerRadius = 18
        card.layer.borderWidth = BlomixUIDestinationButtonStyle.hairlineBorderWidth
        card.layer.borderColor = BlomixAppearance.chipBorder.cgColor
        card.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(card)
        ficheView = card

        let badge = BlomixTrophyFicheCibleRow()
        badge.configure(
            value: progress.value,
            curve: def.curve,
            secretLocked: lockedSecret,
            phaseID: def.id
        )
        badge.translatesAutoresizingMaskIntoConstraints = false

        let title = UILabel()
        title.font = BlomixTypography.displayFont(size: 22)
        title.textColor = BlomixAppearance.primaryText
        title.textAlignment = .center
        title.numberOfLines = 2
        title.text = lockedSecret ? BlomixL10n.trophySecretTitle : Self.displayTitle(def)

        let body = UILabel()
        body.font = BlomixTypography.uiFont(size: 14, weight: .regular)
        body.textColor = BlomixAppearance.secondaryText
        body.textAlignment = .center
        body.numberOfLines = 0
        body.text = lockedSecret ? BlomixL10n.trophySecretHint : BlomixL10n.trophyBody(def.id)

        let dates = UILabel()
        dates.font = BlomixTypography.uiFont(size: 12, weight: .regular)
        dates.textColor = BlomixAppearance.tertiaryText
        dates.textAlignment = .center
        dates.numberOfLines = 2
        dates.text = lockedSecret ? " " : Self.datesLine(progress)

        var ficheRows: [UIView] = [badge, title, body]
        if def.id == "app_store_review", !lockedSecret {
            let link = UIButton(type: .system)
            link.setTitle(BlomixL10n.creditsReviewButton, for: .normal)
            link.setTitleColor(BlomixAppearance.linkText, for: .normal)
            link.setTitleColor(BlomixAppearance.linkText.withAlphaComponent(0.55), for: .highlighted)
            link.titleLabel?.font = BlomixTypography.uiFont(size: 15, weight: .semibold)
            link.addTarget(self, action: #selector(reviewLinkTapped), for: .touchUpInside)
            ficheRows.append(link)
        }
        ficheRows.append(dates)

        let stack = UIStackView(arrangedSubviews: ficheRows)
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        ficheID = id

        NSLayoutConstraint.activate([
            card.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
            card.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
            card.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),

            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20),

            title.widthAnchor.constraint(equalTo: stack.widthAnchor),
            body.widthAnchor.constraint(equalTo: stack.widthAnchor),
            dates.widthAnchor.constraint(equalTo: stack.widthAnchor),
            badge.widthAnchor.constraint(equalTo: stack.widthAnchor),
            badge.heightAnchor.constraint(equalToConstant: badge.intrinsicContentSize.height),
        ])
    }

    @objc private func dismissFiche() {
        dimView?.removeFromSuperview()
        ficheView?.removeFromSuperview()
        dimView = nil
        ficheView = nil
        ficheID = nil
        refreshBanner()
    }

    @objc private func reviewLinkTapped() {
        BlomixReviewPrompt.openWriteReview()
        if let ficheID {
            openFiche(id: ficheID, scroll: false)
        }
    }

    private func installAchievementsButtonIfNeeded() {
        guard !achievementsWired else { return }
        achievementsWired = true
        achievementsButton.setTitle(BlomixL10n.trophySalonAchievements, for: .normal)
        BlomixUIDestinationButtonStyle.applyNavigationButtonStyle(to: achievementsButton)
        BlomixUIDestinationButtonStyle.applyContentInsets(
            UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12),
            to: achievementsButton
        )
        achievementsButton.addTarget(self, action: #selector(achievementsTapped), for: .touchUpInside)

        achievementsRow.axis = .horizontal
        achievementsRow.alignment = .center
        let leading = UIView()
        let trailing = UIView()
        achievementsRow.addArrangedSubview(leading)
        achievementsRow.addArrangedSubview(achievementsButton)
        achievementsRow.addArrangedSubview(trailing)
        leading.widthAnchor.constraint(equalTo: trailing.widthAnchor).isActive = true
    }

    private func refreshAchievementsButton() {
        achievementsRow.isHidden = !GKLocalPlayer.local.isAuthenticated
    }

    @objc private func gameCenterAuthDidChange() {
        refreshAchievementsButton()
    }

    @objc private func achievementsTapped() {
        GameCenterManager.shared.showAchievements(from: self)
    }

    @objc private func closeTapped() {
        dismiss(animated: true)
    }

    @objc private func trophiesDidChange() {
        for (id, cell) in cellByID {
            cell.reload()
            _ = id
        }
        refreshBanner()
        refreshLast()
        if let ficheView, let id = cellByID.first(where: { $0.value.window != nil })?.key {
            _ = (ficheView, id)
        }
    }

    static func displayTitle(_ def: BlomixTrophyDef) -> String {
        let p = BlomixTrophyStore.shared.progress(for: def.id)
        let stars = BlomixTrophyMath.starCount(value: p.value, curve: def.curve)
        let uniqueOn = !def.curve.hasTours && p.value >= 1
        if stars >= 3 || uniqueOn {
            let master = BlomixL10n.trophyMaster(def.id)
            if !master.isEmpty, master != "—", !master.hasPrefix("trophy.master.") {
                return master
            }
        }
        if let magix = def.magixTitle { return magix }
        return BlomixL10n.trophyTitle(def.id)
    }

    private static func datesLine(_ p: BlomixTrophyProgress) -> String {
        let fmt = DateFormatter()
        fmt.dateStyle = .short
        fmt.timeStyle = .none
        var bits: [String] = []
        if let d = p.firstAt { bits.append("I · \(fmt.string(from: d))") }
        if let d = p.iiAt { bits.append("II · \(fmt.string(from: d))") }
        if let d = p.iiiAt { bits.append("III · \(fmt.string(from: d))") }
        return bits.isEmpty ? " " : bits.joined(separator: "   ")
    }
}

// MARK: - Cellule mur

@MainActor
private final class TrophyCell: UIView {
    let def: BlomixTrophyDef
    var onTap: (() -> Void)?

    private let cible = BlomixTrophyCibleView()
    private let stars = BlomixTrophyStarsView()
    private let caption = UILabel()
    /// Même point orange que l’icône Salon de l’accueil. Pas de texte.
    private let unseenDot = UIView()

    init(def: BlomixTrophyDef) {
        self.def = def
        super.init(frame: .zero)
        clipsToBounds = false
        cible.translatesAutoresizingMaskIntoConstraints = false
        stars.pointSize = BlomixTrophyStarsMetrics.wallPointSize
        stars.clipsToBounds = false
        stars.translatesAutoresizingMaskIntoConstraints = false
        caption.font = BlomixTypography.uiFont(size: 10, weight: .regular)
        caption.textColor = BlomixAppearance.tertiaryText
        caption.textAlignment = .center
        caption.numberOfLines = 1
        caption.adjustsFontSizeToFitWidth = true
        caption.minimumScaleFactor = 0.7
        caption.translatesAutoresizingMaskIntoConstraints = false
        unseenDot.isUserInteractionEnabled = false
        unseenDot.clipsToBounds = true
        unseenDot.layer.cornerRadius = 5.5
        unseenDot.translatesAutoresizingMaskIntoConstraints = false
        addSubview(cible)
        addSubview(stars)
        addSubview(caption)
        addSubview(unseenDot)
        // Caption ancrée à la cible (écart historique 3+9+3) : les étoiles
        // peuvent grossir dans la gouttière sans déplacer trophée ni sous-titre.
        let captionGap: CGFloat = 3 + BlomixTrophyStarsMetrics.wallReservedHeight + 3
        NSLayoutConstraint.activate([
            cible.topAnchor.constraint(equalTo: topAnchor, constant: 2),
            cible.centerXAnchor.constraint(equalTo: centerXAnchor),
            cible.widthAnchor.constraint(equalToConstant: 52),
            cible.heightAnchor.constraint(equalToConstant: 52),
            stars.centerXAnchor.constraint(equalTo: centerXAnchor),
            stars.centerYAnchor.constraint(equalTo: cible.bottomAnchor, constant: captionGap / 2),
            stars.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor),
            stars.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor),
            caption.topAnchor.constraint(equalTo: cible.bottomAnchor, constant: captionGap),
            caption.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 2),
            caption.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -2),
            caption.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -2),
            unseenDot.widthAnchor.constraint(equalToConstant: 11),
            unseenDot.heightAnchor.constraint(equalToConstant: 11),
            unseenDot.topAnchor.constraint(equalTo: cible.topAnchor, constant: 4),
            unseenDot.trailingAnchor.constraint(equalTo: cible.trailingAnchor, constant: -4),
        ])
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped)))
        cible.applyGradientPhase(id: def.id)
        stars.applyGradientPhase(id: def.id)
        reload()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

    func reload() {
        let p = BlomixTrophyStore.shared.progress(for: def.id)
        let locked = def.isSecret && p.value <= 0
        cible.value = p.value
        cible.curve = def.curve
        // Légendes d’anneaux : fiche seulement (à droite de la cible).
        cible.isSecretLocked = locked
        stars.configure(value: p.value, curve: def.curve, secretLocked: locked)
        caption.text = locked ? BlomixL10n.trophySecretCaption : BlomixTrophySalonViewController.displayTitle(def)
        caption.textColor = p.value > 0
            ? BlomixAppearance.secondaryText
            : BlomixAppearance.tertiaryText
        // Rang franchi (I, II ou III) et fiche pas encore ouverte. Les étoiles ne comptent pas.
        unseenDot.isHidden = !(p.value > 0 && !p.seen)
        unseenDot.backgroundColor = BlomixSkinCatalog.shared.bloxUIColor(forNormalizedKey: "orange") ?? .orange
        bringSubviewToFront(unseenDot)
    }

    @objc private func tapped() { onTap?() }
}
