#!/usr/bin/env python3
"""時期別イベント（docs/event_stages_design_1130_v0.md）の生成器。
docs の下書き3本（mid 20本／rivals_seniors D1〜D8・S1〜S6／late N1〜N20）を読み、
  - GameCore/Sources/GameCore/ChoiceEventStages.swift（時期・発火条件・効果）
  - ManzaiGame/Sources/ChoiceEventStageData.swift（本文）
  - tools/event_stages_data.py（Python 正典側の同じ表）
を書き出す。文は下書きをそのまま写す（言い換えない）。効果・条件は全て【仮】。
usage: cd tools && python3 gen_stage_events.py
"""
import os, re, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
DOCS = os.path.join(ROOT, "docs")

# ---------------- 発火条件の表（下書きの「発火の条件案」を【仮】で機械化） ----------------
# era: 時期の札 / y: (最小年, 最大年) / pre_all: 全部見た後 / pre_any: どれかを見た後 / pre_none: どれも見ていない時
# fame: 知名度の下限 / compat_max: 相性の上限 / loss: 連敗1以上 / win: any|never|just|lost|streak|long
FAME = 20      # 「知名度が一定以上」【仮】
SPEC = {}
def sp(k, era, y, **kw):
    d = dict(era=era, y=y, pre_all=[], pre_any=[], pre_none=[], fame=0, compat_max=None, loss=False, win="any")
    d.update(kw); SPEC[k] = d
M = ("mid", (6, 10))
sp("M1", *M, fame=FAME, win="never", pre_none=["M2", "M3", "M4", "M5"])
sp("M2", *M, pre_all=["M1"], win="never")
sp("M3", *M, pre_all=["M1"])
sp("M4", *M, fame=FAME)
sp("M5", *M, fame=FAME)
sp("M6", *M)
sp("M7", *M, pre_any=["M6", "M14"])
sp("M8", *M)
sp("M9", "mid", (7, 10), pre_all=["kouhaiInvite"])
sp("M10", "mid", (8, 10), pre_all=["M9"], pre_none=["S3"])   # S3 と同じ話（浅見の初公演の受付）＝片方だけ
sp("M11", "mid", (7, 10))
sp("M12", *M, loss=True, win="never")
sp("M13", *M, pre_all=["M8"])
sp("M14", *M, loss=True)
sp("M15", "mid", (7, 10))   # 以後の会話で{me}の結婚を前提にしない（結果は「挨拶に行った」まで）
sp("M16", "mid", (7, 10))   # 相性の下限条件は未実装（仕様に minCompat 無し）
sp("M17", *M)
sp("M18", *M, compat_max=10)
sp("M19", *M, fame=FAME)
sp("M20", *M)
sp("D1", "young", (1, 3)); sp("D2", "young", (2, 5), pre_all=["D1"]); sp("D3", "young", (3, 5), pre_all=["D2"])
sp("D4", "mid", (6, 8), pre_all=["D3"]); sp("D5", "mid", (7, 10), pre_all=["D4"]); sp("D6", "mid", (8, 10), pre_all=["D5"])
sp("D7", "veteran", (11, 13), pre_all=["D6"]); sp("D8", "veteran", (13, 15), pre_all=["D7"])
sp("S1", "young", (1, 3)); sp("S2", "young", (2, 5), pre_all=["S1"])
sp("S3", "mid", (6, 8), pre_all=["S2"], pre_none=["M10"]); sp("S4", "mid", (8, 10), pre_any=["S3", "M10"])
sp("S5", "veteran", (11, 13), pre_all=["S4"]); sp("S6", "veteran", (13, 15), pre_all=["S5"])
for i in range(1, 17): sp(f"N{i}", "veteran", (11, 15))
sp("N17", "veteran", (11, 15), win="just"); sp("N18", "veteran", (11, 15), win="lost")
sp("N19", "veteran", (11, 15), win="streak"); sp("N20", "veteran", (11, 15), win="long")

# 既存イベントの時期の札（event_inventory_1130 §1 の判定。迷う物は「どこでも」）
Y, Md, V = "young", "mid", "veteran"
OLD_ERAS = {
    "brokeDrinkingInvite": [Y], "senpaiMeishi": [Y, Md], "peerFoldedChair": [Y, Md, V], "lineupTop": [Y],
    "greenroomSilentTen": [Y], "lastTrainReview": [Y], "luckyThirdLine": [Y, Md, V], "wroteOneTonight": [Y, Md, V],
    "photoShootOffer": [Y, Md, V], "kouhaiInvite": [Y, Md], "senpaiAllNight": [Y, Md, V], "stageCrewChairs": [Y],
    "writerPostcards": [Y, Md], "doukiJointLive": [Y], "baitoInventory": [Y], "homecomingCall": [Y, Md, V],
    "regularFanOranges": [Y, Md], "officeTicketQuota": [Y], "summerFestivalGig": [Y, Md, V], "doukiOnTV": [Y, Md],
    "theaterRenovation": [Y, Md], "classmateInAudience": [Y], "partnerFever": [Y, Md, V], "lostNotebook": [Y, Md, V],
    "yearEndLive": [Y, Md, V],
}
SIM_KEY = {"brokeDrinkingInvite": "brokedrink", "senpaiMeishi": "meishi", "peerFoldedChair": "peerchair", "lineupTop": "lineuptop",
           "greenroomSilentTen": "greenroom", "lastTrainReview": "lasttrain", "luckyThirdLine": "luckythird", "wroteOneTonight": "wrote",
           "photoShootOffer": "photo", "kouhaiInvite": "kouhai", "senpaiAllNight": "senpai", "stageCrewChairs": "crew",
           "writerPostcards": "postcard", "doukiJointLive": "douki", "baitoInventory": "inventory", "homecomingCall": "homecoming",
           "regularFanOranges": "fan", "officeTicketQuota": "ticket", "summerFestivalGig": "festival", "doukiOnTV": "tv",
           "theaterRenovation": "renovation", "classmateInAudience": "classmate", "partnerFever": "fever", "lostNotebook": "notebook",
           "yearEndLive": "yearend"}

# ---------------- 下書きの読み取り ----------------
EXCLUDE = set()   # M15・M16 はオーナー決定 11/30 で採用
HEAD = re.compile(r"^\*\*([MDSN]\d+) (.+?)\*\*(.*)$")

def read_events():
    out = []
    for fn in ("events_mid_1130_draft.md", "events_rivals_seniors_1130_draft.md", "late_game_events_draft_1107.md"):
        lines = open(os.path.join(DOCS, fn), encoding="utf-8").read().split("\n")
        i = 0
        while i < len(lines):
            m = HEAD.match(lines[i])
            if not m:
                i += 1; continue
            eid, title, rest = m.groups()
            title = re.sub(r"（.*?）$", "", title).strip()
            tm = re.search(r"ト書き：(.+)$", rest)
            assert tm, eid
            stage = tm.group(1).strip()
            dlg = lines[i + 1].strip()
            ch = lines[i + 2].strip()
            i += 3
            if eid in EXCLUDE: continue
            out.append(parse_event(eid, title, stage, dlg, ch))
    return out

def parse_lines(s):
    res = []
    for part in s.strip().split("／"):
        part = part.strip()
        m = re.match(r"^(.+?)「(.*)」$", part)
        assert m, part
        res.append((m.group(1), m.group(2)))
    return res

EFF_RE = re.compile(r"^(知名度|メンタル|体力|相性|発想|表現|センス|華|お金|所持金)([+\-−±])([0-9.,]+)(万?)$")
PYKEY = {"メンタル": "mental", "発想": "idea", "表現": "expr", "センス": "sense", "華": "chara", "知名度": "fame", "体力": "stamina", "相性": "compat", "money": "money"}

def parse_effects(s):
    res = []
    for tok in s.strip().split("／"):
        tok = re.sub(r"（.*?）", "", tok).strip()
        m = EFF_RE.match(tok)
        assert m, tok
        name, sign, v, man = m.groups()
        if sign == "±": continue
        key = "money" if name in ("お金", "所持金") else name
        x = float(v.replace(",", ""))
        val = int(round(x * (10000 if man else 1))) if key == "money" else x
        if sign in ("-", "−"): val = -val
        # F3（オーナー決定 11/30）：能力（センス/発想/表現）と相性の「正の値」は 0 にする（負・他の軸はそのまま）
        if key in ("センス", "発想", "表現", "相性") and val > 0: val = 0.0
        res.append((key, val))
    return res

def parse_event(eid, title, stage, dlg, ch):
    m = re.match(r"^A「(.+?)」：(.*?)＝(.*?) ／ B「(.+?)」：(.*?)＝(.*)$", ch)
    assert m, (eid, ch)
    la, ta, ea, lb, tb, eb = m.groups()
    return dict(id=eid, title=title, stage=stage, setup=parse_lines(dlg),
                A=dict(label=la, lines=parse_lines(ta), eff=parse_effects(ea)),
                B=dict(label=lb, lines=parse_lines(tb), eff=parse_effects(eb)))

# ---------------- 出力 ----------------
def sw(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'

def case_name(eid): return "stage" + eid

def swift_effect(k, v):
    if k == "money": return f".money({int(v)})"
    if k == "知名度": return f".fame({v:g})"
    if k == "体力": return f".stamina({v:g})"
    if k == "相性": return f".compat({v:g})"
    return f".ability(.{k}, {v:g})"

def money_cost(eff):
    c = [-int(v) for k, v in eff if k == "money" and v < 0]
    return c[0] if c else 0

def scene_of(stage):
    if "駅" in stage: return "station"
    if "ファミレス" in stage or "定食" in stage: return "famires"
    if "事務所" in stage or "会議室" in stage or "応接室" in stage: return "office"
    if "楽屋" in stage or "劇場" in stage or "舞台袖" in stage: return "gakuya"
    if "夜" in stage or "夕" in stage or "アパート" in stage: return "dusk"
    return "keiko"

def backdrop_of(stage):
    """ト書き（場所。時間帯）→ EventBackdrop(場所, 時間帯)。ト書きに無い要素は昼"""
    place = stage.split("。")[0]
    if "楽屋口" in place or "裏口" in place: pl = "theaterOutside"
    elif "定食屋" in place or "食堂" in place: pl = "famires"
    elif any(w in place for w in ("帰り道", "商店街", "店先", "店の前", "駅前", "会場の外", "車の中", "実家")): pl = "street"
    elif any(w in place for w in ("楽屋", "控室", "衣装部屋")): pl = "gakuya"
    elif "劇場" in place or "舞台袖" in place: pl = "theater"
    elif "事務所" in place or "テレビ局" in place: pl = "office"
    elif "稽古場" in place: pl = "keikoba"
    elif "喫茶店" in place: pl = "kissaten"
    elif "アパート" in place: pl = "apartment"
    else: pl = "street"
    tm = "night" if "夜" in stage else "evening" if "夕" in stage else "morning" if "朝" in stage else "day"
    return f".init(.{pl}, .{tm})"

def kinds_of(lst):
    return "[" + ", ".join("." + (case_name(p) if re.match(r"^[MDSN]\d+$", p) else p) for p in lst) + "]"

def gen_core(evs):
    ids = [e["id"] for e in evs]
    L = []
    L.append("// ChoiceEventStages.swift（tools/gen_stage_events.py の生成物＝手で編集しない）")
    L.append("// 週の出来事の「芸歴の時期」出し分け（docs/event_stages_design_1130_v0.md・オーナー決定 11/30）。")
    L.append("// 時期の札・年の範囲・前提（連作）・状態の帯・効果は全て【仮】。乱数は呼ばない（UI乱数の抽選側＝golden非対象）。")
    L.append("")
    L.append("/// 芸歴の時期（若手＝1〜5年目／中堅＝6〜10年目／ベテラン＝11〜15年目。境目は GameConfig）")
    L.append("public enum CareerEra: Int, CaseIterable, Codable {")
    L.append("    case young, mid, veteran")
    L.append("    public static func of(year: Int, config: GameConfig = GameConfig()) -> CareerEra {")
    L.append("        if year >= config.careerEraVeteranStartYear { return .veteran }")
    L.append("        if year >= config.careerEraMidStartYear { return .mid }")
    L.append("        return .young")
    L.append("    }")
    L.append("}")
    L.append("")
    L.append("/// 優勝の経歴への条件（N17〜N20・M1/M2）")
    L.append("public enum StageWinCondition { case any, never, just, lost, streak, long }")
    L.append("")
    L.append("public struct StageEventSpec {")
    L.append("    public let eras: Set<CareerEra>")
    L.append("    public let yearMin: Int, yearMax: Int")
    L.append("    public let prereqAll: [ChoiceEventKind]      // 全部見た後にだけ出る（連作）")
    L.append("    public let prereqAny: [ChoiceEventKind]      // どれかを見た後にだけ出る")
    L.append("    public let prereqNone: [ChoiceEventKind]     // どれも見ていない時にだけ出る")
    L.append("    public let minFame: Double")
    L.append("    public let maxCompat: Double?")
    L.append("    public let needsLoss: Bool                   // 連敗1以上（負けた直後の話）")
    L.append("    public let win: StageWinCondition")
    L.append("}")
    L.append("")
    L.append("extension ChoiceEventKind {")
    L.append("    /// 時期別の新規イベント（生成物）")
    L.append("    public var isStageEvent: Bool { stageSpec != nil }")
    L.append("")
    L.append("    /// その時期の抽選にだけ入る（既存イベントは event_inventory_1130 §1 の判定・確定発火は全時期）")
    L.append("    public var eras: Set<CareerEra> {")
    L.append("        if let s = stageSpec { return s.eras }")
    L.append("        switch self {")
    for k, v in OLD_ERAS.items():
        L.append(f"        case .{k}: return [{', '.join('.' + e for e in v)}]")
    L.append("        default: return Set(CareerEra.allCases)")
    L.append("        }")
    L.append("    }")
    L.append("")
    L.append("    public var stageSpec: StageEventSpec? {")
    L.append("        switch self {")
    for e in evs:
        s = SPEC[e["id"]]
        cm = "nil" if s["compat_max"] is None else f"{s['compat_max']}"
        L.append(f"        case .{case_name(e['id'])}:")
        L.append(f"            return StageEventSpec(eras: [.{s['era']}], yearMin: {s['y'][0]}, yearMax: {s['y'][1]}, prereqAll: {kinds_of(s['pre_all'])}, prereqAny: {kinds_of(s['pre_any'])}, prereqNone: {kinds_of(s['pre_none'])}, minFame: {s['fame']}, maxCompat: {cm}, needsLoss: {str(s['loss']).lower()}, win: .{s['win']})")
    L.append("        default: return nil")
    L.append("        }")
    L.append("    }")
    L.append("}")
    L.append("")
    L.append("extension ChoiceEventTable {")
    L.append("    /// 時期別イベントの選択肢（効果は下書きの【仮】。お金が減る選択肢は所持金が足りる時だけ選べる）")
    L.append("    static func stageChoices(for kind: ChoiceEventKind) -> [ChoiceEventChoice] {")
    L.append("        switch kind {")
    for e in evs:
        L.append(f"        case .{case_name(e['id'])}:")
        L.append("            return [")
        for cid in "AB":
            eff = ", ".join(swift_effect(k, v) for k, v in e[cid]["eff"])
            cost = money_cost(e[cid]["eff"])
            gate = f", gate: {{ $0.money >= {cost} }}" if cost else ""
            L.append(f"                ChoiceEventChoice(id: \"{cid}\", effects: [{eff}]{gate}),")
        L.append("            ]")
    L.append("        default: return []")
    L.append("        }")
    L.append("    }")
    L.append("")
    L.append("    /// 時期・年の範囲・連作の前提・状態の帯（純関数）。既存イベントは時期の札だけを見る。")
    L.append("    /// fired=発火済み集合／lossStreak=連敗数／winYears=優勝した年の一覧（キャリア内）")
    L.append("    public static func stageFireable(_ kind: ChoiceEventKind, year: Int, state: GameState, fired: Set<ChoiceEventKind>,")
    L.append("                                     lossStreak: Int, winYears: [Int], config: GameConfig) -> Bool {")
    L.append("        guard kind.eras.contains(CareerEra.of(year: year, config: config)) else { return false }")
    L.append("        guard let s = kind.stageSpec else { return true }")
    L.append("        guard year >= s.yearMin, year <= s.yearMax else { return false }")
    L.append("        if !s.prereqAll.allSatisfy({ fired.contains($0) }) { return false }")
    L.append("        if !s.prereqAny.isEmpty, !s.prereqAny.contains(where: { fired.contains($0) }) { return false }")
    L.append("        if s.prereqNone.contains(where: { fired.contains($0) }) { return false }")
    L.append("        if state.fame < s.minFame { return false }")
    L.append("        if let c = s.maxCompat, state.compat > c { return false }")
    L.append("        if s.needsLoss, lossStreak < 1 { return false }")
    L.append("        let won = winYears.filter { $0 <= year }")
    L.append("        switch s.win {")
    L.append("        case .any: return true")
    L.append("        case .never: return won.isEmpty")
    L.append("        case .just: return won.contains(year - 1) && !won.contains(year - 2)          // 優勝した翌年（初めての年）")
    L.append("        case .lost: return won.contains(year - 2) && !won.contains(year - 1)           // 王座を失った翌年")
    L.append("        case .streak: return won.contains(year - 1) && won.contains(year - 2)          // 連覇中")
    L.append("        case .long: return !won.isEmpty && !won.contains(year - 1) && !won.contains(year - 2)  // 上の3つに当たらない（優勝から3年以上）")
    L.append("        }")
    L.append("    }")
    L.append("")
    L.append("    /// 時期別イベントの全種（テスト用）")
    L.append(f"    public static let stageEventKinds: [ChoiceEventKind] = [{', '.join('.' + case_name(i) for i in ids)}]")
    L.append("}")
    return "\n".join(L) + "\n"

def gen_text(evs):
    L = ["// ChoiceEventStageData.swift（tools/gen_stage_events.py の生成物＝手で編集しない）",
         "// 時期別イベントの本文。docs の下書き（events_mid_1130_draft／events_rivals_seniors_1130_draft／late_game_events_draft_1107）をそのまま写す。",
         "", "import GameCore", "", "extension ChoiceEventData {",
         "    static func stageText(for kind: ChoiceEventKind) -> ChoiceEventText? {",
         "        switch kind {"]
    for e in evs:
        L.append(f"        case .{case_name(e['id'])}: return {case_name(e['id'])}Text")
    L.append("        default: return nil")
    L.append("        }")
    L.append("    }")
    L.append("")
    L.append("    static func stageBackdrop(for kind: ChoiceEventKind) -> EventBackdrop? {")
    L.append("        switch kind {")
    for e in evs:
        L.append(f"        case .{case_name(e['id'])}: return {backdrop_of(e['stage'])}")
    L.append("        default: return nil")
    L.append("        }")
    L.append("    }")
    L.append("")
    def adv(name, text):
        n = "nil" if name is None else sw(name)
        return f"Advice(name: {n}, text: {sw(text)})"
    for e in evs:
        L.append(f"    private static let {case_name(e['id'])}Text = ChoiceEventText(")
        L.append(f"        title: {sw(e['title'])},")
        L.append("        setup: [")
        L.append(f"            {adv(None, e['stage'])},")
        for n, t in e["setup"]:
            L.append(f"            {adv(n, t)},")
        L.append("        ],")
        L.append("        choiceLabels: [" + ", ".join(f'"{c}": {sw(e[c]["label"])}' for c in "AB") + "],")
        L.append("        afterChoice: [")
        for c in "AB":
            L.append(f'            "{c}": [')
            for n, t in e[c]["lines"]:
                L.append(f"                {adv(n, t)},")
            L.append("            ],")
        L.append("        ]")
        L.append("    )")
        L.append("")
    L.append("}")
    return "\n".join(L) + "\n"

def gen_py(evs):
    L = ['"""時期別イベントの Python 正典側の表（gen_stage_events.py の生成物＝手で編集しない）。ChoiceEventStages.swift と同値。"""',
         "", "# 既存イベント（sim の短いキー）→ 時期の札", "OLD_ERAS = {"]
    for k, v in OLD_ERAS.items():
        L.append(f'    "{SIM_KEY[k]}": {v!r},')
    L.append("}")
    L.append("")
    L.append("# 新規 {id(小文字): spec}。pre_* は id か sim の短いキー。eff=[(key, 値)]・cost=選べる最低所持金")
    L.append("STAGE_EVENTS = {")
    def pk(lst): return [p.lower() if re.match(r"^[MDSN]\d+$", p) else SIM_KEY.get(p, p) for p in lst]
    for e in evs:
        s = SPEC[e["id"]]
        L.append(f'    "{e["id"].lower()}": dict(era="{s["era"]}", y={s["y"]!r}, pre_all={pk(s["pre_all"])!r}, pre_any={pk(s["pre_any"])!r}, pre_none={pk(s["pre_none"])!r},')
        L.append(f'        fame={s["fame"]}, compat_max={s["compat_max"]!r}, loss={s["loss"]!r}, win="{s["win"]}",')
        for c in "AB":
            eff = [(PYKEY[k], v) for k, v in e[c]["eff"]]
            L.append(f'        {c}=dict(eff={eff!r}, cost={money_cost(e[c]["eff"])}),')
        L.append("    ),")
    L.append("}")
    return "\n".join(L) + "\n"

def main():
    evs = read_events()
    assert len(evs) == 54, len(evs)
    for e in evs: assert e["id"] in SPEC, e["id"]
    open(os.path.join(ROOT, "GameCore/Sources/GameCore/ChoiceEventStages.swift"), "w", encoding="utf-8").write(gen_core(evs))
    open(os.path.join(ROOT, "ManzaiGame/Sources/ChoiceEventStageData.swift"), "w", encoding="utf-8").write(gen_text(evs))
    open(os.path.join(ROOT, "tools/event_stages_data.py"), "w", encoding="utf-8").write(gen_py(evs))
    print(len(evs), "events:", " ".join(case_name(e["id"]) for e in evs))

if __name__ == "__main__":
    main()
