"""Launch the actual shipping ZIP with no instrumentation, host APIs or external network."""
import argparse
from pathlib import Path
import tempfile
from urllib.parse import urlsplit
from zipfile import ZipFile

from archive import inspect_bundle
from host_contract import wait
from mobile_page import browser, mobile


def first_paint(client, url):
    # The hand-drawn opening frame must already be there without the engine.
    p=client.new_page(viewport={"width":320,"height":568},has_touch=True,
                      is_mobile=True,locale="zh-CN",java_script_enabled=False)
    p.goto(url)
    splash=p.locator("#splash")
    assert "风铃面包房" in splash.inner_text() and splash.is_visible()
    rect=splash.locator(".dawn-bell").bounding_box()
    assert rect and rect["height"]>90 and rect["y"]>0
    p.close()


def exercise(client, url, portrait, out):
    errors=[]
    requests=[]
    p=mobile(client, portrait, errors=errors)
    p.set_default_timeout(30000)
    p.on("request",lambda r:requests.append(r.url))
    p.goto(url)
    def button(name):
        return p.locator('[data-id="'+name+'"]').first
    def tap(name):
        button(name).tap()
    def has(name):
        button(name).wait_for()
        assert button(name).is_visible()
    def shot(name):
        if name in ("cover","talk"):
            sel=".brand" if name=="cover" else ".speech"
            wait(p,f"Number(getComputedStyle(document.querySelector('{sel}')).opacity)>.98")
        print(name,p.locator("#hud").inner_text().replace("\n"," · ")[:110],flush=True)
        if out:
            out.mkdir(parents=True,exist_ok=True)
            p.screenshot(path=out/(name+".png"))
    def fit():
        return p.evaluate("""() => [document.documentElement.scrollWidth<=innerWidth+1,
          document.documentElement.scrollHeight<=innerHeight+1,
          getComputedStyle(document.getElementById('splash')).display==='none',
          !document.getElementById('paper-bakery')]""")
    try:
        has("begin")
        assert p.evaluate("typeof window.Pocket==='undefined' && typeof window.xhs==='undefined'")
        assert p.evaluate("document.fonts.ready.then(()=>document.fonts.check('76px Bell','风铃'))")
        assert '临时' in p.locator("#hud").inner_text()
        assert all(fit())
        p.wait_for_load_state("networkidle")
        shot("cover")
        assert all(u.startswith(("blob:","data:")) or urlsplit(u).netloc==urlsplit(url).netloc for u in requests)
        # After bootstrap only local audio blobs may start loading.
        before=len(requests)
        p.context.set_offline(True)
        tap("begin")
        tap("skip")
        has("next")
        shot("talk")
        for _ in range(3):tap("next")
        has("goal")
        assert '海盐包' in p.locator("#hud").inner_text()
        shot("town")
        tap("chart")
        has("mapgoal")
        shot("map")
        tap("diary")
        tap("leaf-3")
        tap("meter")
        has("meter-clear")
        values=p.locator("#readings").inner_text()
        assert "省电" in values or "精细" in values
        assert "毫秒" in values and "帧 / 秒" in values
        assert p.locator("#spread").evaluate("n=>n.scrollWidth<=n.clientWidth+1")
        shot("timing")
        tap("meter-clear")
        wait(p,"/0 次间隔/.test(document.getElementById('readings').innerText)")
        tap("meter-exit")
        has("meter")
        tap("leaf-1")
        has("market-next")
        assert '杏派' in p.locator("#spread").inner_text()
        tap("market-next")
        p.set_viewport_size(dict(width=portrait[1],height=portrait[0]))
        wait(p,"innerWidth>innerHeight")
        p.wait_for_timeout(380)
        assert all(fit())
        shot("recipe")
        tap("leaf-3")
        tap("volume-0")
        tap("detail-1")
        tap("calm")
        assert p.locator("html").evaluate('n=>n.classList.contains("still")')
        tap("meter")
        has("meter-clear")
        assert "省电" in p.locator("#readings").inner_text()
        tap("leave")
        has("meter")
        tap("leave")
        has("mapgoal")
        tap("leave")
        has("goal")
        p.set_viewport_size(dict(width=portrait[0],height=portrait[1]))
        wait(p,"innerWidth<innerHeight")
        p.wait_for_timeout(370)
        assert all(fit())
        tap("goal")
        wait(p,"/正在前往/.test(document.getElementById('hud').innerText)")
        shot("walking")
        new=[u for u in requests[before:] if not u.startswith(("blob:","data:"))]
        assert not new,new
        assert not errors,errors[:3]
        print("PASS no probe, static first paint, touch, portrait → landscape → portrait, offline map/recipe, walking",
              before,"requests before offline")
    except BaseException:
        shot("failure")
        raise
    finally:
        p.close()


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive",type=Path)
    parser.add_argument("--engine",choices=("chromium","webkit"),default="chromium")
    parser.add_argument("--out",type=Path)
    parser.add_argument("--size",default="390x844")
    args=parser.parse_args()
    print("ZIP",inspect_bundle(args.archive)["sha256"])
    with tempfile.TemporaryDirectory() as tmp:
        with ZipFile(args.archive) as z:z.extractall(tmp)
        with browser(tmp,engine=args.engine) as (client,url):
            print(args.engine,client.version)
            first_paint(client,url)
            exercise(client,url,tuple(map(int,args.size.split("x"))),args.out)
