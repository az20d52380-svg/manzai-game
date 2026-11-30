import XCTest
@testable import GameCore

/// 週の出来事の時期別出し分け（docs/event_stages_design_1130_v0.md・11/30）。時期の札・年の枠・連作の前提・本数。
final class EventStages1130Tests: XCTestCase {
    let config = GameConfig()

    private func fire(_ k: ChoiceEventKind, year: Int, fired: Set<ChoiceEventKind> = [], loss: Int = 0, wins: [Int] = [],
                      fame: Double = 40, compat: Double = 8, money: Int = 100_000) -> Bool {
        var s = GameState(config: config)
        s.fame = fame; s.compat = compat; s.money = money
        return ChoiceEventTable.stageFireable(k, year: year, state: s, fired: fired, lossStreak: loss, winYears: wins, config: config)
    }

    func testEraBoundaries() {
        XCTAssertEqual(CareerEra.of(year: 1), .young); XCTAssertEqual(CareerEra.of(year: 5), .young)
        XCTAssertEqual(CareerEra.of(year: 6), .mid); XCTAssertEqual(CareerEra.of(year: 10), .mid)
        XCTAssertEqual(CareerEra.of(year: 11), .veteran); XCTAssertEqual(CareerEra.of(year: 15), .veteran)
    }

    func testYearlyCapsByEra() {
        XCTAssertEqual(config.weeklyEventCap(year: 1), 4)
        XCTAssertEqual(config.weeklyEventCap(year: 5), 4)
        XCTAssertEqual(config.weeklyEventCap(year: 6), 3)
        XCTAssertEqual(config.weeklyEventCap(year: 11), 3)
    }

    func testStageEventCountsAndAllInPool() {
        XCTAssertEqual(ChoiceEventTable.stageEventKinds.count, 54)   // M20本＋D8＋S6＋N20
        for k in ChoiceEventTable.stageEventKinds {
            XCTAssertTrue(k.isWeeklyRandom); XCTAssertTrue(k.isStageEvent)
            XCTAssertEqual(ChoiceEventTable.choices(for: k, config: config).count, 2, "\(k) は2択")
        }
        // 時期ごとの種類数（既存＋新規）。中堅・ベテランが20以上
        for era in CareerEra.allCases {
            let n = ChoiceEventKind.allCases.filter { $0.isWeeklyRandom && $0.eras.contains(era) }.count
            if era != .young { XCTAssertGreaterThanOrEqual(n, 20, "\(era)") }
        }
    }

    func testEraGate_existingAndNew() {
        // 既存：lineupTop は若手のみ
        XCTAssertTrue(fire(.lineupTop, year: 3)); XCTAssertFalse(fire(.lineupTop, year: 6))
        // 既存：どこでも
        XCTAssertTrue(fire(.partnerFever, year: 1)); XCTAssertTrue(fire(.partnerFever, year: 12))
        // 新規：N は11年目以降だけ・M は6〜10年目だけ
        XCTAssertFalse(fire(.stageN1, year: 10)); XCTAssertTrue(fire(.stageN1, year: 11))
        XCTAssertFalse(fire(.stageM6, year: 5)); XCTAssertTrue(fire(.stageM6, year: 6)); XCTAssertFalse(fire(.stageM6, year: 11))
    }

    func testSeriesRequiresPreviousStory() {
        XCTAssertTrue(fire(.stageD1, year: 2))
        XCTAssertFalse(fire(.stageD2, year: 3), "D1 を見ていない人には D2 は出ない")
        XCTAssertTrue(fire(.stageD2, year: 3, fired: [.stageD1]))
        XCTAssertFalse(fire(.stageD3, year: 4, fired: [.stageD1]), "D2 を飛ばして D3 は出ない")
        XCTAssertTrue(fire(.stageD4, year: 7, fired: [.stageD3]))
        XCTAssertFalse(fire(.stageD4, year: 9, fired: [.stageD3]), "D4 は6〜8年目")
        XCTAssertFalse(fire(.stageS3, year: 6, fired: [.stageS1]))
        XCTAssertTrue(fire(.stageS3, year: 6, fired: [.stageS2]))
        // S4 は S3 か M10（どちらも同じ話＝片方だけ）を見た人が進める
        XCTAssertTrue(fire(.stageS4, year: 8, fired: [.stageS3]))
        XCTAssertTrue(fire(.stageS4, year: 8, fired: [.stageM10]), "M10 を見た人も S4 に進める")
        XCTAssertFalse(fire(.stageS4, year: 8, fired: [.stageS2]))
        XCTAssertTrue(fire(.stageD8, year: 14, fired: [.stageD7]))
        XCTAssertFalse(fire(.stageD8, year: 12, fired: [.stageD7]), "D8 は13年目以降")
        // 後輩の連作の入口は既存イベント kouhaiInvite を見た人
        XCTAssertFalse(fire(.stageM9, year: 7)); XCTAssertTrue(fire(.stageM9, year: 7, fired: [.kouhaiInvite]))
        XCTAssertFalse(fire(.stageM9, year: 6, fired: [.kouhaiInvite]), "M9 は7年目以降")
        // M7 は M6 か M14 のどちらか
        XCTAssertFalse(fire(.stageM7, year: 7)); XCTAssertTrue(fire(.stageM7, year: 7, fired: [.stageM14]))
    }

    func testStateAndWinConditions() {
        XCTAssertFalse(fire(.stageM4, year: 7, fame: 10), "知名度が足りないとテレビの話は来ない")
        XCTAssertTrue(fire(.stageM4, year: 7, fame: 25))
        XCTAssertFalse(fire(.stageM18, year: 7, compat: 14)); XCTAssertTrue(fire(.stageM18, year: 7, compat: 9))
        XCTAssertFalse(fire(.stageM14, year: 7, loss: 0)); XCTAssertTrue(fire(.stageM14, year: 7, loss: 1))
        // 優勝経験なし条件（M2・M12）
        XCTAssertTrue(fire(.stageM12, year: 8, loss: 2)); XCTAssertFalse(fire(.stageM12, year: 8, loss: 2, wins: [4]))
        // 優勝経験者向け N17〜N20
        XCTAssertFalse(fire(.stageN17, year: 12)); XCTAssertTrue(fire(.stageN17, year: 12, wins: [11]))
        XCTAssertTrue(fire(.stageN18, year: 13, wins: [11])); XCTAssertFalse(fire(.stageN18, year: 12, wins: [11]))
        XCTAssertTrue(fire(.stageN19, year: 13, wins: [11, 12]))
        XCTAssertTrue(fire(.stageN20, year: 15, wins: [11])); XCTAssertFalse(fire(.stageN20, year: 12, wins: [11]))
    }

    func testMoneyGateOnPaidChoices() {
        // D1 の A は所持金-3,000（足りない時は選べない）／B は選べる
        let cs = ChoiceEventTable.choices(for: .stageD1, config: config)
        var s = GameState(config: config); s.money = 2_000
        XCTAssertFalse(cs[0].gate(s)); XCTAssertTrue(cs[1].gate(s))
        s.money = 3_000
        XCTAssertTrue(cs[0].gate(s))
    }

    func testWeeklyFireableBandPassesForStageKinds() {
        var s = GameState(config: config); s.money = 100_000
        XCTAssertTrue(ChoiceEventTable.weeklyFireable(.stageN1, state: s, week: 10, config: config))
    }
}
