//
//  BlomixTypography.swift
//  Blomix
//
//  Typo figée v6.1 — plus de picker joueur.
//    Classique : Changa One (display / grille) + Nunito (chrome)
//    Encre     : Chelsea Market (display / grille) + Pangolin (chrome)
//    Néon      : Tilt Neon (titres) + Orbitron (chiffres et texte)
//    Nunito
//      Regular   — micro-captions (< 13 pt)
//      Medium    — corps (réglages, HUD, lobby)
//      SemiBold  — chrome hors boutons
//    Pangolin n’a qu’un Regular : les trois graisses du chrome Encre l’utilisent.
//    Néon : Orbitron pour les trois graisses du chrome. Pas de halo sur ce texte.
//    boutons       : même visage que display — puits + capsule 6.7
//

import Foundation
import UIKit

enum BlomixTypeRole: Sendable {
    case display
    case chrome
    case grid

    /// Changa One. Encre : Chelsea Market, enregistrée à la main (`ChelseaMarket-Regular`).
    static let changaPostScriptName = "ChangaOne"
    static let inkPostScriptName = "ChelseaMarket-Regular"
    /// Nunito. Encre : Pangolin Regular, enregistrée à la main.
    static let nunitoRegularPostScriptName = "Nunito-Regular"
    static let nunitoMediumPostScriptName = "Nunito-Medium"
    static let nunitoSemiBoldPostScriptName = "Nunito-SemiBold"
    static let inkChromePostScriptName = "Pangolin-Regular"
    /// Titres Néon. Ancien visage (Google Sans) : le marcheur le reconnaît encore.
    static var neonDisplayPostScriptName: String { BlomixNeonTypography.displayPostScriptName }

    static var usesInkFaces: Bool { BlomixVisualStyle.current == .new }
    static var usesNeonFaces: Bool { BlomixVisualStyle.current == .neon }

    var postScriptName: String {
        switch self {
        case .display:
            if Self.usesNeonFaces { return BlomixNeonTypography.displayPostScriptName }
            return Self.usesInkFaces ? Self.inkPostScriptName : Self.changaPostScriptName
        case .grid:
            if Self.usesNeonFaces { return BlomixNeonTypography.digitPostScriptName }
            return Self.usesInkFaces ? Self.inkPostScriptName : Self.changaPostScriptName
        case .chrome:
            if Self.usesNeonFaces { return BlomixNeonTypography.bodyMediumPostScriptName }
            return Self.usesInkFaces ? Self.inkChromePostScriptName : Self.nunitoMediumPostScriptName
        }
    }
}

@MainActor
final class BlomixTypography {
    static let shared = BlomixTypography()

    private init() {}

    static func fontName(_ role: BlomixTypeRole) -> String {
        role.postScriptName
    }

    var displayFontName: String { BlomixTypeRole.display.postScriptName }
    var chromeFontName: String { BlomixTypeRole.chrome.postScriptName }
    var gridFontName: String { BlomixTypeRole.grid.postScriptName }

    /// Alias historique → chrome Medium (corps).
    var spriteKitFontName: String { chromeFontName }

    /// Classique : Nunito selon taille / graisse. Encre : Pangolin Regular.
    /// Néon : Orbitron, sans halo. Une seule graisse.
    static func chromePostScriptName(size: CGFloat, weight: UIFont.Weight = .regular) -> String {
        if BlomixTypeRole.usesNeonFaces {
            return BlomixNeonTypography.bodyPostScriptName(size: size, weight: weight)
        }
        if BlomixTypeRole.usesInkFaces { return BlomixTypeRole.inkChromePostScriptName }
        if size < 13 { return BlomixTypeRole.nunitoRegularPostScriptName }
        if weight >= .semibold { return BlomixTypeRole.nunitoSemiBoldPostScriptName }
        return BlomixTypeRole.nunitoMediumPostScriptName
    }

    func uiFont(role: BlomixTypeRole, size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        if BlomixTypeRole.usesNeonFaces {
            return BlomixNeonTypography.scaledFont(role: role, size: size, weight: weight)
        }
        let name: String
        switch role {
        case .chrome:
            name = Self.chromePostScriptName(size: size, weight: weight)
        case .display, .grid:
            name = role.postScriptName
        }
        return UIFont(name: name, size: size) ?? .systemFont(ofSize: size, weight: weight)
    }

    func uiFont(size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        uiFont(role: .chrome, size: size, weight: weight)
    }

    static func uiFont(role: BlomixTypeRole, size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        shared.uiFont(role: role, size: size, weight: weight)
    }

    static func uiFont(size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        shared.uiFont(size: size, weight: weight)
    }

    static func displayFont(size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        uiFont(role: .display, size: size, weight: weight)
    }

    static func chromeFont(size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        uiFont(role: .chrome, size: size, weight: weight)
    }

    static func gridFont(size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        uiFont(role: .grid, size: size, weight: weight)
    }
}
