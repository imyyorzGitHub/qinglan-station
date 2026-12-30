"""A player-view test of only the bytes in Windbell.zip, offline after load.
Use the installed browser's real clock, WebGL and touch events. No test hook.
"""
import argparse
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.parse import urlsplit
from zipfile import ZipFile

from archive import inspect_bundle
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
        assert not any(w in text for w in ["undefined","NaN","获取更多"])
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
        tap("skip")
        speak("牵手回家")
        mode("handinhand")
        see("今天长高了")
        shot("12-walk")
        mode("homeward",timeout=200000)
        see("全港的一盏灯" if route=="bell" else "蓝布包里的灯")
        shot("13-home")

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
        see("拨一拨风铃")
        assert p.title()=="风铃面包房 · 雾中的灯塔"
        p.wait_for_load_state("networkidle")
        assert p.evaluate("typeof window.Pocket==='undefined'&&typeof window.xhs==='undefined'")
        assert '临时' in hud.inner_text()
        assert all(u.startswith(("blob:","data:")) or urlsplit(u).netloc==urlsplit(url).netloc for u in requests)
        if standalone:
            expected=[] if url=="about:blank" else [url]
            assert [u for u in requests if not u.startswith(("data:","blob:"))]==expected
        before=len(requests)
        p.context.set_offline(True)
        shot("01-cover")
        tap("morning")
        mode("intro")
        if uninterrupted:see("麦粒脖子")
        else:tap("skip")
        mode("bluesky")
        if uninterrupted:
            see("蓝旗");see("没有回信");shot("01-dark")
        else:tap("skip")
        speak("柴")
        mode("town")
        if rotate:
            tap("rotate")
            see("竖屏")
        shot("02-town")
        if route=="bell" and not standalone:
            tap("day-chart walk-tower")
            mode("lookout")
            see("灯塔下");shot("03-base")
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
        see(str(expected)+" 枚")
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
        see("等灯进港")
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
                see("还差 8 枚")
                see("面包趁热吃，别等妈妈了")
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
                    see("守灯款")
                    shot("10-pact")
                    tap("leave")
                    mode("smith")
                tap("pay-"+str(expected))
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
            else:
                tap("leave")
                mode("homeward")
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
        cmap=TTFont(BytesIO(paper.read("seal.woff2"))).getBestCmap()
    titles="雾中的灯塔全港的一盏灯蓝布包里的灯今夜船没有靠岸灯塔引航进港中灯塔下外湾屋檐下杏树下水磨旁海风吹来的地方守灯日"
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
