// ガチャ衣装36着（M-1 の型）：数・段ごとの数・割合の合計・消えた rawValue の読み捨て。
import XCTest
@testable import ManzaiGame

final class OutfitM1Tests1202: XCTestCase {
    func testCounts() {
        XCTAssertEqual(StageOutfit.allCases.count, 38)
        XCTAssertEqual(GachaCatalog.pool.count, 36)
        XCTAssertEqual(GachaCatalog.items(.iro).count, 13)
        XCTAssertEqual(GachaCatalog.items(.gara).count, 12)
        XCTAssertEqual(GachaCatalog.items(.tokubetsu).count, 11)
    }
    func testRateTotal100() {
        let sum = GachaCatalog.pool.map { GachaCatalog.percent(of: $0) }.reduce(0, +)
        XCTAssertEqual(sum, 100, accuracy: 0.0001)
    }
    func testLooksAndStandardUnchanged() {
        XCTAssertNil(StageOutfit.standard.ore(rival: false).look)
        XCTAssertNil(StageOutfit.kuromontsuki.taniguchi(rival: false).look)
        XCTAssertNil(StageOutfit.kon.ore(rival: true).look)
        for o in GachaCatalog.pool { XCTAssertNotNil(o.ore(rival: false).look, "\(o)"); XCTAssertNotNil(o.taniguchi(rival: false).look, "\(o)") }
        XCTAssertFalse(StageOutfit.akaT.ore(rival: false).look!.jacket)
        XCTAssertEqual(StageOutfit.momoBow.ore(rival: false).look!.neck, .bow)
    }
    func testUnknownRawValuesDropped() throws {
        let json = #"{"owned":["kon","leopard","azuki","kira","momoVest"]}"#
        let s = try JSONDecoder().decode(GachaState.self, from: Data(json.utf8))
        XCTAssertEqual(s.owned, ["kon", "momoVest"])
    }
}
