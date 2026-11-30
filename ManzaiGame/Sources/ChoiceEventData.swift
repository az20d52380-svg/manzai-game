// ChoiceEventData.swift
// 選択肢イベントの本文（正典: proposals/0010・0017・0018・0019・0021。各docでレッドチーム済み確定テキストの転記）。
// 谷口版のみ（相方ガチャ/周回は本編未実装＝MVP1年完結のスコープ外）。manzai-choice-events + manzai-drama-voice
// 採点済（E1〜E7・A表・B表）。地の文は name=nil（ナレーション扱い）、セリフは話者名を持つ。

import GameCore

struct ChoiceEventText {
    let title: String                    // 画面上部の小見出し【仮】
    let setup: [Advice]                  // 地の文＋導入会話（タップで1つずつ送る）
    let choiceLabels: [String: String]   // 選択肢ボタンのラベル
    let afterChoice: [String: [Advice]]  // 選択後の会話
}

/// イベントの場面（見た目の作り直し v1 §4-1）。楽屋＝昼の稽古場／夕景＝夜の日常（暗紫は使わない・明るい暖色）
enum EventScene { case keiko, dusk, gakuya, yakiniku, station, famires, office }

enum ChoiceEventData {
    /// 場面の既定値。夜の出来事（前夜・飲み会・書けた夜・終電・負けた日）は夕景、他は昼の稽古場【仮】
    static func scene(for kind: ChoiceEventKind) -> EventScene {
        switch kind {
        // ト書きの場所が絵に出る（表示だけ）: 楽屋・焼肉屋・駅のホーム・ファミレス・事務所
        case .lineupTop, .greenroomSilentTen: return .gakuya
        case .senpaiMeishi: return .yakiniku
        case .lastTrainReview: return .station
        case .wroteOneTonight: return .famires
        case .photoShootOffer: return .office
        case .preTournamentEve, .brokeDrinkingInvite, .justLostRehearsal, .weekendInvite:
            return .dusk
        default:
            return .keiko
        }
    }

    /// 選んだ後の札に添える一言（数字に出ない効果だけ。効果そのものは GameCore の ChoiceEvent が持つ＝ここは表示のみ）
    static func hiddenEffectNote(for kind: ChoiceEventKind, choice id: String) -> String? {
        switch (kind, id) {
        case (.regularEmployment, "A"): return "芸に回せる余力が少し減った"
        case (.wroteOneTonight, "B"):   return "来週のネタ合わせが捗りそう"
        case (.photoShootOffer, "A"):   return "その週は稽古に出られない"
        case (.riftWarning, "A"):       return "二人の空気が少しほどけた"
        default: return nil
        }
    }

    /// 一言の札が良い効果か（良い効果は伸びる側の札の見た目で出す＝減る側の和紙の札に並べない・code_review_choiceevent_1117 #5・表示のみ）
    static func hiddenEffectNoteIsGood(for kind: ChoiceEventKind, choice id: String) -> Bool {
        switch (kind, id) {
        case (.wroteOneTonight, "B"), (.riftWarning, "A"): return true
        default: return false
        }
    }

    /// year/week を渡すと、何度も来るイベント（§102 先輩の誘い＝1キャリア約19回）は週ごとに文面を替える（同じ週の再描画は同じ文面）。
    /// 11/09：本編は下の pick 版＝この版は「週だけで回す」選び方を pick 版に渡すだけ（テストが本編の経路を通るように）
    static func text(for kind: ChoiceEventKind, year: Int, week: Int, money: Int? = nil, stamina: Double? = nil) -> ChoiceEventText {
        text(for: kind, year: year, week: week, money: money, stamina: stamina) { _, count, salt in (salt % count + count) % count }
    }

    /// money／stamina を渡すと、連敗の相談（styleTalk）は状況に合う言い換えを選ぶ（体力50未満→疲れの版・所持金5万未満→お金の版・
    /// それ以外→元の版と静かな版を週で交互＝本体 11/17）。それ以外の文面の種類があるイベントは、このキャリアで出した文面を避けて選ぶ
    /// （pick＝GameSession.pickIndex。乱数なし・同じ週の再描画は同じ文面＝候補 invite-variants 11/08）。
    static func text(for kind: ChoiceEventKind, year: Int, week: Int, money: Int? = nil, stamina: Double? = nil,
                     pick: (_ scene: String, _ count: Int, _ salt: Int) -> Int) -> ChoiceEventText {
        if kind == .styleTalk, let money, let stamina {
            if stamina < 50 { return styleTalkTired }
            if money < 50_000 { return styleTalkMoney }
            return ((year &* 48 &+ week) % 2 + 2) % 2 == 0 ? styleTalk : styleTalkQuiet
        }
        let v: [ChoiceEventText]
        switch kind {
        case .weekendInvite: v = weekendInviteVariants
        case .styleTalk:     v = styleTalkVariants
        default:             return text(for: kind)
        }
        let i = pick("event.\(kind)", v.count, year &* 48 &+ week)
        return v[min(max(i, 0), v.count - 1)]
    }

    static func text(for kind: ChoiceEventKind) -> ChoiceEventText {
        switch kind {
        case .justLostRehearsal: return justLostRehearsal
        case .styleTalk: return styleTalk
        case .justPassedFork: return justPassedFork
        case .preTournamentEve: return preTournamentEve
        case .tsuukaBreak: return tsuukaBreak
        case .earlyFormality: return earlyFormality
        case .brokeDrinkingInvite: return brokeDrinkingInvite
        case .weekendInvite: return weekendInvite
        case .senpaiMeishi: return senpaiMeishi
        case .peerFoldedChair: return peerFoldedChair
        case .namelessReservationSlip: return namelessReservationSlip
        case .lineupTop: return lineupTop
        case .greenroomSilentTen: return greenroomSilentTen
        case .lastTrainReview: return lastTrainReview
        case .luckyThirdLine: return luckyThirdLine
        case .regularEmployment: return regularEmployment
        case .wroteOneTonight: return wroteOneTonight
        case .taniguchiShortJob: return taniguchiShortJob
        case .photoShootOffer: return photoShootOffer
        case .riftWarning: return riftWarning
        case .kouhaiInvite: return kouhaiInvite
        case .senpaiAllNight: return senpaiAllNight
        case .stageCrewChairs: return stageCrewChairs
        case .writerPostcards: return writerPostcards
        case .doukiJointLive: return doukiJointLive
        case .baitoInventory: return baitoInventory
        case .homecomingCall: return homecomingCall
        case .regularFanOranges: return regularFanOranges
        case .officeTicketQuota: return officeTicketQuota
        case .summerFestivalGig: return summerFestivalGig
        case .doukiOnTV: return doukiOnTV
        case .theaterRenovation: return theaterRenovation
        case .classmateInAudience: return classmateInAudience
        case .partnerFever: return partnerFever
        case .lostNotebook: return lostNotebook
        case .yearEndLive: return yearEndLive
        default:
            // 時期別イベント（ChoiceEventStageData.swift・生成物）
            return stageText(for: kind) ?? yearEndLive
        }
    }

    // MARK: 0017 負けた日の稽古場

    private static let justLostRehearsal = ChoiceEventText(
        title: "負けた次の週",
        setup: [
            Advice(name: nil, text: "稽古場の前。大会に負けた次の週の夜。"),
            Advice(name: "谷口", text: "負けてから、ご飯の味があんまりしないんだ"),
            Advice(name: "俺", text: "{me}も。ちゃんと寝てる？"),
            Advice(name: "谷口", text: "あんまり。今夜、このあとどうする？"),
        ],
        choiceLabels: [
            "A": "遅くまで残って稽古する",
            "B": "今日はまっすぐ帰って寝る",
            "C": "帰りの電車で、二人で話しながら帰る",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "悔しいから、もう少し残ろう"),
                Advice(name: "谷口", text: "じゃあ、終電までには上がろう"),
            ],
            "B": [
                Advice(name: "俺", text: "今日は帰って寝よう。話は明日にしよう"),
                Advice(name: "谷口", text: "そうだね。お風呂に入って、早く寝るよ"),
            ],
            "C": [
                Advice(name: "俺", text: "電車で話しながら帰ろう。反省会は短めで"),
                Advice(name: "谷口", text: "そうだね。話したら、ちょっと元気が出たよ"),
            ],
        ]
    )

    // MARK: 0019 型を捨てる相談

    private static let styleTalk = ChoiceEventText(
        title: "続けて落ちた週",
        setup: [
            Advice(name: nil, text: "稽古場。大会に三回続けて落ちた週の昼。"),
            Advice(name: "谷口", text: "三回続けてだと、さすがにこたえるね"),
            Advice(name: "俺", text: "顔色悪いよ。ご飯、食べてる？"),
            Advice(name: "谷口", text: "まあね。毎日会ってると、ちょっと息が詰まるね"),
        ],
        choiceLabels: [
            "A": "しばらく一人で知らない町を歩く",
            "B": "休まず毎日いっしょに稽古する",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "少し離れよう。{me}は一人で、知らない町でも歩いてくる"),
                Advice(name: "谷口", text: "わかった。しばらく連絡も控えとくよ"),
            ],
            "B": [
                Advice(name: "俺", text: "離れないでいこう。毎日ここに来る"),
                Advice(name: "谷口", text: "いいよ。しんどいけど、付き合う"),
            ],
        ]
    )

    /// 0019 の言い換え（連敗3回の週・稽古場の昼／選択肢と効果は同じ）。先頭が元の文面。
    static let styleTalkVariants: [ChoiceEventText] = [
        styleTalk, styleTalkTired, styleTalkMoney, styleTalkQuiet,
    ]

    private static let styleTalkLabels: [String: String] = [
        "A": "しばらく一人で知らない町を歩く",
        "B": "休まず毎日いっしょに稽古する",
    ]

    private static let styleTalkTired = ChoiceEventText(
        title: "続けて落ちた週",
        setup: [
            Advice(name: nil, text: "稽古場。三回続けて落ちた週の昼過ぎ。"),
            Advice(name: "谷口", text: "最近、朝起きても体が重いんだよね"),
            Advice(name: "俺", text: "顔、疲れてるよ。ちゃんと休めてる？"),
            Advice(name: "谷口", text: "休みの日も、結局ここに来ちゃうからね"),
        ],
        choiceLabels: styleTalkLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "少し距離を置こう。{me}は一人で、遠くの町まで歩いてみる"),
                Advice(name: "谷口", text: "うん。そのあいだ、こっちもゆっくり休むよ"),
            ],
            "B": [
                Advice(name: "俺", text: "しんどいのは分かる。でも、明日もここで会おう"),
                Advice(name: "谷口", text: "わかった。眠くても来るよ"),
            ],
        ]
    )

    private static let styleTalkMoney = ChoiceEventText(
        title: "続けて落ちた週",
        setup: [
            Advice(name: nil, text: "稽古場。大会に三回続けて落ちた週の昼。"),
            Advice(name: "谷口", text: "出場料、三回分払ったね。財布がだいぶ軽いよ"),
            Advice(name: "俺", text: "お金、きつくない？"),
            Advice(name: "谷口", text: "うん、バイトを夜も入れた。ここにいる時間が減ってきたね"),
        ],
        choiceLabels: styleTalkLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "しばらく別々に過ごそう。{me}も一人で、知らない町を歩いてくる"),
                Advice(name: "谷口", text: "そうだね。そのあいだはバイトに集中しとく"),
            ],
            "B": [
                Advice(name: "俺", text: "バイトのあとでいいから、毎日ここに来よう"),
                Advice(name: "谷口", text: "わかった。短くても顔は出すよ"),
            ],
        ]
    )

    private static let styleTalkQuiet = ChoiceEventText(
        title: "続けて落ちた週",
        setup: [
            Advice(name: nil, text: "稽古場の昼。三回続けて落ちた週。"),
            Advice(name: "谷口", text: "今日、まだほとんどしゃべってないね"),
            Advice(name: "俺", text: "そうだね。どこか具合悪い？"),
            Advice(name: "谷口", text: "ううん。顔を見ると、負けた日のことを思い出しちゃって"),
        ],
        choiceLabels: styleTalkLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "少し会わない時間を作ろう。{me}は一人で、知らない駅で降りてみる"),
                Advice(name: "谷口", text: "うん。戻ってきたら、また話そう"),
            ],
            "B": [
                Advice(name: "俺", text: "黙っててもいいよ。それでも、明日もここに来よう"),
                Advice(name: "谷口", text: "わかった。明日も来る"),
            ],
        ]
    )

    // MARK: 0018 通った日の分かれ道

    private static let justPassedFork = ChoiceEventText(
        title: "通った週の誘い",
        setup: [
            Advice(name: nil, text: "稽古場。予選を通った次の週の昼。"),
            Advice(name: "谷口", text: "通ってから、やたら飲み会に呼ばれるようになったね"),
            Advice(name: "俺", text: "今週だけで三つだよ。体、もつ？"),
            Advice(name: "谷口", text: "全部行ったら顔は売れるね。本当は、ネタを見直す時間がほしいんだ"),
        ],
        choiceLabels: [
            "A": "誘われた飲み会に全部顔を出す",
            "B": "断って、二人でネタを見直す",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "せっかく呼ばれたんだし、全部行こう"),
                Advice(name: "谷口", text: "よし。しばらく寝不足だね"),
            ],
            "B": [
                Advice(name: "俺", text: "今週は断ろう。稽古場でネタを見直そう"),
                Advice(name: "谷口", text: "いいね。気になる所が何か所かあるんだ"),
            ],
        ]
    )

    // MARK: 0010 前夜の一本

    private static let preTournamentEve = ChoiceEventText(
        title: "大会の前の夜",
        setup: [
            Advice(name: nil, text: "稽古場の帰り道。大会の前の夜。"),
            Advice(name: "谷口", text: "明日の大会、駅に集合でいい？"),
            Advice(name: "俺", text: "うん。寝坊しないでね"),
            Advice(name: "谷口", text: "わかってる。でも緊張して、寝られないかもしれない"),
        ],
        choiceLabels: [
            "A": "不安なので、もう少しだけ稽古して帰る",
            "B": "やることはやったと信じて、早めに寝る",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "不安だから、もう一回だけやろう。そのほうが落ち着く"),
                Advice(name: "谷口", text: "うん。終わったら、すぐ帰ろう"),
            ],
            "B": [
                Advice(name: "俺", text: "やることはやったよ。信じて、ご飯食べて早く寝よう"),
                Advice(name: "谷口", text: "じゃあ明日、駅で"),
            ],
        ]
    )

    // MARK: 0021 慣れの外し方

    private static let tsuukaBreak = ChoiceEventText(
        title: "地元の友だち",
        setup: [
            Advice(name: nil, text: "稽古場。昼休み。"),
            Advice(name: "谷口", text: "今度、地元の友だちがこっちに遊びに来るんだ"),
            Advice(name: "俺", text: "そっか。久しぶりなの？"),
            Advice(name: "谷口", text: "一年ぶりなんだ。一緒に会わない？"),
        ],
        choiceLabels: [
            "A": "断って、夜更かしして本を読む",
            "B": "谷口の地元の友だちに会う",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "ごめん。その日は一人で、たまった本を読む"),
                Advice(name: "谷口", text: "そっか。夜更かしは、ほどほどにね"),
            ],
            "B": [
                Advice(name: "俺", text: "会うよ。店は{me}が探しておく"),
                Advice(name: "谷口", text: "よかった。あいつらも喜ぶよ"),
            ],
        ]
    )

    // MARK: 0020 まだ敬語の残る間

    private static let earlyFormality = ChoiceEventText(
        title: "まだ敬語の頃",
        setup: [
            Advice(name: nil, text: "稽古場。組んだばかりの頃の昼。"),
            Advice(name: "谷口", text: "すみません、家ってこの近くなんですか"),
            Advice(name: "俺", text: "電車で二駅。敬語、まだ抜けないね"),
            Advice(name: "谷口", text: "なんか遠慮してしまって。今度、うちでご飯でもどうですか"),
        ],
        choiceLabels: [
            "A": "今夜、谷口の家で朝まで話す",
            "B": "今日は帰って、ゆっくり休む",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "なら今夜行くよ。朝まで付き合う"),
                Advice(name: "谷口", text: "本当に？ じゃあ、鍋の用意しとくよ"),
            ],
            "B": [
                Advice(name: "俺", text: "今日は帰って寝るよ。また今度ね"),
                Advice(name: "谷口", text: "わかりました。じゃあ、また今度"),
            ],
        ]
    )

    // MARK: §102 先輩の誘い（週末に不定期に来る軽い気分転換。ボケない・短く）
    private static let weekendInvite = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。先輩が声をかけてきた。"),
            Advice(name: "先輩", text: "今夜、軽く飲みに行かないか。割り勘でいいよ"),
            Advice(name: "谷口", text: "{partner1}は行ってもいいと思ってる。そっちはどうする"),
        ],
        choiceLabels: [
            "A": "先輩と飲みに行く（5,000円）",
            "B": "今夜は断って帰る",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。お願いします"),
                Advice(name: "谷口", text: "じゃあ行こうか"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜はやめておきます。また誘ってください"),
                Advice(name: "先輩", text: "おう、またな"),
            ],
        ]
    )

    /// §102 先輩の誘いの言い換え（場所＝劇場の裏口・夜／選択肢と効果は同じ）。先頭が元の文面。
    static let weekendInviteVariants: [ChoiceEventText] = [
        weekendInvite, weekendInviteAfterShow, weekendInviteRain,
        weekendInviteCleanup, weekendInviteTalk, weekendInviteAfterStage,
        weekendInviteYakitori, weekendInviteCatchup, weekendInvitePayday, weekendInviteLastTrain,
        weekendInviteCheckup, weekendInviteTeishoku, weekendInviteEating, weekendInviteNearby,
        weekendInviteSouvenir, weekendInviteTaisho, weekendInviteGoodNews, weekendInviteSlowMorning,
    ]

    private static let weekendInviteLabels: [String: String] = [
        "A": "先輩と飲みに行く（5,000円）",
        "B": "今夜は断って帰る",
    ]

    private static let weekendInviteAfterShow = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。終演後、先輩が出てきた。"),
            Advice(name: "先輩", text: "今日はお客さんが多くて疲れたな。少し付き合わないか"),
            Advice(name: "谷口", text: "少しなら行ってもいいかな。どうする？"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。少しだけお願いします"),
                Advice(name: "谷口", text: "うん、行こう"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜は帰ります。また声をかけてください"),
                Advice(name: "先輩", text: "わかった。気をつけて帰れよ"),
            ],
        ]
    )

    private static let weekendInviteRain = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。外は雨が降っている。"),
            Advice(name: "先輩", text: "この雨じゃ帰るのも大変だろ。近くの店で雨宿りしていかないか"),
            Advice(name: "谷口", text: "傘、持ってきてないんだよね。どうする？"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。雨がやむまでお願いします"),
                Advice(name: "谷口", text: "助かった。行こう"),
            ],
            "B": [
                Advice(name: "俺", text: "雨が弱いうちに、今夜は帰ります。また誘ってください"),
                Advice(name: "先輩", text: "そうか。風邪ひくなよ"),
            ],
        ]
    )

    private static let weekendInviteCleanup = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。客席の片付けが終わった。"),
            Advice(name: "先輩", text: "片付けお疲れ。このあと何人かで飲みに行くけど、来ないか"),
            Advice(name: "谷口", text: "お腹すいたね。行ってもいいと思うけど、どうする？"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。ご一緒させてください"),
                Advice(name: "谷口", text: "よかった。何食べようか"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜は帰って休みます。また今度お願いします"),
                Advice(name: "先輩", text: "そうか。お疲れさん"),
            ],
        ]
    )

    private static let weekendInviteTalk = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。先輩がひとりで待っていた。"),
            Advice(name: "先輩", text: "ちょっと聞いてほしい話があってさ。飲みながらでいいか"),
            Advice(name: "谷口", text: "先輩、元気なさそうだね。どうする？"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。話、聞かせてください"),
                Advice(name: "先輩", text: "悪いな。助かるよ"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜は帰らないといけなくて。すみません"),
                Advice(name: "先輩", text: "いいよ。また今度な"),
            ],
        ]
    )

    private static let weekendInviteAfterStage = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。着替えて外に出たところだ。"),
            Advice(name: "先輩", text: "お疲れ。いつもの店が今夜は空いてるらしいけど、行かないか"),
            Advice(name: "谷口", text: "明日のバイトは昼からだし、行けなくはないね。どうする？"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。お願いします"),
                Advice(name: "谷口", text: "うん。明日に響かない程度にね"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜は帰って寝ます。また誘ってください"),
                Advice(name: "先輩", text: "わかった。お疲れ"),
            ],
        ]
    )

    // 11/08 候補：+12種（再掲率の対策・docs/invite_variants_score_1108_v0.md）
    private static let weekendInviteYakitori = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。先輩が店のチラシを持っていた。"),
            Advice(name: "先輩", text: "新しくできた焼き鳥の店、行ってみないか。軽く飲もう"),
            Advice(name: "谷口", text: "焼き鳥、いいね。行きたいな"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。焼き鳥、久しぶりです"),
                Advice(name: "谷口", text: "楽しみだね。行こう"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜は帰ります。また誘ってください"),
                Advice(name: "先輩", text: "おう。今度は付き合えよ"),
            ],
        ]
    )

    private static let weekendInviteCatchup = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。先輩が手を上げて近づいてきた。"),
            Advice(name: "先輩", text: "最近ゆっくり話してなかったな。今夜、軽く飲まないか"),
            Advice(name: "谷口", text: "そういえば、最近あまり話してないね。どうする？"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。ぜひお願いします"),
                Advice(name: "先輩", text: "よし。いつもの店でいいな"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜はすみません。次は必ず行きます"),
                Advice(name: "先輩", text: "わかった。楽しみにしてるよ"),
            ],
        ]
    )

    private static let weekendInvitePayday = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。先輩が財布をのぞいていた。"),
            Advice(name: "先輩", text: "やっとバイト代が入ってさ。今夜、飲みに行かないか"),
            Advice(name: "谷口", text: "割り勘なら、こっちも行けるね。どうする？"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。割り勘でお願いします"),
                Advice(name: "谷口", text: "何を頼もうか"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜は節約します。また誘ってください"),
                Advice(name: "先輩", text: "おう。次は来いよ"),
            ],
        ]
    )

    private static let weekendInviteLastTrain = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。先輩が腕時計を見ていた。"),
            Advice(name: "先輩", text: "まだ店が開いてる時間だな。少しだけ飲んでいかないか"),
            Advice(name: "谷口", text: "終電まではまだあるね"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。終電までお願いします"),
                Advice(name: "谷口", text: "うん、時間は見ておくね"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜は早めに帰ります。また誘ってください"),
                Advice(name: "先輩", text: "そうか。気をつけてな"),
            ],
        ]
    )

    private static let weekendInviteCheckup = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。先輩がペットボトルの水を飲んでいた。"),
            Advice(name: "先輩", text: "健康診断で注意されてさ。今夜は軽めにするから付き合ってくれ"),
            Advice(name: "谷口", text: "軽めなら行きやすいね。どうする？"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。軽めでお願いします"),
                Advice(name: "先輩", text: "ああ。烏龍茶も頼むよ"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜は帰ります。お大事にしてください"),
                Advice(name: "先輩", text: "ありがとう。またな"),
            ],
        ]
    )

    private static let weekendInviteTeishoku = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。先輩がスマホで店を調べていた。"),
            Advice(name: "先輩", text: "前に行った定食屋、夜は飲めるらしいんだ。行ってみないか"),
            Advice(name: "谷口", text: "あの店、おいしかったよね。どうする？"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。あの店、また行きたかったんです"),
                Advice(name: "谷口", text: "また唐揚げ食べたいな"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜は帰ります。また今度お願いします"),
                Advice(name: "先輩", text: "おう、また今度な"),
            ],
        ]
    )

    private static let weekendInviteEating = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。先輩がこちらを見て手招きした。"),
            Advice(name: "先輩", text: "最近ちゃんと食べてるか。何か食べながら飲もう"),
            Advice(name: "谷口", text: "たしかに、最近あまり食べてないね。どうする？"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。お腹すいてたんです"),
                Advice(name: "先輩", text: "よし。量の多い店にしよう"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜は帰ります。ちゃんと食べます"),
                Advice(name: "先輩", text: "ならいい。またな"),
            ],
        ]
    )

    private static let weekendInviteNearby = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。先輩が駅とは逆の方を指さした。"),
            Advice(name: "先輩", text: "うちの近所の店、遅くまでやってるんだ。軽く飲んでいかないか"),
            Advice(name: "谷口", text: "先輩の家の近くか。帰りの電車、あるかな"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。帰りの電車は調べておきます"),
                Advice(name: "先輩", text: "最終は遅いから大丈夫だよ"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜は帰ります。遠いので、また今度で"),
                Advice(name: "先輩", text: "おう。またな"),
            ],
        ]
    )

    private static let weekendInviteSouvenir = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。先輩が紙袋を提げていた。"),
            Advice(name: "先輩", text: "実家に帰ってきたんだ。土産を渡したいし、少し飲まないか"),
            Advice(name: "谷口", text: "お土産だって。行こうか？"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。お土産、ありがとうございます"),
                Advice(name: "先輩", text: "大した物じゃないよ。行こう"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜は帰ります。せっかくなのに、すみません"),
                Advice(name: "先輩", text: "じゃあ、土産だけ持っていけ"),
            ],
        ]
    )

    private static let weekendInviteTaisho = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。先輩が壁にもたれて待っていた。"),
            Advice(name: "先輩", text: "いつもの店の大将が、最近顔を見ないって言ってたぞ。行かないか"),
            Advice(name: "谷口", text: "しばらく行ってなかったね。どうする？"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。顔を出しておきたいです"),
                Advice(name: "谷口", text: "大将、元気かな"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜は帰ります。よろしく伝えてください"),
                Advice(name: "先輩", text: "わかった。言っておくよ"),
            ],
        ]
    )

    private static let weekendInviteGoodNews = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。先輩が機嫌よく出てきた。"),
            Advice(name: "先輩", text: "今日いいことがあってさ。誰かと飲みたい気分なんだ"),
            Advice(name: "谷口", text: "先輩、うれしそうだね。どうする？"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。何があったんですか"),
                Advice(name: "先輩", text: "店に着いたら話すよ"),
            ],
            "B": [
                Advice(name: "俺", text: "今夜は帰ります。よかったですね"),
                Advice(name: "先輩", text: "ありがとう。またな"),
            ],
        ]
    )

    private static let weekendInviteSlowMorning = ChoiceEventText(
        title: "先輩から誘い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。先輩が鞄を肩にかけていた。"),
            Advice(name: "先輩", text: "明日は朝がゆっくりなんだ。落ち着いて飲める店に行かないか"),
            Advice(name: "谷口", text: "こっちは明日、朝からバイトだよね。どうする？"),
        ],
        choiceLabels: weekendInviteLabels,
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。早めに切り上げます"),
                Advice(name: "谷口", text: "うん、たまにはいいね"),
            ],
            "B": [
                Advice(name: "俺", text: "明日が早いので帰ります。すみません"),
                Advice(name: "先輩", text: "いいって。またな"),
            ],
        ]
    )

    // MARK: 0011 行けない飲み会（週次抽選・低所持金帯。proposals/0011 レッドチーム済み確定テキストを転記）

    private static let brokeDrinkingInvite = ChoiceEventText(
        title: "月末の飲み会",
        setup: [
            Advice(name: nil, text: "稽古場の帰り道。月末の夜。"),
            Advice(name: "谷口", text: "先輩から飲みの誘いが来た。会費、けっこうするらしいよ"),
            Advice(name: "俺", text: "今月は家賃を払ったら、ほとんど残らないよ"),
            Advice(name: "谷口", text: "{partner1}は顔を出そうかなと思ってる。そっちはどうする"),
        ],
        choiceLabels: [
            "A": "谷口と先輩の飲み会に行く",
            "B": "断って、家で自炊する",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行こう。たまには外で飲みたい"),
                Advice(name: "谷口", text: "よし。帰りは一緒に歩こう"),
            ],
            "B": [
                Advice(name: "俺", text: "今月はやめとく。冷蔵庫の残りで何か作るよ"),
                Advice(name: "谷口", text: "そっか。先輩には、よろしく言っとくよ"),
            ],
        ]
    )

    // MARK: 0013 先輩の名刺（週次抽選・奢られる帯。proposals/0013 レッドチーム済み確定テキストを転記）
    //   第三者「先輩」は漫才の先輩（2026-10-20 オーナー決定で関西弁をやめ、全員標準語）。

    private static let senpaiMeishi = ChoiceEventText(
        title: "先輩のおごり",
        setup: [
            Advice(name: nil, text: "焼肉屋。先輩のおごりの昼。"),
            Advice(name: "先輩", text: "遠慮しないで食べろよ。お前ら、ちゃんと食ってるか"),
            Advice(name: "俺", text: "ありがとうございます。肉は久しぶりです"),
            Advice(name: "先輩", text: "今度、知り合いの集まりがあるんだ。一緒に来るか"),
            Advice(name: "谷口", text: "人の多いとこ、ちょっと苦手なんだ"),
        ],
        choiceLabels: [
            "A": "先輩の集まりについて行く",
            "B": "今日はごちそうになるだけにする",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行かせてください。ちゃんとした服で行きます"),
                Advice(name: "先輩", text: "おう。いろんな人に紹介してやる"),
                Advice(name: "谷口", text: "緊張するけど、がんばろう"),
            ],
            "B": [
                Advice(name: "俺", text: "今回は、ごちそうになるだけにさせてください"),
                Advice(name: "先輩", text: "そうか。じゃあ、もっと食え"),
                Advice(name: "谷口", text: "じゃあ、遠慮なくいただきます"),
            ],
        ]
    )

    // MARK: 0015 畳んだコンビの椅子（週次抽選・芸歴帯。proposals/0015 レッドチーム済み確定テキストを転記）
    //   相性帯差し替え（0-7/8-14/15-20）は本編で足す枠＝MVPは基本プール（谷口）。

    private static let peerFoldedChair = ChoiceEventText(
        title: "同期が辞める日",
        setup: [
            Advice(name: nil, text: "稽古場。同期が辞めると聞いた日。"),
            Advice(name: "谷口", text: "あいつ、来月で辞めて地元に帰るんだって"),
            Advice(name: "俺", text: "そっか。寂しくなるね"),
            Advice(name: "谷口", text: "商店街の手伝い、誰かに継いでほしいらしい。ちゃんと話もしないとね"),
        ],
        choiceLabels: [
            "A": "辞める決心を受け止めて、手伝いを引き継ぐ",
            "B": "まだ辞めるなと、引き止めに行く",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "決めたことなら、受け止めるよ。手伝いは{me}たちで継ぐ"),
                Advice(name: "谷口", text: "じゃあ決まり。しばらく忙しくなるね"),
            ],
            "B": [
                Advice(name: "俺", text: "もう一年だけ、一緒に続けよう"),
                Advice(name: "谷口", text: "……言いたかったこと、言えたね"),
            ],
        ]
    )

    // MARK: 0028 名前の無い予約票（確定発火・選択肢なしフレーバー。proposals/0028 レッドチーム済み確定テキストを転記）
    //   {me}（地の文）／相方の2話者（2026-10-20 オーナー決定で全員標準語）。効果なし＝会話（セットアップ→締め）を送り切って閉じる。

    private static let namelessReservationSlip = ChoiceEventText(
        title: "受付の飴",
        setup: [
            Advice(name: nil, text: "稽古場の受付。昼。"),
            Advice(name: "谷口", text: "来週の稽古場、取っといたよ"),
            Advice(name: "俺", text: "ありがとう。いつも助かる"),
            Advice(name: "谷口", text: "受付の人に飴をもらった。一個あげる"),
            Advice(name: "俺", text: "もらう。帰りにお礼言っておこう"),
        ],
        choiceLabels: [:],
        afterChoice: [:]
    )

    // MARK: 0025 香盤表の一番上（週次・前座帯フレーバー。proposals/0025 レッドチーム済み確定テキストを転記）

    private static let lineupTop = ChoiceEventText(
        title: "一番最初の出番",
        setup: [
            Advice(name: nil, text: "劇場の楽屋。ライブの日の昼。"),
            Advice(name: "谷口", text: "今日、{partner1}たちが一番最初の出番だって"),
            Advice(name: "俺", text: "そっか。緊張するね"),
            Advice(name: "谷口", text: "お昼、軽めにしとこうか。おにぎり買ってきたよ"),
            Advice(name: "俺", text: "ありがとう。一個もらう"),
        ],
        choiceLabels: [:],
        afterChoice: [:]
    )

    // MARK: 0022 撮られる仕事（週次・知名度20-50・選択肢あり。proposals/0022 レッドチーム済み確定テキストを転記）
    //   popup2択イベント（機構実装済み）＝rollOffer 非依存＝golden不変。A の機会費用は体力-15 で近似（週奪いはPhase2）。

    private static let photoShootOffer = ChoiceEventText(
        title: "撮影の話",
        setup: [
            Advice(name: nil, text: "吉竹興行の事務所。昼。"),
            Advice(name: "マネージャー", text: "情報誌の撮影の話が来てる。その週は撮影で埋まるけど、どうする？"),
            Advice(name: "俺", text: "その週は、稽古できないですね"),
            Advice(name: "谷口", text: "撮られるのは慣れてないけど、お金は出るらしいよ"),
        ],
        choiceLabels: [
            "A": "撮影の仕事を引き受ける",
            "B": "断って、いつも通り稽古する",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "受けます。よろしくお願いします"),
                Advice(name: "谷口", text: "じゃあ、髪を切りに行かないとね"),
            ],
            "B": [
                Advice(name: "俺", text: "今回はやめておきます。すみません"),
                Advice(name: "谷口", text: "了解。その分、稽古がんばろう"),
            ],
        ]
    )

    // MARK: 0012 谷口の耳寄りな話（確定発火・金欠帯・選択肢あり。proposals/0012 レッドチーム済み確定テキストを転記）
    //   A は所持金↑・体力↓（夜勤はしんどいが芸人は皆やっている＝相方と会えなくなる前提は置かない）。

    private static let taniguchiShortJob = ChoiceEventText(
        title: "短期バイトの話",
        setup: [
            Advice(name: nil, text: "稽古場。月末の昼。"),
            Advice(name: "谷口", text: "これ見て。倉庫の短期バイト、二人で入らない？"),
            Advice(name: "俺", text: "けっこう稼げるね。でも、夜勤なんだ"),
            Advice(name: "谷口", text: "きついけど、二人なら続けられるよ。稽古は昼にやろう"),
        ],
        choiceLabels: [
            "A": "二人で倉庫の夜勤に入る",
            "B": "今回は断って、今の暮らしを続ける",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "やろう。今はお金が要る"),
                Advice(name: "谷口", text: "決まり。体は削れるけど、稼ごう"),
            ],
            "B": [
                Advice(name: "俺", text: "やめておこう。夜勤が続くのはきつい"),
                Advice(name: "谷口", text: "わかった。お金のことは、また二人で考えよう"),
            ],
        ]
    )

    // MARK: 0016 書けた一本（週次・持ちネタあり・選択肢あり。proposals/0016 レッドチーム済み確定テキストを転記）
    //   B の「翌週のネタ合わせ効果アップ」は翌週バフ機構が要る＝Phase2。本文は"寝かせる"の手触りを保つ。

    private static let wroteOneTonight = ChoiceEventText(
        title: "目が冴えた夜",
        setup: [
            Advice(name: nil, text: "深夜のファミレス。稽古の帰り。"),
            Advice(name: "谷口", text: "なんか今日、目が冴えて仕方ないよ"),
            Advice(name: "俺", text: "もう夜中だよ。明日、起きられる？"),
            Advice(name: "谷口", text: "もう少し粘ろうか。話したいこと、まだあるんだ"),
        ],
        choiceLabels: [
            "A": "勢いのまま、朝まで話し込む",
            "B": "浮かれずに、明日の頭で見直す",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "この勢いのまま、朝まで話そう。今日は話が尽きない"),
                Advice(name: "谷口", text: "よし。始発で帰ろうか"),
            ],
            "B": [
                Advice(name: "俺", text: "浮かれすぎはよくない。明日の頭で見直そう"),
                Advice(name: "谷口", text: "そうだね。よく寝たら、次の稽古もはかどるよ"),
            ],
        ]
    )

    // MARK: 0023 正社員の話（週次・金欠帯・選択肢あり。proposals/0023 レッドチーム済み確定テキストを転記）
    //   第三者「店長」＝標準語。段階2（growthBudget減算＝天井）は規律Aで後日・本文は段階1に対応。

    private static let regularEmployment = ChoiceEventText(
        title: "正社員の話",
        setup: [
            Advice(name: nil, text: "バイト先の休憩室。昼休み。"),
            Advice(name: "店長", text: "正社員にならないか。給料も上がるし、生活も落ち着くよ"),
            Advice(name: "俺", text: "ありがたいです。でも、稽古に行ける日が減りますよね"),
            Advice(name: "谷口", text: "自分の暮らしだし、自分で決めればいいよ"),
        ],
        choiceLabels: [
            "A": "店長の話を受けて正社員になる",
            "B": "断って、今のままバイトを続ける",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "受けます。生活を立て直したいです"),
                Advice(name: "店長", text: "助かるよ。来月から、よろしく頼むね"),
                Advice(name: "谷口", text: "そっか。稽古は、そっちの休みの日にしよう"),
            ],
            "B": [
                Advice(name: "俺", text: "すみません。今のままで続けさせてください"),
                Advice(name: "店長", text: "そうか。じゃあ、これからもよろしくね"),
                Advice(name: "谷口", text: "よく決めたね。これからも一緒にやろう"),
            ],
        ]
    )

    // MARK: 0014 終電までの反省会（週次・前座帯・選択肢あり。proposals/0014 レッドチーム済み確定テキストを転記）
    //   A の「センスまたは発想+2＝プレイヤーが1軸選ぶ」は MVP では weakerSenseIdeaPlus（低い方に決定的加算）に簡略。

    private static let lastTrainReview = ChoiceEventText(
        title: "ライブ帰りの駅",
        setup: [
            Advice(name: nil, text: "駅のホーム。ライブ帰りの夜。"),
            Advice(name: "谷口", text: "今日のお客さん、八人だったね"),
            Advice(name: "俺", text: "うん。……さすがに疲れたね"),
            Advice(name: "谷口", text: "終電まで、まだちょっとあるよ。どうする"),
        ],
        choiceLabels: [
            "A": "悔しさを一人でかみしめて、歩いて帰る",
            "B": "今日のことは忘れて、明日の話をして帰る",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "悔しいから、歩いて帰る。今日は一人で考えたい"),
                Advice(name: "谷口", text: "そっか。悔しいなら、今日はそれでいいよ"),
            ],
            "B": [
                Advice(name: "俺", text: "今日はもう忘れよう。牛丼を食べて、明日の話をしよう"),
                Advice(name: "谷口", text: "いいね。明日のことを考えたら、元気が出るよ"),
            ],
        ]
    )

    // MARK: 0029 三行目を一度で（週次・好調帯フレーバー。proposals/0029 レッドチーム済み確定テキストを転記）

    private static let luckyThirdLine = ChoiceEventText(
        title: "調子のいい週",
        setup: [
            Advice(name: nil, text: "稽古場。昼すぎ。"),
            Advice(name: "谷口", text: "最近、朝起きるのが楽なんだ"),
            Advice(name: "俺", text: "顔色もいいね。よく寝てるの？"),
            Advice(name: "谷口", text: "毎晩、早めに寝てるんだ。そっちも早く寝なよ"),
            Advice(name: "俺", text: "そうする。この調子、続けたいな"),
        ],
        choiceLabels: [:],
        afterChoice: [:]
    )

    // MARK: 0027 楽屋で無言の十分（週次・噛み合い帯フレーバー。proposals/0027 レッドチーム済み確定テキストを転記）

    private static let greenroomSilentTen = ChoiceEventText(
        title: "ライブのあと",
        setup: [
            Advice(name: nil, text: "劇場の楽屋。ライブが終わった後。"),
            Advice(name: "谷口", text: "……今日は、だめだったね"),
            Advice(name: "俺", text: "うん。今は何も考えたくない"),
            Advice(name: "谷口", text: "ちょっと座ってから帰ろうか。缶コーヒー買ってくるよ"),
            Advice(name: "俺", text: "ありがとう。少し休んでから帰ろう"),
        ],
        choiceLabels: [:],
        afterChoice: [:]
    )

    // MARK: - 相方以外の人とのイベント（docs/choice_events_others_v1.md・2026-10-15 オーナー指示）
    //   全員標準語（2026-10-20 オーナー決定）。正典v3（ボケない・日常会話）＋研究 research_event_fun_v0 §4 案A（固有物1つ＋人柄1つ・選択後は反応で返す）。

    // MARK: 0050 会わない週が続いた（途中解散の予告・docs/endings_spec_v1.md §4 逐語。採番は 0041 が使用済みのため 0050）

    private static let riftWarning = ChoiceEventText(
        title: "会わない週が続いた",
        setup: [
            Advice(name: nil, text: "夜。アパートの前。"),
            Advice(name: "谷口", text: "近く通ったから寄ったんだ。最近、全然会ってないね"),
            Advice(name: "俺", text: "そうだね。バイトが続いてた"),
            Advice(name: "谷口", text: "{partner1}も。……ねえ、{partner1}たちこのままでいいのかな"),
        ],
        choiceLabels: [
            "A": "部屋に上がってもらい、夜通し話す",
            "B": "今夜は遅いので、また今度にする",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "上がって。ちゃんと話そう"),
                Advice(name: "谷口", text: "うん。言いたいこと、たまってたんだ"),
            ],
            "B": [
                Advice(name: "俺", text: "今日はもう遅いし、また今度ね"),
                Advice(name: "谷口", text: "……そっか。じゃあ、来週の水曜は空けといて"),
            ],
        ]
    )

    // MARK: 0041 後輩の誘い

    private static let kouhaiInvite = ChoiceEventText(
        title: "後輩の誘い",
        setup: [
            Advice(name: nil, text: "劇場の楽屋。ライブ終わりの夕方。"),
            Advice(name: "浅見", text: "お疲れさまです。今日、初めてこの劇場に出られました"),
            Advice(name: "俺", text: "おめでとう。ずっと出たがってたもんね"),
            Advice(name: "浅見", text: "それで、駅前の『鳥つむぎ』で一杯どうですか。うちの相方も来ます"),
            Advice(name: "谷口", text: "行ったら{partner1}たちのおごりだね。{partner1}も一年目、先輩に唐揚げおごってもらったよ"),
        ],
        choiceLabels: [
            "A": "浅見たちに、鳥つむぎでおごる",
            "B": "今日は断って、まっすぐ帰る",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行こう。今日は{me}たちが出す"),
                Advice(name: "浅見", text: "ありがとうございます。相方、呼んできます"),
                Advice(name: "谷口", text: "やっと、先輩らしいことできるね"),
            ],
            "B": [
                Advice(name: "俺", text: "ごめん、今日は帰る。また今度ね"),
                Advice(name: "浅見", text: "分かりました。次の出番の後に、また声かけます"),
                Advice(name: "谷口", text: "帰ってよく寝よう。……ちょっと悪いことしちゃったね"),
            ],
        ]
    )

    // MARK: 0042 先輩の誘い

    private static let senpaiAllNight = ChoiceEventText(
        title: "先輩の誘い",
        setup: [
            Advice(name: nil, text: "劇場のロビー。最後の出番が終わった夜。"),
            Advice(name: "堀口", text: "お前ら、このあと空いてるか。朝までやってるもつ鍋屋に行くぞ"),
            Advice(name: "俺", text: "堀口さん、明日も早いんじゃないですか"),
            Advice(name: "堀口", text: "明日は昼からだから平気だ。売れなかった頃の話、聞かせてやる"),
            Advice(name: "谷口", text: "堀口さんの昔の話、ためになるよ。けど、朝までは体きついね"),
        ],
        choiceLabels: [
            "A": "朝まで堀口さんについて行く",
            "B": "今日は遠慮して帰る",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "ご一緒します。朝まで付き合います"),
                Advice(name: "堀口", text: "よし。じゃあ、俺が一年目の頃の話からな"),
                Advice(name: "谷口", text: "話、忘れないうちにメモしとこう"),
            ],
            "B": [
                Advice(name: "俺", text: "すみません、今日は帰ります"),
                Advice(name: "堀口", text: "おう。また誘うからな"),
            ],
        ]
    )

    // MARK: 0043 片付けの手伝い

    private static let stageCrewChairs = ChoiceEventText(
        title: "片付けの手伝い",
        setup: [
            Advice(name: nil, text: "劇場の客席。ライブが終わった後。"),
            Advice(name: "柏木", text: "ごめん、片付けの人が一人休みでさ。椅子を並べ直すの、手伝ってくれる？"),
            Advice(name: "俺", text: "全部ですか。二百席ありますよね"),
            Advice(name: "柏木", text: "二人いれば三十分で終わるよ。支配人にも、名前を伝えておくから"),
            Advice(name: "谷口", text: "{partner1}、前のバイトで椅子並べてたから、慣れてるんだ"),
        ],
        choiceLabels: [
            "A": "二人で客席の椅子を並べ直す",
            "B": "お礼を言って、先に帰る",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "やります。端の列から並べます"),
                Advice(name: "柏木", text: "助かった。二人の名前、ちゃんと覚えたよ"),
                Advice(name: "谷口", text: "本当に三十分で終わったね。けっこう疲れたよ"),
            ],
            "B": [
                Advice(name: "俺", text: "すみません、今日は先に帰ります"),
                Advice(name: "柏木", text: "いいよいいよ。お疲れさま"),
                Advice(name: "谷口", text: "じゃあ、駅まで一緒に帰ろうか"),
            ],
        ]
    )

    // MARK: 0044 ハガキの仕分け

    private static let writerPostcards = ChoiceEventText(
        title: "ハガキの仕分け",
        setup: [
            Advice(name: nil, text: "喫茶店。作家の戸田さんに呼ばれた昼。"),
            Advice(name: "戸田", text: "深夜ラジオに届くハガキの仕分け、手伝ってくれないかな。週に一回、夜中なんだ"),
            Advice(name: "俺", text: "夜中ですか。お金は出ますか"),
            Advice(name: "戸田", text: "少しだけど出すよ。夜食も付くから、気軽においで"),
            Advice(name: "谷口", text: "{partner1}、夜はすぐ眠くなるんだ。そっちが決めていいよ"),
        ],
        choiceLabels: [
            "A": "ハガキの仕分けを引き受ける",
            "B": "夜は練習に使いたいと断る",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "やります。来週からお願いします"),
                Advice(name: "戸田", text: "助かるよ。思ってるより、ハガキは多いからね"),
                Advice(name: "谷口", text: "夜食、{partner1}の分も残しといてね"),
            ],
            "B": [
                Advice(name: "俺", text: "すみません。夜は二人で練習したいんです"),
                Advice(name: "戸田", text: "分かった。夜の練習、がんばってね"),
                Advice(name: "谷口", text: "じゃあ、夜は毎日うちに集合ね"),
            ],
        ]
    )

    // MARK: 0045 同期からの誘い

    private static let doukiJointLive = ChoiceEventText(
        title: "同期からの誘い",
        setup: [
            Advice(name: nil, text: "公園のベンチ。同期の真鍋と会った昼。"),
            Advice(name: "真鍋", text: "今度、二組で小さい会場を借りて、ライブをやらないか"),
            Advice(name: "俺", text: "会場代は、いくらかかるの？"),
            Advice(name: "真鍋", text: "二組で割って、一組一万円だ。お客さんを三十人呼べたら赤字にはならない"),
            Advice(name: "谷口", text: "真鍋とやるの？ あの人たちには、負けたくない"),
        ],
        choiceLabels: [
            "A": "真鍋たちと二組でライブをやる",
            "B": "お金が厳しいので、今回は断る",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "やろう。チラシは{me}が作る"),
                Advice(name: "真鍋", text: "決まりだな。三十人、両方で呼ぼう"),
                Advice(name: "谷口", text: "知り合い、全員に声をかけるよ"),
            ],
            "B": [
                Advice(name: "俺", text: "ごめん、今回はやめておく。お金が厳しいんだ"),
                Advice(name: "真鍋", text: "そうか。会場は、他の組を誘ってみる"),
                Advice(name: "谷口", text: "次に誘われた時のために、二人で貯めとこうね"),
            ],
        ]
    )

    // MARK: 0046 棚卸しの夜

    private static let baitoInventory = ChoiceEventText(
        title: "棚卸しの夜",
        setup: [
            Advice(name: nil, text: "バイト先のファミレス。閉店後の夜。"),
            Advice(name: "矢島", text: "来週の木曜、夜通しで棚卸しがあるんだ。入れないかな"),
            Advice(name: "俺", text: "夜通しですか。次の日は昼から稽古なんです"),
            Advice(name: "矢島", text: "深夜の手当がつくから、いつもの倍近く出るよ。無理なら他を当たる"),
        ],
        choiceLabels: [
            "A": "夜通しの棚卸しに入る",
            "B": "次の日の稽古のために断る",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "入ります。今月、ちょうど厳しかったので"),
                Advice(name: "矢島", text: "助かるよ。夜食は出すからね"),
            ],
            "B": [
                Advice(name: "俺", text: "すみません。次の日の稽古に、ちゃんと出たいんです"),
                Advice(name: "矢島", text: "分かった。体は大事にしてね"),
            ],
        ]
    )

    // MARK: 0047 母からの電話

    private static let homecomingCall = ChoiceEventText(
        title: "母からの電話",
        setup: [
            Advice(name: nil, text: "アパートの部屋。年末の夕方。"),
            Advice(name: "母", text: "お正月は帰ってくるの？ お父さん、毎日カレンダーを見てるよ"),
            Advice(name: "俺", text: "まだ分からない。稽古もあるし"),
            Advice(name: "母", text: "切符、今のうちに取れば安いって。顔だけでも見せなさい"),
            Advice(name: "谷口", text: "帰ったらいいよ。{partner1}も大阪に帰ろうかな"),
        ],
        choiceLabels: [
            "A": "正月は実家に帰る",
            "B": "帰らずに、こっちで稽古する",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "帰るよ。切符、明日取る"),
                Advice(name: "母", text: "よかった。お父さんにも言っておくね"),
                Advice(name: "谷口", text: "三日くらい、ゆっくりしてきなよ"),
            ],
            "B": [
                Advice(name: "俺", text: "ごめん、今年は帰らない。春には一回帰るから"),
                Advice(name: "母", text: "そう。体だけは気をつけてね"),
                Advice(name: "谷口", text: "じゃあ、正月も稽古だね。お母さんには、ちゃんと電話しときなよ"),
            ],
        ]
    )

    // MARK: 0048 いつものお客さん

    private static let regularFanOranges = ChoiceEventText(
        title: "いつものお客さん",
        setup: [
            Advice(name: nil, text: "劇場の出口。昼の部が終わった後。"),
            Advice(name: "佐伯", text: "今日もよかったよ。このみかん、二人で食べて"),
            Advice(name: "俺", text: "佐伯さん、いつもありがとうございます"),
            Advice(name: "佐伯", text: "今度、友だちも連れてくるからね"),
            Advice(name: "谷口", text: "出口に残って、お客さんに挨拶してこうか。バイト、遅れるかもしれないけど"),
        ],
        choiceLabels: [
            "A": "出口に残ってお客さんに挨拶する",
            "B": "バイトに間に合うよう急いで出る",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "残ろう。一人ずつお礼を言おう"),
                Advice(name: "佐伯", text: "次は友だちに、二人の名前を教えておくね"),
                Advice(name: "谷口", text: "バイト先には、遅れるって電話しとくよ"),
            ],
            "B": [
                Advice(name: "俺", text: "すみません、今日はバイトなので急ぎます"),
                Advice(name: "佐伯", text: "いいのよ。また来るからね"),
            ],
        ]
    )

    // MARK: 0049 ライブのチケット

    private static let officeTicketQuota = ChoiceEventText(
        title: "ライブのチケット",
        setup: [
            Advice(name: nil, text: "事務所。来月のライブの話をされた昼。"),
            Advice(name: "中条", text: "来月の事務所ライブ、一組十枚ずつチケットを売ってほしいの"),
            Advice(name: "俺", text: "十枚ですか。売れなかった分は、どうなりますか"),
            Advice(name: "中条", text: "残った分は、出る人で買い取りなの。ごめんね"),
            Advice(name: "谷口", text: "駅前で手売りしたら、なんとかなるよ"),
        ],
        choiceLabels: [
            "A": "意地でも売り切ると決めて、駅前で手売りする",
            "B": "見栄を張らず、売れ残りは正直に買い取る",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "週末、駅前に立とう。二人で声をかけよう"),
                Advice(name: "谷口", text: "がんばろう。知らない人に声をかけるの、初めてだよ"),
            ],
            "B": [
                Advice(name: "俺", text: "見栄は張らず、売れなかった分は正直に買い取ります"),
                Advice(name: "中条", text: "分かった。じゃあ十枚、先に渡しておくね"),
                Advice(name: "谷口", text: "空いた週末は、二人で稽古だね"),
            ],
        ]
    )

    // ===== 芸人の暮らしのイベント 第2束（docs/choice_events_more_v1.md・2026-10-16）=====
    // 正典v3（キャラ会話はボケない・日常会話）。新しい人物は架空（石黒・宮内・小野寺・駅員・野々村）。第三者は標準語。

    // MARK: 0051 夏祭りの営業

    private static let summerFestivalGig = ChoiceEventText(
        title: "夏祭りの営業",
        setup: [
            Advice(name: nil, text: "稽古場。事務所の中条さんから電話が来た昼。"),
            Advice(name: "中条", text: "来月、ショッピングモールの夏祭りで、外のステージに出てほしいの"),
            Advice(name: "俺", text: "外ですか。昼の一番暑い時間ですよね"),
            Advice(name: "中条", text: "二時から三回。一組一万二千円で、お弁当も出るよ"),
            Advice(name: "谷口", text: "日なたで三回はきついね。けど、ちゃんとお金になるよ"),
        ],
        choiceLabels: [
            "A": "夏祭りのステージに出る",
            "B": "断って、その日は家で休む",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "出ます。三回とも二人で行きます"),
                Advice(name: "中条", text: "ありがとう。帽子とタオルは、自分で持ってきてね"),
                Advice(name: "谷口", text: "帰りに冷たいものを食べようね。日焼け止めも買わないと"),
            ],
            "B": [
                Advice(name: "俺", text: "すみません。今月は体を休めたいんです"),
                Advice(name: "中条", text: "分かった。秋のお祭りの時に、また声をかけるね"),
                Advice(name: "谷口", text: "その日は家で、冷房つけて寝とくよ"),
            ],
        ]
    )

    // MARK: 0052 同期がテレビに出た夜

    private static let doukiOnTV = ChoiceEventText(
        title: "同期のテレビ",
        setup: [
            Advice(name: nil, text: "アパートの部屋。テレビをつけた夜。"),
            Advice(name: "谷口", text: "あ、石黒たちだ。夜の番組に出てる"),
            Advice(name: "俺", text: "本当だ。同期で最初のテレビだね"),
            Advice(name: "谷口", text: "昼にメールが来てたんだ。見てくれって"),
            Advice(name: "俺", text: "そっか。ちゃんと映ってるね"),
            Advice(name: "谷口", text: "……石黒たち、先に行っちゃったね"),
        ],
        choiceLabels: [
            "A": "素直に祝って、番組を最後まで二人で見る",
            "B": "悔しさを燃料に、テレビを消してネタ合わせをする",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "最後まで見よう。終わったら石黒に連絡する"),
                Advice(name: "谷口", text: "うん。石黒、ずっと緊張した顔してるね"),
            ],
            "B": [
                Advice(name: "俺", text: "消そう。一本だけネタ合わせして、今日はもう寝よう"),
                Advice(name: "谷口", text: "……悔しいね。おめでとうは、明日言う"),
            ],
        ]
    )

    // MARK: 0053 いつもの劇場の改装

    private static let theaterRenovation = ChoiceEventText(
        title: "劇場の改装",
        setup: [
            Advice(name: nil, text: "劇場のロビー。張り紙が出た昼。"),
            Advice(name: "宮内", text: "来月から二か月、改装で劇場を閉めるの。椅子と空調を新しくするんだって"),
            Advice(name: "俺", text: "二か月もですか。その間の出番は、どうなりますか"),
            Advice(name: "宮内", text: "隣町の劇場なら、出られる日を紹介できるよ。電車で四十分かかるけど"),
            Advice(name: "谷口", text: "電車代は毎週かかるね。けど、向こうのお客さんに見てもらえるよ"),
        ],
        choiceLabels: [
            "A": "隣町の劇場に通って出る",
            "B": "劇場が開くまで、公園で自分たちだけでやる",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "紹介してください。隣町に通います"),
                Advice(name: "宮内", text: "伝えておくね。向こうは客席が広いよ"),
                Advice(name: "谷口", text: "定期券、買ったほうが安いかもしれないね"),
            ],
            "B": [
                Advice(name: "俺", text: "二か月は、公園で二人で練習します"),
                Advice(name: "宮内", text: "分かった。新しい椅子、楽しみにしててね"),
                Advice(name: "谷口", text: "公園なら、お金もかからないしね"),
            ],
        ]
    )

    // MARK: 0054 同級生が客席に

    private static let classmateInAudience = ChoiceEventText(
        title: "高校の同級生",
        setup: [
            Advice(name: nil, text: "劇場の出口。夜の部が終わった後。"),
            Advice(name: "小野寺", text: "久しぶり。高校で同じクラスだった小野寺だよ"),
            Advice(name: "俺", text: "小野寺？ 来てくれたんだ"),
            Advice(name: "小野寺", text: "会社の同期と五人で来た。このあと飲みに行くから、一緒に来いよ"),
            Advice(name: "谷口", text: "{partner1}はどっちでもいいよ。行くなら、明日の稽古に遅れないでね"),
        ],
        choiceLabels: [
            "A": "小野寺たちの飲み会に行く",
            "B": "今日は断って、谷口と帰る",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行くよ。少しだけね"),
                Advice(name: "小野寺", text: "よし。会社の人に、次のライブのことを話しておくよ"),
                Advice(name: "谷口", text: "また明日ね。飲みすぎないでね"),
            ],
            "B": [
                Advice(name: "俺", text: "ごめん、今日は帰る。また見に来て"),
                Advice(name: "小野寺", text: "分かった。今度、ご飯にゆっくり行こう"),
                Advice(name: "谷口", text: "いいの？ 帰りにコンビニに寄ってこう"),
            ],
        ]
    )

    // MARK: 0055 相方の熱

    private static let partnerFever = ChoiceEventText(
        title: "相方の熱",
        setup: [
            Advice(name: nil, text: "稽古場。谷口から電話が来た朝。"),
            Advice(name: "谷口", text: "ごめん、熱が出てしまった。三十八度ある"),
            Advice(name: "俺", text: "大丈夫？ 病院は行ったの？"),
            Advice(name: "谷口", text: "昼から行く。今日の稽古、休ませて"),
            Advice(name: "俺", text: "分かった。何か要るものある？"),
            Advice(name: "谷口", text: "寝てれば治る。そっちは気にしないで、練習してて"),
        ],
        choiceLabels: [
            "A": "飲み物と果物を買って、谷口の家に行く",
            "B": "一人で稽古場に残って練習する",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "今から行く。スポーツドリンクとりんご、買っていく"),
                Advice(name: "谷口", text: "来てくれたんだ。部屋、散らかってるけど上がって"),
            ],
            "B": [
                Advice(name: "俺", text: "分かった。今日は一人でやっておく"),
                Advice(name: "谷口", text: "うん。治ったら、すぐ追いつくよ"),
            ],
        ]
    )

    // MARK: 0056 なくしたノート

    private static let lostNotebook = ChoiceEventText(
        title: "なくしたノート",
        setup: [
            Advice(name: nil, text: "駅の忘れ物の窓口。朝。"),
            Advice(name: "谷口", text: "二人のノート、ゆうべの電車の網棚に置いてきてしまったんだ"),
            Advice(name: "俺", text: "組んだ日から書いてるノートだよね"),
            Advice(name: "駅員", text: "終点の駅に届いているそうです。取りに行くなら、今日中にお願いします"),
            Advice(name: "谷口", text: "終点まで一時間かかるんだ。本当にごめん"),
        ],
        choiceLabels: [
            "A": "終点の駅までノートを取りに行く",
            "B": "あきらめて、新しいノートを買う",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "取りに行こう。今日の稽古は夕方からにする"),
                Advice(name: "谷口", text: "ありがとう。電車代は{partner1}が出すよ"),
            ],
            "B": [
                Advice(name: "俺", text: "もういい。新しいノートを買って、一から書こう"),
                Advice(name: "谷口", text: "うん。今度のは、表に二人の名前を書いとくよ"),
            ],
        ]
    )

    // MARK: 0057 年末のライブ

    private static let yearEndLive = ChoiceEventText(
        title: "年末のライブ",
        setup: [
            Advice(name: nil, text: "劇場の楽屋。年末のライブが終わった夜。"),
            Advice(name: "野々村", text: "このあと、事務所の打ち上げがある。会費は一人五千円だ"),
            Advice(name: "俺", text: "野々村さん、事務所の人は全員来るんですか"),
            Advice(name: "野々村", text: "社長も来る。来年の話も、そこで出るかもしれないな"),
            Advice(name: "谷口", text: "年越しそば、まだ食べてないね。駅前の店、今日は遅くまで開いてるよ"),
        ],
        choiceLabels: [
            "A": "打ち上げに最後まで残る",
            "B": "二人で駅前のそば屋に行く",
        ],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。最後までいます"),
                Advice(name: "野々村", text: "よし。社長には、俺から二人の名前を伝えておく"),
                Advice(name: "谷口", text: "そばは、また今度だね"),
            ],
            "B": [
                Advice(name: "俺", text: "すみません、今年は二人で帰ります"),
                Advice(name: "野々村", text: "そうか。よいお年を"),
                Advice(name: "谷口", text: "店、まだ開いててよかったね。熱いうちに食べよう"),
            ],
        ]
    )
}
