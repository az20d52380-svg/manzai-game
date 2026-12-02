# 対戦相手の顔の指示（tools/gen_rival_prompts.py が生成・手で直さない）

1:紺屋・2:夜明けの犬・3:サーカス・4:青写真
```prompt:FACES_RIVAL_01
A single image: a 2 columns by 2 rows grid of four equally sized landscape cells, thin dark gutters. Each cell shows ONE Japanese comedy duo (two adults) side by side from the chest up, standing at a center stand microphone, like a promotional photo for a comedy championship. Semi-realistic painterly illustration with realistic proportions, same art style as a serious graphic novel, but lively: confident or comic expressions, stage lighting, dark warm background. No chibi, no big cute eyes. Clothes must match the descriptions exactly (colors, patterns, ties, bow ties, vests). All are fictional; do not resemble any real person or comedian. No text, no names, no captions.
Descriptions are in Japanese (一人目 = person on the left, 二人目 = person on the right; 女 = woman, otherwise man):
Cell top-left: 左=小柄・黒の短髪・丸眼鏡／黒の作務衣風羽織 ／ 右=中肉・七三／濃紺背広・白シャツ・紺無地ネクタイ
Cell top-right: 左=中肉・金髪・太い眉／黄色スーツ・派手シャツ ／ 右=細身・黒の短髪・黒縁眼鏡／紺背広・無地ネクタイ
Cell bottom-left: 左=大柄・パーマ／赤スーツ・赤ベスト・蝶ネクタイ ／ 右=小柄・黒の短髪／黒ジャケット・白T
Cell bottom-right: 左=細身・七三分け・丸眼鏡／水色背広・白シャツ ／ 右=中肉・マッシュ・黒縁眼鏡／紺背広・チェックのネクタイ
```

5:十三・6:深夜のグラタン・7:テレフォン・8:北緯
```prompt:FACES_RIVAL_02
A single image: a 2 columns by 2 rows grid of four equally sized landscape cells, thin dark gutters. Each cell shows ONE Japanese comedy duo (two adults) side by side from the chest up, standing at a center stand microphone, like a promotional photo for a comedy championship. Semi-realistic painterly illustration with realistic proportions, same art style as a serious graphic novel, but lively: confident or comic expressions, stage lighting, dark warm background. No chibi, no big cute eyes. Clothes must match the descriptions exactly (colors, patterns, ties, bow ties, vests). All are fictional; do not resemble any real person or comedian. No text, no names, no captions.
Descriptions are in Japanese (一人目 = person on the left, 二人目 = person on the right; 女 = woman, otherwise man):
Cell top-left: 左=大柄・角刈り・日焼け／黒のジャージ上下 ／ 右=中肉・黒の短髪／黒ジャージ（色違い・白線）
Cell top-right: 左=ぽっちゃり・マッシュ・ひげ（無精）／茶スーツ・ベスト・蝶ネクタイ ／ 右=細身・黒の短髪／紺背広・靴だけ青
Cell bottom-left: 左=中肉・七三分け・黒縁眼鏡／墨のグレー背広・細い黒ネクタイ ／ 右=同（髪は少し長め）
Cell bottom-right: 左=中年・薄毛・口ひげ／昔ながらの濃色背広・チーフ ／ 右=若い・マッシュ／紺背広・ネクタイなし
```

9:帰り道・10:灯台守・11:三番線・12:東口
```prompt:FACES_RIVAL_03
A single image: a 2 columns by 2 rows grid of four equally sized landscape cells, thin dark gutters. Each cell shows ONE Japanese comedy duo (two adults) side by side from the chest up, standing at a center stand microphone, like a promotional photo for a comedy championship. Semi-realistic painterly illustration with realistic proportions, same art style as a serious graphic novel, but lively: confident or comic expressions, stage lighting, dark warm background. No chibi, no big cute eyes. Clothes must match the descriptions exactly (colors, patterns, ties, bow ties, vests). All are fictional; do not resemble any real person or comedian. No text, no names, no captions.
Descriptions are in Japanese (一人目 = person on the left, 二人目 = person on the right; 女 = woman, otherwise man):
Cell top-left: 左=中肉・マッシュ／黒ジャケット・白T ／ 右=中肉・マ（茶）／ジャケット・白T
Cell top-right: 左=長身・黒の短髪・口ひげ・渋い／濃紺背広・ネクタイ ／ 右=細身・マッシュ・童顔／ベージュのジャケット・Tシャツ
Cell bottom-left: 左=長身・七三分け・眼鏡／ネイビーのブレザー・白シャツ・ネクタイ ／ 右=低身長・坊主／チェックの上着×グレーのスウェット
Cell bottom-right: 左=中肉・坊主・あごひげ／黒パーカー・水色シャツ・ネクタイ ／ 右=細身・長髪・無表情／黒背広・黒シャツ
```

13:ペンギン座・14:トランジスタ・15:まどろみ・16:夕凪
```prompt:FACES_RIVAL_04
A single image: a 2 columns by 2 rows grid of four equally sized landscape cells, thin dark gutters. Each cell shows ONE Japanese comedy duo (two adults) side by side from the chest up, standing at a center stand microphone, like a promotional photo for a comedy championship. Semi-realistic painterly illustration with realistic proportions, same art style as a serious graphic novel, but lively: confident or comic expressions, stage lighting, dark warm background. No chibi, no big cute eyes. Clothes must match the descriptions exactly (colors, patterns, ties, bow ties, vests). All are fictional; do not resemble any real person or comedian. No text, no names, no captions.
Descriptions are in Japanese (一人目 = person on the left, 二人目 = person on the right; 女 = woman, otherwise man):
Cell top-left: 左=小柄・黒の短髪・あごひげ／白シャツ・サスペンダー・チェックのネクタイ（色違い） ／ 右=小柄・マッシュ・つるつる／同（別色）
Cell top-right: 左=細身・黒の短髪／灰背広・黄色ネクタイ ／ 右=中肉・派手な丸サングラス・七三分け／灰背広・緑ネクタイ
Cell bottom-left: 左=男・細身・マッシュ・眼鏡／水色ワイシャツ・薄紫カーディガン ／ 右=女・低身長・ふんわりボブ／ベージュのジャケット・ブラウス
Cell bottom-right: 左=男・中肉・七三分け／濃紺背広 ／ 右=女・長身・ロング・黒縁眼鏡／黒のワンピース風ジャケット
```

17:赤鉛筆・18:合鍵・19:日めくり・20:回送電車
```prompt:FACES_RIVAL_05
A single image: a 2 columns by 2 rows grid of four equally sized landscape cells, thin dark gutters. Each cell shows ONE Japanese comedy duo (two adults) side by side from the chest up, standing at a center stand microphone, like a promotional photo for a comedy championship. Semi-realistic painterly illustration with realistic proportions, same art style as a serious graphic novel, but lively: confident or comic expressions, stage lighting, dark warm background. No chibi, no big cute eyes. Clothes must match the descriptions exactly (colors, patterns, ties, bow ties, vests). All are fictional; do not resemble any real person or comedian. No text, no names, no captions.
Descriptions are in Japanese (一人目 = person on the left, 二人目 = person on the right; 女 = woman, otherwise man):
Cell top-left: 左=女・短ボブ・赤ふち眼鏡／赤いTシャツ・黒パンツ ／ 右=女・ロング・無地／ベージュのジャケット
Cell top-right: 左=細身・七三分け・黒縁眼鏡／紺ブレザー・ネクタイ ／ 右=中肉・金髪・ピアス風・太い眉／黒ジャケット・柄シャツ
Cell bottom-left: 左=低身長・童顔・マッシュ／墨グレー背広・細ネクタイ ／ 右=中肉・老け顔・薄毛／紺背広
Cell bottom-right: 左=中肉・黒の短髪／全身オリーブ色背広 ／ 右=中肉・短（少し長め）／全身えんじ背広（色違い）
```

21:白湯・22:角部屋・23:手旗信号・24:満月書店
```prompt:FACES_RIVAL_06
A single image: a 2 columns by 2 rows grid of four equally sized landscape cells, thin dark gutters. Each cell shows ONE Japanese comedy duo (two adults) side by side from the chest up, standing at a center stand microphone, like a promotional photo for a comedy championship. Semi-realistic painterly illustration with realistic proportions, same art style as a serious graphic novel, but lively: confident or comic expressions, stage lighting, dark warm background. No chibi, no big cute eyes. Clothes must match the descriptions exactly (colors, patterns, ties, bow ties, vests). All are fictional; do not resemble any real person or comedian. No text, no names, no captions.
Descriptions are in Japanese (一人目 = person on the left, 二人目 = person on the right; 女 = woman, otherwise man):
Cell top-left: 左=大柄・坊主・強面・ひげ／白背広・黒シャツ・白ネクタイ ／ 右=細身・マッシュ・優しい顔／黒背広・水色シャツ
Cell top-right: 左=中肉・黒の短髪・ハンチング／茶スーツ・ベスト ／ 右=中肉・七三分け／紺背広
Cell bottom-left: 左=大柄・角刈り・太眉／白シャツ・サスペンダー・赤ネクタイ ／ 右=小柄・黒の短髪／同・青ネクタイ
Cell bottom-right: 左=女・丸眼鏡・おさげ／紺のブレザー・白シャツ・リボン ／ 右=女・ショート・童顔／同（色違いのえんじ）
```

25:栞・26:小春日和・27:遠回り・28:置き手紙
```prompt:FACES_RIVAL_07
A single image: a 2 columns by 2 rows grid of four equally sized landscape cells, thin dark gutters. Each cell shows ONE Japanese comedy duo (two adults) side by side from the chest up, standing at a center stand microphone, like a promotional photo for a comedy championship. Semi-realistic painterly illustration with realistic proportions, same art style as a serious graphic novel, but lively: confident or comic expressions, stage lighting, dark warm background. No chibi, no big cute eyes. Clothes must match the descriptions exactly (colors, patterns, ties, bow ties, vests). All are fictional; do not resemble any real person or comedian. No text, no names, no captions.
Descriptions are in Japanese (一人目 = person on the left, 二人目 = person on the right; 女 = woman, otherwise man):
Cell top-left: 左=細身・七三分け・丸眼鏡／灰背広・黄ネクタイ ／ 右=細身・マッシュ・丸眼鏡（大きめ）／紺背広
Cell top-right: 左=男・ぽっちゃり・マッシュ・ひげ（無精）／茶と紺の色違い（茶） ／ 右=女・小柄・ポニーテール／紺のスーツ風ジャケット
Cell bottom-left: 左=中肉・パ（大きいアフロ）／オレンジの派手ジャケット ／ 右=細身・黒の短髪・直毛／紺のストライプ背広
Cell bottom-right: 左=女・長身・ロング・金のメッシュ／白背広・赤シャツ ／ 右=女・小柄・ボブ／紺背広
```

29:二重丸・30:冬支度・31:屋上庭園・32:古時計
```prompt:FACES_RIVAL_08
A single image: a 2 columns by 2 rows grid of four equally sized landscape cells, thin dark gutters. Each cell shows ONE Japanese comedy duo (two adults) side by side from the chest up, standing at a center stand microphone, like a promotional photo for a comedy championship. Semi-realistic painterly illustration with realistic proportions, same art style as a serious graphic novel, but lively: confident or comic expressions, stage lighting, dark warm background. No chibi, no big cute eyes. Clothes must match the descriptions exactly (colors, patterns, ties, bow ties, vests). All are fictional; do not resemble any real person or comedian. No text, no names, no captions.
Descriptions are in Japanese (一人目 = person on the left, 二人目 = person on the right; 女 = woman, otherwise man):
Cell top-left: 左=男・長身・七三分け・眼鏡／ベスト・蝶ネクタイ ／ 右=女・小柄・ふんわりパーマ／ピンクのカーディガン
Cell top-right: 左=老け顔・年上・白髪まじり・マフラー／茶のツイード背広 ／ 右=若い・金髪・童顔／黒パーカー
Cell bottom-left: 左=男・大柄・坊主・眼鏡／黒ずくめ（黒スーツ・黒シャツ） ／ 右=女・小柄・ボブ／白い上着・水色
Cell bottom-right: 左=中年・七三分け・口ひげ・懐中時計風の鎖／濃紺背広・チーフ ／ 右=細身・黒の短髪／灰背広
```

33:紙飛行機・34:宵の口・35:渡り廊下・36:給水塔
```prompt:FACES_RIVAL_09
A single image: a 2 columns by 2 rows grid of four equally sized landscape cells, thin dark gutters. Each cell shows ONE Japanese comedy duo (two adults) side by side from the chest up, standing at a center stand microphone, like a promotional photo for a comedy championship. Semi-realistic painterly illustration with realistic proportions, same art style as a serious graphic novel, but lively: confident or comic expressions, stage lighting, dark warm background. No chibi, no big cute eyes. Clothes must match the descriptions exactly (colors, patterns, ties, bow ties, vests). All are fictional; do not resemble any real person or comedian. No text, no names, no captions.
Descriptions are in Japanese (一人目 = person on the left, 二人目 = person on the right; 女 = woman, otherwise man):
Cell top-left: 左=女・低身長・ツインテール／桃色ベスト・白ズボン ／ 右=女・中肉・ショート／同（上着なし）
Cell top-right: 左=中肉・長髪・無精ひげ／黒背広・黒シャツ ／ 右=小柄・坊主・童顔／白背広・水色シャツ
Cell bottom-left: 左=長身・金髪・サングラス／水色背広 ／ 右=低身長・マッシュ／オレンジ茶の格子ジャケット
Cell bottom-right: 左=大柄・坊主・小さい眼鏡／黒パーカー・水色シャツ ／ 右=小柄・七三分け／紺背広
```

37:綿雲・38:画鋲・39:天気雨・40:終着駅
```prompt:FACES_RIVAL_10
A single image: a 2 columns by 2 rows grid of four equally sized landscape cells, thin dark gutters. Each cell shows ONE Japanese comedy duo (two adults) side by side from the chest up, standing at a center stand microphone, like a promotional photo for a comedy championship. Semi-realistic painterly illustration with realistic proportions, same art style as a serious graphic novel, but lively: confident or comic expressions, stage lighting, dark warm background. No chibi, no big cute eyes. Clothes must match the descriptions exactly (colors, patterns, ties, bow ties, vests). All are fictional; do not resemble any real person or comedian. No text, no names, no captions.
Descriptions are in Japanese (一人目 = person on the left, 二人目 = person on the right; 女 = woman, otherwise man):
Cell top-left: 左=男・ぽっちゃり・マッシュ・もこもこ／白のカーディガン・シャツ ／ 右=女・細身・ロング／薄紫のカーディガン
Cell top-right: 左=細身・七三分け・強面・目つき鋭い／黒背広・黒ネクタイ ／ 右=大柄・黒の短髪・優しい顔／黒と青のジャケット・Tシャツ
Cell bottom-left: 左=男・中肉・マッシュ・童顔／ジャケット・Tシャツ（ネクタイなし） ／ 右=女・中肉・おかっぱ／黄色のスーツ
Cell bottom-right: 左=老け顔・年上・薄毛・眼鏡／柄シャツ＋縞ネクタイ ／ 右=若い・マッシュ／ベージュのジャケット
```

41:星見台・42:曇天予報・43:迷い猫・44:番台
```prompt:FACES_RIVAL_11
A single image: a 2 columns by 2 rows grid of four equally sized landscape cells, thin dark gutters. Each cell shows ONE Japanese comedy duo (two adults) side by side from the chest up, standing at a center stand microphone, like a promotional photo for a comedy championship. Semi-realistic painterly illustration with realistic proportions, same art style as a serious graphic novel, but lively: confident or comic expressions, stage lighting, dark warm background. No chibi, no big cute eyes. Clothes must match the descriptions exactly (colors, patterns, ties, bow ties, vests). All are fictional; do not resemble any real person or comedian. No text, no names, no captions.
Descriptions are in Japanese (一人目 = person on the left, 二人目 = person on the right; 女 = woman, otherwise man):
Cell top-left: 左=女・小柄・パーマ・丸眼鏡／ピンクのスーツ・蝶ネクタイ ／ 右=女・長身・黒の短髪／地味な茶の背広
Cell top-right: 左=中肉・黒の短髪・特徴なし／灰背広 ／ 右=細身・七三分け・ド派手な柄眼鏡／青に金の縞のスーツ・蝶ネクタイ
Cell bottom-left: 左=男・小柄・マッシュ・猫背／ジャケット・Tシャツ ／ 右=女・長身・短髪・ピアス／チェックの上下スーツ
Cell bottom-right: 左=中年・坊主・恰幅よい／和風の羽織＋袴風 ／ 右=細身・黒の短髪／紺背広
```

45:薄荷・46:定食屋・47:乾電池・48:空き瓶
```prompt:FACES_RIVAL_12
A single image: a 2 columns by 2 rows grid of four equally sized landscape cells, thin dark gutters. Each cell shows ONE Japanese comedy duo (two adults) side by side from the chest up, standing at a center stand microphone, like a promotional photo for a comedy championship. Semi-realistic painterly illustration with realistic proportions, same art style as a serious graphic novel, but lively: confident or comic expressions, stage lighting, dark warm background. No chibi, no big cute eyes. Clothes must match the descriptions exactly (colors, patterns, ties, bow ties, vests). All are fictional; do not resemble any real person or comedian. No text, no names, no captions.
Descriptions are in Japanese (一人目 = person on the left, 二人目 = person on the right; 女 = woman, otherwise man):
Cell top-left: 左=男・細身・金髪・ミントグリーンのシャツ／ミント系色違いの背広 ／ 右=女・中肉・ボブ／白シャツ・水色ベスト
Cell top-right: 左=ぽっちゃり・角刈り・前掛けを思わせる濃紺の布の腰巻き・下町風／白シャツ・サスペンダー・腕まくり ／ 右=細身・黒の短髪・丸眼鏡／同・色違いのネクタイ
Cell bottom-left: 左=中肉・黄色い短髪・黒縁眼鏡／黄色と黒のジャケット・Tシャツ ／ 右=同（逆の配色）
Cell bottom-right: 左=細身・金髪・ピアス風／白背広・黒シャツ・白ネクタイ ／ 右=小柄・七三分け・黒縁眼鏡／黒背広・水色シャツ
```

49:通り雨・50:裏木戸
```prompt:FACES_RIVAL_13
A single image: a 2 columns by 2 rows grid of four equally sized landscape cells, thin dark gutters. Each cell shows ONE Japanese comedy duo (two adults) side by side from the chest up, standing at a center stand microphone, like a promotional photo for a comedy championship. Semi-realistic painterly illustration with realistic proportions, same art style as a serious graphic novel, but lively: confident or comic expressions, stage lighting, dark warm background. No chibi, no big cute eyes. Clothes must match the descriptions exactly (colors, patterns, ties, bow ties, vests). All are fictional; do not resemble any real person or comedian. No text, no names, no captions.
Descriptions are in Japanese (一人目 = person on the left, 二人目 = person on the right; 女 = woman, otherwise man):
Cell top-left: 左=男・長身・黒の短髪・丸眼鏡／紺のスーツ ／ 右=女・小柄・ロング・傘柄のスカーフ／ワンピース風ジャケット
Cell top-right: 左=中肉・坊主・マフラー／黒ずくめ・ネクタイなし ／ 右=中肉・パーマ・ニット帽／臙脂のブレザー
```
