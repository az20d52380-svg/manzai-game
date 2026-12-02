#!/usr/bin/env python3
"""rival_look_research の50組の表から、1枚に4組（2×2マス・各マスに二人）の絵の指示を作る（12/02）。
出力: docs/art_rival_prompts_1202.md（```prompt:FACES_RIVAL_01 …）。gen_art.py はこのファイルも読む。"""
import re, os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = open(os.path.join(ROOT, "docs/rival_look_research_1202_v0.md"), encoding="utf-8").read()
sec = src.split("## §3", 1)[1]
rows = []
for line in sec.splitlines():
    m = re.match(r"\|\s*(\d+)\s*\|\s*([^|]+)\|\s*([^|]+)\|\s*([^|]+)\|\s*([^|]+)\|", line)
    if m: rows.append((int(m[1]), m[2].strip(), m[4].strip(), m[5].strip()))
HEAD = ("A single image: a 2 columns by 2 rows grid of four equally sized landscape cells, thin dark gutters. "
        "Each cell shows ONE Japanese comedy duo (two adults) side by side from the chest up, standing at a center stand microphone, "
        "like a promotional photo for a comedy championship. Semi-realistic painterly illustration with realistic proportions, "
        "same art style as a serious graphic novel, but lively: confident or comic expressions, stage lighting, dark warm background. "
        "No chibi, no big cute eyes. Clothes must match the descriptions exactly (colors, patterns, ties, bow ties, vests). "
        "All are fictional; do not resemble any real person or comedian. No text, no names, no captions.\n"
        "Descriptions are in Japanese (一人目 = person on the left, 二人目 = person on the right; 女 = woman, otherwise man):\n")
HAIR = {"短": "黒の短髪", "坊": "坊主", "マ": "マッシュ", "七": "七三分け", "金": "金髪", "パ": "パーマ", "長": "長髪", "角": "角刈り"}
def expand(t):   # 表の略字（髪）を書き下す
    return "／".join("・".join(HAIR.get(x, x) for x in part.split("・")) for part in t.split("／"))

pos = ["top-left", "top-right", "bottom-left", "bottom-right"]
out = ["# 対戦相手の顔の指示（tools/gen_rival_prompts.py が生成・手で直さない）\n"]
for k in range(0, len(rows), 4):
    chunk = rows[k:k+4]
    body = "".join(f"Cell {pos[i]}: 左={expand(a)} ／ 右={expand(b)}\n" for i, (_, _, a, b) in enumerate(chunk))
    names = "・".join(f"{n}:{name}" for n, name, _, _ in chunk)
    out.append(f"{names}\n```prompt:FACES_RIVAL_{k//4+1:02d}\n{HEAD}{body}```\n")
open(os.path.join(ROOT, "docs/art_rival_prompts_1202.md"), "w", encoding="utf-8").write("\n".join(out))
print(len(rows), "組 →", (len(rows)+3)//4, "枚")
