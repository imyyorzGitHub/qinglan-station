"""A player-view test of only the bytes in Windbell.zip, offline after load.
Use the installed browser's real clock, WebGL and touch events. No test hook.
"""
import argparse
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.parse import urlsplit
from zipfile import ZipFile

from archive import inspect_bundle
from homecoming import check_day_text
from mobile_page import browser, mobile


def exercise(client,url,out,through,route,rotate,size,standalone=False):
    errors,requests,actions=[],[],[]
    # The short bake is also our independent-player route. No skip, advance,
    # notebook, list, map or consultation until we see the consequence.
    uninterrupted=through and route=="wave"
    p=mobile(client,size,errors=errors)
    p.set_default_timeout(110000)
    p.on("request",lambda r:requests.append(r.url))
    hud=p.locator("#hud")
    if out:out.mkdir(parents=True,exist_ok=True)

    def mode(key,timeout=110000):
        p.locator("#hud.mode-"+key).wait_for(state="attached",timeout=timeout)

    def see(text,timeout=110000):
        p.wait_for_function("t=>document.getElementById('hud').innerText.includes(t)",arg=text,timeout=timeout)

    def tap(keys):
        for key in keys.split():
            loc=p.locator(f'button[data-id="{key}"]').last
            loc.wait_for(state="visible")
            loc.tap()
            actions.append(key)
            assert not errors,errors

    def shot(label):
        text=hud.inner_text().replace("\n"," ")
        print(label,text[:75],flush=True)
        check_day_text(text)
        assert "获取更多" not in text
        if out:p.screenshot(path=out/(label+".png"))

    def speak(last):
        mode("chat")
        if uninterrupted:
            see(last,timeout=300000)
        else:
            tap("skip")
            see(last);tap("next")

    def pilot():
        mode("pilot")
        see("遇礁")
        shot("11-approach")
        tap("signal")
        see("挡住")
        # Use only visible touch targets. The two parallel cables are
        # perpendicular to the centreline between their gold buoys.
        def centre(i):
            el=p.locator('button[data-id="buoy'+str(i)+'"]')
            box=el.bounding_box()
            return (box["x"]+.5*box["width"],box["y"]+.5*box["height"])
        a,b=centre(0),centre(1)
        k=.39 if rotate or size[0]>size[1] else .49
        dx,dy=(a[1]-b[1])*k,(b[0]-a[0])*k
        for i,(x,y) in enumerate([a,b]):
            sign=1-2*i
            p.touchscreen.tap(x+sign*dx,y+sign*dy)
            p.wait_for_function("""([i,x,y])=>{
                const r=document.getElementById("buoy-"+i).getBoundingClientRect();
                return Math.hypot(r.left+.5*r.width-x,r.top+.5*r.height-y)>5;
            }""",arg=[i,x,y],timeout=14000)
        see("可通航",timeout=16000)
        shot("11-safe")
        tap("signal")
        see("起锚")
        mode("returning")
        if uninterrupted:
            see("汽笛声从港里传来了")
            shot("11-fog")
            see("小满——");see("妈妈！")
        else:tap("skip")
        speak("牵手回家")
        mode("handinhand")
        see("今天长高了")
        shot("12-walk")
        mode("candles",timeout=130000)
        see("一起吹蜡烛");shot("12-candles")
        tap("wick-0 wick-1 wick-2 wick-3 wick-4")
        mode("homeward",timeout=100000)
        see("十岁生日快乐")
        see({"bell":"金帆船","silk":"留着一枚贝币","wave":"十根蜡烛"}[route])
        shot("13-home")

    def post():
        # Only the invitation and quotes the player can see. Never look at
        # the save, game clock or contents of the JavaScript heap.
        mode("paperboat")
        see("港口共募")
        shot("20-paper")
        tap("turn")
        mode("cargo",timeout=350000)
        shot("21-crane")
        tap("scope-1")
        mode("glass")
        see("换成外岛");shot("22-sight")
        tap("choose bid-now stamp-bid")
        mode("lostbid")
        see("戏班")
        if route!="silk":see("十四枚")
        shot("23-theatre")
        tap("revise")
        mode("cargo")
        rolls=p.locator('button[aria-label*="甜卷匣"]')
        sweets=p.locator('button[aria-label*="杏派匣"]')
        assert rolls.count() in (2,3)
        def count_freight(kind,n):
            p.wait_for_function("""([s,n])=>[...document.querySelectorAll('#hud button[aria-label]')]
                .filter(b=>b.getAttribute('aria-label').includes(s)).length===n""",arg=[kind,n])
        for i in range(rolls.count()-1,-1,-1):
            tap(rolls.first.get_attribute("data-id"))
            count_freight("甜卷匣",i)
        for i in range(sweets.count()+1,4):
            tap("lift-2");count_freight("杏派匣",i)
        assert sweets.count()==3
        tap("bid-now");see("15 枚");shot("24-rebid")
        tap("stamp-bid");mode("farewell")
        see("留把椅子");shot("25-shipping")
        mode("moonrise",timeout=250000)
        see("点了灯")
        shot("30-window")
        see("捎上戏单",timeout=210000);shot("30-guest")
        mode("ribbons")
        tap("hear-0")
        see("18 丈");shot("31-first-wish")
        tap("answer hear-1")
        see("6 丈")
        tap("answer")
        tap("wind-0 "*9)
        see("18 丈");shot("32-reels")
        tap("cast launch")
        mode("nightpost")
        tap("pilot")
        see("小徒弟们",timeout=250000)
        shot("33-blue")
        tap("pilot")
        mode("longtable")
        see("运筹手账")
        shot("34-guests")
        tap("replies")
        see("失约");see("守约");shot("35-promise")
        tap("cart");mode("oldcart")
        see("轮子");shot("36-cart")
        tap("leave try-sky tie")
        tap("wind-1 "*6)
        tap("hear-0 answer cast launch")
        mode("nightpost")
        tap("pilot");see("借下一阵风")
        tap("pilot")
        see("风车开花",timeout=250000);shot("37-gold")
        tap("pilot");mode("longtable");see("运筹手账")
        tap("album");see("多重最优");shot("38-mornings")
        tap("distance photo-2 album")
        tap("replies");see("守约")
        assert "失约" not in hud.inner_text()
        shot("38-other")
        tap("leave foldbook");mode("logbook");shot("39-chart")
        tap("leave title");mode("cover")

    try:
        if url.startswith("file:"):
            # The WebKit network emulator rejects even a local file: document
            # in offline mode. Block remote requests during navigation, then
            # check every request and switch off the network for play.
            p.route("http://**",lambda route:route.abort())
            p.route("https://**",lambda route:route.abort())
        if url=="about:blank":
            p.context.set_offline(True)
            p.set_content(standalone.read_text(encoding="utf-8"))
        else:
            p.goto(url)
        see("拆妈妈的来信")
        assert p.title()=="风铃面包房 · 第一张请柬"
        p.wait_for_load_state("networkidle")
        assert p.evaluate("typeof window.Pocket==='undefined'&&typeof window.xhs==='undefined'")
        if standalone:
            assert "临时" in hud.inner_text() or "自动存手记" in hud.inner_text()
        else:
            assert '临时' in hud.inner_text()
        assert all(u.startswith(("blob:","data:")) or urlsplit(u).netloc==urlsplit(url).netloc for u in requests)
        if standalone:
            expected=[] if url=="about:blank" else [url]
            assert [u for u in requests if not u.startswith(("data:","blob:"))]==expected
        before=len(requests)
        p.context.set_offline(True)
        p.wait_for_function("()=>getComputedStyle(document.querySelector('.brand')).opacity>.99")
        shot("01-cover")
        if not through and route=="silk":
            tap("chapters chapter-2")
            post()
            see("拆妈妈的来信")
        tap("morning")
        mode("intro")
        if uninterrupted:
            see("今晚妈妈的邮船");see("一起吹");shot("01-ship")
        else:tap("skip")
        mode("bluesky")
        if uninterrupted:
            see("灯泡烧了");shot("01-run");see("海雾");shot("01-dark")
            see("港里凑了二十，还差十枚");shot("01-fund")
            see("下次靠港就得等一个月");shot("01-promise")
        else:tap("skip")
        speak("砖炉还热着")
        mode("town")
        if rotate:
            tap("rotate")
            see("竖屏")
        shot("02-town")
        if route=="bell" and not standalone:
            tap("day-chart walk-tower")
            mode("lookout")
            see("灯塔下");see("阿穗交给我的灯泡");shot("03-base")
            tap("coast-view")
            see("二十里");shot("04-bay")
            tap("leave");mode("town")
        if route=="silk":
            tap("day-chart")
            mode("birdview")
            shot("03-map")
            tap("walk-pu")
            speak("开价")
            see("只收一包")
            shot("04-offer")
            tap("take-order")
            see("已接")
        tap("day-desk")
        mode("workbench")
        shot("05-desk")
        tap("spot-1 apricot-bin apricot-bin")
        if route!="wave":
            tap("spot-2 apricot-bin")
            if route=="bell":tap("apricot-bin")
            tap("spot-0 apricot-bin spot-3 apricot-bin")
        expected={"silk":11,"bell":10,"wave":3}[route]
        see(str(expected)+" / 10 枚")
        if uninterrupted:
            shot("06-pan")
        else:
            tap("stamp")
            see("手账里")
            shot("06-pan")
            tap("notes")
            mode("notebook")
            see("留样夹")
            shot("07-book")
            tap("leave")
            mode("workbench")
        tap("fire")
        see("一捆柴")
        see("还需 10")
        assert "今夜靠岸" not in hud.inner_text()
        shot("08-promise")
        if through:
            tap("burn")
            mode("oven")
            shot("09-oven")
            mode("shop")
            see("售卖窗")
            if uninterrupted:
                mode("anchorage",timeout=330000)
                see("回到点火前")
                see("还差 7 枚")
                see("妈妈没赶上生日");see("再过一个月")
                shot("10-anchored")
                assert actions=="morning day-desk spot-1 apricot-bin apricot-bin fire burn".split(),actions
                assert not p.locator('button[data-id="skip"],button[data-id="replay"]').count()
            else:
                mode("smith",timeout=330000)
                see("实收 "+str(expected))
                shot("10-money")
                if route=="bell":
                    tap("argue")
                    mode("notebook")
                    tap("fruit-value+ dough-value+ seal-proof")
                    see("赢得金帆船")
                    shot("10-pact")
                    tap("leave")
                    mode("smith")
                tap("pay-10")
                mode("lamp")
                see("灯亮了")
                shot("11-lit")
                pilot()
            tap("receipt")
            mode("notebook")
            see("整数规划")
            shot("14-bill")
            if not uninterrupted:see("今夜的航程")
            if uninterrupted:
                tap("leave rewind")
                mode("workbench")
                see("上回")
                shot("15-replay")
                # A fresh player may simply choose the pricier pastry.
                # Try it, then make a single exchange on the retained tray.
                tap("spot-0 apricot-bin apricot-bin spot-2 apricot-bin apricot-bin")
                see("9 / 10 枚");see("还差 1 枚")
                tap("fire fast-burn");mode("anchorage")
                see("回到点火前",timeout=240000)
                see("还差 1 枚");see("妈妈没赶上生日")
                shot("16-one-short")
                tap("rewind");mode("workbench");see("上回 9 枚")
                tap("spot-2 spot-2 spot-3 apricot-bin")
                see("10 / 10 枚");see("比上回多 1 枚")
                shot("17-exchange")
                tap("fire fast-burn");mode("smith")
                see("实收 10");tap("pay-10");mode("lamp")
                assert "argue" not in actions and "take-order" not in actions
                pilot()
                tap("receipt");mode("notebook");see("我交的灯款")
                assert "证明最优" not in hud.inner_text()
                shot("18-repaired")
            else:
                tap("leave")
                mode("homeward")
                tap("dawn")
                post()
        after=[u for u in requests[before:] if not u.startswith(("blob:","data:"))]
        assert not after,after
        assert not errors,errors
        print("PASS offline game",size,route,"through" if through else "preheat",flush=True)
    except Exception:
        print("FAIL",hud.inner_text()[:240] if hud.count() else "before entry",errors[:4],flush=True)
        if out and hud.count():p.screenshot(path=out/"error.png")
        raise
    finally:p.close()


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("zip",type=Path)
    parser.add_argument("--out",type=Path)
    parser.add_argument("--page",type=Path,help="A self-contained file generated from this ZIP")
    parser.add_argument("--engine",choices=["chromium","webkit"],default="chromium")
    parser.add_argument("--route",choices=["bell","silk","wave"],default="bell")
    parser.add_argument("--through",action="store_true")
    parser.add_argument("--turn",action="store_true")
    parser.add_argument("--size",default="390x844")
    args=parser.parse_args()
    print("ZIP",inspect_bundle(args.zip)["sha256"],flush=True)
    # The baked WOFF2 must include the hand-lettered titles on every device.
    from fontTools.ttLib import TTFont
    from io import BytesIO
    with ZipFile(args.zip) as paper:
        page_text=paper.read("index.html").decode("utf-8")
        assert "dawn-airmail" in page_text and "dawn-bell" not in page_text and "修好风铃" not in page_text
        cmap=TTFont(BytesIO(paper.read("seal.woff2"))).getBestCmap()
    titles="十岁的约定晴岚港妈妈没赶上生日十岁生日快乐今夜靠岸灯塔引航进港中灯塔下外湾杏树下水磨旁海风吹来的地方清晨的送别两个心愿谁家挂旗风车坡下第一位客人门外的风"
    assert all(ord(c) in cmap for c in titles)
    with TemporaryDirectory() as root:
        if args.page:
            from playfile import single_page
            page=args.page.read_bytes()
            assert page==single_page(args.zip)
            # Cloud Chromium disallows navigation to file: by policy.
            # Feed the same self-contained document into a new offline page
            # there. WebKit opens file: directly. The ZIP always uses CSP
            # from mobile_page, including its ban on inline scripts.
        else:
            with ZipFile(args.zip) as z:z.extractall(root)
        with browser(Path(root),engine=args.engine) as (client,url):
            if args.page:url=args.page.resolve().as_uri() if args.engine=="webkit" else "about:blank"
            exercise(client,url,args.out,args.through,args.route,args.turn,
                     tuple(map(int,args.size.split("x"))),args.page)
