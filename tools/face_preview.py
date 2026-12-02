#!/usr/bin/env python3
"""docs/faces/*.svg を1枚の HTML（docs/faces/index.html）に埋め込む（ブラウザやファイル送付で見る用）。"""
import re, os
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def inl(p): return re.sub(r'width="\d+" height="\d+"', 'width="100%"', open(os.path.join(root, p)).read(), count=1)
parts = [("主人公の二人", "docs/faces/players.svg"), ("審査員と司会", "docs/faces/judges.svg"), ("対戦相手 50組", "docs/faces/rivals.svg")]
extra = os.path.join(root, "docs/faces/events.svg")
if os.path.exists(extra): parts.append(("出来事の人物", "docs/faces/events.svg"))
html = '<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>顔の一覧</title><style>body{margin:0;background:#140e0c;color:#e5d7b0;font-family:sans-serif}svg{display:block;height:auto}h2{margin:12px}</style>'
html += "".join(f"<h2>{t}</h2>{inl(p)}" for t, p in parts)
open(os.path.join(root, "docs/faces/index.html"), "w").write(html)
