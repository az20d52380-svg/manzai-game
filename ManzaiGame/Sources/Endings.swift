// Endings.swift
// マルチエンディング（docs/endings_spec_v1.md）のデータ・判定・図鑑の保存。文章は仕様書の逐語（一字も変えない）。
// 判定は乱数を使わない（GameCore の式は不変・golden 非経路）。表示専用の層。

import SwiftUI
import GameCore

/// エンディング8種（番号は仕様書の #）。rawValue は図鑑の保存キー（変えない）
enum EndingID: String, Codable, CaseIterable, Identifiable {
    case nightEscape, breakup, gaveUp, keptGoing, tenYearsClose, tenYearsTrue, championRetire, championPair
    var id: String { rawValue }

    var number: Int {
        switch self {
        case .nightEscape: 1
        case .breakup: 2
        case .gaveUp: 3
        case .keptGoing: 4
        case .tenYearsClose: 5
        case .tenYearsTrue: 6
        case .championRetire: 7
        case .championPair: 8
        }
    }
    static func from(number n: Int) -> EndingID? { allCases.first { $0.number == n } }

    /// 図鑑の表記（題名）
    var title: String {
        switch self {
        case .nightEscape: "始発の駅"
        case .breakup: "右と左"
        case .gaveUp: "十五冊目のノート"
        case .keptGoing: "来年の出番表"
        case .tenYearsClose: "十五年分の年表"
        case .tenYearsTrue: "同じ劇場"
        case .championRetire: "勇退"
        case .championPair: "間の席"
        }
    }
    /// 区分（図鑑に小さく出す）
    enum Kind { case bad, bitter, normal, good, truth
        var label: String { switch self { case .bad: "バッド"; case .bitter: "ビター"; case .normal: "ノーマル"; case .good: "グッド"; case .truth: "トゥルー" } }
        /// バッド=灰／ビター=藍／ノーマル=生成り／グッド=金／トゥルー=朱
        var color: Color { switch self { case .bad: YoseColor.haiSumi; case .bitter: YoseColor.expTan; case .normal: YoseColor.kiDark; case .good: YoseColor.kin; case .truth: YoseColor.shu } }
    }
    var kind: Kind {
        switch self {
        case .nightEscape, .breakup: .bad
        case .gaveUp, .keptGoing: .bitter
        case .tenYearsClose: .normal
        case .championRetire: .good
        case .tenYearsTrue, .championPair: .truth
        }
    }
    /// 見ていない時のヒント1行（％・条件の数字は出さない）
    var hint: String {
        switch self {
        case .nightEscape: "お金が尽きた先にある終わり"
        case .breakup: "相方と会わない日が続いた先にある終わり"
        case .gaveUp: "決勝を知らないまま十五年が過ぎ、二人が離れていた"
        case .keptGoing: "決勝を知らないまま十五年。それでも二人は近くにいた"
        case .tenYearsClose: "決勝の舞台を知って、十五年で区切った"
        case .tenYearsTrue: "決勝の舞台を知って、十五年、二人は近くにいた"
        case .championRetire: "頂に立つ"
        case .championPair: "頂に立ち、二人は近くにいた"
        }
    }
    /// 一枚絵のキャプション（#7 は仕様に無いため追記・docs/endings_spec_v1.md に反映する）
    var caption: String {
        switch self {
        case .nightEscape: "始発は五時十二分に出た。"
        case .breakup: "楽屋口を出て、右と左に分かれた。"
        case .gaveUp: "十五冊目のノートは、半分が白いままだった。"
        case .keptGoing: "来年の一月の欄に、もう二人の名前が書いてあった。"
        case .tenYearsClose: "十五年分の行が、全部埋まった。"
        case .tenYearsTrue: "十六年目の一月も、同じ劇場の出番から始まる。"
        case .championRetire: "二着の衣装は、掛けたまま楽屋に残した。"
        case .championPair: "トロフィーは、二人の間の席に置いた。"
        }
    }

    // MARK: 判定（§1-1・§1-2。上から最初に当たったもの）

    /// 年末（解散・夜逃げはその週末）の結果から終わりを決める。まだ続くなら nil。乱数なし
    static func judge(outcome o: YearOutcome, compat: Double, history: [GameSession.YearRecord], year: Int, careerYears: Int) -> EndingID? {
        if o.bankrupt { return .nightEscape }                                          // #1
        if o.dissolved { return .breakup }                                             // #2
        if o.champion { return compat >= 15 ? .championPair : .championRetire }        // #8 / #7
        guard year >= careerYears else { return nil }                                  // まだ続く
        if history.contains(where: { $0.champion }) { return compat >= 15 ? .championPair : .championRetire }   // 優勝のあと続けて、最後の年まで走った
        let finals = history.filter { $0.reachedFinal }.count
        switch (finals >= 1, compat >= 15) {
        case (true, true): return .tenYearsTrue                                        // #6
        case (true, false): return .tenYearsClose                                      // #5
        case (false, true): return .keptGoing                                          // #4
        case (false, false): return .gaveUp                                            // #3
        }
    }

    // MARK: 場面の文章（§3 逐語）

    /// 場面カード（S6b を通る #5・#7・#8 は S6b の後／前に付く分だけ。#7 は無し）。
    /// riftChoice＝予告で選んだもの（"A"/"B"/nil）。#2 場面1 の最後の一行が変わる
    func cards(riftChoice: String? = nil) -> [ReminiscenceCard] {
        func c(_ caption: String, mood: DuskMood = .eve, together: Bool = true, bg: EventBackdrop? = nil, _ talk: [(String, String)]) -> ReminiscenceCard {
            ReminiscenceCard(caption: caption, mood: mood, talk: talk.map { Advice(name: $0.0, text: $0.1) }, together: together, backdrop: bg)
        }
        switch self {
        case .nightEscape:
            return [
                c("深夜二時。{me}のアパート。", mood: .night, bg: EventBackdrop(.apartment,.night), [("谷口", "電話に出ないから来たよ。電気、止まってるね"), ("俺", "払えるあてがない。朝までにここを出る"),
                                        ("谷口", "本当に行くの？ どこに行くの？"), ("俺", "田舎に戻る。親戚の畑で働かせてもらう")]),
                c("午前四時。アパートの前。", mood: .night, bg: EventBackdrop(.street,.night), [("谷口", "荷物、それだけ？"), ("俺", "段ボール二つ。残りは置いていく"),
                                        ("谷口", "借金、少しなら{partner1}も払えるよ"), ("俺", "いい。それは谷口の分じゃない")]),
                c("始発の前。駅のホーム。", mood: .night, together: false, bg: EventBackdrop(.station,.night), [("谷口", "着いたら連絡して。絶対だよ"), ("俺", "わかった。向こうの番号もあとで送る")]),
            ]
        case .breakup:
            var first: [(String, String)] = [("谷口", "今日は{partner1}から話がある。座って聞いてくれる？"), ("俺", "うん。聞く"),
                                             ("谷口", "もう一緒にやるの、やめようか。最近ほとんど会ってないよね"), ("俺", "……そうだね。{me}もそう思ってた")]
            if riftChoice == "A" { first.append(("谷口", "前に話した夜のこと、ちゃんと覚えてるよ")) }
            else if riftChoice == "B" { first.append(("谷口", "前に一回、言いかけたんだけどね")) }
            return [
                c("夜。谷口の部屋。", mood: .night, together: false, bg: EventBackdrop(.apartment,.night), first),
                c("翌日の昼。事務所の応接室。", mood: .noon, bg: EventBackdrop(.office,.day), [("真壁", "あなたたちが決めたなら、止めません。書類はこちらで出します"),
                                                    ("俺", "お願いします。今月の劇場の出番までは出ます"), ("谷口", "{partner1}もそれは出ます")]),
                c("最後の出番の後。劇場の楽屋口。", together: false, bg: EventBackdrop(.theaterOutside,.evening), [("谷口", "ロッカーの鍵、二本とも返しといたよ"), ("俺", "ありがとう。そっちはこれからどうする"),
                                                          ("谷口", "しばらくは工場のバイトを増やす。そっちは"), ("俺", "まだ決めてない。決めたら連絡する")]),
            ]
        case .gaveUp:
            return [
                c("十二月の終わり。{me}のアパート。", bg: EventBackdrop(.apartment,.evening), [("谷口", "来年のグランプリの申し込み、締め切り来週だよ"), ("俺", "出さない。今年で終わりにする"), ("谷口", "……そっか。十五年だもんね")]),
                c("年明け。バイト先の休憩室。", mood: .noon, bg: EventBackdrop(.famires,.day), [("布施店長", "……昼のシフト、一人辞めたんだよ。お前、来月から入れるか"),
                                                    ("俺", "入ります。夜はもう空けなくていいので"), ("布施店長", "……じゃあ名札、作り直しとく。遅れんなよ")]),
                c("三月。駅の改札前。", mood: .after, together: false, bg: EventBackdrop(.stationGate,.day), [("谷口", "{partner1}、地元の役所の試験、受かったんだ。来週帰る"),
                                                          ("俺", "よかったね。向こうでも体に気をつけて"), ("谷口", "そっちもね。たまには電話してね")]),
            ]
        case .keptGoing:
            return [
                c("年末。小さな劇場の楽屋。", bg: EventBackdrop(.gakuya,.evening), [("谷口", "来年のグランプリ、また出すよね"), ("俺", "出す。申し込みは{me}がやっておく"), ("谷口", "じゃあ、来年もよろしくね")]),
                c("同じ夜。劇場の事務室。", mood: .night, bg: EventBackdrop(.office,.night), [("支配人", "来年も月一で出とけ。同じ曜日だ"), ("俺", "はい。お願いします"), ("谷口", "最前列のおばちゃん、来年も来てくれるかな")]),
                c("終電の前。駅までの道。", bg: EventBackdrop(.theaterOutside,.night), [("谷口", "バイト、来年も今のとこで続ける"), ("俺", "{me}も。土日だけは空けてもらう"), ("谷口", "じゃあ、また一年、同じ感じでいこう")]),
            ]
        case .tenYearsClose:
            return [
                c("十二月。事務所の会議室。", mood: .noon, bg: EventBackdrop(.office,.day), [("真壁", "来年も続けるなら、枠は取ります。どうしますか"), ("俺", "今年で区切ります。二人で話して決めました"),
                                                    ("谷口", "決勝に出られたのは、本当にありがたかったです")]),
                c("一月。最後の単独ライブの日。", bg: EventBackdrop(.theater,.evening), [("谷口", "客席、思ったより埋まってるよ"), ("俺", "来てくれた人に、帰りにちゃんと挨拶しよう")]),
                c("終演の後。劇場の前。", mood: .after, bg: EventBackdrop(.theaterOutside,.evening), [("谷口", "{partner1}、テレビの裏方の仕事、紹介してもらったんだ"), ("俺", "そっか。{me}は春から運送の会社で働く"),
                                                 ("谷口", "じゃあ、どっちも朝早いね。たまにご飯に行こう")]),
            ]
        case .tenYearsTrue:
            return [
                c("年末。最初に二人で出た劇場。", bg: EventBackdrop(.theater,.evening), [("谷口", "ここ、最初に二人で出たとこだね"), ("俺", "うん。今日の出番、ここで頼んだ")]),
                c("出番の前。舞台の袖。", bg: EventBackdrop(.theater,.evening), [("谷口", "十五年、ずっと隣にいたね"), ("俺", "そうだね。出番、そろそろだよ"), ("谷口", "うん。行こうか")]),
                c("終演の後。劇場の前。", mood: .after, bg: EventBackdrop(.theaterOutside,.night), [("谷口", "来年のグランプリ、もう一回決勝に行こう"), ("俺", "行こう。一月から週二で練習を入れる"),
                                                 ("谷口", "よし。体だけは壊さないようにしよう")]),
            ]
        case .championRetire:
            return []   // 既存の S6bView のまま（新しい文章なし）
        case .championPair:
            return [c("翌朝。ファミレスの前。", mood: .after, bg: EventBackdrop(.street,.morning, sign: "ファミレス"), [("谷口", "明日から、ちょっと休もうか"), ("俺", "うん。休んで、それから次のことを二人で決めよう"),
                                                       ("谷口", "じゃあ、来週また連絡する")])]
        }
    }
}

extension GameSession {
    /// 今の年末で決まる終わり（まだ続く年末は nil）
    var endingID: EndingID? {
        guard finished, let o = outcome, !canChooseRetire else { return nil }   // 勇退か続けるかを選ぶ間はまだ終わらない
        return EndingID.judge(outcome: o, compat: state.compat, history: yearHistory, year: year, careerYears: config.careerYears)
    }
}

// MARK: 図鑑（周回をまたぐ・UserDefaults `mz.endingsSeen`）

struct EndingRecord: Codable, Equatable {
    var count: Int
    var firstSeenAt: Date
    var lastPartnerName: String
    var lastComboKind: String?   // 見た時のコンビの形（旧データ＝nil＝男コンビ）。図鑑の読み返しの一人称・相方名に使う（表示のみ・code_review_endings_meta_1117 #1）
}

/// 1件の読み込みに失敗しても辞書全体は読めるようにする包み（失敗した件は nil）
private struct LenientRecord: Decodable {
    let value: EndingRecord?
    init(from decoder: Decoder) throws { value = try? EndingRecord(from: decoder) }
}

enum EndingBook {
    static let key = "mz.endingsSeen"

    static func load() -> [EndingID: EndingRecord] {
        #if DEBUG
        // 目視用：MZ_BOOKSEEN=1,3,7（エンド番号）で「見た」扱いの見本を出す（保存はしない）
        if let s = ProcessInfo.processInfo.environment["MZ_BOOKSEEN"] {
            var d: [EndingID: EndingRecord] = [:]
            for n in s.split(separator: ",").compactMap({ Int($0) }) {
                if let id = EndingID.from(number: n) { d[id] = EndingRecord(count: n, firstSeenAt: Date(), lastPartnerName: Names.partner) }
            }
            return d
        }
        #endif
        guard let data = GameSession.store.data(forKey: key),
              let raw = try? JSONDecoder().decode([String: LenientRecord].self, from: data) else { return [:] }
        // 1件ずつ読む：型の合わない1件だけ捨てる（丸ごと空にすると、次の record() で他の記録を上書きして消す＝save_compat_audit_1108 案5）
        var out: [EndingID: EndingRecord] = [:]
        for (k, v) in raw { if let id = EndingID(rawValue: k), let r = v.value { out[id] = r } }
        return out
    }

    /// 見た終わりを記録（初回は日付を残し、以降は回数と相方の名前を更新）
    static func record(_ id: EndingID, partner: String, kind: ComboKind = Names.kind) {
        var all = load()
        if var r = all[id] { r.count += 1; r.lastPartnerName = partner; r.lastComboKind = kind.rawValue; all[id] = r }
        else { all[id] = EndingRecord(count: 1, firstSeenAt: Date(), lastPartnerName: partner, lastComboKind: kind.rawValue) }
        guard !TrophyBook.debugSample("MZ_BOOKSEEN") else { return }   // 見本の表示中は書き戻さない（本体）
        // 書き戻しは今回の1件だけ差し替える：知らない番号（新しい版で増えた終わり）や読めない1件も、そのまま残す（candidate_review_1110b 低）
        var obj = GameSession.store.data(forKey: key)
            .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] } ?? [:]
        guard let one = all[id], let oneData = try? JSONEncoder().encode(one),
              let oneObj = try? JSONSerialization.jsonObject(with: oneData) else { return }
        obj[id.rawValue] = oneObj
        if let data = try? JSONSerialization.data(withJSONObject: obj) { GameSession.store.set(data, forKey: key) }
    }
}
