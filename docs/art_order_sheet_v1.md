# アート発注書 v1（Gemini の絵のモデル用・2026-12-02）

8月の v0 を、今のゲームに合わせて作り直した。v0 との違いは art_inventory_1202_v0.md §3 にまとめてある。
- 描くのは `python3 tools/gen_art.py <ID> [枚数]`。出来た絵は art_out/ に入る（git には入れない）。
- 絵のモデルは Pro 版を使う（Flash 系は使わない）。
- 決めるのはオーナー：どの案を採るか、画風。下の画風は【推奨】で、今の画面の色（寄席の和風）に合わせたもの。

## 要点3行
1. 順番はアイコン → タイトルの絵 → エンディング8枚 → 二人の立ち絵（art_inventory §4）。
2. 二人は性別も名前も変わるので、顔や性別がはっきり出ない絵柄（後ろ姿・シルエット・顔のない人形）を基本にする。
3. タイトルの文字「漫才王になろう」は絵にせず、アプリの書体で重ねる（絵のモデルは日本語の字がくずれやすい）。

## §0 共通の画風【推奨：寄席の和風】
アプリの色：生成り #F5F0E1、朱 #BD3C28、臙脂 #7D221E、墨 #2B2B2B、黒漆 #1E1916、金 #C1A550。
```prompt:STYLE
Art style: flat Japanese "yose" vaudeville-theater illustration. Limited palette only: off-white #F5F0E1, vermilion #BD3C28, deep crimson #7D221E, ink black #2B2B2B, lacquer black #1E1916, muted gold #C1A550. Clean shapes, subtle washi-paper texture, no gradients except soft spotlight glow. No photorealism, no 3D, no anime faces, no text or letters unless explicitly requested. Original design, not resembling any existing brand, character or real person.
```

## §1 アプリのアイコン（1024×1024・透明なし）
11/07 の下書き3案（app_icon_drafts_1107_v0.md）を本番の絵にする。D は新しい案。

```prompt:ICON_A
App icon, 1024x1024 square, full bleed, no transparency, no rounded corners (the OS rounds them). A single large vermilion Japanese hanko seal stamp, slightly imperfect ink texture, containing the kanji 漫 in bold seal script, centered on an off-white washi paper background. Must be readable at 60px.
```
```prompt:ICON_B
App icon, 1024x1024 square, full bleed, no transparency, no rounded corners. A classic stand microphone centered on a small wooden stage, framed by heavy crimson theater curtains on both sides, a warm gold spotlight from above. Simple bold silhouette shapes so it reads at 60px. No text.
```
B の詰め（12/02 オーナーが B に決定）。四隅まで絵で埋める。
```prompt:ICON_B2
App icon artwork, exactly square, the illustration must fill the ENTIRE canvas edge to edge: no border, no frame, no white or off-white margin, no rounded corners, no drop shadow around the image. Scene: a classic stand microphone centered on a small wooden stage, heavy crimson theater curtains hanging from the very top edge and running off the left and right edges, a warm gold spotlight cone from above onto the microphone, dark backstage background behind. Bold simple flat shapes, readable at 60px. No text.
```
```prompt:ICON_C
App icon, 1024x1024 square, full bleed, no transparency, no rounded corners. Lacquer black background, a bold muted-gold kanji 王 in the center, with two small round off-white figures (a comedy duo seen as simple round silhouettes) standing at its base. Minimal, readable at 60px.
```
```prompt:ICON_D
App icon, 1024x1024 square, full bleed, no transparency, no rounded corners. Two simple silhouettes of a comedy duo seen from behind, standing on either side of a single stand microphone, facing a bright gold spotlight, crimson curtain edges at top. Bold flat shapes, no faces, no text, readable at 60px.
```

## §2 タイトル画面の絵（縦 9:16・文字なし）
上の3分の1は空けておく（アプリの書体でタイトルを重ねるため）。
```prompt:KEYVISUAL
Vertical 9:16 illustration, no text. A small Japanese comedy theater stage at night seen from the audience seats: a single stand microphone in a gold spotlight, two performers' silhouettes walking out from the wings toward it (seen from behind, gender-neutral, no faces). Striped Japanese theater curtain (black, persimmon, green stripes) partially drawn at the top. Keep the upper third calm and dark for a title overlay.
```

## §3 エンディングの一枚絵（8枚・横 4:3・文字なし）
どの場面かは Endings.swift の8種に合わせる。プロンプトは次の段で書く（アイコンとタイトルの絵が決まり、画風が固まってから）。

## §4 二人の立ち絵
今の人形（ManzaiFigure・6画面で共用）を差し替える。最初は「標準の衣装の二人を1組」だけ試し、性別4通り・衣装14種を色替えで回せるか確かめてから広げる。プロンプトは画風が決まってから書く。

## §5 やらないこと
- 実在の芸人・既存のゲームやアニメに似せない。
- 絵の中に日本語の長い文字を入れない（アイコンの1字だけ例外）。
- ％の表示など、ゲームのルールに関わる文字を絵に描かない。
