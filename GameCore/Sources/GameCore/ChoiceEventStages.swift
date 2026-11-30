// ChoiceEventStages.swift（tools/gen_stage_events.py の生成物＝手で編集しない）
// 週の出来事の「芸歴の時期」出し分け（docs/event_stages_design_1130_v0.md・オーナー決定 11/30）。
// 時期の札・年の範囲・前提（連作）・状態の帯・効果は全て【仮】。乱数は呼ばない（UI乱数の抽選側＝golden非対象）。

/// 芸歴の時期（若手＝1〜5年目／中堅＝6〜10年目／ベテラン＝11〜15年目。境目は GameConfig）
public enum CareerEra: Int, CaseIterable, Codable {
    case young, mid, veteran
    public static func of(year: Int, config: GameConfig = GameConfig()) -> CareerEra {
        if year >= config.careerEraVeteranStartYear { return .veteran }
        if year >= config.careerEraMidStartYear { return .mid }
        return .young
    }
}

/// 優勝の経歴への条件（N17〜N20・M1/M2）
public enum StageWinCondition { case any, never, just, lost, streak, long }

public struct StageEventSpec {
    public let eras: Set<CareerEra>
    public let yearMin: Int, yearMax: Int
    public let prereqAll: [ChoiceEventKind]      // 全部見た後にだけ出る（連作）
    public let prereqAny: [ChoiceEventKind]      // どれかを見た後にだけ出る
    public let prereqNone: [ChoiceEventKind]     // どれも見ていない時にだけ出る
    public let minFame: Double
    public let maxCompat: Double?
    public let needsLoss: Bool                   // 連敗1以上（負けた直後の話）
    public let win: StageWinCondition
}

extension ChoiceEventKind {
    /// 時期別の新規イベント（生成物）
    public var isStageEvent: Bool { stageSpec != nil }

    /// その時期の抽選にだけ入る（既存イベントは event_inventory_1130 §1 の判定・確定発火は全時期）
    public var eras: Set<CareerEra> {
        if let s = stageSpec { return s.eras }
        switch self {
        case .brokeDrinkingInvite: return [.young]
        case .senpaiMeishi: return [.young, .mid]
        case .peerFoldedChair: return [.young, .mid, .veteran]
        case .lineupTop: return [.young]
        case .greenroomSilentTen: return [.young]
        case .lastTrainReview: return [.young]
        case .luckyThirdLine: return [.young, .mid, .veteran]
        case .wroteOneTonight: return [.young, .mid, .veteran]
        case .photoShootOffer: return [.young, .mid, .veteran]
        case .kouhaiInvite: return [.young, .mid]
        case .senpaiAllNight: return [.young, .mid, .veteran]
        case .stageCrewChairs: return [.young]
        case .writerPostcards: return [.young, .mid]
        case .doukiJointLive: return [.young]
        case .baitoInventory: return [.young]
        case .homecomingCall: return [.young, .mid, .veteran]
        case .regularFanOranges: return [.young, .mid]
        case .officeTicketQuota: return [.young]
        case .summerFestivalGig: return [.young, .mid, .veteran]
        case .doukiOnTV: return [.young, .mid]
        case .theaterRenovation: return [.young, .mid]
        case .classmateInAudience: return [.young]
        case .partnerFever: return [.young, .mid, .veteran]
        case .lostNotebook: return [.young, .mid, .veteran]
        case .yearEndLive: return [.young, .mid, .veteran]
        default: return Set(CareerEra.allCases)
        }
    }

    public var stageSpec: StageEventSpec? {
        switch self {
        case .stageM1:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 10, prereqAll: [], prereqAny: [], prereqNone: [.stageM2, .stageM3, .stageM4, .stageM5], minFame: 20, maxCompat: nil, needsLoss: false, win: .never)
        case .stageM2:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 10, prereqAll: [.stageM1], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .never)
        case .stageM3:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 10, prereqAll: [.stageM1], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageM4:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 10, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 20, maxCompat: nil, needsLoss: false, win: .any)
        case .stageM5:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 10, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 20, maxCompat: nil, needsLoss: false, win: .any)
        case .stageM6:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 10, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageM7:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 10, prereqAll: [], prereqAny: [.stageM6, .stageM14], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageM8:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 10, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageM9:
            return StageEventSpec(eras: [.mid], yearMin: 7, yearMax: 10, prereqAll: [.kouhaiInvite], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageM10:
            return StageEventSpec(eras: [.mid], yearMin: 8, yearMax: 10, prereqAll: [.stageM9], prereqAny: [], prereqNone: [.stageS3], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageM13:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 10, prereqAll: [.stageM8], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageM11:
            return StageEventSpec(eras: [.mid], yearMin: 7, yearMax: 10, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageM12:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 10, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: true, win: .never)
        case .stageM14:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 10, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: true, win: .any)
        case .stageM15:
            return StageEventSpec(eras: [.mid], yearMin: 7, yearMax: 10, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageM16:
            return StageEventSpec(eras: [.mid], yearMin: 7, yearMax: 10, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageM17:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 10, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageM18:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 10, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: 10, needsLoss: false, win: .any)
        case .stageM19:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 10, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 20, maxCompat: nil, needsLoss: false, win: .any)
        case .stageM20:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 10, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageD1:
            return StageEventSpec(eras: [.young], yearMin: 1, yearMax: 3, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageD2:
            return StageEventSpec(eras: [.young], yearMin: 2, yearMax: 5, prereqAll: [.stageD1], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageD3:
            return StageEventSpec(eras: [.young], yearMin: 3, yearMax: 5, prereqAll: [.stageD2], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageD4:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 8, prereqAll: [.stageD3], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageD5:
            return StageEventSpec(eras: [.mid], yearMin: 7, yearMax: 10, prereqAll: [.stageD4], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageD6:
            return StageEventSpec(eras: [.mid], yearMin: 8, yearMax: 10, prereqAll: [.stageD5], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageD7:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 13, prereqAll: [.stageD6], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageD8:
            return StageEventSpec(eras: [.veteran], yearMin: 13, yearMax: 15, prereqAll: [.stageD7], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageS1:
            return StageEventSpec(eras: [.young], yearMin: 1, yearMax: 3, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageS2:
            return StageEventSpec(eras: [.young], yearMin: 2, yearMax: 5, prereqAll: [.stageS1], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageS3:
            return StageEventSpec(eras: [.mid], yearMin: 6, yearMax: 8, prereqAll: [.stageS2], prereqAny: [], prereqNone: [.stageM10], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageS4:
            return StageEventSpec(eras: [.mid], yearMin: 8, yearMax: 10, prereqAll: [], prereqAny: [.stageS3, .stageM10], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageS5:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 13, prereqAll: [.stageS4], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageS6:
            return StageEventSpec(eras: [.veteran], yearMin: 13, yearMax: 15, prereqAll: [.stageS5], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN1:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN2:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN3:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN4:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN5:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN6:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN7:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN8:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN9:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN10:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN11:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN12:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN13:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN14:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN15:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN16:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .any)
        case .stageN17:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .just)
        case .stageN18:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .lost)
        case .stageN19:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .streak)
        case .stageN20:
            return StageEventSpec(eras: [.veteran], yearMin: 11, yearMax: 15, prereqAll: [], prereqAny: [], prereqNone: [], minFame: 0, maxCompat: nil, needsLoss: false, win: .long)
        default: return nil
        }
    }
}

extension ChoiceEventTable {
    /// 時期別イベントの選択肢（効果は下書きの【仮】。お金が減る選択肢は所持金が足りる時だけ選べる）
    static func stageChoices(for kind: ChoiceEventKind) -> [ChoiceEventChoice] {
        switch kind {
        case .stageM1:
            return [
                ChoiceEventChoice(id: "A", effects: [.fame(1), .ability(.メンタル, -1), .stamina(-10)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.メンタル, 1), .stamina(-5)]),
            ]
        case .stageM2:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 2), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(10), .ability(.メンタル, -1)]),
            ]
        case .stageM3:
            return [
                ChoiceEventChoice(id: "A", effects: [.fame(1), .compat(-1)]),
                ChoiceEventChoice(id: "B", effects: [.compat(0), .stamina(5)]),
            ]
        case .stageM4:
            return [
                ChoiceEventChoice(id: "A", effects: [.fame(1), .stamina(-15)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(10), .ability(.メンタル, -1)]),
            ]
        case .stageM5:
            return [
                ChoiceEventChoice(id: "A", effects: [.money(15000), .stamina(-10)]),
                ChoiceEventChoice(id: "B", effects: [.fame(1), .stamina(-5)]),
            ]
        case .stageM6:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 2), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(5)]),
            ]
        case .stageM7:
            return [
                ChoiceEventChoice(id: "A", effects: [.money(-10000), .ability(.メンタル, 1)], gate: { $0.money >= 10000 }),
                ChoiceEventChoice(id: "B", effects: [.ability(.メンタル, -1), .compat(0)]),
            ]
        case .stageM8:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 2), .compat(-1)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.メンタル, 1)]),
            ]
        case .stageM9:
            return [
                ChoiceEventChoice(id: "A", effects: [.fame(1), .money(-5000)], gate: { $0.money >= 5000 }),
                ChoiceEventChoice(id: "B", effects: [.ability(.表現, 0), .stamina(-5)]),
            ]
        case .stageM10:
            return [
                ChoiceEventChoice(id: "A", effects: [.compat(0), .ability(.メンタル, 1), .stamina(-10)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(5), .ability(.メンタル, -1)]),
            ]
        case .stageM13:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 1), .money(-10000)], gate: { $0.money >= 10000 }),
                ChoiceEventChoice(id: "B", effects: [.stamina(5)]),
            ]
        case .stageM11:
            return [
                ChoiceEventChoice(id: "A", effects: [.fame(1), .stamina(-10)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.表現, 0), .stamina(-5)]),
            ]
        case .stageM12:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.発想, 0), .stamina(-10)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(10), .ability(.メンタル, 1)]),
            ]
        case .stageM14:
            return [
                ChoiceEventChoice(id: "A", effects: [.money(10000), .stamina(-10)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(5), .ability(.メンタル, 1)]),
            ]
        case .stageM15:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 1), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(5), .ability(.メンタル, -1)]),
            ]
        case .stageM16:
            return [
                ChoiceEventChoice(id: "A", effects: [.compat(0), .money(-10000)], gate: { $0.money >= 10000 }),
                ChoiceEventChoice(id: "B", effects: [.money(10000), .compat(-1)]),
            ]
        case .stageM17:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 2), .compat(-1)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(5), .ability(.メンタル, -1)]),
            ]
        case .stageM18:
            return [
                ChoiceEventChoice(id: "A", effects: [.compat(0), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(5), .compat(-1)]),
            ]
        case .stageM19:
            return [
                ChoiceEventChoice(id: "A", effects: [.fame(1), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.表現, 0), .stamina(-5)]),
            ]
        case .stageM20:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.表現, 0), .stamina(-10)]),
                ChoiceEventChoice(id: "B", effects: [.money(-10000), .ability(.メンタル, 1)], gate: { $0.money >= 10000 }),
            ]
        case .stageD1:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.発想, 0), .money(-3000)], gate: { $0.money >= 3000 }),
                ChoiceEventChoice(id: "B", effects: [.ability(.メンタル, 1), .stamina(-5)]),
            ]
        case .stageD2:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 1), .compat(0)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.表現, 0), .ability(.メンタル, -1), .stamina(-10)]),
            ]
        case .stageD3:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.発想, 0), .ability(.メンタル, -1), .stamina(-10)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.メンタル, 1), .stamina(5)]),
            ]
        case .stageD4:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 2), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.表現, 0), .ability(.メンタル, -1)]),
            ]
        case .stageD5:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.発想, 0), .ability(.メンタル, -1), .stamina(-10)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.メンタル, 1), .compat(0)]),
            ]
        case .stageD6:
            return [
                ChoiceEventChoice(id: "A", effects: [.fame(1), .ability(.メンタル, 1)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.発想, 0), .ability(.メンタル, 1), .stamina(-5)]),
            ]
        case .stageD7:
            return [
                ChoiceEventChoice(id: "A", effects: [.fame(2), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.compat(0), .ability(.メンタル, 1)]),
            ]
        case .stageD8:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 1), .ability(.センス, 0), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.表現, 0), .money(-3000)], gate: { $0.money >= 3000 }),
            ]
        case .stageS1:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 1), .stamina(-15)]),
                ChoiceEventChoice(id: "B", effects: [.fame(1), .stamina(-10)]),
            ]
        case .stageS2:
            return [
                ChoiceEventChoice(id: "A", effects: [.compat(0), .stamina(-10)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.メンタル, 1), .money(-3000)], gate: { $0.money >= 3000 }),
            ]
        case .stageS3:
            return [
                ChoiceEventChoice(id: "A", effects: [.fame(1), .compat(0), .stamina(-10)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.発想, 0), .ability(.メンタル, -1), .stamina(-10)]),
            ]
        case .stageS4:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 1), .compat(0)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.メンタル, 2), .money(-3000)], gate: { $0.money >= 3000 }),
            ]
        case .stageS5:
            return [
                ChoiceEventChoice(id: "A", effects: [.compat(0), .ability(.メンタル, 1)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.表現, 0), .ability(.メンタル, 1)]),
            ]
        case .stageS6:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.センス, 0), .fame(1), .stamina(-10)]),
                ChoiceEventChoice(id: "B", effects: [.compat(0), .stamina(5)]),
            ]
        case .stageN1:
            return [
                ChoiceEventChoice(id: "A", effects: [.fame(1), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(5), .ability(.メンタル, 1)]),
            ]
        case .stageN2:
            return [
                ChoiceEventChoice(id: "A", effects: [.money(10000), .stamina(-10), .fame(1)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(10)]),
            ]
        case .stageN3:
            return [
                ChoiceEventChoice(id: "A", effects: [.fame(1), .stamina(-10), .money(5000)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(5), .ability(.メンタル, -1)]),
            ]
        case .stageN4:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.発想, 0), .fame(1), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.メンタル, 1), .stamina(5)]),
            ]
        case .stageN5:
            return [
                ChoiceEventChoice(id: "A", effects: [.money(-10000), .compat(0)], gate: { $0.money >= 10000 }),
                ChoiceEventChoice(id: "B", effects: [.stamina(-10)]),
            ]
        case .stageN6:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 1), .stamina(-10)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(10), .ability(.メンタル, -1)]),
            ]
        case .stageN7:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 2), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(10), .ability(.メンタル, -1)]),
            ]
        case .stageN8:
            return [
                ChoiceEventChoice(id: "A", effects: [.money(10000), .compat(0), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.発想, 0)]),
            ]
        case .stageN9:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 2), .compat(0)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(5), .ability(.メンタル, 1)]),
            ]
        case .stageN10:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 1), .stamina(5)]),
                ChoiceEventChoice(id: "B", effects: [.fame(1)]),
            ]
        case .stageN11:
            return [
                ChoiceEventChoice(id: "A", effects: [.fame(1), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.メンタル, 1), .compat(0)]),
            ]
        case .stageN12:
            return [
                ChoiceEventChoice(id: "A", effects: [.fame(1), .stamina(-10)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(5)]),
            ]
        case .stageN13:
            return [
                ChoiceEventChoice(id: "A", effects: [.money(-10000), .ability(.メンタル, 1), .compat(0)], gate: { $0.money >= 10000 }),
                ChoiceEventChoice(id: "B", effects: [.stamina(5)]),
            ]
        case .stageN14:
            return [
                ChoiceEventChoice(id: "A", effects: [.fame(1), .ability(.メンタル, 1), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(5)]),
            ]
        case .stageN15:
            return [
                ChoiceEventChoice(id: "A", effects: [.money(10000), .fame(1), .stamina(-10)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.メンタル, 1), .stamina(5)]),
            ]
        case .stageN16:
            return [
                ChoiceEventChoice(id: "A", effects: [.compat(0), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.メンタル, 1), .stamina(5)]),
            ]
        case .stageN17:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.発想, 0), .stamina(-10), .compat(0)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.メンタル, 1), .stamina(5)]),
            ]
        case .stageN18:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.メンタル, 1), .stamina(-10), .ability(.発想, 0)]),
                ChoiceEventChoice(id: "B", effects: [.stamina(10), .ability(.メンタル, 1)]),
            ]
        case .stageN19:
            return [
                ChoiceEventChoice(id: "A", effects: [.ability(.発想, 0), .stamina(-10), .compat(0)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.メンタル, 1), .stamina(5)]),
            ]
        case .stageN20:
            return [
                ChoiceEventChoice(id: "A", effects: [.compat(0), .ability(.メンタル, 1), .stamina(-5)]),
                ChoiceEventChoice(id: "B", effects: [.ability(.メンタル, 1), .compat(-1)]),
            ]
        default: return []
        }
    }

    /// 時期・年の範囲・連作の前提・状態の帯（純関数）。既存イベントは時期の札だけを見る。
    /// fired=発火済み集合／lossStreak=連敗数／winYears=優勝した年の一覧（キャリア内）
    public static func stageFireable(_ kind: ChoiceEventKind, year: Int, state: GameState, fired: Set<ChoiceEventKind>,
                                     lossStreak: Int, winYears: [Int], config: GameConfig) -> Bool {
        guard kind.eras.contains(CareerEra.of(year: year, config: config)) else { return false }
        guard let s = kind.stageSpec else { return true }
        guard year >= s.yearMin, year <= s.yearMax else { return false }
        if !s.prereqAll.allSatisfy({ fired.contains($0) }) { return false }
        if !s.prereqAny.isEmpty, !s.prereqAny.contains(where: { fired.contains($0) }) { return false }
        if s.prereqNone.contains(where: { fired.contains($0) }) { return false }
        if state.fame < s.minFame { return false }
        if let c = s.maxCompat, state.compat > c { return false }
        if s.needsLoss, lossStreak < 1 { return false }
        let won = winYears.filter { $0 <= year }
        switch s.win {
        case .any: return true
        case .never: return won.isEmpty
        case .just: return won.contains(year - 1) && !won.contains(year - 2)          // 優勝した翌年（初めての年）
        case .lost: return won.contains(year - 2) && !won.contains(year - 1)           // 王座を失った翌年
        case .streak: return won.contains(year - 1) && won.contains(year - 2)          // 連覇中
        case .long: return !won.isEmpty && !won.contains(year - 1) && !won.contains(year - 2)  // 上の3つに当たらない（優勝から3年以上）
        }
    }

    /// 時期別イベントの全種（テスト用）
    public static let stageEventKinds: [ChoiceEventKind] = [.stageM1, .stageM2, .stageM3, .stageM4, .stageM5, .stageM6, .stageM7, .stageM8, .stageM9, .stageM10, .stageM13, .stageM11, .stageM12, .stageM14, .stageM15, .stageM16, .stageM17, .stageM18, .stageM19, .stageM20, .stageD1, .stageD2, .stageD3, .stageD4, .stageD5, .stageD6, .stageD7, .stageD8, .stageS1, .stageS2, .stageS3, .stageS4, .stageS5, .stageS6, .stageN1, .stageN2, .stageN3, .stageN4, .stageN5, .stageN6, .stageN7, .stageN8, .stageN9, .stageN10, .stageN11, .stageN12, .stageN13, .stageN14, .stageN15, .stageN16, .stageN17, .stageN18, .stageN19, .stageN20]
}
