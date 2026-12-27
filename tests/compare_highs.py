"""用独立求解器核对第一章发行包。只需本地的 Godot、Python 和 SciPy。

python3 tests/compare_highs.py build/linux/Windbell.pck
也可传入解压后的其他可信桌面包中的 Windbell.pck。
"""
import argparse
import json
import os
from pathlib import Path
import subprocess
import tempfile
import warnings

import numpy as np
import scipy
from scipy.optimize import Bounds, LinearConstraint, OptimizeWarning, linprog, milp

# 单独读出游戏中实际会显示的结果。求解端只使用原始物价、订货量与资源。
# 不把游戏算出的配方、乘车名单、基或影子价格作为求解器的输入。
OBSERVE = r'''
extends SceneTree
const Soda = preload("res://systems/bottler.gd")
const Tram = preload("res://systems/vouchers.gd")
const Shop = preload("res://systems/bakery.gd")

func _initialize():
    var data = {"oven":Shop.FAIRS, "guests":Tram.NAMES, "trams":[], "voyages":[]}
    for day in range(2, 7):
        var info = Tram.all(day)
        data.trams.append({"day":day, "rules":Tram.rules(day), "orders":Tram.asks(day),
            "fares":info.all, "peak":info.top, "by_size":info.by_size})
    for s in Soda.TRIPS:
        var base = Soda.solve(s)
        var trip = {"stock":Soda.STOCK[s], "prices":Soda.PRICES[s], "rows":[], "limits":[],
            "invoice":base.upper, "price":[base.price.x,base.price.y], "recipe":base.recipe}
        for k in base.columns:
            var edge = Soda.price_limits(base,k) if k<4 else Soda.supply_limits(base,k-4)
            trip.limits.append([k,edge.x if is_finite(edge.x) else null,edge.y if is_finite(edge.y) else null])
            var original = Soda.PRICES[s][k] if k<4 else Soda.STOCK[s][k-4]
            for at in range(101 if k<4 else 17):
                var f = Soda.what_if(base,k,at-original)
                trip.rows.append([k, f.at, f.blend, f.exact, f.predict, f.inside])
        data.voyages.append(trip)
    var out = FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
    out.store_string(JSON.stringify(data))
    out.close()
    quit()
'''


def observe(godot, pack):
    """Run a read-only GDScript against the supplied PCK in a disposable home."""
    engine = str(Path(godot).resolve()) if Path(godot).is_file() else godot
    pack = pack.resolve(strict=True)
    with tempfile.TemporaryDirectory(prefix="windbell-") as tmp:
        base = Path(tmp)
        script = base / "view.gd"
        report = base / "view.json"
        script.write_text(OBSERVE, encoding="utf-8")
        env = dict(os.environ, HOME=tmp, XDG_CONFIG_HOME=tmp, XDG_DATA_HOME=tmp, XDG_CACHE_HOME=tmp)
        result = subprocess.run([engine, "--headless", "--main-pack", str(pack), "--script",
                                 str(script), "--", str(report)], cwd=base, env=env,
                                capture_output=True, text=True, encoding="utf-8", errors="replace",
                                timeout=120)
        if result.returncode or "ERROR:" in result.stderr or not report.is_file():
            raise RuntimeError((result.stdout + result.stderr)[-1600:])
        print(result.stdout.splitlines()[0])
        return json.loads(report.read_text(encoding="utf-8"))


def check(test, *detail):
    if not test:
        raise ValueError(detail)


def linear(values, matrix, caps, lower=0):
    # HiGHS minimizes. Reverse the objective sign, also when reading marginals.
    answer = linprog(-np.asarray(values), A_ub=matrix, b_ub=caps,
                     bounds=(lower, None), method="highs-ds", options={"threads": 1})
    check(answer.success, answer.message)
    return -answer.fun, -answer.ineqlin.marginals, answer.x


def discrete(values, matrix, upper, lower, limit):
    objective = np.asarray(values)
    constraints = LinearConstraint(np.asarray(matrix), -np.inf, upper)
    answer = milp(-objective, integrality=1, bounds=Bounds(lower, limit),
                  constraints=constraints, options={"mip_rel_gap": 0., "threads": 1})
    check(answer.success and answer.mip_gap < 1e-9, answer.message)
    chosen = np.rint(answer.x).astype(int)
    check(np.allclose(chosen, answer.x) and abs(chosen @ objective + answer.fun) < 1e-6,
          answer.message, answer.x)
    return int(chosen @ objective), chosen


def bakery(fairs):
    # x 为杏派数，y 为甜卷数。第二次再加上各至少一只的约定。
    matrix = [[1, 1], [2, 1]]
    stock = [4, 6]
    for day, (label, pie, roll, _) in enumerate(fairs):
        prices = [pie, roll]
        lp, quote, _ = linear(prices, matrix, stock)
        ip, tray = discrete(prices, matrix, stock, 0, 4)
        check(lp == ip == [10, 8, 12, 12, 15][day], label, lp, ip)
        check(abs(quote @ stock - lp) < 1e-6, label, quote)
        print(label, "整盘", tray.tolist(), "最高", ip, "原料估价", quote.tolist())
    lp, _, _ = linear(prices, matrix, stock, 1)
    ip, _ = discrete(prices, matrix, stock, 1, 4)
    check(lp == 14.5 and ip == 14, lp, ip)
    print("长夏节给阿浦各留一只，连续最优", lp, "整盘最优", ip)


def car(t):
    """Columns run (外婆卷, 外婆派, 阿穗卷, 阿穗派, ...)."""
    supply, plain, fruit, share, buddy = t["rules"]
    person = np.repeat(np.eye(6, dtype=int), 2, axis=1)
    hill = person[:3].sum(axis=0)
    port = person[3:].sum(axis=0)
    seat = hill + port
    sweet = np.tile([1, 0], 6)
    tart = seat - sweet
    matrix = [*person, seat, sweet, tart, sweet + 2*tart, -hill, -port]
    caps = [1]*6 + [4, plain, fruit, supply, -1, -1]
    if share:
        matrix.append(share * (hill - port))
        caps.append(0)
    if buddy:
        matrix.append(person[5] - person[1])
        caps.append(0)
    orders = np.asarray(t["orders"]).ravel()
    eligible = (orders > 0).astype(int)
    matrix = np.array(matrix)
    caps = np.array(caps)
    # Vectorized membership on all 3^6 combinations, including the illegal ones.
    slips = np.indices((3,)*6).reshape(6, -1).T
    choices = (slips[:, :, None] == [1, 2]).reshape(-1, 12).astype(int)
    valid = np.all(choices <= eligible, axis=1) & np.all(choices @ matrix.T <= caps, axis=1)
    expected = {tuple(row): (int(x @ orders), int(x @ (sweet+2*tart)), int(x @ seat))
                for row, x in zip(slips[valid], choices[valid])}
    actual = {tuple(row): tuple(details) for row, *details in t["fares"]}
    check(expected == actual and len(actual) == len(t["fares"]), t["day"], len(expected))
    optimum = []
    for size in (2, 3, 4):
        rows = np.vstack([matrix, seat, -seat])
        b = np.append(caps, [size, -size])
        score, _ = discrete(orders, rows, b, 0, eligible)
        check(score == t["by_size"][size], t["day"], size, score)
        optimum.append(score)
    check(max(optimum) == t["peak"], t["day"], optimum)
    print(f"第 {t['day']} 天，合规名单 {len(actual)} 份，两到四人最多分别订", optimum)
    return matrix, caps, eligible, orders, person


def fellowship(day4, day5):
    # Two nights form one 24-variable binary program. Require the four original
    # passengers on the second night, then see what a full first night costs.
    a, u, allowed, demand, person = day4
    b, v, more, extra, _ = day5
    matrix = [*np.block([[a, np.zeros_like(a)], [np.zeros_like(b), b]])]
    cap = [*u, *v]
    for i in [0, 2, 3, 4]:
        matrix.append(np.r_[np.zeros(12), -person[i]])
        cap.append(-1)
    for full in (False, True):
        if full:
            matrix.append(np.r_[-np.ones(12), np.zeros(12)])
            cap.append(-4)
        score, plan = discrete(np.r_[demand, extra], matrix, cap, 0, np.r_[allowed, more])
        bags = 49 + score
        money = 24 + 12 + 15 + bags//4 - 49//4
        check((bags, money) == ((99, 63) if full else (100, 64)), bags, money)
        coupons = plan.reshape(2, 6, 2) @ [1, 2]
        print("首晚满座" if full else "首晚自由", coupons.tolist(), "累计", bags, "袋，钱匣", money)


def intervals(t, a, b, c, x, y):
    """不读游戏的基矩阵。把改价或库存本身当作变量，求有零对偶差额的区间。"""
    # c 以每一格收几分计算，b 的单位是 0.1 勺。区间两端最后都除以 10。
    seen = set()
    for k, low, high in t["limits"]:
        if k < 4:
            # 变量 (y₁, y₂, p)。单价换成 p 时，旧配方 x 仍然最优，当且仅当
            # 存在一组非负原料价，覆盖所有饮料，且整批原料价等于 x 的营业额。
            offset = c.copy()
            offset[k] = 0
            direction = np.eye(len(c))[k]
            lhs = np.column_stack((-a.T, direction))
            rhs = -offset
            equal = np.r_[b, -x[k]]
            value = offset @ x
            width = 3
        else:
            # 变量为所有饮料用量和一个库存量。沿用 y，找能兑现其估价的配方。
            offset = b.copy()
            offset[k-4] = 0
            direction = np.eye(2)[k-4]
            lhs = np.column_stack((a, -direction))
            rhs = offset
            equal = np.r_[c, -y[k-4]]
            value = offset @ y
            width = len(c) + 1
        for sign, limit in ((1, low), (-1, high)):
            goal = np.zeros(width)
            goal[-1] = sign
            result = linprog(goal, A_ub=lhs, b_ub=rhs, A_eq=[equal], b_eq=[value],
                             bounds=[(0, None)]*(width-1) + [(None, None)],
                             method="highs-ds", options={"threads": 1})
            if limit is None:
                check(result.status == 3, k, "应无界", result.message)
            else:
                check(result.success and abs(result.x[-1]/10 - limit) < 1e-5, k, limit, result.x)
            check((k, sign) not in seen, k)
            seen.add((k, sign))
    check(len(seen) == 2*(len(c)+len(b)), len(seen))
    return len(seen)


def simultaneous(trips):
    """第六船的两张价签单独调都可以，为什么一起调却该换配方？"""
    first, last = trips[-2:]
    before = np.array(first["prices"])
    after = np.array(last["prices"])
    changed = np.where(before != after)[0]
    check(list(changed) == [1, 2] and first["stock"] == last["stock"], "第七船")
    resources = np.array(first["stock"]) * 10
    recipes = np.array([[1, 1, 0, 2], [1, 0, 1, 1]])
    _, _, old_mix = linear(before, recipes, resources)
    for k in changed:
        alone = before.copy()
        alone[k] = after[k]
        best, _, _ = linear(alone, recipes, resources)
        check(abs(best - alone @ old_mix) < 1e-6, k, "单改时旧配方应仍最优")
    old_value = after @ old_mix
    new_value, _, _ = linear(after, recipes, resources)
    check(abs(new_value - old_value - 40) < 1e-6, "合并改价", old_value, new_value)
    print(f"两项售价一起改，旧配方 {old_value/100:g} 枚，新配方 {new_value/100:g} 枚。")


def soda(trips):
    # Capacity is in tenths of a scoop, decisions in tenths of a litre. Price
    # per step is in cents. Only the physical test rig moves in whole steps.
    total = 0
    ends = 0
    for voyage, t in enumerate(trips, 1):
        count = 3 if voyage == 1 else 4
        recipes = np.array([[1, 1, 0, 2], [1, 0, 1, 1]])[:, :count]
        old = np.array(t["prices"][:count])
        level = np.array(t["stock"]) * 10
        best, dual, mix0 = linear(old, recipes, level)
        ends += intervals(t, recipes, level, old, mix0, dual)
        check(np.allclose(mix0, t["recipe"][:count]), voyage, "基准最优配方")
        check(abs(best - t["invoice"]) < 1e-6 and np.allclose(10*dual, t["price"]),
              voyage, best, dual)
        tests = {(i, n) for i in [*range(count), 4, 5] for n in range(101 if i < 4 else 17)}
        hit = 0
        for i, n, mix, actual, predicted, inside in t["rows"]:
            tests.remove((i, n))
            prices, stock = old.copy(), level.copy()
            if i < 4:
                prices[i] = n
            else:
                stock[i-4] = n * 10
            value, _, _ = linear(prices, recipes, stock)
            witness = np.array(mix[:count])
            check(np.all(witness >= 0) and not any(mix[count:]) and np.all(recipes @ witness <= stock),
                  voyage, i, n, "配方不可行")
            check(prices @ witness == actual and abs(value - actual) < 1e-6,
                  voyage, i, n, actual, value)
            reference = (prices @ mix0 if i < 4 else stock @ dual)
            check(abs(reference - predicted) < 1e-6 and (abs(reference-value) < 1e-6) == inside,
                  voyage, i, n, "敏感区间", predicted, actual, reference)
            hit += int(inside)
            total += 1
        check(not tests, voyage, tests)
        print(f"第 {voyage} 船，{best/100:g} 枚，变动 {len(t['rows'])} 项，区间内 {hit} 项")
    check(total == 2965 and ends == 82, total, ends)
    simultaneous(trips)
    print(f"通过。已核对 {total} 个单项改价与变库存情景、{ends} 个区间端点、五天的烤盘和餐车，以及两晚的约定。")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pck", type=Path, help="解压后的第一章游戏包")
    parser.add_argument("--godot", default="godot", help="Godot 4.7.2 标准版命令")
    args = parser.parse_args()
    print("SciPy", scipy.__version__, "HiGHS")
    data = observe(args.godot, args.pck)
    check(len(data["oven"]) == len(data["trams"]) == 5 and len(data["voyages"]) == 7, "班次")
    check([t["day"] for t in data["trams"]] == list(range(2, 7)), "餐车日期")
    check(data["guests"] == ["外婆", "阿穗", "顾先生", "妈妈", "陶叔", "阿浦"], data["guests"])
    with warnings.catch_warnings():
        # SciPy passes the HiGHS thread limit on to the solver.
        for cls in [OptimizeWarning, RuntimeWarning]:
            warnings.filterwarnings("ignore", "Unrecognized options detected: .*threads", cls)
        bakery(data["oven"])
        cars = [car(t) for t in data["trams"]]
        fellowship(cars[2], cars[3])
        soda(data["voyages"])


if __name__ == "__main__":
    main()
