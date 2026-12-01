#!/usr/bin/env python3
"""劇場の出番・営業・単独ライブ・ネタ番組（docs/work_late_design_1130_v0.md）の実測。
GameCore/Sources/GameCore/LateWork.swift（LateWorkTuning）の鏡像。正典 sim_career の乱数は動かさず、
アプリと同じく別の乱数（career 単位の random.Random）で抽選する。
usage: python3 exp_late_work_1130_v0.py [n=300] [variants=BASE,E,T,ALL]
BASE=変更前／E=営業の出やすさだけ／T=劇場（バトル＋出番＋営業）／ALL=T＋単独ライブ＋ネタ番組（プレイヤーが出番を使う想定）
手順は exp_event_stages_balance_g と同じ（measure_band_reference_v1.one を土台に S.install へ載せる）。"""
import sys, random
from multiprocessing import Pool
import sim_career as C
import balance_sim as B
import exp_money_after_merge_v0 as M
import exp_balance_snapshot_v0 as S
import measure_band_reference_v1 as BR

# --- LateWorkTuning の鏡像（Swift と同じ値） ---
BATTLE_INT = 8; YOUNG_LAST = 10; UPPER_FROM = 9; GOOD_NEEDED = 3; GOOD_AFTER_DEMOTE = 2
POL_W, AB_W, FAME_W = 0.40, 0.35, 0.15
GP_PER, GP_CAP, LUCK = 1.0, 4.0, 6.0
AUD1, AUD2 = 14.0, 24.0
GOOD_LINE, POOR_LINE, SWAP_LINE = 32.0, 22.0, 24.0
SLOT_R = dict(money=3000, fame=0.8, stam=-8.0, pol=1.5)
SLOT_U = dict(money=4000, fame=1.0, stam=-9.0, pol=1.7)
SLOT_H = dict(money=5000, fame=1.2, fameV=1.6, stam=-10.0, pol=2.0)
HL_FROM = 36; HL_MID, HL_TOP = 45.0, 70.0
HL_MONEY = [8000, 15000, 30000]; HL_FAME = [2.0, 3.0, 4.0]
EIGYO_BASE, EIGYO_FAME, EIGYO_RANK, EIGYO_YEAR, EIGYO_CAP = 0.02, 0.0006, [0.0, 0.005, 0.015, 0.02, 0.03], 0.0015, 0.10
SOLO_FROM, SOLO_PREP, SOLO_LAST = 6, 4, 40
SOLO_SHARE, SOLO_STAM, SOLO_POL = 0.3, -25.0, 1.5
FILL0, FILL_FAME, FILL_POL, SOLO_FAME = 0.30, 0.015, 0.005, 0.8
VENUES = [(0, 80, 20000, 2000), (25, 250, 80000, 2500), (45, 700, 250000, 3000), (65, 1500, 600000, 3500)]
TV_MIN_FAME, TV_FROM, TV_W, TV_CAP = 10.0, 40.0, 0.0015, 0.06
TV_MONEY, TV_FAME, TV_STAM, TV_POL = 160000, 3.0, -15.0, 1.0
KAN_FAME, KAN_MONEY, KAN_GAIN = 60.0, 400000, 6.0
import os
SOLO_FAME = float(os.environ.get('LW_SOLO_FAME', SOLO_FAME)); SOLO_POL = float(os.environ.get('LW_SOLO_POL', SOLO_POL)); SOLO_SHARE = float(os.environ.get('LW_SOLO_SHARE', SOLO_SHARE))
ABILITY_CAP = 120.0
POOR_MONEY = 200_000
SAFE_MONEY = 400_000   # プレイヤーが出番・ネタ番組・営業の見送りを選べる所持金の目安（これ未満なら稼ぎ優先で今まで通り）
EIGYO = dict(name="営業", income=280_000, fame=1, ability=None, stam=-20)

ST = dict(on=False, slot=False, solo=False, tv=False, career=0, year=1, lastgp=0)
STATS = dict(rank_year={}, slot=0, solo=0, tv=0, kan=0, eigyo=0, solo_profit=0, battles=0)

def top_pol(s, n=2):
    c = sorted((x["comp"] for x in getattr(s, "netas", [])), reverse=True)[:n]
    return sum(c) / len(c) if c else 0.0

def polish_best(s, gain):
    ns = getattr(s, "netas", [])
    if gain > 0 and ns:
        n = max(ns, key=lambda x: x["comp"]); n["comp"] = min(100.0, n["comp"] + gain)

def lw(s):
    d = s.__dict__.get("_lw")
    if d is None:
        d = s.__dict__["_lw"] = dict(rank=0, next=BATTLE_INT, vet=False, hl=None, good=0, join=None, plan=None, venue=0, prep=0, solo_done=None, kan=False)
    return d

def eigyo_chance(s, d, year):
    return min(EIGYO_CAP, EIGYO_BASE + s.fame * EIGYO_FAME + EIGYO_RANK[min(4, d["rank"])] + year * EIGYO_YEAR)

def fill(s, tier):
    mf = VENUES[tier][0]
    return min(1.0, max(0.1, FILL0 + (s.fame - mf) * FILL_FAME + (top_pol(s) - 50) * FILL_POL))

def solo_profit(s, tier):
    mf, cap, rent, price = VENUES[tier]
    aud = round(cap * fill(s, tier)); return aud, round(aud * price * SOLO_SHARE) - rent

def fame_raw(s, v): s.fame = max(0.0, min(100.0, s.fame + v))

def apply_eff(s, money, fame, stam, pol):
    s.money += money; fame_raw(s, fame); B.add(s, "stamina", stam); polish_best(s, pol); s._joint = True

def install_hooks(mode):
    ST.update(on=mode != "BASE", slot=mode in ("T", "ALL"), solo=mode in ("ALL", "S", "S0"), tv=mode in ("ALL", "V"), theater=mode in ("T", "ALL"))
    o_roll = B.roll_offer
    def roll(s, rng):
        o = o_roll(s, rng)
        if o is None and ST["on"]:
            d = lw(s)
            if ST["rng"].random() < eigyo_chance(s, d, ST["year"]):
                STATS["eigyo"] += 1
                return dict(EIGYO, inj=True)
        return o
    B.roll_offer = roll
    o_ry = C.run_year
    def ry(pol, s, year, rng, **kw):
        if year == 1:
            ST["career"] += 1; ST["rng"] = random.Random(7_000_003 * ST["career"] + 11); lw(s)
        ST["year"] = year
        if ST["on"] and not getattr(pol, "_lw_wrapped", False):
            oc = pol.choose
            def choose(s, week, offer, rng2, _oc=oc):
                return late_choose(_oc, s, week, offer, rng2)
            pol.choose = choose; pol._lw_wrapped = True
        r = o_ry(pol, s, year, rng, **kw)
        ST["lastgp"] = r[1]
        STATS["rank_year"].setdefault(year, [0, 0, 0, 0, 0]); STATS["rank_year"][year][lw(s)["rank"]] += 1
        if year == 1: pass
        return r
    C.run_year = ry

def late_choose(oc, s, week, offer, rng):
    d = lw(s); year = ST["year"]; g = ST["rng"]
    base = oc(s, week, offer, rng)
    if offer is not None and offer.get("inj") and base[0] == "offer":
        # 足した営業は、お金に余裕がある時は断って今まで通りの行動（稽古）を続ける＝稽古の週を奪わない想定
        alt = oc(s, week, None, rng)
        if alt[0] != "job" and s.money >= POOR_MONEY: base = alt
    if ST["theater"]:
        if year > YOUNG_LAST and d["rank"] in (2, 3):
            d["vet"] = d["rank"] == 3; d["rank"] = 4
        elif UPPER_FROM <= year <= YOUNG_LAST and d["rank"] == 2:
            d["rank"] = 3
    absw = (year - 1) * B.WEEKS + week
    if ST["theater"] and year <= YOUNG_LAST and d["rank"] < 4 and absw >= d["next"]:
        ab = (s.expr + s.chara) / 2 / ABILITY_CAP * 100
        gp = min(GP_CAP, ST["lastgp"] * GP_PER)
        base_sc = top_pol(s) * POL_W + ab * AB_W + s.fame * FAME_W + gp
        def roll(): return base_sc + (g.random() * 2 - 1) * LUCK
        sc = roll()
        STATS["battles"] += 1; STATS.setdefault("sc", {}).setdefault(year, []).append(sc)
        if d["rank"] == 0:
            STATS["aud"] = STATS.get("aud", 0) + 1
            if sc >= AUD1:
                sc2 = roll()
                if sc2 >= AUD2: d["rank"] = 1; d["pass_year"] = year
        elif d["rank"] == 1:
            if sc >= GOOD_LINE:
                d["good"] += 1
                if d["good"] >= GOOD_NEEDED: d["rank"] = 2; d["join"] = year; STATS.setdefault("join", []).append(year)
        else:
            if sc < SWAP_LINE: d["rank"] = 1; d["good"] = GOOD_AFTER_DEMOTE; STATS["demote"] = STATS.get("demote", 0) + 1
        d["next"] = absw + BATTLE_INT
    if d["plan"] is not None and d["plan"] < year: d["plan"] = None
    act = base[0]
    free_ok = s.stamina >= 40
    # 単独ライブ
    if ST["solo"] and d["plan"] == year and d["prep"] >= SOLO_PREP and free_ok:
        aud, prof = solo_profit(s, d["venue"]); fl = fill(s, d["venue"])
        apply_eff(s, prof, SOLO_FAME * (d["venue"] + 1) * (0.5 + fl), SOLO_STAM, SOLO_POL)
        d["plan"] = None; d["solo_done"] = year; STATS["solo"] += 1; STATS["solo_profit"] += prof
        return ("noop", None)
    if ST["solo"] and d["plan"] is None and d["solo_done"] != year and year >= SOLO_FROM and week <= SOLO_LAST \
            and len(getattr(s, "netas", [])) >= 2 and s.stamina >= 40 and s.money > 100000 and act in ("rest", "job"):
        tiers = [t for t in range(4) if s.fame >= VENUES[t][0] and solo_profit(s, t)[1] > 0]
        if tiers:
            d["plan"] = year; d["venue"] = max(tiers); d["prep"] = 0
            return ("noop", None)   # 決める週は打ち合わせだけ（アプリと同じ・何も動かない）
    if d["plan"] == year and act == "train" and d["prep"] < SOLO_PREP: d["prep"] += 1
    # ネタ番組
    if ST["tv"] and free_ok and act == "job" and s.money >= SAFE_MONEY and getattr(s, "netas", None) and s.fame >= TV_MIN_FAME:
        best = max(x["comp"] for x in s.netas)
        if g.random() < min(TV_CAP, max(0.0, (best - TV_FROM) * TV_W)):
            if (not d["kan"]) and s.fame >= KAN_FAME:
                d["kan"] = True; STATS["kan"] += 1; apply_eff(s, KAN_MONEY, KAN_GAIN, TV_STAM, TV_POL)
            else:
                apply_eff(s, TV_MONEY, TV_FAME, TV_STAM, TV_POL)
            STATS["tv"] += 1
            return ("noop", None)
    # 劇場の出番（休む・バイトの週に入れ替える）
    if ST["slot"] and d["rank"] >= 2 and act == "job" and s.stamina >= 45 and s.money >= SAFE_MONEY:
        if d["rank"] >= 4 and d["hl"] != year and week >= HL_FROM:
            i = 0 if s.fame < HL_MID else (1 if s.fame < HL_TOP else 2)
            apply_eff(s, HL_MONEY[i], HL_FAME[i], SLOT_H["stam"], SLOT_H["pol"]); d["hl"] = year
        elif d["rank"] == 3:
            apply_eff(s, SLOT_U["money"], SLOT_U["fame"], SLOT_U["stam"], SLOT_U["pol"])
        elif d["rank"] >= 4:
            apply_eff(s, SLOT_H["money"], SLOT_H["fameV"] if d["vet"] else SLOT_H["fame"], SLOT_H["stam"], SLOT_H["pol"])
        else:
            apply_eff(s, SLOT_R["money"], SLOT_R["fame"], SLOT_R["stam"], SLOT_R["pol"])
        STATS["slot"] += 1
        return ("noop", None)
    return base

def one(args):
    mode, name, n = args
    o_inst = S.install
    def inst(ne):
        o_inst(ne)
        install_hooks(mode)
    S.install = inst
    r = BR.one((True, True, name, n))[3]
    STATS["careers"] = ST["career"]
    return mode, name, r, STATS

def main():
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 300
    vs = sys.argv[2].split(",") if len(sys.argv) > 2 else ["BASE", "E", "T", "ALL"]
    # E＝営業だけ：ランクは常に0のまま出やすさ（知名度・年）だけ上がる
    with Pool(maxtasksperchild=1) as pool:
        res = pool.map(one, [(v, b, n) for v in vs for b in M.BOTS], chunksize=1)
    print(f"# n={n}/ボット（ネタ込み・EVENTS_APP=True）。所持金は万円 Q1/中央/Q3（10年目まで続いた人）")
    print("案|ボット|初優勝%|決勝%|解散%|夜逃げ%|1年目決勝%|10年目所持金(n10)|営業追加|出番|単独|ネタ番組|冠|単独の取り分合計(万)")
    for v, name, r, st in res:
        print(f"{v}|{M.SHORT[M.BOTS.index(name)]}|{r['win']:.1f}|{r['fin']:.1f}|{r['ds']:.1f}|{r['bk']:.1f}|{r['y1fin']:.1f}|"
              + "/".join(f"{x:.0f}" for x in r["y10"]) + f"({r['n10']})|{st['eigyo']}|{st['slot']}|{st['solo']}|{st['tv']}|{st['kan']}|{st['solo_profit']/10000:.0f}")
    print("\n案|平均初優勝%|平均決勝%|平均解散%|平均夜逃げ%")
    for v in vs:
        rs = [r for vv, _, r, _ in res if vv == v]
        print(f"{v}|{sum(r['win'] for r in rs)/len(rs):.1f}|{sum(r['fin'] for r in rs)/len(rs):.1f}|{sum(r['ds'] for r in rs)/len(rs):.1f}|{sum(r['bk'] for r in rs)/len(rs):.1f}")
    print("\n劇場バトルの点（年ごと・Q1/中央/Q3）：T")
    for v, name, r, st in res:
        if v == "T" and M.SHORT[M.BOTS.index(name)] in ("のんびり改", "やり込み"):
            print(M.SHORT[M.BOTS.index(name)] + "|" + " ".join(f"{y}:{sorted(x)[len(x)//4]:.0f}/{sorted(x)[len(x)//2]:.0f}/{sorted(x)[3*len(x)//4]:.0f}" for y, x in sorted(st.get("sc", {}).items())))
    print("\n若手劇場のメンバーになった年（キャリア全体に対する%・T の4ボット）")
    for v, name, r, st in res:
        if v == "T":
            j = st.get("join", []); c = max(1, st.get("careers", 1))
            print(M.SHORT[M.BOTS.index(name)] + "|" + " ".join(f"{y}年目:{100*j.count(y)/c:.0f}" for y in range(1, 11)) + f" 未入団:{100*(c-len(j))/c:.0f} 降格{st.get('demote',0)}回/{c}")
    print("\n劇場の段（年末・人数比 所属外/入門後/若手/上位/別の劇場）：T のやり込み")
    for v, name, r, st in res:
        if v == "T" and M.SHORT[M.BOTS.index(name)] == "やり込み":
            for y in sorted(st["rank_year"]):
                a = st["rank_year"][y]; t = max(1, sum(a))
                print(f"{y}年目|" + "/".join(f"{100*x/t:.0f}" for x in a) + f"(n={t})")

if __name__ == "__main__":
    main()
