import CoreText
import UIKit
import XCTest
@testable import BLOMIX

/// Polices Néon Arcade. N’écrit pas via le setter : il peut refuser `.neon` et forcer le thème.
@MainActor
final class NeonFontTests: XCTestCase {

    private let styleKey = "BlomixVisualStyle"

    override func setUp() {
        super.setUp()
        BlomixNeonTypography.registerIfNeeded()
    }

    func testFacesStayOnTheirStyle() {
        let previous = UserDefaults.standard.string(forKey: styleKey)
        defer { restore(previous) }

        UserDefaults.standard.set("old", forKey: styleKey)
        XCTAssertEqual(BlomixTypeRole.display.postScriptName, BlomixTypeRole.changaPostScriptName)
        XCTAssertEqual(BlomixTypeRole.grid.postScriptName, BlomixTypeRole.changaPostScriptName)
        XCTAssertEqual(
            BlomixTypography.chromePostScriptName(size: 17, weight: .medium),
            BlomixTypeRole.nunitoMediumPostScriptName
        )

        UserDefaults.standard.set("new", forKey: styleKey)
        XCTAssertEqual(BlomixTypeRole.display.postScriptName, BlomixTypeRole.inkPostScriptName)
        XCTAssertEqual(BlomixTypeRole.grid.postScriptName, BlomixTypeRole.inkPostScriptName)
        XCTAssertEqual(
            BlomixTypography.chromePostScriptName(size: 17, weight: .medium),
            BlomixTypeRole.inkChromePostScriptName
        )

        UserDefaults.standard.set("neon", forKey: styleKey)
        XCTAssertEqual(BlomixTypeRole.display.postScriptName, BlomixNeonTypography.displayPostScriptName)
        XCTAssertEqual(BlomixTypeRole.grid.postScriptName, BlomixNeonTypography.digitPostScriptName)
        XCTAssertEqual(
            BlomixTypography.chromePostScriptName(size: 12, weight: .regular),
            BlomixNeonTypography.digitPostScriptName
        )
        XCTAssertEqual(
            BlomixTypography.chromePostScriptName(size: 17, weight: .medium),
            BlomixNeonTypography.digitPostScriptName
        )
        XCTAssertEqual(
            BlomixTypography.chromePostScriptName(size: 17, weight: .semibold),
            BlomixNeonTypography.digitPostScriptName
        )
    }

    func testNeonFacesCoverAccents() {
        let sample = "Éèüößñçã"
        for name in [
            BlomixNeonTypography.displayPostScriptName,
            BlomixNeonTypography.digitPostScriptName,
        ] {
            let font = UIFont(name: name, size: 32)
            XCTAssertNotNil(font, name)
            guard let font else { continue }
            XCTAssertTrue(glyphsPresent(in: font, sample), "\(name) manque un accent de \(sample)")
        }
    }

    func testOrbitronSlotIsWiderThanTheOne() {
        let face = BlomixNeonTypography.font(role: .grid, size: 48)
        let one = ("1" as NSString).size(withAttributes: [.font: face]).width
        XCTAssertGreaterThan(BlomixNeonTypography.digitAdvance(pointSize: 48), one)
    }

    func testLongLinesFitANarrowPhone() {
        let lines: [(String, String, CGFloat)] = [
            ("PUNTUACIÓN 999999", BlomixNeonTypography.digitPostScriptName, 36),
            ("PARTIE TERMINÉE", BlomixNeonTypography.displayPostScriptName, 32),
            ("Neon-Arcade freigeschaltet!", BlomixNeonTypography.displayPostScriptName, 28),
        ]
        for (text, name, base) in lines {
            let size = BlomixNeonTypography.fittedPointSize(
                text: text,
                postScriptName: name,
                base: base,
                maxWidth: 288,
                floor: 16
            )
            let font = UIFont(name: name, size: size) ?? .systemFont(ofSize: size)
            let width = (text as NSString).size(withAttributes: [.font: font]).width
            XCTAssertLessThanOrEqual(width, 288, text)
        }
    }

    func testSwiftUIFontUsesTheCustomFace() {
        _ = BlomixNeonTypography.swiftUIFont(role: .display, size: 28, relativeTo: .largeTitle)
        _ = BlomixNeonTypography.swiftUIFont(role: .grid, size: 22)
        _ = BlomixNeonTypography.swiftUIFont(role: .chrome, size: 17)
        XCTAssertNotNil(UIFont(name: BlomixNeonTypography.displayPostScriptName, size: 28))
    }

    private func restore(_ previous: String?) {
        if let previous {
            UserDefaults.standard.set(previous, forKey: styleKey)
        } else {
            UserDefaults.standard.removeObject(forKey: styleKey)
        }
    }

    private func glyphsPresent(in font: UIFont, _ text: String) -> Bool {
        let chars = Array(text.utf16)
        var glyphs = [CGGlyph](repeating: 0, count: chars.count)
        let found = CTFontGetGlyphsForCharacters(font as CTFont, chars, &glyphs, chars.count)
        return found && glyphs.allSatisfy { $0 != 0 }
    }
}
