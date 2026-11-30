// 時期別イベント（11/30）：全52本に固有の本文があり（yearEndLive への取り違えが無い）、2択であること。
import XCTest
import GameCore
@testable import ManzaiGame

final class EventStages1130AppTests: XCTestCase {
    func testEveryStageEventHasOwnText() {
        let fallback = ChoiceEventData.text(for: .yearEndLive).title
        var titles = Set<String>()
        for k in ChoiceEventTable.stageEventKinds {
            let t = ChoiceEventData.text(for: k)
            XCTAssertNotEqual(t.title, fallback, "\(k) の本文が無い")
            XCTAssertGreaterThanOrEqual(t.setup.count, 4, "\(k) の setup は ト書き＋会話3つ以上")
            XCTAssertTrue(titles.insert(t.title).inserted, "\(k) の題が重なっている")
            XCTAssertEqual(Set(t.choiceLabels.keys), ["A", "B"])
        }
        XCTAssertEqual(titles.count, 54)
    }
}
