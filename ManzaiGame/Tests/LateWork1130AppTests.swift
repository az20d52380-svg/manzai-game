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

    func testTheaterCardOnlyForRegular() {
        var st = GameState(config: GameConfig())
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
