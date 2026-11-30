#!/usr/bin/env python3
"""時期別イベントの釣り合い案の実測（docs/event_stages_measure_1130_v0.md §6）。本体の既定値は変えない＝exp 内で STAGE_EVENTS の効果を上書きするだけ。
usage: python3 exp_event_stages_balance_1130_v0.py [n=300] [variants=all|カンマ区切り]
手順は measure_event_stages_1130.py と同じ（EVENTS_APP=True・ネタ込み・全部入り・Pool(maxtasksperchild=1)・chunksize=1）。
案: BASE0=変更前(APP_STAGES=False)／BASE1=変更後そのまま／A5・A3=新52本の効果を一律×0.5・×0.3／B5・B3=新規の「伸び(正の値)」のうち
能力(sense/idea/expr/chara)・知名度・メンタルだけ×0.5・×0.3（相性・体力・お金・負の値は残す）／C=A5＋6年目以降の枠を年2回／D5・D3=新規のうち era が mid・veteran だけ×0.5・×0.3（若手は不変）。"""
import sys, copy
from multiprocessing import Pool
import sim_career as C
import exp_money_after_merge_v0 as M
import measure_band_reference_v1 as BR

ABIL = ("sense", "idea", "expr", "chara", "fame", "mental")

def scale(eff, f, pos_only=False, keys=None):
    out = []
    for k, v in eff:
        if (keys is None or k in keys) and not (pos_only and v <= 0):
            v = v * f
            if k == "money":
                v = float(int(v))
        out.append((k, v))
    return out

def patch(var):
    ES = C._ES
    orig = copy.deepcopy(ES.STAGE_EVENTS)
    f = {"A5": .5, "A3": .3, "B5": .5, "B3": .3, "C": .5, "D5": .5, "D3": .3}.get(var)
    if f is None:
        return
    for k, sp in ES.STAGE_EVENTS.items():
        for ch in ("A", "B"):
            if var in ("A5", "A3", "C"):
                sp[ch]["eff"] = scale(orig[k][ch]["eff"], f)
            elif var in ("B5", "B3"):
                sp[ch]["eff"] = scale(orig[k][ch]["eff"], f, keys=ABIL, pos_only=True)
            elif var in ("D5", "D3") and sp["era"] in ("mid", "veteran"):
                sp[ch]["eff"] = scale(orig[k][ch]["eff"], f)
    if var == "C":
        C.APP_EVENT_CAP_MID = 2
        C.APP_EVENT_CAP_VETERAN = 2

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
    life = [0] * 16
    cnt = [0] * 16
    for last, by in rows:
        for y in range(1, min(last, 15) + 1):
            life[y] += 1
            cnt[y] += by.get(y, 0)
    per_year = [cnt[y] / life[y] if life[y] else float("nan") for y in range(1, 16)]
    return var, name, dict(win=out["win"], fin=out["fin"], ds=out["ds"], bk=out["bk"], wy=out["wy"], y10=[round(x) for x in out["y10"]]), per_year, len(rows)

VARS = ["BASE0", "BASE1", "A5", "A3", "B5", "B3", "C", "D5", "D3"]

def main():
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 300
    vs = VARS if (len(sys.argv) < 3 or sys.argv[2] == "all") else sys.argv[2].split(",")
    with Pool(maxtasksperchild=1) as pool:
        res = pool.map(one, [(v, b, n) for v in vs for b in M.BOTS], chunksize=1)
    print(f"# n={n}/ボット")
    print("案|ボット|初優勝%|決勝%|解散%|夜逃げ%|初優勝年中央|10年目所持金中央")
    for v, name, r, py, nn in res:
        print(f"{v}|{M.SHORT[M.BOTS.index(name)]}|{r['win']:.1f}|{r['fin']:.1f}|{r['ds']:.1f}|{r['bk']:.1f}|{r['wy']}|{r['y10'][1]}")
    print("\n案|平均初優勝%|平均決勝%|平均解散%")
    for v in vs:
        rs = [r for vv, _, r, _, _ in res if vv == v]
        print(f"{v}|{sum(r['win'] for r in rs)/len(rs):.1f}|{sum(r['fin'] for r in rs)/len(rs):.1f}|{sum(r['ds'] for r in rs)/len(rs):.1f}")
    print("\n年ごとの発生数（やり込み）")
    for v, name, r, py, nn in res:
        if M.SHORT[M.BOTS.index(name)] == "やり込み":
            print(f"{v}|" + " ".join(f"{x:.2f}" for x in py))

if __name__ == "__main__":
    main()
