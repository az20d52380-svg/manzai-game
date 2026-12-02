#!/usr/bin/env python3
"""1人1枚の SVG をアプリの画像（Assets.xcassets/Faces）に書き出す（12/02）。
名前の対応は ManzaiGame/Sources/FaceArt.swift が使う faces_index.json にも書く。"""
import os, sys, json, re
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import face_kit as fk, face_people as fp
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
base = os.path.join(root, "ManzaiGame/Resources/Assets.xcassets/Faces")
os.makedirs(base, exist_ok=True)
open(os.path.join(base, "Contents.json"), "w").write(json.dumps({"info": {"author": "xcode", "version": 1}, "properties": {"provides-namespace": False}}, indent=2))

def write(ident, p, head_only=False):
    cx, cy = 128, 118
    body = fk.person(cx, cy, p, head_only=head_only)
    vb = "34 30 188 188" if head_only else "0 0 256 256"   # 頭だけ＝あごが下から約2割の所
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{vb}" width="256" height="256">{body}</svg>'
    d = os.path.join(base, f"{ident}.imageset"); os.makedirs(d, exist_ok=True)
    open(os.path.join(d, f"{ident}.svg"), "w").write(svg)
    open(os.path.join(d, "Contents.json"), "w").write(json.dumps({
        "images": [{"filename": f"{ident}.svg", "idiom": "universal"}],
        "info": {"author": "xcode", "version": 1},
        "properties": {"preserves-vector-representation": True}}, indent=2))

SWIFT_ONLY = "--swift-only" in sys.argv
if SWIFT_ONLY:
    index = json.load(open(os.path.join(root, "tools/faces_index.json")))
    def write(ident, p, head_only=False): pass
else:
    index = {"judges": {}, "rivals": {}, "events": {}}
for i, (label, p) in enumerate([] if SWIFT_ONLY else fp.JUDGES):
    name = label.split("（")[0]
    ident = "face_mc" if "司会" in label and i == len(fp.JUDGES) - 1 else f"face_judge{i+1}"
    write(ident, p); index["judges"][name] = ident
for i, (name, a, b) in enumerate([] if SWIFT_ONLY else fp.RIVALS):
    write(f"face_rival{i+1:02d}a", a); write(f"face_rival{i+1:02d}b", b)
    index["rivals"][name] = [f"face_rival{i+1:02d}a", f"face_rival{i+1:02d}b"]
for i, (label, p) in enumerate([] if SWIFT_ONLY else fp.EVENTS):
    name = label.split("（")[0]
    ident = f"face_ev{i+1:02d}"; write(ident, p); index["events"][name] = ident
if not SWIFT_ONLY: index["players"] = {}
for ident, (label, p) in zip(["face_ore_m", "face_ore_f", "face_tani_m", "face_tani_f"], fp.PLAYERS):
    write(ident, p); index["players"][label] = ident
    write(ident.replace("face_", "head_"), p, head_only=True)   # 舞台の人形の頭
json.dump(index, open(os.path.join(root, "tools/faces_index.json"), "w"), ensure_ascii=False, indent=1)
if not SWIFT_ONLY: print(len(index["judges"]), len(index["rivals"]) * 2, len(index["events"]))

# --- Swift 辞書（ManzaiGame/Sources/FaceArt.swift）を自動生成 ---
def swift_str(x): return '"' + x.replace("\\", "\\\\").replace('"', '\\"') + '"'
L = ["// FaceArt.swift（自動生成：tools/face_export.py。手で直さない）",
     "// 名前 → 顔画像（Assets.xcassets/Faces）の対応。画像が無い名前は nil＝今のコード描きの顔にフォールバック。",
     "", "enum FaceArt {", "    static let judges: [String: String] = ["]
L += [f"        {swift_str(k)}: {swift_str(v)}," for k, v in index["judges"].items() if v != "face_mc"]
L += ["    ]", "    static let mc = \"face_mc\"", "    static let rivals: [String: (String, String)] = ["]
L += [f"        {swift_str(k)}: ({swift_str(v[0])}, {swift_str(v[1])})," for k, v in index["rivals"].items()]
L += ["    ]", "    static let events: [String: String] = ["]
L += [f"        {swift_str(k)}: {swift_str(v)}," for k, v in index["events"].items()]
L += ["    ]", "",
      "    static func judge(_ name: String) -> String? { judges[name] }",
      "    static func rival(_ comboName: String) -> (String, String)? { rivals[comboName] }",
      "    static func event(_ speakerName: String) -> String? { events[speakerName] }",
      "    /// 主人公の二人（性別で絵が変わる）。衣装は標準のまま。",
      "    static func player(isPartner: Bool, kind: ComboKind) -> String {",
      "        isPartner ? (kind.partnerIsFemale ? \"face_tani_f\" : \"face_tani_m\") : (kind.meIsFemale ? \"face_ore_f\" : \"face_ore_m\")",
      "    }",
      "    /// 舞台の人形の頭（首から上だけ・今のコンビの性別）。",
      "    static func playerHead(isPartner: Bool) -> String {",
      "        player(isPartner: isPartner, kind: Names.kind).replacingOccurrences(of: \"face_\", with: \"head_\")",
      "    }",
      "    /// 会話の話者の顔画像。俺・相方（名前は変更可）・司会・審査員・出来事の人物。",
      "    static func speakerArt(_ name: String?) -> String? {",
      "        guard let name else { return player(isPartner: false, kind: Names.kind) }",
      "        if name == \"俺\" || (!Names.me.isEmpty && name == Names.me) { return player(isPartner: false, kind: Names.kind) }",
      "        if name == \"谷口\" || name == Names.partner { return player(isPartner: true, kind: Names.kind) }",
      "        if name == FinalsMC.name { return mc }",
      "        return judge(name) ?? event(name)",
      "    }", "}", ""]
open(os.path.join(root, "ManzaiGame/Sources/FaceArt.swift"), "w").write("\n".join(L))
