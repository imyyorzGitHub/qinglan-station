"""Play the real ZIP via visible controls after cutting network access."""
import argparse
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.parse import urlsplit
from zipfile import ZipFile
from mobile_page import browser, mobile


def exercise(client,url,out,full,three):
    errors=[]
    requests=[]
    p=mobile(client,(390,844),errors=errors)
    p.set_default_timeout(50000)
    p.on("request",lambda r:requests.append(r.url))
    hud=p.locator("#hud")

    def see(words,timeout=50000):
        p.wait_for_function("s=>document.getElementById('hud').innerText.includes(s)",arg=words,timeout=timeout)

    def tap(names):
        for name in names.split():
            # The toolbar arrow and the footer can both close a ledger.
            prefix="footer " if name=="lo-fold" else ""
            loc=p.locator(f'{prefix}button[data-id="{name}"]')
            loc.wait_for()
            loc.tap()

    def shot(label):
        print(label,hud.inner_text().replace("\n"," ")[:100],flush=True)
        if out:p.screenshot(path=out/(label+".png"))

    try:
        p.goto(url)
        see("当店长")
        p.wait_for_load_state("networkidle")
        assert p.evaluate("typeof window.Pocket==='undefined'&&typeof window.xhs==='undefined'")
        assert '临时' in hud.inner_text()
        assert all(u.startswith(("blob:","data:")) or urlsplit(u).netloc==urlsplit(url).netloc for u in requests)
        before=len(requests)
        p.context.set_offline(True)
        shot("01-cover")
        tap("loaf")
        p.locator('button[data-id="skip"]').wait_for()
        if p.locator("#hud.mode-intro").count():tap("skip")
        see("麦粒")
        tap("skip next")
        see("修铃")
        tap("pie pie pie")
        see("卖最贵")
        shot("02-decision")
        tap("rotate")
        see("竖屏")
        tap("lo-book var-0 var-3 aim-0 write-rule")
        see("贴算式")
        tap("tag-1 tag-0 tag-2 op-1 op-2 test-rule")
        see("等号却")
        shot("03-counterexample")
        tap("op-1 op-2 test-rule")
        see("一盘也不漏")
        tap("try-4 try-3 try-2 case-2 pick-case")
        see("第十一枚")
        tap("val-0-u val-1-u ink-seal")
        see("整数线性规划")
        shot("04-proof")
        tap("rotate")
        see("横屏")
        tap("copy-proof lo-fire")
        see("刚好修铃")
        shot("05-check")
        tap("lo-sign")
        p.locator("#firehand").wait_for()
        shot("06-fire")
        if full:
            p.wait_for_function("""()=>/现在出炉|快出炉|打开售卖窗/.test(document.getElementById('hud').innerText)""",timeout=180000)
            if p.locator('[data-id="pop"]').count():tap("pop")
            tap("to-stall open-stall")
            for x in [81,232,156,307]:
                p.locator("#hud .order").wait_for()
                p.wait_for_function("()=>document.querySelector('#hud .task-hint')?.innerText.includes('点一下')",timeout=90000)
                if out and x==81:
                    # A screenshot taken immediately after the request shows
                    # the guest off camera. Let them walk up to the counter.
                    p.evaluate("""()=>new Promise(ok=>{
                        let first,n=0;
                        function tick(t){
                            if(first===undefined)first=t;
                            if(++n>=35&&t-first>850)ok(true);
                            else requestAnimationFrame(tick);
                        }
                        requestAnimationFrame(tick);
                    })""")
                shot("07-counter-"+str(x))
                p.touchscreen.tap(x,522)
                p.wait_for_function("()=>!document.querySelector('#hud .task-hint')?.innerText.includes('点一下')")
            see("第一炉的账",90000)
            see("10 枚")
            shot("08-cash")
            tap("lo-keep")
            see("一枚也不少")
            tap("skip next")
            see("挂上铃舌")
            shot("09-home")
        if three:
            tap("ring")
            for n in range(1,4):
                label="第"+"一二三"[n-1]+"声"
                # The same words reappear in the hint after a successful
                # strike. Only the ringing button names the next strike.
                strike=p.locator('button[data-id="ring"]').filter(has_text=label)
                strike.wait_for()
                if n>1:
                    # Leave room for the bell to swing back. A long compositor
                    # stall does not advance the pendulum by the whole pause.
                    p.evaluate("""()=>new Promise(done=>{
                        let prev,elapsed=0;
                        function count(t){
                            if(prev!==undefined)elapsed+=Math.min(80,t-prev);
                            prev=t;
                            if(elapsed>=720)done(true);
                            else requestAnimationFrame(count);
                        }
                        requestAnimationFrame(count);
                    })""")
                strike.tap()
                # Wait for this exact label to retire. A second tap during
                # the swing can race a successful change to the next label.
                strike.wait_for(state="hidden",timeout=90000)
                print("rang",n,flush=True)
            p.wait_for_function("()=>document.querySelector('#hud.mode-returning,#hud.mode-chat')!==null",timeout=120000)
            if p.locator('#hud.mode-returning').count():tap("skip")
            see("妈妈，你在船上")
            tap("skip next")
            see("次日")
            shot("10-dinner")
            tap("morning")
            see("早船改了价")
            tap("guess-up guess-up guess-up guess-up guess-up reuse")
            see("14")
            shot("11-reuse")
            tap("undo pie pie pie")
            see("剩面团")
            tap("lo-book")
            see("试价图")
            tap("plot-prev")
            see("比原盘少 1 枚")
            shot("12-change")
            tap("lo-fold lo-fire lo-auto settle-fast")
            see("猜中啦")
            shot("13-new-price")
            tap("lo-red")
            see("妈妈把红绸")
            shot("14-red-ribbon")
            tap("evening morning")
            see("两份心愿")
            shot("15-promise")
            tap("vow-2 pie pie roll roll lo-fire lo-auto settle-fast")
            see("既收足了")
            tap("twin-test twin-3")
            see("双解印记")
            shot("16-two-plans")
            tap("lo-fold lo-keep")
            see("一人一只")
            tap("skip next")
            see("三张收据")
            shot("17-together")
            tap("lo-report receipt-1")
            see("价格、库存")
            shot("18-ledger")
            tap("receipt-2")
            see("同样的收入")
            tap("back-dinner morning")
            p.locator("#hud.mode-town").wait_for()
            shot("19-town")
        assert not errors,errors
        assert all(u.startswith(("data:","blob:")) for u in requests[before:]),requests[before:]
        print("PASS shipping ZIP offline",len(requests[:before]),"startup requests, no probe or host",flush=True)
    except Exception:
        shot("failure")
        raise
    finally:p.close()


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("archive",type=Path)
    ap.add_argument("--engine",choices=("chromium","webkit"),default="chromium")
    ap.add_argument("--out",type=Path)
    ap.add_argument("--counter",action="store_true")
    ap.add_argument("--three-days",action="store_true")
    a=ap.parse_args()
    if a.out:a.out.mkdir(parents=True,exist_ok=True)
    with TemporaryDirectory() as tmp:
        with ZipFile(a.archive) as z:z.extractall(tmp)
        with browser(tmp,engine=a.engine) as (c,url):
            exercise(c,url,a.out,a.counter or a.three_days,a.three_days)
