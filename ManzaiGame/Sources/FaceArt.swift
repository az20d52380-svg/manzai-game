// FaceArt.swift（自動生成：tools/face_export.py。手で直さない）
// 名前 → 顔画像（Assets.xcassets/Faces）の対応。画像が無い名前は nil＝今のコード描きの顔にフォールバック。

enum FaceArt {
    static let judges: [String: String] = [
        "天堂寺 銀郎": "face_judge1",
        "花園 千代": "face_judge2",
        "卯月 走太": "face_judge3",
        "白波 剛": "face_judge4",
        "目白 慧": "face_judge5",
        "神楽坂 とんぼ": "face_judge6",
        "音羽 ルリ": "face_judge7",
    ]
    static let mc = "face_mc"
    static let rivals: [String: (String, String)] = [
        "紺屋": ("face_rival01a", "face_rival01b"),
        "夜明けの犬": ("face_rival02a", "face_rival02b"),
        "サーカス": ("face_rival03a", "face_rival03b"),
        "青写真": ("face_rival04a", "face_rival04b"),
        "十三": ("face_rival05a", "face_rival05b"),
        "深夜のグラタン": ("face_rival06a", "face_rival06b"),
        "テレフォン": ("face_rival07a", "face_rival07b"),
        "北緯": ("face_rival08a", "face_rival08b"),
        "帰り道": ("face_rival09a", "face_rival09b"),
        "灯台守": ("face_rival10a", "face_rival10b"),
        "三番線": ("face_rival11a", "face_rival11b"),
        "東口": ("face_rival12a", "face_rival12b"),
        "ペンギン座": ("face_rival13a", "face_rival13b"),
        "トランジスタ": ("face_rival14a", "face_rival14b"),
        "まどろみ": ("face_rival15a", "face_rival15b"),
        "夕凪": ("face_rival16a", "face_rival16b"),
        "赤鉛筆": ("face_rival17a", "face_rival17b"),
        "合鍵": ("face_rival18a", "face_rival18b"),
        "日めくり": ("face_rival19a", "face_rival19b"),
        "回送電車": ("face_rival20a", "face_rival20b"),
        "白湯": ("face_rival21a", "face_rival21b"),
        "角部屋": ("face_rival22a", "face_rival22b"),
        "手旗信号": ("face_rival23a", "face_rival23b"),
        "満月書店": ("face_rival24a", "face_rival24b"),
        "栞": ("face_rival25a", "face_rival25b"),
        "小春日和": ("face_rival26a", "face_rival26b"),
        "遠回り": ("face_rival27a", "face_rival27b"),
        "置き手紙": ("face_rival28a", "face_rival28b"),
        "二重丸": ("face_rival29a", "face_rival29b"),
        "冬支度": ("face_rival30a", "face_rival30b"),
        "屋上庭園": ("face_rival31a", "face_rival31b"),
        "古時計": ("face_rival32a", "face_rival32b"),
        "紙飛行機": ("face_rival33a", "face_rival33b"),
        "宵の口": ("face_rival34a", "face_rival34b"),
        "渡り廊下": ("face_rival35a", "face_rival35b"),
        "給水塔": ("face_rival36a", "face_rival36b"),
        "綿雲": ("face_rival37a", "face_rival37b"),
        "画鋲": ("face_rival38a", "face_rival38b"),
        "天気雨": ("face_rival39a", "face_rival39b"),
        "終着駅": ("face_rival40a", "face_rival40b"),
        "星見台": ("face_rival41a", "face_rival41b"),
        "曇天予報": ("face_rival42a", "face_rival42b"),
        "迷い猫": ("face_rival43a", "face_rival43b"),
        "番台": ("face_rival44a", "face_rival44b"),
        "薄荷": ("face_rival45a", "face_rival45b"),
        "定食屋": ("face_rival46a", "face_rival46b"),
        "乾電池": ("face_rival47a", "face_rival47b"),
        "空き瓶": ("face_rival48a", "face_rival48b"),
        "通り雨": ("face_rival49a", "face_rival49b"),
        "裏木戸": ("face_rival50a", "face_rival50b"),
    ]
    static let events: [String: String] = [
        "先輩": "face_ev01",
        "野々村": "face_ev02",
        "堀口": "face_ev03",
        "真鍋": "face_ev04",
        "三好": "face_ev05",
        "石黒": "face_ev06",
        "瀬川": "face_ev07",
        "浅見": "face_ev08",
        "森下": "face_ev09",
        "中条": "face_ev10",
        "堤": "face_ev11",
        "マネージャー": "face_ev12",
        "大塚": "face_ev13",
        "宮内": "face_ev14",
        "柏木": "face_ev15",
        "日高": "face_ev16",
        "岡部": "face_ev17",
        "宇野": "face_ev18",
        "戸田": "face_ev19",
        "真壁": "face_ev20",
        "矢島": "face_ev21",
        "店主": "face_ev22",
        "店長": "face_ev23",
        "小野寺": "face_ev24",
        "坂口": "face_ev25",
        "佐伯": "face_ev26",
        "母": "face_ev27",
        "父": "face_ev28",
        "相手の父": "face_ev29",
        "千尋": "face_ev30",
        "学生": "face_ev31",
        "駅員": "face_ev32",
    ]

    static func judge(_ name: String) -> String? { judges[name] }
    static func rival(_ comboName: String) -> (String, String)? { rivals[comboName] }
    static func event(_ speakerName: String) -> String? { events[speakerName] }
    /// 主人公の二人（性別で絵が変わる）。衣装は標準のまま。
    static func player(isPartner: Bool, kind: ComboKind) -> String {
        isPartner ? (kind.partnerIsFemale ? "face_tani_f" : "face_tani_m") : (kind.meIsFemale ? "face_ore_f" : "face_ore_m")
    }
    /// 舞台の人形の頭（首から上だけ・今のコンビの性別）。
    static func playerHead(isPartner: Bool) -> String {
        player(isPartner: isPartner, kind: Names.kind).replacingOccurrences(of: "face_", with: "head_")
    }
    /// 会話の話者の顔画像。俺・相方（名前は変更可）・司会・審査員・出来事の人物。
    static func speakerArt(_ name: String?) -> String? {
        guard let name else { return player(isPartner: false, kind: Names.kind) }
        if name == "俺" || (!Names.me.isEmpty && name == Names.me) { return player(isPartner: false, kind: Names.kind) }
        if name == "谷口" || name == Names.partner { return player(isPartner: true, kind: Names.kind) }
        if name == FinalsMC.name { return mc }
        return judge(name) ?? event(name)
    }
}
