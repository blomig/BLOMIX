//
//  BlomixVisualStyle.swift
//  Blomix
//
//  Style de rendu Classique / Encre / Néon Arcade. Orthogonal au thème chrome
//  (`BlomixAppearance`) et aux skins de couleurs. Sans clé, le repli reste Classique (`.old`).
//  Une installation neuve est semée en Encre une fois (`BlomixLook.seedDefaultIfNeeded`).
//
//  `.new` est la piste Encre (Lomig, 15/11/2026). `.neon` est Néon Arcade (local 10.0) :
//  sombre, débloqué à 1 000 000 points. Encre et Classique ne lisent pas ce cas.
//  `GameScene` fige `current` au début de partie (`visualStyleForRun`).
//  Voir docs/DA_ENCRE_WASHI.md et docs/DA_NEON_ARCADE.md.
//

import Foundation

// MARK: - Style

enum BlomixVisualStyle: String {
    case old
    case new
    case neon

    private static let defaultsKey = "BlomixVisualStyle"

    /// Style courant. Défaut `.old` si la clé est absente ou illisible.
    /// Le semis d’une installation neuve écrit la clé avant cette lecture.
    static var current: BlomixVisualStyle {
        get {
            if let raw = UserDefaults.standard.string(forKey: defaultsKey),
               let style = BlomixVisualStyle(rawValue: raw) {
                return style
            }
            return .old
        }
        set {
            // Néon reste fermé tant que le total n’a pas atteint le seuil.
            if newValue == .neon, !BlomixNeonUnlock.isUnlocked() { return }
            let old = current
            let changed = newValue != old
            if changed {
                UserDefaults.standard.set(newValue.rawValue, forKey: defaultsKey)
            }
            // Encre ne se joue qu’en clair. Néon ne se joue qu’en sombre.
            if newValue == .new, BlomixAppearance.mode != .light {
                BlomixAppearance.mode = .light
            }
            if newValue == .neon, BlomixAppearance.mode != .dark {
                BlomixAppearance.mode = .dark
            }
            if changed {
                NotificationCenter.default.post(name: .blomixVisualStyleDidChange, object: newValue)
            }
        }
    }

    static var isNew: Bool { current == .new }

    /// Partie Encre en cours. Le chrome reste clair jusqu’au retour accueil,
    /// même si le joueur a déjà choisi Sombre pour la partie suivante.
    nonisolated(unsafe) static var activeRunIsInk = false

    /// Partie Néon en cours. Le papier reste sombre jusqu’au retour accueil.
    nonisolated(unsafe) static var activeRunIsNeon = false
}

/// Apparences proposées au joueur. Sombre et Clair sont le Classique.
/// Encre est le Classique clair + `.new`. Néon Arcade est `.neon` + sombre,
/// et reste verrouillé sous 1 000 000 points.
enum BlomixLook {
    case classicDark
    case classicLight
    case ink
    case neon

    /// Préférence enregistrée. Une partie en cours ne change pas ce choix.
    static var current: BlomixLook {
        if BlomixVisualStyle.current == .neon { return .neon }
        if BlomixVisualStyle.isNew { return .ink }
        return BlomixAppearance.mode == .dark ? .classicDark : .classicLight
    }

    /// Posé après le premier passage. Une installation déjà là ne change pas de mode.
    static let seededDefaultsKey = "BlomixLookDefaultSeeded"

    /// Vrai seulement si ce conteneur n’a aucune trace d’un lancement antérieur
    /// et aucun choix d’apparence. Le repli sans clé reste le Classique sombre.
    static func shouldSeedInk(defaults: UserDefaults = .standard) -> Bool {
        if defaults.bool(forKey: seededDefaultsKey) { return false }
        if defaults.object(forKey: "BlomixVisualStyle") != nil { return false }
        if defaults.object(forKey: "BlomixAppearanceMode") != nil { return false }
        if defaults.bool(forKey: "blomix_telemetry_did_note_first_launch") { return false }
        if defaults.object(forKey: "BlomixScoreVersion") != nil { return false }
        if !BlomixInstallCensus.isNewInstall(defaults: defaults) { return false }
        return true
    }

    /// Une fois, au tout début du lancement (`AppDelegate`), avant ScoreManager
    /// et la télémétrie. N’écrit le choix que pour une installation neuve.
    /// Les autres gardent Sombre, Clair ou Encre. L’appel suivant ne refait rien.
    static func seedDefaultIfNeeded() {
        let defaults = UserDefaults.standard
        if shouldSeedInk(defaults: defaults) {
            apply(.ink)
        }
        if !defaults.bool(forKey: seededDefaultsKey) {
            defaults.set(true, forKey: seededDefaultsKey)
        }
        // Total de points : une fois, depuis la somme Arcade déjà stockée.
        BlomixNeonUnlock.seedIfNeeded(defaults: defaults)
        #if DEBUG
        BlomixNeonUnlock.applyLaunchArguments()
        #endif
    }

    /// Un ancien « Encre + Sombre » devient l’Encre clair.
    /// Un Néon sans cadenas, ou un Néon enregistré en clair, revient au sombre Classique
    /// ou au papier sombre.
    static func reconcile() {
        if BlomixVisualStyle.current == .neon {
            if !BlomixNeonUnlock.isUnlocked() {
                BlomixVisualStyle.current = .old
                BlomixAppearance.mode = .dark
                BlomixNeonSkinOffer.restoreIfLeavingNeon()
                return
            }
            if BlomixAppearance.mode != .dark {
                BlomixAppearance.mode = .dark
            }
            return
        }
        guard BlomixVisualStyle.isNew, BlomixAppearance.mode != .light else { return }
        BlomixAppearance.mode = .light
    }

    static func apply(_ look: BlomixLook) {
        let leavingNeon = current == .neon && look != .neon
        switch look {
        case .classicDark:
            // Classique d’abord, pour ne pas peindre l’Encre avec le papier sombre.
            BlomixVisualStyle.current = .old
            BlomixAppearance.mode = .dark
        case .classicLight:
            BlomixVisualStyle.current = .old
            BlomixAppearance.mode = .light
        case .ink:
            BlomixAppearance.mode = .light
            BlomixVisualStyle.current = .new
        case .neon:
            guard BlomixNeonUnlock.isUnlocked() else { return }
            BlomixVisualStyle.current = .neon
            BlomixAppearance.mode = .dark
        }
        if leavingNeon {
            BlomixNeonSkinOffer.restoreIfLeavingNeon()
        }
    }
}

// MARK: - Notification

extension Notification.Name {
    /// Postée après un vrai changement de `BlomixVisualStyle.current`.
    /// `object` est le nouveau `BlomixVisualStyle`. Étape 0 : aucun abonné.
    static let blomixVisualStyleDidChange = Notification.Name("blomixVisualStyleDidChange")
}
