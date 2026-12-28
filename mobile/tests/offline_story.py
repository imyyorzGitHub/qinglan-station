"""Play the release offline using only visible controls and pastry positions.

Optional slow acceptance test. No SDK, game probe, injected save or synthetic
frame clock. The host-specific persistence run is separate from this one.
"""
import argparse
from pathlib import Path
import tempfile
from zipfile import ZipFile

from archive import inspect_bundle
from mobile_page import browser, mobile


def play(page, output):
    def hud():
        return page.locator("#hud").inner_text().replace("\n", " · ")

    def shot(name):
        frames(2)
        print(name, hud()[:130], flush=True)
        if output:
            page.screenshot(path=output/(name+".png"))

    def frames(n):
        page.evaluate("""n=>new Promise(done=>{
          const step=()=>requestAnimationFrame(()=>--n?step():done(true));
          step();
        })""", n)

    def button(key):
        return page.locator(f'[data-id="{key}"]').first

    def wait(key):
        button(key).wait_for()

    def expect(text):
        page.get_by_text(text, exact=False).first.wait_for()

    def tap(key):
        print("tap",key,flush=True)
        button(key).tap()
        frames(3)

    def first(*keys):
        return page.locator(", ".join(f'[data-id="{key}"]' for key in keys)).first

    def repeat(key, until, limit):
        for _ in range(limit):
            control = first(key,until)
            control.wait_for()
            if control.get_attribute("data-id") == until:
                return
            tap(key)
        wait(until)

    def talk(until):
        repeat("next",until,24)

    def sale(number, slots, total):
        expect("点一下")
        frames(3)
        label = hud()
        want = "杏派" if "点一下杏派" in label else "甜卷"
        assert "点一下"+want in label, label
        rank = slots.index(want)
        # Screen-space positions of the four pastries at 390 x 844 with
        # zero host insets. The moving customer's name and hands vary.
        page.touchscreen.tap(85+rank*73,520)
        slots[rank] = None
        total += 3 if want == "杏派" else 2
        expect("实收 "+str(total)+" 枚")
        print("order", number+1, want, "till", total, flush=True)
        return total

    assert "摇响" in button("begin").inner_text()
    assert "临时" in hud()
    tap("begin")
    wait("next")
    talk("goal")
    shot("01-parcel")
    tap("goal")
    wait("next")
    talk("goal")
    tap("goal")
    wait("gate0")
    for i in (0,1,1,2):
        tap("gate"+str(i))
    wait("again-go")
    shot("02-water")
    tap("again-go")
    repeat("haul","again-go",5)
    for _ in range(3):
        tap("again-go")
        tap("shake")
        repeat("scoop","again-go",3)
    expect("6 / 6")
    shot("03-fruit")
    tap("again-go")
    repeat("press","plan",6)
    tap("plan")
    for kind in ["pie","pie","roll","roll"]:
        tap(kind)
    expect("预计 10 枚")
    shot("04-tray")
    tap("pack")
    tap("goal")
    tap("bake")
    tap("fan")
    page.get_by_text("现在出炉",exact=False).or_(button("again-go")).first.wait_for()
    if button("pop").is_visible():
        tap("pop")
    wait("again-go")
    shot("05-oven")
    tap("again-go")
    tap("open-stall")
    slots = ["杏派","杏派","甜卷","甜卷"]
    total = 0
    for number in range(4):
        total = sale(number, slots, total)
    wait("close-day")
    assert total == 10 and not any(slots)
    expect("合计 10 枚")
    shot("06-till")
    tap("close-day")
    tap("goal")
    wait("next")
    talk("hammer")
    for i in range(3):
        tap("hammer")
        expect(str(i+1)+" / 3")
    wait("take-copper")
    shot("07-copper")
    tap("take-copper")
    talk("goal")
    tap("goal")
    for word in ["挂上铃舌","第一声","第二声","第三声"]:
        button("ring").filter(has_text=word).wait_for()
        if word in ("第二声","第三声"):
            # Let the previous strike decay before the next one.
            page.wait_for_timeout(670)
            frames(8)
        tap("ring")
    wait("next")
    shot("08-ship")
    talk("morning")
    shot("09-supper")
    tap("morning")
    wait("goal")
    expect("第 2 天")
    shot("10-tomorrow")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("archive", type=Path)
    ap.add_argument("--engine", choices=["chromium","webkit"], default="chromium")
    ap.add_argument("--out", type=Path)
    args = ap.parse_args()
    if not __debug__:
        ap.error("Enable Python assertions")
    if args.out:
        args.out.mkdir(parents=True, exist_ok=True)
    meta = inspect_bundle(args.archive)
    print("ZIP", meta["sha256"], flush=True)
    errors, calls = [], []
    with tempfile.TemporaryDirectory() as directory:
        with ZipFile(args.archive) as z:
            z.extractall(directory)
        with browser(directory,engine=args.engine) as (client,url):
            page = mobile(client,(390,844),errors=errors)
            page.set_default_timeout(170000)
            page.goto(url)
            page.locator("[data-id=begin]").wait_for()
            page.wait_for_load_state("networkidle")
            assert page.evaluate("typeof window.Pocket==='undefined' && typeof window.xhs==='undefined'")
            page.on("request",lambda r:calls.append(r.url) if r.url.startswith(("http:","https:")) else None)
            page.context.set_offline(True)
            try:
                play(page, args.out)
                assert not calls, calls
                assert not errors, errors
                print("PASS offline", args.engine, client.version, flush=True)
            except Exception:
                print(page.locator("#hud").inner_text()[:245], flush=True)
                if args.out:
                    page.screenshot(path=args.out/"failure.png")
                raise
            finally:
                page.context.close()


if __name__ == "__main__":
    main()
