// 有料ガチャ「買ったらその場で引く」のテスト（11/30 オーナー決定：有料の券を残高として貯めない）。
import XCTest
@testable import ManzaiGame

final class GachaInstantTests: XCTestCase {
    func testPurchaseDrawsImmediatelyWithoutBalance() {
        var s = GachaState(); var g = SeededGen(s: 11)
        let r = s.purchaseAndPull(txID: "t1", count: 10, &g)
        XCTAssertEqual(r?.count, 10)
        XCTAssertEqual(s.paidPending, 0)                  // 有料の残高は残らない
        XCTAssertEqual(s.freeTickets, 1)                  // 無料の分は使わない
        XCTAssertEqual(s.totalPulls, 10); XCTAssertEqual(s.pity, 10)
        XCTAssertEqual(s.instant["t1"]?.count, 10)
    }

    func testCrashResumeDrawsOnceAndShowsOnce() {
        var g = SeededGen(s: 12)
        var s = GachaState()
        _ = s.purchaseAndPull(txID: "t1", count: 1, &g)   // 引いて保存した直後に落ちた（画面は未表示）
        let data = try! JSONEncoder().encode(s)
        var back = try! JSONDecoder().decode(GachaState.self, from: data)   // 次の起動
        XCTAssertNil(back.purchaseAndPull(txID: "t1", count: 1, &g))        // 未処理の取引が再配信されても二重に引かない
        XCTAssertEqual(back.totalPulls, 1)
        let shown = back.takeUnseen()                     // 結果は1回だけ出る
        XCTAssertEqual(shown.count, 1)
        XCTAssertEqual(shown.first?.outfit.rawValue, s.instant["t1"]?.first?.outfit)
        XCTAssertTrue(back.takeUnseen().isEmpty)
    }

    func testDuplicateNotificationDoesNotDrawTwice() {
        var s = GachaState(); var g = SeededGen(s: 13)
        XCTAssertNotNil(s.purchaseAndPull(txID: "t9", count: 1, &g))
        let pulls = s.totalPulls
        XCTAssertNil(s.purchaseAndPull(txID: "t9", count: 1, &g))
        XCTAssertEqual(s.totalPulls, pulls)
    }

    func testMergeKeepsBothPurchasesAndNoPhantomBalance() {
        var g = SeededGen(s: 14)
        var a = GachaState(); _ = a.purchaseAndPull(txID: "A", count: 1, &g)
        var b = GachaState(); _ = b.purchaseAndPull(txID: "B", count: 10, &g)
        let m = a.merged(with: b)
        XCTAssertEqual(m.paidPending, 0)
        XCTAssertEqual(Set(m.instant.keys), ["A", "B"])
        XCTAssertEqual(m.unseen, ["A"])                   // 別の端末の購入の結果は、こちらで出し直さない
        var mm = m
        XCTAssertNil(mm.purchaseAndPull(txID: "B", count: 10, &g))
    }

    func testFreeTicketsUnchanged() {
        var s = GachaState(); var g = SeededGen(s: 15)
        XCTAssertEqual(s.freeTickets, 1)
        XCTAssertNotNil(s.pullOne(&g))                    // 無料1回はこれまで通り（初回は特別が必ず出る）
        XCTAssertEqual(s.freeTickets, 0)
        XCTAssertEqual(StageOutfit(rawValue: s.owned.first!)?.rarity, .tokubetsu)
        XCTAssertNil(s.pullOne(&g))
        XCTAssertTrue(s.claimLogin(today: "2026-11-30"))
        XCTAssertEqual(s.loginStamps, 1)
    }

    func testLegacyPendingOpensPaidOnly() {
        var s = GachaState(); var g = SeededGen(s: 16)
        s.paidPending = 3
        let r = s.openLegacyPaid(&g)
        XCTAssertEqual(r.count, 3)
        XCTAssertEqual(s.paidPending, 0)
        XCTAssertEqual(s.freeTickets, 1)                  // 無料の分は使わない
        XCTAssertTrue(s.openLegacyPaid(&g).isEmpty)
    }

    /// 購入直後に落ちた→次の起動：ホームで知らせる印が立ち、結果を見たら消える
    func testUnseenNoticeAfterCrashAndClearsWhenShown() {
        var g = SeededGen(s: 17)
        var s = GachaState()
        XCTAssertFalse(s.hasUnseenResults)
        _ = s.purchaseAndPull(txID: "t1", count: 1, &g)   // 引いて保存した直後に落ちた
        let back = try! JSONDecoder().decode(GachaState.self, from: JSONEncoder().encode(s))   // 次の起動
        var b = back
        XCTAssertTrue(b.hasUnseenResults)
        _ = b.takeUnseen()                                // ガチャ画面で結果を見た
        XCTAssertFalse(b.hasUnseenResults)
        var legacy = GachaState(); legacy.paidPending = 2   // 旧版の未開封も知らせる
        XCTAssertTrue(legacy.hasUnseenResults)
    }
}
