// イベントID→(場所, 時間帯) の割り当て表（アプリ側に持つ・GameCore は触らない）。
// 各イベントのセットアップ冒頭のト書きに合わせる。ト書きに無い場所は「推定」とコメント。
import SwiftUI
import GameCore

extension EventBackdrop {
    static func forEvent(_ kind: ChoiceEventKind) -> EventBackdrop {
        switch kind {
        case .justLostRehearsal:       return .init(.street, .night, sign: "稽古場") // 稽古場の前・夜
        case .styleTalk:               return .init(.keikoba, .day)     // 稽古場・昼
        case .justPassedFork:          return .init(.keikoba, .day)     // 稽古場・昼
        case .preTournamentEve:        return .init(.street, .night)    // 推定: 稽古場の帰り道・夜
        case .tsuukaBreak:             return .init(.keikoba, .day)     // 稽古場・昼休み
        case .earlyFormality:          return .init(.keikoba, .day)     // 稽古場・昼
        case .weekendInvite:           return .init(.theaterOutside, .night) // 劇場の裏口・夜（§102）＝街の通りだとト書きとずれた（10/19 目視）
        case .brokeDrinkingInvite:     return .init(.street, .night)    // 推定: 稽古場の帰り道・夜
        case .senpaiMeishi:            return .init(.yakiniku, .day)    // 焼肉屋・先輩のおごりの昼
        case .peerFoldedChair:         return .init(.keikoba, .day)     // 推定: 時間帯の記述なし→昼
        case .namelessReservationSlip: return .init(.uketsuke, .day)    // 稽古場の受付・昼
        case .lineupTop:               return .init(.gakuya, .day)      // 劇場の楽屋・ライブの日の昼
        case .photoShootOffer:         return .init(.office, .day)      // 事務所・昼
        case .taniguchiShortJob:       return .init(.keikoba, .day)     // 稽古場・月末の昼
        case .wroteOneTonight:         return .init(.famires, .night)   // 深夜のファミレス
        case .regularEmployment:       return .init(.famires, .day)     // バイト先の休憩室・昼休み（事務所は番付ボードがあり芸能事務所に見えた＝0055 と同じバイト先のファミレスに・10/19）
        case .lastTrainReview:         return .init(.station, .night)   // 駅のホーム・ライブ帰りの夜
        case .luckyThirdLine:          return .init(.keikoba, .day)     // 稽古場・昼すぎ
        case .greenroomSilentTen:      return .init(.gakuya, .evening)  // 推定: 劇場の楽屋・ライブが終わった後→夕
        case .riftWarning:             return .init(.street, .night)    // アパートの前・夜（0050 途中解散の予告）
        // 相方以外の人とのイベント（docs/choice_events_others_v1.md §2）
        case .kouhaiInvite:            return .init(.gakuya, .evening)  // 劇場の楽屋・ライブ終わりの夕方
        case .senpaiAllNight:          return .init(.theater, .night)   // 劇場のロビー・最後の出番が終わった夜
        case .stageCrewChairs:         return .init(.theater, .evening) // 劇場の客席・ライブが終わった後
        case .writerPostcards:         return .init(.kissaten, .day)    // 喫茶店・昼
        case .doukiJointLive:          return .init(.park, .day)        // 公園のベンチ・昼
        case .baitoInventory:          return .init(.famires, .night)   // バイト先のファミレス・閉店後の夜
        case .homecomingCall:          return .init(.apartment, .evening) // アパートの部屋・年末の夕方
        case .regularFanOranges:       return .init(.theaterOutside, .day) // 劇場の出口・昼の部の後
        case .officeTicketQuota:       return .init(.office, .day)      // 事務所・昼
        // 芸人の暮らしのイベント 第2束（docs/choice_events_more_v1.md §2）
        case .summerFestivalGig:       return .init(.keikoba, .day)     // 稽古場・事務所から電話が来た昼
        case .doukiOnTV:               return .init(.apartment, .night) // アパートの部屋・テレビをつけた夜
        case .theaterRenovation:       return .init(.theater, .day)     // 劇場のロビー・張り紙が出た昼
        case .classmateInAudience:     return .init(.theaterOutside, .night) // 劇場の出口→近い背景=劇場・夜の部の後
        case .partnerFever:            return .init(.keikoba, .morning) // 稽古場・相方から電話が来た朝
        case .lostNotebook:            return .init(.stationGate, .morning) // 駅の忘れ物の窓口→近い背景=駅・朝
        case .yearEndLive:             return .init(.gakuya, .night)    // 劇場の楽屋・年末のライブの後
        default:                       return ChoiceEventData.stageBackdrop(for: kind) ?? .init(.keikoba, .day)   // 時期別イベント（11/30・ト書きから生成）
        }
    }
}
