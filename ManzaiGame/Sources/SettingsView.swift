// SettingsView.swift
// S1b 設定（正本: uiux_vision_reply_part2 §S1b・難度低）。rSheet(上辺角丸)の白面リスト。
// 音量(BGM/SE)・プライバシーポリシー・（進行中のみ）このキャリアをやめる。
// 動かない項目（購入を復元・通知・データ管理・利用規約）は監査G-02で撤去。課金/通知を実装する時に戻す。

import SwiftUI
import GameCore

struct SettingsView: View {
    var onClose: () -> Void
    /// 進行中に開いた時だけ渡す（「この年をやめてタイトルへ」・監査G-04）。タイトル画面からは nil。
    var onQuitRun: (() -> Void)? = nil
    @AppStorage("vol_bgm") private var bgm: Double = 0.6   // SoundManager の既定（0.6）とそろえる（code_review_2026-10-19f §1）
    @AppStorage("vol_se") private var se: Double = 0.8
    @AppStorage(MZSpeed.key) private var animSpeed: Int = 0
    /// 0=通常 1=確認中（モーダルは1段だけ・code_review_share_settings_1117 #6）
    @State private var restartStep = 0
    @StateObject private var store = StoreManager.shared
    @State private var restoring = false
    private enum FullCover: String, Identifiable { case glossary, endingBook, rates; var id: String { rawValue } }
    @State private var cover: FullCover?

    var body: some View {
        ZStack {
            YoseColor.kinari.ignoresSafeArea()
            VStack(spacing: 0) {
                YoseHeaderBar(title: "設定", closeAction: onClose)
                    .onAppear {
                        store.clearMessage()
                        #if DEBUG
                        if let n = Int(ProcessInfo.processInfo.environment["MZ_STEP"] ?? "") { restartStep = n }
                        // 目視用：MZ_QUIT=1 で確認を出して約1.5秒後に「解散する」を押したのと同じにする（MZ_UI=week MZ_WEEK=settings と併用・tap_check_1025_v0 A）
                        if ProcessInfo.processInfo.environment["MZ_QUIT"] != nil, let q = onQuitRun {
                            restartStep = 1
                            Task { try? await Task.sleep(nanoseconds: 1_500_000_000); q() }
                        }
                        #endif
                    }
                GeometryReader { geo in
                ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        section("音量") {
                            volumeRow("BGM", value: $bgm)
                                .onChange(of: bgm) { _, _ in Sound.shared.refreshBGMVolume() }   // 即時反映
                            Rectangle().fill(YoseColor.kiDark).frame(height: 1)
                            volumeRow("SE", value: $se)
                                .onChange(of: se) { _, _ in Sound.play(.tap) }                   // 試し鳴らし
                        }
                        section("演出の速さ") {
                            Picker("演出の速さ", selection: $animSpeed) {
                                Text("ふつう").tag(0)
                                Text("はやい").tag(1)
                            }.pickerStyle(.segmented)
                            Text("大会・結果の演出が速くなる。勝ち負けは変わらない。").font(YoseFont.gothic(12, weight: .bold)).foregroundStyle(YoseColor.haiSumi).frame(maxWidth: .infinity, alignment: .leading)
                        }
                        section("購入") {
                            Button { Task { restoring = true; _ = await store.restore(); restoring = false } } label: {
                                linkRow(restoring ? "復元しています…" : "購入を復元", external: false)
                            }
                            .buttonStyle(.plain).disabled(restoring)
                            Text("前に買った有料の品を、この端末に戻す。").font(YoseFont.gothic(12, weight: .bold)).foregroundStyle(YoseColor.haiSumi).frame(maxWidth: .infinity, alignment: .leading)   // 何の購入かが分からなかった（firstlook_check_1027b #3）
                            if let m = store.lastMessage {
                                Text(m).font(YoseFont.mincho(13)).foregroundStyle(YoseColor.sumi)
                            }
                            Color.clear.frame(height: 0)
                                .onChange(of: store.lastMessage) { _, m in   // 復元の結果を読み上げる（#4）
                                    if let m { UIAccessibility.post(notification: .announcement, argument: m) }
                                }
                            Button { cover = .rates } label: { linkRow("衣装ガチャの提供割合", external: false, inApp: true) }
                                .buttonStyle(.plain)
                        }
                        section("遊び方") {
                            Button { cover = .glossary } label: { linkRow("用語集", external: false, inApp: true) }
                                .buttonStyle(.plain)
                        }
                        section("記録") {
                            Button { cover = .endingBook } label: { linkRow("エンディング図鑑", external: false, inApp: true) }
                                .buttonStyle(.plain)
                        }
                        // 監査G-02: 押しても何も起きない項目（購入を復元・通知・データ管理・利用規約）は撤去。
                        // プライバシーポリシーは審査5.1.1でアプリ内リンクが必須＝URLが決まり次第 AppInfo に入れる。
                        if let url = AppInfo.privacyPolicyURL {
                            section("規約") {
                                Link(destination: url) { linkRow("プライバシーポリシー") }
                            }
                        }
                        if let onQuitRun {
                            careerSection(onQuitRun).id("career")
                        }
            // 音楽クレジット（魔王魂の利用規約＝表記必須。削除しないこと・Resources/Audio/CREDITS.md 参照）
            Spacer(minLength: 16).frame(maxHeight: 40)   // 権利表記は中身の直下に近く置く（上に大きな空白を作らない）
            VStack(spacing: 4) {
                Text("権利表記・バージョン").font(YoseFont.gothic(12, weight: .heavy)).foregroundStyle(YoseColor.sumi)
                Rectangle().fill(YoseColor.kiDark).frame(height: 1).padding(.horizontal, 28)
                Text("音楽: 魔王魂 ／ 効果音: 効果音ラボ・On-Jin")
                    .font(YoseFont.gothic(12, weight: .bold)).foregroundStyle(YoseColor.sumi)
                Text("\(AppInfo.displayName) v\(AppInfo.version)")
                    .font(YoseFont.gothic(12, weight: .bold)).foregroundStyle(YoseColor.haiSumi)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity).padding(12).frame(minHeight: 64)
            .yoseKifuda(showNail: true)
            .padding(.top, 14)
            .id("credits")
                    }
                    .padding(.horizontal, YoseMetrics.screenMargin).padding(.vertical, 16)
                    .frame(minHeight: geo.size.height)
                }
                #if DEBUG
                // 目視用：MZ_SCROLL=career|credits でその段を上にして開く（設定の下側・スワイプできない定期の回の確認）
                .task {
                    if let id = ProcessInfo.processInfo.environment["MZ_SCROLL"] {
                        try? await MZSpeed.sleep(nanoseconds: 800_000_000)
                        proxy.scrollTo(id, anchor: .top)
                    }
                }
                #endif
                }
                }
            }
            if restartStep > 0, onQuitRun != nil { restartModal }
        }
        // 全画面の開き先は1つにまとめる（同じ View に fullScreenCover を2つ並べると片方が開かないことがある）
        .fullScreenCover(item: $cover) { c in
            switch c {
            case .glossary: GlossaryView { cover = nil }
            case .endingBook: EndingGalleryView { cover = nil }
            case .rates: GachaRatesView { cover = nil }
            }
        }
    }

    private func section<C: View>(_ title: String, @ViewBuilder _ content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Rectangle().fill(YoseColor.enji).frame(width: 5, height: 18)   // 見出しの左朱帯
                Text(title).font(YoseFont.sectionTitle).foregroundStyle(YoseColor.sumi).accessibilityAddTraits(.isHeader)
            }
            VStack(spacing: 12) { content() }
                .padding(YoseMetrics.padH + 2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .yoseHarigami()
        }
    }

    /// コンビを解散する＝最初からやり直す（確認1段・セーブは onQuitRun＝GameSession.abandonRun が消してタイトルへ戻す）
    @ViewBuilder
    private func restartBlock(_ onQuitRun: @escaping () -> Void) -> some View {
        Button { restartStep = 1 } label: {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill").font(.system(size: Font.mzScaled(14), weight: .black)).accessibilityHidden(true)
                Text("コンビを解散する")
            }
            .foregroundStyle(YoseColor.shu)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(YoseButtonStyle(.secondary))
        .overlay(Rectangle().stroke(YoseColor.shu, lineWidth: 2).padding(3).allowsHitTesting(false))   // 壊す操作の重み
    }

    /// 「このキャリア」：外の貼り紙枠は付けず、注意書きとボタンだけを直に置く（二重枠をやめる）
    private func careerSection(_ onQuitRun: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Rectangle().fill(YoseColor.enji).frame(width: 5, height: 18)
                Text("このキャリア").font(YoseFont.sectionTitle).foregroundStyle(YoseColor.sumi).accessibilityAddTraits(.isHeader)
            }
            Text("※解散すると、いまのコンビの記録は消えて最初からになります（図鑑・衣装・購入は残ります）").font(YoseFont.gothic(12, weight: .bold)).foregroundStyle(YoseColor.haiSumi)
            restartBlock(onQuitRun)
        }
    }

    /// 確認は画面を暗くして中央のモーダルに（「やめる」は二重の意味になるので取りやめは「もどる」）
    @ViewBuilder
    private var restartModal: some View {
        if let onQuitRun {
            YoseModal(title: "コンビを解散する",
                      primaryTitle: "解散する",
                      primaryAction: { onQuitRun() },
                      cancelTitle: "やめる", cancelAction: { restartStep = 0 }) {
                Text("今のコンビの記録は消えて、最初からになります。\n（エンディング図鑑・衣装・購入は残ります）")
                    .font(YoseFont.bodyBold).foregroundStyle(YoseColor.shu)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
            }
            .transition(.opacity)
        }
    }

    /// 音量: [−] 目盛りゲージ [＋] 数字（1段＝10。ゲージ直接ドラッグでも動く）
    private func volumeRow(_ label: String, value: Binding<Double>) -> some View {
        HStack(spacing: 8) {
            Text(label).font(YoseFont.bodyBold).foregroundStyle(YoseColor.sumi).lineLimit(1).minimumScaleFactor(0.5).frame(width: 36, alignment: .leading)
            Button { step(value, -0.1) } label: { Text("−").font(YoseFont.gothic(18, weight: .black)) }
                .accessibilityLabel("\(label)を下げる")
                .buttonStyle(YoseButtonStyle(.secondary)).frame(width: 40).disabled(value.wrappedValue <= 0.001)
            YoseGauge(value: value.wrappedValue, total: 1, fill: YoseColor.shu, height: 18, showTicks: false)
                .overlay { GeometryReader { geo in
                    HStack(spacing: 0) { ForEach(1..<10, id: \.self) { _ in Spacer(); Rectangle().fill(YoseColor.sumi.opacity(0.3)).frame(width: 1) }; Spacer() }
                        .allowsHitTesting(false)
                    // 触れただけで値が飛ばないよう、タップ位置か横向きのドラッグだけ反映（縦の指はスクロールへ・#1）
                    Color.clear.contentShape(Rectangle())
                        .onTapGesture(coordinateSpace: .local) { p in setGauge(value, p.x, geo.size.width) }
                        .gesture(DragGesture(minimumDistance: 8).onChanged { g in
                            guard abs(g.translation.width) > abs(g.translation.height) else { return }
                            setGauge(value, g.location.x, geo.size.width)
                        })
                } }
                .accessibilityHidden(true)
            Button { step(value, 0.1) } label: { Text("＋").font(YoseFont.gothic(18, weight: .black)) }
                .accessibilityLabel("\(label)を上げる")
                .buttonStyle(YoseButtonStyle(.secondary)).frame(width: 40).disabled(value.wrappedValue >= 0.999)
            Text("\(Int((value.wrappedValue * 100).rounded()))").font(YoseFont.number(20, weight: .heavy)).foregroundStyle(YoseColor.sumi)
                .lineLimit(1).minimumScaleFactor(0.5).frame(width: 36, alignment: .trailing)
                .accessibilityLabel("\(label)の音量")   // 何の数字かを読む（#3）
                .accessibilityValue("\(Int((value.wrappedValue * 100).rounded()))")
        }
    }

    private func setGauge(_ v: Binding<Double>, _ x: CGFloat, _ w: CGFloat) {
        guard w > 0 else { return }
        let r = Double(x / w)
        v.wrappedValue = (min(max(r, 0.0), 1.0) * 10.0).rounded() / 10.0
    }

    private func step(_ v: Binding<Double>, _ d: Double) {
        v.wrappedValue = min(max(((v.wrappedValue + d) * 10).rounded() / 10, 0), 1)
    }

    private func linkRow(_ label: String, external: Bool = true, inApp: Bool = false) -> some View {
        HStack { Text(label).font(YoseFont.bodyBold).foregroundStyle(YoseColor.sumi); Spacer()
            if external { Image(systemName: "arrow.up.right.square").font(.system(size: Font.mzScaled(13))).foregroundStyle(YoseColor.haiSumi).accessibilityHidden(true) }
            if inApp { Image(systemName: "chevron.right").font(.system(size: Font.mzScaled(13), weight: .bold)).foregroundStyle(YoseColor.haiSumi).accessibilityHidden(true) } }   // アプリの中の画面へ＝›（↗は外のサイトに見えた・firstlook_check_1027b #3）
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())   // 行の端も押せる
    }
}

/// 出荷情報の置き場（監査G-02/G-11/H-06）。名前とURLはオーナー確定待ち＝ここだけ書き換える。
enum AppInfo {
    /// アプリ名（ストア名・ホーム画面名と揃える）。2026-11-02 オーナー確定。
    static let displayName = "漫才王になろう"
    /// プライバシーポリシーのURL（審査5.1.1で必須）。nil の間は設定画面に行を出さない＝申請前に必ず埋める。
    static let privacyPolicyURL: URL? = nil
    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
    }
}


/// 用語集（設定内）。事実だけを1語1〜2行。数値は GameConfig の既定値に合わせて書く（変えたらここも直す）。
struct GlossaryView: View {
    var onClose: () -> Void

    private struct Group: Identifiable { let title: String; let rows: [(String, String)]; var id: String { title } }
    private static let groups: [Group] = [
        Group(title: "強さ", rows: [
            ("実力", "コンビの強さ。センス・発想・表現・華の4つから決まる。大会での勝ち上がりやすさに関わる。"),
            ("相性", "二人の息の合い方。実力に足されて数えられる。"),
            ("体力", "行動すると減り、休むと戻る。低いと稽古ができず、体調を崩して休むことがある（体調ダウン）。"),
            ("経験点", "練習やネタ書きでたまる5種の経験点。ネタ種・ことば帳・間\u{2060}（ま）・見せ場・場数。画面では「種・帳・間・見・場」の一字の丸で出る。能力アップで使う。能力アップ画面の「持ち分」は、今持っている数。"),
            ("能力", "センス・発想・表現・華・メンタル。経験点で上がる。メンタルは、本番の出来のばらつきを小さくする。"),
            ("ランク", "能力の高さを G から S までの文字で表したもの。能力が上がると文字も上がる。上がる時の知らせでは「番付」とも呼ぶ。"),
            ("特技", "余った経験点で覚える力。一度覚えたらずっと効く。"),
            ("未振分あり", "使っていない経験点が残っている印。能力アップで使うと消える。"),
        ]),
        Group(title: "ネタ", rows: [
            ("完成度", "ネタの仕上がり（0〜100）。ネタ書きで上がる。低いネタは本番の点が下がる。"),
            ("持ちネタ", "手元で使えるネタ。持てる本数に上限があり、コンビの「持ちネタ」に今の本数と上限が出る。使わないネタは「しまう」で外せる。"),
            ("勝負ネタ", "大会でかける1本。「コンビ」の「持ちネタ」にある「勝負ネタにする」か、大会の入口で選ぶ。選んだネタには「真剣勝負」の印が付く。"),
            ("仕上がりの段", "完成度を「書きかけ・形になってきた・仕上がってきた・仕上がった」の4つの段で見せる札。"),
            ("客の反応", "「コンビ」の「持ちネタ」に出る棒。「舞台に立つ」や「ネタ見せ会」でそのネタをかけるたびに、その日の客の反応で動く。そのネタを勝負ネタにした時、高いほど大会の本番の点が上がる。"),
            ("自信作", "完成度・舞台に立った回数・客の反応が、そろって育ったネタに付く札。"),
            ("見飽きられた", "同じネタを大会で使い続けると、客に見飽きられて本番の点が下がる。寝かせても戻らない。新しく書いたネタには飽きの減点は付かない。"),   // 候補 tired-notice-text（neta_audit_1115 N2）
        ]),
        Group(title: "暮らし", rows: [
            ("知名度", "どれだけ知られているか（0〜100）。舞台に立つと上がる。決勝では高いほど有利になる。"),
            ("所持金と生活費", "バイトや賞金で増える。\(GameConfig().livingInterval)週に1度、週の終わりに生活費が引かれる（基本は\(GameConfig().livingCost / 10_000)万円。住む部屋で増える）。引かれる時は「月末の支払い」で内わけが出る。"),
            ("借金と夜逃げ", "お金が足りないと借金になる。借金が\(-GameConfig().bankruptLine / 10_000)万円を超えると夜逃げになり、芸人は続けられない。"),
            ("回数券", "お店で買える。新幹線の回数券はその年のあいだ大阪の交通費が0になり、体力も減らない。銭湯の回数券は休んだ時の体力の戻りが増える（使える回数に限りがある）。"),
            ("稽古場の年契約", "お店で買える。その年のあいだ、稽古の伸びが少し増える。年が替わると切れる。"),
            ("部屋", "お店の「部屋を選ぶ」で住む部屋を替えられる。良い部屋ほど家賃が生活費に上乗せされるが、休んだ時に体力がよく戻る。下の部屋へはいつでも戻れる。"),
        ]),
        Group(title: "週の行動", rows: [
            ("出張中・休演", "その週は稽古ができない印。出張中は撮影などの仕事が入っている週、休演は体力が足りない週。"),
            ("オファー", "知名度が上がると届く仕事の誘い（ひな壇・ラジオ・ロケ・営業）。受けるとお金と知名度が入り、体力が減る。知名度が高いほど、選べる札が増える。"),
        ]),
        Group(title: "コンビ", rows: [
            ("すれ違い", "相性が上がらない週が続くとたまる。途中で予告が出る。相方とネタの話をする・ネタ合わせをした週は、すれ違いが減る。二人で舞台に立つ週は、たまらない。たまりきるとコンビは解散する。"),
        ]),
        Group(title: "大会", rows: [
            ("戦績", "「コンビ」の画面のタブ。今年の大会の結果と、これまでの頂グランプリの到達が並ぶ。"),
            ("年間香盤", "1年の大会と予定を週ごとに並べた表。下の「日程」から見られる。"),
            ("エントリー費・交通費", "大会に出るたびにエントリー費がかかる。大阪の大会（大阪遠征）は交通費も要り、夜行バスは安いが体力を使い、新幹線は高いが体力が減らない。"),
            ("客席のウケ", "大会の結果に出る、ネタの間の客の反応の波。ツカミ（出だし）・中盤・オチ（締め）の3つに分けて見せる。"),
            ("ハマった夜", "本番でまれに起きる、ネタが客にぴたりとハマった回。その舞台の点が大きく上がる。狙っては起こせない。"),
            ("出順抽選", "決勝でネタをかける順番を決めるくじ。順番は運で決まる。"),
            ("暫定席", "決勝の1本目で、その時点の上位3組が座る席。後の組に抜かれると席を離れる。最後まで残った3組が最終決戦へ進む。"),
            ("王手", "決勝の最後の勝負で、あと1票で優勝が決まる組に付く印。"),
            ("頂グランプリの回戦", "予選は1回戦・2回戦・3回戦・準々決勝・準決勝。「通過」は次の回戦へ進むこと、「敗退」はその年の頂グランプリがそこで終わること（準決勝で落ちた時だけ敗者復活がある）。勝ち上がると決勝に出られる。画面では「頂GP」とも書く。"),
            ("敗者復活", "頂グランプリの準決勝で落ちたコンビが出られる、決勝と同じ週の舞台。勝ち上がると、そのまま決勝に出られる。"),
            ("決勝", "頂グランプリの最後の舞台（第\(GameConfig().calendar.gpFinalWeek)週）。ネタは1本目と2本目を選べる。2本目は「温存の一手」とも書く。"),
            ("最終決戦", "決勝の1本目のあと、暫定席に最後まで残った3組だけが進む最後の勝負。"),
            ("エンディング図鑑", "キャリアの終わり方の記録。見た結末が並び、あとから読み返せる。"),
        ]),
    ]

    var body: some View {
        ZStack {
            YoseColor.kinari.ignoresSafeArea()
            VStack(spacing: 0) {
                YoseHeaderBar(title: "用語集", closeAction: onClose)
                ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        ForEach(Self.groups) { g in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(spacing: 8) {
                                    Rectangle().fill(YoseColor.enji).frame(width: 5, height: 18)
                                    Text(g.title).font(YoseFont.sectionTitle).foregroundStyle(YoseColor.sumi).accessibilityAddTraits(.isHeader)
                                }
                                VStack(alignment: .leading, spacing: 12) {
                                    ForEach(g.rows, id: \.0) { r in
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(r.0).font(YoseFont.gothic(14, weight: .heavy)).foregroundStyle(YoseColor.enji)
                                            Text(r.1).font(YoseFont.gothic(13, weight: .bold)).foregroundStyle(YoseColor.sumi)
                                                .fixedSize(horizontal: false, vertical: true)
                                        }
                                    }
                                }
                                .padding(YoseMetrics.padH + 2)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .yoseHarigami()
                            }.id(g.id)
                        }
                    }
                    .padding(.horizontal, YoseMetrics.screenMargin).padding(.vertical, 16)
                }
                #if DEBUG
                // 目視用：MZ_GLOSS=<節の番号 0〜> でその節を上に送って開く（スワイプできない定期の回の確認）
                .onAppear {
                    if let n = ProcessInfo.processInfo.environment["MZ_GLOSS"].flatMap(Int.init), Self.groups.indices.contains(n) {
                        DispatchQueue.main.async { proxy.scrollTo(Self.groups[n].id, anchor: .top) }
                    }
                }
                #endif
                }
            }
        }
    }
}
