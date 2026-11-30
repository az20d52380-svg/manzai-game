// YearResultView.swift
// S6 年次リザルト（正本: uiux_vision_reply_part2 §S6）。縦1カラムの紙面（年表の1ページ様式・e3）。
// 上から: 年目バッジ → 到達段階の判 → レーダー重ね(4月線+現在面) → 48週行動内訳色帯 → 出来事3行(大会結果のみ) → 賞金/知名度年計。
// トランジション: 紙面が下から0.4s・要素は上から0.15s間隔の時間差表示。判押印0.25s+hConfirm。レーダーモーフ0.8s・行動内訳帯左から0.6s。
// 複数年キャリア（2026-10-10）: 区切りでない年末は「◯年目へ」で翌年へ。優勝年は勇退エンディングへ、
// 夜逃げ・結成の最終年（config.careerYears）の年末は「もう一度」で新しいキャリアへ。締めは年次独白(voice_corpus yearEnd.*)。

import SwiftUI
import GameCore

struct YearResultView: View {
    let session: GameSession
    var onRestart: () -> Void
    var onEnding: (() -> Void)? = nil   // キャリアの区切り（全エンド）: エンディングへ
    var onNextYear: (() -> Void)? = nil // キャリアが続く年末のみ: 翌年へ
    @State private var confirmRetire = false
    var onRetire: (() -> Void)? = nil   // 優勝の年末のみ: 勇退してエンディングへ

    private var s: GameState { session.state }
    private var o: YearOutcome? { session.outcome }

    @State private var appear = false
    @State private var stampIn = false
    @State private var confettiFire = 0

    var body: some View {
        VStack(spacing: 0) {
            YoseHeaderBar(title: "\(session.year)年目 年末総決算", subtitle: session.combiName)
            ScrollViewReader { proxy in
            ScrollView {
                // 最初の1画面＝判＋等級の段（1年で何がどれだけ育ったか・G5）。レーダーや内訳は下へ
                VStack(spacing: 12) {
                    reachStamp.stagger(1, appear)
                    if onNextYear != nil, let g = Self.nextGoal(session.yearHistory.last(where: { $0.year == session.year }), names: session.config.calendar.gpRoundNames) { nextGoalLine(g).stagger(1, appear) }   // 来年の狙い（候補・キュー132 案B・yearly_goal_display_research_1027_v0）
                    if session.hasYearStart { gradeLadder.stagger(2, appear) }
                    totalsBlock.stagger(3, appear)
                    historyBlock.stagger(3, appear).id("history")
                    eventsBlock.stagger(4, appear).id("events")
                    yearEndMonolog.stagger(5, appear)
                    breakdownBlock.stagger(7, appear).id("breakdown")
                    radarBlock.stagger(8, appear).id("radar")
                }
                .padding(.horizontal, YoseMetrics.screenMargin).padding(.vertical, 14)
                .frame(maxWidth: .infinity)
            }
            #if DEBUG
            .task {   // 目視フック MZ_SCROLL=history|events|breakdown|radar：その段を上にして開く（下の段が撮れなかった＝yearend_records_visual_1026_v0 軽微2）
                if let id = ProcessInfo.processInfo.environment["MZ_SCROLL"] {
                    try? await MZSpeed.sleep(nanoseconds: 1_500_000_000)
                    proxy.scrollTo(id, anchor: .top)
                }
            }
            #endif
            .overlay(alignment: .bottom) {   // まだ下に続く合図（見出しがフッターで切れて見えない）
                VStack(spacing: 0) {
                    LinearGradient(colors: [YoseColor.kinari.opacity(0), YoseColor.kinari], startPoint: .top, endPoint: .bottom).frame(height: 40)
                    Text("▼ 下にも続きます").font(YoseFont.gothic(12, weight: .heavy)).foregroundStyle(YoseColor.haiSumi)
                        .frame(maxWidth: .infinity).padding(.bottom, 3).background(YoseColor.kinari)
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)   // 見た目の合図だけ（読み上げはスクロールで続きに行ける＝a11y_check_1026 中2）
                .stagger(4, appear)   // 本文より先に「▼」だけ出て、空の画面に見えた（soak_playthrough_1019・1026 で再発）
            }
            }
            if let o, o.champion || o.reachedFinal {
                ShareCardButton(combiName: session.combiName, headline: o.champion ? session.winHeadline : "決勝進出", detail: "結成\(session.year)年目")
                    .padding(.vertical, 6).frame(maxWidth: .infinity).background(YoseColor.kinari)
            }
            // 押せるボタンは画面下に固定（スクロールの末尾に埋もれさせない）
            restartButton.stagger(6, appear)
                .padding(.horizontal, YoseMetrics.screenMargin).padding(.top, 8).padding(.bottom, 66)   // 他画面の主ボタン（約y=747）と高さを揃える（連打の空振り防止）
                .background(YoseColor.kinari)
                .overlay(alignment: .top) { Rectangle().fill(YoseColor.sumi).frame(height: 2) }
        }
        .background(YoseColor.kinari.ignoresSafeArea())
        .overlay {
            // 優勝の年だけ、判と同時に金の紙吹雪（年に1度の祝い）
            ParticleBurst(trigger: confettiFire, colors: [YoseColor.kinBright, YoseColor.shu, YoseColor.washi, YoseColor.kin],
                          style: .confetti, count: 54, origin: UnitPoint(x: 0.5, y: 0.18))
        }
        .onAppear {
            withAnimation(Theme.Motion.r(.easeOut(duration: Theme.Motion.emph))) { appear = true }
        }
        .task {   // 判は0.4秒後。すぐ送った時は取り消す（遅れてファンファーレが鳴らない・code_review_2026-10-19d）
            try? await MZSpeed.sleep(nanoseconds: 400_000_000)
            if Task.isCancelled { return }
            withAnimation(Theme.Motion.r(.spring(response: 0.35, dampingFraction: 0.55))) { stampIn = true }
            Haptics.confirm()   // 年1回の重み
            if o?.champion == true { confettiFire += 1; Sound.play(.fanfare) }
        }
    }

    private func abilityColor(_ a: Ability) -> Color {
        switch a {
        case .センス: return YoseColor.expGo
        case .発想: return YoseColor.expSen
        case .表現: return YoseColor.expMa
        case .華: return YoseColor.expSon
        case .メンタル: return YoseColor.expTan
        }
    }

    /// 木札の見出し（黒漆に消金）
    private func sectionLabel(_ t: String) -> some View {
        Text(t).font(YoseFont.gothic(12, weight: .heavy)).foregroundStyle(YoseColor.kin)
            .padding(.horizontal, 10).frame(height: 24)
            .background(YoseColor.kuroUrushi)
    }

    // MARK: 等級の段（4月→いま・G5）

    /// 5能力の 4月の等級 → いまの等級 と、次の等級までの進み。上がった能力は金の縁と「↑」。等級は表示写像だけ（Theme.rank）
    private var gradeLadder: some View {
        let base = session.yearStartState
        let order: [Ability] = [.センス, .発想, .表現, .華, .メンタル]
        return VStack(alignment: .leading, spacing: 8) {
            sectionLabel("この1年で育ったもの")
            Text("棒は、次の段までの進み").font(YoseFont.gothic(12, weight: .bold)).foregroundStyle(YoseColor.haiSumi)   // 段が同じでも棒が伸びる意味（firstlook_check_1027 #19）
            ForEach(order, id: \.self) { a in
                let from = Theme.rank(base[a]), to = Theme.rank(s[a])
                let up = from != to
                let cap = a == .メンタル ? session.config.mentalCap : session.config.abilityCap
                HStack(spacing: 8) {
                    Text(String("\(a)".prefix(1))).font(YoseFont.gothic(12, weight: .heavy)).foregroundStyle(.white)
                        .frame(width: 18, height: 18).background(abilityColor(a))
                    Text("\(a)").font(YoseFont.gothic(13, weight: .heavy)).foregroundStyle(YoseColor.sumi)
                        .frame(width: 54, alignment: .leading).lineLimit(1).minimumScaleFactor(0.7)
                    gradeChip(from, dim: true)
                    Image(systemName: "arrowtriangle.right.fill").font(.system(size: Font.mzScaled(9))).foregroundStyle(YoseColor.shu).accessibilityHidden(true)   // 12pt 未満の例外：三角アイコン（文字ではなく記号）
                    gradeChip(to, dim: !up, up: up)
                    YoseGauge(value: Theme.rankProgress(s[a], cap: cap), total: 1, fill: abilityColor(a), height: 12)
                    Text(up ? "↑" : " ").font(YoseFont.gothic(14, weight: .black)).foregroundStyle(YoseColor.shu).frame(width: 14)
                }
                .padding(.horizontal, 10).padding(.vertical, 4)
                .background(up ? YoseColor.kinBright.opacity(0.16) : Color.clear)
                .overlay(Rectangle().stroke(up ? YoseColor.kin : Color.clear, lineWidth: 1.5))
            }
        }
        .padding(.horizontal, YoseMetrics.padH).padding(.vertical, YoseMetrics.padV)
        .frame(maxWidth: .infinity, alignment: .leading)
        .yoseHarigami()
        .padding(.bottom, 2)
    }

    /// 等級の角章（開始時は薄く・いまは濃く。Sだけ消金の地）
    private func gradeChip(_ g: String, dim: Bool, up: Bool = false) -> some View {
        Text(g).font(YoseFont.gothic(15, weight: .black))
            .foregroundStyle(g == "S" ? YoseColor.sumi : (dim && !up ? YoseColor.haiSumi : YoseColor.kinari))
            .frame(width: 28, height: 24)
            .background(g == "S" ? YoseColor.kinBright : (up ? YoseColor.shu : (dim ? YoseColor.ginNezu : YoseColor.enji)))   // 上がった行だけ朱。変わらない行は鈍色
            .overlay(alignment: .top) { if g == "S" { Rectangle().fill(.white.opacity(0.4)).frame(height: 2).padding(.horizontal, 1.5).padding(.top, 1.5) } }
            .overlay(Rectangle().stroke(YoseColor.sumi, lineWidth: 1.5))
    }

    // MARK: これまで（1年＝1行・2年目以降だけ）

    /// 結成からの頂グランプリの到達を1年1行で並べる（何年もかけて登っていく手応え・表示専用）
    @ViewBuilder private var historyBlock: some View {
        if session.yearHistory.count >= 2 {
            VStack(alignment: .leading, spacing: 6) {
                sectionLabel("これまでの頂グランプリ")
                ForEach(session.yearHistory, id: \.year) { r in
                    let label = Self.reachLabel(r, names: session.config.calendar.gpRoundNames)
                    HStack(spacing: 10) {
                        Text("\(r.year)年目").font(YoseFont.number(13, weight: .heavy)).foregroundStyle(YoseColor.haiSumi)
                            .frame(width: 52, alignment: .leading)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(label).font(YoseFont.mincho(15)).foregroundStyle(r.champion || r.reachedFinal ? YoseColor.shu : YoseColor.sumi)
                            if let h = r.hanaReach { Text(h).font(YoseFont.gothic(12, weight: .bold)).foregroundStyle(YoseColor.haiSumi) }
                        }
                        Spacer()
                        if r.year == session.year { YoseTag(text: "今年", style: .solidEnji) }
                    }
                }
            }
            .padding(.horizontal, YoseMetrics.padH).padding(.vertical, YoseMetrics.padV)
            .frame(maxWidth: .infinity, alignment: .leading)
            .yoseHarigami()
            .padding(.bottom, 2)
        }
    }

    /// 1年の到達の短い呼び名（年表・これまで共用）。敗れた回戦を言う（監査C-07 と同じ規則）
    /// 来年の狙い（候補・キュー132 案B）：今年の到達の「次の段」を1つだけ。％・見込みは出さない。キャリアが終わる年（夜逃げ・解散）は出さない
    static func nextGoal(_ r: GameSession.YearRecord?, names: [String]) -> String? {
        guard let r, !r.bankrupt, r.dissolved != true else { return nil }
        if r.champion { return "もう一度、頂グランプリで優勝" }
        if r.reachedFinal { return "頂グランプリ 決勝で優勝" }
        if r.enteredGP == false { return "頂グランプリに出る" }
        if r.roundsPassed < names.count { return "頂グランプリ " + names[r.roundsPassed].replacingOccurrences(of: "GP", with: "") + "を突破" }   // 大会名を付ける（他の段と揃える＝bc_bundle_text_independent_score_1109 △）
        return "頂グランプリ 決勝に進む"
    }

    private func nextGoalLine(_ g: String) -> some View {
        HStack(spacing: 10) {
            Text("来年の狙い").font(YoseFont.gothic(12, weight: .heavy)).foregroundStyle(YoseColor.kinari)
                .padding(.horizontal, 8).padding(.vertical, 3).background(YoseColor.enji)
            Text(g).font(YoseFont.gothic(16, weight: .heavy)).foregroundStyle(YoseColor.sumi)
                .lineLimit(2).minimumScaleFactor(0.8)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14).padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .yoseKifuda()
        .accessibilityElement(children: .combine)
    }

    static func reachLabel(_ r: GameSession.YearRecord, names: [String]) -> String {
        if r.champion { return "優勝" }
        if r.bankrupt { return "夜逃げ" }
        if r.dissolved == true { return "解散" }
        if r.reachedFinal { return "決勝" }
        if r.enteredGP == false { return "不出場" }
        if r.roundsPassed < names.count { return names[r.roundsPassed].replacingOccurrences(of: "GP", with: "") + "敗退" }
        return "準決勝敗退"
    }

    // MARK: 到達段階の額縁（左に朱印・右に到達の説明）

    private var reachStamp: some View {
        let (text, passed) = reach()
        return HStack(spacing: 14) {
            YoseHankoStamp(text: text, isSquare: true, angle: -4).scaleEffect(text.count > 4 ? 1.0 : 1.25)   // 長い判（準々決勝敗退 等）は拡大分が見出しにはみ出す（year10_visual_1026_v0 §2-1）
                .padding(.leading, 14).padding(.trailing, 4)
                .scaleEffect(stampIn ? 1 : 1.6).opacity(stampIn ? 1 : 0)
            VStack(alignment: .leading, spacing: 3) {
                Text("\(session.year)年目 ・ 年次リザルト").font(YoseFont.gothic(12, weight: .heavy))
                    .foregroundStyle(passed ? YoseColor.kin : YoseColor.ginNezu)
                Text(reachSub()).font(YoseFont.mincho(17)).foregroundStyle(YoseColor.kinari)
                    .lineLimit(2).minimumScaleFactor(0.7).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 18).padding(.trailing, 12)
        .frame(maxWidth: .infinity)
        .background(YoseColor.kuroUrushi)
        .overlay(Rectangle().stroke(passed ? YoseColor.kin : YoseColor.haiSumi, lineWidth: 3))
        .overlay(Rectangle().stroke(passed ? YoseColor.shu : YoseColor.sumi, lineWidth: 1.5).padding(6))
        .background(alignment: .bottom) { Rectangle().fill(YoseColor.sumi).offset(y: 4) }
        .padding(.bottom, 4)
    }

    // MARK: レーダー重ね

    private var radarBlock: some View {
        VStack(spacing: 4) {
            sectionLabel("年初と現在").frame(maxWidth: .infinity, alignment: .leading)
            RadarChart(axes: RadarChart.abilityAxes(current: s, base: session.hasYearStart ? session.yearStartState : s, config: session.config))
                .frame(height: 210)
            HStack(spacing: 12) {
                legendDot(YoseColor.haiSumi, "年初", dashed: true)
                legendDot(YoseColor.shu, "現在", dashed: false)
            }
            .font(YoseFont.gothic(12, weight: .bold)).foregroundStyle(YoseColor.haiSumi)
        }
        .padding(.horizontal, YoseMetrics.padH).padding(.vertical, YoseMetrics.padV)
        .yoseHarigami()
        .padding(.bottom, 2)
    }

    // MARK: 48週 行動内訳色帯

    private var breakdownBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("この1年の使い方")
            ActionBreakdownBand(weeks: session.config.weeks, categoryByWeek: session.categoryLog)
            HStack(spacing: 10) {
                ForEach([BandCategory.keiko, .baito, .kaifuku, .taikai], id: \.label) { cat in
                    HStack(spacing: 4) {
                        Rectangle().fill(cat.color).frame(width: 8, height: 8)
                        Text(cat.label).font(YoseFont.gothic(12, weight: .bold)).foregroundStyle(YoseColor.haiSumi)
                    }
                }
            }
        }
        .padding(.horizontal, YoseMetrics.padH).padding(.vertical, YoseMetrics.padV)
        .frame(maxWidth: .infinity, alignment: .leading)
        .yoseHarigami()
        .padding(.bottom, 2)
    }

    // MARK: 出来事3行（大会結果のみ）

    /// 出来事に出す最大3行。賞金の出る勝ち（優勝）は、終盤の通過・敗退に押し出されないよう先に確保し、残りを新しい順に埋めて時系列で返す。
    static func eventLines(_ log: [String], limit: Int = 3) -> [String] {
        // 決勝に立った年は、決勝の行（敗退も含む）を必ず1枠確保する（賞金大会の優勝に押し出されて決勝に触れない年末にしない）
        var chosen = Set<Int>()
        if let f = log.indices.last(where: { (log[$0].contains("GP 決勝") || log[$0].contains("GP決勝")) && !log[$0].contains("客席") }) { chosen.insert(f) }
        for i in log.indices.filter({ log[$0].contains("優勝") && !log[$0].contains("客席") }).reversed() where chosen.count < limit { chosen.insert(i) }
        for i in log.indices.reversed() where chosen.count < limit && !isRestOnly(log[i]) { chosen.insert(i) }   // 出来事は大会結果のみ（体調ダウン・療養の行は埋め草にしない）
        return chosen.sorted().map { log[$0] }
    }

    /// 休（体調ダウン・療養）だけの行か。大会の札（優勝/通過/敗退）も観戦も無いもの
    static func isRestOnly(_ line: String) -> Bool {
        let ps = GameSession.parseLogLine(line)
        return !ps.isEmpty && ps.allSatisfy { $0.mark == "休" } && line.hasPrefix("第")
    }
    /// 「ほかN大会」＝3行に出ていない大会の数（休と観戦は大会に数えない・1行に並ぶ複数大会は別々に数える）
    static func hiddenStageCount(_ log: [String], shown: [String]) -> Int {
        func n(_ ls: [String]) -> Int { ls.flatMap { GameSession.parseLogLine($0) }.filter { ["優勝", "通過", "敗退"].contains($0.mark) }.count }
        return max(0, n(log) - n(shown))
    }

    private var eventsBlock: some View {
        let lines = Self.eventLines(session.log)
        return VStack(alignment: .leading, spacing: 6) {
            sectionLabel("出来事")
            if lines.isEmpty {
                Text("今年は、大会に出なかった。").font(YoseFont.mincho(14)).foregroundStyle(YoseColor.haiSumi)
            } else {
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    // 「第43週: GP準々決勝 通過」→ 左に黒漆の週札・右に本文（文言は変えない）
                    if let r = line.range(of: ": ") ?? line.range(of: "：", options: []), line.hasPrefix("第"), line[..<r.lowerBound].hasSuffix("週") {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(String(line[..<r.lowerBound])).font(YoseFont.gothic(12, weight: .heavy)).foregroundStyle(YoseColor.kin)
                                .padding(.horizontal, 6).padding(.vertical, 2).frame(minWidth: 48)
                                .background(YoseColor.kuroUrushi)
                            Text(NotebookView.breakAtSpaces(String(line[r.upperBound...]))).font(YoseFont.mincho(14)).lineSpacing(3).foregroundStyle(YoseColor.sumi)   // 語の途中で折らない（大会の記録と同じ・AUTOPILOT 571）
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                            if line.hasSuffix("（客席から）") { YoseTag(text: "観戦", style: .outlineHai).accessibilityLabel("観戦、出場せず客席から観た") }   // 客席から観た決勝は戦績タブと同じ灰の札（playtest_v13 §2-4）
                        }
                    } else {
                        Text(line).font(YoseFont.mincho(14)).lineSpacing(3).foregroundStyle(YoseColor.sumi)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            if Self.hiddenStageCount(session.log, shown: lines) > 0 {   // 3行に出ない大会があることを添える（賞金の合計と3行が合わなくても不安にならない）
                Text("ほか\(Self.hiddenStageCount(session.log, shown: lines))大会").font(YoseFont.gothic(12, weight: .heavy)).foregroundStyle(YoseColor.haiSumi)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, YoseMetrics.padH).padding(.vertical, YoseMetrics.padV)
        .yoseHarigami()
        .padding(.bottom, 2)
    }

    // MARK: 賞金/知名度 年計

    private var totalsBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                total("今年の賞金", session.totalPrize, yen: true)
                total("知名度", Int(s.fame.rounded()), yen: false, delta: session.hasYearStart ? Int(s.fame.rounded()) - Int(session.yearStartState.fame.rounded()) : nil)   // 年初の記録が無い旧セーブでは通算を「今年の伸び」と出さない（yearend_audit_1115 #1）
                total("年末の所持金", s.money, yen: true)
            }
            Text("知名度は舞台に立つと上がり、決勝では高いほど有利になる。").font(YoseFont.gothic(12, weight: .bold)).foregroundStyle(YoseColor.haiSumi)   // 数字の意味を年末にも（用語集と同じ言い方・playtest_v15 #6）
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.bottom, 2)
    }

    private func total(_ k: String, _ v: Int, yen: Bool, delta: Int? = nil) -> some View {
        VStack(spacing: 3) {
            Text(k).font(YoseFont.gothic(12, weight: .heavy)).foregroundStyle(YoseColor.enji)
            CountUpText(value: v, yen: yen)
                .font(YoseFont.numMedium).foregroundStyle(v < 0 ? YoseColor.shu : YoseColor.sumi)
                .lineLimit(1).minimumScaleFactor(0.6)
            if let delta, delta > 0 {
                Text("↑+\(delta)").font(YoseFont.number(12, weight: .heavy)).foregroundStyle(YoseColor.shu)
            } else {
                Text(" ").font(YoseFont.number(12, weight: .heavy))
            }
        }
        .frame(maxWidth: .infinity).padding(.vertical, 10)
        .yoseKifuda()
    }

    // MARK: 年の締めの独白（voice_corpus yearEnd.* を復元）

    /// 全ランが負けで着地する1年版デモの「年の締め」。書き上げた独白を最後の画面に載せる。
    /// 旧「才能がひとつ灯った」は実体ゼロの常時表示だったため除去（監査 §1-4-①）。
    private var yearEndMonolog: some View {
        Group {
            if let line = yearEndLine() {
                YoseNarration(text: line)
            }
        }
    }

    /// 年末独白のプールと場面名（到達結果で決定的分岐・1年目は「去年」を外す）
    static func yearEndPool(_ o: YearOutcome, fame: Int, year: Int) -> (pool: [String], scene: String) {
        var pool: [String]
        var scene = "yearEnd"
        if o.bankrupt {
            scene += ".bankrupt"; pool = Self.yeBankrupt                                               // 貧乏年
        } else if o.dissolved {
            // 解散年（途中解散のすれ違いゲージ＝outcome.dissolved・endings_spec §2）。#2 解散の前置き（明日、事務所に行く）。
            // 以前は「最終年・決勝なし・相性10未満」で出ていたが #3 あきらめと話が食い違うため条件を付け替えた
            scene += ".dissolution"; pool = Self.yeDissolution
        } else if o.champion || o.reachedFinal || o.roundsPassed >= 3 || fame >= 30 {
            scene += ".leap"; pool = Self.yeLeap                                                    // 躍進年
        } else {
            scene += ".stall"; pool = Self.yeStall                                                  // 停滞年
        }
        // 1年目には「去年」「今年も」が無い（不具合 2026-10-12）。前年を前提にする行を外し、1年目用の行を足す。
        if year <= 1 {
            if pool == Self.yeStall { pool = Self.yeFirstStall; scene += ".first" }
            else if pool == Self.yeLeap { pool = pool.filter { !$0.contains("去年") } + Self.yeFirstLeap; scene += ".first" }
        }
        return (pool, scene)
    }

    /// 年の締めの独白を1行返す。到達結果で 躍進/停滞/貧乏 に決定的分岐（RNG非消費＝golden不変）。
    /// オーナー決定 2026-07-06：else（決勝未到達・非破産）を fame/roundsPassed で二分。閾値は【仮】——sim到達分布で後日確定。
    private func yearEndLine() -> String? {
        guard let o else { return nil }
        var (pool, scene) = Self.yearEndPool(o, fame: Int(s.fame.isFinite ? s.fame : 0), year: session.year)
        // 結成最終年の年末には「来年」が無い（year10_visual_1026_v0 §2-2）。来年を語る行を外す（各プール13行中2行）。
        if session.careerOver || session.year >= session.config.careerYears {   // 優勝・夜逃げ・解散で早く終わる年も（code_review_2026-10-26c §2-1）
            let kept = pool.filter { l in !["来年", "年明け", "年が明け", "正月"].contains { l.contains($0) } }   // 年明けの予定を語る行も同じ（code_review_results_1117 低）
            if !kept.isEmpty { pool = kept }
        }
        // その年の戦績に合わない独白（勝ちが多い年の「予選で落ちる日が多かった」等）は外す
        let rec = Self.stageRecord(log: session.log)
        pool = Self.filterByRecord(pool, wins: rec.wins, losses: rec.losses)
        // 前の年に優勝した人に「去年と変わらない」は合わない
        if session.yearHistory.contains(where: { $0.champion && $0.year == session.year - 1 }) {
            pool = Self.withoutLastYearLines(pool)
        }
        // 頂グランプリの決勝に立った年は独白を出さない（オーナー 10/18「寒そう」→A：決勝の余韻は決勝の場面で足りる）
        if Self.silentFinalsYear(bankrupt: o.bankrupt, dissolved: o.dissolved, champion: o.champion, reachedFinal: o.reachedFinal) { return nil }
        let salt = Int(s.fame.isFinite ? s.fame : 0) &+ o.roundsPassed &+ session.year                 // 状態から決定的（乱数非消費）
        // 直近の年に出した行は避ける（同じ年の再描画は同じ行＝key=年）
        return DialogueData.choose(pool, salt: salt, scene: scene, picker: session.picker(key: session.year))
    }

    /// その年の出来事ログ（summarize の一行＝「第N週: 大会名 通過 / …」）から、本番の勝ち（通過・優勝）と負け（敗退）を数える。
    /// 休（体調ダウン）と観客席からの決勝は数えない。表示専用・乱数非消費。
    static func stageRecord(log: [String]) -> (wins: Int, losses: Int) {
        var w = 0, l = 0
        for line in log where !line.contains("客席から") {
            for part in line.split(separator: "/") {
                if part.contains(" 敗退") { l += 1 }
                else if part.contains(" 通過") || part.contains(" 優勝") { w += 1 }
            }
        }
        return (w, l)
    }
    /// 決勝に立った年（貧乏年・解散年を除く）は独白なし。
    static func silentFinalsYear(bankrupt: Bool, dissolved: Bool, champion: Bool, reachedFinal: Bool) -> Bool {
        !bankrupt && !dissolved && (champion || reachedFinal)
    }
    /// 負けを語る独白（戦績が負け越していない年には合わない）。
    private static let loseLeaning: Set<String> = [
        "今年は、思ったほど勝ち進めなかった。谷口が落ち込んでないか心配だ。",
        "今年は、予選で落ちる日が多かった。落ちた大会の名前を、手帳に書き出しておこう。",
        "一年目が終わった。年明けは少し休んで、また動こう。",
        "今年は、うまくいかない日が続いた。それでも、一年やり切れたからよしとしよう。",
        "思ったような一年にはならなかった。年が明けたら、気持ちを切り替えよう。",
        "今年は、負けて帰る日が多かった。正月くらいは、ゆっくり休もう。",
        "伸び悩んだ一年だった。でも、体を壊さずに済んだのはよかった。",
        "今年は、谷口に心配をかけた一年だった。来年は、もう少し明るい話をしよう。",
    ]
    /// 勝ちが負けより多い年は、負けを語る独白を外す（外すと空になる時は元のまま）。
    static func filterByRecord(_ pool: [String], wins: Int, losses: Int) -> [String] {
        guard wins > losses else { return pool }
        let kept = pool.filter { !loseLeaning.contains($0) }
        return kept.isEmpty ? pool : kept
    }

    // yearEnd.* 逐語（voice_corpus_v0 §4-3＋§8・calibration 0be8a11）。独白(俺)・標準語。相方固有名を含む行は除外。
    private static let yeLeap = [   // 躍進年
        "去年より、ずっと忙しい一年だった。たまには実家に顔を出そう。",
        "電車で、知らない人に声をかけられた。少し、身なりに気をつけよう。",
        "後輩に挨拶されることが増えた。今度、飯でもおごってやろう。",
        "今年は、移動の多い一年だった。靴を新しくしよう。",
        "今年は、大会で顔見知りが増えた。会ったら、こちらから挨拶しよう。",
        "バイト先の人たちが、大会を気にかけてくれた。年明けに、何か持っていこう。",
        "手帳が、予定で埋まった一年だった。新しい手帳を買いに行こう。",
        "今年は、お客さんの前に立つ日が多かった。年明けも、体だけは大事にしよう。",
        "高校の同級生から、久しぶりに連絡が来た。年明けに、会いに行こう。",
        "次の舞台を、楽しみに待てる一年だった。年明けも、この気持ちでいよう。",
        "今年は、楽屋で弁当を食べる日が増えた。来年も、この一年に負けないようにしよう。",
        "去年の自分が見たら、驚くような一年だった。浮かれないで、また一から積もう。",
        "年の瀬に、谷口と並んで帰り道を歩いた。来年も、二人で行けるところまで行こう。",
    ]
    private static let yeStall = [  // 停滞年
        "今年は、思ったほど勝ち進めなかった。谷口が落ち込んでないか心配だ。",
        // 多年版のみ: "今年は、同じ準決勝の会場に三度立った。…"（準決勝が年1回の1年版では事実と矛盾＝監査D-06）
        "バイトと稽古だけで、一年が終わった。明日は一日、何もしないで休もう。",
        "今年は、予選で落ちる日が多かった。落ちた大会の名前を、手帳に書き出しておこう。",
        "一年、財布の中身ばかり数えていた。年が明けたら、家計簿をつけよう。",
        "谷口と、ちゃんと話す時間が少なかった。年が明けたら、飯に誘おう。",
        "大会の帰りの電車に、何度も乗った一年だった。今夜は早く寝よう。",
        "今年は、うまくいかない日が続いた。それでも、一年やり切れたからよしとしよう。",
        "思ったような一年にはならなかった。年が明けたら、気持ちを切り替えよう。",
        "今年は、負けて帰る日が多かった。正月くらいは、ゆっくり休もう。",
        "伸び悩んだ一年だった。でも、体を壊さずに済んだのはよかった。",
        "今年は、谷口に心配をかけた一年だった。来年は、もう少し明るい話をしよう。",
        "去年と、あまり変わらない一年だった。来年は、何か一つ新しいことを始めよう。",
    ]
    private static let yeFirstLeap = [   // 躍進年（1年目）
        "一年目で、ここまで来るとは思わなかった。谷口に、ちゃんと礼を言おう。",
    ]
    private static let yeFirstStall = [  // 停滞年（1年目）
        "最初の一年が終わった。春からのことを、谷口と相談しよう。",
        "一年目が終わった。年明けは少し休んで、また動こう。",
    ]
    private static let yeBankrupt = [  // 貧乏年
        "家賃が、もう払えない。今夜のうちに荷物をまとめよう。",
        "バイトを増やしても、生活費が足りなかった。谷口には、自分の口で話そう。",
        "大会のエントリー費も、もう出せない。親に電話して、実家に帰ろう。",
    ]
    private static let yeDissolution = [  // 解散年（相性が最後まで低い＝袂を分かつ）＝終わり方の語彙（統合設計§1-2・drama-voice採点済A○/B3○）
        "谷口とのコンビは、解散することにした。\n明日、二人で事務所に話しに行く。",
    ]

    /// 前の年に優勝した人には、去年と比べる独白（「去年の自分が見たら、驚くような一年」等）を出さない（code_review_1107f #2）
    static func withoutLastYearLines(_ pool: [String]) -> [String] {
        let kept = pool.filter { !$0.contains("去年") }
        return kept.isEmpty ? pool : kept
    }

    @ViewBuilder private var restartButton: some View {
        if let onRetire, let onNextYear {
            // 主ボタンの位置は「続ける」＝連打しても勇退にならない
            VStack(spacing: 6) {
                Text("ここで勇退するか、連覇を狙うか").font(YoseFont.mincho(13)).foregroundStyle(YoseColor.sumi)
                let retire = Button { confirmRetire = true } label: { Text("勇退する").lineLimit(1) }.buttonStyle(YoseButtonStyle(.secondary))
                let goOn = Button(action: onNextYear) { Text("続ける（\(session.year + 1)年目へ）▶").lineLimit(1) }.buttonStyle(YoseButtonStyle(.primary))
                ViewThatFits(in: .horizontal) {   // 大きい文字で横に収まらない時は縦に積む（code_review_1107f #4）
                    HStack(spacing: 10) { retire; goOn }
                    VStack(spacing: 8) { retire; goOn }
                }
                // 押し間違いでこの周が終わらないように1段確かめる（オーナー 11/30・code_review_1107f #1）
                .alert("ここで勇退しますか？", isPresented: $confirmRetire) {
                    Button("勇退する", role: .destructive, action: onRetire)
                    Button("もどる", role: .cancel) {}   // alert は両方のボタンが見える（confirmationDialog は iPhone で「もどる」が隠れた）
                } message: {
                    Text("ここで終わります。このコンビの続きは遊べません。")
                }
                #if DEBUG
                .task {   // 目視フック MZ_RETIRE=confirm：確かめの文を開いた状態で撮る（定期の回はタップ不可）
                    if ProcessInfo.processInfo.environment["MZ_RETIRE"] == "confirm" {
                        try? await MZSpeed.sleep(nanoseconds: 1_500_000_000)
                        confirmRetire = true
                    }
                }
                #endif
            }
        } else { singleButton }
    }

    private var singleButton: some View {
        Button(action: onNextYear ?? onEnding ?? onRestart) {
            Text(onNextYear != nil ? "\(session.year + 1)年目へ ▶" : onEnding != nil ? "エンディングへ ▶" : "もう一度")
        }
        .buttonStyle(YoseButtonStyle(.primary))
    }

    private func legendDot(_ c: Color, _ label: String, dashed: Bool) -> some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 1).fill(c).frame(width: 12, height: 2)
            Text(label)
        }
    }

    // MARK: 導出

    /// 到達段階（判の文字, 通過系か）
    private func reach() -> (String, Bool) {
        Self.reachStamp(o, gpRoundNames: session.config.calendar.gpRoundNames, notEnteredGP: notEnteredGP)
    }

    /// 到達段階の判（テスト用に純関数へ切り出し）
    static func reachStamp(_ o: YearOutcome?, gpRoundNames names: [String], notEnteredGP: Bool) -> (String, Bool) {
        guard let o else { return ("——", false) }
        if o.champion { return ("優勝", true) }
        if o.bankrupt { return ("夜逃げ", false) }
        if o.dissolved { return ("解散", false) }
        if o.reachedFinal { return ("決勝", true) }
        // 監査C-07: 「最後に通過した回戦」ではなく「敗れた回戦」を言う（3回戦で負けた人に「2回戦」と出さない）
        let n = o.roundsPassed
        if notEnteredGP { return ("不出場", false) }
        if n < names.count { return (names[n].replacingOccurrences(of: "GP", with: "") + "敗退", n > 0) }
        return ("準決勝敗退", true)
    }

    private func reachSub() -> String { Self.reachSubText(o, notEnteredGP: notEnteredGP) }

    static func reachSubText(_ o: YearOutcome?, notEnteredGP: Bool) -> String {
        guard let o else { return "" }
        if o.champion { return "頂グランプリ制覇" }
        if o.bankrupt { return "所持金が尽きてキャリア終了" }
        if o.dissolved { return "すれ違いが続き、\nコンビを解散した" }   // 「た」だけが2行目に落ちていた
        if o.reachedFinal { return "決勝の舞台に立った" }
        if notEnteredGP { return "エントリー費が払えず、\n頂グランプリに出られなかった" }
        return "頂グランプリ 到達段階"
    }

    /// GPに一度も出ていない年か（エントリー費が払えない＝WeekRunner の gpAlive=false）。出ていないのに「1回戦敗退」と出ていた。
    /// その年の出来事ログ（年ごとにリセット）に1回戦の行が無く、1回戦も通っていない時だけ true。表示専用
    private var notEnteredGP: Bool {
        Self.notEntered(o, loggedGPEntry: session.loggedGPEntry)
    }
    static func notEntered(_ o: YearOutcome?, loggedGPEntry: Bool) -> Bool {
        guard let o, o.roundsPassed == 0 else { return false }
        return !loggedGPEntry
    }
}

// MARK: 時間差表示（上から 0.15s 間隔）

private extension View {
    func stagger(_ index: Int, _ appear: Bool) -> some View {
        self
            .opacity(appear ? 1 : 0)
            .offset(y: appear ? 0 : 10)
            .animation(Theme.Motion.r(.easeOut(duration: Theme.Motion.std).delay(0.1 + Double(index) * 0.15)), value: appear)
    }
}

// MARK: 数え上げの数字（年に1度の集計を「数える」で見せる・0.8秒・演出ひかえめでは即値）

struct CountUpText: View {
    let value: Int
    var yen: Bool = false
    @State private var shown = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Text(yen ? Yen.text(shown) : "\(shown)")
            .monospacedDigit()
            .contentTransition(.numericText())
            .task(id: value) {
                if reduceMotion { shown = value; return }
                try? await MZSpeed.sleep(nanoseconds: 500_000_000)   // 判の押印の後から数え始める
                let steps = 20
                for i in 1...steps {
                    try? await MZSpeed.sleep(nanoseconds: 40_000_000)
                    withAnimation(Theme.Motion.r(.linear(duration: 0.04))) { shown = Int(Double(value) * Double(i) / Double(steps)) }
                }
                shown = value
            }
    }
}
