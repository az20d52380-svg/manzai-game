# ノウハウ集：漫才ゲームから次のゲームへ持っていく物 v0（2026-12-16）

オーナー：「キングオブコントバージョンとかダーツのプロゲームとかしたい。ノウハウ引き継げる？」「両方やりたい」。
読む人：新しいゲームのセッション（コント版 ~/conte-game・ダーツ版 ~/darts-game）。元の作品は **~/manzai-game（読むだけ・書き込まない）**。

## 要点3行
1. **進め方の決まり**（計算と画面を分ける・乱数を固定・数値は1か所・正典の Python → Swift → golden）と**発売の道具一式**はそのまま使う。
2. 部品はコピーして持っていく（元の repo を参照で共有しない＝漫才版の発売準備とぶつけない）。持っていく時に固有の名前（漫才・頂GP・谷口など）を消す。
3. オーナーとのやり方（日本語・やさしい言葉・止めない・決めるのはオーナー）は ~/.claude/CLAUDE.md と memory にある。新しいゲームでも同じ。

## §1 進め方の決まり（~/manzai-game/CLAUDE.md の「開発規律」）
- ゲームの計算は SwiftUI に依存しない純 Swift のパッケージ（`GameCore`）に置く。画面は別ターゲット。
- 乱数はシード固定の物を注入する（`GameCore/Sources/GameCore/RandomSource.swift`）。乱数を引く順番も正典。
- バランスの数値は `GameConfig.swift` 1か所に集め、全部【仮】。
- 数式は Python の正典（`tools/canon_v2.py` 等）→ Swift → `tools/gen_golden.py` で golden 再生成 → `swift test` を1コミットで揃える。golden を手で書き換えない。
- シミュレーション（`tools/sim_career.py`・`tools/bots_v3.py`）で、ボット数種×n=300→当たりだけ n=1000 で帯を測る。体感の問題は数値より先に演出・頻度・文で直す。
- アプリは `project.yml`（xcodegen）が正本。UI を変えたらシミュレータ（iPhone 17 だけ）で目視して完了。
- 大会・人物・事務所・審査員は全部架空（実在の大会名をゲーム内に出さない）。

## §2 持っていける部品（コピー元）
| 部品 | 場所（~/manzai-game 内） | コント版 | ダーツ版 |
|---|---|---|---|
| 週送り・行動・能力・体力・お金 | `GameCore/.../WeekRunner.swift` `GameEngine.swift` `GameState.swift` `Allocation.swift` | ほぼそのまま | 練習メニューに読み替え |
| 暦と大会（予選→準決勝→敗者復活→決勝） | `Calendar.swift` `Career.swift` | そのまま（大会名だけ架空に） | ツアーの大会・ランキングに読み替え |
| 選択の出来事（効果は方向だけ言葉で） | `ChoiceEvent*.swift`・skill `manzai-choice-events` | そのまま | そのまま |
| ネタ（完成度・客の反応・飽き） | `Neta.swift` | コントの台本（設定・役・小道具）に作り直す | 使わない（代わりに「投げ方」） |
| 審査員の講評（7人・直せる一点） | `JudgeTalk.swift`・skill `manzai-judge-comments` | 観点だけ変えて流用 | 解説者のコメントに |
| 決勝の生放送演出・暫定ボード・最終決戦 | `ManzaiGame/Sources/FinalsPresentationView.swift` `FinalsBroadcastIntro.swift` | ほぼそのまま | 試合の中継演出に流用 |
| 寄席の画面部品（色・字・札・吹き出し） | `ManzaiGame/Sources/Yose*.swift` `Theme*.swift` | 色を変えて流用 | 作り直し推奨（世界観が違う） |
| 顔と衣装をコードで描く | `tools/face_kit.py` `face_people.py` `face_export.py`（SVG→Assets）・`FaceArt.swift` | そのまま | そのまま（服をユニフォームに） |
| 舞台の人形（顔＋衣装） | `ManzaiGame/Sources/StageScene.swift` の `ManzaiFigure` | 3人組にも | 投げる人の全身に作り直し |
| 衣装ガチャ・天井・提供割合 | `ManzaiGame/Sources/Store/Gacha*.swift` `StageOutfit*.swift` `GachaView.swift` `GachaRatesView.swift` | そのまま | そのまま（ウェア・ダーツの見た目） |
| 課金・広告・iCloud | `Store/StoreManager.swift` `StoreIDs.swift` `AdProvider.swift` `AdMobProvider.swift` | そのまま | そのまま |
| 早送り・既読で飛ばす | `ChoiceEventOverlay.swift`（`EventSeen`） | そのまま | そのまま |
| 目視の撮影・自己点検 | `tools/shot.sh`（MZ_UI 等のフック）`tools/run_selftest.sh` | 名前を変えて | 名前を変えて |
| アイコン・ストア写真 | `tools/icon_kit.py` `tools/store_shot.swift` | そのまま | そのまま |
| 発売の文書 | `docs/release/*`（手順・特商法・プライバシー・年齢区分・提供割合）`docs/release/fast_track_1216.md` | 名前を差し替え | 名前を差し替え |
| 文章の書き方 | skill `manzai-drama-voice`（感情語を書かず物に背負わせる・採点ゲート） | そのまま | そのまま |

## §3 オーナーが決めた事（新作でも守る）
- 画面に勝率などの％を出さない。難しい言葉・色名を画面に出さない（やさしい言葉）。
- 出来事の2択は、はっきり違う方向にする（嫉妬や意地も選べる）。
- ガチャは見た目だけ・強さに関係しない・買ったらその場で引く（有料の券を貯めない）。
- 絵は Gemini を使わずコードで描く（AI っぽい絵はオーナーが嫌う）。Gemini を使う時は事前に相談・Flash は使わない。
- ストアの文・宣伝は他作と比べる形にしない。
- 決めるのはオーナー。決めることは「選択肢＋推奨」で文書に並べ、決めずに進められる所は進める。

## §4 新作ごとの注意
- **コント版**：実在の大会名（キングオブコント）はゲーム内に出さない＝架空の名前。漫才版と「俺と相方の15年」が同じになりすぎないよう、遊び方で一つ違いを入れる（例：トリオもある・設定と小道具を組むネタ作り・単独ライブ）。どこを変えるかはオーナーに選択肢で聞く。
- **ダーツ版**：試合の「投げる」部分が新しく作る遊び（狙う・ぶれる・01/クリケットの計算）。ここは GameCore に純粋な計算として置き、Python の正典とビット一致させる。実在の選手・団体・大会名は出さない。
