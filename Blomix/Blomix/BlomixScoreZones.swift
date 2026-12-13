//
//  BlomixScoreZones.swift
//  Blomix
//
//  Zones de classement selon le pays de l’App Store (pas le GPS, pas la langue).
//  Un code inconnu ne reçoit pas de copie régionale : le score reste sur le board monde.
//

import UIKit

/// Monde + six zones. Les suffixes d’identifiant Game Center sont permanents.
enum BlomixScoreZone: String, CaseIterable, Sendable {
    case world
    case europe
    case northAmerica
    case southAmerica
    case africa
    case asia
    case oceania

    /// `nil` pour le monde : l’identifiant monde ne prend pas de suffixe.
    var idSuffix: String? {
        switch self {
        case .world: return nil
        case .europe: return "_eu"
        case .northAmerica: return "_na"
        case .southAmerica: return "_sa"
        case .africa: return "_af"
        case .asia: return "_as"
        case .oceania: return "_oc"
        }
    }

    func boardID(worldID: String) -> String {
        guard let idSuffix else { return worldID }
        return worldID + idSuffix
    }

    /// Pays ou région du storefront (alpha-2 ou alpha-3). `nil` si le code est vide ou hors carte.
    static func zone(forStorefrontCode raw: String?) -> BlomixScoreZone? {
        guard let raw else { return nil }
        let code = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !code.isEmpty else { return nil }
        return catalog[code]
    }

    /// Silhouette des côtes, teintée par le bouton. Raster 72×72, nord en haut.
    /// Côtes Natural Earth 110m (domaine public), soudées pour une pastille.
    /// `pointSize` 26 : les anciennes pastilles. Les cartes de l’écran Scores demandent plus grand.
    @MainActor
    func templateIcon(pointSize: CGFloat = 26) -> UIImage {
        let key = IconCacheKey(zone: self, points: pointSize)
        if let cached = Self.iconCache[key] { return cached }
        let image = Self.coastIcon(Self.coastMasks[self] ?? "", pointSize: pointSize)
        Self.iconCache[key] = image
        return image
    }

    private struct IconCacheKey: Hashable {
        let zone: BlomixScoreZone
        let points: CGFloat
    }

    @MainActor private static var iconCache: [IconCacheKey: UIImage] = [:]

    private static let coastMasks: [BlomixScoreZone: String] = [
        .world: "AAAAAAAAAAAAAAAAAAAAAAAAAAAAA/+AAAAAAAAAP//4AAAAAAAB/AB/AAAAAAAHwAAHwAAAAAAeAAAA8AAAAAB4AAAAPAAAAADgAAAADgAAAAHAAAAABwAAAAcAAAAAAcAAAA4B7wAAAOAAABwD/5gHAHAAADgL/5wzgDgAADA//4B/wBgAAGM/3wb//gwAAM///w///4YAAc///4///4cAAY///Z///4MAAwf+7B///4GAAwN/4H//9gGABgY/8H///gDABgA/8H//+gDADAA/8H//+ABgDAAf8D//+ABgDAA/4H//+ABgGAA/wG//+AAwGAAfwHf/+AAwGAAfgH//8AAwGAAfgH//4AAwMAAOgP//wAAYMAAOgP//wAAYMAAPwP/fgAAYMAAHwP/fAAAYMAADgP/bgAAYMAABwP+bgAAYMAAB8P+LAAAYMAAA8P+LwAAYMAAA+H+DwAAYMAAA+B+D8AAYMAAA/B8B+AAYGAAA/h8B2AAwGAAA/g8BnAAwGAAA/A+APAAwGAAA/B+AOAAwDAAAfB+AeABgDAAAfA+A/ABgDAAAfA+A/ABgBgAAeA6A/ADABgAAeA4A/ADAAwAAeA4A/AGAAwAAcAwA3IGAAYAAcAAAHIMAAcAAYAAAAYcAAMAAYAAAAYYAAGAAYAAAAQwAADAAYAAAABgAADgAYAAAADgAABwAYAAAAHAAAA4AAAAAAOAAAAcAAAAAAcAAAAHAAAAABwAAAADgAAAADgAAAAB4AAAAPAAAAAAeAAAA8AAAAAAHwAAHwAAAAAAB/AB/AAAAAAAAP//4AAAAAAAAA/+AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
        .europe: "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/AAAAAAAAAB//+AAAAAAAAH//8AAAAAAAAf//4AAAAAAAB///4AAAAAAAD///4AAAAAAAH///4AAAAAAAP///4AAAAAAAf///4AAAAAAB////4AAAAAAH////4AAAAAB//8P/+AAAAAD//8P/8AAAAAD//8P/gAAAAAD//8P/AAAAAAD///D/AAAAAAB//8D/AAAAPAB//4D/AAAAfgAP/wP/AAAAfgAP/wP/AAAAfgAP/wP/4AAB/wAP/wP/8AAD/4AP////8AAP/4Af/////AAP/+H//////AAP//H//////wAMf////////4AAf////////8AAf/////////wAH//////////AH/////////8AH/////////8AB/////////wAAf////////AAAf//////48AAAf//////wAAAAf//////gAAD////////gAAP//wj////AAAH//wD////AAAH//gD///8AAAH/+AOD//8AAAH/8AGD//gAAAP/8AGD4fgAAAP/8AAPwfgAAAH/4AAPwPgAAAH/gAADgPAAAAAYAAAAgDAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
        .northAmerica: "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/+AAAAAAAAP//+AAAAAAAIP//gAAAAAA4P//4AAAAAAD////4AAAAAAH////4AAAAAAH////4AAAfAAP/////AAD/////////wAP/////////4AP/////////+AP/////////8AH/////////8AH///////A/8AH///////A/8AH+Af////A/+AH4AB////4//AHgAB///////wAAAA///////4AAAAf//////4AAAAf//////8AAAAH///////AAAAH//////8AAAAH/////8AAAAAH/////AAAAAAH/////AAAAAAD////8AAAAAAD////4AAAAAAB////4AAAAAAB////4AAAAAAAf///gAAAAAAAP///AAAAAAAAP///AAAAAAAAH/wDAAAAAAAAD/wDAAAAAAAAD/wDAAAAAAAAA/w/wAAAAAAAAP/w/AAAAAAAAH/wHgAAAAAAAD/wGAAAAAAAAAf+AAAAAAAAAAD+AAAAAAAAAAAeAAAAAAAAAAAPgAAAAAAAAAAPwAAAAAAAAAADwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
        .southAmerica: "AAAAAAAAAAAAAAAAAAAAAAAAAAAHwAAAAAAAAAA//4AAAAAAAAA//4AAAAAAAAD//8AAAAAAAAD//+AAAAAAAAD///AAAAAAAAD///+AAAAAAAD///+AAAAAAAD////gAAAAAAH////gAAAAAAH////4AAAAAAf////4AAAAAAf////8AAAAAAf/////wAAAAAf/////4AAAAAf//////gAAAA///////wAAAA///////+AAAA///////+AAAAP///////AAAAP//////+AAAAH//////+AAAAH//////+AAAAD//////8AAAAD//////4AAAAB//////wAAAAB//////wAAAAA//////wAAAAAP/////wAAAAAD/////gAAAAAD/////gAAAAAB/////gAAAAAB/////gAAAAAB/////AAAAAAB/////AAAAAAB////+AAAAAAB////gAAAAAAB///+AAAAAAAB///8AAAAAAAB///8AAAAAAAB///8AAAAAAAD///8AAAAAAAD///wAAAAAAAD///wAAAAAAAD///gAAAAAAAD///AAAAAAAAD//+AAAAAAAAH//8AAAAAAAAH//wAAAAAAAAP//wAAAAAAAAP//gAAAAAAAAP/+AAAAAAAAAP/wAAAAAAAAAP/wAAAAAAAAAP/gAAAAAAAAAf/AAAAAAAAAAf+AAAAAAAAAAf+AAAAAAAAAAf+AAAAAAAAAA/+AAAAAAAAAA/+AAAAAAAAAA/4AAAAAAAAAA/4AAAAAAAAAA/wDgAAAAAAAA/wPgAAAAAAAAfwAAAAAAAAAAP8AAAAAAAAAAB/AAAAAAAAAAAQAAAAAAAAAAAQAAAAAAA",
        .africa: "AAAAAAAAAAAAAAAAAAAAAAAAAAAP/gAAAAAAAAP//gAAAAAAAAP//gAAAAAAAA///wAAAAAAAB///+HgAAAAAD//////+AAAAD//////+AAAAD///////AAAAP//////+AAAAf//////+AAAA///////+AAAA///////+AAAB////////AAAD////////AAAD////////gAAD////////wAAD////////wAAD////////wAAD////////4AAD////////4AAD////////8AAH/////////AAD/////////gAD/////////wID//////////4A//////////4Af/////////wAf/////////wAP/////////gAD/////////gAB/wf//////gAAwAf//////AAAAAD/////+AAAAAD/////8AAAAAD/////wAAAAAD/////AAAAAAD/////AAAAAAB////+AAAAAAA////+AAAAAAAf///8AAAAAAAf///8AAAAAAAf///8AAAAAAAP///8AAAAAAAP///8AAAAAAAP///+AAAAAAAP///+AAAAAAAP///+AgAAAAAf///+AwAAAAAf///+BwAAAAAf///+DwAAAAAf///8PwAAAAAf///4fwAAAAAf///gfgAAAAAP///AfgAAAAAP///AfAAAAAAH///A/AAAAAAH///AfAAAAAAH///AfAAAAAAD///AeAAAAAAD//8AIAAAAAAD//8AAAAAAAAD//4AAAAAAAAB//4AAAAAAAAA//wAAAAAAAAA//gAAAAAAAAAf/AAAAAAAAAAf+AAAAAAAAAAf4AAAAAAAAAAIAAAAAAAAAAAIAAAAA",
        .asia: "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAcAAAAAAAAAAH/wAAAOAAAACH/8AcAfAAAAP///////AAAAf///////+AAAf///////+AAAf///////48AH////////w/P/////////w4P/////////wwP//////////wP//////////wA//////////gA////////4+AA////////4QAA////////4AAA////////4AAAf///////4AAAP/8f////4AAAH/8P////4AAAH/4H///4YAAAD/4D/D/4YAAAD/gB+D/wYAAAB+AB8D/wYAAAB4AB8AfwcAAAAgAA8AfwOAAAAAAA8AfgPAAAAAAA8AfAPAAAAAAAMAeB/AAAAAAAAB+H/AAAAAAAAA+P/AAAAAAAAAf//gAAAAAAAAf//8AAAAAAAAP/8PwAAAAAAAH/8PwAAAAAAAD/8BwAAAAAAAB/ABwAAAAAAAACAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
        .oceania: "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGAIAAAAAAAAAP4cAAAAAAAAAf4cAAAAAAAAP/4eAAAAAAAAP/4fAAAAAAAA//4fAAAAAAAA////AAAAAAAB////gAAAAAAD////gAAAAAAP////4AAAAAB/////8AAAAAP/////8AAAAAP//////AAAAAP//////AAAAAP//////gAAAAP//////wAAAAP//////wAAAAP//////wAAAAP//////wAAAAH//////wAAAAH//////wAAAAH//////wAAAAH//////wAAAAH/4B///gAAAAH/wA///AAAAAB4AA//+AAAHAAAAAH/+AAABAAAAAB/+AAABwAAAAB/+AAAB/AAAAAf4AAAB8AAAAAD4AAAB4AAAAAD4AAAHwAAAAAD4AAAPwAAAAAB4AAAfAAAAAAA4AAA+AAAAAAAAAAB4AAAAAAAAAAHwAAAAAAAAAAHwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
    ]

    /// 72×72, 1 bit, ligne du haut en premier. Le noir du masque devient la terre.
    private static func coastIcon(_ mask: String, pointSize: CGFloat) -> UIImage {
        let side = 72
        let packed = [UInt8](Data(base64Encoded: mask) ?? Data())
        var rgba = [UInt8](repeating: 0, count: side * side * 4)
        let count = min(side * side, packed.count * 8)
        for i in 0..<count {
            let on = (packed[i / 8] >> (7 - (i % 8))) & 1 == 1
            if on { rgba[i * 4 + 3] = 255 }
        }
        let cg: CGImage? = rgba.withUnsafeMutableBytes { raw in
            guard let ctx = CGContext(
                data: raw.baseAddress,
                width: side,
                height: side,
                bitsPerComponent: 8,
                bytesPerRow: side * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return nil }
            return ctx.makeImage()
        }
        guard let cg else { return UIImage() }
        let points = max(pointSize, 1)
        return UIImage(cgImage: cg, scale: CGFloat(side) / points, orientation: .up)
            .withRenderingMode(.alwaysTemplate)
    }

    /// Préfixe de zone, alpha-2, alpha-3. Un code absent de la carte n’est pas une zone.
    private static let rawCatalog = """
    europe AL ALB
    europe AD AND
    europe AT AUT
    europe BY BLR
    europe BE BEL
    europe BA BIH
    europe BG BGR
    europe HR HRV
    europe CY CYP
    europe CZ CZE
    europe DK DNK
    europe EE EST
    europe FI FIN
    europe FR FRA
    europe DE DEU
    europe GR GRC
    europe HU HUN
    europe IS ISL
    europe IE IRL
    europe IT ITA
    europe XK XKX
    europe LV LVA
    europe LI LIE
    europe LT LTU
    europe LU LUX
    europe MT MLT
    europe MD MDA
    europe MC MCO
    europe ME MNE
    europe NL NLD
    europe MK MKD
    europe NO NOR
    europe PL POL
    europe PT PRT
    europe RO ROU
    europe SM SMR
    europe RS SRB
    europe SK SVK
    europe SI SVN
    europe ES ESP
    europe SE SWE
    europe CH CHE
    europe UA UKR
    europe GB GBR
    europe UK GBR
    europe VA VAT
    europe FO FRO
    europe GI GIB
    europe AX ALA
    europe IM IMN
    europe JE JEY
    europe GG GGY
    europe SJ SJM
    northAmerica CA CAN
    northAmerica US USA
    northAmerica MX MEX
    northAmerica BZ BLZ
    northAmerica CR CRI
    northAmerica SV SLV
    northAmerica GT GTM
    northAmerica HN HND
    northAmerica NI NIC
    northAmerica PA PAN
    northAmerica AG ATG
    northAmerica AI AIA
    northAmerica AW ABW
    northAmerica BS BHS
    northAmerica BB BRB
    northAmerica BM BMU
    northAmerica BQ BES
    northAmerica VG VGB
    northAmerica KY CYM
    northAmerica CU CUB
    northAmerica CW CUW
    northAmerica DM DMA
    northAmerica DO DOM
    northAmerica GD GRD
    northAmerica GP GLP
    northAmerica HT HTI
    northAmerica JM JAM
    northAmerica MQ MTQ
    northAmerica MS MSR
    northAmerica PR PRI
    northAmerica BL BLM
    northAmerica KN KNA
    northAmerica LC LCA
    northAmerica MF MAF
    northAmerica VC VCT
    northAmerica SX SXM
    northAmerica TT TTO
    northAmerica TC TCA
    northAmerica VI VIR
    northAmerica GL GRL
    northAmerica PM SPM
    southAmerica AR ARG
    southAmerica BO BOL
    southAmerica BR BRA
    southAmerica CL CHL
    southAmerica CO COL
    southAmerica EC ECU
    southAmerica FK FLK
    southAmerica GF GUF
    southAmerica GY GUY
    southAmerica PE PER
    southAmerica PY PRY
    southAmerica SR SUR
    southAmerica UY URY
    southAmerica VE VEN
    africa DZ DZA
    africa AO AGO
    africa BJ BEN
    africa BW BWA
    africa BF BFA
    africa BI BDI
    africa CM CMR
    africa CV CPV
    africa CF CAF
    africa TD TCD
    africa KM COM
    africa CG COG
    africa CD COD
    africa CI CIV
    africa DJ DJI
    africa EG EGY
    africa GQ GNQ
    africa ER ERI
    africa SZ SWZ
    africa ET ETH
    africa GA GAB
    africa GM GMB
    africa GH GHA
    africa GN GIN
    africa GW GNB
    africa KE KEN
    africa LS LSO
    africa LR LBR
    africa LY LBY
    africa MG MDG
    africa MW MWI
    africa ML MLI
    africa MR MRT
    africa MU MUS
    africa YT MYT
    africa MA MAR
    africa MZ MOZ
    africa NA NAM
    africa NE NER
    africa NG NGA
    africa RE REU
    africa RW RWA
    africa ST STP
    africa SN SEN
    africa SC SYC
    africa SL SLE
    africa SO SOM
    africa ZA ZAF
    africa SS SSD
    africa SD SDN
    africa TZ TZA
    africa TG TGO
    africa TN TUN
    africa UG UGA
    africa EH ESH
    africa ZM ZMB
    africa ZW ZWE
    africa SH SHN
    asia AF AFG
    asia AM ARM
    asia AZ AZE
    asia BH BHR
    asia BD BGD
    asia BT BTN
    asia BN BRN
    asia KH KHM
    asia CN CHN
    asia GE GEO
    asia HK HKG
    asia IN IND
    asia ID IDN
    asia IR IRN
    asia IQ IRQ
    asia IL ISR
    asia JP JPN
    asia JO JOR
    asia KZ KAZ
    asia KW KWT
    asia KG KGZ
    asia LA LAO
    asia LB LBN
    asia MO MAC
    asia MY MYS
    asia MV MDV
    asia MN MNG
    asia MM MMR
    asia NP NPL
    asia KP PRK
    asia OM OMN
    asia PK PAK
    asia PS PSE
    asia PH PHL
    asia QA QAT
    asia SA SAU
    asia SG SGP
    asia KR KOR
    asia LK LKA
    asia SY SYR
    asia TW TWN
    asia TJ TJK
    asia TH THA
    asia TL TLS
    asia TR TUR
    asia TM TKM
    asia AE ARE
    asia UZ UZB
    asia VN VNM
    asia YE YEM
    asia RU RUS
    asia IO IOT
    oceania AU AUS
    oceania NZ NZL
    oceania AS ASM
    oceania CK COK
    oceania FJ FJI
    oceania PF PYF
    oceania GU GUM
    oceania KI KIR
    oceania MH MHL
    oceania FM FSM
    oceania NR NRU
    oceania NC NCL
    oceania NU NIU
    oceania NF NFK
    oceania MP MNP
    oceania PW PLW
    oceania PG PNG
    oceania PN PCN
    oceania WS WSM
    oceania SB SLB
    oceania TK TKL
    oceania TO TON
    oceania TV TUV
    oceania VU VUT
    oceania WF WLF
    oceania CX CXR
    oceania CC CCK
    """

    private static let catalog: [String: BlomixScoreZone] = {
        var map: [String: BlomixScoreZone] = [:]
        for line in rawCatalog.split(separator: "\n") {
            let parts = line.split(separator: " ")
            guard parts.count == 3, let zone = BlomixScoreZone(rawValue: String(parts[0])) else { continue }
            map[String(parts[1])] = zone
            map[String(parts[2])] = zone
        }
        return map
    }()
}

/// Fusion du total Arcade : on n’écrit jamais une somme plus petite que Game Center.
struct BlomixArcadeTotalMerge: Equatable, Sendable {
    var total: Int
    var count: Int

    static func merging(
        liveTotal: Int,
        liveCount: Int,
        addedScore: Int,
        addedCount: Int,
        averageScore: Int?,
        averageContext: Int?,
        remoteTotal: Int?,
        remoteContext: Int?
    ) -> BlomixArcadeTotalMerge {
        let liveTotal = max(0, liveTotal)
        let liveCount = max(0, liveCount)
        let addedScore = max(0, addedScore)
        let addedCount = max(0, addedCount)
        var base = max(0, liveTotal - addedScore)
        var baseCount = max(0, liveCount - addedCount)
        if base == 0, baseCount == 0,
           let averageScore, let averageContext,
           averageScore >= 0, averageContext > 0 {
            let reconstructed = saturatingProduct(averageScore, averageContext)
            if reconstructed > 0 {
                base = reconstructed
                baseCount = averageContext
            }
        }
        if let remoteTotal, remoteTotal > base {
            base = remoteTotal
        }
        if let remoteContext, remoteContext > baseCount {
            baseCount = remoteContext
        }
        return BlomixArcadeTotalMerge(
            total: base + addedScore,
            count: baseCount + addedCount
        )
    }

    private static func saturatingProduct(_ lhs: Int, _ rhs: Int) -> Int {
        let product = Int64(lhs) * Int64(rhs)
        if product > Int64(Int.max) { return Int.max }
        if product < 0 { return 0 }
        return Int(product)
    }
}
