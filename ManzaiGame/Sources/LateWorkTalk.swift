// LateWorkTalk.swift
// 劇場・単独ライブ・ネタ番組（LateWork）のお知らせに添える短い会話（表示専用・効果の値は変えない・乱数なし）。
// 会話の決まり：manzai-drama-voice（v3・話し方バナー）＝標準語・キャラ会話でボケない・業界の言葉を使わない・1吹き出し2文40字以内。
// 主人公・相方の一人称は {me}/{partner1}。人物は既存（谷口＝相方・大塚＝あおば座の支配人・浅見＝後輩・野々村＝事務所の先輩・マネージャー）。
// 候補は salt（年×100＋週）の剰余で選ぶ＝何度読んでも同じ。

import GameCore

enum LateWorkTalk {
    private static func a(_ n: String, _ t: String) -> Advice { Advice(name: n, text: t) }
    private static func pick(_ c: [[Advice]], _ salt: Int) -> [Advice] { c.isEmpty ? [] : c[abs(salt) % c.count] }

    // MARK: 入門オーディション・昇格バトル・入れ替え戦の結果

    static func battle(_ kind: TheaterBattleResult.Kind, salt: Int) -> [Advice] {
        switch kind {
        case .entryPassed: return pick(entryPassed, salt)
        case .entryFirstOnly: return pick(entryFirstOnly, salt)
        case .entryMissed: return pick(entryMissed, salt)
        case .battleGood: return pick(battleGood, salt)
        case .battleFair: return pick(battleFair, salt)
        case .battlePoor: return pick(battlePoor, salt)
        case .joined: return pick(joined, salt)
        case .swapKept: return pick(swapKept, salt)
        case .swapDemoted: return pick(swapDemoted, salt)
        }
    }

    static let entryPassed: [[Advice]] = [
        [a("大塚", "二次も通りました。来月から、昇格バトルに出てもらいます"),
         a("谷口", "やっと入口に立てたね。ここからが本番だ"),
         a("俺", "うん。バトルで三回、いい点を取ろう")],
        [a("大塚", "お二人は二次も合格です。次は二か月後の昇格バトルです"),
         a("俺", "ありがとうございます。ネタを仕上げて出ます"),
         a("谷口", "家族にも言っていい？ まだ入口だけど、うれしいよ")],
    ]
    static let entryFirstOnly: [[Advice]] = [
        [a("大塚", "一次は通りましたが、二次は届きませんでした"),
         a("谷口", "惜しかったね。あと少しだったのに"),
         a("俺", "うん。二か月後に、もう一度受けよう")],
        [a("浅見", "二次まで進んだんですね。見ていて、すごいと思いました"),
         a("谷口", "ありがとう。でも、結果は出なかったよ"),
         a("俺", "次は二次を通る。それまでネタを直しておく")],
    ]
    static let entryMissed: [[Advice]] = [
        [a("大塚", "今回は一次で見送りです。二か月後に、また受けられます"),
         a("谷口", "そっか。帰りに、あったかいものでも食べようよ"),
         a("俺", "うん。二か月後、もう一回受けよう")],
        [a("大塚", "お疲れさまでした。今回は、お二人の名前はありませんでした"),
         a("俺", "わかりました。次の日程だけ教えてください"),
         a("谷口", "悔しいね。でも、年に何回も受けられるよ")],
    ]
    static let battleGood: [[Advice]] = [
        [a("大塚", "今日は上位に入りました。好成績の記録に付けておきます"),
         a("谷口", "好成績、また一つ増えたね"),
         a("俺", "うん。この調子で、三回そろえよう")],
        [a("浅見", "今日の客席、お二人のところが一番静かでした"),
         a("谷口", "ありがとう。聞いてもらえている感じがしたよ"),
         a("俺", "次も同じ形で出す。ネタは崩さない")],
    ]
    static let battleFair: [[Advice]] = [
        [a("大塚", "今回は中ほどでした。好成績には届いていません"),
         a("谷口", "悪くはなかったけど、決め手が足りなかったね"),
         a("俺", "次は、一本目のネタをもう少し磨こう")],
        [a("野々村", "中ほどか。崩れてはいないから、焦るな"),
         a("俺", "はい。二か月後に、もう一度出ます"),
         a("谷口", "うん。ネタの順番も、見直してみよう")],
    ]
    static let battlePoor: [[Advice]] = [
        [a("大塚", "今回は下のほうでした。ネタの見直しが必要です"),
         a("谷口", "緊張して、早口になってたよね"),
         a("俺", "稽古で、ゆっくり話す練習をしよう")],
        [a("野々村", "今日は厳しかったな。ネタが古いままじゃないか"),
         a("俺", "そうかもしれません。作り直します"),
         a("谷口", "悔しいけど、次に向けて動こう")],
    ]
    static let joined: [[Advice]] = [
        [a("大塚", "三回目の好成績です。お二人は、あおば座のメンバーです"),
         a("谷口", "名前が、劇場の出番表に載るんだね"),
         a("俺", "うん。出る日は、バイトを入れないようにする")],
        [a("浅見", "メンバー入り、おめでとうございます。ずっと目標にしてました"),
         a("谷口", "ありがとう。浅見も、すぐ上がってくるよ"),
         a("俺", "ありがとう。出番の日、よかったら見に来て")],
    ]
    static let swapKept: [[Advice]] = [
        [a("大塚", "入れ替え戦は、お二人は残留です。次は二か月後です"),
         a("俺", "ありがとうございます。次も残れるようにします"),
         a("谷口", "ほっとしたね。今日はぐっすり眠れそう")],
        [a("大塚", "今回の入れ替え戦も、メンバーのままです"),
         a("谷口", "よかった。落ちるかもって、ずっと思ってたよ"),
         a("俺", "{me}も同じだった。次も残ろう")],
    ]
    static let swapDemoted: [[Advice]] = [
        [a("大塚", "残念ですが、入れ替え戦で負けました。メンバーから外れます"),
         a("谷口", "そっか……。楽屋の荷物、まとめなきゃね"),
         a("俺", "昇格バトルで、もう一度上がろう")],
        [a("野々村", "入れ替え戦で外れたと聞いた。次のバトルで取り返してくれ"),
         a("谷口", "はい。今度は落ちないようにします"),
         a("俺", "次のバトルまで、バイトを減らします")],
    ]

    // MARK: 年の切り替え：上位ランクへ（9年目）／別の劇場へ（11年目・veteran＝上位ランクだった）

    static let upperRank: [[Advice]] = [
        [a("大塚", "9年目に入りました。お二人は、今日から上位ランクです"),
         a("谷口", "上位ランクか。出番も増えるのかな"),
         a("俺", "うん。10年目までは、ここでバトルが続くよ")],
    ]

    static func mainTheater(veteran: Bool) -> [Advice] {
        veteran
        ? [a("大塚", "金華亭から連絡がありました。11年目から、あちらの出番です"),
           a("谷口", "あおば座、長く通ったね。大塚さんにお礼を言いたいな"),
           a("俺", "うん。荷物を出す日に、二人で挨拶しよう")]
        : [a("野々村", "金華亭から声がかかった。11年目から、あちらの舞台に立てる"),
           a("谷口", "あおば座を出るんだね。服、ちゃんとしたのを買おうかな"),
           a("俺", "うん。最初の出番の前に、二人で一回見に行こう")]
    }

    // MARK: 寄席の出番順の見せ場（tier：0＝中盤／1＝中トリ／2＝トリ）

    static func highlight(tier: Int, salt: Int) -> [Advice] {
        switch tier {
        case 2: return pick(tori, salt)
        case 1: return pick(nakatori, salt)
        default: return pick(chuban, salt)
        }
    }
    static let chuban: [[Advice]] = [
        [a("野々村", "今年の大事な日は、中盤の出番だ。前後は長くやってる人たちだ"),
         a("谷口", "前も後ろも大先輩だね。挨拶、先にしておこう"),
         a("俺", "うん。楽屋に入ったら、すぐ挨拶に行こう")],
    ]
    static let nakatori: [[Advice]] = [
        [a("野々村", "今年の中トリはお前たちだ。前半の最後を頼む"),
         a("谷口", "前半の最後なんて、初めてだね"),
         a("俺", "うん。その週は、体を休めておこう")],
        [a("浅見", "中トリ、決まったんですよね。袖から見てもいいですか"),
         a("谷口", "いいよ。浅見に見られると、少し緊張するけど"),
         a("俺", "見に来て。終わったら、感想を聞かせて")],
    ]
    static let tori: [[Advice]] = [
        [a("野々村", "今年のトリは、お前たちに決まった。最後の出番だ"),
         a("谷口", "最後まで、お客さんが残ってくれるかな"),
         a("俺", "残ってくれるよ。当日は早めに楽屋に入ろう")],
        [a("浅見", "トリ、おめでとうございます。看板にお二人の名前が大きく出てました"),
         a("谷口", "看板、写真に撮っておこうかな。親に送りたい"),
         a("俺", "撮っておこう。当日は、楽屋で静かにしていよう")],
    ]

    // MARK: 単独ライブを決める（venue：0＝小劇場〜3＝大ホール）

    static func soloDecide(venue: Int) -> [Advice] {
        switch venue {
        case 3:
            return [a("野々村", "大ホールか。埋まれば大きいが、空けば赤字も大きいぞ"),
                    a("谷口", "怖いけど、やってみたい。こんな機会、何回もないよ"),
                    a("俺", "やろう。決めたからには、準備を全部やる")]
        case 2:
            return [a("野々村", "ホールでやるなら、事務所も宣伝を手伝う"),
                    a("谷口", "ホールかあ。うれしいけど、お金のことは心配だね"),
                    a("俺", "会場代は大きい。準備の稽古は、一回も休まないようにしよう")]
        case 1:
            return [a("谷口", "中劇場、思い切ったね。席が埋まらなかったらどうしよう"),
                    a("俺", "埋まらなかったら赤字になる。それでも、やろう"),
                    a("谷口", "うん。知り合いには、全員に声をかけるよ")]
        default:
            return [a("谷口", "小さい会場だけど、自分たちの名前だけのライブだね"),
                    a("俺", "うん。チケットは、知り合いにも声をかけよう"),
                    a("谷口", "チラシは{partner1}が作るよ。駅前に貼らせてもらおう")]
        }
    }

    // MARK: 単独ライブの本番の後

    enum SoloOutcome { case full, black, red }

    /// 満員＝客が会場の席数に届いた／黒字＝取り分が会場代を上回った／赤字＝下回った（表示の分け方だけ・効果は LateWork.soloPlan のまま）
    static func soloOutcome(_ s: GameState) -> SoloOutcome {
        let tier = min(LateWorkTuning.venues.count - 1, max(0, s.soloVenue ?? 0))
        let r = LateWork.soloProfit(s, tier: tier)
        if r.profit < 0 { return .red }
        return r.audience >= LateWorkTuning.venues[tier].cap ? .full : .black
    }

    static func soloShow(_ o: SoloOutcome, salt: Int) -> [Advice] {
        switch o {
        case .full: return pick(soloFull, salt)
        case .black: return pick(soloBlack, salt)
        case .red: return pick(soloRed, salt)
        }
    }
    static let soloFull: [[Advice]] = [
        [a("谷口", "立ち見まで出たって、受付の人が言ってたよ"),
         a("俺", "うん。来てくれた人に、ちゃんとお礼を言おう"),
         a("野々村", "満員だったな。事務所にも問い合わせが来てる")],
        [a("浅見", "満員でしたね。後ろの方で、立って見てました"),
         a("谷口", "浅見、来てくれてたんだ。ありがとう"),
         a("俺", "ありがとう。今日は早く帰って、ちゃんと休むよ")],
    ]
    static let soloBlack: [[Advice]] = [
        [a("谷口", "空いた席もあったけど、赤字にはならなかったね"),
         a("俺", "うん。残った分は、来月の家賃に回そう")],
        [a("野々村", "お疲れ。会場代を払っても、少し残ったぞ"),
         a("谷口", "よかった。来てくれた人の顔、ちゃんと見えたよ"),
         a("俺", "アンケート、帰ったら全部読もう")],
    ]
    static let soloRed: [[Advice]] = [
        [a("谷口", "会場代に足りなかったね。しばらく節約しなきゃ"),
         a("俺", "足りない分は、バイトで埋めよう"),
         a("谷口", "うん。来てくれた人には、ちゃんとお礼を言おうね")],
        [a("野々村", "赤字だったな。会場を大きくしすぎたかもしれない"),
         a("谷口", "悔しいです。でも、来た人はみんな最後までいてくれました"),
         a("俺", "しばらく、生活費を切り詰めます")],
    ]

    // MARK: ネタ番組・冠番組（first＝ネタ番組に初めて呼ばれた）

    static func tv(kanmuri: Bool, first: Bool, salt: Int) -> [Advice] {
        if kanmuri { return pick(kanmuriTalk, salt) }
        return pick(first ? tvFirst : tvAgain, salt)
    }
    static let tvFirst: [[Advice]] = [
        [a("マネージャー", "ネタ番組から出演の依頼が来た。収録は今週だ"),
         a("谷口", "テレビだって。家族に、いつ映るか聞いておかなきゃ"),
         a("俺", "うん。収録の日は、早めに局に入ろう")],
        [a("谷口", "テレビ局の楽屋、ほんとに名前が貼ってあったよ"),
         a("俺", "うん。写真、一枚だけ撮っておこう"),
         a("マネージャー", "放送日が決まったら連絡する。家族にも伝えておいて")],
    ]
    static let tvAgain: [[Advice]] = [
        [a("マネージャー", "またネタ番組から声がかかった。前回の評判がよかったらしい"),
         a("谷口", "また呼んでもらえたね。二回目でも、やっぱり緊張する"),
         a("俺", "うん。収録の前の日は、早く寝よう")],
        [a("谷口", "収録、思ったより早く終わったね。このまま帰って休もう"),
         a("俺", "うん。帰ったら、放送日を家族に知らせておく")],
    ]
    static let kanmuriTalk: [[Advice]] = [
        [a("野々村", "お前たちの名前がついた番組が決まった。深夜だが、毎週だ"),
         a("谷口", "毎週……ほんとに？ ちょっと手が震えてる"),
         a("俺", "受けます。最初の収録まで、体調を整えておきます")],
        [a("マネージャー", "冠番組の話、正式に決まった。番組名に二人の名前が入る"),
         a("谷口", "ここまで来たんだね。最初の収録、何を着ていこう"),
         a("俺", "落ち着いて、いつもどおりやろう")],
    ]

    /// 全ての候補（テスト用）
    static var all: [[Advice]] {
        entryPassed + entryFirstOnly + entryMissed + battleGood + battleFair + battlePoor + joined + swapKept + swapDemoted + upperRank
        + [mainTheater(veteran: true), mainTheater(veteran: false)]
        + chuban + nakatori + tori + (0...3).map { soloDecide(venue: $0) }
        + soloFull + soloBlack + soloRed + tvFirst + tvAgain + kanmuriTalk
    }
}
