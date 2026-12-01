// 11/30〜12/01 に入った物の通し点検（劇場の段・営業・単独・ネタ番組・時期別イベント・優勝後の続行）。docs/playtest_1201_new_content.md
import XCTest
import GameCore
@testable import ManzaiGame

@MainActor
final class NewContentPlaytest1201Tests: IsolatedStoreTestCase {
    struct Stats {
        var weeks = 0, overlap3 = 0, overlapMax = 0
        var overwritten = 0          // 行動の結果の知らせが、次の週頭の知らせで上書きされた回数
        var soloShows = 0, soloDecides = 0, soloExpired = 0, soloPrepOnTournamentWeek = 0
        var events = 0, theaterNotices = 0, eigyo = 0, tv = 0
        var maxMoney = 0, minMoney = Int.max, maxFame = 0.0
        var stuck: String?
        var notes: [String] = []
        var evByYear: [Int: Int] = [:]; var netaAtY6 = -1
    }

    private func slots(_ s: GameSession) -> [String] {
        var a: [String] = []
        if s.theaterNotice != nil { a.append("劇場知らせ") }
        if s.pendingChoiceEvent != nil { a.append("出来事") }
        if let b = s.weekBanter, !b.isEmpty { a.append("掛け合い") }
        if s.injuryNoticeWeeks > 0 { a.append("体調") }
        if s.riftHintToShow { a.append("すれ違い") }
        if s.debtNoticeTierToShow(money: Int(s.state.money)) != nil { a.append("借金") }
        if case .freeAction(let o) = s.phase, o != nil { a.append("オファー") }
        if s.lateTV != nil { a.append("ネタ番組") }
        return a
    }

    private func play(_ s: GameSession, late: Bool, restoreEveryWeek: Bool, st: inout Stats, label: String) {
        var steps = 0
        var lastSoloPlan: (Int, Int)? = nil
        while steps < 80000 {
            steps += 1
            if s.winFinale { s.acknowledgeWin(); continue }
            if s.finished {
                if s.careerOver { return }
                let y = s.year
                s.startNextYear()
                if let p = lastSoloPlan, p.0 == y, s.state.soloDoneYear != y { st.soloExpired += 1 }
                lastSoloPlan = nil
                continue
            }
            if s.watchingFinal { s.finishWatchingFinal(winner: "—"); continue }
            if s.pendingChoiceEvent != nil {
                st.events += 1; st.evByYear[s.year, default: 0] += 1
                let cs = s.availableEventChoices()
                if !cs.isEmpty { s.applyEventChoice(cs[0].id) }
                s.dismissChoiceEvent(); continue
            }
            if s.pendingResult != nil { s.acknowledgeResult(); continue }
            switch s.phase {
            case .tournamentDecision:
                if s.state.soloPlanYear == s.year, !LateWork.soloReady(s.state, year: s.year) { st.soloPrepOnTournamentWeek += 1 }
                s.decideTournament(.新幹線)
            case .freeAction:
                st.weeks += 1
                if s.year == 6, st.netaAtY6 < 0 { st.netaAtY6 = s.state.netas.count; if late { s.debugLate("solo") } }   // 持ちネタ2つ・知名度50を仮置き（単独の通しのため）
                let sl = slots(s)
                if sl.count >= 3 { st.overlap3 += 1; if st.notes.count < 12 { st.notes.append("\(label) y\(s.year)w\(s.week) 重なり \(sl)") } }
                st.overlapMax = max(st.overlapMax, sl.count)
                if s.theaterNotice != nil { st.theaterNotices += 1 }
                if case .freeAction(let o) = s.phase, o != nil { st.eigyo += 1 }
                st.maxMoney = max(st.maxMoney, Int(s.state.money)); st.minMoney = min(st.minMoney, Int(s.state.money)); st.maxFame = max(st.maxFame, s.state.fame)
                var guardN = 0; while s.theaterNotice != nil, guardN < 5 { s.dismissTheaterNotice(); guardN += 1 }
                if restoreEveryWeek {
                    let r = GameSession.loadedOrNew()
                    if r.year != s.year || r.week != s.week || Int(r.state.money) != Int(s.state.money) || r.state.theaterRank != s.state.theaterRank
                        || r.state.soloPrep != s.state.soloPrep || r.state.soloPlanYear != s.state.soloPlanYear {
                        if st.notes.count < 20 { st.notes.append("\(label) y\(s.year)w\(s.week) 復元不一致 y\(r.year)w\(r.week) rank \(String(describing: r.state.theaterRank))/\(String(describing: s.state.theaterRank)) solo \(String(describing: r.state.soloPrep))/\(String(describing: s.state.soloPrep))") }
                    }
                }
                let cards = CommandCatalog.lateCards(state: s.state, year: s.year, week: s.week, tv: s.lateTV)
                if late, s.week % 3 != 0, s.state.money >= 250_000, s.state.stamina >= 20, let c = cards.first(where: { $0.id == "late_solo_show" }) ?? cards.first(where: { $0.id == "late_solo_pick" }) ?? cards.first(where: { $0.id == "late_tv" }) ?? cards.first(where: { $0.id == "late_theater" }), let l = c.late {
                    var lt = l
                    if case .soloDecide = l {
                        let tier = (0..<4).last(where: { LateWork.venueUnlocked(s.state, tier: $0) }) ?? 0
                        lt = .soloDecide(venue: tier); st.soloDecides += 1; lastSoloPlan = (s.year, tier)
                    }
                    if case .soloShow = l { st.soloShows += 1 }
                    if case .tv = l { st.tv += 1 }
                    let expect = LateWork.plan(lt, state: s.state)?.title
                    s.choose(c.action, late: lt)
                    if let e = expect, s.theaterNotice?.title != e {
                        st.overwritten += 1
                        if st.notes.count < 20 { st.notes.append("\(label) y\(s.year)w\(s.week) 行動の知らせ「\(e)」が「\(s.theaterNotice?.title ?? "なし")」に上書き/消失") }
                    }
                } else if s.state.stamina < 25 { s.choose(.rest(.完全休養)) }
                else if s.state.money < 250_000 { s.choose(.job(.標準)) }
                else if s.state.stamina >= 45 { s.choose(.train(.ネタ作り)) }
                else { s.choose(.rest(.完全休養)) }
            case .gpRound, .gpRevival, .gpFinal: s.advanceAuto()
            default: st.stuck = "STUCK \(s.phase) y=\(s.year) w=\(s.week)"; return
            }
        }
        st.stuck = "STUCK steps y=\(s.year)"
    }

    /// 行動の結果の知らせの直後の週頭に劇場バトルの知らせが来ても、結果の知らせは消えず順番に出る
    func testActionNoticeNotOverwrittenByBattle() {
        var found = false
        for seed in 31...36 {
            GameSession.store.removeObject(forKey: "manzai.save.v1")
            let s = GameSession(seed: UInt64(seed), startState: GameSession.debugMaxedState())
            var st = Stats()
            play(s, late: true, restoreEveryWeek: false, st: &st, label: "q\(seed)")
            XCTAssertEqual(st.overwritten, 0, "seed \(seed) \(st.notes.prefix(3))")
            if st.theaterNotices > 0 { found = true }
        }
        XCTAssertTrue(found)
    }

    func testAutoPlay15Years() {
        var all: [String] = []
        for (i, seed) in [31, 32, 33, 34, 35, 36].enumerated() {
            for late in [false, true] {
                GameSession.store.removeObject(forKey: "manzai.save.v1")
                let s = i % 2 == 0 ? GameSession(seed: UInt64(seed), startState: GameSession.debugMaxedState())
                                   : GameSession(seed: UInt64(seed), startState: GameState(config: GameConfig()))
                var st = Stats()
                play(s, late: late, restoreEveryWeek: late, st: &st, label: "s\(seed)\(late ? "L" : "")")
                XCTAssertNil(st.stuck, "seed \(seed) \(st.stuck ?? "")")
                all.append("seed=\(seed) late=\(late) y=\(s.year) weeks=\(st.weeks) overlap3=\(st.overlap3) max=\(st.overlapMax) overwrite=\(st.overwritten) ev=\(st.events) notice=\(st.theaterNotices) eigyo=\(st.eigyo) tv=\(st.tv) solo(decide/show/expired/onTourney)=\(st.soloDecides)/\(st.soloShows)/\(st.soloExpired)/\(st.soloPrepOnTournamentWeek) money=\(st.minMoney)...\(st.maxMoney) fameMax=\(Int(st.maxFame)) rank=\(String(describing: s.state.theaterRank)) netaY6=\(st.netaAtY6) evByYear=\(st.evByYear.sorted { $0.key < $1.key }.map { "\($0.key):\($0.value)" }.joined(separator: ",")) champ=\(s.yearHistory.filter(\.champion).map(\.year)) bank=\(s.outcome?.bankrupt ?? false)")
                all += st.notes.map { "   " + $0 }
            }
        }
        try? all.joined(separator: "\n").write(toFile: "/private/tmp/claude-501/play1201.log", atomically: true, encoding: .utf8)
    }
}
