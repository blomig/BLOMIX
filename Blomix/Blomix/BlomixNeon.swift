//
//  BlomixNeon.swift
//  Blomix
//
//  4ᵉ apparence « Néon Arcade ». Sombre, électrique. Encre, Sombre et Clair
//  ne lisent pas ce fichier : ils ne passent ici que si `BlomixNeonChrome.isActive`.
//

import SpriteKit
import UIKit

// MARK: - Compteur et déblocage

/// Total des points marqués, tous modes, et cadenas de Néon Arcade.
/// Une fois ouvert, le style le reste. Le total ne redescend jamais hors DEBUG.
enum BlomixNeonUnlock {
    static let threshold = 1_000_000

    private static let totalKey = "blomix_total_points"
    /// Somme Arcade déjà tenue par ScoreManager. Jamais effacée par les migrations.
    private static let arcadeTotalKey = "BlomixAvgTotalScore"
    private static let unlockedKey = "blomix_neon_unlocked"
    private static let seededKey = "blomix_total_points_seeded"

    /// Vrai après un déblocage de cette session, tant que l’accueil ne l’a pas montré.
    nonisolated(unsafe) private(set) static var celebrationPending = false

    static func isUnlocked(defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: unlockedKey)
    }

    static func totalPoints(defaults: UserDefaults = .standard) -> Int {
        max(0, defaults.integer(forKey: totalKey))
    }

    static func progressFraction(defaults: UserDefaults = .standard) -> CGFloat {
        let total = totalPoints(defaults: defaults)
        return CGFloat(min(total, threshold)) / CGFloat(threshold)
    }

    /// Une fois, au lancement. Le point de départ est la somme Arcade locale.
    /// Zen, Five, Super, Défi Five, Défi Super et Duel n’ont pas de somme locale :
    /// leurs parties d’avant ce binaire ne sont pas dans le total.
    /// - Returns: vrai si ce passage vient d’ouvrir le cadenas.
    @discardableResult
    static func seedIfNeeded(defaults: UserDefaults = .standard, announce: Bool = true) -> Bool {
        guard !defaults.bool(forKey: seededKey) else { return false }
        let arcade = max(0, defaults.integer(forKey: arcadeTotalKey))
        defaults.set(arcade, forKey: totalKey)
        defaults.set(true, forKey: seededKey)
        return unlockIfNeeded(defaults: defaults, announce: announce)
    }

    /// Ajoute le score d’une partie finie. Ignoré si `score` ≤ 0.
    /// - Returns: vrai si ce score vient d’ouvrir le cadenas.
    @discardableResult
    static func noteFinishedScore(_ score: Int, defaults: UserDefaults = .standard, announce: Bool = true) -> Bool {
        guard score > 0 else { return false }
        seedIfNeeded(defaults: defaults, announce: false)
        let sum = totalPoints(defaults: defaults)
        let next = sum > Int.max - score ? Int.max : sum + score
        defaults.set(next, forKey: totalKey)
        return unlockIfNeeded(defaults: defaults, announce: announce)
    }

    static func progressText(defaults: UserDefaults = .standard) -> String {
        String(
            format: BlomixL10n.neonProgressFormat,
            grouped(totalPoints(defaults: defaults)),
            grouped(threshold)
        )
    }

    static func consumeCelebration() -> Bool {
        guard celebrationPending else { return false }
        celebrationPending = false
        return true
    }

    private static func unlockIfNeeded(defaults: UserDefaults, announce: Bool) -> Bool {
        guard totalPoints(defaults: defaults) >= threshold else { return false }
        guard !defaults.bool(forKey: unlockedKey) else { return false }
        defaults.set(true, forKey: unlockedKey)
        if announce {
            celebrationPending = true
            NotificationCenter.default.post(name: .blomixNeonDidUnlock, object: nil)
        }
        return true
    }

    static func grouped(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    #if DEBUG
    /// DEBUG. Ouvre le cadenas sans jouer. Le total passe au seuil s’il est en dessous.
    static func debugForceUnlock() {
        if totalPoints() < threshold {
            UserDefaults.standard.set(threshold, forKey: totalKey)
        }
        UserDefaults.standard.set(true, forKey: seededKey)
        UserDefaults.standard.set(true, forKey: unlockedKey)
    }

    /// DEBUG. Referme le cadenas et remet le total à zéro. Quitte Néon si c’était le style en cours.
    static func debugReset() {
        UserDefaults.standard.set(0, forKey: totalKey)
        UserDefaults.standard.set(false, forKey: unlockedKey)
        UserDefaults.standard.set(true, forKey: seededKey)
        celebrationPending = false
        if BlomixLook.current == .neon {
            BlomixLook.apply(.classicDark)
        }
    }

    /// DEBUG. Pose le total. Au-dessus du seuil, le cadenas s’ouvre. En dessous, il se referme.
    static func debugSetTotal(_ value: Int) {
        let clamped = max(0, value)
        UserDefaults.standard.set(clamped, forKey: totalKey)
        UserDefaults.standard.set(true, forKey: seededKey)
        UserDefaults.standard.set(clamped >= threshold, forKey: unlockedKey)
        celebrationPending = false
        if clamped < threshold, BlomixLook.current == .neon {
            BlomixLook.apply(.classicDark)
        }
    }

    /// DEBUG, arguments de lancement. N’existe pas dans le binaire Release.
    static func applyLaunchArguments() {
        let args = ProcessInfo.processInfo.arguments
        func value(after flag: String) -> String? {
            guard let index = args.firstIndex(of: flag), index + 1 < args.count else { return nil }
            return args[index + 1]
        }
        if let raw = value(after: "-BlomixNeonPoints"), let points = Int(raw) {
            debugSetTotal(points)
        }
        if let skin = value(after: "-BlomixSkin") {
            BlomixSkinCatalog.shared.selectedSkinId = skin
        }
        switch value(after: "-BlomixLook") {
        case "neon":
            if isUnlocked() { BlomixLook.apply(.neon) }
        case "ink":
            BlomixLook.apply(.ink)
        case "light":
            BlomixLook.apply(.classicLight)
        case "dark":
            BlomixLook.apply(.classicDark)
        default:
            break
        }
    }
    #endif
}

extension Notification.Name {
    /// Le total vient de passer 1 000 000. L’accueil propose d’activer le style.
    static let blomixNeonDidUnlock = Notification.Name("blomixNeonDidUnlock")
}

// MARK: - Chrome

/// Textures cuites une fois, teintées par le skin. Le Classique et l’Encre n’appellent rien ici.
@MainActor
enum BlomixNeonChrome {
    /// Accueil : le style choisi. Une partie Néon garde ce chrome même si le joueur
    /// a déjà choisi Encre ou Clair pour la partie suivante. Une partie Encre gagne.
    /// `nonisolated` : lu par `BlomixAppearance`, qui n’est pas sur le MainActor.
    nonisolated static var isActive: Bool {
        if BlomixVisualStyle.activeRunIsInk { return false }
        if BlomixVisualStyle.activeRunIsNeon { return true }
        return BlomixVisualStyle.current == .neon
    }

    nonisolated static let paper = UIColor(hexRGB: 0x07060D)
    nonisolated static let paperSK = SKColor(cgColor: paper.cgColor)
    nonisolated static let horizon = UIColor(hexRGB: 0xFF2BD6)
    nonisolated static let horizonSK = SKColor(cgColor: horizon.cgColor)
    nonisolated static let scoreDigit = SKColor(red: 0.85, green: 1.0, blue: 1.0, alpha: 1)
    nonisolated static let signStroke = UIColor(hexRGB: 0xFF4AD8)

    static var prefersReducedMotion: Bool { UIAccessibility.isReduceMotionEnabled }

    private static var tubeCache: [String: SKTexture] = [:]
    private static var floorCache: [String: SKTexture] = [:]
    private static var sparkCache: SKTexture?
    private static var sparkImage: UIImage?
    private static var ringCache: [String: SKTexture] = [:]

    static func tubeTexture(color: SKColor, pointSize: CGSize) -> SKTexture {
        var r: CGFloat = 1, g: CGFloat = 1, b: CGFloat = 1, a: CGFloat = 1
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        let key = String(format: "%.3f-%.3f-%.3f-%.0f", r, g, b, pointSize.width)
        if let cached = tubeCache[key] { return cached }
        let side = max(pointSize.width, pointSize.height, 8)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { ctx in
            // Marge pour le halo cuit. Le corps reste la couleur du skin ; le cœur
            // n’est qu’un filament éclairci, sinon le blox lit comme un carré blanc.
            let pad = side * 0.10
            let rect = CGRect(x: pad, y: pad, width: side - pad * 2, height: side - pad * 2)
            let radius = min(rect.width, rect.height) * 0.22
            let path = UIBezierPath(roundedRect: rect, cornerRadius: radius)
            let glow = UIColor(red: r, green: g, blue: b, alpha: 0.55)
            ctx.cgContext.setShadow(offset: .zero, blur: 6, color: glow.cgColor)
            glow.setFill()
            path.fill()
            ctx.cgContext.setShadow(offset: .zero, blur: 0, color: nil)
            UIColor(red: r, green: g, blue: b, alpha: 1).setFill()
            path.fill()
            let coreInset = min(rect.width, rect.height) * 0.32
            let core = UIBezierPath(
                roundedRect: rect.insetBy(dx: coreInset, dy: coreInset),
                cornerRadius: radius * 0.35
            )
            UIColor(
                red: min(1, r * 0.35 + 0.65),
                green: min(1, g * 0.35 + 0.65),
                blue: min(1, b * 0.35 + 0.65),
                alpha: 1
            ).setFill()
            core.fill()
        }
        let texture = SKTexture(image: image)
        tubeCache[key] = texture
        return texture
    }

    static func sparkTexture() -> SKTexture {
        if let sparkCache { return sparkCache }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: CGSize(width: 16, height: 16), format: format).image { _ in
            let colors = [
                UIColor.white.cgColor,
                UIColor.white.withAlphaComponent(0).cgColor,
            ] as CFArray
            let space = CGColorSpaceCreateDeviceRGB()
            if let gradient = CGGradient(colorsSpace: space, colors: colors, locations: [0, 1]) {
                UIGraphicsGetCurrentContext()?.drawRadialGradient(
                    gradient,
                    startCenter: CGPoint(x: 8, y: 8),
                    startRadius: 0,
                    endCenter: CGPoint(x: 8, y: 8),
                    endRadius: 8,
                    options: []
                )
            }
        }
        let texture = SKTexture(image: image)
        sparkCache = texture
        sparkImage = image
        return texture
    }

    /// Même étincelle, pour les micro-blox UIKit des modales.
    static func sparkUIImage() -> UIImage {
        if let sparkImage { return sparkImage }
        _ = sparkTexture()
        return sparkImage ?? UIImage()
    }

    /// Contour de bouton : dégradé des six couleurs du skin, fond transparent.
    static func signRingTexture(size: CGSize, cornerRadius: CGFloat) -> SKTexture {
        let colors = skinHexKey()
        let key = "\(colors)|\(Int(size.width))|\(Int(size.height))"
        if let cached = ringCache[key] { return cached }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            let rect = CGRect(origin: .zero, size: size).insetBy(dx: 3, dy: 3)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: min(cornerRadius, rect.height / 2))
            ctx.cgContext.saveGState()
            ctx.cgContext.addPath(path.cgPath)
            ctx.cgContext.setLineWidth(3.5)
            ctx.cgContext.replacePathWithStrokedPath()
            ctx.cgContext.clip()
            let stops = skinUIColors()
            if let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: stops.map(\.cgColor) as CFArray,
                locations: nil
            ) {
                ctx.cgContext.drawLinearGradient(
                    gradient,
                    start: CGPoint(x: 0, y: size.height),
                    end: CGPoint(x: size.width, y: 0),
                    options: []
                )
            }
            ctx.cgContext.restoreGState()
        }
        let texture = SKTexture(image: image)
        ringCache[key] = texture
        return texture
    }

    /// Grille synthwave statique. Le défilement est un déplacement du sprite, pas un flou.
    static func floorTexture(size: CGSize) -> SKTexture {
        let w = max(32, (Int(size.width) / 20) * 20)
        let h = max(32, (Int(size.height) / 20) * 20)
        let key = "\(w)x\(h)"
        if let cached = floorCache[key] { return cached }
        let canvas = CGSize(width: w, height: h)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: canvas, format: format).image { ctx in
            let cg = ctx.cgContext
            let horizonY = canvas.height * 0.58
            if let glow = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [
                    horizon.withAlphaComponent(0.0).cgColor,
                    horizon.withAlphaComponent(0.28).cgColor,
                    UIColor(hexRGB: 0x7A4DFF).withAlphaComponent(0.0).cgColor,
                ] as CFArray,
                locations: [0, 0.45, 1]
            ) {
                cg.drawLinearGradient(
                    glow,
                    start: CGPoint(x: canvas.width / 2, y: horizonY + 30),
                    end: CGPoint(x: canvas.width / 2, y: horizonY - 80),
                    options: []
                )
            }
            cg.setStrokeColor(UIColor(hexRGB: 0xC86BFF).withAlphaComponent(0.45).cgColor)
            cg.setLineWidth(1)
            let vanish = CGPoint(x: canvas.width / 2, y: horizonY)
            let bottom: CGFloat = 8
            for step in stride(from: 0, through: Int(canvas.width), by: 36) {
                cg.move(to: vanish)
                cg.addLine(to: CGPoint(x: CGFloat(step), y: bottom))
            }
            var y = horizonY
            var gap: CGFloat = 8
            while y > bottom {
                cg.move(to: CGPoint(x: 0, y: y))
                cg.addLine(to: CGPoint(x: canvas.width, y: y))
                y -= gap
                gap *= 1.18
            }
            cg.strokePath()
        }
        let texture = SKTexture(image: image)
        floorCache[key] = texture
        return texture
    }

    static func scanlineTexture() -> SKTexture {
        let key = "scan"
        if let cached = floorCache[key] { return cached }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4), format: format).image { ctx in
            ctx.cgContext.setFillColor(UIColor.white.withAlphaComponent(0.16).cgColor)
            ctx.cgContext.fill(CGRect(x: 0, y: 0, width: 4, height: 1))
        }
        let texture = SKTexture(image: image)
        floorCache[key] = texture
        return texture
    }

    /// Bandes horizontales transparentes. Le sprite défile ; la perspective reste fixe.
    static func scrollBandTexture() -> SKTexture {
        let key = "band"
        if let cached = floorCache[key] { return cached }
        let canvas = CGSize(width: 64, height: 256)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: canvas, format: format).image { ctx in
            ctx.cgContext.setStrokeColor(UIColor(hexRGB: 0xC86BFF).withAlphaComponent(0.55).cgColor)
            ctx.cgContext.setLineWidth(1)
            var y: CGFloat = 8
            var gap: CGFloat = 10
            while y < canvas.height {
                ctx.cgContext.move(to: CGPoint(x: 0, y: y))
                ctx.cgContext.addLine(to: CGPoint(x: canvas.width, y: y))
                y += gap
                gap = min(gap * 1.08, 28)
            }
            ctx.cgContext.strokePath()
        }
        let texture = SKTexture(image: image)
        floorCache[key] = texture
        return texture
    }

    static func sparkEmitter(color: SKColor, count: Int) -> SKEmitterNode {
        let reduced = prefersReducedMotion
        let emitter = SKEmitterNode()
        emitter.particleTexture = sparkTexture()
        emitter.particleColor = color
        emitter.particleColorBlendFactor = 1
        emitter.particleBlendMode = .add
        let births = reduced ? 4 : max(4, count)
        emitter.numParticlesToEmit = births
        emitter.particleBirthRate = reduced ? 12 : 80
        emitter.particleLifetime = 0.38
        emitter.particleLifetimeRange = 0.12
        emitter.particleSpeed = reduced ? 40 : 120
        emitter.particleSpeedRange = 50
        emitter.emissionAngleRange = .pi * 2
        emitter.particleScale = 0.28
        emitter.particleScaleRange = 0.12
        emitter.particleAlpha = 0.9
        emitter.particleAlphaSpeed = -2.2
        return emitter
    }

    /// Léger scintillement, une fois, loin d’un clignotement. Rien si Réduire les animations.
    static func rareFlickerAction() -> SKAction? {
        guard !prefersReducedMotion else { return nil }
        let wait = SKAction.wait(forDuration: Double.random(in: 4.5...8.0))
        let dip = SKAction.fadeAlpha(to: 0.86, duration: 0.08)
        let back = SKAction.fadeAlpha(to: 1, duration: 0.10)
        return SKAction.sequence([wait, dip, back])
    }

    private static func skinUIColors() -> [UIColor] {
        let keys = ["red", "orange", "yellow", "green", "blue", "purple"]
        let colors = keys.compactMap { BlomixSkinCatalog.shared.bloxUIColor(forNormalizedKey: $0) }
        return colors.count >= 2 ? colors : [signStroke, UIColor(hexRGB: 0x7A4DFF)]
    }

    private static func skinHexKey() -> String {
        skinUIColors().map { color in
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            color.getRed(&r, green: &g, blue: &b, alpha: &a)
            return String(format: "%.2f%.2f%.2f", r, g, b)
        }.joined()
    }
}

// MARK: - Célébration

/// Plein écran après le passage des 1 000 000. Propose d’activer Néon tout de suite.
@MainActor
final class BlomixNeonUnlockViewController: UIViewController {
    var onActivate: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = BlomixNeonChrome.paper
        let title = UILabel()
        title.text = BlomixL10n.neonUnlockedTitle
        title.textColor = .white
        title.font = UIFont(name: BlomixTypeRole.neonDisplayPostScriptName, size: 28)
            ?? BlomixTypography.displayFont(size: 28)
        title.textAlignment = .center
        title.numberOfLines = 0
        title.alpha = BlomixNeonChrome.prefersReducedMotion ? 1 : 0
        let body = UILabel()
        body.text = BlomixL10n.neonUnlockedMessage
        body.textColor = UIColor(white: 0.86, alpha: 1)
        body.font = BlomixTypography.uiFont(size: 17, weight: .medium)
        body.textAlignment = .center
        body.numberOfLines = 0
        let activate = BlomixUIButton()
        activate.setTitle(BlomixL10n.neonActivate, for: .normal)
        BlomixUIDestinationButtonStyle.apply(to: activate, fontSize: 18, weight: .semibold)
        activate.addAction(UIAction { [weak self] _ in
            self?.onActivate?()
            self?.dismiss(animated: true)
        }, for: .touchUpInside)
        let later = BlomixUIButton()
        later.setTitle(BlomixL10n.neonNotNow, for: .normal)
        BlomixUIDestinationButtonStyle.apply(to: later, fontSize: 16, weight: .medium)
        later.addAction(UIAction { [weak self] _ in
            self?.dismiss(animated: true)
        }, for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [title, body, activate, later])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 28),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -28),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
        guard !BlomixNeonChrome.prefersReducedMotion else { return }
        title.transform = CGAffineTransform(translationX: 0, y: 10)
        UIView.animate(withDuration: 0.45, delay: 0.05, options: [.curveEaseOut]) {
            title.alpha = 1
            title.transform = .identity
        }
    }
}
