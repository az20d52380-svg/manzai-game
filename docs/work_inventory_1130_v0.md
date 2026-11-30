# 12年目以降の空白週：今の仕組みの棚卸し v0（2026-11-30・材料まで・コード未変更）

節構成：§1 今ある仕事/劇場/営業/単独/テレビ ／ §2 週の行動と大会の資格 ／ §3 実測の材料 ／ §4 調査の案→付け先の対応表 ／ §5 足す時に触るファイル ／ §6 規律A

## §1 今ある「仕事・オファー・劇場・営業・単独・テレビ」
| 物 | 決まる所 | 発生条件 | お金（手元） | 知名度 | 能力 | 体力 | 乱数・規律A |
|---|---|---|---|---|---|---|---|
| オファー ひな壇 | GameCore `GameConfig.offersNamed[0]`／抽選 `GameEngine.rollOffer`／適用 `applyOffer`（WeekRunner.proceed の free 区間で抽選→ `resolveAction(.acceptOffer)`） | 大会等のない自由週。発生率は知名度帯（<10:5%／<30:15%／<55:30%／以上50%）。種類は50/50×50/50 | +12万 | +3 | 表現+2 | -15 | **使う**（本編RNG。無ヒット1draw・ヒット3draw）＝golden対象 |
| オファー ラジオ | 同 [1] | 同 | +10万 | +2 | 表現+2 | -10 | 同 |
| オファー ロケ | 同 [2] | 同 | +22万 | +2 | なし | -25 | 同 |
| オファー 営業 | 同 [3]（名前「営業」＝オファーの1種。**独立した営業行動は無い**） | 同 | +28万 | +1 | なし | -20 | 同 |
| 追加の札 | `GameEngine.extraOffers`（別系列の塩つき SplitMix64）。知名度30/55で札が2/3枚 | inviteSeed があり、1枚目が出た週 | 同上（選んだ札） | - | - | - | 本編RNG非消費（別決定論）＝golden非干渉 |
| テレビ慣れ | `applyOffer`＋`GameState.offerWeeks`。直近6週に4回以上受けると、受けるたびセンス・表現-0.5 | オファーを受けた時 | - | - | センス・表現-0.5 | - | 乱数なし（決定的）。ただし state に値が入るので sim/golden の突き合わせ対象 |
| 「フリーライブ」（画面では「舞台に立つ」） | `trainings[.フリーライブ]`・`netaWork`（ライブ完成度+6） | いつでも選べる稽古 | 0（無料） | +1 | 存在感経験+3・間合い経験+1 | -30 | 乱数なし |
| 「ネタ見せ会」 | `trainings[.ネタ見せ会]` | 同 | -8万 | 0 | 間合い+6・胆力+3（経験点） | -30 | 乱数なし |
| 「エントリーライブ」（内部名 `.ランニング・サウナ`）・「大喜利ライブ」（`.作家の勉強会`） | `trainings`／ラベルは `CommandData.cards(.練習)` | 同 | -8万 | 0 | 胆力+6／閃き+6 | -10／-20 | 乱数なし |
| バイト（3種） | `GameConfig.jobs` ／ `applyJob` | いつでも | +3.2/6.4/9.6万 | 0 | 0 | -10/-20/-30 | 「キツい」だけ体調ダウン抽選（本編RNG 1draw：`resolveAction` で体力<injuryThreshold の時） |
| 劇場 | **仕組みなし**。DEBUG/文言だけ（`S6bView`・`Endings` の会場ランク＝所持金帯の表示専用、`venueTier*Money`）。劇場メンバー制・ランク・出番は未実装 | - | - | - | - | - | - |
| 単独ライブ | **無い**（late_game_content_v0 §3 の V4 が案のみ） | - | - | - | - | - | - |
| テレビ | オファーのひな壇・ラジオ・ロケだけ。ネタ番組・冠は無い | - | - | - | - | - | - |
| 先輩の誘い（§102 週末の誘い） | `GameEngine.rollInvite`（別シード）＋アプリ `.weekendInvite` | 週末 | 選択による | - | - | - | 別シード＝本編RNG非消費 |
| 週次ランダムイベント | **アプリ側** `GameSession.rollWeeklyRandomEvent`（`uiEventRng`＝別系列）。確率 `weeklyEventRate`=12%、年ごとの上限 `weeklyEventCap(year:)`（若手4/中堅3/ベテラン3・11/30 決定・仮） | 確定発火のない自由週。1回制・ゲート付き | 選択による | 〃 | 〃 | 〃 | UI乱数＝golden非干渉 |
| 週頭の掛け合い | `GameSession.rollWeekBanter`（`uiEventRng`・空白帯は55%） | 週頭 | 0 | 0 | 0 | 0 | UI乱数 |

## §2 週の行動と大会の資格
- 週の流れ（`WeekRunner.proceed`）：大会→GP回戦→決勝週→**free**（ここで `rollOffer`・療養判定）→会計→週末（生活費・夜逃げ・すれ違い）。大会週に出るか決める入力と、自由週の行動入力の2種。
- 自由週の選択肢（`WeekAction`＝`train/job/rest/acceptOffer` の4 case。`Career.swift`）：稽古（ネタ作り・ネタ合わせ・フリーライブ・ネタ見せ会・エントリーライブ・大喜利ライブ・ボイトレ・喫茶店/ファミレスで書く）／バイト3種／休む5種（家・気分転換・相方・サウナ・温泉）／オファー（ある週のみ）。画面は `CommandData`（4枚の主カード＋種類一覧）＋ `WeekMainView`。
- 体力ゲート：体力<`staminaGate` で稽古不可（強制で休養）。療養中は選べない。
- 大会のない週：上記の行動（稽古・バイト・休む）＋オファー抽選＋UIのイベント/掛け合い。**お金と知名度を伸ばす手段はバイトとオファーだけ**（フリーライブは知名度+1が最大）。
- 大会の資格（`CalendarConfig.tournaments`・`TournamentSpec.Eligibility`）：春新人賞A(12週)・春新人賞B(15)・夏中堅賞(27)・寒梅漫才杯(46)＝**芸歴10年以内**／若手限定賞(35)＝**5年以内**／大阪戎(29)＝**制限なし**（ライン22・賞金10万）／推薦制中堅賞(38)＝**知名度30以上**／THE HANA(32/37/42/44)＝女性コンビのみ。GP（30/39/41/43/45/47）は結成15年以内で年数制限なし（本編は15年で完結）。
- よって12年目以降に出られるのは 大阪戎(29)・推薦制中堅賞(38)・GP6回（30/39/41/43/45/47）だけ。12年目の空き週は late_game_content_v0 §3 の数え方で 週1〜11・13〜14・16〜26・28・31〜34・36〜37・40・42・44・48（約28週）。

## §3 実測の材料
- `docs/playtest_late_1107.md`：11〜15年目の画面の崩れは無し。12年目香盤は4〜10月に大会が無く、バイトの印だけ（中・判断要）。週次抽選イベントは6年目以降ほぼ0回だった（当時の通算15回上限）→ 11/30 に年ごと上限（4/3/3）へ変更済み（現コード `weeklyEventCap(year:)`）。
- `docs/late_game_content_v0.md §3`（V1〜V4・全て仮）：V1 芸歴不問の春の賞レース（18週・ライン32・手元30万・知名度小・6年目〜）／V2 夏の大きな営業（23週・出演料12万・知名度+1・知名度30以上かつ体力40以上・判定なし）／V3 秋のベテラン杯（33週・ライン36・60万・11年目〜）／V4 単独ライブ（36週・売上10〜25万・知名度+2・8年目〜・ネタ3本以上・判定なし）。12年目なら18・23・33・36の4か所が埋まる。実測は未了。
- `docs/blank_weeks_measure_v1.md`：空白＝大会・イベント・オファー・療養のどれも無い週で、割合は約50〜55%。イベント率を上げても最長の空白は10〜12週から約0.4週しか縮まず、強制挿入も1〜2週。空白は「抽選の数」では解けない＝**決まった週に固定の仕事を置く**方が効く。
- 結論の使いどころ：固定週の仕事（V2/V4型）は判定なし＝帯（決勝・優勝率）を直接は動かさず、増えるのは所持金・知名度だけ。V1/V3 は賞レースなので再測要。

## §4 調査（theater_membership_research_1130_v0）の案 → 付け先
| 調査の案（§・節） | 付け先 | 触る層 | 備考 |
|---|---|---|---|
| §1 劇場ランク（若葉/錦/極）・隔月バトル・年1降格・18年目卒業 | 新しい状態 `theaterRank`＋年次判定。降格＝出番の下限が消える | GameState（Optional 追加）＋年の締め（アプリ GameSession か GameCore の YearOutcome 周り） | 卒業は careerYears=15 より先＝本編には出ない。隔月バトルは UI イベント（`ChoiceEventKind`）で表現するのが軽い |
| §2 劇場ウケ値・客票・作家評価・出番数の合成。賞レース結果は加点の一部 | 新しい連続値 `theaterScore`。大会結果（`weekResults`）・ネタ buzz（`netaBuzzAlpha` の既存 buzz）から更新 | GameState＋アプリ（ネタ buzz は GameSession.applyNetaWork 側） | 既存の `neta.buzz`・`polish` を材料にすれば新しい式は最小。賞レース向きの長尺型ネタの扱いは Neta 側の型が要る |
| §3 空き枠に「劇場出番」（枠数が抽選・ランクと直近ウケで当選率）・本公演枠・代演イベント・楽屋の号数 | 自由週の行動（新しいカード）か週頭の選択イベント。当選率の抽選は **UI乱数（`uiEventRng`）** にする | `CommandData`（カード）／`WeekMainView`／`GameSession`／`ChoiceEventData`（代演・ランクバトル） | 当選抽選を GameCore（`rng`）に入れると golden が動く |
| §4 出番ギャラは数百〜数千円。主催ライブ（客入り×取り分）が主軸 | 劇場出番は「ほぼ無給・ウケ値と知名度が主」。お金は単独ライブ側 | 数値は GameConfig（アプリが読む値でも可） | 現行の稽古（無料のフリーライブ）と役割が被る＝差を付ける設計が要る（出番はランク依存・フリーライブは常時） |
| §5 営業：知名度が高いほど当選↑・中ギャラ | 既存オファー「営業」（`offersNamed[3]`・知名度帯で発生率↑）を固定週版で複製、または V2（23週・知名度30以上・出演料12万） | 固定週ならアプリ側カード（判定なし・既存 `applyOffer` を呼ぶだけ）／本編の抽選に頼るなら GameCore | 現状の営業は50×50で出る本編抽選。ここを触ると golden が動く |
| §5 単独ライブ：準備→開催・会場段階（小→中→大ホール→アリーナ）・客入りで取り分 | V4型。「準備の週（稽古扱い）→開催週」の2段。売上＝知名度×段 | 新しい `WeekAction` か、アプリ側の複合カード（`.train` を内部で流用）。会場段階は既存 `venueTier*Money` の考えが近い | 新 `WeekAction` case は Codable・中断セーブ・全 switch に波及。アプリ側のカードで `.rest`/`.job` 等に落とすのが最小 |
| §5 テレビ：ネタ番組＝ネタ力／ひな壇＝トーク力（表現）／ロケ＝体力＋人柄／冠＝知名度の閾値 | 既存オファー4種に「条件（能力・体力・知名度）で解放・結果が変わる」ゲートを足す。または固定週のテレビ枠（V2型） | `GameConfig.offersNamed`／アプリの `CommandData.offerBlurb`／ゲートはアプリ側で判定 | 条件で札を絞る処理は `extraOffers`（別系列）と同じ位置＝本編RNGを動かさない |
| §5 失敗系（劇場降格・営業の依頼減・18年目卒業） | ランク・ウケ値の下降と「依頼数」の連続値 | GameState（Optional）＋年の締め | 夜逃げ・すれ違い（`applyWeekEnd`／`applyRiftWeekEnd`）は触らない |
| §5 ループ（知名度で営業が増え・劇場在籍が営業の入り口） | 営業の当選率を `theaterRank` の関数にする | アプリ側の判定のみ（別抽選） | 既存 `offerRates`（知名度のみ）には触らない |

## §5 足す時に触るファイル
- 画面と行動カード（アプリ側）：`ManzaiGame/Sources/CommandData.swift`（`CommandCatalog.cards/extraCards`・`offerBlurb`）、`WeekMainView.swift`（カードの出し分け・オファー帯・押し分け）、`GameSession.swift`（週の解決・イベント抽選・セーブ `Snapshot` の項目追加＝`weeklyEventFiredByYear` が先例）、`ChoiceEventData.swift`／`ChoiceEventStageData.swift`（ランクバトル・代演など）、`DialogueData`（台詞）、`Endings.swift`／`S6bView.swift`（劇場名・会場ランクの表示）。
- 数値（GameCore に置くが判定に関与しないもの）：`GameConfig.swift`（`offersNamed`・新しい仮値）。`GameState.swift` へ追加する項目は **Optional＋Codable**（`offerWeeks` が先例＝旧セーブ互換）。
- 判定・乱数に関わる側：`GameEngine.swift`（`applyOffer`／`rollOffer`／`extraOffers`）、`WeekRunner.swift`（proceed の free 区間・`resolveAction`・Snapshot）、`Career.swift`（`WeekAction`）。ここを触る案は避けたい（§6）。
- 資格・カレンダー：大会を作らない決定なので `Calendar.swift` は触らない（今ある `Eligibility` は流用不要）。
- テスト：`GameCore/Tests/GameCoreTests/`（`WeekRunnerGoldenTests`・`GoldenTests`・`CareerGoldenTests`・`FeatureGoldenTests`）、アプリ `ManzaiGame/Tests/`（`CommandCatalogTests` など）、`tools/gen_golden*.py`・`check_golden_sync.py`（正典 `tools/sim_career.py` との同期）。

## §6 規律A（数式・乱数消費順・golden）に触る所／触らずに済む所
**触る（避けたい）**
- `WeekRunner.proceed` の free 区間で `rollOffer`（本編RNG 1〜3draw）の前後に抽選を足す／`rollOffer` の発生率・種類の式を変える：乱数列の消費順が変わり、3年ビット一致の golden が壊れる。正典 `tools/sim_career.py` → GameCore → `gen_golden.py` 再生成 → `swift test` を1コミットで揃える手順になる。
- 新しい `WeekAction` case／`GameEngine.applyOffer` の効果式変更／`offerFatigue*` の仕様変更：sim 側と突き合わせが要る。
- 大会ライン・賞金（V1/V3 を賞レース化する場合の `CalendarConfig`）：`calendar` を触る＝sim_career.TOURNAMENTS・golden・帯の再測。
- `applyWeekEnd`・`applyRiftWeekEnd`（生活費・夜逃げ・すれ違い）と本番スコア式（`perform`）：全部触らない。

**触らずに済む（推奨の足し方）**
- 当選・発生の抽選は **`GameSession.uiEventRng`（UI専用）か、`inviteSeed` 系の別シード決定論**に載せる（週次イベント・掛け合い・`extraOffers` が先例）。本編 `rng` は消費しない。
- 劇場出番・営業・単独・テレビ枠は、アプリ側の新しいカードで、効果は既存の `applyOffer`／`applyJob`／`applyTraining` の組み合わせ（お金・知名度・体力・経験点）に落とす。新しい式を書かなければ golden は不変。
- 新しい状態（`theaterRank`・`theaterScore`・単独の会場段階）は `GameState` の Optional 追加かアプリ側のセーブ項目（`GameSession.Snapshot`）。判定に使わず「見せる・条件に使う・お金に使う」だけにする。
- 固定週の仕事は判定なし（V2/V4型）＝帯を直接動かさない。ただし所持金が増えるので、**実測（帯・解散率の再測）は規律Aではないが必要**：12年目以降のお金の増え方が終盤の余裕を変える（late_game_content_v0 §3 の注記どおり）。
- 賞レース形（V1/V3）は大会の追加＝オーナー決定（大会は作らない）と矛盾するので対象外。

## 付記（次の一手の材料・決めない範囲）
1. 先に作れる最小形：自由週のカードを「12年目以降だけ」増やす出し分け（`CommandCatalog` ＋ `WeekMainView`）。効果は既存の稽古・オファーの値をコピーした仮値で足りる。
2. 固定週にするか自由週のカード常設にするかは未決（固定週＝空白の穴埋めに強い／常設＝実装が軽い）。→オーナー判断。
3. 実測の足し方：`tools/` に空白週の測定（`measure_blank_weeks_v1.py`）が既にあり、V2/V4 の所持金・解散率・決勝率への影響を同じ枠で測れる。
