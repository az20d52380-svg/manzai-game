import XCTest
@testable import GameCore

final class LateWork1130Tests: XCTestCase {
    let cfg = GameConfig()

    private func neta(_ id: Int, _ polish: Double) -> Neta {
        var n = Neta(id: id, name: "n\(id)", kata: .王道しゃべくり, lengthFit: [.中尺], bornYear: 1)
        n.polish = polish
        return n
    }

    func testOldSaveHasNoLateFields() throws {
        let s = GameState(config: cfg)
        let data = try JSONEncoder().encode(s)
        var obj = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        for k in ["theaterRank", "soloPlanYear", "tvKanmuri"] { obj.removeValue(forKey: k) }
        let d2 = try JSONSerialization.data(withJSONObject: obj)
        let back = try JSONDecoder().decode(GameState.self, from: d2)
        XCTAssertNil(back.theaterRank)
        XCTAssertEqual(LateWork.rank(back), 0)
    }

    func testBattleEnterPromoteDemote() {
        var s = GameState(config: cfg)
        var rng = SplitMix64(seed: 1)
        s.fame = 40; s.表現 = 60; s.華 = 60
        s.netas = [neta(0, 70)]
        XCTAssertTrue(LateWork.battleDue(s, year: 1, week: 8, config: cfg))
        XCTAssertFalse(LateWork.battleDue(s, year: 1, week: 7, config: cfg))
        let r1 = LateWork.runBattle(&s, year: 1, week: 8, config: cfg, lastGPRounds: 0, rng: &rng)
        XCTAssertEqual(r1.kind, .entered)
        XCTAssertEqual(s.theaterNextBattle, 16)
        let r2 = LateWork.runBattle(&s, year: 1, week: 16, config: cfg, lastGPRounds: 0, rng: &rng)
        XCTAssertEqual(r2.kind, .promoted)
        XCTAssertTrue(LateWork.slotAvailable(s))
        s.fame = 0; s.表現 = 5; s.華 = 5; s.netas = []
        let r3 = LateWork.runBattle(&s, year: 2, week: 8, config: cfg, lastGPRounds: 0, rng: &rng)
        XCTAssertEqual(r3.kind, .demoted)
        XCTAssertEqual(LateWork.rank(s), 1)
    }

    func testMainTheaterFromYear9AndNoBattle() {
        var s = GameState(config: cfg)
        s.theaterRank = 2
        XCTAssertFalse(LateWork.promoteToMainTheater(&s, year: 8))
        XCTAssertTrue(LateWork.promoteToMainTheater(&s, year: 9))
        XCTAssertEqual(s.theaterVeteran, true)
        XCTAssertFalse(LateWork.battleDue(s, year: 9, week: 40, config: cfg))
        XCTAssertTrue(LateWork.isHighlightWeek(s, year: 9, week: 36))
        LateWork.markDone(.theater(highlight: true), &s, year: 9)
        XCTAssertFalse(LateWork.isHighlightWeek(s, year: 9, week: 40))
    }

    func testEigyoChanceRisesWithRankAndFame() {
        var s = GameState(config: cfg)
        let a = LateWork.eigyoChance(s, year: 3)
        s.theaterRank = 3; s.fame = 60
        XCTAssertGreaterThan(LateWork.eigyoChance(s, year: 12), a)
        XCTAssertLessThanOrEqual(LateWork.eigyoChance(s, year: 15), LateWorkTuning.eigyoCap)
        XCTAssertNotNil(LateWork.eigyoOffer(config: cfg))
    }

    func testSoloFlow() {
        var s = GameState(config: cfg)
        s.fame = 50
        s.netas = [neta(0, 60), neta(1, 60)]
        XCTAssertFalse(LateWork.soloEligible(s, year: 5, week: 10))
        XCTAssertTrue(LateWork.soloEligible(s, year: 6, week: 10))
        XCTAssertTrue(LateWork.venueUnlocked(s, tier: 2))
        XCTAssertFalse(LateWork.venueUnlocked(s, tier: 3))
        LateWork.soloDecide(&s, venue: 2, year: 6)
        XCTAssertFalse(LateWork.soloEligible(s, year: 6, week: 11))
        for _ in 0..<6 { LateWork.soloPrepTick(&s, year: 6) }
        XCTAssertEqual(s.soloPrep, 4)
        XCTAssertTrue(LateWork.soloReady(s, year: 6))
        XCTAssertGreaterThan(LateWork.soloProfit(s, tier: 2).audience, 0)
        LateWork.markDone(.soloShow, &s, year: 6)
        XCTAssertEqual(s.soloDoneYear, 6)
        XCTAssertFalse(LateWork.soloEligible(s, year: 6, week: 20))
        XCTAssertTrue(LateWork.soloEligible(s, year: 7, week: 20))
        s.fame = 65; s.netas = [neta(0, 40), neta(1, 40)]
        XCTAssertLessThan(LateWork.soloProfit(s, tier: 3).profit, 0)
    }

    func testTvChanceByPolishAndKanmuriOnce() {
        var s = GameState(config: cfg)
        s.fame = 20
        XCTAssertEqual(LateWork.tvChance(s), 0)
        s.netas = [neta(0, 80)]
        XCTAssertEqual(LateWork.tvChance(s), 0.06, accuracy: 1e-9)
        XCTAssertFalse(LateWork.kanmuriAvailable(s))
        s.fame = 61
        XCTAssertTrue(LateWork.kanmuriAvailable(s))
        LateWork.markDone(.tv(kanmuri: true), &s, year: 10)
        XCTAssertFalse(LateWork.kanmuriAvailable(s))
    }

    func testResolveEffectsAppliesAndKeepsRng() {
        var s = GameState(config: cfg)
        s.theaterRank = 2
        s.netas = [neta(0, 50)]
        var runner = WeekRunner(state: s, year: 1, config: cfg, rng: SplitMix64(seed: 7))
        var phase = runner.begin()
        var n = 0
        while n < 200 {
            n += 1
            if case .freeAction = phase { break }
            if case .tournamentDecision = phase { phase = runner.resolveTournament(travel: nil) } else { phase = runner.begin() }
        }
        guard case .freeAction = phase else { return XCTFail("自由週に着かない") }
        let before = runner.state
        let plan = LateWork.theaterPlan(before, highlight: false)
        _ = runner.resolveEffects(plan.effects, polish: plan.polish)
        XCTAssertEqual(runner.state.netas[0].polish, 51.5, accuracy: 1e-9)
        XCTAssertGreaterThan(runner.state.fame, before.fame)
    }
}
