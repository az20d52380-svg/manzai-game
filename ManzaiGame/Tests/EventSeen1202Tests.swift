import XCTest
import GameCore
@testable import ManzaiGame

/// 出来事の既読（周回の早送り・とばす）の記録
final class EventSeen1202Tests: XCTestCase {
    private var saved: UserDefaults!
    override func setUp() {
        saved = GameSession.store
        let d = UserDefaults(suiteName: "mz.eventseen.test")!
        d.removePersistentDomain(forName: "mz.eventseen.test")
        GameSession.store = d
    }
    override func tearDown() { GameSession.store = saved }

    func testSetupAndChoiceAreSeparate() throws {
        guard ProcessInfo.processInfo.environment["MZ_EVSEEN"] == nil else { throw XCTSkip("目視フック中") }
        let kind = try XCTUnwrap(ChoiceEventKind.allCases.first)
        let setup = EventSeen.key(kind, choice: nil), a = EventSeen.key(kind, choice: "a")
        XCTAssertFalse(EventSeen.contains(setup))
        EventSeen.insert(setup)
        XCTAssertTrue(EventSeen.contains(setup))
        XCTAssertFalse(EventSeen.contains(a), "地の文を読んでも、選んでいない返事は未読のまま")
        EventSeen.insert(a); EventSeen.insert(a)
        XCTAssertEqual(EventSeen.all.count, 2)
    }
}
