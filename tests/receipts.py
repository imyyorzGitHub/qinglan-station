"""Verify the prices, solutions in the course notes and saved guest trips together.

No Godot import or third-party modules. Read the data tables (JSON-compatible
constants), but neither call the game's optimizers nor use its saved scores as
the reference. An affordable plan and a supporting raw-material valuation
certify a continuous maximum. Count the discrete cases separately.
"""
from fractions import Fraction as Q
from itertools import product, permutations
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / 'game'


def require(condition, *detail):
    if not condition:
        raise ValueError(detail)


def read_data(script, name):
    code = (GAME / 'systems' / f'{script}.gd').read_text(encoding='utf8')
    tag = re.search(r'(?m)^const ' + name + r'\s*=\s*', code)
    require(tag, script, name)
    return json.JSONDecoder().raw_decode(code[tag.end():])[0]


def read_rows(heading, expected):
    lines = (ROOT / 'docs' / '小镇与课程.md').read_text(encoding='utf8').splitlines()
    hit, = (i for i, s in enumerate(lines) if s.startswith('| ' + heading + ' |'))
    rows = []
    for line in lines[hit + 2:]:
        if not line.startswith('|'):
            break
        rows.append(tuple(field.strip() for field in line.strip('|').split('|')))
    require(len(rows) == expected, heading, len(rows), expected)
    return rows


def numbers(s):
    return tuple(Q(v.strip()) for v in s.replace('未开', '0').split('，'))


def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))


def certify(label, stock, recipes, prices, plan, value, quote):
    """Check both feasibility conditions and exact equality, including half coins."""
    require(min(*quote, *plan) >= 0, label, 'nonnegativity')
    for ingredients, available in zip(zip(*recipes), stock, strict=True):
        require(dot(ingredients, plan) <= available, label, 'overdrawn')
    for costs, price in zip(recipes, prices, strict=True):
        require(dot(costs, quote) >= price, label, 'underpriced input', costs)
    require(dot(stock, quote) == value == dot(prices, plan), label, 'unproved optimum')


def trays(fairs, passes):
    require((read_data('bakery', 'PIE'), read_data('bakery', 'ROLL')) == (0, 1), 'tray keys')
    possible = [(x, y) for x, y in product(range(5), repeat=2)
                if x + y <= 4 and 2*x + y <= 6]
    for (name, x, y, _), row in zip(fairs, read_rows('日子', 5), strict=True):
        label, tags, top, plans, valuation = row
        prices = x, y
        require(name == label and numbers(tags) == prices, label, tags)
        revenue = {plan: dot(plan, prices) for plan in possible}
        actual = max(revenue.values())
        winners = {plan for plan, z in revenue.items() if z == actual}
        printed = {tuple(map(int, p.strip('()').split(','))) for p in plans.split('、')}
        require(winners == printed and actual == int(top), label, winners, actual)
        for plan in winners:
            certify(label, (4, 6), [(1, 2), (1, 1)], prices, plan, actual, numbers(valuation))
        print(f'{label}  {actual} 枚  {sorted(winners)}')

    for name, expected in [('oneleft', 9), ('goodmorning', 10), ('shells', 8),
                           ('tongue', 10), ('solstice', 14)]:
        item = passes[name]
        prices = fairs[item['day'] - 1][1:3]
        plan = tuple(item['tray'].count(i) for i in (0, 1))
        require(sum(plan) == len(item['tray']) and plan in possible, name, plan)
        require(dot(plan, prices) == expected, name, 'inconsistent ticket')
    require(passes['shells']['tender'] == 8 and passes['tongue']['tender'] == 10,
            'money at the wharf')
    # A reservation on the last day asks for one whole piece of each kind.
    # At least one roll lowers the continuous bound by at least half a coin.
    prices = fairs[-1][1:3]
    require(max(dot(prices, p) for p in possible if min(p) >= 1) == 14, 'reservation')
    require(dot(prices, (Q('2.5'), 1)) == 6 * Q('2.5') - Q('0.5') == Q('14.5'),
            'fractional order')


def sale_lists(rules, demand, seats):
    supply, plain, fruit, majority, pair = rules
    for slips in product((0, 1, 2), repeat=len(demand)):
        if sum(slips) > supply or slips.count(1) > plain or slips.count(2) > fruit:
            continue
        hills = sum(bool(k) for k in slips[:3])
        port = sum(bool(k) for k in slips[3:])
        if not min(hills, port) or hills + port > seats:
            continue
        restricted = port if majority == 1 else hills
        if majority and 2*restricted < hills + port:
            continue
        if pair and slips[5] and not slips[1]:
            continue
        orders = [demand[i][k-1] for i, k in enumerate(slips) if k]
        if all(orders):
            yield slips, sum(orders)


def guests(assignments):
    return {i for i, k in enumerate(assignments) if k}


def trams(fairs, passes):
    runs = read_data('vouchers', 'RUNS')
    orders = read_data('vouchers', 'DEMAND')
    seats = read_data('vouchers', 'SEATS')
    unit = read_data('vouchers', 'COIN')
    require(len(runs) == len(orders) == 5 and seats == 4, 'car size')
    choices = []
    for day, row in enumerate(read_rows('班次', 5), 1):
        d = day % 5
        name, stock, pair, street, buddy, count, three, four = row
        r = runs[d]
        require(name.endswith(fairs[d][0]), 'calendar', name)
        require(len(orders[d]) == 6 and int(stock) == r[0] and numbers(pair) == tuple(r[1:3]),
                name, 'stock')
        require(r[3] in (-1, 0, 1), name, 'unknown rule')
        require(street == {1: '港口', 0: '无', -1: '山坡'}[r[3]]
                and buddy == ('是' if r[4] else '否'), name, 'commitments')
        options = dict(sale_lists(r, orders[d], seats))
        choices.append(options)
        best = [max(n for s, n in options.items() if len(guests(s)) == k) for k in (3, 4)]
        require([len(options), *best] == list(map(int, (count, three, four))), name, best)
        print(f'{name}  {len(options)} 份名单  三人 {best[0]} 袋  四人 {best[1]} 袋')
    a, b = choices[:2]
    require(a[(1, 0, 2, 1, 0, 1)] == 17, 'before moving the two tickets')
    first = tuple(passes['raincheck']['run_sheet'][0])
    old = tuple(passes['wingpost']['tickets'][2])
    new = tuple(passes['echo']['run_sheet'][0])
    require(tuple(passes['wingpost']['run_sheet'][0]) == first, 'previous morning')
    require(passes['wingpost']['vanes'] == sum(1 << i for i in guests(first)), 'initial colours')
    require(passes['echo']['vanes'] == 63, 'complete pinwheel')
    require(a[first] == 23 and b[old] == b[new] == 26, 'trial orders')
    require(sum(z == 26 for z in b.values()) == 3, 'tied solutions')
    require([i for i in range(6) if old[i] != new[i]] == [2, 4], 'one transfer')
    require(len(guests(first) | guests(old)) == 5, 'one missing colour')
    # Check every two-night combination, not just optimal single nights.
    scores = {(u, v): (a[u] + b[v], len(guests(u) | guests(v))) for u, v in product(a, b)}
    target = max(scores.values())
    require(target == (49, 6) and [p for p in scores if scores[p] == target] == [(first, new)],
            'two objectives', target)
    require(passes['echo']['bags'] == target[0] and divmod(target[0], unit) == (12, 1),
            'carry to the next day')
    print(f'{len(scores):,} 种两晚搭配。最多 49 袋，只有一种还能走遍六户。')
    summer(passes['echo'], choices[2], choices[3], fairs, orders[4], unit)


def summer(echo, market, feast, fairs, demand, unit):
    party = set(read_data('four_seats', 'ACTORS'))
    require(party == {0, 2, 3, 4}, 'original passengers')
    # Enumerate positions occupied by Lin, Gu, the captain and Tao. Use only
    # their spoken wishes. Compare with the unique cast at the ticket window.
    lit = [0]*5
    for l, g, m, t in permutations(range(1, 5)):
        lights = (l == 1, abs(l-g) == abs(m-g) == 1, abs(m-t) == 1, t == 4)
        lit[sum(lights)] += 1
        if all(lights):
            require((l, g, m, t) == (1, 2, 3, 4), 'seat order')
    require(lit == [6, 10, 7, 0, 1], 'brass lamps', lit)
    initial = echo['bags']
    require((echo['day'], initial, echo['tender']) == (4, 49, 24), 'before market')
    old = {b for b in feast if guests(b) == party}
    require(len(old) == 4 and max(feast[k] for k in old) == 27, 'promise')
    combos = {(a, b): initial + market[a] + feast[b] for a, b in product(market, feast)}
    wins = {key for key, total in combos.items() if total >= 100}
    planned = {(a, b) for a, b in wins if b in old}
    air = (0, 1, 0, 0, 2, 2)
    full = (0, 1, 1, 0, 2, 1)
    family = (1, 0, 2, 1, 2, 0)
    extra = (1, 2, 0, 0, 2, 2)
    require((len(combos), len(wins), len(planned)) == (7332, 34, 2), 'paired menus')
    require(planned == {(air, family), (air, (1, 0, 2, 2, 2, 0))}, 'two warm breakfasts')
    filled = {(p, q): n for (p, q), n in combos.items() if len(guests(p)) == 4}
    require(max(filled.values()) == 101 and max(v for (_, q), v in filled.items() if q in old) == 99,
            'seat or order')
    market_sales = 2*sum(fairs[3][1:3])
    feast_sales = 3*fairs[4][1]
    rows = read_rows('赶集日乘客', 3)
    for row, (p, q) in zip(rows, [(full, family), (air, family), (full, extra)]):
        early = initial + market[p]
        later = combos[p, q]
        middle = echo['tender'] + market_sales + early//unit - initial//unit
        final = middle + feast_sales + later//unit - early//unit
        require(middle == 42, 'first payout')
        require(row[0] == ('四人' if len(guests(p)) == 4 else '三人'), 'market riders')
        require(row[2] == ('约好的四人' if q in old else '自由邀请'), 'second night')
        require([int(row[i]) for i in [1, 3, 4, 5]] == [market[p], feast[q], later, final], row)
    # The same comparison can be played from five actual return tickets.
    # These PNGs were printed on the platform and on two delivery rounds.
    from return_ticket import unpack_ticket

    folder = ROOT / 'docs' / 'tickets'
    platform = unpack_ticket(folder / 'market.png')
    require(platform['ticket_photo'] and not platform['wheels'][3], 'platform photo')
    require(platform['day'] == 4 and platform['bags'] == initial and
            platform['tender'] == echo['tender'] and platform['breakfast'] == [4, list(air)],
            'signed at the station')
    for menu, names in [(full, ('four', 'first')), (air, ('three', 'second'))]:
        bags = initial
        cash = echo['tender']
        till = platform['earnings']
        outings = [(menu, market[menu], market_sales), (family, feast[family], feast_sales)]
        for day, (name, (order, amount, sales)) in enumerate(zip(names, outings), 5):
            receipt = unpack_ticket(folder / (name + '.png'))
            require(receipt['ticket_photo'] and receipt['wheels'][3], name, 'bike photo')
            require(receipt['run_sheet'] == [list(order), 0, False], name, 'unsent')
            require(receipt['breakfast'] == [day - 1, list(order)], name, 'last order')
            cash += sales + (bags + amount) // unit - bags // unit
            bags += amount
            till += sales
            require((receipt['day'], receipt['bags'], receipt['tender'], receipt['earnings']) ==
                    (day, bags, cash, till), name, 'morning settlement')
    print('5 张回程票与两趟车的名单、订单、累计袋数和贝币相符。')
    for first, second in planned:
        last = initial + market[first]
        for person, ticket in enumerate(second):
            if not ticket:
                continue
            batch = demand[person][ticket-1]
            if last < 100 <= last+batch:
                require((person, last+1, last+batch) == (4, 92, 100), 'paper cat')
            last += batch
        require(last == 100, 'all packed')
    print('24 种座次中只有 1 种点亮四盏灯。7,332 对名单中有 34 对达到一百袋，2 对还守住了约定。')



def drinks():
    stock = read_data('bottler', 'STOCK')
    prices = read_data('bottler', 'PRICES')
    recipes = [(1, 1), (1, 0), (0, 1), (2, 1)]
    for j, (entry, goods, tenths) in enumerate(zip(read_rows('船次', 7), stock, prices, strict=True)):
        name, supplies, tags, formula, income, quote = entry
        p = tuple(Q(v, 10) for v in tenths)
        plan = numbers(formula)
        require(tuple(goods) == numbers(supplies) and numbers(tags) == p, name, 'syrup')
        if j == 0:
            require(plan[-1] == 0 and tags.endswith('未开'), 'product not for sale')
        certify(name, goods, recipes, p, plan, Q(income), numbers(quote))
        print(f'{name}  配方收入和原料估值都是 {income} 枚')
    # Check the optional honey purchase *net* of cost. Keeping the old
    # resource price after the second jar would recommend buying too much.
    special = read_data('honey_market', 'FAIR')
    jars = read_data('honey_market', 'JARS')
    cost = Q(read_data('honey_market', 'COST'), 100)
    require(special == 2 and jars == 4 and cost == 2, 'honey purchase conditions')
    require(read_data('honey_market', 'BASE') == [40, 0, 0, 20], 'initial jugs')
    base = tuple(Q(v, 10) for v in prices[special])
    gains = []
    for extra in range(jars + 1):
        n = max(2-extra, 0)
        recipe = (8-2*n, 0, max(extra-2, 0), n)
        y = (Q('2.5'), Q('2.5')) if extra <= 2 else (Q('3.5'), Q('1.5'))
        top = dot(base, recipe)
        certify('花船', (8, 6+extra), recipes, base, recipe, top, y)
        gains.append(top - cost*extra)
    require(gains == [35, Q('35.5'), 36, Q('35.5'), 35], 'honey net', gains)


def jetty():
    """One photograph carries the entire quay, six invoices and the unsettled 9.6."""
    from return_ticket import unpack_ticket

    folder = ROOT / 'docs' / 'tickets'
    ticket = unpack_ticket(folder / 'jetty.png')
    require(ticket['day'] == 2 and ticket['home'] and ticket['ticket_photo'] and
            not ticket['wind_car'] and not ticket['wing'] and not ticket['wheels'], 'shore')
    prices = read_data('bottler', 'PRICES')
    stock = read_data('bottler', 'STOCK')
    size = read_data('bottler', 'CELLAR')
    repair = read_data('bakery', 'SERVICE_COST')
    costs = read_data('bakery', 'COSTS')
    decor = ticket['purchases']
    require(sorted(p[0] for p in decor) == [0, 0, 1, 2, 3, 4, 5, 6], 'two seats by the sea')
    require(all(p[4] == 0 and p[5] == costs[p[0]] for p in decor), 'paid in coins')
    spent = sum(costs[p[0]] for p in decor)
    require(spent == ticket['spent'] == 17 and repair == 8 and size == 1000, 'materials')
    invoices = []
    for k, row in enumerate(ticket['cellar']):
        a, b, d, n = row
        x, y = stock[k]
        require((a + b + 2*n, a + d + n) == (10*x, 10*y), 'unspent', k)
        invoices.append(dot(row, prices[k]))
    require(invoices == [2500, 3350, 3500, 3750, 3900, 3960], 'first six boats')
    start = sum(invoices)
    require(start // size - spent == ticket['tender'] == 3 and not ticket['earned'], 'till')
    require(ticket['cellar'][-1] == [0, 0, 30, 40], 'previous plan')
    # One estimate for each lever position. Compare the *printed* explanation too.
    lines = (folder / 'jetty.md').read_text(encoding='utf8').splitlines()
    top, = (i + 2 for i, l in enumerate(lines) if l.startswith('| 向右扳几回 |'))
    for u, l in enumerate(lines[top:top+5]):
        pos, keep, value, total, purse, _ = [p.strip() for p in l.strip('|').split('|')]
        v = dot([0, 20*u, 30+10*u, 40-10*u], prices[6])
        require(pos == ('不动' if not u else str(u)) and keep == f'{4-u} 升', 'valve', u)
        require(v == 100*Q(value) and start+v == 100*Q(total), 'invoice', u)
        require((start+v)//size-spent == int(purse) == 7+(u >= 2), 'payout', u)
    # All dials move in tenths. For each choice of N, A and B compute the
    # interval of D that both fits the tanks and brings the tram back.
    lemon, honey = (10*t for t in stock[6])
    counts = []
    feasible = 0
    for n in range(min(lemon//2, honey)+1):
        for a in range(min(lemon-2*n, honey-n)+1):
            high = honey-n-a
            for b in range(lemon-2*n-a+1):
                feasible += high+1
                gap = (repair+spent)*size - start - dot([a, b, 0, n], prices[6])
                low = max(0, -(-gap // prices[6][2]))
                counts.extend((a, b, d, n) for d in range(low, high+1))
    require(feasible == 1_921_386 and len(counts) == 55, 'including the empty board')
    require([q for q in counts if q[-1] >= 20] == [(0, 40, 50, 20)], 'two litres for Mum')
    require([q for q in counts if dot(q, prices[6]) == 4060] == [(0, 80, 70, 0)], 'largest bill')
    print('保留小院和前六张收据，55 种配方能装上风叶，其中 1 种还能留出两升双柠蜜。')


def main():
    fairs = read_data('bakery', 'FAIRS')
    archive = GAME / 'assets' / 'souvenirs' / 'excursions.field'
    passes = json.loads(archive.read_text(encoding='utf8'))
    trays(fairs, passes)
    trams(fairs, passes)
    drinks()
    jetty()
    print('四张表的数字与游戏数据相符，相关试乘票复核通过。')


if __name__ == '__main__':
    main()
