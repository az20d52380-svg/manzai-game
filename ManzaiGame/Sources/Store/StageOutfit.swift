// StageOutfit.swift
// 舞台衣装の色（見た目だけ・GameCore 非接触）。standard は従来の直書き色と完全に同じ。
// 着ている衣装は UserDefaults（セーブとは別キー＝周回リセットで消さない）。所有は StoreManager が正。

import SwiftUI

struct OutfitColors {
    var accent: Color
    var body: [Color]
    var head: Color
    var hair: Color
    var hairStyle: HairStyle = .short   // 女性は .long/.bun（仮・ComboKind で切替）
    var look: OutfitLook? = nil         // nil=従来の見た目（standard・黒紋付・ライバル）
}

/// 衣装（見た目だけ）。standard=最初の1着、kuromontsuki=広告カットに付く1着、残り36着がガチャ。名前・色はすべて【仮】。
enum StageOutfit: String, CaseIterable {
    case standard, kuromontsuki
    case kon, gray, chakon, enji, kurozukume            // 普通（iro）
    case check, akaT, shirosebiro, cardigan             // 少し珍しい（gara）
    case momoBow, kinsuji, momoVest                     // 珍しい（tokubetsu）
    // 対戦相手の服（docs/costume_from_rivals_1202_v0.md）
    case olive, furudokei, kadobeya, tehata             // 普通（iro）
    case yoake, fuyujitaku, hakka, akibin               // 少し珍しい（gara）
    case circus, tomawari, nijumaru, kandenchi          // 珍しい（tokubetsu）
    // 第2弾（docs/costume_from_rivals_batch2_1202_v0.md）
    case koharu, hoshimi, mayoineko, uraki              // 普通（iro）
    case gabyou, tenkiame, juusan, shiori               // 少し珍しい（gara）
    case konya, telephone, bandai, teishoku             // 珍しい（tokubetsu）

    static let defaultsKey = "stage_outfit"

    /// ガチャでの段（nil=ガチャの対象外）
    var rarity: OutfitRarity? {
        switch self {
        case .standard, .kuromontsuki: return nil
        case .kon, .gray, .chakon, .enji, .kurozukume, .olive, .furudokei, .kadobeya, .tehata, .koharu, .hoshimi, .mayoineko, .uraki: return .iro
        case .check, .akaT, .shirosebiro, .cardigan, .yoake, .fuyujitaku, .hakka, .akibin, .gabyou, .tenkiame, .juusan, .shiori: return .gara
        case .momoBow, .kinsuji, .momoVest, .circus, .tomawari, .nijumaru, .kandenchi, .konya, .telephone, .bandai, .teishoku: return .tokubetsu
        }
    }

    var displayName: String {
        switch self {
        case .standard: return "標準"
        case .kuromontsuki: return "黒紋付"
        case .kon: return "紺の背広"
        case .gray: return "灰色の背広"
        case .chakon: return "茶と紺の背広"
        case .enji: return "そろいの赤い背広"
        case .kurozukume: return "黒ずくめ"
        case .check: return "水色とオレンジの格子"
        case .akaT: return "赤Tとベージュ"
        case .shirosebiro: return "白背広に赤シャツ"
        case .cardigan: return "紫のカーディガン"
        case .momoBow: return "ピンクに蝶ネクタイ"
        case .kinsuji: return "青に黄のしま"
        case .momoVest: return "そろいのピンクのベスト"
        case .olive: return "緑と赤の背広"
        case .furudokei: return "紺と灰色の背広"
        case .kadobeya: return "茶のベストと紺"
        case .tehata: return "赤と青のネクタイ"
        case .yoake: return "黄色の背広と紺"
        case .fuyujitaku: return "茶の格子と黒"
        case .hakka: return "緑の背広と水色ベスト"
        case .akibin: return "白と黒の背広"
        case .circus: return "赤の背広に蝶ネクタイ"
        case .tomawari: return "オレンジと紺のしま"
        case .nijumaru: return "黒ベストに赤い蝶ネクタイ"
        case .kandenchi: return "黄と黒の入れ替え"
        case .koharu: return "青の背広に赤ネクタイ"
        case .hoshimi: return "白と黒に黄ネクタイ"
        case .mayoineko: return "白の上着と白T"
        case .uraki: return "茶のシャツとベージュ"
        case .gabyou: return "黒の上着に黄シャツ"
        case .tenkiame: return "灰色の上着と蝶ネクタイ"
        case .juusan: return "白セーターと黒の背広"
        case .shiori: return "ピンクのセーターと紺"
        case .konya: return "赤の背広と花柄"
        case .telephone: return "オレンジの水玉"
        case .bandai: return "緑の花柄シャツ"
        case .teishoku: return "ピンクの格子に蝶ネクタイ"
        }
    }

    /// 今持っているか（standard は常に・黒紋付は広告カット購入で・残りはガチャで）
    @MainActor var isOwned: Bool { GachaStore.shared.owns(self) }

    /// 今着ている衣装（未所有の物は standard に戻す。DEBUG は MZ_COSTUME で強制）
    static var current: StageOutfit {
        #if DEBUG
        if let s = ProcessInfo.processInfo.environment["MZ_COSTUME"], let o = StageOutfit(rawValue: s) { return o }
        #endif
        guard let s = UserDefaults.standard.string(forKey: defaultsKey), let o = StageOutfit(rawValue: s) else { return .standard }
        if o == .standard { return o }
        return MainActor.assumeIsolated { o.isOwned } ? o : .standard
    }

    static func wear(_ o: StageOutfit) { UserDefaults.standard.set(o.rawValue, forKey: defaultsKey) }

    /// 俺（左・青系）
    func ore(rival: Bool, kind: ComboKind = Names.kind) -> OutfitColors {
        var c = oreBase(rival: rival)
        if kind.meIsFemale && !rival {
            c.hairStyle = .long
            if self == .standard { c.accent = Color(hex: 0x5A4CB0); c.body = [Color(hex: 0x8A7BE8), Color(hex: 0x5A4CB0)] }
        }
        return c
    }
    private func oreBase(rival: Bool) -> OutfitColors {
        if rival { return OutfitColors(accent: YoseColor.tokiwa, body: [Color(hex: 0x3F7A55), YoseColor.tokiwa],
                                       head: Color(hex: 0xFFDFC2), hair: Color(hex: 0x40394F)) }
        if let g = garb?.ore { return g.colors(head: 0xFFDFC2, hair: 0x40394F) }
        let p = palette.ore
        return OutfitColors(accent: Color(hex: p.0), body: [Color(hex: p.1), Color(hex: p.2)],
                            head: Color(hex: 0xFFDFC2), hair: Color(hex: 0x40394F))
    }

    /// 谷口（右・赤系）
    func taniguchi(rival: Bool, kind: ComboKind = Names.kind) -> OutfitColors {
        var c = taniguchiBase(rival: rival)
        if kind.partnerIsFemale && !rival {
            c.hairStyle = .bun
            if self == .standard { c.accent = Color(hex: 0xC24B72); c.body = [Color(hex: 0xF07FA0), Color(hex: 0xC24B72)] }
        }
        return c
    }
    private func taniguchiBase(rival: Bool) -> OutfitColors {
        if rival { return OutfitColors(accent: YoseColor.kuroUrushi, body: [Color(hex: 0x5A504A), YoseColor.kuroUrushi],
                                       head: Color(hex: 0xFFDFC2), hair: Color(hex: 0x2E2838)) }
        if let g = garb?.tan { return g.colors(head: 0xFFDFC2, hair: 0x2E2838) }
        let p = palette.tan
        return OutfitColors(accent: Color(hex: p.0), body: [Color(hex: p.1), Color(hex: p.2)],
                            head: Color(hex: 0xFFDFC2), hair: Color(hex: 0x2E2838))
    }

    /// 従来の色（standard・黒紋付）。(accent, 胴の上, 胴の下) を俺・相方で
    private typealias Hex3 = (UInt, UInt, UInt)
    private var palette: (ore: Hex3, tan: Hex3) {
        switch self {
        case .kuromontsuki: return ((0x1E1916, 0x3A3532, 0x1E1916), (0x1E1916, 0x4A4440, 0x1E1916))
        default:            return ((0x2E55B0, 0x4A7BE8, 0x2E55B0), (0xB02318, 0xF0533E, 0xC22E1D))   // standard
        }
    }

    // MARK: M-1 の型（docs/costume_m1_spec_1202_v0.md §1）。名前・色はすべて仮・架空
    /// 1人分の服。suit=上着（上着なしなら胴）の色
    private struct Garb {
        var suit: UInt
        var shirt: UInt = 0xF4F2EE
        var neck: NeckKind = .none
        var neckHex: UInt = 0
        var vest: UInt? = nil
        var pattern: PatternKind = .none
        var patternHex: UInt = 0
        var jacket = true

        static func shade(_ h: UInt, _ f: Double) -> UInt {
            func ch(_ v: UInt) -> UInt { UInt(max(0, min(255, Double(v) * f))) }
            return (ch((h >> 16) & 0xFF) << 16) | (ch((h >> 8) & 0xFF) << 8) | ch(h & 0xFF)
        }
        func colors(head: UInt, hair: UInt) -> OutfitColors {
            let top = jacket ? suit : shirt
            let look = OutfitLook(shirt: Color(hex: shirt), neck: neck, neckColor: Color(hex: neckHex),
                                  vest: vest.map { Color(hex: $0) }, pattern: pattern,
                                  patternColor: Color(hex: patternHex), jacket: jacket)
            return OutfitColors(accent: Color(hex: neck == .none ? Garb.shade(top, 0.7) : neckHex),
                                body: [Color(hex: top), Color(hex: Garb.shade(top, 0.78))],
                                head: Color(hex: head), hair: Color(hex: hair), look: look)
        }
    }
    private static let navy: UInt = 0x2C447F, grey: UInt = 0x9096A0, brown: UInt = 0x8A5A3A, enjiHex: UInt = 0x7D221E
    private static let black: UInt = 0x2A2A2E, sky: UInt = 0x8EC5E8, pink: UInt = 0xF08AB0, tieNavy: UInt = 0x16224A

    private var garb: (ore: Garb, tan: Garb)? {
        typealias S = StageOutfit
        switch self {
        case .standard, .kuromontsuki: return nil
        case .kon:
            let g = Garb(suit: S.navy, neck: .tie, neckHex: S.tieNavy); return (g, g)
        case .gray:
            return (Garb(suit: S.grey, neck: .tie, neckHex: 0xE8C23A), Garb(suit: S.grey, neck: .tie, neckHex: 0x3E8A55))
        case .chakon:
            return (Garb(suit: S.brown, neck: .tie, neckHex: S.enjiHex), Garb(suit: S.navy, neck: .tie, neckHex: 0x6FB0DC))
        case .enji:
            let g = Garb(suit: S.enjiHex, neck: .tie, neckHex: S.tieNavy); return (g, g)
        case .kurozukume:
            let g = Garb(suit: S.black, shirt: 0x0E0E10); return (g, g)
        case .check:
            return (Garb(suit: S.sky, neck: .tie, neckHex: S.tieNavy),
                    Garb(suit: 0xC47A3C, neck: .tie, neckHex: S.enjiHex, pattern: .check, patternHex: 0x6A3A18))
        case .akaT:
            return (Garb(suit: 0xD8302A, shirt: 0xD8302A, jacket: false),
                    Garb(suit: 0xCDB894, neck: .tie, neckHex: 0x6B4A2E))
        case .shirosebiro:
            return (Garb(suit: 0xF2F0EA, shirt: 0xC0302A),
                    Garb(suit: S.navy, neck: .tie, neckHex: S.tieNavy))
        case .cardigan:
            return (Garb(suit: 0xC8B4E0),
                    Garb(suit: S.grey, neck: .tie, neckHex: S.tieNavy))
        case .momoBow:
            return (Garb(suit: S.pink, neck: .bow, neckHex: 0x1E1E22),
                    Garb(suit: S.brown, neck: .tie, neckHex: 0x4A2E1A))
        case .kinsuji:
            return (Garb(suit: 0x2E55B0, neck: .bow, neckHex: 0xC0302A, pattern: .stripe, patternHex: 0xC1A550),
                    Garb(suit: S.black, neck: .tie, neckHex: 0x0E0E10))
        case .momoVest:
            let g = Garb(suit: 0xF7D0DC, shirt: 0xF7D0DC, vest: S.pink, jacket: false); return (g, g)
        // 対戦相手の服（俺＝左の人・相方＝右の人）
        case .olive:
            return (Garb(suit: 0x7A7A3A, neck: .tie, neckHex: 0x3A3A20),
                    Garb(suit: S.enjiHex, neck: .tie, neckHex: 0x3A1010))
        case .furudokei:
            return (Garb(suit: 0x1B2B55, neck: .tie, neckHex: S.enjiHex),
                    Garb(suit: 0x8E929C))
        case .kadobeya:
            return (Garb(suit: 0x8A5A3A, neck: .tie, neckHex: 0x4A3020, vest: 0x6A4A2A),
                    Garb(suit: S.navy, neck: .tie, neckHex: 0x1B2B55))
        case .tehata:
            return (Garb(suit: 0xF4F2EE, neck: .tie, neckHex: 0xC8302A, jacket: false),
                    Garb(suit: 0xF4F2EE, neck: .tie, neckHex: 0x2E55B0, jacket: false))
        case .yoake:
            return (Garb(suit: 0xE0B63A, shirt: 0xC0302A),
                    Garb(suit: S.navy, neck: .tie, neckHex: 0x1B2B55))
        case .fuyujitaku:
            return (Garb(suit: 0x7A6248, pattern: .check, patternHex: 0x5A4632),
                    Garb(suit: 0x2A2A30, shirt: 0x1E1E24))
        case .hakka:
            return (Garb(suit: 0x5AB89A, shirt: 0x8ED8B8),
                    Garb(suit: 0xF4F2EE, vest: S.sky, jacket: false))
        case .akibin:
            return (Garb(suit: 0xF2F0EA, shirt: 0x1E1E24, neck: .tie, neckHex: 0xF2F0EA),
                    Garb(suit: 0x2A2A30, shirt: S.sky))
        case .circus:
            return (Garb(suit: 0xC8302A, neck: .bow, neckHex: 0x1E1E22, vest: 0xC8302A),
                    Garb(suit: 0x2A2A30))
        case .tomawari:
            return (Garb(suit: 0xE07A2A, shirt: 0x2A2A30),
                    Garb(suit: S.navy, neck: .tie, neckHex: 0x1B2B55, pattern: .stripe, patternHex: 0x5A6A9A))
        case .nijumaru:
            return (Garb(suit: 0xF4F2EE, neck: .bow, neckHex: 0xC8302A, vest: 0x1E1E24, jacket: false),
                    Garb(suit: 0xF08AB0))
        case .kandenchi:
            return (Garb(suit: 0xE0B63A, shirt: 0x1E1E24),
                    Garb(suit: 0x1E1E24, shirt: 0xE0B63A))
        // 第2弾
        case .koharu:
            let g = Garb(suit: 0x2A5A6A, neck: .tie, neckHex: 0xC8302A); return (g, g)
        case .hoshimi:
            return (Garb(suit: 0xF2F0EA, neck: .tie, neckHex: 0xE0B63A),
                    Garb(suit: 0x2A2A30, neck: .tie, neckHex: 0xE0B63A))
        case .mayoineko:
            return (Garb(suit: 0xF2F0EA, neck: .tie, neckHex: 0xE0B63A),
                    Garb(suit: 0xF4F2EE, jacket: false))
        case .uraki:
            return (Garb(suit: 0x5A3A2A, shirt: 0x5A3A2A, jacket: false),
                    Garb(suit: 0xCDB894, shirt: 0x5A3A2A))
        case .gabyou:
            return (Garb(suit: 0x1E1E24, shirt: 0xF3D75A),
                    Garb(suit: 0x2A2A30, neck: .tie, neckHex: 0x3A3A40))
        case .tenkiame:
            return (Garb(suit: 0x8E929C),
                    Garb(suit: 0xF2F0EA, neck: .bow, neckHex: 0x1E1E22))
        case .juusan:
            return (Garb(suit: 0xF2F0EA, shirt: 0xF2F0EA, jacket: false),
                    Garb(suit: 0x2A2A30, neck: .tie, neckHex: 0xC8302A))
        case .shiori:
            return (Garb(suit: 0xF08AB0, shirt: 0xF08AB0, jacket: false),
                    Garb(suit: S.navy, neck: .tie, neckHex: 0x1B2B55))
        case .konya:
            return (Garb(suit: S.enjiHex, neck: .tie, neckHex: 0x1B2B55),
                    Garb(suit: 0xF2F0EA, pattern: .aloha, patternHex: 0x7A9AC8))
        case .telephone:
            return (Garb(suit: 0xE07A2A, pattern: .dots, patternHex: 0x2A6A8A),
                    Garb(suit: 0x1B2B55, neck: .tie, neckHex: 0xC8302A, pattern: .stripe, patternHex: 0x5A6A9A))
        case .bandai:
            return (Garb(suit: 0x8E929C, shirt: 0x2A2A30),
                    Garb(suit: 0x2A3A2A, shirt: 0x2A3A2A, pattern: .aloha, patternHex: 0xE8C860, jacket: false))
        case .teishoku:
            return (Garb(suit: 0xE8A0B8, neck: .bow, neckHex: 0xC8302A, pattern: .check, patternHex: 0xB04A70),
                    Garb(suit: 0x2E55B0, neck: .tie, neckHex: 0x1B2B55))
        }
    }
}
