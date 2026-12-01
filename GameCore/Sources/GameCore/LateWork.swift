// LateWork.swift
// 劇場の出番・営業・単独ライブ・ネタ番組（設計: docs/work_late_design_1130_v0.md・全て【仮】）。
//
// ★規律A：このファイルの関数は本編の乱数（WeekRunner.rng）を一切引かない・GameEngine の式を変えない。
//   抽選が要る所（劇場バトルの運・営業の追加・ネタ番組の声）は呼び出し側が渡す別の乱数（アプリは年週から決まる別シード）で引く。
//   効果は EventEffect（既存の applyEventEffect＝applyJob/applyOffer と同じ「足し引き＋clamp」）に落として WeekRunner.resolveEffects へ渡す。
//   状態は GameState の Optional（theater*/solo*/tvKanmuri）＝旧セーブは nil＝今と同一。gen_golden はこれらを一切呼ばない＝golden 不変。
// 数値は全てここ（LateWorkTuning）の一か所。tools/exp_late_work_1130_v0.py が同じ値で再現する（実測用の鏡像）。

/// 数値の一か所（【仮】）
public enum LateWorkTuning {
    // --- 劇場の段（v1・2026-12-01：docs/work_late_design_1130_v0.md §v1・調査 docs/theater_ladder_research_1201_v0.md） ---
    // 0=所属外（入門オーディション）→1=入門を抜けた（昇格バトル）→2=若手劇場の若手ランク（〜8年目）→3=上位ランク（9〜10年目）→4=別の劇場（11年目〜）
    /// 入門オーディション・昇格バトル・入れ替え戦の間隔（週）＝2か月に1回
    public static let battleIntervalWeeks = 8
    /// 若手劇場の最終年（11年目から別の劇場）
    public static let youngTheaterLastYear = 10
    /// 上位ランクに上がる年（9年目から）
    public static let upperRankFromYear = 9
    /// 昇格バトルで好成績を取る通算回数（これでメンバー入り）
    public static let goodNeeded = 3
    /// 好成績を取った後に入れ替え戦で負けた時、戻る好成績の数
    public static let goodAfterDemote = 2
    /// バトルの点＝ネタの完成度(上位2本の平均)×w1＋(表現と華の平均を100点満点にして)×w2＋知名度×w3＋前年の大会の加点＋運
    public static let battlePolishW = 0.40
    public static let battleAbilityW = 0.35
    public static let battleFameW = 0.15
    /// 前年のGPで通過した回戦数×この点（大会の成績は少しだけ加点・比例しない＝上限つき）
    public static let battleGPBonusPerRound = 1.0
    public static let battleGPBonusCap = 4.0
    /// 運の幅（±）
    public static let battleLuck = 6.0
    /// 入門オーディション：1次の通過線・2次の合格線
    public static let auditionFirstLine = 14.0
    public static let auditionSecondLine = 24.0
    /// 昇格バトル：好成績の線／不振（これ未満）
    public static let battleGoodLine = 32.0
    public static let battlePoorLine = 22.0
    /// 入れ替え戦：これ未満で若手劇場から出る（昇格バトルの組に戻る）
    public static let swapDemoteLine = 24.0
    // --- 劇場の出番（自由週のカード） ---
    public static let slotRegularMoney = 3_000
    public static let slotRegularFame = 0.8
    public static let slotRegularStamina = -8.0
    public static let slotRegularPolish = 1.5
    public static let slotUpperMoney = 4_000
    public static let slotUpperFame = 1.0
    public static let slotUpperStamina = -9.0
    public static let slotUpperPolish = 1.7
    public static let slotHonMoney = 5_000
    public static let slotHonFame = 1.2
    public static let slotHonVeteranFame = 1.6
    public static let slotHonStamina = -10.0
    public static let slotHonPolish = 2.0
    /// 寄席の出番順（年1回・本劇場・この週以降の自由週に出る）：知名度の線で 中盤／中トリ／トリ
    public static let highlightFromWeek = 36
    public static let highlightMidFame = 45.0   // これ未満＝中盤
    public static let highlightTopFame = 70.0   // これ以上＝トリ
    public static let highlightMoney = [8_000, 15_000, 30_000]
    public static let highlightFame = [2.0, 3.0, 4.0]
    // --- 営業の出やすさ（本編の抽選でオファーが無かった自由週に、別抽選で営業を足す） ---
    public static let eigyoBase = 0.02
    public static let eigyoFameW = 0.0006
    public static let eigyoRank = [0.0, 0.005, 0.015, 0.02, 0.03]   // 劇場の段（所属外/入門後/若手/上位/別の劇場）
    public static let eigyoYearW = 0.0015                   // ベテランほど多い（年×）
    public static let eigyoCap = 0.10
    // --- 単独ライブ ---
    public static let soloFromYear = 6
    public static let soloPrepWeeks = 4
    public static let soloNeedNetas = 2
    public static let soloLastDecideWeek = 40
    public static let soloShare = 0.3
    public static let soloStamina = -25.0
    public static let soloPolish = 1.5
    public static let soloFill0 = 0.30
    public static let soloFillFameW = 0.015
    public static let soloFillPolishW = 0.005
    public static let soloFameGain = 0.8   // ×(段+1)×(0.5+客入り)
    public struct Venue { public let name: String; public let minFame: Double; public let cap: Int; public let rent: Int; public let price: Int }
    public static let venues: [Venue] = [
        Venue(name: "小劇場", minFame: 0, cap: 80, rent: 20_000, price: 2_000),
        Venue(name: "中劇場", minFame: 25, cap: 250, rent: 80_000, price: 2_500),
        Venue(name: "ホール", minFame: 45, cap: 700, rent: 250_000, price: 3_000),
        Venue(name: "大ホール", minFame: 65, cap: 1_500, rent: 600_000, price: 3_500),
    ]
    // --- ネタ番組 ---
    public static let tvMinFame = 10.0
    public static let tvPolishFrom = 40.0
    public static let tvPolishW = 0.0015
    public static let tvCap = 0.06
    public static let tvMoney = 160_000
    public static let tvFame = 3.0
    public static let tvStamina = -15.0
    public static let tvPolish = 1.0
    /// 冠番組の話（知名度がこの線以上で一度だけ）
    public static let kanmuriFame = 60.0
    public static let kanmuriMoney = 400_000
    public static let kanmuriFameGain = 6.0
}

/// 自由週の「劇場・単独・ネタ番組」の行動
public enum LateAction: Equatable {
    case theater(highlight: Bool)   // 劇場の出番（highlight＝寄席の出番順の見せ場）
    case soloDecide(venue: Int)     // 単独ライブを決める（この週は打ち合わせだけで終わる＝能力も体力も動かない）
    case soloShow                   // 単独ライブの本番
    case tv(kanmuri: Bool)          // ネタ番組（kanmuri＝冠番組の話）
}

/// 行動の中身（画面の文・効果）
public struct LatePlan {
    public let effects: [EventEffect]
    public let polish: Double
    public let title: String
    public let lines: [String]
}

/// 劇場バトルの結果
public struct TheaterBattleResult {
    public enum Kind {
        case entryPassed, entryFirstOnly, entryMissed      // 入門オーディション（2次合格／1次だけ／1次で落ちた）
        case battleGood, battleFair, battlePoor, joined    // 昇格バトル（好成績／ふつう／不振／3回目の好成績でメンバー入り）
        case swapKept, swapDemoted                         // 若手劇場の入れ替え戦
    }
    public let kind: Kind
    public let score: Double
    public let before: Int
    public let after: Int
    /// 昇格バトルでの好成績の通算（この結果の後）
    public let good: Int
}

/// 年の切り替えで起きる段の移動
public enum TheaterMove { case upper, main }

public enum LateWork {

    // MARK: 共通

    public static func absWeek(year: Int, week: Int, config: GameConfig) -> Int { (year - 1) * config.weeks + week }

    /// 年週から決まる別乱数（本編・UI乱数のどちらも消費しない＝セーブ不要・再開しても同じ）
    public static func rng(seed: UInt64, year: Int, week: Int, salt: UInt64) -> SplitMix64 {
        SplitMix64(seed: seed &+ UInt64(year * 1000 + week) &* 0xD1B5_4A32_D192_ED03 &+ salt &* 0x9E37_79B9_7F4A_7C15)
    }

    /// ネタの完成度（上位 n 本の平均・持ちネタが足りなければある分）。0 本なら 0
    public static func topPolish(_ s: GameState, n: Int = 2) -> Double {
        let top = s.netas.map(\.polish).sorted(by: >).prefix(n)
        return top.isEmpty ? 0 : top.reduce(0, +) / Double(top.count)
    }

    /// 選択中（無ければ完成度が最高）のネタを少し熟成させる。乱数なし
    public static func polishBest(_ s: inout GameState, gain: Double) {
        guard gain > 0, !s.netas.isEmpty else { return }
        let idx = s.netas.firstIndex { $0.id == s.selectedNetaID }
            ?? s.netas.indices.max { s.netas[$0].polish < s.netas[$1].polish }!
        s.netas[idx].polish = min(100, s.netas[idx].polish + gain)
    }

    public static func rank(_ s: GameState) -> Int { s.theaterRank ?? 0 }

    // MARK: 劇場のメンバー

    public static func rankName(_ r: Int) -> String {
        switch r { case 1: return "昇格バトル組"; case 2: return "若手ランク"; case 3: return "上位ランク"; case 4: return "別の劇場"; default: return "所属外" }
    }
    /// 劇場の名前（架空）
    public static let youngTheaterName = "あおば座"
    public static let mainTheaterName = "金華亭"

    /// バトルの点（運の前）。前年のGPで通過した回戦数（lastGPRounds）を少しだけ加点
    public static func battleBase(_ s: GameState, config: GameConfig, lastGPRounds: Int) -> Double {
        let ab = (s[.表現] + s[.華]) / 2 / config.abilityCap * 100
        let gp = min(LateWorkTuning.battleGPBonusCap, Double(max(0, lastGPRounds)) * LateWorkTuning.battleGPBonusPerRound)
        return topPolish(s) * LateWorkTuning.battlePolishW + ab * LateWorkTuning.battleAbilityW
            + s.fame * LateWorkTuning.battleFameW + gp
    }

    /// 年の切り替えによる移動（冪等）：9年目から上位ランク／11年目から別の劇場（上位ランクだった人は veteran）。動いたら返す
    @discardableResult
    public static func advanceByYear(_ s: inout GameState, year: Int) -> TheaterMove? {
        let r = rank(s)
        if year > LateWorkTuning.youngTheaterLastYear, r == 2 || r == 3 {
            s.theaterVeteran = r == 3
            s.theaterRank = 4
            return .main
        }
        if year >= LateWorkTuning.upperRankFromYear, year <= LateWorkTuning.youngTheaterLastYear, r == 2 {
            s.theaterRank = 3
            return .upper
        }
        return nil
    }

    /// 入門オーディション・昇格バトル・入れ替え戦が今週の頭にあるか（若手劇場の間だけ・通算週が次の日に届いたら）
    public static func battleDue(_ s: GameState, year: Int, week: Int, config: GameConfig) -> Bool {
        guard year <= LateWorkTuning.youngTheaterLastYear, rank(s) < 4 else { return false }
        return absWeek(year: year, week: week, config: config) >= (s.theaterNextBattle ?? LateWorkTuning.battleIntervalWeeks)
    }

    /// 2か月に1回の催しを1回行う（乱数は渡された別乱数から。入門は1次・2次で2回、他は1回）。次は8週後
    public static func runBattle<R: RandomSource>(_ s: inout GameState, year: Int, week: Int, config: GameConfig,
                                                  lastGPRounds: Int, rng: inout R) -> TheaterBattleResult {
        let T = LateWorkTuning.self
        let before = rank(s)
        let base = battleBase(s, config: config, lastGPRounds: lastGPRounds)
        func roll() -> Double { base + (rng.nextUniform() * 2 - 1) * T.battleLuck }
        var after = before
        var score = 0.0
        var good = s.theaterGood ?? 0
        let kind: TheaterBattleResult.Kind
        switch before {
        case 0:
            score = roll()
            if score < T.auditionFirstLine { kind = .entryMissed }
            else {
                let second = roll()
                score = second
                if second >= T.auditionSecondLine { after = 1; kind = .entryPassed } else { kind = .entryFirstOnly }
            }
        case 1:
            score = roll()
            if score >= T.battleGoodLine {
                good += 1
                if good >= T.goodNeeded { after = 2; kind = .joined } else { kind = .battleGood }
            } else { kind = score < T.battlePoorLine ? .battlePoor : .battleFair }
        default:
            score = roll()
            if score < T.swapDemoteLine { after = 1; good = T.goodAfterDemote; kind = .swapDemoted } else { kind = .swapKept }
        }
        s.theaterRank = after
        s.theaterGood = good
        s.theaterNextBattle = absWeek(year: year, week: week, config: config) + T.battleIntervalWeeks
        return TheaterBattleResult(kind: kind, score: score, before: before, after: after, good: good)
    }

    /// 劇場の出番に立てるか（若手劇場のメンバー以上）
    public static func slotAvailable(_ s: GameState) -> Bool { rank(s) >= 2 }

    /// 劇場の名前（段に応じて）
    public static func theaterName(_ s: GameState) -> String { rank(s) >= 4 ? mainTheaterName : youngTheaterName }

    /// 今週が出番順の見せ場か（別の劇場・年1回・後半の自由週）
    public static func isHighlightWeek(_ s: GameState, year: Int, week: Int) -> Bool {
        rank(s) >= 4 && s.theaterHighlightYear != year && week >= LateWorkTuning.highlightFromWeek
    }

    /// 出番順の名前（知名度の線）：0＝中盤／1＝中トリ／2＝トリ
    public static func highlightTier(_ s: GameState) -> Int {
        s.fame < LateWorkTuning.highlightMidFame ? 0 : (s.fame < LateWorkTuning.highlightTopFame ? 1 : 2)
    }
    public static let highlightNames = ["中盤", "中トリ", "トリ"]

    public static func theaterPlan(_ s: GameState, highlight: Bool) -> LatePlan {
        let T = LateWorkTuning.self
        if highlight {
            let i = highlightTier(s)
            return LatePlan(effects: [.money(T.highlightMoney[i]), .fame(T.highlightFame[i]), .stamina(T.slotHonStamina)],
                            polish: T.slotHonPolish, title: "寄席の出番",
                            lines: ["\(mainTheaterName)の出番順は\(highlightNames[i])。", i == 2 ? "最後を任された。客席が静かに待っている。" : "出番順をもらった日は、いつもより客席が近い。"])
        }
        if rank(s) >= 4 {
            return LatePlan(effects: [.money(T.slotHonMoney), .fame(s.theaterVeteran == true ? T.slotHonVeteranFame : T.slotHonFame), .stamina(T.slotHonStamina)],
                            polish: T.slotHonPolish, title: "劇場の出番", lines: ["\(mainTheaterName)の出番に立った。"])
        }
        if rank(s) == 3 {
            return LatePlan(effects: [.money(T.slotUpperMoney), .fame(T.slotUpperFame), .stamina(T.slotUpperStamina)],
                            polish: T.slotUpperPolish, title: "劇場の出番", lines: ["\(youngTheaterName)の出番に立った。上位ランクの枠だ。"])
        }
        return LatePlan(effects: [.money(T.slotRegularMoney), .fame(T.slotRegularFame), .stamina(T.slotRegularStamina)],
                        polish: T.slotRegularPolish, title: "劇場の出番", lines: ["\(youngTheaterName)の出番に立った。"])
    }

    // MARK: 営業

    /// 本編の抽選でオファーが無かった自由週に、営業を足す確率（劇場の段と知名度とベテランで上がる）
    public static func eigyoChance(_ s: GameState, year: Int) -> Double {
        let T = LateWorkTuning.self
        let p = T.eigyoBase + s.fame * T.eigyoFameW + T.eigyoRank[min(4, rank(s))] + Double(year) * T.eigyoYearW
        return min(T.eigyoCap, p)
    }

    public static func eigyoOffer(config: GameConfig) -> OfferSpec? { config.offersNamed.first { $0.name == "営業" } }

    // MARK: 単独ライブ

    public static func soloEligible(_ s: GameState, year: Int, week: Int) -> Bool {
        year >= LateWorkTuning.soloFromYear && s.soloDoneYear != year && s.soloPlanYear != year
            && s.netas.count >= LateWorkTuning.soloNeedNetas && week <= LateWorkTuning.soloLastDecideWeek
    }
    public static func soloReady(_ s: GameState, year: Int) -> Bool {
        s.soloPlanYear == year && (s.soloPrep ?? 0) >= LateWorkTuning.soloPrepWeeks
    }
    public static func soloPreparing(_ s: GameState, year: Int) -> Bool {
        s.soloPlanYear == year && (s.soloPrep ?? 0) < LateWorkTuning.soloPrepWeeks
    }
    /// 選べる会場の段（知名度が最低線以上）
    public static func venueUnlocked(_ s: GameState, tier: Int) -> Bool {
        LateWorkTuning.venues.indices.contains(tier) && s.fame >= LateWorkTuning.venues[tier].minFame
    }
    public static func soloDecide(_ s: inout GameState, venue: Int, year: Int) {
        s.soloPlanYear = year; s.soloVenue = venue; s.soloPrep = 0
    }
    /// 稽古を1回済ませた（準備が進む）
    public static func soloPrepTick(_ s: inout GameState, year: Int) {
        guard s.soloPlanYear == year, (s.soloPrep ?? 0) < LateWorkTuning.soloPrepWeeks else { return }
        s.soloPrep = (s.soloPrep ?? 0) + 1
    }
    /// 年が替わって、準備のまま終わった計画は流れる
    public static func soloExpire(_ s: inout GameState, year: Int) {
        if let y = s.soloPlanYear, y < year { s.soloPlanYear = nil; s.soloVenue = nil; s.soloPrep = nil }
    }

    /// 客入りの割合（0.1〜1）：会場の最低線からの知名度と、ネタの完成度
    public static func soloFill(_ s: GameState, tier: Int) -> Double {
        let T = LateWorkTuning.self
        let v = T.venues[tier]
        return min(1, max(0.1, T.soloFill0 + (s.fame - v.minFame) * T.soloFillFameW + (topPolish(s) - 50) * T.soloFillPolishW))
    }
    /// 取り分（お金）。赤字もある
    public static func soloProfit(_ s: GameState, tier: Int) -> (audience: Int, profit: Int) {
        let v = LateWorkTuning.venues[tier]
        let aud = Int((Double(v.cap) * soloFill(s, tier: tier)).rounded())
        let take = Int((Double(aud * v.price) * LateWorkTuning.soloShare).rounded())
        return (aud, take - v.rent)
    }

    public static func soloPlan(_ s: GameState) -> LatePlan {
        let T = LateWorkTuning.self
        let tier = min(T.venues.count - 1, max(0, s.soloVenue ?? 0))
        let r = soloProfit(s, tier: tier)
        let fill = soloFill(s, tier: tier)
        let fame = T.soloFameGain * Double(tier + 1) * (0.5 + fill)
        let v = T.venues[tier]
        let note = fill >= 0.75 ? "客席は埋まった。" : (fill >= 0.45 ? "客席は半分ほど埋まった。" : "客席は寂しかった。")
        return LatePlan(effects: [.money(r.profit), .fame(fame), .stamina(T.soloStamina)], polish: T.soloPolish, title: "単独ライブ",
                        lines: ["\(v.name)で単独ライブ。客は\(r.audience)人。", note])
    }

    // MARK: ネタ番組

    /// ネタ番組に呼ばれる確率（ネタの完成度で）。知名度が低すぎる・持ちネタが無い時は 0
    public static func tvChance(_ s: GameState) -> Double {
        let T = LateWorkTuning.self
        guard s.fame >= T.tvMinFame, let best = s.netas.map(\.polish).max() else { return 0 }
        return min(T.tvCap, max(0, (best - T.tvPolishFrom) * T.tvPolishW))
    }
    public static func kanmuriAvailable(_ s: GameState) -> Bool { s.tvKanmuri != true && s.fame >= LateWorkTuning.kanmuriFame }

    public static func tvPlan(_ s: GameState, kanmuri: Bool) -> LatePlan {
        let T = LateWorkTuning.self
        if kanmuri {
            return LatePlan(effects: [.money(T.kanmuriMoney), .fame(T.kanmuriFameGain), .stamina(T.tvStamina)], polish: T.tvPolish,
                            title: "冠番組", lines: ["自分たちの名前がついた番組が決まった。", "最初の収録を終えた。"])
        }
        return LatePlan(effects: [.money(T.tvMoney), .fame(T.tvFame), .stamina(T.tvStamina)], polish: T.tvPolish,
                        title: "ネタ番組", lines: ["ネタ番組に呼ばれた。", "持ちネタを披露して、スタジオが沸いた。"])
    }

    // MARK: 行動の解決

    public static func plan(_ a: LateAction, state s: GameState) -> LatePlan? {
        switch a {
        case .theater(let h): return theaterPlan(s, highlight: h)
        case .soloShow: return soloPlan(s)
        case .tv(let k): return tvPlan(s, kanmuri: k)
        case .soloDecide(let v):
            let name = LateWorkTuning.venues[min(3, max(0, v))].name
            return LatePlan(effects: [], polish: 0, title: "単独ライブ", lines: ["\(name)に決めた。", "稽古を\(LateWorkTuning.soloPrepWeeks)回して、本番に備える。"])
        }
    }

    /// 行動を済ませた後の印（年1回の印・冠・通算回数）。runner.mutateLate から呼ぶ。乱数なし
    public static func markDone(_ a: LateAction, _ s: inout GameState, year: Int) {
        switch a {
        case .theater(let h):
            s.theaterAppearances = (s.theaterAppearances ?? 0) + 1
            if h { s.theaterHighlightYear = year }
        case .soloShow:
            s.soloDoneYear = year; s.soloCount = (s.soloCount ?? 0) + 1
            s.soloPlanYear = nil; s.soloVenue = nil; s.soloPrep = nil
        case .tv(let k):
            if k { s.tvKanmuri = true } else { s.tvAppearances = (s.tvAppearances ?? 0) + 1 }
        case .soloDecide(let v): soloDecide(&s, venue: v, year: year)
        }
    }
}
