// GachaState.swift
// 衣装ガチャの純ロジック（抽選・被り→かけら・天井・ログインボーナス）。数値はすべて【仮】（docs/costume_gacha_v0.md §2）。
// 乱数は引数で渡す（アプリは SystemRandomNumberGenerator・テストは固定列）。GameCore の乱数とは完全に別＝本編の乱数消費を変えない。
// 提供割合ページ（GachaRatesView）は下の GachaCatalog の表から生成する＝表示と実際の割合がずれない。

import Foundation

enum OutfitRarity: Int, CaseIterable {
    case iro, gara, tokubetsu

    var label: String { ["色替え", "柄", "特別"][rawValue] }
    /// 段ごとの提供割合（%・合計100）【仮】
    var tierPercent: Int { [60, 30, 10][rawValue] }
    /// 被りでもらえるかけら【仮】
    var shardGain: Int { [1, 2, 5][rawValue] }
    /// かけら交換に要る数【仮】
    var shardCost: Int { [10, 20, 40][rawValue] }
}

enum GachaCatalog {
    static let pityGoal = 40          // 天井ポイントの交換ライン【仮】
    static let loginGoal = 7          // ログインの札がこの枚数で無料1回【仮】
    static let price1 = 100           // 円【仮】
    static let price10 = 1000

    /// ガチャの対象の衣装（12着）
    static var pool: [StageOutfit] { StageOutfit.allCases.filter { $0.rarity != nil } }
    static func items(_ r: OutfitRarity) -> [StageOutfit] { StageOutfit.allCases.filter { $0.rarity == r } }

    /// 1着あたりの提供割合（%）。段の割合 ÷ その段の着数（段内は均等）
    static func percent(of o: StageOutfit) -> Double {
        guard let r = o.rarity else { return 0 }
        return Double(r.tierPercent) / Double(items(r).count)
    }
    /// 表示用：小数第3位以下を切り捨てて「12.00%」の形に（切り上げると合計が100%を超えるため）
    static func display(_ p: Double) -> String { String(format: "%.2f%%", (p * 100).rounded(.down) / 100) }
    /// 割合の版（変えるときは上げて告知・docs/release/gacha_rates_page.md）
    static let rateVersion = 1
}

struct PullResult: Equatable {
    let outfit: StageOutfit
    let isNew: Bool
    let shardsGained: Int
}

/// 購入と同時に引いた1回分の結果（取引IDごとに保存＝落ちた後の再表示と二重抽選の防止に使う）
struct PaidPull: Codable, Equatable {
    let outfit: String
    let isNew: Bool
    let shards: Int
    init(_ r: PullResult) { outfit = r.outfit.rawValue; isNew = r.isNew; shards = r.shardsGained }
    var result: PullResult? { StageOutfit(rawValue: outfit).map { PullResult(outfit: $0, isNew: isNew, shardsGained: shards) } }
}

struct GachaState: Codable, Equatable {
    var owned: Set<String> = []        // ガチャで出た衣装（standard/黒紋付は含めない）
    var freeTickets = 1                // 無料の回数（新規は「はじめての1回」分の1回を最初から持つ。以後はログインボーナスで貯まる）
    var ledger: [String: Int] = [:]    // 購入の台帳：取引ID→付与した回数（合流は和集合＝別端末の購入が消えない・同じIDは二重に付かない）。旧データの分は固定ID "legacy" 1件
    static let legacyID = "legacy"
    /// 購入と同時に引いた結果：取引ID→出た衣装（有料の券は残高にしない＝買ったその場で引く。11/30 オーナー決定）。合流は和集合
    var instant: [String: [PaidPull]] = [:]
    /// 引いたが、まだ画面で見せていない取引ID（落ちた直後の再起動で結果を出す用）。端末ごとの値＝合流では自分の側だけ採る
    var unseen: Set<String> = []
    var paidCredited: Int { ledger.values.reduce(0, +) }   // 付与の累計＝台帳の合計
    var paidOpened = 0                 // 購入分を開封（回した）回数の累計（増えるだけ）
    /// 旧版で買って未開封のまま残っている回数（即時抽選の取引は含めない）＝付与−開封。新しい購入では常に0（起動時に自動で開ける）。代入はテスト・移行用
    var paidPending: Int {
        get { max(0, ledger.filter { instant[$0.key] == nil }.values.reduce(0, +) - paidOpened) }
        set {   // テスト・移行用：未開封が newValue になるよう、固定IDの行で合わせる
            let others = ledger.filter { $0.key != "_set" && instant[$0.key] == nil }.values.reduce(0, +)
            ledger["_set"] = max(0, paidOpened + max(0, newValue) - others)
        }
    }
    var shards = 0
    var pity = 0
    var totalPulls = 0
    var loginStamps = 0
    var lastLoginDay = ""              // yyyy-MM-dd（端末の日付）

    init() {}
    private enum CodingKeys: String, CodingKey {
        case owned, instant, unseen, freeTickets, paidPending, paidCredited, paidOpened, ledger, shards, pity, totalPulls, loginStamps, lastLoginDay, creditedTx
    }
    func encode(to e: Encoder) throws {
        var c = e.container(keyedBy: CodingKeys.self)
        try c.encode(owned, forKey: .owned); try c.encode(freeTickets, forKey: .freeTickets)
        try c.encode(ledger, forKey: .ledger); try c.encode(instant, forKey: .instant); try c.encode(unseen, forKey: .unseen); try c.encode(paidOpened, forKey: .paidOpened)
        try c.encode(shards, forKey: .shards); try c.encode(pity, forKey: .pity); try c.encode(totalPulls, forKey: .totalPulls)
        try c.encode(loginStamps, forKey: .loginStamps); try c.encode(lastLoginDay, forKey: .lastLoginDay)
    }
    init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self)
        owned = try c.decodeIfPresent(Set<String>.self, forKey: .owned) ?? []
        freeTickets = try c.decodeIfPresent(Int.self, forKey: .freeTickets) ?? 1
        shards = try c.decodeIfPresent(Int.self, forKey: .shards) ?? 0
        pity = try c.decodeIfPresent(Int.self, forKey: .pity) ?? 0
        totalPulls = try c.decodeIfPresent(Int.self, forKey: .totalPulls) ?? 0
        loginStamps = try c.decodeIfPresent(Int.self, forKey: .loginStamps) ?? 0
        lastLoginDay = try c.decodeIfPresent(String.self, forKey: .lastLoginDay) ?? ""
        paidOpened = try c.decodeIfPresent(Int.self, forKey: .paidOpened) ?? 0
        instant = try c.decodeIfPresent([String: [PaidPull]].self, forKey: .instant) ?? [:]
        unseen = try c.decodeIfPresent(Set<String>.self, forKey: .unseen) ?? []
        if let l = try c.decodeIfPresent([String: Int].self, forKey: .ledger) {
            ledger = l
        } else {   // 旧形式：未開封の数（または付与の累計）と取引IDの一覧 → 台帳へ（旧の分は固定ID 1件）
            let n = try c.decodeIfPresent(Int.self, forKey: .paidCredited) ?? c.decodeIfPresent(Int.self, forKey: .paidPending) ?? 0
            if n > 0 { ledger[Self.legacyID] = n }
            for t in try c.decodeIfPresent([String].self, forKey: .creditedTx) ?? [] where ledger[t] == nil { ledger[t] = 0 }
        }
    }

    func owns(_ o: StageOutfit) -> Bool { o == .standard || owned.contains(o.rawValue) }

    var availableTickets: Int { freeTickets + paidPending }

    // MARK: 抽選
    /// 1回分を引く（券は無料→有料の順に使う）。券が無ければ nil
    mutating func pullOne<G: RandomNumberGenerator>(_ g: inout G) -> PullResult? {
        if freeTickets > 0 { freeTickets -= 1 } else if paidPending > 0 { paidOpened += 1 } else { return nil }
        return resolveDraw(&g)
    }

    /// 券の消費なしで1回分の結果を確定する（かけら・天井・所有を更新）
    private mutating func resolveDraw<G: RandomNumberGenerator>(_ g: inout G) -> PullResult {
        let outfit = (totalPulls == 0) ? Self.drawFirst(&g) : Self.draw(&g)   // 初回ガチャ【仮】：最初の1回は特別が必ず出る
        totalPulls += 1
        pity += 1
        if owns(outfit) {
            let n = outfit.rarity?.shardGain ?? 0
            shards += n
            return PullResult(outfit: outfit, isNew: false, shardsGained: n)
        }
        owned.insert(outfit.rawValue)
        return PullResult(outfit: outfit, isNew: true, shardsGained: 0)
    }

    static func draw<G: RandomNumberGenerator>(_ g: inout G) -> StageOutfit {
        var x = Int.random(in: 0..<100, using: &g)
        for r in OutfitRarity.allCases {
            if x < r.tierPercent { return pick(r, &g) }
            x -= r.tierPercent
        }
        return pick(.iro, &g)
    }
    static func drawFirst<G: RandomNumberGenerator>(_ g: inout G) -> StageOutfit { pick(.tokubetsu, &g) }
    private static func pick<G: RandomNumberGenerator>(_ r: OutfitRarity, _ g: inout G) -> StageOutfit {
        let list = GachaCatalog.items(r)
        return list[Int.random(in: 0..<list.count, using: &g)]
    }

    // MARK: かけら・天井の交換
    func canExchangeShards(for o: StageOutfit) -> Bool {
        guard let r = o.rarity, !owns(o) else { return false }
        return shards >= r.shardCost
    }
    @discardableResult
    mutating func exchangeShards(for o: StageOutfit) -> Bool {
        guard canExchangeShards(for: o), let r = o.rarity else { return false }
        shards -= r.shardCost
        owned.insert(o.rawValue)
        return true
    }
    func canExchangePity(for o: StageOutfit) -> Bool { o.rarity != nil && !owns(o) && pity >= GachaCatalog.pityGoal }
    @discardableResult
    mutating func exchangePity(for o: StageOutfit) -> Bool {
        guard canExchangePity(for: o) else { return false }
        pity -= GachaCatalog.pityGoal
        owned.insert(o.rawValue)
        return true
    }

    // MARK: ログインボーナス
    static func dayKey(_ d: Date = Date(), calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: d)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
    /// 今日の札をもらえるか（日付が戻された時はもらえない）。
    /// ただし最後の日が今日の翌日より先（端末の日付を一度未来へ進めて取った・その端末と合流した）なら、その日は無かったものとしてもらえる
    /// （前は以後ずっと取れなくなった＝code_review_unreviewed_1115 #2。時差の1日は許す）
    func canClaimLogin(today: String) -> Bool {
        if today > lastLoginDay { return true }
        guard let tomorrow = Self.nextDayKey(today) else { return false }
        return lastLoginDay > tomorrow
    }
    /// "yyyy-MM-dd" の翌日（グレゴリオ暦・UTC で数える＝端末の暦に左右されない）
    static func nextDayKey(_ key: String) -> String? {
        var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "UTC")!
        let p = key.split(separator: "-").compactMap { Int($0) }
        guard p.count == 3, let d = cal.date(from: DateComponents(year: p[0], month: p[1], day: p[2])),
              let n = cal.date(byAdding: .day, value: 1, to: d) else { return nil }
        return dayKey(n, calendar: cal)
    }
    /// 札を1枚もらう。もらえたら true。札がたまったら無料1回に替わる
    @discardableResult
    mutating func claimLogin(today: String) -> Bool {
        guard canClaimLogin(today: today) else { return false }
        lastLoginDay = today
        loginStamps += 1
        if loginStamps >= GachaCatalog.loginGoal { loginStamps -= GachaCatalog.loginGoal; freeTickets += 1 }
        return true
    }

    // MARK: 購入してその場で引く（有料の券は残高にしない）
    /// 購入の取引を1度だけ引く。取引IDが既に台帳にあれば nil（二重に引かない）。無料の券は使わない。結果は取引IDで保存し、まだ見せていない印を付ける
    mutating func purchaseAndPull<G: RandomNumberGenerator>(txID: String, count: Int, _ g: inout G) -> [PullResult]? {
        guard ledger[txID] == nil, count > 0 else { return nil }
        ledger[txID] = count
        let rs = (0..<count).map { _ in resolveDraw(&g) }
        instant[txID] = rs.map(PaidPull.init)
        unseen.insert(txID)
        return rs
    }
    /// 買った結果がまだ画面に出ていない（購入直後に落ちた・旧版の未開封が残っている）＝起動後のホームで知らせる
    var hasUnseenResults: Bool { !unseen.isEmpty || paidPending > 0 }
    /// まだ見せていない結果を取り出して、見せた印にする
    mutating func takeUnseen() -> [PullResult] {
        let rs = unseen.sorted().flatMap { instant[$0] ?? [] }.compactMap(\.result)
        unseen = []
        return rs
    }
    /// 旧版で買って未開封の分を、有料分だけで全部引く（無料の券は使わない）
    mutating func openLegacyPaid<G: RandomNumberGenerator>(_ g: inout G) -> [PullResult] {
        let n = paidPending
        guard n > 0 else { return [] }
        paidOpened += n
        return (0..<n).map { _ in resolveDraw(&g) }
    }

    // MARK: 購入の付与（旧版の台帳。新しい購入は purchaseAndPull を使う）
    /// 取引IDごとに1度だけ回数を足す（Transaction.updates の再配信で二重に付かない）
    @discardableResult
    mutating func credit(txID: String, count: Int) -> Bool {
        guard ledger[txID] == nil else { return false }
        ledger[txID] = count
        return true
    }

    // MARK: iCloud 競合の合流（増える一方の値は大きい方・所有は和集合）
    func merged(with o: GachaState) -> GachaState {
        var m = self
        m.owned.formUnion(o.owned)
        m.totalPulls = max(totalPulls, o.totalPulls)
        // 残高は回数の多い側（新しい側）を採る
        // 回数が同じでも、かけら・天井で交換して持ち物が増えた側・札を後の日に取った側が新しい（古い側の残高が戻って二重に使えるのを防ぐ）
        let newer = (o.totalPulls, o.owned.count, o.lastLoginDay) > (totalPulls, owned.count, lastLoginDay) ? o : self
        m.shards = newer.shards; m.pity = newer.pity; m.freeTickets = newer.freeTickets
        // ログインの札と最後の日は、後の日に取った側から組で採る（別々に max すると、7枚目で0に戻った札が6に戻って無料1回を二重に取れる）
        let login = o.lastLoginDay == lastLoginDay ? newer : (o.lastLoginDay > lastLoginDay ? o : self)
        m.loginStamps = login.loginStamps; m.lastLoginDay = login.lastLoginDay
        // 回数は古いが札は新しい側が7枚目を取っていたら（札が減っている）、その無料1回は newer の残高に入っていないので足す
        if login.lastLoginDay > newer.lastLoginDay, login.loginStamps < newer.loginStamps { m.freeTickets += 1 }
        for (k, v) in o.ledger { m.ledger[k] = max(m.ledger[k] ?? 0, v) }   // 台帳は和集合
        m.paidOpened = max(paidOpened, o.paidOpened)
        for (k, v) in o.instant where m.instant[k] == nil { m.instant[k] = v }   // 引いた結果も和集合（unseen は自分の側のまま）
        return m
    }
}
