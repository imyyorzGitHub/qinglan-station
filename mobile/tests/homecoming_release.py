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
    # notebook, shopping list, map or consultation until the family photo.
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
        if uninterrupted:see("蓝旗")
        else:tap("skip")
        speak("柴")
        mode("town")
        if rotate:
            tap("rotate")
            see("竖屏")
        shot("02-town")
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
        shot("08-promise")
        if through:
            tap("burn")
            mode("oven")
            shot("09-oven")
            mode("shop")
            see("售卖窗")
            mode("smith",timeout=330000)
            see("实收 "+str(expected))
            shot("10-money")
            if not expected==3:
                tap("pay-"+str(expected)+" commit")
                speak("回到屋檐下")
                mode("chime")
                tap("ring")
                see("拨一拨")
                shot("11-new")
                tap("ring")
                see("第一声")
            else:
                tap("pay-0")
                mode("breakwater")
                shot("11-wave")
                if uninterrupted:see("妈妈——")
                else:tap("skip")
            mode("returning")
            if uninterrupted:see("小满——")
            else:tap("skip")
            speak("牵手回家")
            mode("handinhand")
            shot("12-walk")
            mode("homeward",timeout=200000)
            title={"wave":"岸边的草帽","bell":"第三声风铃","silk":"会动的红绸"}[route]
            see(title)
            shot("13-home")
            if uninterrupted:
                assert actions=="morning day-desk spot-1 apricot-bin apricot-bin fire burn pay-0".split(),actions
                print("PASS from cover to reunion with only these choices",actions,flush=True)
            tap("receipt")
            mode("notebook")
            see("整数规划")
            shot("14-bill")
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
