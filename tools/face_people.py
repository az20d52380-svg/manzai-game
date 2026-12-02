"""人物のデータ（face_kit.py が描く）。12/02。対戦相手は rival_look_research_1202_v0.md §3 の50組から。
服は costume_m1_research の型＝ガチャの衣装と同じ言葉で書く（後で衣装の記録として流用する）。"""
# 色
KON = "#2c447f"; KURO = "#2a2a30"; SUMI = "#4a4a52"; HAI = "#8e929c"; CHA = "#8a5a3a"; ENJI = "#7d221e"
SHIRO = "#f2f0ea"; AKA = "#c8302a"; KI = "#e0b63a"; MIZU = "#8ec5e8"; MOMO = "#f08ab0"; BEIGE = "#cdb894"
ORANGE = "#e07a2a"; MURA = "#c8b4e0"; MIDORI = "#5a8a4a"; AO = "#2e55b0"; OLIVE = "#7a7a3a"; MINT = "#8ed8b8"
NAVY_DK = "#1b2b55"; YSHIRT = "#f6f4ee"; KHAKI = "#a08a5a"

def suit(c, tie=None, tiec=NAVY_DK, shirt=YSHIRT, **k): return dict(top="jacket", cloth=c, tie=tie, tiec=tiec, shirt=shirt, **k)
def tee(c, **k): return dict(top="tshirt", cloth=c, **k)
def jk_tee(c, inner=SHIRO, **k): return dict(top="jacket", cloth=c, shirt=inner, **k)

M = lambda **k: k          # 男
F = lambda **k: dict(eyes=k.pop("eyes", "f"), **k)   # 女（目は縦長＋光）

JUDGES = [
    ("天堂寺 銀郎（大御所）", M(hair="short", hc="#ecebf0", bc="#cfccd6", brow=5, eyes="narrow", mouth="he", wrinkle=True, **suit(KURO, "tie", "#1c1c22"))),
    ("花園 千代（上方の重鎮）", F(hair="bun", hc="#cfcbd6", bc="#a8a2b0", brow=-2, mouth="smile", glasses="round", gc="#7a6a5a", wrinkle=True, top="kimono", cloth="#b23a2a", shirt=SHIRO)),
    ("卯月 走太（最年少王者）", M(hair="side", hc="#2a2630", brow=0, mouth="flat", glasses="rect", top="jacket", cloth=HAI, shirt="#2a2a30")),
    ("白波 剛（熱血ツッコミ）", M(hair="buzz", hc="#2a2630", brow=7, thickbrow=True, mouth="grit", skin="tan", **suit(KON))),
    ("目白 慧（放送作家）", M(hair="side", hc="#3a3440", brow=1, eyes="narrow", mouth="flat", glasses="small", gc="#9096a0", **suit(SUMI, "tie", "#1e1916"))),
    ("神楽坂 とんぼ（落語家）", M(hair="allback", hc="#e6e4ea", bc="#c8c4ce", brow=-3, eyes="smile", mouth="smirk", mous="#e6e4ea", wrinkle=True, top="kimono", cloth="#6a7a8a", shirt="#d8d4cc")),
    ("音羽 ルリ（司会業の女王）", F(hair="wavy", hc="#6a4030", brow=2, mouth="flat", top="jacket", cloth="#9e2a2a", shirt="#1e1916")),
    ("鳴海 ジョー（司会）", M(hair="allback", hc="#1e1a26", brow=-1, mouth="open", **suit("#1e1916", "bow", "#1e1916"))),
]

RIVALS = [
    ("紺屋", M(build="small", hair="short", glasses="round", mouth="smile", top="kimono", cloth="#2a2a30", shirt="#5a5a60"),
             M(hair="side", brow=2, mouth="flat", **suit(NAVY_DK, "tie", NAVY_DK))),
    ("夜明けの犬", M(hair="kinpatsu", hc="#f3d75a", thickbrow=True, brow=5, mouth="open", top="jacket", cloth=KI, shirt="#c0302a", pattern=None),
                  M(build="thin", hair="short", glasses="rect", mouth="he", **suit(KON, "tie", NAVY_DK))),
    ("サーカス", M(build="big", hair="perm", hc="#3a2a22", mouth="open", **suit(AKA, "bow", "#1e1916", vest=AKA)),
                M(build="small", hair="short", mouth="flat", **jk_tee(KURO))),
    ("青写真", M(build="thin", hair="side", glasses="round", mouth="smile", **suit(MIZU)),
              M(hair="mash", hc="#3a2a22", glasses="rect", mouth="flat", **suit(KON, "tie", "#8a3a2a", tiepat="check"))),
    ("十三", M(build="big", hair="kaku", skin="tan", brow=6, mouth="grit", top="jersey", cloth="#1e1e24", line="#ffffff"),
            M(hair="short", mouth="smirk", top="jersey", cloth="#24304a", line="#e0b63a")),
    ("深夜のグラタン", M(build="chubby", hair="mash", hc="#4a3020", beard="stubble", mouth="smile", **suit(CHA, "bow", "#6a4a2a", vest="#a07a4a")),
                      M(build="thin", hair="short", mouth="flat", **suit(KON, "tie", AO))),
    ("テレフォン", M(hair="side", glasses="rect", mouth="flat", **suit(SUMI, "tie", "#111111")),
                  M(hair="mash", glasses="rect", mouth="he", **suit(SUMI, "tie", "#111111"))),
    ("北緯", M(hair="thin", hc="#3a3036", mous="#3a3036", wrinkle=True, brow=2, mouth="flat", **suit("#2a2630", "tie", ENJI, chief=True)),
            M(hair="mash", mouth="smile", **suit(KON))),
    ("帰り道", M(hair="mash", mouth="smile", **jk_tee(KURO)),
              M(hair="mash", hc="#7a4a2a", mouth="open", **jk_tee("#5a5a62"))),
    ("灯台守", M(hair="short", mous="#2a2630", brow=3, eyes="narrow", mouth="flat", **suit(NAVY_DK, "tie", ENJI)),
              M(build="thin", hair="mash", eyes="big", mouth="o", **jk_tee(BEIGE))),
    ("三番線", M(hair="side", glasses="rect", mouth="flat", **suit(NAVY_DK, "tie", ENJI)),
              M(build="small", hair="buzz", mouth="open", top="sweat", cloth="#9a9aa2")),
    ("東口", M(hair="buzz", beard="chin", brow=4, mouth="flat", top="hoodie", cloth="#1e1e24"),
            M(build="thin", hair="long", hc="#1e1a26", eyes="narrow", mouth="flat", **suit(KURO, shirt="#1e1e24"))),
    ("ペンギン座", M(build="small", hair="short", beard="chin", mouth="smile", top="shirt", shirt=YSHIRT, susp="#3a3a40", tie="tie", tiec="#c0302a", tiepat="check"),
                  M(build="small", hair="bald", mouth="open", top="shirt", shirt=YSHIRT, susp="#3a3a40", tie="tie", tiec=AO, tiepat="check")),
    ("トランジスタ", M(build="thin", hair="short", mouth="flat", **suit(HAI, "tie", KI)),
                    M(hair="side", glasses="sun", gc="#e07a2a", mouth="smirk", **suit(HAI, "tie", MIDORI))),
    ("まどろみ", M(build="thin", hair="mash", glasses="rect", eyes="sleepy", mouth="flat", top="cardigan", cloth=MURA, shirt=MIZU),
                F(build="small", hair="bob", hc="#6a4a3a", mouth="smile", top="jacket", cloth=BEIGE, shirt=SHIRO)),
    ("夕凪", M(hair="side", mouth="flat", **suit(NAVY_DK, "tie", NAVY_DK)),
            F(hair="long", hc="#1e1a26", glasses="rect", mouth="smirk", top="jacket", cloth="#1e1e24", shirt="#1e1e24")),
    ("赤鉛筆", F(hair="bob", hc="#2a2026", glasses="rect", gc="#c0302a", mouth="open", **tee(AKA)),
              F(hair="long", hc="#3a2a22", mouth="flat", top="jacket", cloth=BEIGE, shirt=SHIRO)),
    ("合鍵", M(build="thin", hair="side", glasses="rect", mouth="flat", **suit(NAVY_DK, "tie", ENJI)),
            M(hair="kinpatsu", hc="#f3d75a", earring=True, thickbrow=True, brow=5, mouth="smirk", top="jacket", cloth=KURO, shirt="#e07a2a", pattern=None)),
    ("日めくり", M(build="small", hair="mash", eyes="big", mouth="o", **suit(SUMI, "tie", "#111111")),
                M(hair="thin", hc="#3a3036", wrinkle=True, mouth="he", **suit(KON))),
    ("回送電車", M(hair="short", mouth="smile", **suit(OLIVE, "tie", "#3a3a20")),
                M(hair="short", hc="#3a2a22", mouth="flat", **suit(ENJI, "tie", "#3a1010"))),
    ("白湯", M(build="big", hair="buzz", beard="full", brow=6, eyes="sharp", mouth="flat", **suit(SHIRO, "tie", SHIRO, shirt="#1e1e24")),
            M(build="thin", hair="mash", eyes="smile", mouth="smile", **suit(KURO, shirt=MIZU))),
    ("角部屋", M(hair="short", hat="hunting", hatc="#7a6a52", mouth="smirk", **suit(CHA, "tie", "#4a3020", vest="#6a4a2a")),
              M(hair="side", mouth="flat", **suit(KON, "tie", NAVY_DK))),
    ("手旗信号", M(build="big", hair="kaku", thickbrow=True, brow=5, mouth="open", top="shirt", shirt=YSHIRT, susp="#2a2a30", tie="tie", tiec=AKA),
                M(build="small", hair="short", mouth="smile", top="shirt", shirt=YSHIRT, susp="#2a2a30", tie="tie", tiec=AO)),
    ("満月書店", F(hair="braid", hc="#2a2026", glasses="round", mouth="smile", top="blazer", cloth=NAVY_DK, shirt=SHIRO, tie="ribbon", tiec=AKA),
                F(hair="boyish", hc="#3a2a22", eyes="big", mouth="open", top="blazer", cloth=ENJI, shirt=SHIRO, tie="ribbon", tiec=NAVY_DK)),
    ("栞", M(build="thin", hair="side", glasses="round", mouth="flat", **suit(HAI, "tie", KI)),
          M(build="thin", hair="mash", glasses="round", mouth="smile", **suit(KON))),
    ("小春日和", M(build="chubby", hair="mash", beard="stubble", mouth="smile", **suit(CHA, "tie", ENJI)),
                F(build="small", hair="pony", hc="#4a3020", mouth="open", top="jacket", cloth=KON, shirt=SHIRO)),
    ("遠回り", M(hair="afro", hc="#2a1e1a", mouth="open", top="jacket", cloth=ORANGE, shirt="#2a2a30", pattern="dots", patc="#f3d75a"),
              M(build="thin", hair="side", mouth="flat", **suit(KON, "tie", NAVY_DK, pattern="stripe", patc="#5a6a9a"))),
    ("置き手紙", F(hair="longmesh", hc="#1e1a26", eyes="sharp", mouth="smirk", **suit(SHIRO, shirt=AKA)),
                F(build="small", hair="bob", hc="#3a2a22", mouth="smile", **suit(KON, shirt=SHIRO))),
    ("二重丸", M(hair="side", glasses="rect", mouth="flat", top="shirt", shirt=YSHIRT, vest=KURO, tie="bow", tiec=AKA),
              F(build="small", hair="perm", hc="#7a4a2a", mouth="smile", top="cardigan", cloth=MOMO, shirt=SHIRO)),
    ("冬支度", M(hair="short", hc="#8a8690", wrinkle=True, scarf="#a03a2a", mouth="he", **suit("#7a6248", pattern="check", patc="#5a4632")),
              M(hair="kinpatsu", hc="#f3d75a", eyes="big", mouth="open", top="hoodie", cloth="#1e1e24")),
    ("屋上庭園", M(build="big", hair="buzz", glasses="small", mouth="flat", **suit(KURO, shirt="#1e1e24")),
                F(build="small", hair="bob", hc="#3a2a22", mouth="smile", top="jacket", cloth=SHIRO, shirt=MIZU)),
    ("古時計", M(hair="side", mous="#2a2630", wrinkle=True, mouth="flat", chain=True, **suit(NAVY_DK, "tie", ENJI, chief=True)),
              M(build="thin", hair="short", mouth="smile", **suit(HAI))),
    ("紙飛行機", F(build="small", hair="twin", hc="#3a2a22", mouth="open", top="shirt", shirt="#f7d0dc", vest=MOMO),
                F(hair="boyish", hc="#2a2026", mouth="smile", top="shirt", shirt="#f7d0dc", vest=MOMO)),
    ("宵の口", M(hair="long", hc="#1e1a26", beard="stubble", eyes="narrow", mouth="flat", **suit(KURO, shirt="#1e1e24")),
              M(build="small", hair="buzz", eyes="big", mouth="open", **suit(SHIRO, shirt=MIZU))),
    ("渡り廊下", M(hair="kinpatsu", hc="#f3d75a", glasses="sun", gc="#1e1e24", mouth="smirk", **suit(MIZU)),
                M(build="small", hair="mash", mouth="o", **suit("#c47a3c", "tie", ENJI, pattern="check", patc="#6a3a18"))),
    ("給水塔", M(build="big", hair="buzz", glasses="small", mouth="flat", top="hoodie", cloth="#1e1e24"),
              M(build="small", hair="side", mouth="smile", **suit(KON, "tie", NAVY_DK))),
    ("綿雲", M(build="chubby", hair="perm", hc="#5a4030", eyes="smile", mouth="smile", top="cardigan", cloth=SHIRO, shirt=YSHIRT),
            F(build="thin", hair="long", hc="#3a2a22", mouth="flat", top="cardigan", cloth=MURA, shirt=SHIRO)),
    ("画鋲", M(build="thin", hair="side", eyes="sharp", brow=6, mouth="flat", **suit(KURO, "tie", "#111111")),
            M(build="big", hair="short", eyes="smile", mouth="smile", **jk_tee(AO))),
    ("天気雨", M(hair="mash", eyes="big", mouth="smile", **jk_tee(SUMI)),
              F(hair="okappa", hc="#1e1a26", mouth="flat", **suit(KI, shirt=SHIRO))),
    ("終着駅", M(hair="thin", hc="#5a5258", glasses="rect", wrinkle=True, mouth="smirk", top="shirt", shirt="#e8dcc0", pattern="dots", patc="#8a5a3a", tie="tie", tiec=NAVY_DK, tiepat="stripe"),
              M(hair="mash", mouth="flat", **jk_tee(BEIGE))),
    ("星見台", F(build="small", hair="perm", hc="#4a3020", glasses="round", mouth="open", **suit(MOMO, "bow", "#1e1e24")),
              F(hair="boyish", hc="#2a2026", mouth="flat", **suit(CHA, "tie", "#4a3020"))),
    ("曇天予報", M(hair="short", mouth="flat", **suit(HAI)),
                M(build="thin", hair="side", glasses="funky", gc="#e0b63a", mouth="smirk", **suit(AO, "bow", AKA, pattern="stripe", patc="#c1a550"))),
    ("迷い猫", M(build="small", hair="mash", eyes="sleepy", mouth="flat", **jk_tee("#5a5a62")),
              F(hair="boyish", hc="#1e1a26", earring=True, eyes="sharp", mouth="smirk", **suit("#c47a3c", pattern="check", patc="#6a3a18"))),
    ("番台", M(build="chubby", hair="buzz", wrinkle=True, mouth="smile", top="kimono", cloth="#3a3a44", shirt="#d8d4cc", hakama="#5a4a3a"),
            M(build="thin", hair="short", mouth="flat", **suit(KON))),
    ("薄荷", M(build="thin", hair="kinpatsu", hc="#f3d75a", mouth="smirk", **suit("#5ab89a", shirt=MINT)),
            F(hair="bob", hc="#3a2a22", mouth="smile", top="shirt", shirt=SHIRO, vest=MIZU)),
    ("定食屋", M(build="chubby", hair="kaku", mouth="open", top="shirt", shirt=YSHIRT, susp="#2a2a30", apron=NAVY_DK),
              M(build="thin", hair="short", glasses="round", mouth="smile", top="shirt", shirt=YSHIRT, susp="#2a2a30", tie="tie", tiec=MIDORI)),
    ("乾電池", M(hair="short", hc="#e0b63a", glasses="rect", mouth="open", **jk_tee(KI, inner="#1e1e24")),
              M(hair="short", hc="#1e1a26", glasses="rect", mouth="smile", **jk_tee("#1e1e24", inner=KI))),
    ("空き瓶", M(build="thin", hair="kinpatsu", hc="#f3d75a", earring=True, mouth="smirk", **suit(SHIRO, "tie", SHIRO, shirt="#1e1e24")),
              M(build="small", hair="side", glasses="rect", mouth="flat", **suit(KURO, shirt=MIZU))),
    ("通り雨", M(hair="short", glasses="round", mouth="smile", **suit(KON, "tie", NAVY_DK)),
              F(build="small", hair="long", hc="#3a2a22", scarf="#5a8ac8", mouth="smile", top="jacket", cloth="#3a3a44", shirt="#3a3a44")),
    ("裏木戸", M(hair="buzz", scarf="#5a5a62", mouth="flat", **suit(KURO, shirt="#1e1e24")),
              M(hair="perm", hc="#3a2a22", hat="knit", hatc="#5a8a4a", mouth="open", top="blazer", cloth=ENJI, shirt=SHIRO)),
]

# 出来事に出てくる人（会話の話者名＝ChoiceEventData 等の Advice(name:)）。役は docs の記述から。
EVENTS = [
    ("先輩（芸人）", M(hair="allback", hc="#3a2a22", brow=2, mouth="smirk", **jk_tee(KURO, inner="#5a5a62"))),
    ("野々村（先輩）", M(build="big", hair="short", beard="stubble", mouth="open", **jk_tee(CHA))),
    ("堀口（先輩）", M(hair="thin", hc="#3a3036", wrinkle=True, mouth="smile", top="sweat", cloth="#5a5a62")),
    ("真鍋（同期）", M(hair="mash", hc="#5a3a2a", mouth="smile", top="hoodie", cloth="#3a5a8a")),
    ("三好（同期）", M(build="thin", hair="side", glasses="rect", mouth="flat", **jk_tee(SUMI))),
    ("石黒（テレビに出た同期）", M(hair="kinpatsu", hc="#e8c860", mouth="smile", **suit(SHIRO, shirt="#1e1e24"))),
    ("瀬川（他事務所の同世代）", F(hair="pony", hc="#2a2026", eyes="sharp", mouth="smirk", **jk_tee(ENJI))),
    ("浅見（後輩）", M(build="small", hair="mash", eyes="big", mouth="open", **tee("#e0b63a"))),
    ("森下（新人の後輩）", F(build="small", hair="bob", hc="#4a3020", mouth="o", **tee(MIZU))),
    ("中条（事務所）", F(hair="bun", hc="#2a2026", glasses="rect", mouth="flat", top="cardigan", cloth=BEIGE, shirt=SHIRO)),
    ("堤（新しいマネージャー）", M(build="thin", hair="side", glasses="small", mouth="smile", **suit(KON, "tie", AO))),
    ("マネージャー", M(hair="short", mouth="flat", **suit(SUMI, "tie", "#1e1916"))),
    ("大塚（劇場支配人）", M(build="chubby", hair="thin", hc="#5a5258", mous="#5a5258", wrinkle=True, mouth="smile", **suit(CHA, "tie", ENJI, vest="#6a4a2a"))),
    ("宮内（劇場の受付）", F(hair="long", hc="#3a2a22", mouth="smile", top="jacket", cloth=ENJI, shirt=SHIRO, tie="ribbon", tiec=SHIRO)),
    ("柏木（劇場の片付け）", M(hair="buzz", hc="#8a8690", wrinkle=True, mouth="flat", **tee("#4a5a4a"), apron=NAVY_DK)),
    ("日高（テレビのディレクター）", M(hair="short", hat="knit", hatc="#2a2a30", beard="chin", mouth="flat", top="hoodie", cloth="#1e1e24")),
    ("岡部（制作）", F(hair="boyish", hc="#2a2026", glasses="rect", mouth="flat", **tee("#2a2a30"))),
    ("宇野（地方局のスタッフ）", M(build="chubby", hair="short", mouth="smile", top="jersey", cloth="#3a6a5a", line="#f3d75a")),
    ("戸田（ラジオの作家）", M(build="thin", hair="perm", hc="#3a2a22", glasses="round", mouth="smirk", top="cardigan", cloth="#6a5a4a", shirt=SHIRO)),
    ("真壁（記者）", F(hair="bob", hc="#1e1a26", glasses="rect", mouth="flat", top="jacket", cloth="#4a4a52", shirt=SHIRO)),
    ("矢島（店長）", M(hair="short", mouth="he", top="shirt", shirt=YSHIRT, apron="#3a3a44")),
    ("店主", M(build="chubby", hair="kaku", hc="#5a5258", wrinkle=True, mouth="smile", **tee(SHIRO), apron="#2c447f")),
    ("店長", F(hair="pony", hc="#4a3020", mouth="smile", top="shirt", shirt="#f6f4ee", apron=ENJI)),
    ("小野寺（高校の同級生）", M(hair="short", mouth="smile", top="shirt", shirt="#8ec5e8", tie="tie", tiec=NAVY_DK)),
    ("坂口（老人ホームの職員）", F(hair="pony", hc="#2a2026", mouth="smile", top="jacket", cloth="#8ed8b8", shirt=SHIRO)),
    ("佐伯（常連のおばあさん）", F(build="small", hair="perm", hc="#cfcbd6", wrinkle=True, eyes="smile", mouth="smile", top="cardigan", cloth="#a07a5a", shirt=SHIRO)),
    ("母", F(hair="bob", hc="#3a2a22", wrinkle=True, eyes="smile", mouth="smile", top="cardigan", cloth="#c8a0a0", shirt=SHIRO)),
    ("父", M(hair="thin", hc="#5a5258", glasses="rect", wrinkle=True, mouth="he", top="sweat", cloth="#6a6a72")),
    ("相手の父", M(hair="side", hc="#8a8690", wrinkle=True, brow=4, mouth="flat", **suit(SUMI, "tie", ENJI))),
    ("千尋（交際相手）", M(hair="mash", hc="#6a4a3a", eyes="smile", mouth="smile", top="cardigan", cloth="#c8b48a", shirt=SHIRO)),
    ("学生", M(build="small", hair="short", mouth="open", top="blazer", cloth="#1e1e24", shirt=SHIRO)),
    ("駅員", M(hair="short", hat="knit", hatc=NAVY_DK, mouth="flat", **suit(NAVY_DK, "tie", NAVY_DK))),
]

# ---- はっきり描き分ける（12/02 オーナー「服装と目の大きさ・髪型をもう少しはっきり」＋準決勝の写真）----
# 写真から借りた見た目の型（実名なし）：革ジャン＋黄色T／アロハ／緑のブレザーにエンブレム／ピンクの格子の上着／
# 胸にひまわり／サーモンピンクの上着／長髪の男に黄色ネクタイ／スキンヘッド／天然パーマ／青い背広に縞ネクタイ／黒髪ぱっつんの女性
# 写真（準決勝の宣材2枚・12/02 オーナー提供）の「組み合わせ」で描き直す。名前は出さない・顔は似せない（服・髪・体型の型だけ）。
# ガチャに流用した12組（夜明けの犬・サーカス・回送電車・角部屋・手旗信号・遠回り・二重丸・冬支度・古時計・薄荷・乾電池・空き瓶）は服を変えない。
GACHA_KEEP = {"夜明けの犬", "サーカス", "回送電車", "角部屋", "手旗信号", "遠回り", "二重丸", "冬支度", "古時計", "薄荷", "乾電池", "空き瓶"}
STRIPE_TIE = dict(tiepat="stripe", tiepc=YSHIRT)
PHOTO = [
    (M(hair="mash", hc="#e8c860", **suit(ENJI, "tie", NAVY_DK)), M(hair="longm", hc="#2a2026", beard="full", top="cardigan", cloth=SHIRO, pattern="aloha", patc="#7a9ac8", shirt=SHIRO)),
    (M(build="chubby", hair="short", glasses="round", mouth="open", **suit("#8a2a2a", "tie", NAVY_DK)), M(hair="side", glasses="rect", mouth="smile", **suit("#8a2a2a", "tie", "#c8a040"))),
    (F(hair="long", hc="#7a5a3a", mouth="open", top="sweat", cloth=SHIRO), M(hair="short", mouth="flat", **suit(KURO, "tie", AKA))),
    (M(hair="short", mouth="flat", **suit(KURO, "tie", "#8a8a3a")), M(hair="side", beard="stubble", mouth="smirk", **suit("#a09a8a", "tie", NAVY_DK))),
    (M(hair="buzz", hc="#e8d8a0", mouth="open", top="jacket", cloth=ORANGE, shirt=SHIRO, pattern="dots", patc="#2a6a8a"), M(build="big", hair="short", mouth="smile", **suit(NAVY_DK, "tie", AKA, pattern="stripe", patc="#5a6a9a"))),
    (M(build="thin", hair="side", mouth="smile", **suit(MIZU, "tie", NAVY_DK)), M(build="chubby", hair="short", mouth="open", **suit("#c47a3c", "tie", ENJI, pattern="check", patc="#6a3a18"))),
    (M(hair="mash", mouth="flat", **suit(KURO, "tie", "#3a3a40")), M(hair="short", glasses="rect", mouth="smile", **suit(KON, "tie", AKA))),
    (M(hair="mash", eyes="tsuri", mouth="open", top="jacket", cloth=KURO, shirt="#1e1e24"), M(hair="allback", mouth="smirk", **suit(KURO, shirt="#1e1e24"))),
    (M(hair="longm", hc="#2a2026", mouth="open", **jk_tee(AO)), M(hair="short", mouth="flat", **suit(CHA, "tie", "#4a3020"))),
    (M(build="chubby", hair="short", glasses="round", mouth="smile", **suit(HAI, "tie", KI)), M(hair="short", mouth="open", **suit(HAI, "tie", MIDORI))),
    (M(hair="buzz", mouth="open", **tee(AKA)), F(hair="okappa", hc="#1e1a26", mouth="flat", top="jacket", cloth=BEIGE, shirt=SHIRO)),
    (M(build="chubby", hair="bald", mouth="smile", top="shirt", shirt="#f7c8d8", vest=MOMO), M(build="chubby", hair="short", glasses="rect", mouth="open", top="shirt", shirt="#f7c8d8", vest=MOMO)),
    (M(hair="short", mouth="open", **suit("#d8d4cc", "tie", NAVY_DK, **STRIPE_TIE)), M(hair="side", mouth="flat", **suit(KON, "tie", NAVY_DK))),
    (M(hair="side", mouth="flat", **suit(HAI, "tie", "#3a3a40")), M(hair="short", glasses="rect", mouth="smile", **suit(KON, "tie", ENJI))),
    (M(hair="short", glasses="rect", mouth="flat", **suit(SUMI, "tie", NAVY_DK)), M(hair="mash", mouth="smile", **suit(BEIGE, "tie", NAVY_DK, **STRIPE_TIE))),
    (M(hair="side", mouth="flat", **suit(CHA, "tie", AKA)), M(build="big", hair="short", mouth="open", **suit(MOMO, "bow", "#1e1e24"))),
    (M(hair="side", mouth="smile", **suit(KON, "tie", NAVY_DK)), M(hair="allback", mouth="smirk", **suit(SHIRO, shirt=AKA))),
    (F(hair="long", hc="#1e1a26", mouth="flat", top="cardigan", cloth=MURA, shirt=SHIRO), M(build="chubby", hair="short", mouth="smile", **suit(HAI, "tie", NAVY_DK))),
    (M(hair="longm", hc="#1e1a26", mouth="flat", top="hoodie", cloth="#1e1e24"), M(hair="short", mouth="smile", top="shirt", shirt=MIZU, tie="tie", tiec=NAVY_DK)),
    (F(hair="long", hc="#5a3a2a", mouth="smile", top="sweat", cloth=MOMO), M(hair="side", mouth="flat", **suit(KON, "tie", NAVY_DK))),
    (M(hair="mash", glasses="rect", mouth="open", **suit("#2a5a6a", "tie", AKA)), M(hair="short", glasses="rect", mouth="smile", **suit("#2a5a6a", "tie", AKA))),
    (M(build="big", hair="bald", mouth="open", top="shirt", shirt=SHIRO), M(hair="side", glasses="rect", mouth="flat", **suit(KON, "tie", MIDORI))),
    (M(hair="longm", hc="#1e1a26", mouth="flat", **suit(KURO, shirt="#1e1e24")), M(hair="allback", hc="#2a2026", mouth="smirk", **suit(KURO, "tie", "#1e1e24"))),
    (M(build="thin", hair="short", hc="#e8d8a0", glasses="rect", mouth="smile", **suit(AO, "tie", NAVY_DK, **STRIPE_TIE)), M(hair="mash", mouth="flat", **suit(HAI, "tie", AKA))),
    (M(hair="buzz", mouth="smirk", **jk_tee(KURO, inner=SHIRO)), F(hair="patsun", hc="#1e1a26", mouth="flat", top="jacket", cloth=KURO, shirt=KURO)),
    (M(hair="short", mouth="smile", **suit(KON)), M(hair="short", mouth="open", **suit(NAVY_DK))),
    (M(hair="short", glasses="rect", mouth="open", **jk_tee(BEIGE)), M(hair="side", mouth="flat", **suit(KON))),
    (M(hair="short", mouth="flat", **suit("#4a6a8a", "tie", NAVY_DK)), M(hair="mash", mouth="smile", **suit("#4a6a8a", "tie", NAVY_DK))),
    (M(hair="mash", mouth="open", top="jacket", cloth="#1e1e24", shirt="#f3d75a", leather=True), M(hair="short", mouth="flat", **suit(KURO, "tie", "#3a3a40"))),
    (M(hair="side", mouth="smile", **jk_tee(HAI)), M(build="small", hair="short", mouth="open", **suit(SHIRO, "bow", "#1e1e24"))),
    (M(hair="short", mouth="open", top="shirt", shirt=AO), M(build="chubby", hair="side", glasses="rect", mouth="o", top="shirt", shirt=SHIRO)),
    (M(build="chubby", hair="short", mouth="open", **suit(SHIRO, "tie", KI)), M(hair="side", mouth="flat", **suit(KURO, "tie", KI))),
    (M(hair="longm", hc="#1e1a26", mouth="flat", **suit(KURO, "tie", AO)), M(build="chubby", hair="short", glasses="rect", mouth="smile", top="shirt", shirt=MOMO)),
    (M(hair="longm", hc="#1e1a26", mouth="flat", top="jacket", cloth=SHIRO, shirt=SHIRO, tie="tie", tiec=KI), M(build="big", hair="bald", mouth="smile", **tee(SHIRO, print="#2a2a30"))),
    (M(hair="short", mouth="open", **jk_tee(HAI, inner="#2a2a30")), M(build="chubby", hair="short", mouth="smile", top="shirt", shirt="#2a3a2a", pattern="aloha", patc="#e8c860")),
    (M(build="chubby", hair="short", mouth="smile", **suit("#e8a0b8", "bow", AKA, pattern="check", patc="#b04a70")), M(hair="side", mouth="open", **suit(AO, "tie", NAVY_DK))),
    (M(build="big", hair="bald", mouth="open", **suit(KURO, "tie", "#3a3a40")), M(hair="short", mouth="smirk", **jk_tee(AO))),
    (M(hair="short", mouth="flat", top="shirt", shirt="#5a3a2a"), M(hair="afro", hc="#6a4a3a", mouth="o", **jk_tee(BEIGE, inner="#5a3a2a"))),
]

# 顔立ちを写真に寄せる（12/02 オーナー「顔も似せていい・リーガルチェック済み」）。PHOTO の番号＝写真の組の順。
FACE = {
    0: ({"face": "round", "eyes": "white", "es": 1.1}, {"face": "long", "eyes": "narrow", "brow": -2}),
    1: ({"face": "round", "eyes": "dot", "es": 1.2}, {"face": "egg", "eyes": "tare"}),
    2: ({"face": "small", "eyes": "f", "es": 1.15}, {"face": "base", "eyes": "tsuri", "brow": 3}),
    3: ({"face": "base", "eyes": "narrow", "brow": 3}, {"face": "long", "eyes": "tare"}),
    4: ({"face": "round", "eyes": "gyoro", "es": 1.1}, {"face": "base", "eyes": "dot", "thickbrow": True}),
    5: ({"face": "long", "eyes": "white"}, {"face": "round", "eyes": "dot", "es": 1.3}),
    6: ({"face": "egg", "eyes": "tsuri"}, {"face": "round", "eyes": "white"}),
    7: ({"face": "long", "eyes": "gyoro"}, {"face": "base", "eyes": "narrow"}),
    8: ({"face": "long", "eyes": "white"}, {"face": "base", "eyes": "dot"}),
    9: ({"face": "round", "eyes": "dot", "es": 1.2}, {"face": "egg", "eyes": "gyoro"}),
    10: ({"face": "round", "eyes": "gyoro", "es": 1.2}, {"face": "small", "eyes": "f"}),
    11: ({"face": "round", "eyes": "narrow"}, {"face": "round", "eyes": "dot"}),
    15: ({"face": "long", "eyes": "narrow"}, {"face": "round", "eyes": "gyoro", "es": 1.2}),
    16: ({"face": "egg", "eyes": "tare"}, {"face": "long", "eyes": "tsuri", "brow": 3}),
    20: ({"face": "egg", "eyes": "white"}, {"face": "round", "eyes": "white"}),
    21: ({"face": "round", "eyes": "gyoro", "es": 1.25}, {"face": "long", "eyes": "dot"}),
    25: ({"face": "long", "eyes": "narrow"}, {"face": "egg", "eyes": "tsuri", "brow": 2}),
    28: ({"face": "egg", "eyes": "tsuri", "brow": 3}, {"face": "long", "eyes": "narrow"}),
    33: ({"face": "long", "eyes": "white"}, {"face": "round", "eyes": "dot", "es": 1.25}),
    35: ({"face": "round", "eyes": "white", "es": 1.15}, {"face": "long", "eyes": "dot"}),
    36: ({"face": "round", "eyes": "gyoro"}, {"face": "egg", "eyes": "tare"}),
    37: ({"face": "long", "eyes": "tare"}, {"face": "egg", "eyes": "gyoro", "es": 1.2}),
}
for _n, (_a, _b) in FACE.items():
    PHOTO[_n] = (dict(PHOTO[_n][0], **_a), dict(PHOTO[_n][1], **_b))

_rows = [r for r in RIVALS]
_k = 0
for _i, _r in enumerate(_rows):
    if _r[0] in GACHA_KEEP: continue
    if _k < len(PHOTO):
        RIVALS[_i] = (_r[0], PHOTO[_k][0], PHOTO[_k][1]); _k += 1

HAIR_COLORS = ["#2a2630", "#3a2a22", "#4a3020", "#1e1a26", "#5a3a2a", "#2a2026", "#6a4a3a", "#3a3036"]
EYES = [("dot", 1.0), ("white", 1.0), ("tare", 1.0), ("dot", 1.25), ("tsuri", 1.0), ("gyoro", 1.0), ("dot", 0.8), ("white", 1.2), ("narrow", 1.0), ("tare", 1.2)]
def _vary(lst, kind):
    out = []
    for i, row in enumerate(lst):
        people = []
        for j, p in enumerate(row[1:]):
            p = dict(p); n = i * 2 + j
            p.setdefault("hc", HAIR_COLORS[(n * 3) % len(HAIR_COLORS)])
            if "eyes" not in p:
                p["eyes"], p["es"] = EYES[(n * 7) % len(EYES)]
            people.append(p)
        out.append((row[0], *people))
    return out
RIVALS = _vary(RIVALS, "r")
EVENTS = _vary(EVENTS, "e")

# 主人公の二人（性別で4通り・衣装 standard の色＝CharacterAvatars の FaceSpec と同じ色味）
PLAYERS = [
    ("俺（男）", M(hair="short", hc="#40394F", eyes="white", es=1.1, brow=2, mouth="smile", **suit("#4A7BE8", "tie", "#2E55B0"))),
    ("俺（女）", F(hair="long", hc="#40394F", es=1.1, brow=1, mouth="smile", top="jacket", cloth="#8A7BE8", shirt=SHIRO)),
    ("相方（男）", M(hair="mash", hc="#2E2838", eyes="gyoro", mouth="open", **suit("#F0533E", "tie", "#B02318"))),
    ("相方（女）", F(hair="bun", hc="#2E2838", es=1.15, mouth="open", top="jacket", cloth="#F07FA0", shirt=SHIRO)),
]
