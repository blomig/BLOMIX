//
//  BlomixVisualStyle.swift
//  Blomix
//
//  Style de rendu Classique / Encre (9.0). Orthogonal au thème chrome (`BlomixAppearance`)
//  et aux skins de couleurs. Sans clé, le repli reste Classique (`.old`).
//  Une installation neuve est semée en Encre une fois (`BlomixLook.seedDefaultIfNeeded`).
//
//  `.new` est la piste Encre (Lomig, 15/11/2026) : elle remplace la gelée comme mode New.
//  Pas de troisième cas. E0 ne change que le libellé. Le rendu de `.new` reste la gelée
//  jusqu’aux étapes E1+ de docs/DA_ENCRE_WASHI.md.
//  `GameScene` fige `current` au début de partie (`visualStyleForRun`).
//  Voir docs/PLAN_9.0.md, décisions V3, V5 et E0.
//

import Foundation

// MARK: - Style

enum BlomixVisualStyle: String {
    case old
    case new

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
            let old = current
            let changed = newValue != old
            if changed {
                UserDefaults.standard.set(newValue.rawValue, forKey: defaultsKey)
            }
            // Encre ne se joue qu’en clair. Le sombre enregistré à côté est effacé.
            if newValue == .new, BlomixAppearance.mode != .light {
                BlomixAppearance.mode = .light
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
}

/// Les trois apparences proposées au joueur. Pas un troisième style de rendu :
/// Sombre et Clair sont le Classique, Encre est le Classique clair + le style `.new`.
enum BlomixLook {
    case classicDark
    case classicLight
    case ink

    /// Préférence enregistrée. Une partie Encre en cours ne change pas ce choix.
    static var current: BlomixLook {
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
    }

    /// Un ancien « Encre + Sombre » devient l’Encre clair.
    static func reconcile() {
        guard BlomixVisualStyle.isNew, BlomixAppearance.mode != .light else { return }
        BlomixAppearance.mode = .light
    }

    static func apply(_ look: BlomixLook) {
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
        }
    }
}

// MARK: - Notification

extension Notification.Name {
    /// Postée après un vrai changement de `BlomixVisualStyle.current`.
    /// `object` est le nouveau `BlomixVisualStyle`. Étape 0 : aucun abonné.
    static let blomixVisualStyleDidChange = Notification.Name("blomixVisualStyleDidChange")
}
