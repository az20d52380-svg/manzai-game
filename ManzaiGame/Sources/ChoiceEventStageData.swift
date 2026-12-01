// ChoiceEventStageData.swift（tools/gen_stage_events.py の生成物＝手で編集しない）
// 時期別イベントの本文。docs の下書き（events_mid_1130_draft／events_rivals_seniors_1130_draft／late_game_events_draft_1107）をそのまま写す。

import GameCore

extension ChoiceEventData {
    static func stageText(for kind: ChoiceEventKind) -> ChoiceEventText? {
        switch kind {
        case .stageM1: return stageM1Text
        case .stageM2: return stageM2Text
        case .stageM3: return stageM3Text
        case .stageM4: return stageM4Text
        case .stageM5: return stageM5Text
        case .stageM6: return stageM6Text
        case .stageM7: return stageM7Text
        case .stageM8: return stageM8Text
        case .stageM9: return stageM9Text
        case .stageM10: return stageM10Text
        case .stageM13: return stageM13Text
        case .stageM11: return stageM11Text
        case .stageM12: return stageM12Text
        case .stageM14: return stageM14Text
        case .stageM15: return stageM15Text
        case .stageM16: return stageM16Text
        case .stageM17: return stageM17Text
        case .stageM18: return stageM18Text
        case .stageM19: return stageM19Text
        case .stageM20: return stageM20Text
        case .stageD1: return stageD1Text
        case .stageD2: return stageD2Text
        case .stageD3: return stageD3Text
        case .stageD4: return stageD4Text
        case .stageD5: return stageD5Text
        case .stageD6: return stageD6Text
        case .stageD7: return stageD7Text
        case .stageD8: return stageD8Text
        case .stageS1: return stageS1Text
        case .stageS2: return stageS2Text
        case .stageS3: return stageS3Text
        case .stageS4: return stageS4Text
        case .stageS5: return stageS5Text
        case .stageS6: return stageS6Text
        case .stageN1: return stageN1Text
        case .stageN2: return stageN2Text
        case .stageN3: return stageN3Text
        case .stageN4: return stageN4Text
        case .stageN5: return stageN5Text
        case .stageN6: return stageN6Text
        case .stageN7: return stageN7Text
        case .stageN8: return stageN8Text
        case .stageN9: return stageN9Text
        case .stageN10: return stageN10Text
        case .stageN11: return stageN11Text
        case .stageN12: return stageN12Text
        case .stageN13: return stageN13Text
        case .stageN14: return stageN14Text
        case .stageN15: return stageN15Text
        case .stageN16: return stageN16Text
        case .stageN17: return stageN17Text
        case .stageN18: return stageN18Text
        case .stageN19: return stageN19Text
        case .stageN20: return stageN20Text
        default: return nil
        }
    }

    static func stageBackdrop(for kind: ChoiceEventKind) -> EventBackdrop? {
        switch kind {
        case .stageM1: return .init(.gakuya, .day)
        case .stageM2: return .init(.apartment, .night)
        case .stageM3: return .init(.office, .day)
        case .stageM4: return .init(.street, .night)
        case .stageM5: return .init(.office, .day)
        case .stageM6: return .init(.famires, .day)
        case .stageM7: return .init(.street, .day)
        case .stageM8: return .init(.gakuya, .day)
        case .stageM9: return .init(.apartment, .night)
        case .stageM10: return .init(.theater, .evening)
        case .stageM13: return .init(.gakuya, .night)
        case .stageM11: return .init(.office, .day)
        case .stageM12: return .init(.street, .night)
        case .stageM14: return .init(.street, .morning)
        case .stageM15: return .init(.kissaten, .day)
        case .stageM16: return .init(.keikoba, .morning)
        case .stageM17: return .init(.street, .morning)
        case .stageM18: return .init(.keikoba, .night)
        case .stageM19: return .init(.gakuya, .day)
        case .stageM20: return .init(.theater, .day)
        case .stageD1: return .init(.gakuya, .day)
        case .stageD2: return .init(.theater, .evening)
        case .stageD3: return .init(.street, .night)
        case .stageD4: return .init(.office, .day)
        case .stageD5: return .init(.keikoba, .night)
        case .stageD6: return .init(.street, .night)
        case .stageD7: return .init(.gakuya, .morning)
        case .stageD8: return .init(.theaterOutside, .night)
        case .stageS1: return .init(.theaterOutside, .day)
        case .stageS2: return .init(.gakuya, .day)
        case .stageS3: return .init(.keikoba, .evening)
        case .stageS4: return .init(.famires, .day)
        case .stageS5: return .init(.keikoba, .night)
        case .stageS6: return .init(.keikoba, .day)
        case .stageN1: return .init(.theater, .day)
        case .stageN2: return .init(.office, .evening)
        case .stageN3: return .init(.theater, .morning)
        case .stageN4: return .init(.gakuya, .day)
        case .stageN5: return .init(.keikoba, .evening)
        case .stageN6: return .init(.theater, .day)
        case .stageN7: return .init(.theater, .day)
        case .stageN8: return .init(.keikoba, .day)
        case .stageN9: return .init(.theater, .evening)
        case .stageN10: return .init(.street, .night)
        case .stageN11: return .init(.famires, .evening)
        case .stageN12: return .init(.office, .evening)
        case .stageN13: return .init(.gakuya, .day)
        case .stageN14: return .init(.office, .day)
        case .stageN15: return .init(.office, .day)
        case .stageN16: return .init(.theater, .night)
        case .stageN17: return .init(.theater, .day)
        case .stageN18: return .init(.keikoba, .day)
        case .stageN19: return .init(.office, .morning)
        case .stageN20: return .init(.theater, .evening)
        default: return nil
        }
    }

    private static let stageM1Text = ChoiceEventText(
        title: "初めての大きな番組",
        setup: [
            Advice(name: nil, text: "テレビ局の楽屋。収録の前。"),
            Advice(name: "日高", text: "今日は後ろの段の端の席です。話を振られたら短めにお願いします"),
            Advice(name: "谷口", text: "出る人が二十人もいるんだね"),
            Advice(name: "俺", text: "一言でも話せたらいいな"),
            Advice(name: "日高", text: "収録は二時間です。飲み物はそこにあります"),
        ],
        choiceLabels: ["A": "手を挙げて、自分から話す", "B": "話を振られた時だけ答える"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "緊張して、何を言ったか覚えてないよ"),
                Advice(name: "谷口", text: "でも一回、ちゃんと映ってたよ"),
            ],
            "B": [
                Advice(name: "日高", text: "お疲れさまでした。落ち着いていましたね"),
                Advice(name: "谷口", text: "また呼んでもらえるといいね"),
            ],
        ]
    )

    private static let stageM2Text = ChoiceEventText(
        title: "放送の夜の電話",
        setup: [
            Advice(name: nil, text: "アパート。放送の夜。"),
            Advice(name: "母", text: "今夜の番組、近所の人にも教えたからね"),
            Advice(name: "俺", text: "後ろの方に、少し映るだけだよ"),
            Advice(name: "母", text: "それでもいいの。録画もしたから"),
            Advice(name: "谷口", text: "お母さん、楽しみにしてくれてるね"),
        ],
        choiceLabels: ["A": "放送を見て、終わったら母に電話する", "B": "放送は見ないで、早く寝る"],
        afterChoice: [
            "A": [
                Advice(name: "母", text: "お父さんも、ずっと画面の前にいたよ"),
                Advice(name: "俺", text: "そうか。また出られるように頑張るよ"),
            ],
            "B": [
                Advice(name: "俺", text: "自分の顔を見るのは、まだ照れくさいな"),
                Advice(name: "谷口", text: "明日、お母さんに感想を聞こう"),
            ],
        ]
    )

    private static let stageM3Text = ChoiceEventText(
        title: "前の段が一つ空いた",
        setup: [
            Advice(name: nil, text: "テレビ局の廊下。収録の前。"),
            Advice(name: "日高", text: "今日は前の段が一つ空いています。どちらか一人、座りますか"),
            Advice(name: "谷口", text: "一人だけなんだね"),
            Advice(name: "俺", text: "どっちが座る？"),
            Advice(name: "谷口", text: "{partner1}は、どっちでもいいよ"),
        ],
        choiceLabels: ["A": "{me}が前の段に座る", "B": "谷口に前の段を譲る"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "{me}が前に行く。後ろで見ててくれ"),
                Advice(name: "谷口", text: "うん。終わったら感想を言うね"),
            ],
            "B": [
                Advice(name: "俺", text: "谷口が行って。きっと向いてる"),
                Advice(name: "谷口", text: "ありがとう。頑張ってくる"),
            ],
        ]
    )

    private static let stageM4Text = ChoiceEventText(
        title: "深夜まで待つロケ",
        setup: [
            Advice(name: nil, text: "地方の商店街。夜十時。"),
            Advice(name: "宇野", text: "前の撮影が延びていて、お二人の番は深夜になりそうです"),
            Advice(name: "谷口", text: "待つのは平気だけど、明日の朝も早いよね"),
            Advice(name: "俺", text: "始発で帰れば、昼の出番には間に合う"),
            Advice(name: "宇野", text: "本当にすみません。どうされますか"),
        ],
        choiceLabels: ["A": "深夜まで待って撮影に出る", "B": "事情を話して、今日は帰らせてもらう"],
        afterChoice: [
            "A": [
                Advice(name: "宇野", text: "助かります。寒いので、これをどうぞ"),
                Advice(name: "谷口", text: "温かいお茶だ。ありがとうございます"),
            ],
            "B": [
                Advice(name: "俺", text: "すみません。明日の朝の出番があるので"),
                Advice(name: "宇野", text: "分かりました。また別の回でお願いします"),
            ],
        ]
    )

    private static let stageM5Text = ChoiceEventText(
        title: "同じ土曜に二つの話",
        setup: [
            Advice(name: nil, text: "事務所の会議室。昼。"),
            Advice(name: "中条", text: "同じ土曜に、二つ話が来ています。地方のお祭りと、テレビの収録です"),
            Advice(name: "俺", text: "どう違うんですか"),
            Advice(name: "中条", text: "お祭りはギャラがいいです。テレビは少ないけど、多くの人に見てもらえます"),
            Advice(name: "谷口", text: "どっちも、ありがたい話だね"),
        ],
        choiceLabels: ["A": "お祭りの仕事に行く", "B": "テレビの収録に行く"],
        afterChoice: [
            "A": [
                Advice(name: "中条", text: "分かりました。朝が早いので、前の晩は早めに寝てください"),
                Advice(name: "谷口", text: "今月の家賃、これで安心だね"),
            ],
            "B": [
                Advice(name: "中条", text: "分かりました。お祭りの方は、別の組に回します"),
                Advice(name: "俺", text: "よろしくお願いします"),
            ],
        ]
    )

    private static let stageM6Text = ChoiceEventText(
        title: "老人ホームのお昼",
        setup: [
            Advice(name: nil, text: "老人ホームの食堂。昼前。"),
            Advice(name: "坂口", text: "今日はありがとうございました。皆さん、とても喜んでいました"),
            Advice(name: "谷口", text: "前の席の方、ずっと手をたたいてくれてたね"),
            Advice(name: "坂口", text: "よかったら、お昼をご一緒にいかがですか"),
            Advice(name: "俺", text: "この後、夕方に劇場の出番があるんです"),
        ],
        choiceLabels: ["A": "お昼を一緒に食べていく", "B": "お礼を言って、劇場へ向かう"],
        afterChoice: [
            "A": [
                Advice(name: "坂口", text: "皆さん、お二人と話したがってたんですよ"),
                Advice(name: "谷口", text: "若いころの話、たくさん聞けたね"),
            ],
            "B": [
                Advice(name: "俺", text: "すみません。また呼んでください"),
                Advice(name: "坂口", text: "はい。お待ちしています"),
            ],
        ]
    )

    private static let stageM7Text = ChoiceEventText(
        title: "会場は隣の駅",
        setup: [
            Advice(name: nil, text: "知らない町の駅前。昼。"),
            Advice(name: "谷口", text: "地図だと、ここが会場のはずなんだけど"),
            Advice(name: "俺", text: "隣の駅の公民館だった。今、気づいた"),
            Advice(name: "谷口", text: "始まるまで、あと二十分だよ"),
            Advice(name: "俺", text: "電車を待つと間に合わないな"),
        ],
        choiceLabels: ["A": "タクシーで会場まで急ぐ", "B": "先方に電話して、出番を後ろにしてもらう"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "乗ろう。お金はなんとかする"),
                Advice(name: "谷口", text: "運転手さん、急ぎでお願いします"),
            ],
            "B": [
                Advice(name: "俺", text: "正直に電話して、順番を替えてもらおう"),
                Advice(name: "谷口", text: "謝るのは二人でね"),
            ],
        ]
    )

    private static let stageM8Text = ChoiceEventText(
        title: "初めて「師匠」と呼ばれる",
        setup: [
            Advice(name: nil, text: "劇場の楽屋。開演前。"),
            Advice(name: "森下", text: "今日からこの劇場に出る森下です。よろしくお願いします、師匠"),
            Advice(name: "谷口", text: "師匠だって。初めて言われたね"),
            Advice(name: "俺", text: "師匠か。くすぐったいな"),
            Advice(name: "森下", text: "いけませんでしたか。何とお呼びすればいいですか"),
        ],
        choiceLabels: ["A": "師匠のままでいいと、そのまま受ける", "B": "師匠はまだ早いと、さんづけにしてもらう"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "……いや、それでいい。困ったら何でも聞いて"),
                Advice(name: "谷口", text: "師匠って呼ばれて、うれしそうだね"),
            ],
            "B": [
                Advice(name: "俺", text: "さんで十分だよ。師匠はまだ早い"),
                Advice(name: "森下", text: "分かりました。よろしくお願いします"),
            ],
        ]
    )

    private static let stageM9Text = ChoiceEventText(
        title: "番組で名前を出した後輩",
        setup: [
            Advice(name: nil, text: "アパート。夜。電話が鳴った。"),
            Advice(name: "浅見", text: "今日の番組で、お二人の名前を出してしまいました。すみません"),
            Advice(name: "谷口", text: "見てたよ。お世話になった先輩って言ってくれたね"),
            Advice(name: "俺", text: "謝ることじゃないよ"),
            Advice(name: "浅見", text: "よかったです。事務所に問い合わせも来たそうです"),
        ],
        choiceLabels: ["A": "お礼に、今度ご飯をおごると約束する", "B": "浮かれずに、明日もいつもの稽古をする"],
        afterChoice: [
            "A": [
                Advice(name: "浅見", text: "本当ですか。楽しみにしています"),
                Advice(name: "谷口", text: "約束したからね。忘れないでよ"),
            ],
            "B": [
                Advice(name: "俺", text: "ありがたいな。明日もいつもどおり稽古しよう"),
                Advice(name: "谷口", text: "そうだね。浮かれないでおこう"),
            ],
        ]
    )

    private static let stageM10Text = ChoiceEventText(
        title: "後輩のライブの受付",
        setup: [
            Advice(name: nil, text: "劇場の事務室。夕方。"),
            Advice(name: "浅見", text: "来月、初めて自分たちだけのライブをやります"),
            Advice(name: "谷口", text: "おめでとう。もうそこまで来たんだね"),
            Advice(name: "浅見", text: "受付の人が足りなくて。手伝ってもらえませんか"),
            Advice(name: "俺", text: "その日は、稽古の日だな"),
        ],
        choiceLabels: ["A": "二人で受付を手伝う", "B": "頼みは断り、自分たちの稽古を優先する"],
        afterChoice: [
            "A": [
                Advice(name: "浅見", text: "ありがとうございます。心強いです"),
                Advice(name: "谷口", text: "お客さん、たくさん来るといいね"),
            ],
            "B": [
                Advice(name: "俺", text: "ごめん。その夜は、自分たちの稽古に使いたい"),
                Advice(name: "浅見", text: "分かりました。ほかを当たってみます"),
            ],
        ]
    )

    private static let stageM13Text = ChoiceEventText(
        title: "後輩の服が無い",
        setup: [
            Advice(name: nil, text: "劇場の楽屋。夜。"),
            Advice(name: "森下", text: "来週、初めてテレビに出ます。でも、ちゃんとした服がなくて"),
            Advice(name: "谷口", text: "{partner1}たちも、最初は困ったよね"),
            Advice(name: "森下", text: "どこで買えばいいのかも、分からないんです"),
            Advice(name: "俺", text: "来週か。急だな"),
        ],
        choiceLabels: ["A": "先輩として、新しい上着を一着買ってあげる", "B": "店の場所だけ教えて、自分で選ばせる"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "先輩だからな。一着買ってあげるよ"),
                Advice(name: "谷口", text: "……大丈夫？ 今月も苦しいのに"),
            ],
            "B": [
                Advice(name: "俺", text: "駅前に安い店がある。自分で選ぶのも勉強だよ"),
                Advice(name: "森下", text: "はい。明日、行ってみます"),
            ],
        ]
    )

    private static let stageM11Text = ChoiceEventText(
        title: "新しい担当",
        setup: [
            Advice(name: nil, text: "事務所の応接室。昼。"),
            Advice(name: "堤", text: "今月から担当になった堤です。よろしくお願いします"),
            Advice(name: "谷口", text: "よろしくお願いします。前の人には、お世話になりました"),
            Advice(name: "堤", text: "最初に聞かせてください。テレビと劇場、どちらを増やしたいですか"),
            Advice(name: "俺", text: "急に聞かれると、迷いますね"),
        ],
        choiceLabels: ["A": "テレビの仕事を増やしてもらう", "B": "劇場の出番を増やしてもらう"],
        afterChoice: [
            "A": [
                Advice(name: "堤", text: "分かりました。オーディションの話を集めます"),
                Advice(name: "谷口", text: "忙しくなりそうだね"),
            ],
            "B": [
                Advice(name: "堤", text: "分かりました。劇場の方と話してみます"),
                Advice(name: "俺", text: "よろしくお願いします"),
            ],
        ]
    )

    private static let stageM12Text = ChoiceEventText(
        title: "今年も準決勝で",
        setup: [
            Advice(name: nil, text: "大会会場の外。結果が出た夜。"),
            Advice(name: "谷口", text: "今年も、準決勝までだったね"),
            Advice(name: "俺", text: "また、ここで止まったな"),
            Advice(name: "谷口", text: "事務所の人にも、準決勝の常連って言われちゃった"),
            Advice(name: "俺", text: "言われても仕方ないな"),
        ],
        choiceLabels: ["A": "今夜のうちに、来年のことを話し合う", "B": "今夜は何も考えずに、帰って寝る"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "帰る前に、来年のことを話そう"),
                Advice(name: "谷口", text: "うん。駅前のファミレスで話そうか"),
            ],
            "B": [
                Advice(name: "俺", text: "今日は帰って寝よう。話すのは明日だ"),
                Advice(name: "谷口", text: "そうだね。お腹もすいたし"),
            ],
        ]
    )

    private static let stageM14Text = ChoiceEventText(
        title: "負けた翌朝の営業",
        setup: [
            Advice(name: nil, text: "営業先へ向かう車の中。朝。"),
            Advice(name: "中条", text: "昨日の今日で、ごめんなさい。今日は駅前の広場で三回です"),
            Advice(name: "谷口", text: "昨日のこと、夢にまで出てきたよ"),
            Advice(name: "俺", text: "{me}も、あまり寝てない"),
            Advice(name: "中条", text: "つらければ、一回だけにしてもらいます"),
        ],
        choiceLabels: ["A": "予定どおり三回とも出る", "B": "一回だけにしてもらう"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "三回とも出ます。動いていた方が楽です"),
                Advice(name: "中条", text: "分かりました。終わったらすぐ送ります"),
            ],
            "B": [
                Advice(name: "中条", text: "先方には伝えておきます"),
                Advice(name: "谷口", text: "ありがとうございます。少し休めます"),
            ],
        ]
    )

    private static let stageM15Text = ChoiceEventText(
        title: "相手の家への挨拶",
        setup: [
            Advice(name: nil, text: "喫茶店。日曜の昼。"),
            Advice(name: "相手の父", text: "この仕事は、この先も続けるつもりですか"),
            Advice(name: "俺", text: "はい。続けるつもりです"),
            Advice(name: "相手の父", text: "収入が安定しないと聞きます。そこが心配で"),
            Advice(name: "千尋", text: "この人なりに、ちゃんと考えてるよ"),
        ],
        choiceLabels: ["A": "今の仕事と収入を、正直に全部話す", "B": "仕事が安定してから、改めて来ると伝える"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "去年の収入と、今の仕事を全部お話しします"),
                Advice(name: "相手の父", text: "……分かりました。正直に話してくれてよかった"),
            ],
            "B": [
                Advice(name: "俺", text: "もう少し仕事が安定してから、改めて伺います"),
                Advice(name: "千尋", text: "分かった。待ってるね"),
            ],
        ]
    )

    private static let stageM16Text = ChoiceEventText(
        title: "谷口に子どもが生まれる",
        setup: [
            Advice(name: nil, text: "稽古場。朝。"),
            Advice(name: "谷口", text: "来月、子どもが生まれるんだ"),
            Advice(name: "俺", text: "本当か。おめでとう"),
            Advice(name: "谷口", text: "ありがとう。それで、しばらく夜の出番を減らしたいんだ"),
            Advice(name: "俺", text: "夜が減ると、二人の収入も減るな"),
        ],
        choiceLabels: ["A": "夜の出番を減らして、昼の仕事を探す", "B": "生まれるまでは、今の予定で続けてもらう"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "中条さんに話して、昼の仕事を探してもらおう"),
                Advice(name: "谷口", text: "ありがとう。本当に助かるよ"),
            ],
            "B": [
                Advice(name: "俺", text: "生まれるまでは、今の予定でいけるか"),
                Advice(name: "谷口", text: "うん……。生まれたら、また相談させて"),
            ],
        ]
    )

    private static let stageM17Text = ChoiceEventText(
        title: "父の店番",
        setup: [
            Advice(name: nil, text: "実家の店先。朝。"),
            Advice(name: "父", text: "腰を痛めてね。一週間だけ、店番を頼めないかな"),
            Advice(name: "俺", text: "一週間か。劇場の出番が三つあるんだ"),
            Advice(name: "母", text: "無理なら、近所の人に頼むから"),
            Advice(name: "父", text: "そうだな。無理はしなくていい"),
        ],
        choiceLabels: ["A": "出番を替えてもらい、一週間店番をする", "B": "今は舞台を休めないと、断る"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "出番は谷口と相談して、替えてもらうよ"),
                Advice(name: "父", text: "助かる。昼は母さんが作るから"),
            ],
            "B": [
                Advice(name: "俺", text: "ごめん。今は舞台を休めないんだ"),
                Advice(name: "母", text: "いいのよ。近所の人に頼むから"),
            ],
        ]
    )

    private static let stageM18Text = ChoiceEventText(
        title: "連絡と領収書",
        setup: [
            Advice(name: nil, text: "稽古場。夜。"),
            Advice(name: "谷口", text: "最近、事務所からの連絡が全部{partner1}に来るんだ"),
            Advice(name: "俺", text: "そうなのか。知らなかった"),
            Advice(name: "谷口", text: "領収書の整理も、{partner1}が全部やってる。少し大変で"),
            Advice(name: "俺", text: "言ってくれればよかったのに"),
        ],
        choiceLabels: ["A": "今日から、連絡と領収書を半分ずつ持つ", "B": "今週は忙しいので、来月に話そうと言う"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "今日から半分ずつにしよう。分け方を紙に書くよ"),
                Advice(name: "谷口", text: "ありがとう。気が楽になった"),
            ],
            "B": [
                Advice(name: "俺", text: "ごめん、今週は手が回らない。来月に話そう"),
                Advice(name: "谷口", text: "……分かった。来月ね"),
            ],
        ]
    )

    private static let stageM19Text = ChoiceEventText(
        title: "事務所の外の集まり",
        setup: [
            Advice(name: nil, text: "よその劇場の楽屋。終演後。"),
            Advice(name: "瀬川", text: "同じ年ごろの人で、月に一回集まって話す会があるんです"),
            Advice(name: "谷口", text: "事務所が違う人たちですか"),
            Advice(name: "瀬川", text: "はい。仕事の話や、劇場の話をしています"),
            Advice(name: "俺", text: "みんな顔が広いんだな。{me}たちだけ出遅れてる気がする"),
        ],
        choiceLabels: ["A": "置いていかれたくなくて、次の会に行く", "B": "意地でも、二人のやり方を通す"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行きます。置いていかれたくないので"),
                Advice(name: "瀬川", text: "来週の水曜です。場所は後で送ります"),
            ],
            "B": [
                Advice(name: "俺", text: "ありがたいですけど、{me}たちは二人でやってみます"),
                Advice(name: "瀬川", text: "分かりました。気が向いたら、いつでも"),
            ],
        ]
    )

    private static let stageM20Text = ChoiceEventText(
        title: "同期の結婚式の司会",
        setup: [
            Advice(name: nil, text: "劇場の廊下。昼。"),
            Advice(name: "三好", text: "来年の春に結婚するんだ。式の司会を、二人に頼みたくて"),
            Advice(name: "谷口", text: "おめでとう。でも、司会なんてしたことないよ"),
            Advice(name: "三好", text: "知らない人に頼むより、二人がいいんだ"),
            Advice(name: "俺", text: "その日、劇場の出番はどうだったかな"),
        ],
        choiceLabels: ["A": "出番を替えてもらい、司会を引き受ける", "B": "出番があるので、客として出席する"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "出番は替えてもらう。やらせてくれ"),
                Advice(name: "三好", text: "ありがとう。ずっと覚えておくよ"),
            ],
            "B": [
                Advice(name: "俺", text: "出番が抜けられない。式には必ず行くよ"),
                Advice(name: "三好", text: "分かった。来てくれるだけでうれしい"),
            ],
        ]
    )

    private static let stageD1Text = ChoiceEventText(
        title: "同じ劇場の同期",
        setup: [
            Advice(name: nil, text: "劇場の楽屋。出番前の昼。"),
            Advice(name: "真鍋", text: "同じ劇場の同期は、うちと二組だけらしいな"),
            Advice(name: "谷口", text: "真鍋くんたちも、ここに出てたんだ"),
            Advice(name: "真鍋", text: "稽古場、二組で借りれば半分で済む。一緒に借りないか"),
            Advice(name: "俺", text: "週に何回くらい？"),
            Advice(name: "真鍋", text: "週に二回、夜の三時間だ"),
        ],
        choiceLabels: ["A": "二組で稽古場を借りる", "B": "同期とは組まず、自分たちだけで稽古する"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "借りよう。夜なら{me}たちも空いてる"),
                Advice(name: "真鍋", text: "決まりだな。鍵は交代で取りに行こう"),
            ],
            "B": [
                Advice(name: "俺", text: "ありがとう。でも、真鍋たちとは別にやりたい"),
                Advice(name: "真鍋", text: "そうか。負けないからな"),
            ],
        ]
    )

    private static let stageD2Text = ChoiceEventText(
        title: "掲示板の名前",
        setup: [
            Advice(name: nil, text: "劇場の掲示板の前。夕方。"),
            Advice(name: "谷口", text: "来月から、真鍋くんたちは上の劇場に出るんだって"),
            Advice(name: "俺", text: "本当だ。名前が上の段にある"),
            Advice(name: "谷口", text: "同じ時期に始めたのにね"),
            Advice(name: "真鍋", text: "見たか。まだ実感がないんだ"),
        ],
        choiceLabels: ["A": "素直に、おめでとうと言う", "B": "悔しいと正直に言って、その足で稽古場へ"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "おめでとう。来月、見に行くよ"),
                Advice(name: "真鍋", text: "ありがとう。お前らもすぐ来いよ"),
                Advice(name: "谷口", text: "うん。追いつくからね"),
            ],
            "B": [
                Advice(name: "俺", text: "おめでとう。正直、悔しいよ"),
                Advice(name: "真鍋", text: "……そうか。待ってるからな"),
                Advice(name: "谷口", text: "今日は遅くまでやろう"),
            ],
        ]
    )

    private static let stageD3Text = ChoiceEventText(
        title: "予選のメール",
        setup: [
            Advice(name: nil, text: "稽古場からの帰り道。夜。"),
            Advice(name: "谷口", text: "真鍋くんから。予選、二回戦も通ったって"),
            Advice(name: "俺", text: "{me}たちは一回戦だったね"),
            Advice(name: "谷口", text: "返事、なんて送ろうか"),
            Advice(name: "俺", text: "おめでとうは送ろう"),
            Advice(name: "谷口", text: "来年は、{partner1}たちも通りたいね"),
        ],
        choiceLabels: ["A": "焦りを力にして、朝も稽古する", "B": "人は人と割り切って、今のまま続ける"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "正直、焦ってる。明日から朝も一時間やろう"),
                Advice(name: "谷口", text: "うん。バイトの前にね"),
            ],
            "B": [
                Advice(name: "俺", text: "真鍋たちは真鍋たちだ。{me}たちの速さでいこう"),
                Advice(name: "谷口", text: "そうだね。焦っても仕方ないね"),
            ],
        ]
    )

    private static let stageD4Text = ChoiceEventText(
        title: "来なくなった同期",
        setup: [
            Advice(name: nil, text: "事務所の廊下。昼。"),
            Advice(name: "石黒", text: "真鍋、最近は同期の集まりに来ないんだ"),
            Advice(name: "谷口", text: "毎週テレビに出てるもんね"),
            Advice(name: "石黒", text: "忙しいのは分かる。でも、少し寂しいな"),
            Advice(name: "俺", text: "最近、話してないね"),
        ],
        choiceLabels: ["A": "自分から真鍋に連絡する", "B": "意地を張って、向こうからの連絡を待つ"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "劇場に出る日を教えてって、メールしてみる"),
                Advice(name: "真鍋", text: "連絡ありがとう。来週の土曜、劇場に出るよ"),
            ],
            "B": [
                Advice(name: "俺", text: "こっちから連絡するのは、なんだか悔しいな。稽古しよう"),
                Advice(name: "谷口", text: "……うん。会った時に、ちゃんと話そうね"),
            ],
        ]
    )

    private static let stageD5Text = ChoiceEventText(
        title: "コント大会の夜",
        setup: [
            Advice(name: nil, text: "稽古場。夜九時。"),
            Advice(name: "谷口", text: "真鍋くんたち、コント大会で優勝したって"),
            Advice(name: "俺", text: "さっき、スマホに出てた"),
            Advice(name: "谷口", text: "すごいね。……でも、悔しい"),
            Advice(name: "俺", text: "{me}も悔しい"),
            Advice(name: "谷口", text: "おめでとうって、まだ打てない"),
        ],
        choiceLabels: ["A": "スマホを伏せて、遅くまで稽古場に残る", "B": "素直におめでとうを送る"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "今夜は見ない。悔しいうちに、もう少し残ろう"),
                Advice(name: "谷口", text: "うん。負けたくない"),
            ],
            "B": [
                Advice(name: "俺", text: "おめでとうって送ろう。真鍋たちの力だよ"),
                Advice(name: "谷口", text: "うん。同期が売れるのは、うれしい"),
            ],
        ]
    )

    private static let stageD6Text = ChoiceEventText(
        title: "祝いの席の帰り道",
        setup: [
            Advice(name: nil, text: "祝いの会の店の前。夜。"),
            Advice(name: "真鍋", text: "来てくれてありがとう。二人の顔を見て、ほっとした"),
            Advice(name: "谷口", text: "呼んでくれてうれしかったよ"),
            Advice(name: "真鍋", text: "優勝してから、同期と話すのが少し怖かったんだ"),
            Advice(name: "俺", text: "どうして？"),
            Advice(name: "真鍋", text: "差がついたと思われるのが嫌でさ。俺たち、同期だよな"),
        ],
        choiceLabels: ["A": "同期だと答えて、劇場に誘う", "B": "悔しかったと正直に話す"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "同期だよ。来月の劇場、見に来て"),
                Advice(name: "真鍋", text: "必ず行く。前の列に座る"),
            ],
            "B": [
                Advice(name: "俺", text: "同期だよ。悔しいから、稽古を増やしてる"),
                Advice(name: "真鍋", text: "それを聞けてよかった。待ってるよ"),
            ],
        ]
    )

    private static let stageD7Text = ChoiceEventText(
        title: "特番の控室",
        setup: [
            Advice(name: nil, text: "テレビ局の控室。収録前の朝。"),
            Advice(name: "真鍋", text: "今日の進行、うちなんだ。よろしくな"),
            Advice(name: "谷口", text: "真鍋くんが進行なんだね。心強いよ"),
            Advice(name: "真鍋", text: "二人の劇場のこと、番組で話してもいいか"),
            Advice(name: "俺", text: "いいの？ 時間、少ないんでしょ"),
            Advice(name: "真鍋", text: "少しならある。何を話すか決めておいてくれ"),
        ],
        choiceLabels: ["A": "劇場の話をしてもらう", "B": "時間は若い出演者に回してもらう"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "お願い。来月の劇場の日を言いたい"),
                Advice(name: "真鍋", text: "分かった。最後に聞くよ"),
            ],
            "B": [
                Advice(name: "俺", text: "今日はいいよ。若い人たちに回して"),
                Advice(name: "真鍋", text: "そうか。次は二人の出る番組で会おう"),
                Advice(name: "谷口", text: "うん。帰ったら稽古しようね"),
            ],
        ]
    )

    private static let stageD8Text = ChoiceEventText(
        title: "真鍋が舞台を降りる",
        setup: [
            Advice(name: nil, text: "劇場の楽屋口。冬の夜。"),
            Advice(name: "真鍋", text: "来年から、舞台は降りる。番組を作る側に回るんだ"),
            Advice(name: "谷口", text: "そっか。決めたんだね"),
            Advice(name: "真鍋", text: "最後の舞台は、この劇場でやる。見に来てくれるか"),
            Advice(name: "俺", text: "いつ？"),
            Advice(name: "真鍋", text: "来月の最後の土曜だ"),
        ],
        choiceLabels: ["A": "最後の舞台を客席で見る", "B": "花を贈り、その日は稽古をする"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行く。前の列で見るよ"),
                Advice(name: "真鍋", text: "ありがとう。二人には見てほしかった"),
            ],
            "B": [
                Advice(name: "俺", text: "その日は稽古がある。花を贈るね"),
                Advice(name: "真鍋", text: "十分だ。二人は続けてくれよ"),
                Advice(name: "谷口", text: "うん。続けるよ"),
            ],
        ]
    )

    private static let stageS1Text = ChoiceEventText(
        title: "先輩の公演の手伝い",
        setup: [
            Advice(name: nil, text: "劇場の裏口。昼。"),
            Advice(name: "野々村", text: "来月、うちの公演がある。手伝える日はあるか"),
            Advice(name: "谷口", text: "何をすればいいですか"),
            Advice(name: "野々村", text: "荷物運びと受付だ。三週間、空いてる日だけでいい"),
            Advice(name: "俺", text: "バイトのない日なら、行けると思います"),
        ],
        choiceLabels: ["A": "裏方に徹して、空いてる日は全部手伝う", "B": "手伝う代わりに、本番で一言話させてほしいと頼む"],
        afterChoice: [
            "A": [
                Advice(name: "野々村", text: "助かる。この礼は、いつか返すよ"),
                Advice(name: "谷口", text: "がんばります"),
            ],
            "B": [
                Advice(name: "俺", text: "本番の日に、少しだけ前に出させてもらえませんか"),
                Advice(name: "野々村", text: "受付が先だ。終わりの挨拶だけ、出してやる"),
            ],
        ]
    )

    private static let stageS2Text = ChoiceEventText(
        title: "定食の勘定",
        setup: [
            Advice(name: nil, text: "劇場の楽屋。昼。"),
            Advice(name: "谷口", text: "この前の定食、野々村さんはお金を借りて払ってたらしいよ"),
            Advice(name: "俺", text: "え、あの日の？"),
            Advice(name: "谷口", text: "公演を手伝ったお礼だったんだって"),
            Advice(name: "俺", text: "知らなかった。どうしよう"),
        ],
        choiceLabels: ["A": "次の公演も手伝って返す", "B": "次からは、自分の分は自分で払うと決める"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "次の公演も手伝おう。それで返そう"),
                Advice(name: "谷口", text: "うん。受付なら、もう慣れてるしね"),
            ],
            "B": [
                Advice(name: "俺", text: "次からは自分の分は自分で払おう。先輩に借金はさせたくない"),
                Advice(name: "谷口", text: "うん。言い出しにくいけど、ちゃんと言おう"),
            ],
        ]
    )

    private static let stageS3Text = ChoiceEventText(
        title: "手伝いを頼まれる",
        setup: [
            Advice(name: nil, text: "稽古場の入口。夕方。"),
            Advice(name: "浅見", text: "来月、はじめて自分たちの公演をやります"),
            Advice(name: "谷口", text: "浅見くん、おめでとう"),
            Advice(name: "浅見", text: "それで、受付と荷物運びの人が足りないんです"),
            Advice(name: "俺", text: "何日くらい？"),
            Advice(name: "浅見", text: "本番の前の三日間です"),
        ],
        choiceLabels: ["A": "三日間、手伝いに行く", "B": "本番の日だけ行き、自分たちの公演の準備を急ぐ"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "行くよ。受付なら慣れてる"),
                Advice(name: "浅見", text: "ありがとうございます。助かります"),
            ],
            "B": [
                Advice(name: "俺", text: "本番の日だけ行くよ。{me}たちも、準備を始めないと"),
                Advice(name: "浅見", text: "はい。本番の日、待っています"),
                Advice(name: "谷口", text: "先を越されたね。急ごう"),
            ],
        ]
    )

    private static let stageS4Text = ChoiceEventText(
        title: "受け取ってもらえない勘定",
        setup: [
            Advice(name: nil, text: "駅前の定食屋。昼。"),
            Advice(name: "野々村", text: "久しぶりだな。浅見たちの公演、手伝ったんだってな"),
            Advice(name: "谷口", text: "はい。昔、野々村さんにしてもらったので"),
            Advice(name: "俺", text: "今日は{me}たちに払わせてください"),
            Advice(name: "野々村", text: "いらない。気持ちだけもらっておく"),
        ],
        choiceLabels: ["A": "言われたとおり、ごちそうになる", "B": "今日だけは引かずに払う"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "分かりました。今日はごちそうになります"),
                Advice(name: "野々村", text: "その分、浅見たちに奢ってやれ"),
            ],
            "B": [
                Advice(name: "俺", text: "今日だけは引けません。払わせてください"),
                Advice(name: "野々村", text: "……頑固になったな。今日だけだぞ"),
            ],
        ]
    )

    private static let stageS5Text = ChoiceEventText(
        title: "遅くに来た後輩",
        setup: [
            Advice(name: nil, text: "稽古場。閉める前の夜。"),
            Advice(name: "浅見", text: "遅くにすみません。解散しようか、迷っています"),
            Advice(name: "俺", text: "何かあったの？"),
            Advice(name: "浅見", text: "相方の家の事情です。続けるなら、遠くから通うことになります"),
            Advice(name: "谷口", text: "二人で話はしたの？"),
            Advice(name: "浅見", text: "まだです。先に、お二人に聞きたくて"),
        ],
        choiceLabels: ["A": "期限を決めて続けてみたらと言う", "B": "二人で決めたことを応援すると言う"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "一年だけと決めて、続けてみたら"),
                Advice(name: "浅見", text: "一年……。相方に話してみます"),
            ],
            "B": [
                Advice(name: "俺", text: "二人で決めて。どっちになっても応援する"),
                Advice(name: "浅見", text: "ありがとうございます。今夜、話します"),
                Advice(name: "谷口", text: "{partner1}たちも、まだまだ続けようね"),
            ],
        ]
    )

    private static let stageS6Text = ChoiceEventText(
        title: "見学したい若い二人",
        setup: [
            Advice(name: nil, text: "稽古場。昼。"),
            Advice(name: "大塚", text: "若いコンビが、お二人の稽古を見学したいそうです"),
            Advice(name: "谷口", text: "{partner1}たちの稽古を？"),
            Advice(name: "大塚", text: "はい。浅見さんに勧められたそうです"),
            Advice(name: "俺", text: "今日は短い稽古ですよ"),
            Advice(name: "大塚", text: "それでいいそうです。入口で待っています"),
        ],
        choiceLabels: ["A": "見学してもらい、終わったら少し話す", "B": "今日は断り、来週にしてもらう"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "どうぞ。終わったら、少し話そう"),
                Advice(name: "谷口", text: "緊張するね。でも、うれしいね"),
            ],
            "B": [
                Advice(name: "俺", text: "今日は二人で集中したいです。来週なら大丈夫です"),
                Advice(name: "大塚", text: "伝えておきます"),
                Advice(name: "谷口", text: "来週までに、もっと稽古しておこう"),
            ],
        ]
    )

    private static let stageN1Text = ChoiceEventText(
        title: "小さな取材",
        setup: [
            Advice(name: nil, text: "劇場の応接室。昼。"),
            Advice(name: "真壁", text: "十年以上続けている理由を聞かせてください"),
            Advice(name: "谷口", text: "改めて聞かれると、照れるね"),
            Advice(name: "俺", text: "うれしいけど、振り返るのはまだ早い気もする"),
        ],
        choiceLabels: ["A": "照れくさいけど、これまでを二人で話す", "B": "振り返るのはまだ早いと断る"],
        afterChoice: [
            "A": [
                Advice(name: "谷口", text: "最初の舞台の話からしようか"),
                Advice(name: "真壁", text: "いい話が聞けました。記事にします"),
            ],
            "B": [
                Advice(name: "俺", text: "すみません。振り返るのは、もう少し先にさせてください"),
                Advice(name: "真壁", text: "分かりました。また機会があれば"),
            ],
        ]
    )

    private static let stageN2Text = ChoiceEventText(
        title: "ラジオの代役",
        setup: [
            Advice(name: nil, text: "事務所の電話口。夕方。"),
            Advice(name: "中条", text: "隣の県の局で、桐山さんの番組の代役を探しているんです"),
            Advice(name: "谷口", text: "一時間なら、できると思う"),
            Advice(name: "俺", text: "明日の朝だと、今夜のうちに移動だな"),
        ],
        choiceLabels: ["A": "今夜のうちに電車で向かう", "B": "断って、今夜は家で休む"],
        afterChoice: [
            "A": [
                Advice(name: "中条", text: "助かります。桐山さんにも伝えます"),
                Advice(name: "俺", text: "電車の中で寝ておこう"),
            ],
            "B": [
                Advice(name: "俺", text: "今回は見送らせてください"),
                Advice(name: "中条", text: "分かりました。次の機会に"),
            ],
        ]
    )

    private static let stageN3Text = ChoiceEventText(
        title: "小学校の公演",
        setup: [
            Advice(name: nil, text: "劇場の事務室。朝。"),
            Advice(name: "大塚", text: "地元の小学校から公演の依頼です。午前と午後の二回です"),
            Advice(name: "谷口", text: "子どもの前に立つのは初めてだね"),
            Advice(name: "俺", text: "うまくやれるか、自信がないな"),
            Advice(name: "大塚", text: "先生は、ぜひ二回ともと言っています"),
        ],
        choiceLabels: ["A": "午前も午後も、二回とも行く", "B": "自信がないので、今回は断る"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "二回とも行きます"),
                Advice(name: "谷口", text: "一日がかりだね。頑張ろう"),
            ],
            "B": [
                Advice(name: "俺", text: "今回は見送らせてください。慣れてからにします"),
                Advice(name: "大塚", text: "分かりました。先生に伝えます"),
            ],
        ]
    )

    private static let stageN4Text = ChoiceEventText(
        title: "若手大会の審査員",
        setup: [
            Advice(name: nil, text: "会場の控室。昼。"),
            Advice(name: "岡部", text: "今日の若手大会、審査員が二人急に来られなくなったんです"),
            Advice(name: "谷口", text: "二人で審査員席に座るってことですか"),
            Advice(name: "岡部", text: "はい。経験のある方にお願いしたいんです"),
        ],
        choiceLabels: ["A": "審査員を引き受ける", "B": "断って、今日は帰って休む"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "緊張しますけど、若い人たちを見てみたいです"),
                Advice(name: "谷口", text: "うん。勉強になるはず"),
            ],
            "B": [
                Advice(name: "俺", text: "まだ出る側でいたいです"),
                Advice(name: "岡部", text: "分かりました"),
            ],
        ]
    )

    private static let stageN5Text = ChoiceEventText(
        title: "稽古場の更新",
        setup: [
            Advice(name: nil, text: "稽古場の入口。夕方。"),
            Advice(name: "大塚", text: "来月から、稽古場の使用料が少し上がります"),
            Advice(name: "谷口", text: "続けられない額じゃないけど"),
            Advice(name: "俺", text: "どうしようか"),
        ],
        choiceLabels: ["A": "今のまま借り続ける", "B": "安い会場に移る"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "ここが一番、声が通る"),
                Advice(name: "谷口", text: "分かった。二人で割ろう"),
            ],
            "B": [
                Advice(name: "谷口", text: "通うのは少し遠くなるね"),
                Advice(name: "俺", text: "少しの間、我慢しよう"),
            ],
        ]
    )

    private static let stageN6Text = ChoiceEventText(
        title: "声がかすれる",
        setup: [
            Advice(name: nil, text: "舞台袖。本番前。"),
            Advice(name: "谷口", text: "今日は声が出にくいんだ"),
            Advice(name: "俺", text: "喉が荒れてるな。無理をしない方がいい"),
            Advice(name: "谷口", text: "でも、出たいんだ"),
        ],
        choiceLabels: ["A": "谷口の気持ちを立てて、いつもどおり出る", "B": "止めて、今日の出番は休ませる"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "分かった。いつもどおりいこう"),
                Advice(name: "谷口", text: "ありがとう。最後までやるよ"),
            ],
            "B": [
                Advice(name: "俺", text: "今日は休もう。大塚さんに話してくる"),
                Advice(name: "谷口", text: "……悔しいけど、そうする"),
            ],
        ]
    )

    private static let stageN7Text = ChoiceEventText(
        title: "客席が空いた日",
        setup: [
            Advice(name: nil, text: "劇場の客席。昼。"),
            Advice(name: "大塚", text: "今日は平日で、昼の客席があまり埋まっていません"),
            Advice(name: "谷口", text: "それでも、来てくれた人にはちゃんと見せたいな"),
            Advice(name: "俺", text: "でも夜の回もあるし、少し疲れてるんだよな"),
        ],
        choiceLabels: ["A": "昼の回もいつもどおり出る", "B": "昼の回を短くしてもらい、夜まで休む"],
        afterChoice: [
            "A": [
                Advice(name: "谷口", text: "前の列の人、最後まで残ってくれてるね"),
                Advice(name: "俺", text: "ありがたいな"),
            ],
            "B": [
                Advice(name: "俺", text: "昼は短くしてもらって、夜まで休もう"),
                Advice(name: "谷口", text: "そうだね。少し残念だけど、休んでおこう"),
            ],
        ]
    )

    private static let stageN8Text = ChoiceEventText(
        title: "谷口にナレーションの話",
        setup: [
            Advice(name: nil, text: "稽古場。昼。"),
            Advice(name: "谷口", text: "前に会った制作会社から、ナレーションの話があったんだ"),
            Advice(name: "俺", text: "いい話じゃないか"),
            Advice(name: "谷口", text: "コンビの稽古と重なる日があるんだ"),
        ],
        choiceLabels: ["A": "谷口に受けるよう勧める", "B": "コンビの稽古を優先する"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "重なる日は{me}が合わせる。やってみて"),
                Advice(name: "谷口", text: "ありがとう。頑張るよ"),
            ],
            "B": [
                Advice(name: "谷口", text: "そうだね。まずは二人の舞台が先だ"),
                Advice(name: "俺", text: "落ち着いたらまた考えよう"),
            ],
        ]
    )

    private static let stageN9Text = ChoiceEventText(
        title: "ファンレター",
        setup: [
            Advice(name: nil, text: "劇場の事務室。夕方。"),
            Advice(name: "大塚", text: "手紙が届いています。もう何年も見てくれている方からです"),
            Advice(name: "谷口", text: "読んでいい？"),
            Advice(name: "俺", text: "もうすぐ出番だけど、どうしようか"),
        ],
        choiceLabels: ["A": "今、二人で読む", "B": "気持ちが揺れないよう、舞台の後までしまっておく"],
        afterChoice: [
            "A": [
                Advice(name: "谷口", text: "この手紙、結成の頃のことも書いてある"),
                Advice(name: "俺", text: "大事に取っておこう"),
            ],
            "B": [
                Advice(name: "俺", text: "読んだら泣きそうだ。舞台が終わるまで、しまっておこう"),
                Advice(name: "谷口", text: "分かった。今日は舞台で返そう"),
            ],
        ]
    )

    private static let stageN10Text = ChoiceEventText(
        title: "商店街の店主の言葉",
        setup: [
            Advice(name: nil, text: "商店街の店先。夜。"),
            Advice(name: "店主", text: "稽古の帰りかい。最近、二人とも顔色がいいね"),
            Advice(name: "谷口", text: "そう見えますか"),
            Advice(name: "店主", text: "うん。前は疲れて見えたから、安心したよ"),
        ],
        choiceLabels: ["A": "頼みごとはせず、お礼だけ言って帰る", "B": "思い切って公演のチラシを頼む"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "ありがとうございます。最近は無理しないようにしてて"),
                Advice(name: "店主", text: "それがいい。体を大事にね"),
            ],
            "B": [
                Advice(name: "谷口", text: "図々しいんですけど、公演のチラシを貼ってもらえますか"),
                Advice(name: "店主", text: "いいよ。持っておいで"),
            ],
        ]
    )

    private static let stageN11Text = ChoiceEventText(
        title: "定食屋の前で",
        setup: [
            Advice(name: nil, text: "定食屋の前。夕方。"),
            Advice(name: "野々村", text: "久しぶり。まだ劇場に出てるのか"),
            Advice(name: "谷口", text: "はい。毎月、出ています"),
            Advice(name: "野々村", text: "それなら、知り合いの店の開店祝いに出てくれないか"),
        ],
        choiceLabels: ["A": "話を聞く", "B": "仕事は自分たちで探すと断る"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "ぜひ、詳しくお願いします"),
                Advice(name: "野々村", text: "連絡先を渡しておく"),
            ],
            "B": [
                Advice(name: "俺", text: "ありがたいですが、今回は自分たちで探します"),
                Advice(name: "野々村", text: "そうか。頑張れ"),
            ],
        ]
    )

    private static let stageN12Text = ChoiceEventText(
        title: "年末の事務所の幹事",
        setup: [
            Advice(name: nil, text: "事務所の会議室。夕方。"),
            Advice(name: "中条", text: "年末の事務所の集まり、幹事を決めたいんです"),
            Advice(name: "谷口", text: "石黒さんも来るよね"),
            Advice(name: "俺", text: "段取りが多いな"),
        ],
        choiceLabels: ["A": "幹事を引き受ける", "B": "別の人に回す"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "分かりました。やります"),
                Advice(name: "中条", text: "ありがとう。助かります"),
            ],
            "B": [
                Advice(name: "俺", text: "今回は、ほかの方にお願いできませんか"),
                Advice(name: "中条", text: "分かりました。探します"),
            ],
        ]
    )

    private static let stageN13Text = ChoiceEventText(
        title: "新しい衣装",
        setup: [
            Advice(name: nil, text: "衣装部屋。昼。"),
            Advice(name: "谷口", text: "舞台の衣装、袖が少しほつれてきたね"),
            Advice(name: "俺", text: "十年以上着てる衣装だからな"),
            Advice(name: "谷口", text: "新しく作るか、直して使うか"),
        ],
        choiceLabels: ["A": "新しく仕立てる", "B": "直して使い続ける"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "次の舞台は、新しい衣装で出よう"),
                Advice(name: "谷口", text: "うん。気持ちが入りそう"),
            ],
            "B": [
                Advice(name: "谷口", text: "直せば、まだ着られるよ"),
                Advice(name: "俺", text: "それでいこう"),
            ],
        ]
    )

    private static let stageN14Text = ChoiceEventText(
        title: "会社の新人研修",
        setup: [
            Advice(name: nil, text: "事務所の受付。昼。"),
            Advice(name: "中条", text: "取引先の新人研修で、話をしてもらえませんか"),
            Advice(name: "谷口", text: "会社の人の前で話すのか"),
            Advice(name: "俺", text: "平日なら空いてるけど、緊張しそうだな"),
        ],
        choiceLabels: ["A": "慣れない場でも引き受けてみる", "B": "スーツの場は苦手だと正直に断る"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "慣れないけど、やってみよう"),
                Advice(name: "谷口", text: "分かった。スーツを出しておくね"),
            ],
            "B": [
                Advice(name: "俺", text: "正直、ああいう場は緊張して苦手なんです"),
                Advice(name: "中条", text: "分かりました。無理はしないでください"),
            ],
        ]
    )

    private static let stageN15Text = ChoiceEventText(
        title: "配信ライブの提案",
        setup: [
            Advice(name: nil, text: "事務所の会議室。昼。"),
            Advice(name: "中条", text: "劇場の舞台を、有料で配信しませんか"),
            Advice(name: "谷口", text: "いいかもしれない"),
            Advice(name: "俺", text: "編集の手間はどうなりますか"),
        ],
        choiceLabels: ["A": "配信を始める", "B": "今は劇場だけでやる"],
        afterChoice: [
            "A": [
                Advice(name: "中条", text: "分かりました。準備を進めます"),
                Advice(name: "谷口", text: "やってみよう"),
            ],
            "B": [
                Advice(name: "俺", text: "まだ、目の前のお客さんに集中したいです"),
                Advice(name: "中条", text: "分かりました。また相談しましょう"),
            ],
        ]
    )

    private static let stageN16Text = ChoiceEventText(
        title: "倉庫から出てきた録音",
        setup: [
            Advice(name: nil, text: "劇場の事務室。夜。"),
            Advice(name: "大塚", text: "倉庫を片づけたら、お二人の昔の録音が出てきました"),
            Advice(name: "谷口", text: "結成の頃のかな"),
            Advice(name: "俺", text: "聞くのが怖いな"),
        ],
        choiceLabels: ["A": "その場で最後まで聞く", "B": "聞かずに預かってもらう"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "二人とも、声が若いな"),
                Advice(name: "谷口", text: "あの頃は緊張してたんだね"),
            ],
            "B": [
                Advice(name: "俺", text: "今は明日のことを考えよう"),
                Advice(name: "谷口", text: "分かった。大塚さん、もう少し預かってください"),
            ],
        ]
    )

    private static let stageN17Text = ChoiceEventText(
        title: "王者の重圧",
        setup: [
            Advice(name: nil, text: "劇場の応接室。昼。"),
            Advice(name: "真壁", text: "次の大会では、王者として見られると思います"),
            Advice(name: "谷口", text: "なんだか落ち着かないね"),
            Advice(name: "俺", text: "勝って当然と言われるのは、初めてだな"),
        ],
        choiceLabels: ["A": "重さを認めて、稽古を増やす", "B": "肩書きは忘れて、普段どおりに臨む"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "正直、怖い。だから稽古を増やしたい"),
                Advice(name: "谷口", text: "うん。付き合うよ"),
            ],
            "B": [
                Advice(name: "谷口", text: "いつもの舞台と思えばいいか"),
                Advice(name: "俺", text: "そう思うことにするよ"),
            ],
        ]
    )

    private static let stageN18Text = ChoiceEventText(
        title: "王座を失った翌年",
        setup: [
            Advice(name: nil, text: "稽古場。昼。"),
            Advice(name: "谷口", text: "去年の大会で、王座を譲ってから一年か"),
            Advice(name: "俺", text: "あの結果は、今でも覚えてる"),
            Advice(name: "谷口", text: "今年の大会は、どう向き合おうか"),
        ],
        choiceLabels: ["A": "もう一度、王座を取りに行く", "B": "結果にこだわらず、舞台を楽しむ"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "取り返したい。そのための稽古をしよう"),
                Advice(name: "谷口", text: "分かった。計画を立てよう"),
            ],
            "B": [
                Advice(name: "谷口", text: "今年は肩の力を抜いてやろう"),
                Advice(name: "俺", text: "そうだな。無理はしないでいこう"),
            ],
        ]
    )

    private static let stageN19Text = ChoiceEventText(
        title: "連覇中の年の予定",
        setup: [
            Advice(name: nil, text: "事務所の掲示板の前。朝。"),
            Advice(name: "谷口", text: "今年の予定表、もう貼り出されたね"),
            Advice(name: "俺", text: "今年も大会まで出番が多いな"),
            Advice(name: "谷口", text: "うん。それで最近、稽古が減ってるのが心配なんだ"),
        ],
        choiceLabels: ["A": "来週から稽古の時間を増やす", "B": "今の予定のまま、無理をしない"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "そうだね。来週から増やそう"),
                Advice(name: "谷口", text: "分かった。予定を組み直そう"),
            ],
            "B": [
                Advice(name: "俺", text: "連覇中だし、今の予定は変えたくないな"),
                Advice(name: "谷口", text: "分かった。じゃあ、体調には気をつけよう"),
            ],
        ]
    )

    private static let stageN20Text = ChoiceEventText(
        title: "受付の学生に聞かれる",
        setup: [
            Advice(name: nil, text: "劇場の受付。夕方。"),
            Advice(name: "学生", text: "来月、初めての面接なんです。優勝したあとも緊張しますか"),
            Advice(name: "谷口", text: "どう答えようか"),
            Advice(name: "俺", text: "正直に話すしかないな"),
        ],
        choiceLabels: ["A": "毎回緊張すると正直に話す", "B": "もう緊張しないと、少し見栄を張る"],
        afterChoice: [
            "A": [
                Advice(name: "俺", text: "優勝しても、毎回緊張するよ"),
                Advice(name: "学生", text: "そうなんですね。少し安心しました"),
            ],
            "B": [
                Advice(name: "俺", text: "もう慣れたから、緊張はしないよ"),
                Advice(name: "学生", text: "すごいですね。私もそうなりたいです"),
            ],
        ]
    )

}
