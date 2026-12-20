//
//  BlomixNeonTypography.swift
//  Blomix
//
//  Polices de Néon Arcade seulement. Classique et Encre ne lisent pas ces noms :
//  `BlomixTypography` les demande quand `BlomixVisualStyle.current == .neon`.
//
//  Tilt Neon  — titres et gros messages (tube + halo)
//  Orbitron   — chiffres et texte courant. Pas de chasse fixe dans le fichier :
//               le score aligne chaque chiffre sur la largeur du « 0 ».
//               Le texte courant n’a pas de halo.
//
//  Les deux sont des variables OFL, enregistrées à la main et listées dans UIAppFonts.
//

import CoreText
import Foundation
import os
import SwiftUI
import UIKit

enum BlomixNeonTypography {
    static let displayPostScriptName = "TiltNeon-Regular"
    static let digitPostScriptName = "Orbitron-Regular"
    /// Texte courant. Même visage que les chiffres : Orbitron n’a qu’un Regular.
    static let bodyRegularPostScriptName = digitPostScriptName
    static let bodyMediumPostScriptName = digitPostScriptName
    static let bodySemiBoldPostScriptName = digitPostScriptName

    /// Visages qu’un marcheur peut déjà avoir posés, y compris l’ancien Google Sans.
    static let legacyDisplayPostScriptName = "GoogleSans-Regular"

    static let digitFaceNames: Set<String> = [digitPostScriptName]
    static let displayFaceNames: Set<String> = [
        displayPostScriptName,
        legacyDisplayPostScriptName,
    ]
    static let bodyFaceNames: Set<String> = [
        bodyRegularPostScriptName,
        bodyMediumPostScriptName,
        bodySemiBoldPostScriptName,
    ]

    private static let fileStems = ["TiltNeon-Variable", "Orbitron-Variable"]
    private static let didRegister = OSAllocatedUnfairLock(initialState: false)

    /// UIAppFonts charge le fichier. L’enregistrement manuel reprend le même
    /// filet que Changa One : un PostScript sans suffixe de style peut rester invisible.
    static func registerIfNeeded() {
        didRegister.withLock { registered in
            guard !registered else { return }
            registered = true
            let bundles = [Bundle.main, Bundle(for: GameViewController.self)]
            for stem in fileStems {
                guard let url = bundles.lazy.compactMap({ $0.url(forResource: stem, withExtension: "ttf") }).first else {
                    continue
                }
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }
    }

    /// Une seule graisse. Taille et poids restent pour l’appelant, comme Pangolin.
    static func bodyPostScriptName(size: CGFloat, weight: UIFont.Weight) -> String {
        _ = size
        _ = weight
        return digitPostScriptName
    }

    static func postScriptName(role: BlomixTypeRole, size: CGFloat = 17, weight: UIFont.Weight = .regular) -> String {
        switch role {
        case .display:
            return displayPostScriptName
        case .grid:
            return digitPostScriptName
        case .chrome:
            return bodyPostScriptName(size: size, weight: weight)
        }
    }

    /// Taille de dessin, sans Dynamic Type. SpriteKit (grille, gros score) reste à la taille prévue.
    static func font(role: BlomixTypeRole, size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        registerIfNeeded()
        let name = postScriptName(role: role, size: size, weight: weight)
        if let face = UIFont(name: name, size: size) {
            if role == .grid {
                return tabularDigitsIfPossible(face)
            }
            return face
        }
        switch role {
        case .display:
            return .systemFont(ofSize: size, weight: .bold)
        case .grid:
            return .monospacedDigitSystemFont(ofSize: size, weight: .medium)
        case .chrome:
            return .systemFont(ofSize: size, weight: weight)
        }
    }

    /// UIKit. Le plafond 1,35 évite qu’un réglage d’accessibilité fasse sortir l’allemand des rangées fixes.
    static func scaledFont(role: BlomixTypeRole, size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        let base = font(role: role, size: size, weight: weight)
        let metrics = UIFontMetrics(forTextStyle: textStyle(role: role, size: size))
        return metrics.scaledFont(for: base, maximumPointSize: size * 1.35)
    }

    static func textStyle(role: BlomixTypeRole, size: CGFloat) -> UIFont.TextStyle {
        switch role {
        case .display:
            return size >= 28 ? .largeTitle : .title1
        case .grid:
            return size >= 28 ? .title2 : .title3
        case .chrome:
            return size < 13 ? .caption1 : .body
        }
    }

    static func swiftUITextStyle(role: BlomixTypeRole, size: CGFloat) -> Font.TextStyle {
        switch textStyle(role: role, size: size) {
        case .largeTitle: return .largeTitle
        case .title1: return .title
        case .title2: return .title2
        case .title3: return .title3
        case .caption1: return .caption
        default: return .body
        }
    }

    /// `Font.custom(_:size:relativeTo:)`. Repli système si le fichier n’est pas chargé :
    /// un nom absent ne doit pas passer à `Font.custom`.
    static func swiftUIFont(role: BlomixTypeRole, size: CGFloat, relativeTo style: Font.TextStyle? = nil) -> Font {
        registerIfNeeded()
        let resolved = style ?? swiftUITextStyle(role: role, size: size)
        let name = postScriptName(role: role, size: size)
        guard UIFont(name: name, size: size) != nil else {
            switch role {
            case .display:
                return .system(size: size, weight: .bold)
            case .grid:
                return .system(size: size, weight: .medium).monospacedDigit()
            case .chrome:
                return .system(size: size)
            }
        }
        let custom = Font.custom(name, size: size, relativeTo: resolved)
        if role == .grid { return custom.monospacedDigit() }
        return custom
    }

    /// Largeur du « 0 ». Orbitron n’a pas de chiffres tabulaires : le score pose chaque
    /// chiffre dans cette case pour que le « 1 » ne fasse pas bouger la ligne.
    static func digitAdvance(pointSize: CGFloat) -> CGFloat {
        let face = font(role: .grid, size: pointSize)
        let width = ("0" as NSString).size(withAttributes: [.font: face]).width
        return max(width, pointSize * 0.55)
    }

    /// Réduit la taille jusqu’à tenir dans `maxWidth`. Sert aux titres et aux lignes de score.
    static func fittedPointSize(
        text: String,
        postScriptName: String,
        base: CGFloat,
        maxWidth: CGFloat,
        floor: CGFloat
    ) -> CGFloat {
        guard maxWidth > 8, !text.isEmpty else { return base }
        var size = base
        let limit = min(base, max(floor, 8))
        while size > limit {
            let face = UIFont(name: postScriptName, size: size) ?? .systemFont(ofSize: size, weight: .semibold)
            let width = (text as NSString).size(withAttributes: [.font: face]).width
            if width <= maxWidth { return size }
            size -= 0.5
        }
        return limit
    }

    /// Deux ou trois couches. Réduire les animations : une seule ombre serrée.
    /// `compact` : cartes du guide, qui coupent ce qui dépasse.
    @MainActor
    static func applyTitleHalo(
        to label: UILabel,
        tube: UIColor = BlomixNeonChrome.tubeCyan,
        glow: UIColor = BlomixNeonChrome.tubeMagenta,
        compact: Bool = false
    ) {
        let reduced = BlomixNeonChrome.prefersReducedMotion
        label.layer.masksToBounds = false
        label.clipsToBounds = false
        label.layer.shadowColor = glow.cgColor
        label.layer.shadowOffset = .zero
        label.layer.shadowOpacity = reduced ? 0.55 : 0.9
        label.layer.shadowRadius = compact ? (reduced ? 1.5 : 3) : (reduced ? 3 : 8)

        let host = label.superview
        host?.viewWithTag(9101)?.removeFromSuperview()
        host?.viewWithTag(9102)?.removeFromSuperview()
        guard !reduced, let host else { return }

        func ghost(tag: Int, color: UIColor, alpha: CGFloat) {
            let copy = UILabel()
            copy.tag = tag
            copy.text = label.text
            copy.font = label.font
            copy.textColor = color.withAlphaComponent(alpha)
            copy.textAlignment = label.textAlignment
            copy.numberOfLines = label.numberOfLines
            copy.lineBreakMode = label.lineBreakMode
            copy.adjustsFontSizeToFitWidth = label.adjustsFontSizeToFitWidth
            copy.minimumScaleFactor = label.minimumScaleFactor
            copy.isUserInteractionEnabled = false
            copy.isAccessibilityElement = false
            copy.translatesAutoresizingMaskIntoConstraints = false
            host.insertSubview(copy, belowSubview: label)
            NSLayoutConstraint.activate([
                copy.leadingAnchor.constraint(equalTo: label.leadingAnchor),
                copy.trailingAnchor.constraint(equalTo: label.trailingAnchor),
                copy.topAnchor.constraint(equalTo: label.topAnchor),
                copy.bottomAnchor.constraint(equalTo: label.bottomAnchor),
            ])
        }
        ghost(tag: 9101, color: glow, alpha: compact ? 0.40 : 0.55)
        if !compact {
            ghost(tag: 9102, color: tube, alpha: 0.72)
        }
    }

    /// Une ombre sur le titre du bouton. Pas sur `button.layer` : le puits est déjà le chrome,
    /// et `apply` remet cette ombre à zéro.
    @MainActor
    static func applyButtonTitleHalo(to button: UIButton) {
        guard let title = button.titleLabel else { return }
        let reduced = BlomixNeonChrome.prefersReducedMotion
        title.layer.masksToBounds = false
        title.layer.shadowColor = BlomixNeonChrome.tubeMagenta.cgColor
        title.layer.shadowOffset = .zero
        title.layer.shadowOpacity = reduced ? 0.45 : 0.8
        title.layer.shadowRadius = reduced ? 2 : 5
        title.adjustsFontSizeToFitWidth = true
        title.minimumScaleFactor = min(title.minimumScaleFactor == 0 ? 0.7 : title.minimumScaleFactor, 0.7)
    }

    static func clearButtonTitleHalo(on button: UIButton) {
        button.titleLabel?.layer.shadowOpacity = 0
        button.titleLabel?.layer.shadowRadius = 0
    }

    /// Orbitron ignore `tnum`. On demande quand même la chasse fixe : si le visage change, on garde Orbitron.
    private static func tabularDigitsIfPossible(_ font: UIFont) -> UIFont {
        let settings: [[UIFontDescriptor.FeatureKey: Int]] = [[
            .type: Int(kNumberSpacingType),
            .selector: Int(kMonospacedNumbersSelector),
        ]]
        let descriptor = font.fontDescriptor.addingAttributes([.featureSettings: settings])
        let tabular = UIFont(descriptor: descriptor, size: font.pointSize)
        if tabular.fontName == font.fontName || tabular.familyName == font.familyName {
            return tabular
        }
        return font
    }
}
