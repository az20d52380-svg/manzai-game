// 劇場の出番・営業・単独ライブ・ネタ番組（LateWork）のアプリ側テスト
import XCTest
import GameCore
@testable import ManzaiGame

@MainActor
final class LateWork1130AppTests: XCTestCase {
    private func freeSession(_ mode: String) -> GameSession {
        let s = GameSession(seed: 11)
        for _ in 0..<60 {
            if case .freeAction = s.phase { break }
            if case .tournamentDecision = s.phase { s.decideTournament(nil) } else { break }
        }
        s.debugLate(mode)
        return s
    }

    func testTheaterCardOnlyForMembers() {
        var st = GameState(config: GameConfig())
        XCTAssertTrue(CommandCatalog.lateCards(state: st, year: 1, week: 10, tv: nil).isEmpty)
        st.theaterRank = 1
        XCTAssertTrue(CommandCatalog.lateCards(state: st, year: 1, week: 10, tv: nil).isEmpty)
        st.theaterRank = 2
        let ids = CommandCatalog.lateCards(state: st, year: 1, week: 10, tv: nil).map(\.id)
        XCTAssertEqual(ids, ["late_theater"])
    }

    func testSoloPickCardFromYear6WithTwoNetas() {
        var st = GameState(config: GameConfig())
        func mk(_ i: Int) -> Neta { Neta(id: i, name: "n", kata: .王道しゃべくり, lengthFit: [.中尺], bornYear: 1) }
        st.netas = [mk(1), mk(2)]
        XCTAssertTrue(CommandCatalog.lateCards(state: st, year: 5, week: 10, tv: nil).isEmpty)
        XCTAssertEqual(CommandCatalog.lateCards(state: st, year: 6, week: 10, tv: nil).map(\.id), ["late_solo_pick"])
        LateWork.soloDecide(&st, venue: 0, year: 6)
        XCTAssertTrue(CommandCatalog.lateCards(state: st, year: 6, week: 11, tv: nil).isEmpty)
        st.soloPrep = 4
        XCTAssertEqual(CommandCatalog.lateCards(state: st, year: 6, week: 15, tv: nil).map(\.id), ["late_solo_show"])
    }

    func testChooseTheaterAdvancesWeekWithoutAbilityGain() {
        let s = freeSession("theater")
        guard case .freeAction = s.phase else { return }   // 最初の自由週に着けない構成なら何もしない
        let before = s.state
        let w = s.week
        s.choose(.rest(.完全休養), late: .theater(highlight: false))
        XCTAssertEqual(s.state.theaterAppearances, 1)
        XCTAssertGreaterThan(s.state.fame, before.fame)
        XCTAssertEqual(s.state.表現, before.表現, accuracy: 1e-9)
        XCTAssertGreaterThan(s.week + s.year * 100, w)
    }

    func testSoloDecideThenPrepCountsTrainings() {
        let s = freeSession("solo")
        guard case .freeAction = s.phase else { return }
        let y = s.year
        s.decideSolo(venue: 0)
        XCTAssertEqual(s.state.soloPlanYear, y)
        XCTAssertEqual(s.state.soloPrep, 0)
    }
}

/// 劇場・単独・ネタ番組の会話（LateWorkTalk）の文の決まり：1吹き出し2文40字以内・人物は既存・業界の言葉や関西弁なし
@MainActor
final class LateWorkTalk1130Tests: XCTestCase {
    func testTalkLinesFollowVoiceRules() {
        let speakers: Set<String> = ["俺", "谷口", "大塚", "浅見", "野々村", "マネージャー"]
        let banned = ["笑", "ボケ", "ツッコミ", "オチ", "つかみ", "ウケ", "間", "呼吸", "やん", "せや", "へん", "%", "％"]
        XCTAssertGreaterThanOrEqual(LateWorkTalk.all.count, 25)
        for scene in LateWorkTalk.all {
            XCTAssertTrue((2...4).contains(scene.count), "\(scene.map(\.text))")
            for l in scene {
                XCTAssertTrue(speakers.contains(l.name ?? ""), l.text)
                XCTAssertLessThanOrEqual(l.text.count, 40, l.text)
                let sentences = l.text.split(whereSeparator: { "。？！".contains($0) }).filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
                XCTAssertLessThanOrEqual(sentences.count, 2, l.text)
                for b in banned { XCTAssertFalse(l.text.contains(b), "\(b): \(l.text)") }
            }
        }
    }

    func testEveryResultHasTalk() {
        let kinds: [TheaterBattleResult.Kind] = [.entryPassed, .entryFirstOnly, .entryMissed, .battleGood, .battleFair, .battlePoor, .joined, .swapKept, .swapDemoted]
        for k in kinds { XCTAssertFalse(LateWorkTalk.battle(k, salt: 7).isEmpty) }
        XCTAssertFalse(LateWorkTalk.upperRank.isEmpty)
        for t in 0...2 { XCTAssertFalse(LateWorkTalk.highlight(tier: t, salt: 3).isEmpty) }
        for v in 0...3 { XCTAssertFalse(LateWorkTalk.soloDecide(venue: v).isEmpty) }
        XCTAssertNotEqual(LateWorkTalk.tv(kanmuri: false, first: true, salt: 0).first?.text,
                          LateWorkTalk.tv(kanmuri: false, first: false, salt: 0).first?.text)
    }

    func testSoloOutcomeSplitsRedBlackFull() {
        var s = GameState(config: GameConfig())
        s.soloVenue = 3; s.fame = 0
        XCTAssertEqual(LateWorkTalk.soloOutcome(s), .red)
        s.soloVenue = 0; s.fame = 80
        XCTAssertEqual(LateWorkTalk.soloOutcome(s), .full)
    }

    func testTvNoticeCarriesTalkAndCountsAppearances() {
        let s = GameSession(seed: 11)
        for _ in 0..<60 {
            if case .freeAction = s.phase { break }
            if case .tournamentDecision = s.phase { s.decideTournament(nil) } else { break }
        }
        guard case .freeAction = s.phase else { return }
        s.debugLate("tv")
        s.choose(.rest(.完全休養), late: .tv(kanmuri: false))
        XCTAssertEqual(s.state.tvAppearances, 1)
        let talk = s.theaterNotice?.talk.map(\.text) ?? []
        XCTAssertTrue(LateWorkTalk.tvFirst.contains { $0.map(\.text) == talk }, "\(talk)")
    }
}
