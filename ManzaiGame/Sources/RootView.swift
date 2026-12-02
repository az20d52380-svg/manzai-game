// RootView.swift
// 画面ルーティング（Phase駆動）。育成メイン(S1)⇄大会入口/本番⇄結果(S2/S3)⇄勝ち版決勝⇄年末(S4)。

import SwiftUI
import GameCore

struct RootView: View {
    @State private var session: GameSession
    @State private var started: Bool     // S1初回フロー完了で true（本編開始）
    @State private var yearTurn: YearTurnSummary? = nil   // 年が変わる時の幕間（年末リザルト→「◯年目へ」の間に1度だけ重ねる）
    @State private var showEnding = false // キャリアの区切り→エンディング（8種・endings_spec）
    @Environment(\.scenePhase) private var scenePhase

    init() {
        #if DEBUG
        // QAスモーク（MZ_SMOKE/MZ_UI）はセーブを読まず従来どおり固定シードの新規から＝決定的なまま。
        // saveNow 側も同条件でガード済み＝QA走行が実プレイのセーブを潰さない。
        let env = ProcessInfo.processInfo.environment
        if env["MZ_SMOKE"] != nil || env["MZ_UI"] != nil || env["MZ_ENDING"] != nil {
            _session = State(initialValue: GameSession())
            _started = State(initialValue: false)   // .task が true にする
            return
        }
        #endif
        // 中断セーブがあればその週から再開（IntroFlow はスキップ）。無ければ従来どおり S1 から。
        let loaded = GameSession.loadedOrNew()
        _session = State(initialValue: loaded)
        _started = State(initialValue: loaded.isRestored)
    }

    var body: some View {
        Group {
            #if DEBUG
            if let bg = ProcessInfo.processInfo.environment["MZ_BG"], let place = EventPlace(rawValue: bg) {
                // 背景の目視: MZ_BG=<keikoba|station|apartment|gakuya|train|park|famires|sento|theater|kissaten|office>&MZ_BGTIME=<morning|day|evening|night>
                // （env は & 区切りでなく別々に渡す）。背景だけを全画面（高さ220の舞台を縦に並べず中央に1枚）
                let time = EventTimeOfDay(rawValue: ProcessInfo.processInfo.environment["MZ_BGTIME"] ?? "day") ?? .day
                ZStack {
                    YoseColor.kinari.ignoresSafeArea()
                    // MZ_BGH=130 / MZ_BGW=320 で高さ・幅を縮めた時の重なりを見る（code_review_2026-10-19m §1-2）
                    let bgH = Double(ProcessInfo.processInfo.environment["MZ_BGH"] ?? "") ?? 220
                    let bgW = Double(ProcessInfo.processInfo.environment["MZ_BGW"] ?? "")
                    EventStageBackdropView(backdrop: EventBackdrop(place, time, sign: ProcessInfo.processInfo.environment["MZ_BGSIGN"])).frame(width: bgW.map { CGFloat($0) }, height: CGFloat(bgH))
                        .overlay(Rectangle().stroke(YoseColor.sumi, lineWidth: 2))
                }
            } else {
            if let n = Int(ProcessInfo.processInfo.environment["MZ_ENDING"] ?? ""), let id = EndingID.from(number: n) {
                // エンディング直接再生: MZ_ENDING=1..8（記録しない）。#5/#7/#8 の S6b 用に .task が優勝データを用意する
                EndingFlowView(session: session, ending: id, record: false, onFinish: {})
            } else if let fx = ProcessInfo.processInfo.environment["MZ_FX"] { YoseFXPreview(kind: fx) }   // 演出の単独再生（MZ_FX=rankup/yearturn/burst/pass/champion/cutin/streak）
            else {
            switch ProcessInfo.processInfo.environment["MZ_UI"] {
            case "notebook": NotebookView(session: session, onClose: {})   // S5目視（能力は.taskでgrown）
                .onAppear { if ProcessInfo.processInfo.environment["MZ_TAB"] == "kiroku" { session.debugSeedKirokuLog() } }
            case "calendar": CalendarView(session: session, onClose: {})   // S4目視（.taskで数週プレイ）
            case "disband": DisbandFarewellView(bestLine: session.bestRunLine) {}   // 設定の解散の後の別れの場面（MZ_ENDSTEP 不要）
            case "gacha": GachaView(onClose: {})   // 衣装ガチャの目視（新規インストールなら初回の無料1回）
            case "gacha_rates": GachaRatesView(onClose: {})   // 提供割合のページの目視（visual_dark_1108 で開けなかった）
            case "settings": SettingsView(onClose: {}, onQuitRun: {})   // S1b目視（MZ_STEP=0/1/2 で確認の段へ）
            case "qual_notice": QualifierNoticeView(combiName: session.combiName, partnerName: Names.partner, year: 1, roundName: "GP1回戦", passed: ProcessInfo.processInfo.environment["MZ_PASS"] != "0", onFinish: {})   // 予選の知らせ（通知→一覧）の目視（MZ_PASS=0 で落選。MZ_OPEN=1 で通知を開いた後から）
            case "hana_video": QualifierNoticeView(combiName: session.combiName, partnerName: Names.partner, year: 1, roundName: "HANA1回戦", passed: ProcessInfo.processInfo.environment["MZ_PASS"] != "0", onFinish: {})   // THE HANA 動画審査の結果の知らせの目視
            case "hana_result": TournamentResultView(session: session, summary: WeekSummary(year: 1, week: 32, results: [StageResult(name: "HANA1回戦", passed: ProcessInfo.processInfo.environment["MZ_PASS"] != "0", prize: 0)], state: session.state))   // THE HANA 動画審査の結果画面の目視（MZ_PASS=0 で敗退）
            case "stage_result": TournamentResultView(session: session, summary: WeekSummary(year: session.year, week: session.config.calendar.hanaTournaments.first { $0.name == ProcessInfo.processInfo.environment["MZ_STAGE"] }?.week ?? 46, results: [StageResult(name: ProcessInfo.processInfo.environment["MZ_STAGE"] ?? "敗者復活", passed: ProcessInfo.processInfo.environment["MZ_PASS"] == "1", prize: ProcessInfo.processInfo.environment["MZ_PASS"] == "1" ? (session.config.calendar.hanaTournaments.first { $0.name == ProcessInfo.processInfo.environment["MZ_STAGE"] }?.prize ?? 0) : 0)], state: session.state))   // 大会の結果画面の目視（週は HANA の段なら本番の週・他は46＝visual_hana_late_1117 中。MZ_STAGE=敗者復活／GP準決勝 で山場のページ・既定は敗退・MZ_PASS=1 で通過）
            case "final_entry": StagePreludeView(session: session, title: "頂GP 決勝", isFinal: true, requiredLength: NetaCatalog.lengthForGPFinal)   // 決勝の入口（2本目の枠と一言）の目視。ネタを持たせるには MZ_STOPWEEK=12 MZ_CARE=1 を足す（AUTOPILOT 596）
            case "hana_entry": TournamentEntryView(session: session, spec: session.config.calendar.hanaTournaments[max(0, min(Int(ProcessInfo.processInfo.environment["MZ_HANAIDX"] ?? "") ?? 0, session.config.calendar.hanaTournaments.count - 1))])   // THE HANA 1回戦（動画審査）の入口の目視
            case "qual_line": QualifierNoticeView(combiName: session.combiName, partnerName: Names.partner, year: 1, roundName: "GP準々決勝", passed: ProcessInfo.processInfo.environment["MZ_PASS"] != "0", onFinish: {})   // 準々決勝の相方のメッセージの目視
            case "finalist_announce": FinalistAnnounceView(combiName: session.combiName, year: 1, passed: ProcessInfo.processInfo.environment["MZ_PASS"] != "0", onFinish: {})   // 決勝進出者の発表の目視（MZ_PASS=0 で落選・MZ_HOLD_AT=n で読み上げn組目で止める）
            case "glossary": GlossaryView(onClose: {})                      // 用語集の目視
            case "shop": ShopView(session: session, onClose: {})            // 買い物目視
            case "firststage": FirstStageView(combiName: "ミナトヤ", onSkip: ProcessInfo.processInfo.environment["MZ_SECOND"] != nil ? {} : nil, onComplete: {})   // 初舞台の目視（MZ_SECOND=1 で2周目の「とばす」）
            case "notif": NotificationPromptView(onDecide: {})             // S1c目視
            case "intro": ReminiscencePlayer(cards: (MeetingKind.debugForced ?? .highSchool).cards, onComplete: {}) // 導入の回想カード目視（MZ_MEET=1〜4 で型）
            case "ending": S6bView(session: session, onFinish: {})         // S6b目視（.taskで優勝させる）
            case "trophies": EndingGalleryView(onClose: {})                 // 称号（トロフィー）一覧の目視（MZ_TROPHIES=15,16,22 で取得済み扱い・図鑑の先頭に出る）
            case "finals_spectator": FinalsPresentationView(session: session, spectator: true)   // 決勝の観戦（予選敗退の年・客席の帯）の目視
            case "finals": FinalsPresentationView(session: session)        // 決勝演出の目視（.taskで優勝の夜を用意・審査員点の和と合計の確認用）
            case "allocate": AbilityUpView(session: session, onClose: {}) // 割り振り目視（.taskで粒を積む）
            case "neta", "neta_list": NotebookView(session: session, onClose: {})       // ネタ帳タブ目視（.taskで持ちネタを積む）
            case "intro_title", "intro_name", "combokind": IntroFlowView { _, _, _, _, _ in }          // タイトル／名前決めの目視
            case "endingbook": EndingGalleryView(onClose: {})               // エンディング図鑑の目視（MZ_BOOKSEEN=1,3,7 で見た扱いの見本）
            case "catalog": YoseCatalogView()                               // デザイン部品見本
            case "frame": StageFramePreview(mode: debugFrameMode)                  // 本番の舞台の部品目視（MZ_MODE で状態）
            default: mainFlow
            }
            }
            }
            #else
            mainFlow
            #endif
        }
        .task {
            #if DEBUG
            let smoke = ProcessInfo.processInfo.environment["MZ_SMOKE"]
            let ui = ProcessInfo.processInfo.environment["MZ_UI"]
            let endingHook = ProcessInfo.processInfo.environment["MZ_ENDING"] != nil
            // tools/shot.sh がこの行で「環境変数が届いたか」を確かめる（届かない起動は本物のセーブを復元して別の画面を撮る＝12/01 定期で発見）
            if let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first {   // Caches/mz_env.txt に「pid ui」を1行（shot.sh が起動の pid と突き合わせる）
                try? Data("\(ProcessInfo.processInfo.processIdentifier) \(ui ?? "-") restored=\(session.isRestored)\n".utf8).write(to: dir.appendingPathComponent("mz_env.txt"))
            }
            if ProcessInfo.processInfo.environment["MZ_GACHA_UNSEEN"] != nil { GachaStore.shared.purchaseAndPull(txID: "dbg_unseen", count: 1) }   // 落ちた後の知らせ（ホームの帯）の目視用
            if smoke != nil || ui != nil || endingHook { started = true }
            if smoke == "selftest" { GameSession.debugSelfTest(); return }
            if smoke == "actiontrace" { GameSession.debugActionTrace(); return }
            if smoke == "soak" { await soakLoop(); return }   // 漏れ点検: 実UIを通して年を回し続ける（MZ_SOAK_MS=1手の待ち）
            if endingHook, session.week <= 1 { forceChampion() }   // S6b（#5/#7/#8）用の優勝データ。1〜4・6 の場面は session 不要   // スモーク/UI確認時はS1を飛ばす
            // 複数年の目視: MZ_YEARS=n で n 年ぶん自動で年末→翌年へ進めてから、他のフックを掛ける
            // MZ_STOPWEEK だけ（MZ_YEARS なし）は 0 年＝1年目の途中週で止める（visual_check_midyear_1025_v0 §3）
            let yearsEnv = ProcessInfo.processInfo.environment["MZ_YEARS"] ?? (ProcessInfo.processInfo.environment["MZ_STOPWEEK"] != nil ? "0" : "")
            if let n = Int(yearsEnv), n >= 0, session.year == 1 {
                await session.debugAdvanceYearsYielding(n)
            }
            if let m = ProcessInfo.processInfo.environment["MZ_LATE"] { session.debugLate(m) }   // 劇場・単独・ネタ番組の札の目視
            // MZ_GPLOST=1：頂GP の予選で落ちた扱いにする（日程表の塗りの目視＝C-25。DEBUG のみ・乱数は消費しない）
            if ProcessInfo.processInfo.environment["MZ_GPLOST"] != nil { session.debugMarkGPLost() }
            // MZ_HANANEXT=n：今年の THE HANA を段 n に出られる扱いに（女女の準決勝・決勝の帯の目視＝visual_hana_y2_3_1116 中。DEBUG のみ）
            if let n = Int(ProcessInfo.processInfo.environment["MZ_HANANEXT"] ?? "") { session.debugMarkHanaNext(n) }
            // 監査直しの目視用: MZ_SAVEMAKE=champ|yearend|yearend_old で中断セーブを作る（MZ_ALLOWSAVE=1 と併用）
            if let mk = ProcessInfo.processInfo.environment["MZ_SAVEMAKE"] {
                var st = mk == "champ" ? GameSession.debugMaxedState() : GameState(config: GameConfig()); st.compat = 10; st.money = 500_000
                session = GameSession(startState: st)
                if mk == "champ" { session.debugAdvanceToChampionFinale() }
                else { session.debugAdvanceYears(1); session.debugAdvanceToYearEnd() }
                session.saveNow()
                if mk == "yearend_old",
                   let d = UserDefaults.standard.data(forKey: "manzai.save.v1"),
                   var o = try? JSONSerialization.jsonObject(with: d) as? [String: Any] {
                    o.removeValue(forKey: "yearStartState")
                    if let nd = try? JSONSerialization.data(withJSONObject: o) { UserDefaults.standard.set(nd, forKey: "manzai.save.v1") }
                }
                print("[savemake] \(mk) year=\(session.year) win=\(session.winFinale) fin=\(session.finished)")
                return
            }
            if session.week <= 1 {
                if smoke == "1" { session.debugAdvanceToFirstResult() }
                else if smoke == "2" { session.debugAdvanceToFirstResult(stopAtEntry: true) }
                else if smoke == "3" { session.debugPlayToEnd() }
                else if smoke == "4" { forceChampion() }
                else if smoke == "5" { forceChampion(); session.acknowledgeWin() }   // S4優勝ボード確認用
            }
            // UIスモーク: MZ_UI=grown/notebook で能力マックス状態（充填ピル/gold縁/レーダー満ちの目視用）
            if ui == "grown" || (ui == "notebook" && session.year == 1), session.week <= 1 {   // notebook は MZ_YEARS 後（2年目〜）はその年のまま見る（year10_visual_1026_v0）
                session = GameSession(startState: GameSession.debugMaxedState())
            }
            if ui == "yearend" || (ui == "notebook" && ["champion2", "champion3"].contains(ProcessInfo.processInfo.environment["MZ_MODE"] ?? "")), session.week <= 1 {   // notebook＋champion2/3＝連覇の年が並ぶ戦績の目視
                // 年末リザルト本体の目視: 通常は最後まで自動で進め、客席観戦の決勝を観終えた扱いにして年末総決算へ。MZ_MODE=champion は優勝版
                let mode = ProcessInfo.processInfo.environment["MZ_MODE"]
                if mode == "champion2" || mode == "champion3" {   // 優勝→続ける（champion2＝翌年の週画面・champion3＝翌年も優勝した年末の2択）
                    forceChampion(); session.acknowledgeWin(); session.startNextYear()
                    if mode == "champion3" { session.debugAdvanceToChampionFinale(); session.acknowledgeWin() }
                }
                else if mode == "champion" { forceChampion(); session.acknowledgeWin() }
                else {
                    session.debugPlayToEnd()
                    if session.watchingFinal { session.finishWatchingFinal(winner: "（見本）"); session.debugPlayToEnd() }
                }
            }
            if ui == "yearend", ProcessInfo.processInfo.environment["MZ_YEARTURN"] != nil, session.finished { beginYearTurn() }   // 年の幕間の目視（本編は「◯年目へ」で出る）
            if ui == "prestage", session.week <= 1 {
                // 大会前の振り忘れの知らせの目視：最初の大会（春新人賞A）の1週前まで練習で進める
                if let w = session.nextStage?.week {
                    session.debugAdvanceUntilStage(weeksBefore: 1, stageWeek: w)
                }
            }
            if ui == "calendar", session.week <= 1 {
                // MZ_PREOCC=<週>：撮影・出張で拘束された状態から始める＝拘束週の判子「仕」の目視（calendar_audit_1115 低-3 ②）
                if let p = ProcessInfo.processInfo.environment["MZ_PREOCC"].flatMap(Int.init) {
                    var st = GameState(config: session.config); st.preoccupiedWeeks = p
                    session = GameSession(startState: st)
                }
                session.debugAdvanceToFirstResult()   // 数週バイトで進める（過去週の色ドット＋大会週の目視）
            }
            if ui == "ending" || ui == "finals", session.week <= 1 {
                forceChampion()   // S6b目視: 優勝データ（outcome.champion＋高残金）を用意
            }
            if ui == "shop", session.week <= 1, let m = ProcessInfo.processInfo.environment["MZ_MONEY"].flatMap(Int.init) {
                // 部屋選びの目視: MZ_MONEY=<円> で所持金を指定（例 20000＝引っ越せない灰色）
                var st = GameState(config: GameConfig()); st.money = m
                session = GameSession(startState: st)
            }
            if ui == "offers", session.week <= 1, session.year == 1 {
                // オファーの札の目視（C-24 の「体力0になる」・キュー137 の説明の二重）: 知名度60（札3枚）で、標準のバイトを続けて体力を減らしながらオファーの来る週まで進める。
                // MZ_STAMINA=<n>：その体力以下でオファーが来た週で止める（既定 25・100 なら最初のオファーで止める）。体力は年初に100へ戻るので開始状態では決めない。RNG は通常の週送りと同じ（golden 非対象）
                var st = GameState(config: session.config); st.compat = 10; st.money = 500_000; st.fame = 60
                session = GameSession(startState: st)
                let limit = Double(ProcessInfo.processInfo.environment["MZ_STAMINA"] ?? "") ?? 25
                for _ in 0..<30 {
                    session.debugUntilOffer(.job(.標準))
                    guard case .freeAction(let o) = session.phase, o != nil else { break }
                    if session.state.stamina <= limit { break }
                    session.choose(.job(.標準))
                }
            }
            if ui == "allocate", session.week <= 1 {
                // 割り振り目視: 経験点残高を積んだ開始状態（数値は全て【仮】・発行側の会計移設が入るまでの目視専用）
                var st = GameSession.debugAllocationState()
                if ProcessInfo.processInfo.environment["MZ_MODE"] == "short" { st.exp閃き = 2; st.exp語彙 = 3; st.exp間合い = 0.5; st.exp存在感 = 1; st.exp胆力 = 0 }   // 足りない行の目視
                if ProcessInfo.processInfo.environment["MZ_SKILL"] != nil { st.skills = [.体が資本]; st.exp存在感 = 4 }   // 特技の段の目視: 覚えた印＋足りない灰色
                session = GameSession(startState: st)
            }
            if ui == "stage" || ui == "juice", session.week <= 1, session.year == 1 {   // MZ_YEARS 後（2年目）は素の状態へ作り直さない
                // 舞台シーン目視: 週頭イベント帯（0020[compat0-7]/0021[>=15]/0012[金欠]）を全て外した素の育成メイン
                var st = GameState(config: session.config); st.compat = 10; st.money = 500_000
                session = GameSession(startState: st)
            }
            if ui == "debt", session.week <= 1, session.year == 1 {
                // 借金の知らせ・朱の表示の目視: MZ_MONEY=<円> で所持金を指定して週メインを開く（例 -100000 / -600000 / -900000）
                var st = GameState(config: session.config); st.compat = 10
                st.money = Int(ProcessInfo.processInfo.environment["MZ_MONEY"] ?? "") ?? -100_000
                session = GameSession(startState: st)
            }
            if ui == "rent", session.week <= 1, session.year == 1 {
                // 月末の支払いの目視: MZ_MONEY=<円>（既定 200000＝払える／例 110000＝足りない）。第4週で休む行動を自動実行する（MZ_WEEK=rent）
                var st = GameState(config: session.config); st.compat = 10
                st.money = Int(ProcessInfo.processInfo.environment["MZ_MONEY"] ?? "") ?? 200_000
                session = GameSession(startState: st)
                session.debugFreeWeeks(session.config.livingInterval - 1, .rest(.完全休養))
            }
            if ui == "weekhint", session.week <= 1, session.year == 1 {
                // 週メインの一行案内の目視: MZ_WH=neta0/stage/stamina/living/partner/plus で各条件の状態を作る
                var st = GameState(config: session.config); st.compat = 10; st.money = 500_000
                let kind = ProcessInfo.processInfo.environment["MZ_WH"] ?? "neta0"
                if kind != "neta0" {
                    let ns = GameSession.debugNetaState(); st.netas = ns.netas; st.nextNetaID = ns.nextNetaID; st.selectedNetaID = ns.selectedNetaID
                }
                if kind == "stage" { for i in st.netas.indices { st.netas[i].lengthFit = [.短尺] } }
                if kind == "stamina" { st.stamina = 20 }
                if kind == "living" || kind == "forecast" { st.money = 135_000 }
                if kind == "plus" { let a = GameSession.debugAllocationState(); st.exp閃き = a.exp閃き; st.exp語彙 = a.exp語彙; st.exp間合い = a.exp間合い; st.exp存在感 = a.exp存在感; st.exp胆力 = a.exp胆力 }
                session = GameSession(startState: st)
                switch kind {
                case "stage": if let w = session.nextStage?.week { session.debugAdvanceUntilStage(weeksBefore: 3, stageWeek: w) }
                case "stamina": session.debugFreeWeeks(4, .job(.キツい))
                case "living": session.debugFreeWeeks(3, .rest(.完全休養))
                case "forecast": session.debugFreeWeeks(1, .rest(.完全休養))   // 第2週＝再来週が月末の支払い
                case "partner": session.debugFreeWeeks(6, .rest(.完全休養))
                case "injury": session.debugFreeWeeks(2, .job(.キツい))   // 体力30超〜50未満＝「無理すると倒れるぞ」
                default: break
                }
            }
            if ui == "wintercup", session.week <= 1 {
                // 寒梅漫才杯（第46週）の目視: 能力マックスで入口まで進める。MZ_MODE=result で本番→結果の画面まで
                var st = GameSession.debugMaxedState(); st.compat = 10; st.money = 500_000
                session = GameSession(startState: st)
                session.debugAdvanceToTournamentEntry(week: 46)
                if ProcessInfo.processInfo.environment["MZ_MODE"] == "result" { session.decideTournament(.夜行バス) }
            }
            if ui == "injury", session.week <= 1 {
                // 体調ダウンの知らせ＋療養週の目視: 体力を削った開始状態でキツいバイトを続け、倒れた直後で止める
                var st = GameState(config: session.config); st.compat = 10; st.money = 500_000; st.stamina = 5
                session = GameSession(startState: st)
                session.debugUntilInjury()
                if case .tournamentDecision = session.phase { session.decideTournament(nil) }   // 療養明けが大会の入口なら見送って週メインへ
            }
            if ui == "juice" {
                // ジュース目視: 2秒後にネタ作りを自動実行＝Beat2バースト＋パーティクル＋ピル跳ねをスクショで拾う
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                session.choose(.train(.ネタ作り))
            }
            if ui == "lose" || ui == "lose_done", session.week <= 1 {
                // 敗退の結果画面（経験点の札など）の目視: 初期能力のまま最初の大会へ
                session.debugAdvanceToFirstResult()
            }
            if ui == "pass" || ui == "result_done", session.week <= 1 {
                // 合否演出（通過側）目視: 能力マックスで初回大会へ＝「通過」判＋紙吹雪＋フラッシュを拾う
                session = GameSession(startState: GameSession.debugMaxedState())
                session.debugAdvanceToFirstResult()
            }
            if ui == "cards", session.week <= 1 {
                // 0022 稽古ロック目視: preoccupiedWeeks>0 の開始状態＝WeekMainView(MZ_UI=cards)で稽古がグレー＋「今週は撮影」。
                // compat 10（8-14帯＝0020[0-7]/0021[>=15]の確定発火を回避）＋高所持金（0012回避）で稽古グリッドが被らず見える。
                var st = GameSession.debugMaxedState(); st.compat = 10; st.money = 500_000; st.preoccupiedWeeks = ProcessInfo.processInfo.environment["MZ_FREE"] != nil ? 0 : 1
                session = GameSession(startState: st)
            }
            if ui == "neta" || ui == "neta_list" || ui == "netaentry" || ui == "weeknetas", session.week <= 1 {
                // ネタ帳目視: 持ちネタ（鉄板/おろし前/擦り切れ/保管庫）を積んだ開始状態（数値は全て【仮】）
                session = GameSession(startState: GameSession.debugNetaState())
                // netaentry＝その持ちネタのまま最初の大会の入口で止める（入口のネタ選びの目視・2026-10-14）
                if ui == "netaentry" { session.debugAdvanceToFirstResult(stopAtEntry: true) }
            }
            if ui == "prelude" || ui == "prelude_final" || ui == "gpresult", session.week <= 1 {
                // 本番前カード（ネタ選び）の目視: 能力マックスで GP の本番前（prelude_final＝決勝）まで進める
                var st = GameSession.debugMaxedState(); let ns = GameSession.debugNetaState()
                st.netas = ns.netas; st.nextNetaID = ns.nextNetaID; st.selectedNetaID = ns.selectedNetaID; st.archivedNetas = ns.archivedNetas
                session = GameSession(startState: st)
                session.debugAdvanceToPrelude(final: ui == "prelude_final")
                if ui == "gpresult" { session.advanceAuto() }   // GP回戦の結果画面へ（目視）
            }
            if ui == "offer", session.week <= 1, session.year > 1 { session.debugUntilOffer() }   // MZ_YEARS 後はその年のままオファーの週まで進める（year10_visual_1026_v0）
            if ui == "offer", session.week <= 1, session.year == 1 {
                // オファー札の目視: 知名度を上げ、直近にオファーを受けた履歴（谷口の一言が出る）を持たせて、オファーの来る週まで進める
                var st = GameState(config: session.config); st.compat = 10; st.money = 500_000; st.fame = 100
                if ProcessInfo.processInfo.environment["MZ_FRESH"] == nil { st.offerWeeks = [0, 0, 0, 0] }
                session = GameSession(startState: st)
                session.debugUntilOffer()
            }
            if ui == "gploss", session.week <= 1 {
                // 予選落ちの谷口の一言（§94）の目視: 能力の低い素の状態でGP1回戦の結果画面まで進める
                var st = GameState(config: session.config); st.compat = 10; st.money = 500_000
                // 素の状態でも1回戦を通る種がある（10/26 目視で通過が出た）＝落ちる種を引くまで替える（最大30）
                for seed in 1...30 {
                    session = GameSession(seed: UInt64(seed) &* 7919, startState: st)
                    session.debugAdvanceToPrelude(final: false)
                    session.advanceAuto()
                    if session.pendingResult?.results.contains(where: { !$0.passed }) == true { break }
                    if seed == 30 { print("[gploss] 30種とも通過＝落ちる結果を出せなかった") }
                }
            }
            if ui == "event", session.week <= 1 {
                // 選択肢イベント目視: 金欠帯の開始状態で選択肢イベントを強制発火（MZ_EV で kind 選択・既定=0011）
                var s = GameState(config: GameConfig()); s.money = Int(ProcessInfo.processInfo.environment["MZ_MONEY"] ?? "") ?? 3000
                session = GameSession(startState: s)
                let kind: ChoiceEventKind
                switch ProcessInfo.processInfo.environment["MZ_EV"] {
                case "0013": kind = .senpaiMeishi
                case "0015": kind = .peerFoldedChair
                case "0028": kind = .namelessReservationSlip
                case "0025": kind = .lineupTop
                case "0027": kind = .greenroomSilentTen
                case "0014": kind = .lastTrainReview
                case "0029": kind = .luckyThirdLine
                case "0016": kind = .wroteOneTonight
                case "0012": kind = .taniguchiShortJob
                case "0023": kind = .regularEmployment
                case "0022": kind = .photoShootOffer
                case "0041": kind = .kouhaiInvite
                case "0042": kind = .senpaiAllNight
                case "0043": kind = .stageCrewChairs
                case "0044": kind = .writerPostcards
                case "0045": kind = .doukiJointLive
                case "0046": kind = .baitoInventory
                case "0047": kind = .homecomingCall
                case "0048": kind = .regularFanOranges
                case "0049": kind = .officeTicketQuota
                case "0050": kind = .riftWarning
                case "0051": kind = .summerFestivalGig
                case "0052": kind = .doukiOnTV
                case "0053": kind = .theaterRenovation
                case "0054": kind = .classmateInAudience
                case "0055": kind = .partnerFever
                case "0056": kind = .lostNotebook
                case "0057": kind = .yearEndLive
                case "weekend": kind = .weekendInvite
                case "justLostRehearsal": kind = .justLostRehearsal
                case "styleTalk": kind = .styleTalk
                case "justPassedFork": kind = .justPassedFork
                case "preTournamentEve": kind = .preTournamentEve
                case "tsuukaBreak": kind = .tsuukaBreak
                case "earlyFormality": kind = .earlyFormality
                default:     kind = ChoiceEventKind(rawValue: ProcessInfo.processInfo.environment["MZ_EV"] ?? "") ?? .brokeDrinkingInvite   // 新しい出来事は名前で直行（MZ_EV=stageD5 等）
                }
                // MZ_EVWEEK=n：n 週休んでから出す（styleTalk・weekend は週で文面の型が変わる＝ChoiceEventData.text(for:year:week:)）
                if let n = ProcessInfo.processInfo.environment["MZ_EVWEEK"].flatMap(Int.init), n > 0 { session.debugFreeWeeks(n, .rest(.完全休養)) }
                session.debugForceEvent(kind)
            }
            #endif
        }
        .onChange(of: session.abandoned) { _, quit in
            // 「この年をやめてタイトルへ」（監査G-04）: セーブは GameSession 側で削除済み
            if quit {
                Sound.stopBGM()   // タイトル戻し（returnToTitle）と同じく育成の曲を止める（sound_state_audit_1115 #2）
                NetaStage.lastSeen = [:]   // returnToTitle と同じくネタ札の光り方の記憶を持ち越さない（newcycle_audit_1115 #1）
                session = GameSession()
                withAnimation(Theme.Motion.r(.easeInOut(duration: 0.3))) { started = false }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            // バックグラウンド移行時の保険保存（通常の保存は GameSession の各入力確定点で走る）。
            // .inactive（アプリの切替画面・着信）でも保存＝そこから強制終了される経路を拾う（lifecycle_audit_1115 #3・1回 約0.6ms）
            if phase == .background || phase == .inactive, started { session.saveNow() }
        }
    }

    /// エンディング／夜逃げ・解散のあと：タイトルへ戻る（「はじめる」→導入→名前決めからやり直す）
    private func returnToTitle() {
        Sound.stopBGM()   // 決勝・緊張の曲をタイトルへ持ち越さない（code_review_2026-10-19f §6）
        NetaStage.lastSeen = [:]   // ネタ札の光り方の記憶を前の周から持ち越さない（code_review_2026-10-19i §2）
        showEnding = false
        session = GameSession()
        withAnimation(Theme.Motion.r(.easeInOut(duration: 0.3))) { started = false }
    }

    @ViewBuilder private var mainFlow: some View {
        if started {
            content
                .overlay {
                    if let s = yearTurn {   // 年の幕間：ボタンで閉じて翌年へ
                        YoseYearTurnCurtainView(summary: s) { yearTurn = nil; session.startNextYear() }
                            .transition(.opacity)
                    }
                }
                .overlay(alignment: .topTrailing) {
                    #if DEBUG
                    if ProcessInfo.processInfo.environment["MZ_NOCHIP"] == nil, !(session.finished && showEnding) { debugButton }   // 目視用: MZ_NOCHIP=1 で DEBUG チップを隠す
                    #endif
                }
        } else {
            IntroFlowView { name, me, partner, kind, meeting in          // S1: KV→回想→名入力（コンビ名・自分の名前・相方の名前）
                // 初回もランダムシード（「もう一度」と同じ）。固定424242だと全プレイヤーの初年が同一乱数になる。
                // DEBUGの MZ_SMOKE/MZ_UI 経路は上の .task が固定シードの session をそのまま使う＝決定的なまま。
                session = GameSession(seed: UInt64.random(in: .min ... .max), combiName: name, myName: me, partnerName: partner, comboKind: kind, meetingKind: meeting)
                withAnimation(Theme.Motion.r(.easeInOut(duration: 0.4))) { started = true }
            }
        }
    }

    /// 年末リザルトの「◯年目へ」：幕間を挟んでから翌年を立てる（表示だけ・状態は startNextYear まで不変）
    private func beginYearTurn() {
        let st = session.state
        let power = Int(GameEngine.jitsuryoku(st, config: session.config).rounded())   // 手帳・週メインと同じ「実力」（19l §1-1）
        yearTurn = YearTurnSummary(combiName: session.combiName, previousYear: session.year, newYear: session.year + 1,
                                   power: power, fame: Int(st.fame.rounded()), money: st.money, netaCount: st.netas.count,
                                   maxStamina: Int(session.config.initStamina))
    }

    @ViewBuilder private var content: some View {
        if session.debugFastForwarding {   // 目視フックの早送り中（DEBUG のみ立つ）
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.bgGradient.ignoresSafeArea())
        } else if session.winFinale {
            FinalsPresentationView(session: session)                 // M-1本家型 決勝演出（籤→7審査員→ボード→めくり→優勝）
        } else if session.watchingFinal {
            // 決勝に進めなかった年の第47週＝今年の決勝を客席から観る（監査H-01）
            FinalsPresentationView(session: session, spectator: true,
                                   onFinishSpectating: { session.finishWatchingFinal(winner: $0) })
        } else if session.finished {
            if showEnding {
                if let ending = session.endingID {
                    EndingFlowView(session: session, ending: ending) {                 // 場面→一枚絵→図鑑に記録→もう一度(=新周回)
                        returnToTitle()
                    }
                }
            } else {
                YearResultView(session: session,
                               onRestart: { returnToTitle() },
                               onEnding: session.endingID != nil ? { AdGate.shared.showInterstitial(at: .yearEnd) { showEnding = true } } : nil,   // 【仮】年末総決算を閉じた後だけ広告（広告カット持ちは素通り）
                               onNextYear: session.careerOver ? nil : { AdGate.shared.showInterstitial(at: .yearEnd) { beginYearTurn() } },
                               onRetire: session.canChooseRetire ? { session.retireAfterWin(); showEnding = true } : nil)
            }
        } else if let result = session.pendingResult {
            if let r = result.results.last, r.name == "GP決勝", !r.passed {
                FinalsPresentationView(session: session)              // 決勝で負けた夜も決勝演出で見せる（負け版・監査E-08）
            } else {
                TournamentResultView(session: session, summary: result)   // S2波形→S3講評
            }
        } else {
            switch session.phase {
            case .freeAction(let offer):
                #if DEBUG
                // 目視用: MZ_OFFER=1 で毎週オファーが出ている状態にする
                WeekMainView(session: session, offer: ProcessInfo.processInfo.environment["MZ_OFFER"] != nil ? (offer ?? OfferSpec(name: "経験重視", income: 120_000, fame: 1, ability: nil, stamina: 0)) : offer)
                #else
                WeekMainView(session: session, offer: offer)          // S1 育成メイン
                #endif
            case .tournamentDecision(let spec):
                TournamentEntryView(session: session, spec: spec)     // 大会入口（遠征選択）
            case .gpRound(let index, let name):
                StagePreludeView(session: session, title: name,
                                  requiredLength: NetaCatalog.lengthForGPRound(index: index))   // GP本番前
            case .gpRevival:
                StagePreludeView(session: session, title: "敗者復活",
                                  requiredLength: NetaCatalog.lengthForGPRevival)
            case .gpFinal:
                StagePreludeView(session: session, title: "頂GP 決勝",
                                  isFinal: true, requiredLength: NetaCatalog.lengthForGPFinal)
            default:
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Theme.bgGradient.ignoresSafeArea())
            }
        }
    }

    #if DEBUG
    /// DEBUG限定の導線（本番導線は不変）。🏆=優勝まで自動／💪=能力マックスで第1週から手動プレイ（無双体験の実験用）。
    private var debugButton: some View {
        VStack(spacing: 6) {
            Button { forceChampion() } label: { debugChip("🏆優勝") }
            Button { forceMaxedPlay() } label: { debugChip("💪無双") }
        }
        .padding(.top, 120).padding(.trailing, 10)
    }

    private func debugChip(_ label: String) -> some View {
        Text(label).font(.system(size: Font.mzScaled(11), weight: .heavy))   // 12pt 未満の例外：DEBUG 専用の目視ボタン
            .foregroundStyle(.white).padding(.horizontal, 8).padding(.vertical, 5)
            .background(.black.opacity(0.45), in: Capsule())
    }

    /// 長時間の画面往復（メモリの漏れ点検）：1手ずつ待ちを置いて本物の画面を通し、年末・決勝・エンディングも通る。
    private func soakLoop() async {
        let ms = UInt64(ProcessInfo.processInfo.environment["MZ_SOAK_MS"] ?? "") ?? 120
        var rounds = 0
        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: ms * 1_000_000)
            let s = session
            if s.winFinale { try? await Task.sleep(nanoseconds: 1_500_000_000); s.acknowledgeWin(); continue }
            if s.watchingFinal { s.finishWatchingFinal(winner: "—"); continue }
            if s.pendingChoiceEvent != nil { s.dismissChoiceEvent(); continue }
            if s.pendingResult != nil { s.acknowledgeResult(); continue }
            if s.finished {
                try? await Task.sleep(nanoseconds: 800_000_000)
                if s.canChooseRetire { s.retireAfterWin() }
                if s.careerOver {
                    if s.endingID != nil { showEnding = true; try? await Task.sleep(nanoseconds: 3_000_000_000) }
                    showEnding = false
                    rounds += 1
                    if rounds % 2 == 0 { forceChampion() }
                    else { session = GameSession(seed: UInt64.random(in: .min ... .max), combiName: s.combiName, myName: s.myName, partnerName: s.partnerName, comboKind: s.comboKind, meetingKind: s.meetingKind) }
                } else { s.startNextYear() }
                continue
            }
            switch s.phase {
            case .tournamentDecision: s.decideTournament(.新幹線)
            case .freeAction:
                if s.state.money < 250_000 { s.choose(.job(.標準)) }
                else if s.state.stamina >= 45 { s.choose(.train(.ネタ作り)) }
                else { s.choose(.rest(.完全休養)) }
            case .gpRound, .gpRevival, .gpFinal: s.advanceAuto()
            default: break
            }
        }
    }

    private func forceChampion() {
        session = GameSession(startState: GameSession.debugMaxedState())
        session.debugAdvanceToChampionFinale()
        // MZ_CHAMP_YEARS=n：n 年続けて優勝した状態（勇退の年表の行数を見る目視用）
        let n = Int(ProcessInfo.processInfo.environment["MZ_CHAMP_YEARS"] ?? "") ?? 1
        if n > 1 { for _ in 1..<n { session.acknowledgeWin(); session.startNextYear(); session.debugAdvanceToChampionFinale() } }
    }

    /// MZ_UI=frame の舞台の状態（MZ_MODE=preshow/lit/judging/winner/loser/spectator・既定 lit）
    private var debugFrameMode: StageFrame.Mode {
        switch ProcessInfo.processInfo.environment["MZ_MODE"] {
        case "preshow": return .preshow
        case "judging": return .judging
        case "winner": return .winner
        case "loser": return .loser
        case "spectator": return .spectator
        default: return .lit
        }
    }

    /// 能力マックスの新規ゲームを第1週から始める（自動プレイしない＝手で無双して遊ぶ）。
    private func forceMaxedPlay() {
        session = GameSession(startState: GameSession.debugMaxedState())
        started = true
    }
    #endif
}
