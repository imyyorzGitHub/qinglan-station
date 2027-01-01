"""First-volume personal HTTP build. No manual saves or application hooks.
In an empty, isolated browser profile, start the story, make a real change,
reload, rehearse a later chapter, and check the saved tray is still there.
"""
import argparse
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.parse import urlsplit

from mobile_page import browser, mobile
from playfile import browser_files


def user_book(client, url):
    errors, requests = [], []
    p=mobile(client, (375,812), errors=errors)
    p.set_default_timeout(120000)
    p.on("request",lambda r:requests.append(r.url))
    def see(word):
        p.wait_for_function("""w=>document.querySelector('#hud')?.innerText.includes(w)""",arg=word)
    def press(keys):
        for name in keys.split():
            p.locator("button[data-id='"+name+"']").last.tap()
            assert not errors, errors
    def contents():
        return p.evaluate("""()=>Object.assign({},localStorage)""")
    try:
        p.goto(url)
        see("自动存手记")
        assert p.title()=="风铃面包房 · 第一张请柬"
        assert p.evaluate("typeof xhs==='undefined'&&typeof Pocket==='undefined'")
        print("Ready",p.title(),len(requests),flush=True)
        press("morning skip")
        see("灯泡烧了")
        press("skip")
        see("快进")
        press("skip")
        see("砖炉还热着")
        press("next day-desk spot-0 apricot-bin apricot-bin")
        see("3 / 10 枚")
        p.wait_for_function("""()=>JSON.parse(localStorage.getItem('windbell.tide.browser.v1')||'{}').dawn?.board[0]===2""")
        assert list(contents())==["windbell.tide.browser.v1"]
        p.reload()
        see("继续今天")
        see("手记已保存")
        before=contents()
        print("Saved",len(next(iter(before.values()))),"characters",flush=True)
        press("chapters chapter-3 skip")
        see("早晚班各九人")
        press("hear-0 answer wind-0 pin-sky")
        see("已存进手账")
        press("wander settings title")
        see("继续今天")
        assert before==contents(),"chapter practice wrote over the actual story"
        p.reload()
        see("继续今天");press("morning");see("3 / 10 枚")
        assert all(urlsplit(q).netloc==urlsplit(url).netloc or q.startswith(("data:","blob:")) for q in requests)
        assert not errors,errors
        print("PASS HTTP shelf, main tray recovered after practice",flush=True)
    except Exception:
        print("HUD",p.evaluate("document.getElementById('hud')?.innerText.slice(0,180)"),errors[:3],flush=True)
        raise
    finally:
        p.close()


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("zip",type=Path)
    ap.add_argument("--engine",choices=("chromium","webkit"),default="chromium")
    opt=ap.parse_args()
    with TemporaryDirectory() as d:
        for name,body in browser_files(opt.zip).items():
            (Path(d)/name).write_bytes(body)
        with browser(Path(d),engine=opt.engine) as (b,url):
            user_book(b,url)
