#!/usr/bin/env python3
"""顔グラの見本（手描き・API 未使用・12/02）。face_style_research §3 の10行ルールで描く。
出力: docs/face_sample_1202.svg"""
import os
LINE = "#2b2020"; W = 3.2
def face(cx, cy, d):
    """d: dict(hair, hairc, hairs(影), shape, eyes('dot'|'f'), brow(角度), mouth, glasses, beard, mous, cloth, clothS, tie, label, skin, bun, age)"""
    s = []; skin = d.get("skin", "#f6d2b0"); skinS = d.get("skinS", "#e6b48e")
    hw, hh = 62, 56   # 頭の半幅・半高（幅:高さ≒1:0.9）
    # 胴（2頭身の上半分だけ見せる）
    s.append(f'<path d="M{cx-58},{cy+140} Q{cx-56},{cy+66} {cx},{cy+60} Q{cx+56},{cy+66} {cx+58},{cy+140} Z" fill="{d["cloth"]}" stroke="{LINE}" stroke-width="{W}"/>')
    s.append(f'<path d="M{cx+20},{cy+64} Q{cx+54},{cy+72} {cx+58},{cy+140} L{cx+30},{cy+140} Z" fill="{d["clothS"]}"/>')
    if d.get("shirt"):
        s.append(f'<path d="M{cx-16},{cy+61} L{cx},{cy+92} L{cx+16},{cy+61} Z" fill="{d["shirt"]}" stroke="{LINE}" stroke-width="{W*0.8}"/>')
    if d.get("tie") == "tie":
        s.append(f'<path d="M{cx-5},{cy+64} L{cx+5},{cy+64} L{cx+6},{cy+98} L{cx},{cy+106} L{cx-6},{cy+98} Z" fill="{d["tiec"]}" stroke="{LINE}" stroke-width="2"/>')
    if d.get("tie") == "bow":
        s.append(f'<path d="M{cx-14},{cy+62} L{cx},{cy+68} L{cx+14},{cy+62} L{cx+14},{cy+76} L{cx},{cy+70} L{cx-14},{cy+76} Z" fill="{d["tiec"]}" stroke="{LINE}" stroke-width="2"/>')
    if d.get("kimono"):
        s.append(f'<path d="M{cx-22},{cy+60} L{cx+6},{cy+110} M{cx+22},{cy+60} L{cx-2},{cy+88}" stroke="{LINE}" stroke-width="{W}" fill="none"/>')
        s.append(f'<path d="M{cx-22},{cy+60} L{cx},{cy+96} L{cx+22},{cy+60}" fill="{d["shirt"] or "#f2f0ea"}" stroke="{LINE}" stroke-width="2"/>')
    # 後ろ髪
    if d.get("back"):
        s.append(f'<path d="M{cx-hw-4},{cy-10} Q{cx-hw-10},{cy+70} {cx-hw+6},{cy+80} L{cx+hw-6},{cy+80} Q{cx+hw+10},{cy+70} {cx+hw+4},{cy-10} Z" fill="{d["hairc"]}" stroke="{LINE}" stroke-width="{W}"/>')
    # 頭（丸角四角〜楕円）
    shape = d.get("shape", "normal")
    if shape == "long": hh2 = hh + 6
    else: hh2 = hh
    jaw = 18 if shape == "base" else 28
    s.append(f'<path d="M{cx-hw},{cy-6} Q{cx-hw},{cy-hh2} {cx},{cy-hh2} Q{cx+hw},{cy-hh2} {cx+hw},{cy-6} Q{cx+hw},{cy+hh2-jaw} {cx},{cy+hh2} Q{cx-hw},{cy+hh2-jaw} {cx-hw},{cy-6} Z" fill="{skin}" stroke="{LINE}" stroke-width="{W*1.3}"/>')
    s.append(f'<path d="M{cx+hw-12},{cy+2} Q{cx+hw-14},{cy+hh2-jaw} {cx+8},{cy+hh2-3} Q{cx+hw-2},{cy+hh2-jaw} {cx+hw-1},{cy} Z" fill="{skinS}"/>')
    # 耳
    s.append(f'<path d="M{cx-hw+1},{cy+2} q-10,4 0,16" fill="{skin}" stroke="{LINE}" stroke-width="{W}"/>')
    s.append(f'<path d="M{cx+hw-1},{cy+2} q10,4 0,16" fill="{skin}" stroke="{LINE}" stroke-width="{W}"/>')
    # 髪（塊）
    s.append(d["hair"](cx, cy, hw, hh2))
    # ほっぺ
    s.append(f'<ellipse cx="{cx-34}" cy="{cy+20}" rx="8" ry="4" fill="#f09a8a" opacity="0.55"/><ellipse cx="{cx+34}" cy="{cy+20}" rx="8" ry="4" fill="#f09a8a" opacity="0.55"/>')
    ex = 22; ey = cy + 4
    # 眉（角度で性格）
    a = d.get("brow", 0); bc = d.get("browc", d["hairc"])
    for sx in (-1, 1):
        x0 = cx + sx*ex - 9; x1 = cx + sx*ex + 9
        y0 = ey - 16 - (a if sx < 0 else -a) * 0.0
        if sx < 0: s.append(f'<path d="M{x0},{ey-16-a} L{x1},{ey-16+a}" stroke="{bc}" stroke-width="{W*1.6}" stroke-linecap="round"/>')
        else: s.append(f'<path d="M{x0},{ey-16+a} L{x1},{ey-16-a}" stroke="{bc}" stroke-width="{W*1.6}" stroke-linecap="round"/>')
    # 目
    for sx in (-1, 1):
        x = cx + sx*ex
        if d.get("eyes") == "f":
            s.append(f'<ellipse cx="{x}" cy="{ey}" rx="5" ry="7.5" fill="{LINE}"/><circle cx="{x+1.5}" cy="{ey-3}" r="2" fill="#fff"/>')
            s.append(f'<path d="M{x+sx*4},{ey-7} l{sx*5},-3" stroke="{LINE}" stroke-width="2"/>')
        elif d.get("eyes") == "narrow":
            s.append(f'<path d="M{x-6},{ey} L{x+6},{ey}" stroke="{LINE}" stroke-width="{W*1.2}" stroke-linecap="round"/>')
        else:
            s.append(f'<ellipse cx="{x}" cy="{ey}" rx="4" ry="5" fill="{LINE}"/>')
    if d.get("glasses"):
        for sx in (-1, 1):
            s.append(f'<rect x="{cx+sx*ex-12}" y="{ey-9}" width="24" height="17" rx="5" fill="none" stroke="{d["glasses"]}" stroke-width="{W*0.9}"/>')
        s.append(f'<path d="M{cx-10},{ey-2} L{cx+10},{ey-2}" stroke="{d["glasses"]}" stroke-width="{W*0.9}"/>')
    # 口
    m = d.get("mouth", "flat"); my = cy + 30
    if m == "flat": s.append(f'<path d="M{cx-8},{my} L{cx+8},{my}" stroke="{LINE}" stroke-width="{W}" stroke-linecap="round"/>')
    if m == "he": s.append(f'<path d="M{cx-9},{my+3} Q{cx},{my-4} {cx+9},{my+3}" stroke="{LINE}" stroke-width="{W}" fill="none" stroke-linecap="round"/>')
    if m == "smile": s.append(f'<path d="M{cx-9},{my-2} Q{cx},{my+7} {cx+9},{my-2}" stroke="{LINE}" stroke-width="{W}" fill="none" stroke-linecap="round"/>')
    if m == "open": s.append(f'<path d="M{cx-11},{my-3} Q{cx},{my+14} {cx+11},{my-3} Z" fill="#9a2a2a" stroke="{LINE}" stroke-width="{W}"/>')
    if m == "grit": s.append(f'<rect x="{cx-11}" y="{my-4}" width="22" height="9" rx="3" fill="#fff" stroke="{LINE}" stroke-width="{W}"/>')
    if d.get("mous"): s.append(f'<path d="M{cx-14},{my-6} Q{cx},{my-12} {cx+14},{my-6}" stroke="{d["mous"]}" stroke-width="{W*1.8}" fill="none" stroke-linecap="round"/>')
    if d.get("wrinkle"):
        s.append(f'<path d="M{cx-14},{cy-30} q14,-4 28,0" stroke="{skinS}" stroke-width="2.5" fill="none"/>')
    lab = d["label"]
    s.append(f'<text x="{cx}" y="{cy+162}" fill="#e5d7b0" font-size="14" text-anchor="middle" font-family="Hiragino Sans, sans-serif">{lab}</text>')
    return "\n".join(s)

# 髪の塊
def short(c):   # 短髪
    return lambda x, y, w, h: f'<path d="M{x-w-2},{y-2} Q{x-w-6},{y-h-12} {x},{y-h-10} Q{x+w+6},{y-h-12} {x+w+2},{y-2} L{x+w-6},{y-22} Q{x+12},{y-36} {x-8},{y-28} Q{x-30},{y-36} {x-w+6},{y-20} Z" fill="{c}" stroke="{LINE}" stroke-width="3.2"/><path d="M{x-6},{y-h-6} q6,10 2,18 M{x+22},{y-h-2} q2,10 -4,16" stroke="{LINE}" stroke-width="2" fill="none"/>'
def buzz(c):
    return lambda x, y, w, h: f'<path d="M{x-w},{y-10} Q{x-w-2},{y-h-6} {x},{y-h-6} Q{x+w+2},{y-h-6} {x+w},{y-10} Q{x},{y-30} {x-w},{y-10} Z" fill="{c}" stroke="{LINE}" stroke-width="3.2"/>'
def allback(c):
    return lambda x, y, w, h: f'<path d="M{x-w},{y-4} Q{x-w-6},{y-h-14} {x},{y-h-12} Q{x+w+6},{y-h-14} {x+w},{y-4} Q{x+w-8},{y-36} {x},{y-38} Q{x-w+8},{y-36} {x-w},{y-4} Z" fill="{c}" stroke="{LINE}" stroke-width="3.2"/><path d="M{x-24},{y-h-4} q20,-6 46,2 M{x-30},{y-h+8} q26,-6 58,2" stroke="{LINE}" stroke-width="2" fill="none"/>'
def side(c):
    return lambda x, y, w, h: f'<path d="M{x-w-2},{y-2} Q{x-w-6},{y-h-12} {x},{y-h-10} Q{x+w+6},{y-h-12} {x+w+2},{y-2} L{x+w-4},{y-26} Q{x-4},{y-30} {x-18},{y-h+4} Q{x-30},{y-30} {x-w+4},{y-24} Z" fill="{c}" stroke="{LINE}" stroke-width="3.2"/><path d="M{x-18},{y-h+4} q-2,-10 4,-14" stroke="{LINE}" stroke-width="2" fill="none"/>'
def bun(c):
    return lambda x, y, w, h: f'<circle cx="{x}" cy="{y-h-18}" r="20" fill="{c}" stroke="{LINE}" stroke-width="3.2"/>' + short(c)(x, y, w, h)
def wavy(c):
    return lambda x, y, w, h: f'<path d="M{x-w-4},{y+6} Q{x-w-8},{y-h-12} {x},{y-h-10} Q{x+w+8},{y-h-12} {x+w+4},{y+6} Q{x+w-8},{y-24} {x+16},{y-34} Q{x-10},{y-30} {x-30},{y-36} Q{x-w+4},{y-22} {x-w-4},{y+6} Z" fill="{c}" stroke="{LINE}" stroke-width="3.2"/>'
def kinpatsu(c):
    return lambda x, y, w, h: f'<path d="M{x-w-2},{y-4} L{x-w+2},{y-h-2} L{x-36},{y-h-4} L{x-28},{y-h-22} L{x-8},{y-h-8} L{x+6},{y-h-26} L{x+20},{y-h-8} L{x+42},{y-h-18} L{x+40},{y-h} L{x+w+2},{y-4} Q{x+20},{y-30} {x-w-2},{y-4} Z" fill="{c}" stroke="{LINE}" stroke-width="3.2"/>'

suit = dict(shirt="#f6f4ee", tie="tie")
P = [
  dict(label="大御所の審査員", hair=short("#ecebf0"), hairc="#ecebf0", browc="#cfccd6", brow=4, eyes="narrow", mouth="he", wrinkle=True, cloth="#2a2a30", clothS="#1c1c22", tiec="#1c1c22", **{k: v for k, v in suit.items() if k != "tie"}, tie="tie"),
  dict(label="上方の重鎮", hair=bun("#cfcbd6"), hairc="#cfcbd6", browc="#a8a2b0", brow=-2, eyes="f", mouth="smile", glasses="#7a6a5a", wrinkle=True, cloth="#b23a2a", clothS="#8a2a1e", kimono=True, shirt="#f2f0ea"),
  dict(label="最年少王者", hair=side("#2a2630"), hairc="#2a2630", brow=0, eyes="dot", mouth="flat", glasses="#1e1916", cloth="#8e929c", clothS="#6e727c", shirt="#2a2a30"),
  dict(label="熱血ツッコミ", hair=buzz("#2a2630"), hairc="#2a2630", brow=6, eyes="dot", mouth="grit", skin="#e8b88e", skinS="#d09a70", cloth="#2c447f", clothS="#1e3060", shirt="#f6f4ee"),
  dict(label="放送作家", hair=side("#3a3440"), hairc="#3a3440", brow=0, eyes="narrow", mouth="flat", glasses="#9096a0", cloth="#4a4a52", clothS="#36363e", tiec="#1e1916", **suit),
  dict(label="落語家", hair=allback("#e6e4ea"), hairc="#e6e4ea", browc="#c8c4ce", brow=-3, eyes="narrow", mouth="smile", mous="#e6e4ea", wrinkle=True, cloth="#6a7a8a", clothS="#55636f", kimono=True, shirt="#d8d4cc"),
  dict(label="司会業の女王", hair=wavy("#6a4030"), hairc="#6a4030", back=True, brow=2, eyes="f", mouth="flat", cloth="#9e2a2a", clothS="#7d221e", shirt="#1e1916"),
  dict(label="司会", hair=allback("#1e1a26"), hairc="#1e1a26", brow=1, eyes="dot", mouth="open", cloth="#1e1916", clothS="#0e0c0b", tiec="#1e1916", shirt="#f6f4ee", tie="bow"),
  dict(label="対戦相手・金髪", hair=kinpatsu("#f3d75a"), hairc="#c8a830", brow=5, eyes="dot", mouth="open", cloth="#d9b13a", clothS="#b8922a", shirt="#c0302a"),
  dict(label="対戦相手・眼鏡", hair=short("#1e1a26"), hairc="#1e1a26", brow=-3, eyes="dot", mouth="he", glasses="#1e1916", cloth="#2c447f", clothS="#1e3060", tiec="#1b2b55", **suit),
]
cells = []
for i, d in enumerate(P):
    col, row = i % 5, i // 5
    x0, y0 = col * 200, row * 260
    bg = "#3a2a22" if i < 8 else "#2a2238"
    cells.append(f'<g><rect x="{x0+6}" y="{y0+6}" width="188" height="248" rx="8" fill="{bg}"/><ellipse cx="{x0+100}" cy="{y0+60}" rx="80" ry="50" fill="#e5b842" opacity="0.08"/>' + face(x0 + 100, y0 + 96, d) + '</g>')
svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 520" width="1000" height="520"><rect width="1000" height="520" fill="#140e0c"/>' + "".join(cells) + "</svg>"
open(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "docs/face_sample_1202.svg"), "w").write(svg)
print("ok")
