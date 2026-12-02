#!/usr/bin/env python3
"""顔と服の部品で人物を描く（手描きの絵柄・API 未使用・2026-12-02）。
face_style_research_1202_v0.md §3 の10行ルール：2頭身・大きな丸い頭・目は点・鼻なし・線は暗い1色で太さ一定・ベタ＋影1段。
使い方: python3 tools/face_kit.py  → docs/faces/judges.svg・docs/faces/rivals.svg
人物のデータは tools/face_people.py。"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

LINE = "#2b2020"; W = 3.2
SKIN = {"n": ("#f6d2b0", "#e6b48e"), "tan": ("#e2ad84", "#c98f66"), "pale": ("#fbe2cc", "#efc8a8")}
_uid = [0]

def darker(hexc, k=0.78):
    h = hexc.lstrip("#"); r, g, b = (int(h[i:i+2], 16) for i in (0, 2, 4))
    return "#%02x%02x%02x" % (int(r*k), int(g*k), int(b*k))

def P(d, fill, sw=W, extra=""):
    st = f' stroke="{LINE}" stroke-width="{sw}" stroke-linejoin="round"' if sw else ""
    return f'<path d="{d}" fill="{fill}"{st} {extra}/>'

# ---------- 服 ----------
def torso(cx, cy, p):
    """上半身。p: cloth, top(jacket|tshirt|hoodie|jersey|cardigan|kimono|shirt|blazer|sweat), shirt, tie(tie|bow|ribbon|None), tiec, vest, pattern(stripe|check|dots), patc, susp, chief, scarf"""
    s = []; bw = p.get("bw", 1.0)
    L, R, B = cx - 58*bw, cx + 58*bw, cy + 140
    top = p.get("top", "jacket"); c = p.get("cloth", "#2c447f"); cS = darker(c)
    shirt = p.get("shirt", "#f6f4ee")
    body = f"M{L},{B} Q{L+2},{cy+66} {cx},{cy+60} Q{R-2},{cy+66} {R},{B} Z"
    _uid[0] += 1; cid = f"t{_uid[0]}"
    s.append(f'<clipPath id="{cid}"><path d="{body}"/></clipPath>')
    base = shirt if top == "shirt" else c
    s.append(P(body, base, W))
    g = [f'<g clip-path="url(#{cid})">']
    pat = p.get("pattern"); pc = p.get("patc", darker(base, 0.6))
    if pat == "stripe":
        for i in range(-8, 9): g.append(f'<path d="M{cx+i*9},{cy+55} L{cx+i*9},{B}" stroke="{pc}" stroke-width="2"/>')
    if pat == "check":
        for i in range(-8, 9): g.append(f'<path d="M{cx+i*12},{cy+55} L{cx+i*12},{B}" stroke="{pc}" stroke-width="3" opacity="0.7"/>')
        for j in range(0, 8): g.append(f'<path d="M{L},{cy+66+j*12} L{R},{cy+66+j*12}" stroke="{pc}" stroke-width="3" opacity="0.7"/>')
    if pat == "aloha":
        for i in range(-3, 4):
            for j in range(0, 5):
                fx, fy = cx+i*18+(j%2)*9, cy+72+j*16
                g.append(f'<g fill="{pc}"><circle cx="{fx-3}" cy="{fy}" r="3.6"/><circle cx="{fx+3}" cy="{fy}" r="3.6"/><circle cx="{fx}" cy="{fy-3}" r="3.6"/><circle cx="{fx}" cy="{fy+3}" r="3.6"/></g><circle cx="{fx}" cy="{fy}" r="2" fill="#f3d75a"/>')
    if pat == "dots":
        for i in range(-4, 5):
            for j in range(0, 7): g.append(f'<circle cx="{cx+i*14+(j%2)*7}" cy="{cy+70+j*12}" r="3" fill="{pc}"/>')
    # 影（右側1段）
    g.append(f'<path d="M{cx+22*bw},{cy+62} Q{R-6},{cy+72} {R},{B} L{cx+30*bw},{B} Z" fill="{darker(base)}" opacity="0.55"/>')
    if top == "jersey":
        g.append(f'<path d="M{L+8},{cy+80} L{L+20},{B} M{R-8},{cy+80} L{R-20},{B}" stroke="{p.get("line","#ffffff")}" stroke-width="5"/>')
        g.append(f'<path d="M{cx},{cy+66} L{cx},{B}" stroke="{LINE}" stroke-width="2.5"/>')
    if top == "hoodie":
        g.append(f'<path d="M{cx-8},{cy+70} L{cx-10},{cy+100} M{cx+8},{cy+70} L{cx+10},{cy+100}" stroke="#f6f4ee" stroke-width="2.5"/>')
        g.append(f'<path d="M{cx-26},{cy+118} L{cx+26},{cy+118} L{cx+22},{B} L{cx-22},{B} Z" fill="{cS}" opacity="0.7"/>')
    if p.get("susp"):
        g.append(f'<path d="M{cx-26*bw},{cy+64} L{cx-24*bw},{B} M{cx+26*bw},{cy+64} L{cx+24*bw},{B}" stroke="{p["susp"]}" stroke-width="6"/>')
    g.append("</g>")
    s += g
    # 首元
    if top in ("jacket", "blazer", "cardigan"):
        inner = p.get("vest") or shirt
        s.append(P(f"M{cx-18},{cy+61} L{cx},{cy+100} L{cx+18},{cy+61} Z", inner, W*0.8))
        if p.get("vest"):
            s.append(P(f"M{cx-9},{cy+62} L{cx},{cy+80} L{cx+9},{cy+62} Z", shirt, 2))
        if top != "cardigan":   # えり
            s.append(P(f"M{cx-18},{cy+60} L{cx-6},{cy+104} L{cx-34},{cy+80} L{cx-26},{cy+64} Z", cS, 2.4))
            s.append(P(f"M{cx+18},{cy+60} L{cx+6},{cy+104} L{cx+34},{cy+80} L{cx+26},{cy+64} Z", cS, 2.4))
            s.append(P(f"M{cx-15},{cy+60} L{cx-3},{cy+70} L{cx-12},{cy+76} Z M{cx+15},{cy+60} L{cx+3},{cy+70} L{cx+12},{cy+76} Z", shirt, 1.8))
        else:
            for k in range(3): s.append(f'<circle cx="{cx+1}" cy="{cy+106+k*12}" r="2.6" fill="{LINE}"/>')
    elif top == "kimono":
        s.append(P(f"M{cx-20},{cy+60} L{cx+8},{cy+112} L{cx+20},{cy+60} Z", shirt, 2))
        s.append(f'<path d="M{cx-20},{cy+60} L{cx+8},{cy+112} M{cx+20},{cy+60} L{cx-2},{cy+92}" stroke="{LINE}" stroke-width="{W}" fill="none"/>')
        if p.get("hakama"):
            s.append(P(f"M{L+6},{cy+124} L{R-6},{cy+124} L{R},{B} L{L},{B} Z", p["hakama"], 2.2))
    elif top in ("tshirt", "sweat"):
        s.append(f'<path d="M{cx-16},{cy+61} Q{cx},{cy+74} {cx+16},{cy+61}" stroke="{LINE}" stroke-width="{W*0.8}" fill="{SKIN["n"][0]}"/>')
    elif top == "hoodie":
        s.append(P(f"M{cx-34},{cy+62} Q{cx},{cy+84} {cx+34},{cy+62} Q{cx},{cy+72} {cx-34},{cy+62} Z", cS, 2.2))
    elif top == "jersey":
        s.append(P(f"M{cx-14},{cy+60} L{cx},{cy+72} L{cx+14},{cy+60} L{cx+12},{cy+54} L{cx-12},{cy+54} Z", c, 2.2))
    elif top == "shirt":
        s.append(P(f"M{cx-16},{cy+60} L{cx-2},{cy+70} L{cx-10},{cy+76} Z", shirt, 2))
        s.append(P(f"M{cx+16},{cy+60} L{cx+2},{cy+70} L{cx+10},{cy+76} Z", shirt, 2))
        if p.get("vest"):
            s.append(P(f"M{cx-40*bw},{cy+70} L{cx-6},{cy+100} L{cx-8},{B} L{cx-44*bw},{B} Z", p["vest"], 2.2))
            s.append(P(f"M{cx+40*bw},{cy+70} L{cx+6},{cy+100} L{cx+8},{B} L{cx+44*bw},{B} Z", p["vest"], 2.2))
    t = p.get("tie"); tc = p.get("tiec", "#1b2b55")
    if t == "tie":
        s.append(P(f"M{cx-5},{cy+66} L{cx+5},{cy+66} L{cx+6},{cy+100} L{cx},{cy+108} L{cx-6},{cy+100} Z", tc, 2))
        if p.get("tiepat") == "stripe":
            s.append(f'<path d="M{cx-5},{cy+76} L{cx+5},{cy+72} M{cx-6},{cy+88} L{cx+6},{cy+84}" stroke="{p.get("tiepc","#f6f4ee")}" stroke-width="2.5"/>')
        if p.get("tiepat") == "check":
            s.append(f'<path d="M{cx-5},{cy+78} L{cx+5},{cy+78} M{cx-6},{cy+90} L{cx+6},{cy+90} M{cx},{cy+66} L{cx},{cy+106}" stroke="{p.get("tiepc","#f6f4ee")}" stroke-width="2"/>')
    if t == "bow":
        s.append(P(f"M{cx-15},{cy+61} L{cx},{cy+67} L{cx+15},{cy+61} L{cx+15},{cy+75} L{cx},{cy+69} L{cx-15},{cy+75} Z", tc, 2))
    if t == "ribbon":
        s.append(P(f"M{cx-12},{cy+64} L{cx},{cy+70} L{cx+12},{cy+64} L{cx+12},{cy+76} L{cx},{cy+71} L{cx-12},{cy+76} Z", tc, 2))
        s.append(P(f"M{cx-3},{cy+71} L{cx-8},{cy+90} L{cx-1},{cy+86} Z M{cx+3},{cy+71} L{cx+8},{cy+90} L{cx+1},{cy+86} Z", tc, 1.6))
    if p.get("leather"):
        s.append(f'<path d="M{cx-44*bw},{cy+84} Q{cx-40*bw},{cy+110} {cx-30*bw},{cy+130}" stroke="#ffffff" stroke-width="4" opacity="0.35" fill="none"/>')
    if p.get("emblem"):
        s.append(P(f"M{cx-46*bw},{cy+88} L{cx-32*bw},{cy+88} L{cx-32*bw},{cy+100} L{cx-39*bw},{cy+106} L{cx-46*bw},{cy+100} Z", p["emblem"], 1.8))
    if p.get("flower"):
        fx, fy = cx-40*bw, cy+92
        s.append("".join(f'<ellipse cx="{fx+7*__import__("math").cos(k*1.2566)}" cy="{fy+7*__import__("math").sin(k*1.2566)}" rx="5" ry="5" fill="{p["flower"]}" stroke="{LINE}" stroke-width="1.4"/>' for k in range(5)) + f'<circle cx="{fx}" cy="{fy}" r="4" fill="#6a3a18"/>')
    if p.get("print"):
        s.append(f'<circle cx="{cx}" cy="{cy+102}" r="11" fill="{p["print"]}" stroke="{LINE}" stroke-width="2"/>')
    if p.get("chief"):
        s.append(P(f"M{cx-46*bw},{cy+92} L{cx-34*bw},{cy+92} L{cx-40*bw},{cy+84} Z", "#f6f4ee", 1.6))
    if p.get("chain"):
        s.append(f'<path d="M{cx+20},{cy+104} Q{cx+30},{cy+116} {cx+42},{cy+104}" stroke="#c1a550" stroke-width="2.5" fill="none"/>')
    if p.get("scarf"):
        sc = p["scarf"]
        s.append(P(f"M{cx-34},{cy+54} Q{cx},{cy+72} {cx+34},{cy+54} L{cx+34},{cy+68} Q{cx},{cy+86} {cx-34},{cy+68} Z", sc, 2.2))
        s.append(P(f"M{cx+12},{cy+70} L{cx+24},{cy+70} L{cx+26},{cy+108} L{cx+14},{cy+108} Z", sc, 2.2))
    if p.get("apron"):
        s.append(P(f"M{L+10},{cy+120} L{R-10},{cy+120} L{R-8},{B} L{L+8},{B} Z", p["apron"], 2.2))
    return "\n".join(s)

# ---------- 髪 ----------
def hair_back(cx, cy, w, h, p):
    st = p.get("hair", "short"); c = p.get("hc", "#2a2630"); s = []
    if st in ("long", "wavy", "longmesh", "longm"):
        s.append(P(f"M{cx-w-6},{cy-10} Q{cx-w-12},{cy+72} {cx-w+4},{cy+84} L{cx+w-4},{cy+84} Q{cx+w+12},{cy+72} {cx+w+6},{cy-10} Z", c))
    if st == "bob":
        s.append(P(f"M{cx-w-8},{cy-8} Q{cx-w-10},{cy+40} {cx-w+2},{cy+46} L{cx+w-2},{cy+46} Q{cx+w+10},{cy+40} {cx+w+8},{cy-8} Z", c))
    if st == "okappa":
        s.append(P(f"M{cx-w-8},{cy-8} L{cx-w-6},{cy+34} L{cx+w+6},{cy+34} L{cx+w+8},{cy-8} Z", c))
    if st == "afro":
        s.append(f'<circle cx="{cx}" cy="{cy-24}" r="{w+12}" fill="{c}" stroke="{LINE}" stroke-width="{W}"/>')
    if st == "pony":
        s.append(P(f"M{cx+w-6},{cy-h+4} Q{cx+w+34},{cy-h+10} {cx+w+22},{cy+40} Q{cx+w+10},{cy+10} {cx+w-10},{cy-h+24} Z", c))
    if st == "twin":
        for sx in (-1, 1):
            s.append(P(f"M{cx+sx*(w-4)},{cy-h+10} Q{cx+sx*(w+40)},{cy-10} {cx+sx*(w+26)},{cy+56} Q{cx+sx*(w+12)},{cy+16} {cx+sx*(w-6)},{cy-h+30} Z", c))
    if st == "braid":
        for sx in (-1, 1):
            for k in range(4):
                s.append(f'<ellipse cx="{cx+sx*(w-6)}" cy="{cy+18+k*15}" rx="9" ry="9" fill="{c}" stroke="{LINE}" stroke-width="2.4"/>')
    if st == "bun":
        s.append(f'<circle cx="{cx}" cy="{cy-h-18}" r="20" fill="{c}" stroke="{LINE}" stroke-width="{W}"/>')
    return "\n".join(s)

def hair_front(cx, cy, w, h, p):
    st = p.get("hair", "short"); c = p.get("hc", "#2a2630"); x, y = cx, cy
    hl = darker(c, 0.7)
    if st in ("short", "bun", "boyish"):
        return P(f"M{x-w-2},{y-2} Q{x-w-6},{y-h-12} {x},{y-h-10} Q{x+w+6},{y-h-12} {x+w+2},{y-2} L{x+w-6},{y-22} Q{x+12},{y-36} {x-8},{y-28} Q{x-30},{y-36} {x-w+6},{y-20} Z", c) + \
               f'<path d="M{x-6},{y-h-6} q6,10 2,18 M{x+22},{y-h-2} q2,10 -4,16" stroke="{LINE}" stroke-width="2" fill="none"/>'
    if st == "buzz":
        return P(f"M{x-w},{y-10} Q{x-w-2},{y-h-6} {x},{y-h-6} Q{x+w+2},{y-h-6} {x+w},{y-10} Q{x},{y-30} {x-w},{y-10} Z", c)
    if st == "kaku":   # 角刈り
        return P(f"M{x-w},{y-8} Q{x-w},{y-h-4} {x-w+16},{y-h-6} L{x+w-16},{y-h-6} Q{x+w},{y-h-4} {x+w},{y-8} Q{x},{y-28} {x-w},{y-8} Z", c)
    if st == "allback":
        return P(f"M{x-w},{y-4} Q{x-w-6},{y-h-14} {x},{y-h-12} Q{x+w+6},{y-h-14} {x+w},{y-4} Q{x+w-8},{y-36} {x},{y-38} Q{x-w+8},{y-36} {x-w},{y-4} Z", c) + \
               f'<path d="M{x-24},{y-h-4} q20,-6 46,2 M{x-30},{y-h+8} q26,-6 58,2" stroke="{LINE}" stroke-width="2" fill="none"/>'
    if st == "side":   # 七三
        return P(f"M{x-w-2},{y-2} Q{x-w-6},{y-h-12} {x},{y-h-10} Q{x+w+6},{y-h-12} {x+w+2},{y-2} L{x+w-4},{y-26} Q{x-4},{y-30} {x-18},{y-h+4} Q{x-30},{y-30} {x-w+4},{y-24} Z", c) + \
               f'<path d="M{x-18},{y-h+4} q-2,-10 4,-14" stroke="{LINE}" stroke-width="2" fill="none"/>'
    if st == "mash":   # マッシュ（眉まで前髪）
        return P(f"M{x-w-6},{y+4} Q{x-w-8},{y-h-14} {x},{y-h-12} Q{x+w+8},{y-h-14} {x+w+6},{y+4} L{x+w-4},{y-14} L{x-w+4},{y-14} Z", c) + \
               f'<path d="M{x-20},{y-14} l2,-12 M{x+4},{y-14} l2,-12 M{x+28},{y-14} l-2,-12" stroke="{hl}" stroke-width="2.2"/>'
    if st == "kinpatsu":
        return P(f"M{x-w-2},{y-4} L{x-w+2},{y-h-2} L{x-36},{y-h-4} L{x-28},{y-h-22} L{x-8},{y-h-8} L{x+6},{y-h-26} L{x+20},{y-h-8} L{x+42},{y-h-18} L{x+40},{y-h} L{x+w+2},{y-4} Q{x+20},{y-30} {x-w-2},{y-4} Z", c)
    if st in ("perm", "afro"):
        r = 13; out = []
        for i, ox in enumerate(range(-int(w), int(w) + 1, 20)):
            oy = y - h - 2 + (abs(ox) * 0.35)
            out.append(f'<circle cx="{x+ox}" cy="{oy}" r="{r+ (4 if st=="afro" else 0)}" fill="{c}" stroke="{LINE}" stroke-width="2.6"/>')
        out.append(P(f"M{x-w},{y-8} Q{x},{y-34} {x+w},{y-8} Q{x+w},{y-h} {x},{y-h} Q{x-w},{y-h} {x-w},{y-8} Z", c, 0))
        return "".join(out)
    if st in ("long", "wavy", "longmesh"):
        f = P(f"M{x-w-4},{y+6} Q{x-w-8},{y-h-12} {x},{y-h-10} Q{x+w+8},{y-h-12} {x+w+4},{y+6} Q{x+w-8},{y-24} {x+16},{y-34} Q{x-10},{y-30} {x-30},{y-36} Q{x-w+4},{y-22} {x-w-4},{y+6} Z", c)
        if st == "longmesh":
            f += f'<path d="M{x+20},{y-h-6} Q{x+40},{y-30} {x+w+2},{y+4}" stroke="#f3d75a" stroke-width="7" fill="none"/>'
        return f
    if st in ("bob", "okappa", "twin", "braid", "pony"):
        return P(f"M{x-w-6},{y+2} Q{x-w-8},{y-h-14} {x},{y-h-12} Q{x+w+8},{y-h-14} {x+w+6},{y+2} L{x+w-2},{y-16} Q{x},{y-24} {x-w+2},{y-16} Z", c)
    if st == "thin":   # 薄毛（横だけ）
        return P(f"M{x-w-2},{y+2} Q{x-w-4},{y-24} {x-w+14},{y-34} L{x-w+10},{y-10} Z", c) + P(f"M{x+w+2},{y+2} Q{x+w+4},{y-24} {x+w-14},{y-34} L{x+w-10},{y-10} Z", c) + \
               f'<path d="M{x-14},{y-h+2} q14,-6 28,0" stroke="{c}" stroke-width="2.5" fill="none"/>'
    if st == "longm":   # 肩までの長髪（男）
        return P(f"M{x-w-4},{y+30} Q{x-w-10},{y-h-12} {x},{y-h-12} Q{x+w+10},{y-h-12} {x+w+4},{y+30} L{x+w-8},{y-6} Q{x+20},{y-30} {x},{y-34} Q{x-20},{y-30} {x-w+8},{y-6} Z", c)
    if st == "patsun":  # 前髪ぱっつん
        return P(f"M{x-w-6},{y+2} Q{x-w-8},{y-h-14} {x},{y-h-12} Q{x+w+8},{y-h-14} {x+w+6},{y+2} L{x+w-2},{y-12} L{x-w+2},{y-12} Z", c)
    if st == "spiky":
        return P(f"M{x-w-2},{y-4} L{x-w-10},{y-h+4} L{x-w+8},{y-h-6} L{x-30},{y-h-26} L{x-10},{y-h-10} L{x+4},{y-h-30} L{x+16},{y-h-10} L{x+36},{y-h-24} L{x+34},{y-h-4} L{x+w+10},{y-h+2} L{x+w+2},{y-4} Q{x+10},{y-26} {x-w-2},{y-4} Z", c)
    if st == "bald":
        return f'<path d="M{x-18},{y-h+10} q8,-6 18,-4" stroke="#ffffff" stroke-width="4" opacity="0.7" fill="none"/>'
    return ""

def hat(cx, cy, w, h, p):
    t = p.get("hat"); c = p.get("hatc", "#6a5a48")
    if t == "hunting":
        return P(f"M{cx-w-4},{cy-26} Q{cx-w},{cy-h-20} {cx},{cy-h-18} Q{cx+w},{cy-h-20} {cx+w+4},{cy-26} Z", c) + P(f"M{cx-30},{cy-26} L{cx+40},{cy-26} L{cx+30},{cy-14} L{cx-36},{cy-16} Z", darker(c))
    if t == "knit":
        return P(f"M{cx-w-4},{cy-22} Q{cx-w},{cy-h-26} {cx},{cy-h-24} Q{cx+w},{cy-h-26} {cx+w+4},{cy-22} Z", c) + P(f"M{cx-w-6},{cy-34} L{cx+w+6},{cy-34} L{cx+w+6},{cy-18} L{cx-w-6},{cy-18} Z", darker(c)) + \
               f'<circle cx="{cx}" cy="{cy-h-28}" r="10" fill="{c}" stroke="{LINE}" stroke-width="2.4"/>'
    return ""

# ---------- 顔 ----------
def person(cx, cy, p, scale=1.0, head_only=False):
    """1人。p の主な鍵: skin(n|tan|pale) build(normal|big|chubby|thin|small) hair hc brow(角度・正=険しい) eyes(dot|narrow|f|big|sleepy)
    mouth(flat|he|smile|open|grit|smirk|o) glasses(rect|round|sun|funky|small) gc beard(stubble|chin|full) mous earring wrinkle blush"""
    build = p.get("build", "normal")
    hwf = {"chubby": 1.12, "big": 1.06, "thin": 0.92, "small": 0.96}.get(build, 1.0)
    bw = {"chubby": 1.22, "big": 1.28, "thin": 0.84, "small": 0.9}.get(build, 1.0)
    p = dict(p); p["bw"] = bw
    s = [f'<g transform="translate({cx},{cy}) scale({scale}) translate({-cx},{-cy})">']
    sk, skS = SKIN[p.get("skin", "n")]
    face = p.get("face", "egg")   # 顔の形：egg（ふつう）・round（丸顔）・long（面長）・base（えら）・small（小顔）
    w, h = 62*hwf*{"round": 1.06, "long": 0.92, "small": 0.9}.get(face, 1.0), 56*{"long": 1.12, "round": 0.96, "small": 0.92}.get(face, 1.0)
    s.append(f'<g transform="translate({cx},{cy+6}) scale({1+(p.get("hv",1.18)-1)*0.5},{p.get("hv",1.18)}) translate({-cx},{-(cy+6)})">' + hair_back(cx, cy, w, h, p) + '</g>')
    if not head_only:   # 舞台の人形の頭に使う時は首から下を描かない
        s.append(torso(cx, cy, p))
        s.append(f'<rect x="{cx-14}" y="{cy+40}" width="28" height="22" fill="{sk}"/>')
    jaw = 18 if build in ("big",) else (34 if build == "chubby" else 28)
    jaw = {"round": 40, "base": 10, "long": 24}.get(face, jaw)
    s.append(P(f"M{cx-w},{cy-6} Q{cx-w},{cy-h} {cx},{cy-h} Q{cx+w},{cy-h} {cx+w},{cy-6} Q{cx+w},{cy+h-jaw} {cx},{cy+h} Q{cx-w},{cy+h-jaw} {cx-w},{cy-6} Z", sk, W*1.3))
    s.append(f'<path d="M{cx+w-12},{cy+2} Q{cx+w-14},{cy+h-jaw} {cx+8},{cy+h-3} Q{cx+w-2},{cy+h-jaw} {cx+w-1},{cy} Z" fill="{skS}"/>')
    if p.get("hair") not in ("long", "wavy", "longmesh", "bob", "okappa", "afro"):
        s.append(P(f"M{cx-w+1},{cy+2} q-10,4 0,16", sk) + P(f"M{cx+w-1},{cy+2} q10,4 0,16", sk))
    if p.get("earring"):
        s.append(f'<circle cx="{cx-w-2}" cy="{cy+22}" r="3.5" fill="#c1a550" stroke="{LINE}" stroke-width="1.5"/>')
    hv = p.get("hv", 1.18)   # 髪の量（事務所の宣材の傾向：髪のシルエットが一番効く）
    s.append(f'<g transform="translate({cx},{cy+6}) scale({1+(hv-1)*0.5},{hv}) translate({-cx},{-(cy+6)})">' + hair_front(cx, cy, w, h, p) + '</g>')
    if p.get("hair") not in ("bald", "thin", "buzz", "kaku", "perm", "afro", None) and not p.get("hat"):
        s.append(f'<path d="M{cx-w*0.55},{cy-h+2} Q{cx-w*0.2},{cy-h-8} {cx+w*0.15},{cy-h-6}" stroke="#ffffff" stroke-width="4" opacity="0.28" fill="none" stroke-linecap="round"/>')
    s.append(hat(cx, cy, w, h, p))
    if p.get("blush", True):
        s.append(f'<ellipse cx="{cx-34}" cy="{cy+20}" rx="8" ry="4" fill="#f09a8a" opacity="0.55"/><ellipse cx="{cx+34}" cy="{cy+20}" rx="8" ry="4" fill="#f09a8a" opacity="0.55"/>')
    ex, ey = 22, cy + 4
    a = p.get("brow", 0); bc = p.get("bc", darker(p.get("hc", "#2a2630"), 0.8)); bwid = W * (2.4 if p.get("thickbrow") else 1.6)
    if p.get("hair") != "mash" or p.get("showbrow"):
        s.append(f'<path d="M{cx-ex-9},{ey-16-a} L{cx-ex+9},{ey-16+a}" stroke="{bc}" stroke-width="{bwid}" stroke-linecap="round"/>')
        s.append(f'<path d="M{cx+ex-9},{ey-16+a} L{cx+ex+9},{ey-16-a}" stroke="{bc}" stroke-width="{bwid}" stroke-linecap="round"/>')
    e = p.get("eyes", "dot"); es = p.get("es", 1.0)
    for sx in (-1, 1):
        x = cx + sx*ex
        if e in ("white", "tare", "tsuri", "gyoro"):
            rx, ry = 7*es*(1.25 if e == "gyoro" else 1), 6.5*es*(1.25 if e == "gyoro" else 1)
            tilt = {"tare": -sx*12, "tsuri": sx*14}.get(e, 0)
            s.append(f'<g transform="rotate({tilt} {x} {ey})"><ellipse cx="{x}" cy="{ey}" rx="{rx}" ry="{ry}" fill="#ffffff" stroke="{LINE}" stroke-width="2.4"/>'
                     f'<circle cx="{x+sx*0.5}" cy="{ey+0.5}" r="{ry*0.62}" fill="{LINE}"/><circle cx="{x+1.8}" cy="{ey-1.8}" r="{ry*0.22}" fill="#fff"/>'
                     f'<path d="M{x-rx-1},{ey-ry*0.55} Q{x},{ey-ry-3} {x+rx+1},{ey-ry*0.55}" stroke="{LINE}" stroke-width="3.4" fill="none" stroke-linecap="round"/></g>')
            continue
        if e == "f":
            s.append(f'<ellipse cx="{x}" cy="{ey}" rx="5" ry="7.5" fill="{LINE}"/><circle cx="{x+1.5}" cy="{ey-3}" r="2" fill="#fff"/><path d="M{x+sx*4},{ey-7} l{sx*5},-3" stroke="{LINE}" stroke-width="2"/>')
        elif e == "narrow":
            s.append(f'<path d="M{x-6},{ey} L{x+6},{ey}" stroke="{LINE}" stroke-width="{W*1.2}" stroke-linecap="round"/>')
        elif e == "smile":
            s.append(f'<path d="M{x-6},{ey+2} Q{x},{ey-6} {x+6},{ey+2}" stroke="{LINE}" stroke-width="{W*1.1}" fill="none" stroke-linecap="round"/>')
        elif e == "sharp":
            s.append(P(f"M{x-7},{ey-2} L{x+7},{ey-4} L{x+4},{ey+3} L{x-5},{ey+3} Z", LINE, 0))
        elif e == "big":
            s.append(f'<ellipse cx="{x}" cy="{ey}" rx="5.5" ry="6.5" fill="{LINE}"/><circle cx="{x+1.5}" cy="{ey-2}" r="1.8" fill="#fff"/>')
        elif e == "sleepy":
            s.append(f'<path d="M{x-6},{ey-1} L{x+6},{ey-1}" stroke="{LINE}" stroke-width="2"/><path d="M{x-5},{ey} Q{x},{ey+5} {x+5},{ey}" fill="{LINE}"/>')
        else:
            s.append(f'<ellipse cx="{x}" cy="{ey}" rx="{4.8*es}" ry="{6.2*es}" fill="{LINE}"/><circle cx="{x+1.4*es}" cy="{ey-2*es}" r="{1.4*es}" fill="#fff"/>')
    g = p.get("glasses"); gc = p.get("gc", LINE)
    if g in ("rect", "small"):
        hw2, hh2 = (12, 8.5) if g == "rect" else (9, 6.5)
        for sx in (-1, 1): s.append(f'<rect x="{cx+sx*ex-hw2}" y="{ey-hh2}" width="{hw2*2}" height="{hh2*2}" rx="4" fill="none" stroke="{gc}" stroke-width="{W*0.9}"/>')
        s.append(f'<path d="M{cx-ex+hw2},{ey-2} L{cx+ex-hw2},{ey-2}" stroke="{gc}" stroke-width="{W*0.9}"/>')
    if g in ("round", "funky"):
        r = 11 if g == "round" else 13; sw = W*0.9 if g == "round" else W*1.8
        for sx in (-1, 1): s.append(f'<circle cx="{cx+sx*ex}" cy="{ey}" r="{r}" fill="none" stroke="{gc}" stroke-width="{sw}"/>')
        s.append(f'<path d="M{cx-ex+r},{ey-2} L{cx+ex-r},{ey-2}" stroke="{gc}" stroke-width="{sw}"/>')
    if g == "sun":
        for sx in (-1, 1): s.append(f'<ellipse cx="{cx+sx*ex}" cy="{ey}" rx="13" ry="10" fill="{gc}" stroke="{LINE}" stroke-width="{W*0.9}"/><ellipse cx="{cx+sx*ex-4}" cy="{ey-3}" rx="4" ry="2" fill="#fff" opacity="0.6"/>')
        s.append(f'<path d="M{cx-9},{ey-2} L{cx+9},{ey-2}" stroke="{LINE}" stroke-width="{W*0.9}"/>')
    m = p.get("mouth", "flat"); my = cy + 30
    if p.get("beard") == "stubble":
        for k in range(-3, 4): s.append(f'<circle cx="{cx+k*8}" cy="{cy+42 - abs(k)*2}" r="1.6" fill="{darker(sk,0.6)}"/>')
    if p.get("beard") == "chin":
        s.append(P(f"M{cx-14},{cy+42} Q{cx},{cy+64} {cx+14},{cy+42} Q{cx},{cy+50} {cx-14},{cy+42} Z", p.get("hc", "#2a2630"), 2))
    if p.get("beard") == "full":
        s.append(P(f"M{cx-w+6},{cy+10} Q{cx-w+10},{cy+h+4} {cx},{cy+h+8} Q{cx+w-10},{cy+h+4} {cx+w-6},{cy+10} Q{cx+30},{cy+40} {cx},{cy+40} Q{cx-30},{cy+40} {cx-w+6},{cy+10} Z", p.get("hc", "#2a2630"), 2))
    if m == "flat": s.append(f'<path d="M{cx-8},{my} L{cx+8},{my}" stroke="{LINE}" stroke-width="{W}" stroke-linecap="round"/>')
    if m == "he": s.append(f'<path d="M{cx-9},{my+3} Q{cx},{my-4} {cx+9},{my+3}" stroke="{LINE}" stroke-width="{W}" fill="none" stroke-linecap="round"/>')
    if m == "smile": s.append(f'<path d="M{cx-9},{my-2} Q{cx},{my+7} {cx+9},{my-2}" stroke="{LINE}" stroke-width="{W}" fill="none" stroke-linecap="round"/>')
    if m == "smirk": s.append(f'<path d="M{cx-8},{my+1} Q{cx+2},{my+4} {cx+10},{my-4}" stroke="{LINE}" stroke-width="{W}" fill="none" stroke-linecap="round"/>')
    if m == "open": s.append(P(f"M{cx-11},{my-3} Q{cx},{my+14} {cx+11},{my-3} Z", "#9a2a2a"))
    if m == "o": s.append(f'<ellipse cx="{cx}" cy="{my+1}" rx="5" ry="6" fill="#9a2a2a" stroke="{LINE}" stroke-width="{W*0.9}"/>')
    if m == "grit": s.append(f'<rect x="{cx-11}" y="{my-4}" width="22" height="9" rx="3" fill="#fff" stroke="{LINE}" stroke-width="{W}"/>')
    if p.get("mous"): s.append(f'<path d="M{cx-14},{my-6} Q{cx},{my-12} {cx+14},{my-6}" stroke="{p["mous"]}" stroke-width="{W*1.8}" fill="none" stroke-linecap="round"/>')
    if p.get("wrinkle"):
        s.append(f'<path d="M{cx-14},{cy-30} q14,-4 28,0" stroke="{skS}" stroke-width="2.5" fill="none"/>')
        s.append(f'<path d="M{cx-30},{cy+26} q4,6 10,6 M{cx+30},{cy+26} q-4,6 -10,6" stroke="{skS}" stroke-width="2" fill="none"/>')
    s.append("</g>")
    return "\n".join(s)

def sheet(cells, cols, cw, ch, title, path, pair=False):
    rows = (len(cells) + cols - 1) // cols
    W_, H_ = cols*cw, rows*ch
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W_} {H_}" width="{W_}" height="{H_}" font-family="Hiragino Sans, sans-serif"><rect width="{W_}" height="{H_}" fill="#140e0c"/>']
    for i, (label, people, bg) in enumerate(cells):
        x0, y0 = (i % cols)*cw, (i // cols)*ch
        out.append(f'<rect x="{x0+5}" y="{y0+5}" width="{cw-10}" height="{ch-10}" rx="8" fill="{bg}"/>')
        out.append(f'<ellipse cx="{x0+cw/2}" cy="{y0+50}" rx="{cw*0.42}" ry="46" fill="#e5b842" opacity="0.07"/>')
        n = len(people)
        for k, pp in enumerate(people):
            px = x0 + cw*(0.27 + 0.46*k) if n > 1 else x0 + cw/2
            out.append(person(px, y0 + (84 if n > 1 else 92), pp, scale=0.8 if n > 1 else 1.0))
        out.append(f'<text x="{x0+cw/2}" y="{y0+ch-14}" fill="#e5d7b0" font-size="15" text-anchor="middle">{label}</text>')
    out.append("</svg>")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, "w").write("\n".join(out))

if __name__ == "__main__":
    import face_people as fp
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    sheet([(n, [p], "#22303a") for n, p in fp.PLAYERS], 4, 210, 270, "主人公", os.path.join(root, "docs/faces/players.svg"))
    sheet([(n, [p], "#3a2a22") for n, p in fp.JUDGES], 4, 210, 270, "審査員と司会", os.path.join(root, "docs/faces/judges.svg"))
    sheet([(f"{i+1} {n}", [a, b], "#2e2432") for i, (n, a, b) in enumerate(fp.RIVALS)], 5, 360, 250, "対戦相手", os.path.join(root, "docs/faces/rivals.svg"))
    sheet([(n, [p], "#2a3028") for n, p in fp.EVENTS], 6, 210, 270, "出来事の人物", os.path.join(root, "docs/faces/events.svg"))
    print("ok", len(fp.JUDGES), len(fp.RIVALS), len(fp.EVENTS))
