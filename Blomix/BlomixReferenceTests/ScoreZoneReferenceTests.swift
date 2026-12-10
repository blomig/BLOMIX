import XCTest
@testable import BLOMIX

final class ScoreZoneReferenceTests: XCTestCase {

    func testStorefrontCountriesLandInTheAgreedZone() {
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "CHN"), .asia)
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "cn"), .asia)
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "SAU"), .asia)
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "ARE"), .asia)
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "EGY"), .africa)
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "MAR"), .africa)
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "MEX"), .northAmerica)
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "US"), .northAmerica)
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "BRA"), .southAmerica)
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "FRA"), .europe)
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "CYP"), .europe)
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "TUR"), .asia)
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "RUS"), .asia)
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "ISR"), .asia)
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "AUS"), .oceania)
        XCTAssertEqual(BlomixScoreZone.zone(forStorefrontCode: "  gbr "), .europe)
    }

    func testUnknownStorefrontStaysUnzoned() {
        XCTAssertNil(BlomixScoreZone.zone(forStorefrontCode: nil))
        XCTAssertNil(BlomixScoreZone.zone(forStorefrontCode: ""))
        XCTAssertNil(BlomixScoreZone.zone(forStorefrontCode: "ZZZ"))
        XCTAssertNil(BlomixScoreZone.zone(forStorefrontCode: "AQ"))
    }

    func testRegionalBoardIDsStayStable() {
        XCTAssertEqual(BlomixScoreZone.europe.boardID(worldID: "FiveMode"), "FiveMode_eu")
        XCTAssertEqual(BlomixScoreZone.world.boardID(worldID: "ZenMode"), "ZenMode")
        XCTAssertEqual(BlomixScoreZone.asia.boardID(worldID: ScoreManager.arcadeTotalLeaderboardID), "BlomixArcadeTotal_v1_as")
        XCTAssertEqual(
            ScoreManager.submissionIDs(worldID: ScoreManager.mainLeaderboardID, zone: .asia),
            ["BlomixMainScore_v3", "BlomixMainScore_v3_as"]
        )
        XCTAssertEqual(
            ScoreManager.submissionIDs(worldID: "elotype", zone: .europe),
            ["elotype"]
        )
        XCTAssertEqual(
            ScoreManager.submissionIDs(worldID: ScoreManager.averageLeaderboardID, zone: .europe),
            [ScoreManager.averageLeaderboardID]
        )
    }

    func testTotalMergeAdoptsTheHigherRemoteBeforeInFlightGames() {
        let adopted = BlomixArcadeTotalMerge.merging(
            liveTotal: 1_200,
            liveCount: 2,
            addedScore: 200,
            addedCount: 1,
            averageScore: nil,
            averageContext: nil,
            remoteTotal: 5_000,
            remoteContext: 8
        )
        XCTAssertEqual(adopted.total, 5_200)
        XCTAssertEqual(adopted.count, 9)
    }

    func testPeriodBoardsStaySeparateFromAllTime() {
        XCTAssertEqual(
            BlomixRecordBoards.browseBoardID(worldID: ScoreManager.mainLeaderboardID, zone: .europe, allTime: true),
            "BlomixMainScore_v3_eu"
        )
        XCTAssertEqual(
            BlomixRecordBoards.browseBoardID(worldID: ScoreManager.mainLeaderboardID, zone: .europe, allTime: false),
            "BlomixMainScore_v3_period_eu"
        )
        XCTAssertEqual(
            BlomixRecordBoards.browseBoardID(worldID: "FiveMode", zone: .world, allTime: false),
            "FiveMode_period"
        )
        XCTAssertEqual(
            BlomixRecordBoards.zoneHistoryIDs(worldID: ScoreManager.mainLeaderboardID, zone: .europe),
            ["BlomixMainScore_v3_eu"]
        )
        XCTAssertEqual(
            BlomixRecordBoards.periodIDs(worldID: ScoreManager.mainLeaderboardID, zone: .europe),
            ["BlomixMainScore_v3_period", "BlomixMainScore_v3_period_eu"]
        )
        XCTAssertEqual(
            BlomixRecordBoards.zoneReplayIDs(worldID: "ZenMode", zone: .asia),
            ["ZenMode_as", "ZenMode_period_as"]
        )
        XCTAssertTrue(BlomixRecordBoards.periodIDs(worldID: "elotype", zone: .europe).isEmpty)
        XCTAssertTrue(BlomixRecordBoards.zoneHistoryIDs(worldID: "FiveMode", zone: .world).isEmpty)
    }

    func testOpeningTheAppDoesNotResubmitTheAllTimeRecord() {
        XCTAssertNil(BlomixRecordFlush.scoreToSubmit(local: 5_000, pending: 0, remote: 5_000))
        XCTAssertNil(BlomixRecordFlush.scoreToSubmit(local: 5_000, pending: 5_000, remote: 5_000))
        XCTAssertNil(BlomixRecordFlush.scoreToSubmit(local: 100, pending: 0, remote: 5_000))
    }

    func testUnsentGameBelowTheRecordIsSubmittedAsPlayed() {
        XCTAssertEqual(BlomixRecordFlush.scoreToSubmit(local: 5_000, pending: 100, remote: 5_000), 100)
    }

    func testMissingAllTimeRecordIsSubmittedOnce() {
        XCTAssertEqual(BlomixRecordFlush.scoreToSubmit(local: 5_000, pending: 0, remote: 0), 5_000)
        XCTAssertEqual(BlomixRecordFlush.scoreToSubmit(local: 5_000, pending: 6_000, remote: 5_000), 6_000)
    }

    func testTotalMergeKeepsAHigherLocalSum() {
        let kept = BlomixArcadeTotalMerge.merging(
            liveTotal: 9_000,
            liveCount: 4,
            addedScore: 0,
            addedCount: 0,
            averageScore: 100,
            averageContext: 3,
            remoteTotal: 1_000,
            remoteContext: 2
        )
        XCTAssertEqual(kept.total, 9_000)
        XCTAssertEqual(kept.count, 4)
    }

    func testReinstallSeedsFromTheAverageThenPrefersTheTotalBoard() {
        let seeded = BlomixArcadeTotalMerge.merging(
            liveTotal: 0,
            liveCount: 0,
            addedScore: 0,
            addedCount: 0,
            averageScore: 100,
            averageContext: 4,
            remoteTotal: nil,
            remoteContext: nil
        )
        XCTAssertEqual(seeded.total, 400)
        XCTAssertEqual(seeded.count, 4)

        let preferred = BlomixArcadeTotalMerge.merging(
            liveTotal: 0,
            liveCount: 0,
            addedScore: 50,
            addedCount: 1,
            averageScore: 100,
            averageContext: 4,
            remoteTotal: 450,
            remoteContext: 4
        )
        XCTAssertEqual(preferred.total, 500)
        XCTAssertEqual(preferred.count, 5)
    }

    @MainActor
    func testZoneIconsAreCoastSilhouettes() {
        for zone in BlomixScoreZone.allCases {
            let image = zone.templateIcon()
            XCTAssertEqual(image.renderingMode, .alwaysTemplate, zone.rawValue)
            XCTAssertEqual(image.size.width, 26, accuracy: 0.01, zone.rawValue)
            XCTAssertEqual(image.size.height, 26, accuracy: 0.01, zone.rawValue)
            XCTAssertNotNil(image.cgImage, zone.rawValue)
        }
    }

    func testLeaderboardWindowCentersOnThePlayer() {
        XCTAssertNil(LeaderboardEntryWindow.centered(rank: nil, total: 0))
        XCTAssertNil(LeaderboardEntryWindow.centered(rank: 12, total: 0))
        XCTAssertNil(LeaderboardEntryWindow.centered(rank: 4, total: -1))

        let fromTheTop = LeaderboardEntryWindow(startRank: 1, length: 100)
        XCTAssertEqual(LeaderboardEntryWindow.centered(rank: nil, total: 1000), fromTheTop)
        XCTAssertEqual(LeaderboardEntryWindow.centered(rank: 0, total: 1000), fromTheTop)
        XCTAssertEqual(LeaderboardEntryWindow.centered(rank: -2, total: 1000), fromTheTop)
        XCTAssertEqual(LeaderboardEntryWindow.centered(rank: 1, total: 1000), fromTheTop)
        XCTAssertEqual(LeaderboardEntryWindow.centered(rank: 50, total: 1000), fromTheTop)

        XCTAssertEqual(
            LeaderboardEntryWindow.centered(rank: 52, total: 1000),
            LeaderboardEntryWindow(startRank: 2, length: 100)
        )
        XCTAssertEqual(
            LeaderboardEntryWindow.centered(rank: 80, total: 10_000),
            LeaderboardEntryWindow(startRank: 30, length: 100)
        )
        XCTAssertEqual(
            LeaderboardEntryWindow.centered(rank: 500, total: 1000),
            LeaderboardEntryWindow(startRank: 450, length: 100)
        )
        XCTAssertEqual(
            LeaderboardEntryWindow.centered(rank: 1000, total: 1000),
            LeaderboardEntryWindow(startRank: 901, length: 100)
        )
        XCTAssertEqual(
            LeaderboardEntryWindow.centered(rank: 20, total: 40),
            LeaderboardEntryWindow(startRank: 1, length: 40)
        )
        XCTAssertEqual(
            LeaderboardEntryWindow.centered(rank: nil, total: 7),
            LeaderboardEntryWindow(startRank: 1, length: 7)
        )

        let centered = LeaderboardEntryWindow.centered(rank: 500, total: 1000)!
        XCTAssertTrue((centered.startRank..<(centered.startRank + centered.length)).contains(500))
        let tail = LeaderboardEntryWindow.centered(rank: 1000, total: 1000)!
        XCTAssertEqual(tail.startRank + tail.length - 1, 1000)
        XCTAssertTrue((tail.startRank..<(tail.startRank + tail.length)).contains(1000))
    }
}
