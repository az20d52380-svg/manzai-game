#!/usr/bin/env python3
"""アプリのアイコン（12/02 オーナー「Claude が描き直す」）：幕の前に主人公の二人とセンターマイク。顔は face_kit と同じ絵柄。
出力：docs/faces/icon_1202.svg（1024 の PNG 化は tools/icon_png.sh）"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import face_kit as fk, face_people as fp
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ore = dict(fp.PLAYERS[0][1]); tani = dict(fp.PLAYERS[2][1])
s = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="1024" height="1024">',
     '<defs><radialGradient id="sp" cx="50%" cy="38%" r="62%"><stop offset="0" stop-color="#ffe7a8" stop-opacity="0.55"/><stop offset="1" stop-color="#ffe7a8" stop-opacity="0"/></radialGradient>',
     '<linearGradient id="cu" x1="0" x2="1"><stop offset="0" stop-color="#7a1414"/><stop offset="0.5" stop-color="#b3261e"/><stop offset="1" stop-color="#7a1414"/></linearGradient></defs>',
     '<rect width="256" height="256" fill="#8e1b17"/>']
for i in range(9):   # 幕のひだ
    x = i * 32 - 4
    s.append(f'<rect x="{x}" y="0" width="32" height="256" fill="url(#cu)"/>')
s.append('<rect width="256" height="256" fill="url(#sp)"/>')
s.append('<path d="M0,0 H256 V26 Q224,40 192,26 Q160,40 128,26 Q96,40 64,26 Q32,40 0,26 Z" fill="#c1a550" stroke="#2b2020" stroke-width="2.5"/>')
s.append('<rect x="0" y="214" width="256" height="42" fill="#d8b27a"/><rect x="0" y="214" width="256" height="4" fill="#2b2020" opacity="0.35"/>')
# 二人（胴つき）
s.append('<g transform="rotate(4 64 210)">' + fk.person(64, 142, ore, scale=0.70) + '</g>')
s.append('<g transform="rotate(-4 192 210)">' + fk.person(192, 138, tani, scale=0.74) + '</g>')
# センターマイク
s.append('<rect x="125.5" y="150" width="5" height="70" fill="#2a2630"/><ellipse cx="128" cy="222" rx="18" ry="5" fill="#2a2630"/>')
s.append('<ellipse cx="128" cy="140" rx="10" ry="13" fill="#9096a0" stroke="#2b2020" stroke-width="2.5"/><path d="M122,134 Q128,130 134,134" stroke="#fff" stroke-width="1.5" opacity="0.6" fill="none"/>')
s.append('</svg>')
out = os.path.join(root, "docs/faces/icon_1202.svg"); open(out, "w").write("\n".join(s)); print(out)
