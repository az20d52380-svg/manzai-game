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

## §6 審査員・司会・対戦相手の顔（12/02 オーナー指示・節約＝1枚に8人並べて切り分ける）
1枚に横4×縦2の8マス。後で tools で8つに切る。顔と服はこのシートを基準に、他のシートにも同じ画風を使う。
```prompt:FACES_JUDGES
A character sheet: exactly 8 bust portraits arranged in a perfectly even grid of 4 columns and 2 rows, each cell the same square size, each on a plain off-white #F5F0E1 background, separated by thin even gaps. Each cell shows one person from the chest up, facing forward, friendly simple face (dot-like eyes, small mouth), consistent character design across all 8. No names, no text, no borders inside cells.
Row 1, left to right:
1. 78-year-old legendary comedy veteran, white slicked-back hair, short white beard, stern quiet expression, dark charcoal haori over kimono.
2. 66-year-old warm but sharp veteran performer, silver hair in a neat bun, gentle smile, deep vermilion kimono.
3. 34-year-old young genius champion, analytical, short brown hair, smart navy jacket with white t-shirt.
4. 52-year-old famous loud tsukkomi turned actor, short black hair, intense big grin, black suit with red tie.
Row 2, left to right:
5. 47-year-old TV comedy writer, calm and precise, short dark hair, thin-rimmed glasses, grey cardigan over white shirt.
6. 70-year-old eccentric rakugo master, long tied-back golden-dyed hair, playful half smile, mustard-yellow kimono.
7. 41-year-old popular TV host and former comedian, wavy brown long hair, bright open expression, crimson blazer.
8. The show's MC: 40s, slicked-back black hair, confident showman smile, black tuxedo with bow tie.
```

審査員・司会の作り直し（12/02 オーナー「微妙・重厚感と緊張感がない」→ judge_look_research_1202_v0.md §3）
```prompt:FACES_JUDGES2
A single image: a 4 columns by 2 rows grid of eight equally sized square cells, thin dark gutters between cells, each cell showing one adult person as a chest-up portrait, facing the viewer slightly angled. Mature, serious, semi-realistic painterly illustration (graphic novel / dark seinen manga style with realistic proportions), heavy chiaroscuro lighting, deep black-brown backgrounds with a single spotlight from above-left, strong shadows, visible skin texture and wrinkles, sharp narrowed eyes. Mood: heavy, tense, judging panel of a high-stakes Japanese comedy championship. No cute or chibi deformation, no big eyes, no pastel colors, no smiles except faint ones. Same style, framing and lighting in all eight cells.
Row 1, left to right: (1) a 78-year-old Japanese man, short cropped white hair, deep wrinkles, thin sharp eyes, expressionless, black suit and plain tie, arms crossed, no glasses. (2) a 66-year-old Japanese woman, permed grey-streaked hair to the shoulders, thin-rimmed glasses, deep green tailored jacket with a pearl necklace, mouth faintly smiling but eyes unsmiling. (3) a 34-year-old Japanese man, short swept black hair, slim black-framed glasses, grey suit with no tie, cool half-lidded eyes, one hand on his chin. (4) a 52-year-old Japanese man, close-cropped hair, thick eyebrows, tanned thick neck, navy suit with open collar, jaw clenched, eyes glistening with intense emotion.
Row 2, left to right: (5) a 47-year-old Japanese man, neatly side-parted hair, thin metal-frame glasses, charcoal suit and narrow tie, emotionless direct stare. (6) a 70-year-old Japanese man, swept-back white hair, thin white moustache, wearing a grey-blue traditional haori over a kimono, faint enigmatic smirk, narrow slit eyes. (7) a 41-year-old Japanese woman, black hair tied up, defined eyes and makeup, black blazer, lips pressed together, observing coolly. (8) a 43-year-old Japanese man in the host role, neat black hair, dark formal suit with a bow tie, slightly brighter lighting than the others, tight serious expression.
All eight are completely fictional characters. Do not resemble any real person, celebrity or comedian; invent original faces. No text, no captions, no logos, no watermark.
```

審査員・司会の3回目（12/02 オーナー「リアルすぎ・M-1がアニメになったら」「顔の作り方は野球ゲームのサクセスくらいの簡潔さ」）。特定の作品の絵柄は写さず、「簡潔なアニメ顔」という一般的な性質だけを指示する。
```prompt:FACES_JUDGES3
A single image: a 4 columns by 2 rows grid of eight equally sized square cells, thin dark gutters. Each cell: one character, chest-up, facing forward.
Art style: clean Japanese TV-anime character illustration for a mobile game. Simple, readable faces: clear outline, flat cel shading with only 2 tones, simple almond eyes (not huge, no sparkles), nose as a tiny line, simple mouth. Slightly stylized proportions (head a bit large, about 3.5 heads tall feel) but NOT chibi and NOT realistic: no skin texture, no painterly rendering, no photorealistic lighting. Background: dark brown studio with a soft spotlight behind each character. Mood: a tense, serious judging panel of a big comedy championship, as if the show were adapted into an anime.
Row 1: (1) 78-year-old legendary veteran comedian, short white hair, thick white eyebrows, stern narrow eyes, arms crossed, black suit and black tie. (2) 66-year-old veteran female performer, silver hair in a neat bun, thin glasses, faint knowing smile, deep vermilion kimono. (3) 34-year-old young genius former champion, short black hair, black-framed glasses, grey suit without tie, hand on chin, calm analytical look. (4) 52-year-old loud passionate former tsukkomi, buzz-cut black hair, thick eyebrows, intense clenched jaw, navy suit with open collar.
Row 2: (5) 47-year-old TV comedy writer, neat side-parted dark hair, thin metal glasses, expressionless, charcoal suit and narrow tie. (6) 70-year-old rakugo master, swept-back white hair, thin white moustache, faint mysterious smile, grey-blue haori over kimono. (7) 41-year-old popular female TV host and former comedian, long wavy brown hair, sharp confident eyes, crimson blazer. (8) The show's MC in his 40s, slicked-back black hair, confident showman smile, black tuxedo with bow tie, slightly brighter light.
All characters are original and fictional; do not resemble any real person or any existing game or anime character. No text, no captions.
```

審査員・司会の4回目（12/02 オーナー「手描きの見本の方向で、デザインは Gemini に」）。参考の絵＝docs/face_sample_1202.svg を PNG にした物（ART_REF で渡す）。
```prompt:FACES_JUDGES4
The attached image is a rough style reference drawn by hand. Redraw it as a polished, professionally designed character sheet for a Japanese mobile game, keeping EXACTLY the same construction and art style:
- Super-deformed proportions: very large rounded head, small body (about 2 heads tall), chest-up framing.
- Eyes are simple solid black dots or small ovals (women: a vertical oval with one small white highlight). No anime eyes, no irises, no sparkles. No nose. Mouth is a single simple line or a small filled shape. Small pink cheek blush.
- One uniform dark-brown outline weight on everything. Flat color fills with exactly one hard-edged shadow tone. No gradients, no airbrush, no painterly texture, no realistic lighting, no 3D.
- Personality comes from eyebrow angle, mouth shape, hair silhouette, glasses, and clothes.
Make the designs more appealing and distinctive than the reference: better hair shapes, clothing details (lapels, ties, kimono collars), clear silhouettes, harmonious colors.
Layout: 4 columns x 2 rows of equal square cells, dark brown background in each cell with a faint spotlight. Same 8 characters as the reference, in this order:
Row 1: stern 78-year-old veteran judge (short white hair, black suit, black tie, frowning); 66-year-old veteran woman (silver bun, round glasses, gentle smile, vermilion kimono); 34-year-old genius former champion (black side-swept hair, black glasses, grey suit, dark shirt, calm); 52-year-old passionate loud former tsukkomi (black buzz cut, tanned, gritted teeth, angry brows, navy suit).
Row 2: 47-year-old TV comedy writer (neat dark hair, thin glasses, narrow eyes, charcoal suit, tie, expressionless); 70-year-old rakugo master (swept-back white hair, white moustache, narrow smiling eyes, grey-blue kimono); 41-year-old female TV host (long wavy brown hair, sharp look, crimson blazer); the show's MC (slicked-back black hair, big open-mouth smile, black tuxedo, bow tie).
All characters are original. No text, no labels, no names.
```
