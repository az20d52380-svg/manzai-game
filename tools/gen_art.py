#!/usr/bin/env python3
"""Gemini の絵のモデルで1枚ずつ描く（2026-12-02）。
使い方: python3 tools/gen_art.py <プロンプトのID> [枚数]
  プロンプトは docs/art_order_sheet_v1.md の ```prompt:<ID> ブロックから読む（共通の画風 ```prompt:STYLE を先頭に足す）。
  キーは環境変数 GEMINI_API_KEY（画面・ログに出さない）。モデルは GEMINI_IMAGE_MODEL（既定 gemini-3-pro-image-preview・Flash 系は使わない）。
  出力: art_out/<ID>_<n>.png（git に入れない。採用した1枚だけ Resources へ移す）。
"""
import base64, json, os, re, sys, urllib.request, urllib.error

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHEET = os.path.join(ROOT, "docs", "art_order_sheet_v1.md")
OUT = os.path.join(ROOT, "art_out")
MODEL = os.environ.get("GEMINI_IMAGE_MODEL", "gemini-3-pro-image")
# 予算（2026-12-02 オーナー「無料枠と購入した800円の範囲内」）。Pro の絵は無料枠が無い＝1枚 約$0.134≒21円で数える。
YEN_PER_IMAGE = 21
BUDGET_YEN = 700          # 800円のうち、文章の確認などに100円残す
LEDGER = os.path.join(ROOT, "art_out", "ledger.json")

def spent():
    try: return json.load(open(LEDGER))["images"]
    except Exception: return 0

def add_spent():
    os.makedirs(os.path.dirname(LEDGER), exist_ok=True)
    json.dump({"images": spent() + 1, "yen_est": (spent() + 1) * YEN_PER_IMAGE}, open(LEDGER, "w"))

def prompt(pid):
    text = open(SHEET, encoding="utf-8").read()
    rp = os.path.join(ROOT, "docs", "art_rival_prompts_1202.md")
    if os.path.exists(rp): text += "\n" + open(rp, encoding="utf-8").read()
    blocks = dict(re.findall(r"```prompt:(\w+)\n(.*?)```", text, re.S))
    if pid not in blocks: sys.exit(f"プロンプト {pid} が無い（あるもの: {', '.join(blocks)}）")
    # 顔（審査員・対戦相手）は和風フラットの共通画風を使わない＝ID が FACES_ で始まる物は STYLE を足さない
    style = "" if pid.startswith("FACES_") else blocks.get("STYLE", "")
    return (style + "\n" + blocks[pid]).strip()

def draw(pid, n):
    if "flash" in MODEL.lower(): sys.exit("Flash 系は使わない決まり")
    if (spent() + 1) * YEN_PER_IMAGE > BUDGET_YEN:
        sys.exit(f"予算の上限（{BUDGET_YEN}円）に達した：これまで {spent()} 枚・約{spent()*YEN_PER_IMAGE}円")
    key = os.environ.get("GEMINI_API_KEY") or sys.exit("GEMINI_API_KEY が無い")
    parts = [{"text": prompt(pid)}]
    ref = os.environ.get("ART_REF")   # 参考の絵（絵柄をそろえる用・PNG）
    if ref: parts.insert(0, {"inlineData": {"mimeType": "image/png", "data": base64.b64encode(open(ref, "rb").read()).decode()}})
    body = {"contents": [{"role": "user", "parts": parts}],
            "generationConfig": {"responseModalities": ["IMAGE"]}}
    req = urllib.request.Request(
        f"https://generativelanguage.googleapis.com/v1beta/models/{MODEL}:generateContent",
        data=json.dumps(body).encode(), headers={"Content-Type": "application/json", "x-goog-api-key": key})
    try:
        d = json.load(urllib.request.urlopen(req, timeout=180))
    except urllib.error.HTTPError as e:
        msg = json.loads(e.read() or b"{}").get("error", {}).get("message", "")
        sys.exit(f"失敗 {e.code}: {msg[:200]}")
    os.makedirs(OUT, exist_ok=True)
    for c in d.get("candidates", []):
        for p in c.get("content", {}).get("parts", []):
            if "inlineData" in p:
                path = os.path.join(OUT, f"{pid}_{n}.png")
                open(path, "wb").write(base64.b64decode(p["inlineData"]["data"]))
                add_spent()
                return path
    sys.exit("絵が返らなかった: " + json.dumps(d)[:300])

if __name__ == "__main__":
    pid = sys.argv[1]; k = int(sys.argv[2]) if len(sys.argv) > 2 else 1
    for i in range(1, k + 1): print(draw(pid, i))
