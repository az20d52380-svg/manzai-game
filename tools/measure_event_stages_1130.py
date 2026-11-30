#!/usr/bin/env python3
"""時期別イベントの実測（docs/event_stages_measure_1130_v0.md）。usage: python3 measure_event_stages_1130.py [n=300] [bots=all]
手順は band_reference_1019_v1 と同じ（measure_band_reference_v1.one＝M.one 全部入り・EVENTS_APP=True・ネタ込み・Pool(maxtasksperchild=1)・chunksize=1）。
変更前＝APP_STAGES=False（通算15回・25種・時期なし）／変更後＝APP_STAGES=True（年ごとの枠 4/3/3・52種を足し・時期の札）。
出力: 帯の指標（1年目決勝・初優勝年・10年優勝・決勝・解散・夜逃げ）＋年ごとの発生数（その年を生きたキャリア当たりの平均）＋連作の到達数。"""
import sys
from multiprocessing import Pool
import sim_career as C
import exp_money_after_merge_v0 as M
import measure_band_reference_v1 as BR

def one(args):
    stages, name, n = args
    C.APP_STAGES = bool(stages)
    rows = []   # (最終年, by_year, fired)
    orc = C.run_career
    def rc(*a, **k):
        r = orc(*a, **k)
        s = r[1]
        ap = s.__dict__.get("_app") if s is not None else None
        if ap is not None:
            rows.append((s.__dict__.get("_yr", 0), {y: len(v) for y, v in ap["by_year"].items()}, set(ap["fired"]), ap["counts"]))
        return r
    C.run_career = rc
    out = BR.one((True, True, name, n))[3]
    life = [0] * 16; cnt = [0] * 16
    for last, by, fired, _ in rows:
        for y in range(1, min(last, 15) + 1):
            life[y] += 1; cnt[y] += by.get(y, 0)
    per_year = [cnt[y] / life[y] if life[y] else float("nan") for y in range(1, 16)]
    reach = {k: sum(1 for r in rows if k in r[2]) for k in ("d1", "d4", "d8", "s1", "s3", "s6", "m1", "m9", "m10", "n1")}
    tot = sum(sum(r[1].values()) for r in rows) / max(1, len(rows))
    stage_tot = sum(sum(1 for k in r[2] if k in __import__("event_stages_data").STAGE_EVENTS) for r in rows) / max(1, len(rows))
    return stages, name, out, per_year, reach, tot, stage_tot, len(rows)

def main():
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 300
    bots = M.BOTS if (len(sys.argv) < 3 or sys.argv[2] == "all") else [M.BOTS[M.SHORT.index(x)] for x in sys.argv[2].split(",")]
    with Pool(maxtasksperchild=1) as pool:
        res = pool.map(one, [(st, b, n) for st in (False, True) for b in bots], chunksize=1)
    print(f"# n={n}/ボット・全部入り・ネタ込み・EVENTS_APP=True。変更前=APP_STAGES False／変更後=True")
    print("APP_STAGES|ボット|1年目決勝%|初優勝年中央|10年優勝%|決勝%|解散%|夜逃げ%|10年目所持金(n10)|1キャリア発火数|うち新規")
    for st, name, r, py, reach, tot, stt, nn in res:
        print(f"{st}|{M.SHORT[M.BOTS.index(name)]}|{r['y1fin']:.1f}|{r['wy']}|{r['win']:.1f}|{r['fin']:.1f}|{r['ds']:.1f}|{r['bk']:.1f}|"
              + "/".join(f"{x:.0f}" for x in r["y10"]) + f"({r['n10']})|{tot:.1f}|{stt:.1f}")
    print("\n# 年ごとの発生数（その年を生きたキャリア当たり・年1〜15）")
    for st, name, r, py, reach, tot, stt, nn in res:
        print(f"{st}|{M.SHORT[M.BOTS.index(name)]}|" + " ".join(f"{x:.2f}" for x in py))
    print("\n# 連作・入口の到達数（キャリア数に対する人数）")
    for st, name, r, py, reach, tot, stt, nn in res:
        if st: print(f"{M.SHORT[M.BOTS.index(name)]}|n={nn}|" + " ".join(f"{k}={v}" for k, v in reach.items()))

if __name__ == "__main__":
    main()
