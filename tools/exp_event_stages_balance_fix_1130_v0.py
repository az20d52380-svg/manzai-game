#!/usr/bin/env python3
"""時期別イベントの釣り合い案 E1〜E4（docs/event_stages_measure_1130_v0.md §9）。既定値は変えず exp 内の上書きだけ。
usage: python3 exp_event_stages_balance_fix_1130_v0.py [n=300] [variants=all|カンマ区切り]
E1=新52本の能力(sense/idea/expr/chara)・相性の正の値×0.3／E2=同×0.5／E3=能力×0・相性の正の値×0.3／E4=E1＋中堅・ベテラン(6年目〜)の週の発生率を 0.12→0.09（若手は不変）。
手順は exp_event_stages_balance_cause_1130_v0.py と同じ（EVENTS_APP=True・ネタ込み・Pool(maxtasksperchild=1)・chunksize=1）。"""
import sys, copy
from multiprocessing import Pool
import sim_career as C
import exp_money_after_merge_v0 as M
import measure_band_reference_v1 as BR

ABIL = ("sense", "idea", "expr", "chara")
SCALE = {"E1": (0.3, 0.3), "E2": (0.5, 0.5), "E3": (0.0, 0.3), "E4": (0.3, 0.3),
         "F1": (0.15, 0.15), "F2": (0.2, 0.2), "F3": (0.0, 0.0)}   # (能力, 相性) の正の値の倍率
STAM = {"F2": 0.5}   # 体力の正の値の倍率
RATE9 = ("E4", "F1", "F2")   # 6年目以降の発生率 0.12→0.09

def patch(var):
    if var not in SCALE: return
    ka, kc = SCALE[var]
    ES = C._ES
    for k, sp in ES.STAGE_EVENTS.items():
        for ch in ("A", "B"):
            new = []
            for a, v in sp[ch]["eff"]:
                if v > 0 and a in ABIL: v *= ka
                elif v > 0 and a == "compat": v *= kc
                elif v > 0 and a == "stamina": v *= STAM.get(var, 1.0)
                new.append((a, v))
            sp[ch]["eff"] = new
    if var in RATE9:
        orig = C._app_week_event
        def w(s, year, week, stages, gp_alive):
            C.EVENT_RATE = 0.12 if year < C.ERA_MID_START else 0.09
            return orig(s, year, week, stages, gp_alive)
        C._app_week_event = w

def one(args):
    var, name, n = args
    C.APP_STAGES = (var != "BASE0")
    patch(var)
    rows = []
    orc = C.run_career
    def rc(*a, **k):
        r = orc(*a, **k)
        s = r[1]
        ap = s.__dict__.get("_app") if s is not None else None
        if ap is not None:
            rows.append((s.__dict__.get("_yr", 0), {y: len(v) for y, v in ap["by_year"].items()}))
        return r
    C.run_career = rc
    out = BR.one((True, True, name, n))[3]
    life = [0] * 16; cnt = [0] * 16
    for last, by in rows:
        for y in range(1, min(last, 15) + 1):
            life[y] += 1; cnt[y] += by.get(y, 0)
    per_year = [cnt[y] / life[y] if life[y] else float("nan") for y in range(1, 16)]
    return var, name, dict(win=out["win"], fin=out["fin"], ds=out["ds"]), per_year

def main():
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 300
    vs = ["BASE0", "BASE1", "E1", "E2", "E3", "E4"] if (len(sys.argv) < 3 or sys.argv[2] == "all") else sys.argv[2].split(",")
    with Pool(maxtasksperchild=1) as pool:
        res = pool.map(one, [(v, b, n) for v in vs for b in M.BOTS], chunksize=1)
    print(f"# n={n}/ボット")
    print("案|ボット|初優勝%|決勝%|解散%")
    for v, name, r, py in res:
        print(f"{v}|{M.SHORT[M.BOTS.index(name)]}|{r['win']:.1f}|{r['fin']:.1f}|{r['ds']:.1f}")
    print("\n案|平均初優勝%|平均決勝%|平均解散%")
    for v in vs:
        rs = [r for vv, _, r, _ in res if vv == v]
        print(f"{v}|{sum(r['win'] for r in rs)/len(rs):.1f}|{sum(r['fin'] for r in rs)/len(rs):.1f}|{sum(r['ds'] for r in rs)/len(rs):.1f}")
    print("\n年ごとの発生数（やり込み）")
    for v, name, r, py in res:
        if M.SHORT[M.BOTS.index(name)] == "やり込み":
            print(f"{v}|" + " ".join(f"{x:.2f}" for x in py))

if __name__ == "__main__":
    main()
