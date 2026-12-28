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
    /// Depuis le haut de l’image. Les rayons s’y rejoignent.
    nonisolated static let horizonFraction: CGFloat = 0.58
    nonisolated static let horizonSK = SKColor(cgColor: horizon.cgColor)
    nonisolated static let scoreDigit = SKColor(red: 0.85, green: 1.0, blue: 1.0, alpha: 1)
    nonisolated static let signStroke = UIColor(hexRGB: 0xFF4AD8)
    /// Tubes des planches `docs/design/neon-arcade/`. Le cœur du trait est blanc.
    nonisolated static let tubeCyan = UIColor(hexRGB: 0x3DF6FF)
    nonisolated static let tubeMagenta = UIColor(hexRGB: 0xFF2BD6)
    nonisolated static let tubeYellow = UIColor(hexRGB: 0xFFE14A)
    nonisolated static let tubeRed = UIColor(hexRGB: 0xFF3B4E)
    nonisolated static let tubeGold = UIColor(hexRGB: 0xFFC14A)

    /// Même teinte, pour l’âme d’un arc posé sur un blox. Pas de poussée vers le blanc.
    nonisolated static func bloxArcColor(_ color: SKColor) -> SKColor {
        var r: CGFloat = 1, g: CGFloat = 1, b: CGFloat = 1, a: CGFloat = 1
        guard color.getRed(&r, green: &g, blue: &b, alpha: &a) else { return color }
        return SKColor(red: r, green: g, blue: b, alpha: 1)
    }

    /// Même libellé, même couleur, d’un rebuild à l’autre.
    nonisolated static func signColor(for text: String) -> UIColor {
        let palette = [tubeMagenta, tubeCyan, signStroke]
        guard !text.isEmpty else { return tubeMagenta }
        let sum = text.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        return palette[sum % palette.count]
    }

    static var prefersReducedMotion: Bool { UIAccessibility.isReduceMotionEnabled }

    /// Trait, flash et couronne posés dans la grille. Pas un `cell_` :
    /// `drawGrid` doit les nommer pour les retirer, sinon la trace reste.
    static let dischargeName = "blomixNeonDischarge"

    private static var tubeCache: [String: SKTexture] = [:]
    private static var floorCache: [String: SKTexture] = [:]
    private static var sparkCache: SKTexture?
    private static var sparkCoreCache: SKTexture?
    private static var ringCache: [String: SKTexture] = [:]

    /// Arc horizontal cuit. La largeur porte le zigzag, la hauteur le halo.
    static let sparkCanvas = CGSize(width: 48, height: 28)

    static func tubeTexture(color: SKColor, pointSize: CGSize) -> SKTexture {
        var r: CGFloat = 1, g: CGFloat = 1, b: CGFloat = 1, a: CGFloat = 1
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        let side = max(pointSize.width, pointSize.height, 8)
        let key = String(format: "%.3f-%.3f-%.3f-%.1f", r, g, b, side)
        if let cached = tubeCache[key] { return cached }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { ctx in
            // Le blox remplit son logement. Verre sombre, tour épais, halo vers l'intérieur.
            // Le halo est cuit (pas de flou de scène, pas de lampe blanche).
            let cg = ctx.cgContext
            let tubeWidth = min(4.8, max(1.9, side * 0.115))
            let pad = tubeWidth * 0.5 + min(0.7, side * 0.02)
            let rect = CGRect(x: pad, y: pad, width: side - pad * 2, height: side - pad * 2)
            let radius = min(5.5, rect.width * 0.16)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: radius)
            let tube = UIColor(red: r, green: g, blue: b, alpha: 1)
            // Verre teinté : la teinte du blox est lisible, plus sombre au centre que vers le trait.
            cg.saveGState()
            cg.addPath(path.cgPath)
            cg.clip()
            if let glass = Self.neonGlassGradient(from: tube) {
                let center = CGPoint(x: rect.midX, y: rect.midY)
                cg.drawRadialGradient(
                    glass,
                    startCenter: center,
                    startRadius: 0,
                    endCenter: center,
                    endRadius: hypot(rect.width, rect.height) * 0.5,
                    options: []
                )
            } else {
                cg.setFillColor(UIColor(red: r * 0.07, green: g * 0.05, blue: b * 0.10, alpha: 0.68).cgColor)
                cg.addPath(path.cgPath)
                cg.fillPath()
            }
            cg.restoreGState()
            // Queue douce, puis lèvre chaude par-dessus. Les deux sont coupées par le verre.
            let glowLip = min(4.4, max(2.0, side * 0.10))
            let glowTail = min(8.5, max(3.2, side * 0.19))
            cg.saveGState()
            cg.addPath(path.cgPath)
            cg.clip()
            cg.setLineJoin(.round)
            cg.setLineWidth(tubeWidth)
            cg.setShadow(offset: .zero, blur: glowTail, color: tube.withAlphaComponent(0.85).cgColor)
            cg.setStrokeColor(tube.withAlphaComponent(0.45).cgColor)
            cg.addPath(path.cgPath)
            cg.strokePath()
            cg.setShadow(offset: .zero, blur: glowLip, color: tube.cgColor)
            cg.setStrokeColor(tube.withAlphaComponent(0.70).cgColor)
            cg.addPath(path.cgPath)
            cg.strokePath()
            cg.restoreGState()
            cg.setShadow(offset: .zero, blur: min(3.2, side * 0.08), color: tube.withAlphaComponent(0.80).cgColor)
            cg.setStrokeColor(tube.cgColor)
            cg.setLineWidth(tubeWidth)
            cg.setLineJoin(.round)
            cg.addPath(path.cgPath)
            cg.strokePath()
            cg.setShadow(offset: .zero, blur: 0, color: nil)
            let hot = UIColor(
                red: min(1, r + 0.40),
                green: min(1, g + 0.40),
                blue: min(1, b + 0.40),
                alpha: 1
            )
            cg.setStrokeColor(hot.cgColor)
            cg.setLineWidth(max(1.05, tubeWidth * 0.30))
            cg.addPath(path.cgPath)
            cg.strokePath()
        }
        let texture = SKTexture(image: image)
        tubeCache[key] = texture
        return texture
    }

    /// Du centre vers le bord intérieur du trait. La luminosité reste sous celle du néon.
    private static func neonGlassGradient(from tube: UIColor) -> CGGradient? {
        var hue: CGFloat = 0, sat: CGFloat = 0, bri: CGFloat = 0, alpha: CGFloat = 0
        guard tube.getHue(&hue, saturation: &sat, brightness: &bri, alpha: &alpha), sat >= 0.08 else {
            return nil
        }
        let glassSat = min(1, max(sat, 0.55))
        func glass(_ brightness: CGFloat, _ alpha: CGFloat) -> CGColor {
            UIColor(hue: hue, saturation: glassSat, brightness: brightness, alpha: alpha).cgColor
        }
        return CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: [glass(0.18, 0.86), glass(0.24, 0.88), glass(0.42, 0.92)] as CFArray,
            locations: [0, 0.55, 1]
        )
    }

    /// Bombe : disque de verre sombre, anneau rouge. Pas le dégradé Classique.
    static func bombDiscTexture(pointSize: CGSize) -> SKTexture {
        let side = max(pointSize.width, pointSize.height, 8)
        let key = String(format: "bomb-%.1f", side)
        if let cached = tubeCache[key] { return cached }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { ctx in
            let cg = ctx.cgContext
            let pad = min(2.4, side * 0.08)
            let rect = CGRect(x: pad, y: pad, width: side - pad * 2, height: side - pad * 2)
            let path = UIBezierPath(ovalIn: rect)
            cg.addPath(path.cgPath)
            cg.setFillColor(UIColor(red: 0.10, green: 0.02, blue: 0.04, alpha: 0.72).cgColor)
            cg.fillPath()
            let tubeWidth = min(3.2, max(1.6, rect.width * 0.09))
            cg.setShadow(offset: .zero, blur: min(6, side * 0.18), color: tubeMagenta.withAlphaComponent(0.95).cgColor)
            cg.setStrokeColor(tubeRed.cgColor)
            cg.setLineWidth(tubeWidth)
            cg.addPath(path.cgPath)
            cg.strokePath()
            cg.setShadow(offset: .zero, blur: 0, color: nil)
            cg.setStrokeColor(UIColor(red: 1, green: 0.62, blue: 0.68, alpha: 1).cgColor)
            cg.setLineWidth(max(0.8, tubeWidth * 0.22))
            cg.addPath(path.cgPath)
            cg.strokePath()
        }
        let texture = SKTexture(image: image)
        tubeCache[key] = texture
        return texture
    }

    /// Zigzag partagé. Halo large et âme fine suivent le même chemin.
    private static func sparkBoltPath() -> CGPath {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 4, y: 14))
        path.addLine(to: CGPoint(x: 16, y: 7))
        path.addLine(to: CGPoint(x: 29, y: 21))
        path.addLine(to: CGPoint(x: 44, y: 13))
        return path
    }

    private static func renderSparkBolt(lineWidth: CGFloat, alpha: CGFloat, blur: CGFloat) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = false
        return UIGraphicsImageRenderer(size: sparkCanvas, format: format).image { ctx in
            let cg = ctx.cgContext
            let path = sparkBoltPath()
            cg.setLineCap(.round)
            cg.setLineJoin(.round)
            cg.addPath(path)
            if blur > 0 {
                cg.setShadow(offset: .zero, blur: blur, color: UIColor.white.withAlphaComponent(alpha).cgColor)
            }
            cg.setStrokeColor(UIColor.white.withAlphaComponent(alpha).cgColor)
            cg.setLineWidth(lineWidth)
            cg.strokePath()
        }
    }

    /// Arc électrique blanc. Teinté par `colorBlendFactor` ou `particleColor`.
    /// Halo large, puis âme plus opaque : une fois teinté, le centre reste chaud.
    static func sparkTexture() -> SKTexture {
        if let sparkCache { return sparkCache }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: sparkCanvas, format: format).image { ctx in
            let cg = ctx.cgContext
            let path = sparkBoltPath()
            cg.setLineCap(.round)
            cg.setLineJoin(.round)
            cg.addPath(path)
            cg.setShadow(offset: .zero, blur: 2.2, color: UIColor.white.withAlphaComponent(0.55).cgColor)
            cg.setStrokeColor(UIColor.white.withAlphaComponent(0.55).cgColor)
            cg.setLineWidth(6.2)
            cg.strokePath()
            cg.setShadow(offset: .zero, blur: 0, color: nil)
            cg.addPath(path)
            cg.setStrokeColor(UIColor.white.cgColor)
            cg.setLineWidth(1.8)
            cg.strokePath()
        }
        let texture = SKTexture(image: image)
        texture.filteringMode = .linear
        sparkCache = texture
        return texture
    }

    /// Âme blanche, posée sur le halo teinté des arcs construits à la main.
    static func sparkCoreTexture() -> SKTexture {
        if let sparkCoreCache { return sparkCoreCache }
        let image = renderSparkBolt(lineWidth: 1.7, alpha: 1, blur: 0)
        let texture = SKTexture(image: image)
        texture.filteringMode = .linear
        sparkCoreCache = texture
        return texture
    }

    /// Court arc : halo teinté + âme blanche, additif. `length` est la longueur en pt.
    /// L’orientation suit le vol si `angle` est donné (0 = vers la droite).
    static func electricArcNode(color: SKColor, length: CGFloat, angle: CGFloat? = nil) -> SKNode {
        let span = max(7, min(22, length))
        let height = span * sparkCanvas.height / sparkCanvas.width
        let size = CGSize(width: span, height: height)
        let root = BlomixNeonArcNode()
        let halo = SKSpriteNode(texture: sparkTexture(), size: size)
        halo.color = color
        halo.blendMode = .add
        let core = SKSpriteNode(texture: sparkCoreTexture(), size: size)
        core.color = .white
        core.blendMode = .add
        root.addPart(halo, weight: prefersReducedMotion ? 0.55 : 0.9)
        root.addPart(core, weight: prefersReducedMotion ? 0.7 : 1)
        root.zRotation = angle ?? CGFloat.random(in: -.pi ... .pi)
        root.startAlphaFollow()
        return root
    }

    /// Enseigne : un seul néon, halo cuit. Le dégradé du skin reste sur les blox.
    static func signRingTexture(size: CGSize, cornerRadius: CGFloat, color: UIColor = signStroke) -> SKTexture {
        var r: CGFloat = 1, g: CGFloat = 1, b: CGFloat = 1, a: CGFloat = 1
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        let key = String(format: "ring-%.2f%.2f%.2f-%d-%d", r, g, b, Int(size.width), Int(size.height))
        if let cached = ringCache[key] { return cached }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            let cg = ctx.cgContext
            let rect = CGRect(origin: .zero, size: size).insetBy(dx: 4, dy: 4)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: min(cornerRadius, rect.height / 2))
            cg.setShadow(offset: .zero, blur: 6, color: color.withAlphaComponent(0.9).cgColor)
            cg.setStrokeColor(color.cgColor)
            cg.setLineWidth(3.2)
            cg.addPath(path.cgPath)
            cg.strokePath()
            cg.setShadow(offset: .zero, blur: 0, color: nil)
            cg.setStrokeColor(UIColor.white.withAlphaComponent(0.9).cgColor)
            cg.setLineWidth(1.15)
            cg.addPath(path.cgPath)
            cg.strokePath()
        }
        let texture = SKTexture(image: image)
        ringCache[key] = texture
        return texture
    }

    private static var signCache: [String: SKTexture] = [:]
    private static var signSizeCache: [String: CGSize] = [:]

    /// Halo cuit. `.tilt` : 3 couches (2 si Réduire les animations). `.digit` : un halo serré.
    enum SignHalo: String {
        case tilt
        case digit
    }

    /// Glyphe en tube creux. Défaut : Tilt Neon, halo de titre.
    /// Le score passe Orbitron et `.digit`. Le texte courant ne passe pas ici.
    static func signTexture(
        text: String,
        pointSize: CGFloat,
        tube: UIColor,
        glow: UIColor,
        face: String? = nil,
        halo: SignHalo = .tilt
    ) -> (texture: SKTexture, size: CGSize) {
        var tr: CGFloat = 0, tg: CGFloat = 0, tb: CGFloat = 0, ta: CGFloat = 0
        var gr: CGFloat = 0, gg: CGFloat = 0, gb: CGFloat = 0, ga: CGFloat = 0
        tube.getRed(&tr, green: &tg, blue: &tb, alpha: &ta)
        glow.getRed(&gr, green: &gg, blue: &gb, alpha: &ga)
        let reduced = prefersReducedMotion
        let faceName = face ?? BlomixNeonTypography.displayPostScriptName
        let key = String(
            format: "%@|%.0f|%.2f%.2f%.2f|%.2f%.2f%.2f|%@|%@|%d",
            text, pointSize, tr, tg, tb, gr, gg, gb, faceName, halo.rawValue, reduced ? 1 : 0
        )
        if let texture = signCache[key], let size = signSizeCache[key] {
            return (texture, size)
        }
        let font = UIFont(name: faceName, size: pointSize)
            ?? .systemFont(ofSize: pointSize, weight: .semibold)
        let measured = (text as NSString).size(withAttributes: [.font: font])
        let pad: CGFloat
        switch halo {
        case .tilt:
            pad = pointSize * (reduced ? 0.28 : 0.62)
        case .digit:
            pad = pointSize * 0.36
        }
        let canvas = CGSize(
            width: max(8, ceil(measured.width + pad * 2)),
            height: max(8, ceil(measured.height + pad * 2))
        )
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: canvas, format: format).image { ctx in
            let origin = CGPoint(
                x: (canvas.width - measured.width) / 2,
                y: (canvas.height - measured.height) / 2
            )
            let cg = ctx.cgContext
            func stroke(_ color: UIColor, width: CGFloat, blur: CGFloat, shadow: UIColor?) {
                cg.setShadow(offset: .zero, blur: blur, color: shadow?.cgColor)
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: font,
                    .foregroundColor: UIColor.clear,
                    .strokeColor: color,
                    .strokeWidth: width,
                ]
                (text as NSString).draw(at: origin, withAttributes: attrs)
            }
            switch halo {
            case .tilt where !reduced:
                stroke(glow.withAlphaComponent(0.75), width: 18, blur: pointSize * 0.34, shadow: glow.withAlphaComponent(0.75))
                stroke(tube.withAlphaComponent(0.9), width: 16, blur: pointSize * 0.16, shadow: tube.withAlphaComponent(0.9))
                stroke(.white, width: 7, blur: 0, shadow: nil)
            case .tilt:
                stroke(tube.withAlphaComponent(0.8), width: 14, blur: pointSize * 0.06, shadow: tube.withAlphaComponent(0.8))
                stroke(.white, width: 6, blur: 0, shadow: nil)
            case .digit:
                let blur = pointSize * (reduced ? 0.04 : 0.12)
                stroke(glow.withAlphaComponent(0.85), width: 14, blur: blur, shadow: glow.withAlphaComponent(0.85))
                stroke(.white, width: 6, blur: 0, shadow: nil)
            }
        }
        let texture = SKTexture(image: image)
        texture.filteringMode = .linear
        signCache[key] = texture
        signSizeCache[key] = image.size
        return (texture, image.size)
    }

    /// Lettres centrées. Chaque enfant est une lettre, pour l’allumage un par un.
    static func wordmarkNode(text: String, pointSize: CGFloat) -> SKNode {
        let node = SKNode()
        let font = UIFont(name: BlomixTypeRole.neonDisplayPostScriptName, size: pointSize)
            ?? .systemFont(ofSize: pointSize, weight: .semibold)
        let chars = Array(text)
        let advances = chars.map { (String($0) as NSString).size(withAttributes: [.font: font]).width }
        let total = advances.reduce(0, +)
        var x = -total / 2
        for (index, character) in chars.enumerated() {
            let sign = signTexture(
                text: String(character),
                pointSize: pointSize,
                tube: tubeCyan,
                glow: tubeMagenta
            )
            let sprite = SKSpriteNode(texture: sign.texture, size: sign.size)
            sprite.position = CGPoint(x: x + advances[index] / 2, y: 0)
            sprite.zPosition = 1
            sprite.name = "neonLetter\(index)"
            node.addChild(sprite)
            x += advances[index]
        }
        return node
    }

    /// Allume les lettres une fois. Réduire les animations : le mot est déjà là.
    static func revealLetters(_ node: SKNode, onPunch: @escaping () -> Void) {
        let letters = node.children.sorted { $0.position.x < $1.position.x }
        guard !prefersReducedMotion, !letters.isEmpty else { return }
        for (index, letter) in letters.enumerated() {
            letter.alpha = 0
            letter.setScale(0.35)
            let delay = 0.20 + Double(index) * 0.18
            letter.run(.sequence([
                .wait(forDuration: delay),
                .run { onPunch() },
                .group([
                    .fadeIn(withDuration: 0.12),
                    .scale(to: 1, duration: 0.16),
                ]),
            ]))
        }
    }

    /// Décor seulement. La grille de jeu reste plate, par-dessus, dans `GameScene`.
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
            let horizonY = canvas.height * horizonFraction
            // Étoiles fixes sous le point de fuite. Pas d’animation.
            var starSeed: UInt64 = 0x4E454F4E
            func starUnit() -> CGFloat {
                starSeed = starSeed &* 6364136223846793005 &+ 1
                return CGFloat((starSeed >> 33) % 1000) / 1000
            }
            for _ in 0..<42 {
                let x = starUnit() * canvas.width
                let y = horizonY + starUnit() * (canvas.height - horizonY)
                let radius = 0.6 + starUnit() * 1.15
                cg.setFillColor(UIColor.white.withAlphaComponent(0.28 + starUnit() * 0.5).cgColor)
                cg.fillEllipse(in: CGRect(x: x, y: y, width: radius, height: radius))
            }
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
            // Tour complet, pas constant. n referme exactement 2π.
            // Au bord le plus proche, l’arc entre deux rayons reste d’environ 36 pt.
            let nearest = Double(min(horizonY, canvas.height - horizonY, canvas.width / 2))
            let rayCount = max(12, Int((2 * .pi * nearest / 36).rounded()))
            let rayAngle = (2 * CGFloat.pi) / CGFloat(rayCount)
            for index in 0..<rayCount {
                let angle = CGFloat(index) * rayAngle
                let dx = cos(angle)
                let dy = sin(angle)
                var reach = CGFloat.greatestFiniteMagnitude
                if dx > 0.0001 {
                    reach = min(reach, (canvas.width - vanish.x) / dx)
                } else if dx < -0.0001 {
                    reach = min(reach, (0 - vanish.x) / dx)
                }
                if dy > 0.0001 {
                    reach = min(reach, (canvas.height - vanish.y) / dy)
                } else if dy < -0.0001 {
                    reach = min(reach, (0 - vanish.y) / dy)
                }
                guard reach.isFinite else { continue }
                cg.move(to: vanish)
                cg.addLine(to: CGPoint(x: vanish.x + dx * reach, y: vanish.y + dy * reach))
            }
            let bottom: CGFloat = 8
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
        // La texture est un arc de 48 pt. 0,30 → environ 14 pt, assez pour lire le zigzag.
        emitter.particleScale = 0.30
        emitter.particleScaleRange = 0.08
        emitter.particleRotationRange = .pi * 2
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

}

// MARK: - Arc électrique

/// Un arc additif ne suit pas l’alpha de son parent : le fondu du conteneur
/// le laissait allumé dans la grille. L’opacité est recopiée sur l’alpha
/// du halo et de l’âme. Leur couleur garde l’alpha à 1, sinon le fondu
/// serait compté deux fois.
final class BlomixNeonArcNode: SKNode {
    static let sparkName = "blomixNeonSpark"
    static let followKey = "neonArcFollow"
    /// Filet si une action (SCRUMBLX, pause) a annulé le `removeFromParent`.
    static let maxLife: TimeInterval = 6

    private struct Part {
        weak var sprite: SKSpriteNode?
        var weight: CGFloat
        var r: CGFloat
        var g: CGFloat
        var b: CGFloat
    }

    private var parts: [Part] = []
    let born = Date().timeIntervalSinceReferenceDate

    /// Le mode `.add` additionne la couleur du fragment. Ce shader y met
    /// déjà l’alpha du sprite, sinon le trait reste à pleine lumière.
    private static let fadeShader: SKShader = SKShader(source: """
    void main() {
        vec4 tex = texture2D(u_texture, v_tex_coord);
        gl_FragColor = tex * v_color_mix;
    }
    """)

    override var alpha: CGFloat {
        didSet { pushAlpha() }
    }

    func addPart(_ sprite: SKSpriteNode, weight: CGFloat) {
        var r: CGFloat = 1, g: CGFloat = 1, b: CGFloat = 1, a: CGFloat = 1
        if !sprite.color.getRed(&r, green: &g, blue: &b, alpha: &a) {
            r = 1
            g = 1
            b = 1
        }
        sprite.colorBlendFactor = 1
        sprite.color = SKColor(red: r, green: g, blue: b, alpha: 1)
        sprite.shader = Self.fadeShader
        sprite.alpha = 1
        parts.append(Part(sprite: sprite, weight: weight, r: r, g: g, b: b))
        addChild(sprite)
    }

    /// C’est l’alpha du sprite que le mode `.add` multiplie. L’alpha du
    /// parent, et celui caché dans `SKColor`, ne changent pas le trait.
    func pushAlpha() {
        let parentAlpha = alpha
        for part in parts {
            guard let sprite = part.sprite else { continue }
            sprite.alpha = max(0, min(1, parentAlpha * part.weight))
        }
    }

    func startAlphaFollow() {
        name = Self.sparkName
        pushAlpha()
        let follow = SKAction.customAction(withDuration: 60) { node, _ in
            (node as? BlomixNeonArcNode)?.pushAlpha()
        }
        run(.repeatForever(follow), withKey: Self.followKey)
    }
}

// MARK: - Couronne (arcs collés au contour)

/// Arcs qui rampent sur le bord du blox. Deux traits pour toute la décharge
/// (halo + âme), redessinés toutes les 45–90 ms. Pas un émetteur.
/// Le fondu est l’alpha du trait : `.add` ignore l’alpha du parent.
final class BlomixNeonCoronaNode: SKNode {
    struct ChainCell {
        var center: CGPoint
        var boltTime: TimeInterval
        var row: Int
        var col: Int
        var color: SKColor
    }

    /// Contour échantillonné par longueur, normale vers l’extérieur.
    /// Le carré de la chaîne ne passe pas par ici : il garde `contourPoint`.
    struct Loop {
        var samples: [CGPoint]
        var normals: [CGPoint]
        var perimeter: CGFloat

        func point(at t: CGFloat) -> (CGPoint, CGPoint) {
            let count = samples.count
            guard count >= 2 else {
                return (samples.first ?? .zero, CGPoint(x: 0, y: 1))
            }
            var x = t.truncatingRemainder(dividingBy: 1)
            if x < 0 { x += 1 }
            let scaled = x * CGFloat(count)
            let index = min(count - 1, Int(scaled))
            let next = (index + 1) % count
            let u = scaled - CGFloat(index)
            let a = samples[index]
            let b = samples[next]
            let point = CGPoint(x: a.x + (b.x - a.x) * u, y: a.y + (b.y - a.y) * u)
            let na = normals[index]
            let nb = normals[next]
            var nx = na.x + (nb.x - na.x) * u
            var ny = na.y + (nb.y - na.y) * u
            let len = max(0.001, hypot(nx, ny))
            nx /= len
            ny /= len
            return (point, CGPoint(x: nx, y: ny))
        }

        static func circle(radius: CGFloat, center: CGPoint = .zero) -> Loop {
            let r = max(1, radius)
            let count = 48
            var samples: [CGPoint] = []
            var normals: [CGPoint] = []
            samples.reserveCapacity(count)
            for index in 0..<count {
                let angle = CGFloat.pi / 2 - CGFloat(index) / CGFloat(count) * 2 * .pi
                let normal = CGPoint(x: cos(angle), y: sin(angle))
                samples.append(CGPoint(x: center.x + normal.x * r, y: center.y + normal.y * r))
                normals.append(normal)
            }
            return Loop(samples: samples, normals: normals, perimeter: 2 * .pi * r)
        }

        /// Ellipse inscrite dans le disque. `squeeze` < 1 traverse la face :
        /// un arc qui rampe dessus se lit comme un méridien, d’un bord à l’autre.
        static func ellipse(radius: CGFloat, squeeze: CGFloat, rotation: CGFloat) -> Loop {
            let major = max(1, radius)
            let minor = max(1, major * min(0.92, max(0.28, squeeze)))
            let count = 48
            let turn = CGPoint(x: cos(rotation), y: sin(rotation))
            var samples: [CGPoint] = []
            var normals: [CGPoint] = []
            samples.reserveCapacity(count)
            var perimeter: CGFloat = 0
            var previous: CGPoint?
            for index in 0..<count {
                let angle = CGFloat(index) / CGFloat(count) * 2 * .pi
                let local = CGPoint(x: cos(angle) * major, y: sin(angle) * minor)
                let point = CGPoint(
                    x: local.x * turn.x - local.y * turn.y,
                    y: local.x * turn.y + local.y * turn.x
                )
                let tx = -sin(angle) * major
                let ty = cos(angle) * minor
                var nx = ty
                var ny = -tx
                let len = max(0.001, hypot(nx, ny))
                nx /= len
                ny /= len
                let normal = CGPoint(
                    x: nx * turn.x - ny * turn.y,
                    y: nx * turn.y + ny * turn.x
                )
                if let previous {
                    perimeter += hypot(point.x - previous.x, point.y - previous.y)
                }
                samples.append(point)
                normals.append(normal)
                previous = point
            }
            if let previous, let first = samples.first {
                perimeter += hypot(first.x - previous.x, first.y - previous.y)
            }
            return Loop(samples: samples, normals: normals, perimeter: max(1, perimeter))
        }

        /// Rectangle arrondi, sens horaire, y vers le haut. Même famille que le carré des blox.
        static func roundedRect(width: CGFloat, height: CGFloat, corner: CGFloat, center: CGPoint = .zero) -> Loop {
            let w = max(2, width)
            let h = max(2, height)
            let radius = min(max(0, corner), min(w, h) / 2)
            let straightW = max(0, w - 2 * radius)
            let straightH = max(0, h - 2 * radius)
            let perimeter = 2 * (straightW + straightH) + 2 * .pi * radius
            let count = 64
            var samples: [CGPoint] = []
            var normals: [CGPoint] = []
            samples.reserveCapacity(count)
            for index in 0..<count {
                let local = rectPoint(
                    t: CGFloat(index) / CGFloat(count),
                    width: w,
                    height: h,
                    radius: radius,
                    perimeter: perimeter
                )
                samples.append(CGPoint(x: center.x + local.0.x, y: center.y + local.0.y))
                normals.append(local.1)
            }
            return Loop(samples: samples, normals: normals, perimeter: max(1, perimeter))
        }

        /// Glyphe Tilt Neon, plus long sous-chemin, centré sur l’origine du sprite.
        /// Boîte légèrement arrondie si la police ou le tracé manque.
        static func glyphOrBox(character: String, pointSize: CGFloat, box: CGSize) -> Loop {
            if let glyph = glyph(character: character, pointSize: pointSize) {
                return glyph
            }
            let width = max(8, box.width * 0.55)
            let height = max(8, box.height * 0.48)
            return roundedRect(width: width, height: height, corner: min(4, height / 2))
        }

        /// Chiffre Orbitron du gros score. Même repli que les lettres si le tracé manque.
        static func digitOrBox(character: String, pointSize: CGFloat, box: CGSize) -> Loop {
            if let glyph = glyph(
                character: character,
                pointSize: pointSize,
                fontName: BlomixNeonTypography.digitPostScriptName
            ) {
                return glyph
            }
            let pad = pointSize * 0.36
            let width = max(8, box.width - pad * 2)
            let height = max(8, box.height - pad * 2)
            return roundedRect(width: width, height: height, corner: min(4, height / 2))
        }

        static func glyph(
            character: String,
            pointSize: CGFloat,
            fontName: String = BlomixNeonTypography.displayPostScriptName
        ) -> Loop? {
            guard let font = UIFont(name: fontName, size: pointSize) else { return nil }
            let ctFont = font as CTFont
            let units = Array(character.utf16)
            guard !units.isEmpty else { return nil }
            var glyphs = [CGGlyph](repeating: 0, count: units.count)
            let found = units.withUnsafeBufferPointer { buffer -> Bool in
                guard let base = buffer.baseAddress else { return false }
                return CTFontGetGlyphsForCharacters(ctFont, base, &glyphs, units.count)
            }
            guard found, glyphs[0] != 0, let path = CTFontCreatePathForGlyph(ctFont, glyphs[0], nil) else {
                return nil
            }
            let subs = flatten(path)
            guard let best = subs.max(by: { polylineLength($0) < polylineLength($1) }),
                  best.count >= 4 else { return nil }
            let count = 56
            let even = sampleEven(best, count: count)
            guard even.count == count else { return nil }
            let area = signedArea(even)
            let outwardRight = area >= 0
            var samples: [CGPoint] = []
            var normals: [CGPoint] = []
            for index in even.indices {
                let prev = even[(index + count - 1) % count]
                let next = even[(index + 1) % count]
                var tx = next.x - prev.x
                var ty = next.y - prev.y
                let len = max(0.001, hypot(tx, ty))
                tx /= len
                ty /= len
                let normal = outwardRight
                    ? CGPoint(x: ty, y: -tx)
                    : CGPoint(x: -ty, y: tx)
                samples.append(even[index])
                normals.append(normal)
            }
            var minX = CGFloat.greatestFiniteMagnitude
            var minY = CGFloat.greatestFiniteMagnitude
            var maxX = -CGFloat.greatestFiniteMagnitude
            var maxY = -CGFloat.greatestFiniteMagnitude
            for point in samples {
                minX = min(minX, point.x)
                minY = min(minY, point.y)
                maxX = max(maxX, point.x)
                maxY = max(maxY, point.y)
            }
            let mid = CGPoint(x: (minX + maxX) / 2, y: (minY + maxY) / 2)
            for index in samples.indices {
                samples[index].x -= mid.x
                samples[index].y -= mid.y
            }
            return Loop(samples: samples, normals: normals, perimeter: max(1, polylineLength(even)))
        }

        private static func rectPoint(
            t: CGFloat,
            width: CGFloat,
            height: CGFloat,
            radius: CGFloat,
            perimeter: CGFloat
        ) -> (CGPoint, CGPoint) {
            let straightW = max(0, width - 2 * radius)
            let straightH = max(0, height - 2 * radius)
            let quarter = CGFloat.pi * 0.5 * radius
            var dist = t * perimeter
            let halfW = width * 0.5
            let halfH = height * 0.5
            let insetX = halfW - radius
            let insetY = halfH - radius

            func takeLine(_ length: CGFloat, _ start: CGPoint, _ delta: CGPoint, _ normal: CGPoint) -> (CGPoint, CGPoint)? {
                guard dist <= length + 0.0001 else {
                    dist -= length
                    return nil
                }
                let u = length > 0 ? min(1, dist / length) : 0
                return (CGPoint(x: start.x + delta.x * u, y: start.y + delta.y * u), normal)
            }
            func takeCorner(_ length: CGFloat, _ cornerCenter: CGPoint, _ startAngle: CGFloat) -> (CGPoint, CGPoint)? {
                guard dist <= length + 0.0001 else {
                    dist -= length
                    return nil
                }
                let u = length > 0 ? min(1, dist / length) : 0
                let angle = startAngle - u * .pi * 0.5
                let normal = CGPoint(x: cos(angle), y: sin(angle))
                return (CGPoint(x: cornerCenter.x + normal.x * radius, y: cornerCenter.y + normal.y * radius), normal)
            }

            return takeLine(straightW, CGPoint(x: -insetX, y: halfH), CGPoint(x: straightW, y: 0), CGPoint(x: 0, y: 1))
                ?? takeCorner(quarter, CGPoint(x: insetX, y: insetY), .pi / 2)
                ?? takeLine(straightH, CGPoint(x: halfW, y: insetY), CGPoint(x: 0, y: -straightH), CGPoint(x: 1, y: 0))
                ?? takeCorner(quarter, CGPoint(x: insetX, y: -insetY), 0)
                ?? takeLine(straightW, CGPoint(x: insetX, y: -halfH), CGPoint(x: -straightW, y: 0), CGPoint(x: 0, y: -1))
                ?? takeCorner(quarter, CGPoint(x: -insetX, y: -insetY), -.pi / 2)
                ?? takeLine(straightH, CGPoint(x: -halfW, y: -insetY), CGPoint(x: 0, y: straightH), CGPoint(x: -1, y: 0))
                ?? takeCorner(quarter, CGPoint(x: -insetX, y: insetY), .pi)
                ?? (CGPoint(x: -insetX, y: halfH), CGPoint(x: 0, y: 1))
        }

        private static func flatten(_ path: CGPath) -> [[CGPoint]] {
            var subs: [[CGPoint]] = []
            var current: [CGPoint] = []
            path.applyWithBlock { element in
                let item = element.pointee
                switch item.type {
                case .moveToPoint:
                    if current.count > 1 { subs.append(current) }
                    current = [item.points[0]]
                case .addLineToPoint:
                    current.append(item.points[0])
                case .addQuadCurveToPoint:
                    let from = current.last ?? item.points[0]
                    current.append(contentsOf: quad(from, item.points[0], item.points[1]))
                case .addCurveToPoint:
                    let from = current.last ?? item.points[0]
                    current.append(contentsOf: cubic(from, item.points[0], item.points[1], item.points[2]))
                case .closeSubpath:
                    if let first = current.first, let last = current.last,
                       hypot(first.x - last.x, first.y - last.y) > 0.4 {
                        current.append(first)
                    }
                    if current.count > 1 { subs.append(current) }
                    current = []
                @unknown default:
                    break
                }
            }
            if current.count > 1 { subs.append(current) }
            return subs
        }

        private static func quad(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> [CGPoint] {
            var points: [CGPoint] = []
            let steps = 5
            for step in 1...steps {
                let t = CGFloat(step) / CGFloat(steps)
                let u = 1 - t
                points.append(CGPoint(
                    x: u * u * a.x + 2 * u * t * b.x + t * t * c.x,
                    y: u * u * a.y + 2 * u * t * b.y + t * t * c.y
                ))
            }
            return points
        }

        private static func cubic(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ d: CGPoint) -> [CGPoint] {
            var points: [CGPoint] = []
            let steps = 6
            for step in 1...steps {
                let t = CGFloat(step) / CGFloat(steps)
                let u = 1 - t
                points.append(CGPoint(
                    x: u * u * u * a.x + 3 * u * u * t * b.x + 3 * u * t * t * c.x + t * t * t * d.x,
                    y: u * u * u * a.y + 3 * u * u * t * b.y + 3 * u * t * t * c.y + t * t * t * d.y
                ))
            }
            return points
        }

        private static func sampleEven(_ points: [CGPoint], count: Int) -> [CGPoint] {
            guard points.count >= 2, count >= 2 else { return [] }
            var lengths: [CGFloat] = [0]
            for index in 1..<points.count {
                let a = points[index - 1]
                let b = points[index]
                lengths.append(lengths[index - 1] + hypot(b.x - a.x, b.y - a.y))
            }
            let total = lengths[lengths.count - 1]
            guard total > 1 else { return [] }
            var out: [CGPoint] = []
            out.reserveCapacity(count)
            for step in 0..<count {
                let target = total * CGFloat(step) / CGFloat(count)
                var index = 1
                while index < lengths.count - 1, lengths[index] < target { index += 1 }
                let span = max(0.001, lengths[index] - lengths[index - 1])
                let u = min(1, max(0, (target - lengths[index - 1]) / span))
                let a = points[index - 1]
                let b = points[index]
                out.append(CGPoint(x: a.x + (b.x - a.x) * u, y: a.y + (b.y - a.y) * u))
            }
            return out
        }

        private static func polylineLength(_ points: [CGPoint]) -> CGFloat {
            guard points.count >= 2 else { return 0 }
            var total: CGFloat = 0
            for index in 1..<points.count {
                total += hypot(points[index].x - points[index - 1].x, points[index].y - points[index - 1].y)
            }
            return total
        }

        private static func signedArea(_ points: [CGPoint]) -> CGFloat {
            guard points.count >= 3 else { return 0 }
            var area: CGFloat = 0
            for index in points.indices {
                let next = points[(index + 1) % points.count]
                area += points[index].x * next.y - next.x * points[index].y
            }
            return area * 0.5
        }
    }

    private struct SurfaceArc {
        var center: CGPoint
        var t0: CGFloat
        var length: CGFloat
        var samples: Int
        var amplitude: CGFloat
        var direction: CGFloat
        var step: CGFloat
        var appear: TimeInterval
        var life: TimeInterval
        var hasBranch: Bool
        var branchSample: Int
        var branchLength: CGFloat
    }

    private struct BridgeArc {
        var from: CGPoint
        var to: CGPoint
        var appear: TimeInterval
        var life: TimeInterval
        var redrawsLeft: Int
        var points: [CGPoint]
    }

    private static let lifeKey = "neonCoronaLife"
    private static let regenKey = "neonCorona"
    /// Au-dessus du trait (40) et du flash (41), dans la bande 39…42.
    private static let chainLevel: CGFloat = 41.4

    static let surfaceName = "blomixNeonSurface"
    static let orbitName = "blomixNeonOrbit"
    static let wanderArcName = "blomixNeonWanderArc"
    static let seedName = "blomixNeonSeed"

    /// Teinte du halo. Le sillage d’un Magix reprend celle de ses arcs d’orbite.
    var tintColor: SKColor { haloNode.strokeColor }
    private static let playCap = 24
    private static let homeCap = 8
    private static var playHeld = 0
    private static var homeHeld = 0

    private let side: CGFloat
    private let perimeter: CGFloat
    private let reduced: Bool
    private let fadeStart: TimeInterval
    private let fadeDuration: TimeInterval
    private let haloNode: SKShapeNode
    private let coreNode: SKShapeNode
    private var sharedLoop: Loop?
    private var surface: [SurfaceArc] = []
    private var bridges: [BridgeArc] = []
    private var elapsed: TimeInterval = 0
    private var nextShape: TimeInterval = 0
    private var lastAlphaChange: TimeInterval = -1
    private var haloAlpha: CGFloat = 0.5
    private var coreAlpha: CGFloat = 0.85
    private var activeIDs: Set<Int> = []
    private var fading = false
    private var heldCount = 0
    private var heldHome = false
    private var released = true
    private var carrying = false

    /// Une couronne par couleur. Le trait de la chaîne reste unique.
    static func makeChain(cells: [ChainCell], side: CGFloat, reduced: Bool) -> [BlomixNeonCoronaNode] {
        guard !cells.isEmpty else { return [] }
        var buckets: [String: (SKColor, [ChainCell])] = [:]
        for cell in cells {
            let key = colorKey(cell.color)
            var entry = buckets[key] ?? (cell.color, [])
            entry.1.append(cell)
            buckets[key] = entry
        }
        var budget = reduced ? 10_000 : max(0, playCap - playHeld)
        var nodes: [BlomixNeonCoronaNode] = []
        for (color, group) in buckets.values {
            let tint = BlomixNeonChrome.bloxArcColor(color)
            let node = BlomixNeonCoronaNode(
                side: side,
                color: tint,
                coreColor: tint,
                reduced: reduced,
                fadeStart: reduced ? 0.15 : 0.60,
                level: chainLevel
            )
            node.installChain(group, reduced: reduced, budget: &budget)
            guard !node.surface.isEmpty || !node.bridges.isEmpty else { continue }
            node.hold(node.surface.count, home: false)
            node.start()
            nodes.append(node)
        }
        return nodes
    }

    /// 3 à 5 arcs autour du point d’explosion. L’appelant place le nœud.
    static func makeBomb(side: CGFloat, level: CGFloat) -> BlomixNeonCoronaNode {
        let crawl = Double.random(in: 0.25...0.35)
        let node = BlomixNeonCoronaNode(
            side: side,
            color: BlomixNeonChrome.horizonSK,
            reduced: false,
            fadeStart: crawl,
            level: level
        )
        let wanted = Int.random(in: 3...5)
        let count = min(wanted, max(0, playCap - playHeld))
        for _ in 0..<count {
            node.surface.append(node.makeArc(center: .zero, appear: 0, life: crawl, branch: true))
        }
        node.hold(count, home: false)
        node.start()
        return node
    }

    /// Arcs sur un carré arrondi (case, bombe). L’appelant place le nœud.
    static func makeSquare(
        side: CGFloat,
        color: SKColor,
        count: Int,
        length: ClosedRange<CGFloat>,
        amplitude: ClosedRange<CGFloat>,
        life: TimeInterval,
        reduced: Bool,
        home: Bool = false,
        name: String = surfaceName,
        level: CGFloat = 0,
        core: SKColor? = nil
    ) -> BlomixNeonCoronaNode? {
        let granted = min(max(0, count), room(home: home))
        let drawn = reduced ? min(1, granted == 0 ? 0 : 1) : granted
        guard drawn > 0, room(home: home) > 0 else { return nil }
        let usable = min(drawn, room(home: home))
        guard usable > 0 else { return nil }
        let node = BlomixNeonCoronaNode(
            side: side,
            color: color,
            coreColor: core ?? .white,
            reduced: reduced,
            fadeStart: life,
            level: level,
            fade: 0.15,
            nodeName: name
        )
        for _ in 0..<usable {
            node.surface.append(node.makeArc(
                center: .zero,
                appear: 0,
                life: life,
                branch: !reduced,
                length: length,
                amplitude: amplitude
            ))
        }
        node.hold(usable, home: home)
        node.start()
        return node
    }

    /// Arcs sur un contour déjà échantillonné (bouton, disque, lettre, chiffres).
    static func makeLoop(
        loop: Loop,
        color: SKColor,
        count: Int,
        length: ClosedRange<CGFloat>,
        amplitude: ClosedRange<CGFloat>,
        life: TimeInterval,
        reduced: Bool,
        home: Bool = false,
        name: String = surfaceName,
        level: CGFloat = 0
    ) -> BlomixNeonCoronaNode? {
        let usable = min(max(0, reduced ? 1 : count), room(home: home))
        guard usable > 0 else { return nil }
        let node = BlomixNeonCoronaNode(
            side: 40,
            color: color,
            reduced: reduced,
            fadeStart: life,
            level: level,
            fade: 0.15,
            nodeName: name
        )
        node.sharedLoop = loop
        for _ in 0..<usable {
            node.surface.append(node.makeArc(
                center: .zero,
                appear: 0,
                life: life,
                branch: !reduced,
                length: length,
                amplitude: amplitude
            ))
        }
        node.hold(usable, home: home)
        node.start()
        return node
    }

    /// 1 ou 2 arcs qui restent tant que l’appelant ne retire pas le nœud.
    static func makeFollower(
        loop: Loop,
        color: SKColor,
        count: Int,
        length: ClosedRange<CGFloat> = 0.18...0.30,
        amplitude: ClosedRange<CGFloat> = 1.5...3,
        reduced: Bool,
        name: String
    ) -> BlomixNeonCoronaNode? {
        let usable = min(max(0, reduced ? 1 : count), room(home: false))
        guard usable > 0 else { return nil }
        let node = BlomixNeonCoronaNode(
            side: 40,
            color: color,
            reduced: reduced,
            fadeStart: 0,
            level: 0,
            fade: 0.15,
            nodeName: name
        )
        node.sharedLoop = loop
        for _ in 0..<usable {
            var arc = node.makeArc(
                center: .zero,
                appear: 0,
                life: 10_000,
                branch: !reduced,
                length: length,
                amplitude: amplitude
            )
            arc.life = 10_000
            node.surface.append(arc)
        }
        node.hold(usable, home: false)
        node.startFollowing()
        return node
    }

    /// Fondu 0,15 s puis retrait. Le budget part avec le nœud.
    func extinguish(duration: TimeInterval = 0.15) {
        guard !fading else { return }
        fading = true
        removeAction(forKey: Self.regenKey)
        removeAction(forKey: Self.lifeKey)
        let fade = SKAction.fadeAlpha(to: 0, duration: duration)
        haloNode.run(fade)
        coreNode.run(fade)
        run(.sequence([
            .wait(forDuration: duration),
            .removeFromParent(),
        ]), withKey: Self.lifeKey)
    }

    /// Décroche l’arc de la pièce qui se pose, sans lâcher le budget avant la fin du fondu.
    func carry(to newParent: SKNode, at point: CGPoint, scale: CGPoint) {
        carrying = true
        removeFromParent()
        carrying = false
        position = point
        xScale = scale.x
        yScale = scale.y
        zPosition = 36
        newParent.addChild(self)
        extinguish(duration: 0.15)
    }

    private static func room(home: Bool) -> Int {
        let cap = home ? homeCap : playCap
        let held = home ? homeHeld : playHeld
        return max(0, cap - held)
    }

    private func hold(_ count: Int, home: Bool) {
        guard count > 0, released else { return }
        heldCount = count
        heldHome = home
        released = false
        if home { Self.homeHeld += count } else { Self.playHeld += count }
    }

    private func releaseHold() {
        guard !released else { return }
        released = true
        if heldHome { Self.homeHeld = max(0, Self.homeHeld - heldCount) }
        else { Self.playHeld = max(0, Self.playHeld - heldCount) }
        heldCount = 0
    }

    private init(
        side: CGFloat,
        color: SKColor,
        coreColor: SKColor = .white,
        reduced: Bool,
        fadeStart: TimeInterval,
        level: CGFloat,
        fade: TimeInterval = 0.10,
        nodeName: String = BlomixNeonChrome.dischargeName
    ) {
        let safeSide = max(8, side)
        let radius = min(5.5, safeSide * 0.16)
        let straight = max(0, safeSide - 2 * radius)
        self.side = safeSide
        self.perimeter = 4 * (straight + .pi * 0.5 * radius)
        self.reduced = reduced
        self.fadeStart = fadeStart
        self.fadeDuration = fade
        let haloWidth = reduced ? 4.5 : CGFloat.random(in: 4...5)
        let coreWidth = reduced ? 1.4 : CGFloat.random(in: 1.2...1.6)
        haloNode = Self.stroke(width: haloWidth, color: color, z: 0)
        coreNode = Self.stroke(width: coreWidth, color: coreColor, z: 0.2)
        super.init()
        name = nodeName
        zPosition = level
        addChild(haloNode)
        addChild(coreNode)
    }

    override func removeFromParent() {
        if !carrying { releaseHold() }
        super.removeFromParent()
    }

    deinit {
        if !released {
            if heldHome { Self.homeHeld = max(0, Self.homeHeld - heldCount) }
            else { Self.playHeld = max(0, Self.playHeld - heldCount) }
        }
    }

    required init?(coder: NSCoder) {
        return nil
    }

    private func installChain(_ cells: [ChainCell], reduced: Bool, budget: inout Int) {
        let cap = reduced ? cells.count : min(24, min(cells.count * 2, max(0, budget)))
        let counts = Self.arcCounts(cellCount: cells.count, reduced: reduced, cap: cap)
        let roomEnd = fadeStart
        for (index, cell) in cells.enumerated() {
            let copies = index < counts.count ? counts[index] : 0
            for _ in 0..<copies {
                let appear = reduced ? 0 : cell.boltTime + Double.random(in: 0...0.08)
                guard appear < roomEnd else { continue }
                let wanted = reduced ? 0.15 : Double.random(in: 0.25...0.45)
                let life = min(wanted, max(0.08, roomEnd - appear))
                surface.append(makeArc(
                    center: cell.center,
                    appear: appear,
                    life: life,
                    branch: !reduced
                ))
            }
        }
        if !reduced { budget = max(0, budget - surface.count) }
        guard !reduced else { return }
        var at: [String: ChainCell] = [:]
        for cell in cells {
            at["\(cell.row)-\(cell.col)"] = cell
        }
        for cell in cells {
            for step in [(0, 1), (1, 0)] {
                let key = "\(cell.row + step.0)-\(cell.col + step.1)"
                guard let other = at[key] else { continue }
                guard Double.random(in: 0..<1) < 0.60 else { continue }
                let ends = Self.facingTubePoints(from: cell.center, to: other.center, side: side)
                let appear = max(cell.boltTime, other.boltTime)
                let room = roomEnd - appear
                guard room >= 0.08 else { continue }
                bridges.append(BridgeArc(
                    from: ends.0,
                    to: ends.1,
                    appear: appear,
                    life: min(Double.random(in: 0.10...0.18), room),
                    redrawsLeft: 1,
                    points: []
                ))
            }
        }
    }

    /// 1 par case, puis un second jusqu’au plafond (2 par case, 24 en tout).
    /// Une chaîne courte n’allume pas toutes les secondes. Au-delà de 24 cases,
    /// les arcs sont répartis le long de la chaîne.
    private static func arcCounts(cellCount: Int, reduced: Bool, cap: Int) -> [Int] {
        guard cellCount > 0, cap > 0 else { return Array(repeating: 0, count: cellCount) }
        if reduced { return Array(repeating: 1, count: cellCount) }
        var counts = [Int](repeating: 0, count: cellCount)
        if cellCount > cap {
            for k in 0..<cap {
                counts[k * cellCount / cap] = 1
            }
            return counts
        }
        for index in counts.indices { counts[index] = 1 }
        var total = cellCount
        var order = Array(counts.indices)
        order.shuffle()
        for index in order {
            if total >= cap { break }
            if cellCount < 6 && Double.random(in: 0..<1) >= 0.5 { continue }
            counts[index] = 2
            total += 1
        }
        return counts
    }

    private func makeArc(
        center: CGPoint,
        appear: TimeInterval,
        life: TimeInterval,
        branch: Bool,
        length: ClosedRange<CGFloat> = 0.18...0.35,
        amplitude: ClosedRange<CGFloat> = 2...4
    ) -> SurfaceArc {
        let samples = Int.random(in: 7...10)
        let hasBranch = branch && !reduced && Double.random(in: 0..<1) < 0.25
        return SurfaceArc(
            center: center,
            t0: CGFloat.random(in: 0..<1),
            length: CGFloat.random(in: length),
            samples: samples,
            amplitude: CGFloat.random(in: amplitude),
            direction: Bool.random() ? 1 : -1,
            step: reduced ? 0 : CGFloat.random(in: 0.5...1.5),
            appear: appear,
            life: life,
            hasBranch: hasBranch,
            branchSample: Int.random(in: 1..<max(2, samples - 1)),
            branchLength: CGFloat.random(in: 4...7)
        )
    }

    private func start() {
        elapsed = 0
        rebuild(advance: false, flicker: true)
        activeIDs = liveIDs()
        if !reduced, fadeStart > 0 {
            nextShape = Double.random(in: 0.045...0.090)
            let clock = SKAction.customAction(withDuration: fadeStart) { node, time in
                (node as? BlomixNeonCoronaNode)?.tick(TimeInterval(time))
            }
            run(clock, withKey: Self.regenKey)
        }
        run(.sequence([
            .wait(forDuration: max(0, fadeStart)),
            .run { [weak self] in self?.beginFade() },
            .wait(forDuration: fadeDuration),
            .removeFromParent(),
        ]), withKey: Self.lifeKey)
        // Accueil : le son part avec l’arc. La régénération 45–90 ms ne repasse pas ici.
        if heldHome {
            BlomixProceduralSFX.shared.playNeonFrizzle()
        }
    }

    /// Régénération 45–90 ms, sans fin. L’appelant retire le nœud.
    private func startFollowing() {
        elapsed = 0
        rebuild(advance: false, flicker: true)
        activeIDs = liveIDs()
        guard !reduced else { return }
        scheduleFollow(after: 0)
    }

    private func scheduleFollow(after already: TimeInterval) {
        let wait = Double.random(in: 0.045...0.090)
        run(.sequence([
            .wait(forDuration: wait),
            .run { [weak self] in
                guard let self, !self.fading else { return }
                self.elapsed = already + wait
                self.rebuild(advance: true, flicker: true)
                self.scheduleFollow(after: already + wait)
            },
        ]), withKey: Self.regenKey)
    }

    private func tick(_ time: TimeInterval) {
        guard !fading else { return }
        elapsed = time
        let ids = liveIDs()
        let membership = ids != activeIDs
        activeIDs = ids
        let due = time >= nextShape
        guard membership || due else { return }
        rebuild(advance: due && !reduced, flicker: due)
        if due {
            nextShape = time + Double.random(in: 0.045...0.090)
        }
    }

    private func beginFade() {
        guard !fading else { return }
        fading = true
        removeAction(forKey: Self.regenKey)
        let fade = SKAction.fadeAlpha(to: 0, duration: fadeDuration)
        haloNode.run(fade)
        coreNode.run(fade)
    }

    private func liveIDs() -> Set<Int> {
        var ids: Set<Int> = []
        for (index, arc) in surface.enumerated() where elapsed >= arc.appear && elapsed < arc.appear + arc.life {
            ids.insert(index)
        }
        for (index, bridge) in bridges.enumerated() where elapsed >= bridge.appear && elapsed < bridge.appear + bridge.life {
            ids.insert(1_000 + index)
        }
        return ids
    }

    private func rebuild(advance: Bool, flicker: Bool) {
        let halo = CGMutablePath()
        let core = CGMutablePath()
        let span = sharedLoop?.perimeter ?? perimeter
        let travel = span > 0 ? 1 / span : 0
        for index in surface.indices {
            var arc = surface[index]
            let alive = elapsed >= arc.appear && elapsed < arc.appear + arc.life
            guard alive else {
                surface[index] = arc
                continue
            }
            if advance {
                arc.t0 = Self.wrap(arc.t0 + arc.direction * arc.step * travel)
            }
            let drawn = polyline(for: arc)
            Self.addPolyline(drawn.points, to: halo)
            Self.addPolyline(drawn.points, to: core)
            if arc.hasBranch, let branch = drawn.branch {
                Self.addPolyline(branch, to: core)
            }
            surface[index] = arc
        }
        for index in bridges.indices {
            var bridge = bridges[index]
            let alive = elapsed >= bridge.appear && elapsed < bridge.appear + bridge.life
            guard alive else {
                bridges[index] = bridge
                continue
            }
            if bridge.points.isEmpty {
                bridge.points = Self.zigzag(from: bridge.from, to: bridge.to, maxOffset: 3)
            } else if advance, bridge.redrawsLeft > 0 {
                bridge.points = Self.zigzag(from: bridge.from, to: bridge.to, maxOffset: 3)
                bridge.redrawsLeft -= 1
            }
            Self.addPolyline(bridge.points, to: halo)
            Self.addPolyline(bridge.points, to: core)
            bridges[index] = bridge
        }
        haloNode.path = halo
        coreNode.path = core
        applyAlpha(flicker: flicker)
    }

    /// Point sur le carré arrondi de la case, et normale vers l’extérieur.
    /// `t` parcourt le périmètre (4 côtés, 4 quarts de cercle), dans le sens horaire.
    private func contourPoint(t: CGFloat, center: CGPoint) -> (CGPoint, CGPoint) {
        let radius = min(5.5, side * 0.16)
        let straight = max(0, side - 2 * radius)
        let quarter = CGFloat.pi * 0.5 * radius
        var dist = Self.wrap(t) * perimeter
        let half = side * 0.5
        let inset = half - radius

        func takeLine(_ length: CGFloat, _ start: CGPoint, _ delta: CGPoint, _ normal: CGPoint) -> (CGPoint, CGPoint)? {
            guard dist <= length + 0.0001 else {
                dist -= length
                return nil
            }
            let u = length > 0 ? min(1, dist / length) : 0
            return (CGPoint(x: start.x + delta.x * u, y: start.y + delta.y * u), normal)
        }
        func takeCorner(_ length: CGFloat, _ center: CGPoint, _ startAngle: CGFloat) -> (CGPoint, CGPoint)? {
            guard dist <= length + 0.0001 else {
                dist -= length
                return nil
            }
            let u = length > 0 ? min(1, dist / length) : 0
            let angle = startAngle - u * .pi * 0.5
            let normal = CGPoint(x: cos(angle), y: sin(angle))
            return (CGPoint(x: center.x + normal.x * radius, y: center.y + normal.y * radius), normal)
        }

        let local: (CGPoint, CGPoint) =
            takeLine(straight, CGPoint(x: -inset, y: half), CGPoint(x: straight, y: 0), CGPoint(x: 0, y: 1))
            ?? takeCorner(quarter, CGPoint(x: inset, y: inset), .pi / 2)
            ?? takeLine(straight, CGPoint(x: half, y: inset), CGPoint(x: 0, y: -straight), CGPoint(x: 1, y: 0))
            ?? takeCorner(quarter, CGPoint(x: inset, y: -inset), 0)
            ?? takeLine(straight, CGPoint(x: inset, y: -half), CGPoint(x: -straight, y: 0), CGPoint(x: 0, y: -1))
            ?? takeCorner(quarter, CGPoint(x: -inset, y: -inset), -.pi / 2)
            ?? takeLine(straight, CGPoint(x: -half, y: -inset), CGPoint(x: 0, y: straight), CGPoint(x: -1, y: 0))
            ?? takeCorner(quarter, CGPoint(x: -inset, y: inset), .pi)
            ?? (CGPoint(x: -inset, y: half), CGPoint(x: 0, y: 1))
        return (
            CGPoint(x: center.x + local.0.x, y: center.y + local.0.y),
            local.1
        )
    }

    private func polyline(for arc: SurfaceArc) -> (points: [CGPoint], branch: [CGPoint]?) {
        let count = max(2, arc.samples)
        var primaries: [(point: CGPoint, normal: CGPoint, offset: CGFloat)] = []
        primaries.reserveCapacity(count)
        let inward = 0.4 * arc.amplitude
        func sample(at u: CGFloat) -> (CGPoint, CGPoint) {
            let t = Self.wrap(arc.t0 + arc.direction * arc.length * u)
            if let loop = sharedLoop {
                return loop.point(at: t)
            }
            return contourPoint(t: t, center: arc.center)
        }
        for index in 0..<count {
            let u = CGFloat(index) / CGFloat(count - 1)
            let hit = sample(at: u)
            let offset: CGFloat = (index == 0 || index == count - 1)
                ? 0
                : CGFloat.random(in: -0.4...1) * arc.amplitude
            primaries.append((
                CGPoint(
                    x: hit.0.x + hit.1.x * offset,
                    y: hit.0.y + hit.1.y * offset
                ),
                hit.1,
                offset
            ))
        }
        var points: [CGPoint] = []
        points.reserveCapacity(count * 2)
        for index in 0..<primaries.count {
            points.append(primaries[index].point)
            guard index + 1 < primaries.count else { continue }
            let u = (CGFloat(index) + 0.5) / CGFloat(count - 1)
            let hit = sample(at: u)
            let base = (primaries[index].offset + primaries[index + 1].offset) * 0.5
            let jitter = CGFloat.random(in: -0.8...0.8)
            let offset = min(arc.amplitude, max(-inward, base + jitter))
            points.append(CGPoint(
                x: hit.0.x + hit.1.x * offset,
                y: hit.0.y + hit.1.y * offset
            ))
        }
        guard arc.hasBranch, primaries.count >= 3 else { return (points, nil) }
        let anchorIndex = min(max(1, arc.branchSample), primaries.count - 2)
        let anchor = primaries[anchorIndex]
        let tangent = CGPoint(x: -anchor.normal.y, y: anchor.normal.x)
        let lean = CGFloat.random(in: -0.8...0.8)
        let tip = CGPoint(
            x: anchor.point.x + anchor.normal.x * arc.branchLength + tangent.x * lean,
            y: anchor.point.y + anchor.normal.y * arc.branchLength + tangent.y * lean
        )
        let mid = CGPoint(
            x: (anchor.point.x + tip.x) * 0.5 + tangent.x * CGFloat.random(in: -0.6...0.6),
            y: (anchor.point.y + tip.y) * 0.5 + tangent.y * CGFloat.random(in: -0.6...0.6)
        )
        return (points, [anchor.point, mid, tip])
    }

    /// Les cases se touchent : le milieu des bords extérieurs est le même point.
    /// On accroche au centre du tube, là où le néon est brillant. Il reste
    /// environ 6 pt de gouttière, et le zigzag ne s’en écarte pas de plus de 3 pt.
    private static func facingTubePoints(from a: CGPoint, to b: CGPoint, side: CGFloat) -> (CGPoint, CGPoint) {
        let tubeWidth = min(4.8, max(1.9, side * 0.115))
        let pad = tubeWidth * 0.5 + min(0.7, side * 0.02)
        let half = max(0, (side - pad * 2) * 0.5)
        let dx = b.x - a.x
        let dy = b.y - a.y
        let len = max(0.001, hypot(dx, dy))
        let ux = dx / len
        let uy = dy / len
        return (
            CGPoint(x: a.x + ux * half, y: a.y + uy * half),
            CGPoint(x: b.x - ux * half, y: b.y - uy * half)
        )
    }

    /// Brin entre deux centres. Les bouts restent sur le trajet, le milieu ondule.
    /// Plusieurs brins appellent ceci chacun : ils se rejoignent à chaque blox.
    static func electricStrand(from start: CGPoint, to end: CGPoint) -> [CGPoint] {
        let dx = end.x - start.x
        let dy = end.y - start.y
        let len = max(0.001, hypot(dx, dy))
        let px = -dy / len
        let py = dx / len
        let bends = 2
        var points: [CGPoint] = []
        points.reserveCapacity(bends + 1)
        for step in 1...bends {
            let u = CGFloat(step) / CGFloat(bends + 1)
            let amp = CGFloat.random(in: 1.8...4.2) * (Bool.random() ? 1 : -1)
            let taper = sin(u * .pi)
            points.append(CGPoint(
                x: start.x + dx * u + px * amp * taper,
                y: start.y + dy * u + py * amp * taper
            ))
        }
        points.append(end)
        return points
    }

    /// Deux subdivisions. Le second décalage est plus court pour rester sous `maxOffset`.
    private static func zigzag(from a: CGPoint, to b: CGPoint, maxOffset: CGFloat) -> [CGPoint] {
        func bump(_ p: CGPoint, _ q: CGPoint, _ limit: CGFloat) -> CGPoint {
            let dx = q.x - p.x
            let dy = q.y - p.y
            let len = max(0.001, hypot(dx, dy))
            let off = CGFloat.random(in: -limit...limit)
            return CGPoint(
                x: (p.x + q.x) * 0.5 + (-dy / len) * off,
                y: (p.y + q.y) * 0.5 + (dx / len) * off
            )
        }
        let mid = bump(a, b, maxOffset)
        return [a, bump(a, mid, maxOffset * 0.5), mid, bump(mid, b, maxOffset * 0.5), b]
    }

    private func applyAlpha(flicker: Bool) {
        if reduced {
            haloAlpha = 0.35
            coreAlpha = 0.60
        } else if flicker, lastAlphaChange < 0 || elapsed - lastAlphaChange >= 1.0 / 12.0 {
            haloAlpha = CGFloat.random(in: 0.35...0.60)
            coreAlpha = CGFloat.random(in: 0.70...1)
            lastAlphaChange = elapsed
        }
        haloNode.alpha = haloAlpha
        coreNode.alpha = coreAlpha
    }

    private static func stroke(width: CGFloat, color: SKColor, z: CGFloat) -> SKShapeNode {
        let node = SKShapeNode()
        node.strokeColor = color
        node.fillColor = .clear
        node.lineWidth = width
        node.lineCap = .round
        node.lineJoin = .round
        node.glowWidth = 0
        node.blendMode = .add
        node.isAntialiased = true
        node.zPosition = z
        return node
    }

    private static func addPolyline(_ points: [CGPoint], to path: CGMutablePath) {
        guard let first = points.first else { return }
        path.move(to: first)
        for point in points.dropFirst() {
            path.addLine(to: point)
        }
    }

    private static func wrap(_ t: CGFloat) -> CGFloat {
        var x = t.truncatingRemainder(dividingBy: 1)
        if x < 0 { x += 1 }
        return x
    }

    private static func colorKey(_ color: SKColor) -> String {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        if color.getRed(&r, green: &g, blue: &b, alpha: &a) {
            return String(format: "%.3f-%.3f-%.3f", r, g, b)
        }
        return String(describing: color)
    }
}

// MARK: - Sillage de vol

/// Brin laissé dans l’air. Halo et âme ont la même teinte.
/// L’axe est vertical : le bout est sous le départ, seules les cassures partent sur le côté.
/// Le fondu passe par l’alpha de chaque trait : le mode additif ignore celui du parent.
final class BlomixNeonWakeArc: SKNode {
    static let hostName = "blomixNeonWake"
    static let scoreArcName = "blomixNeonScoreFly"

    private let halo: SKShapeNode
    private let core: SKShapeNode
    private let boltLength: CGFloat

    /// Sillage de vol : long et lisible. Les étincelles de score passent une longueur plus courte.
    init(
        color: SKColor,
        length: ClosedRange<CGFloat> = 32...58,
        haloWidth: CGFloat = 4.0,
        coreWidth: CGFloat = 1.85
    ) {
        let tint = BlomixNeonChrome.bloxArcColor(color)
        let bolt = CGFloat.random(in: length)
        boltLength = bolt
        let path = Self.boltPath(length: bolt)
        halo = SKShapeNode(path: path)
        core = SKShapeNode(path: path)
        super.init()
        func style(_ node: SKShapeNode, width: CGFloat, z: CGFloat) {
            node.strokeColor = tint
            node.fillColor = .clear
            node.lineWidth = width
            node.lineCap = .round
            node.lineJoin = .round
            node.glowWidth = 0
            node.blendMode = .add
            node.isAntialiased = true
            node.zPosition = z
        }
        style(halo, width: haloWidth, z: 0)
        style(core, width: coreWidth, z: 0.2)
        addChild(halo)
        addChild(core)
        zRotation = 0
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) {
        return nil
    }

    /// Nouveau zigzag, même longueur, toujours vertical.
    func reroll() {
        let path = Self.boltPath(length: boltLength)
        halo.path = path
        core.path = path
    }

    func setStrength(_ t: CGFloat) {
        let u = min(1, max(0, t))
        halo.alpha = 0.85 * u
        core.alpha = u
    }

    func extinguish(duration: TimeInterval) {
        let fade = SKAction.fadeAlpha(to: 0, duration: duration)
        halo.run(fade)
        core.run(fade)
    }

    /// Huit cassures. Chaque segment est court. Départ et arrivée partagent le même x.
    private static func boltPath(length: CGFloat) -> CGPath {
        let path = CGMutablePath()
        let bends = 8
        path.move(to: .zero)
        var x: CGFloat = 0
        let limit = length * 0.14
        for step in 1...bends {
            let u = CGFloat(step) / CGFloat(bends + 1)
            let kick = length * CGFloat.random(in: 0.03...0.07) * (Bool.random() ? 1 : -1)
            x = min(limit, max(-limit, x + kick))
            let taper = sin(u * .pi)
            path.addLine(to: CGPoint(x: x * taper, y: -length * u))
        }
        path.addLine(to: CGPoint(x: 0, y: -length))
        return path
    }
}

// MARK: - Arcs qui se promènent (accueil, voile record)

/// Un arc à la fois par élément, jamais plus de `cap` en même temps.
/// Chaque arc rampe 0,6–1,4 s, s’éteint en 0,15 s, le suivant part 0,3–1,2 s plus tard.
final class BlomixNeonSurfaceWanderer: SKNode {
    static let nodeName = "blomixNeonWanderer"

    struct Seat {
        weak var host: SKNode?
        var loop: BlomixNeonCoronaNode.Loop
        var color: SKColor
        var length: ClosedRange<CGFloat>
    }

    private let seats: [Seat]
    private let cap: Int
    private let home: Bool

    init(seats: [Seat], cap: Int, home: Bool) {
        self.seats = seats
        self.cap = cap
        self.home = home
        super.init()
        name = Self.nodeName
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) {
        return nil
    }

    func start() {
        pump()
    }

    override func removeFromParent() {
        let arcName = BlomixNeonCoronaNode.wanderArcName
        for seat in seats {
            seat.host?.childNode(withName: arcName)?.removeFromParent()
        }
        super.removeFromParent()
    }

    private func pump() {
        guard parent != nil else { return }
        let arcName = BlomixNeonCoronaNode.wanderArcName
        let live = seats.reduce(0) { count, seat in
            count + (seat.host?.childNode(withName: arcName) == nil ? 0 : 1)
        }
        if live < cap {
            let free = seats.filter { seat in
                guard let host = seat.host, host.parent != nil else { return false }
                return host.childNode(withName: arcName) == nil
            }
            if let seat = free.randomElement(), let host = seat.host {
                let life = Double.random(in: 0.6...1.4)
                let reduced = BlomixNeonChrome.prefersReducedMotion
                if let arc = BlomixNeonCoronaNode.makeLoop(
                    loop: seat.loop,
                    color: seat.color,
                    count: 1,
                    length: seat.length,
                    amplitude: 1.5...3,
                    life: life,
                    reduced: reduced,
                    home: home,
                    name: arcName,
                    level: 2.6
                ) {
                    host.addChild(arc)
                }
            }
        }
        let gap = Double.random(in: 0.3...1.2)
        run(.sequence([
            .wait(forDuration: gap),
            .run { [weak self] in self?.pump() },
        ]), withKey: "neonWander")
    }
}

// MARK: - Skin Alea, le temps de Néon

/// Propose Alea à l’entrée de Néon et remet l’ancien skin à la sortie.
/// Un choix manuel pendant Néon annule le retour. Le bouton ↺ ne le fait pas.
enum BlomixNeonSkinOffer {
    private static let restoreKey = "BlomixNeonSkinRestoreId"

    /// Au sortir de Néon, si le joueur avait accepté Alea.
    static func restoreIfLeavingNeon() {
        let defaults = UserDefaults.standard
        guard let id = defaults.string(forKey: restoreKey), !id.isEmpty else { return }
        defaults.removeObject(forKey: restoreKey)
        guard id != BlomixSkinCatalog.aleaSkinId else { return }
        guard BlomixSkinCatalog.shared.skin(withId: id) != nil else { return }
        BlomixSkinCatalog.shared.selectedSkinId = id
    }

    /// Le joueur a choisi un autre skin pendant Néon. Ce choix reste.
    static func keepUserSkinChoice() {
        guard BlomixLook.current == .neon else { return }
        UserDefaults.standard.removeObject(forKey: restoreKey)
    }

    /// Fenêtre seulement si Néon est actif et le skin n’est pas déjà Alea.
    @MainActor
    static func presentIfNeeded(from presenter: UIViewController, onAdopt: (() -> Void)? = nil) {
        guard BlomixLook.current == .neon else { return }
        guard presenter.presentedViewController == nil else { return }
        let catalog = BlomixSkinCatalog.shared
        let currentId = catalog.selectedSkinId
        guard currentId != BlomixSkinCatalog.aleaSkinId else { return }
        let name = catalog.skin(withId: currentId)?.displayName ?? currentId
        let host: UIView = presenter.view.window ?? presenter.view
        BlomixInAppDialogView.presentChoices(
            in: host,
            title: BlomixL10n.neonAleaOfferTitle,
            message: BlomixL10n.neonAleaOfferMessage(name),
            actions: [
                BlomixInAppDialogAction(title: BlomixL10n.neonAleaOfferAccept) {
                    adoptAlea(replacing: currentId)
                    onAdopt?()
                }
            ],
            cancelTitle: BlomixL10n.neonAleaOfferKeep,
            onCancel: nil
        )
    }

    /// Retient le skin d’avant et sélectionne Alea, sans retirer de nouvelles couleurs.
    private static func adoptAlea(replacing currentId: String) {
        guard currentId != BlomixSkinCatalog.aleaSkinId else { return }
        UserDefaults.standard.set(currentId, forKey: restoreKey)
        BlomixSkinCatalog.shared.selectedSkinId = BlomixSkinCatalog.aleaSkinId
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
        title.textColor = BlomixNeonChrome.tubeCyan
        // L’écran s’ouvre avant l’activation : le réglage courant peut encore être Classique.
        title.font = BlomixNeonTypography.scaledFont(role: .display, size: 28)
        title.textAlignment = .center
        title.numberOfLines = 0
        title.alpha = BlomixNeonChrome.prefersReducedMotion ? 1 : 0
        let body = UILabel()
        body.text = BlomixL10n.neonUnlockedMessage
        body.textColor = UIColor(white: 0.86, alpha: 1)
        body.font = BlomixNeonTypography.scaledFont(role: .chrome, size: 17, weight: .medium)
        body.textAlignment = .center
        body.numberOfLines = 0
        let activate = BlomixUIButton()
        activate.setTitle(BlomixL10n.neonActivate, for: .normal)
        BlomixUIDestinationButtonStyle.apply(to: activate, fontSize: 18, weight: .semibold)
        activate.titleLabel?.font = BlomixNeonTypography.scaledFont(role: .display, size: 18, weight: .semibold)
        BlomixNeonTypography.applyButtonTitleHalo(to: activate)
        activate.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            let activate = self.onActivate
            self.dismiss(animated: true) {
                activate?()
            }
        }, for: .touchUpInside)
        let later = BlomixUIButton()
        later.setTitle(BlomixL10n.neonNotNow, for: .normal)
        BlomixUIDestinationButtonStyle.apply(to: later, fontSize: 16, weight: .medium)
        later.titleLabel?.font = BlomixNeonTypography.scaledFont(role: .display, size: 16, weight: .medium)
        BlomixNeonTypography.applyButtonTitleHalo(to: later)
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
        BlomixNeonTypography.applyTitleHalo(to: title)
        guard !BlomixNeonChrome.prefersReducedMotion else { return }
        title.superview?.viewWithTag(9101)?.alpha = 0
        title.superview?.viewWithTag(9102)?.alpha = 0
        title.transform = CGAffineTransform(translationX: 0, y: 10)
        UIView.animate(withDuration: 0.45, delay: 0.05, options: [.curveEaseOut]) {
            title.alpha = 1
            title.transform = .identity
            title.superview?.viewWithTag(9101)?.alpha = 1
            title.superview?.viewWithTag(9102)?.alpha = 1
        }
    }
}
