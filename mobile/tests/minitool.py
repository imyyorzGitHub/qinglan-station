"""Local smoke test via the MiniTool manager's stdio MCP on Linux.

Use a first-party release produced by build/make.sh. No auth, upload or
publishing tools are called. Browser screenshots stay in the results folder.
"""
import argparse
import base64
import json
import os
from pathlib import Path
import select
import shutil
import subprocess
import tempfile
import time
import zipfile

from archive import inspect_bundle


class Simulator:
    commands = {"e2e_open", "e2e_dom", "e2e_interact", "e2e_screenshot",
                "e2e_health", "e2e_logs", "e2e_close"}

    def __init__(self, pipe, output):
        self.pipe = pipe
        self.output = output
        self.serial = 0
        self.buffer = bytearray()
        init = self.call("initialize", {
            "protocolVersion": "2025-11-25", "capabilities": {},
            "clientInfo": {"name": "windbell-local", "version": "1"},
        })
        print("Simulator", init["serverInfo"], flush=True)
        self.call("notifications/initialized", {}, notify=True)
        available = {t["name"] for t in self.call("tools/list", {})["tools"]}
        if not self.commands <= available:
            raise RuntimeError("This CLI does not expose the simulator tools")

    def call(self, method, data, notify=False):
        self.serial += 1
        msg = {"jsonrpc": "2.0", "method": method, "params": data}
        if not notify:
            msg["id"] = self.serial
        self.pipe.stdin.write((json.dumps(msg) + "\n").encode())
        self.pipe.stdin.flush()
        if notify:
            return
        deadline = time.monotonic() + 105
        while True:
            if b"\n" not in self.buffer:
                wait = max(0, deadline - time.monotonic())
                if not select.select([self.pipe.stdout], [], [], wait)[0]:
                    raise TimeoutError(method)
                chunk = os.read(self.pipe.stdout.fileno(), 65536)
                if not chunk:
                    raise RuntimeError("Simulator exited")
                self.buffer.extend(chunk)
                continue
            line, _, self.buffer = self.buffer.partition(b"\n")
            reply = json.loads(line)
            if "id" not in reply:
                continue
            if reply["id"] != self.serial or "result" not in reply:
                raise RuntimeError("Failed MCP call " + method)
            return reply["result"]

    def run(self, name, shot=None, **arguments):
        if name not in self.commands:
            raise ValueError(name)
        result = self.call("tools/call", {"name": name, "arguments": arguments})
        if result.get("isError"):
            raise RuntimeError("Simulator failed at " + name)
        content = result["content"]
        if shot:
            image = next(v for v in content if v.get("type") == "image")
            raw = base64.b64decode(image["data"], validate=True)
            assert raw.startswith(b"\x89PNG\r\n\x1a\n")
            (self.output / (shot + ".png")).write_bytes(raw)
        return " ".join(t["text"] for t in content if t.get("type") == "text")

    def read(self, label, timeout=60, *, selector="#hud"):
        until = time.monotonic() + timeout
        while time.monotonic() < until:
            hud = self.run("e2e_dom", selector=selector, maxNodes=70)
            if label in hud:
                print("HUD", label, flush=True)
                return
            time.sleep(0.5)
        raise AssertionError("Expected visible text " + label)

    def tap(self, name):
        self.run("e2e_interact", action="tap", selector=f"[data-id='{name}']")

    def capture(self, name):
        self.run("e2e_screenshot", shot="mcp" + name)

    def rotate(self):
        # The simulator stays at 390 x 844 throughout this trip.
        def rect(selector):
            dom = json.loads(self.run("e2e_dom", selector=selector, maxNodes=10))
            return dom["sampledNodes"][0]["rect"]

        self.tap("rotate")
        self.read("竖屏")
        self.capture("Wide")
        self.tap("tickets")
        self.read("三只派")
        self.tap("pick-3")
        self.read("清早的第二声铃")
        self.tap("depart")
        self.read("推摇杆骑车")
        pad = rect("#walk-pad")
        assert pad["x"] < 135 and pad["y"] < 180, pad
        self.capture("Ride")
        before = rect("#waypoint")
        self.run("e2e_interact", action="swipe", x=204, y=565,
                 toX=204, toY=465, duration=540)
        after = rect("#waypoint")
        print("Locked portrait, sideways swipe", before, after, flush=True)
        assert sum(abs(before[k]-after[k]) for k in ("x", "y")) > 10
        self.tap("focus")
        self.tap("diary")
        self.read("设置")
        self.tap("leaf-3")
        self.read("顶端朝右")
        self.tap("screen-right")
        self.capture("Hand")
        self.tap("leave")
        self.read("推摇杆骑车")
        pad = rect("#walk-pad")
        assert pad["x"] > 180 and pad["y"] > 520, pad
        self.capture("Flipped")
        self.tap("rotate")
        self.read("点地面骑车")
        self.capture("Restored")

    def ride(self):
        self.read("三只派")
        self.tap("pick-3")
        self.read("清早的第二声铃")
        self.tap("depart")
        self.read("点地面骑车")

        def marker(shot):
            dom = json.loads(self.run("e2e_dom", selector="#waypoint", maxNodes=12))
            node = dom["sampledNodes"][0]
            assert "送早餐给阿穗" in node["text"]
            box = node["rect"]
            self.capture(shot)
            return box["x"], box["y"]

        x, y = marker("Before")
        self.run("e2e_interact", action="swipe", x=261, y=506,
                 toX=161, toY=506, duration=570)
        self.read("滑动看四周")
        u, v = marker("After")
        print("Bicycle marker", (x, y), "→", (u, v), flush=True)
        assert abs(x-u) + abs(y-v) > 20
        self.tap("focus")
        self.tap("diary")
        self.read("设置")
        self.tap("leaf-3")
        self.read("一直显示")
        self.tap("stick-2")
        self.tap("leave")
        self.read("推摇杆骑车")
        self.capture("Stick")

    def bakery(self):
        self.read("三只派")
        self.tap("depart")
        self.read("预计 9 枚")
        self.capture("Tray")
        # One physical gesture, from the last ball of dough into a pie.
        self.run("e2e_interact", action="swipe", x=86, y=250,
                 toX=127, toY=398, duration=550)
        self.read("预计 10 枚")
        self.capture("Split")
        self.tap("tickets-back")
        self.read("三只派")
        self.tap("pick-6")
        self.read("阁楼小火车")
        self.tap("depart")
        self.read("收购 0 / 10")
        self.tap("plus0")
        self.read("收购 2 / 10")
        self.capture("Train")

    def first_loaf(self):
        # Real release archive, ordinary phone viewport, DOM and gestures only.
        def choose(name,word):
            self.tap(name)
            self.read(word)

        choose("loaf","快进")
        choose("skip","看看案板")
        choose("next","试排不扣料")
        for n in [1,2,3]:
            choose("pie",str(n)+" 派")
        self.capture("FirstPan")
        choose("rotate","竖屏")
        choose("lo-book","我能决定什么")
        self.tap("var-0")
        self.tap("var-3")
        choose("aim-0","决策变量")
        choose("write-rule","贴算式")
        for k in [1,0,2]:
            self.tap("tag-"+str(k))
        self.tap("op-1")
        self.tap("op-2")
        choose("test-rule","等号却")
        self.capture("FirstRule")
        self.tap("op-1")
        self.tap("op-2")
        choose("test-rule","一盘也不漏")
        for n in (4,3,2):
            self.tap("try-"+str(n))
        self.read("就选这盘")
        self.tap("case-2")
        choose("pick-case","第十一枚")
        self.tap("val-0-u")
        self.tap("val-1-u")
        choose("ink-seal","整数线性规划")
        self.capture("FirstSeal")
        choose("copy-proof","这盘正好碰到上限")
        choose("rotate","横屏")
        choose("lo-fire","刚好修铃")
        self.capture("FirstOrder")

    def homecoming(self):
        # Separate story. Only exercise the local simulator, with touch input.
        self.tap("morning")
        self.read("略过")
        self.tap("skip")
        self.read("灯泡烧了")
        self.tap("skip")
        self.read("快进")
        self.tap("skip")
        self.read("砖炉还热着")
        self.tap("next")
        self.read("案板")
        self.tap("day-desk")
        self.read("出门")
        self.capture("EmptyTin")
        self.tap("spot-1")
        self.read("裸面团")
        self.tap("apricot-bin")
        self.read("甜卷")
        self.tap("apricot-bin")
        self.tap("stamp")
        self.read("手账里记下")
        self.tap("notes")
        self.read("留样夹")
        self.capture("MyPaper")
        self.tap("cuts")
        self.read("还有遗漏吗")
        self.tap("cut-0")
        self.read("少收 3 枚")
        self.capture("PaperOnly")
        self.tap("leave")
        self.read("出门")
        self.tap("rotate")
        self.read("竖屏")
        self.tap("fire")
        self.read("一捆柴")
        self.read("还需 10")
        self.capture("HoldFire")
        self.run("e2e_interact", action="tap", selector="footer [data-id='leave']")
        self.read("开炉")
        self.tap("fire")
        self.read("一捆柴")
        self.tap("burn")
        # Let the oven and the customer run on the real simulator clock.
        self.read("妈妈没赶上生日",timeout=300)
        self.read("实收 3")
        self.read("再过一个月")
        self.read("还差 7 枚")
        self.read("回到点火前")
        self.capture("AtAnchor")
        self.tap("receipt")
        self.read("整数规划")
        self.tap("leave")
        self.read("回到点火前")
        self.tap("rewind")
        self.read("开炉")
        self.read("上回 3 枚")
        self.capture("SameTray")

        # Change the failed bake in place. The till now covers the entire
        # shortfall, before we choose to earn the optional sail.
        self.tap("rotate")
        self.read("横屏")
        for spot, fruit in [(2, 2), (0, 1), (3, 1)]:
            self.tap("spot-" + str(spot))
            for _ in range(fruit):
                self.tap("apricot-bin")
        self.read("多 7 枚")
        self.tap("fire")
        self.read("直接结账")
        self.tap("fast-burn")
        self.read("实收 10")
        self.tap("argue")
        self.read("第十一枚")
        self.tap("fruit-value+")
        self.tap("dough-value+")
        self.tap("seal-proof")
        self.read("赢得金帆船")
        self.capture("Pledge")
        self.run("e2e_interact", action="tap", selector=".book-tabs [data-id='leave']")
        self.read("交 10 枚修灯")
        self.tap("pay-10")
        self.read("遇礁", timeout=180)
        self.tap("signal")
        self.read("挡住")
        self.capture("Reef")

        # Pick the two destinations from positions actually drawn on this
        # phone. A tap anywhere on the rope can move the corresponding lamp.
        def buoy(i):
            dom = json.loads(self.run("e2e_dom", selector="#buoy-" + str(i), maxNodes=5))
            rect = dom["sampledNodes"][0]["rect"]
            return rect["x"] + rect["width"]/2, rect["y"] + rect["height"]/2

        a, b = buoy(0), buoy(1)
        dx, dy = (a[1] - b[1]) * .49, (b[0] - a[0]) * .49
        for sign, (x, y) in [(1, a), (-1, b)]:
            self.run("e2e_interact", action="tap", x=round(x + sign * dx), y=round(y + sign * dy))
        self.read("可通航")
        self.capture("Fairway")
        self.tap("signal")
        self.read("起锚")
        self.read("一起吹蜡烛", timeout=450)
        self.capture("TenCandles")
        for i in range(5):
            self.tap("wick-" + str(i))
        self.read("今夜靠岸", timeout=120)
        self.read("十岁生日快乐")
        self.read("金帆船")
        self.capture("Family")
        self.tap("receipt")
        self.capture("FinalBill")
        # A second receipt includes the comparison ticket and a letter.
        # Its second page can be outside the first 70 sampled HUD nodes.
        self.read("今夜的航程", selector=".ink-bill")
        self.run("e2e_interact", action="scroll", selector="#book-body", deltaY=480)
        self.capture("Lesson")
        self.read("整数规划", selector=".ink-lesson")
        self.run("e2e_interact", action="tap", selector=".book-tabs [data-id='leave']")
        self.read("去送妈妈")
        self.invitation()

    def invitation(self):
        # No simulated state. Re-use the exact tray that just lit the lamp,
        # including the physical order of its four hooks.
        self.tap("dawn")
        self.read("纸船里的客人", timeout=160)
        self.capture("Paper")
        self.tap("turn")
        self.read("看收货旗", timeout=320)
        self.tap("scope-1")
        self.read("换成外岛")
        self.tap("choose")
        self.read("派 5")
        self.tap("bid-now")
        self.read("投我的单")
        self.tap("stamp-bid")
        self.read("两张货单都是十四枚")
        self.capture("Tie")
        self.tap("revise")
        self.read("上回运费")
        self.tap("hold-0")
        self.read("重 5/6")
        self.tap("hold-3")
        self.read("重 4/6")
        self.tap("lift-2")
        self.read("重 6/6")
        self.capture("Crane")
        self.tap("bid-now")
        self.read("15 枚", selector=".shipment")
        self.tap("stamp-bid")
        self.read("留把椅子", timeout=140)
        self.capture("Bye")
        self.read("早晚班各九人", timeout=300)
        self.tap("hear-0")
        self.read("18 丈")
        self.tap("answer")
        self.read("约 18 丈")
        def centre(selector):
            dom=json.loads(self.run("e2e_dom", selector=selector, maxNodes=5))
            r=dom["sampledNodes"][0]["rect"]
            return round(r["x"]+r["width"]/2), round(r["y"]+r["height"]/2)
        def silk(n):
            x,y=centre("#silk-end-"+str(n))
            a,b=centre("#wish-"+str(n))
            self.run("e2e_interact", action="swipe", x=x, y=y, toX=a, toY=b, duration=850)
        silk(0)
        self.read("18 / 18 把", selector=".ribbon-header")
        self.capture("Blue")
        self.tap("cast")
        self.read("带上请柬")
        self.tap("launch")
        self.read("自动飞")
        self.tap("pilot")
        self.read("小徒弟们，看海面", timeout=250)
        self.capture("Whale")
        self.tap("pilot")
        self.read("重飞", timeout=180)
        self.capture("Table")
        self.tap("try-sky")
        self.read("白签")
        self.tap("tie")
        self.read("解扣")
        silk(1)
        self.read("6 丈", selector="#span-1")
        self.read("18 / 18 把", selector=".ribbon-header")
        self.capture("Exchange")
        self.tap("cast")
        self.read("带上请柬")
        self.tap("launch")
        self.read("直达回信")
        self.tap("land")
        self.read("拆回信",timeout=160)
        self.tap("replies")
        self.read("多重最优",selector=".two-flights")
        self.tap("cart")
        self.read("长出轮子",timeout=160)
        self.capture("Cart")

    def exercise(self, directory, count, *, town=False, rotate=False, loaf=False, homecoming=False):
        view = {"width": 390, "height": 844, "deviceScaleFactor": 1}
        info = json.loads(self.run("e2e_open", distDir=str(directory), viewport=view))
        try:
            assert info["entry"] == "index.html" and info["fileCount"] == count
            self.read("拆妈妈的来信" if homecoming else "摇响")
            self.capture("Cover")
            if homecoming:
                self.homecoming()
            elif loaf:
                self.first_loaf()
            elif rotate:
                self.rotate()
            else:
                self.tap("tickets")
                if town:
                    self.ride()
                else:
                    self.bakery()
            health = json.loads(self.run("e2e_health"))
            logs = json.loads(self.run("e2e_logs"))
            counts = health["counts"]
            print("Diagnostics", counts, "log entries", len(logs), flush=True)
            assert health["status"] == "ok" and counts["renderDone"] > 0
            assert not any(counts[k] for k in ("guestError", "error", "consoleError", "consoleWarn"))
        finally:
            self.run("e2e_close")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("zip", type=Path)
    cases = parser.add_mutually_exclusive_group()
    cases.add_argument("--town", action="store_true", help="Check the bicycle camera and optional stick")
    cases.add_argument("--rotate", action="store_true", help="Turn and flip the game in a portrait WebView")
    cases.add_argument("--homecoming", action="store_true", help="Play all three chapters of the first volume")
    cases.add_argument("--loaf", action="store_true", help="Try the first-day worksheet and lock the tray")
    parser.add_argument("--cli", default="redminitool-manage")
    parser.add_argument("--browser", default=shutil.which("chromium"))
    parser.add_argument("--out", type=Path, default=Path(".private/results/mcp"))
    args = parser.parse_args()
    if not __debug__:
        parser.error("This test requires Python assertions")
    cli = shutil.which(args.cli)
    browser = shutil.which(args.browser or "")
    if not cli or not browser:
        parser.error("Pass --cli with a simulator-capable CLI and --browser with Chromium")
    meta = inspect_bundle(args.zip)
    print("ZIP", meta["sha256"], flush=True)
    args.out.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        home = Path(tmp).resolve()
        directory = home / "unpacked"
        with zipfile.ZipFile(args.zip) as archive:
            archive.extractall(directory)
        # Isolate the working directory, account configuration and MCP output.
        env = {"HOME": str(home), "TMPDIR": str(home), "PATH": os.environ["PATH"],
               "LANG": "C.UTF-8", "DISABLE_TELEMETRY": "1", "NO_UPDATE_NOTIFIER": "1",
               "MINITOOL_E2E_CHROMIUM_PATH": str(Path(browser).absolute())}
        with subprocess.Popen([str(Path(cli).absolute()), "mcp"], stdin=subprocess.PIPE,
                              stdout=subprocess.PIPE, cwd=home, env=env) as pipe:
            try:
                Simulator(pipe, args.out).exercise(directory, meta["files"], town=args.town, rotate=args.rotate, loaf=args.loaf,
                                                      homecoming=args.homecoming)
            finally:
                pipe.stdin.close()
                try:
                    pipe.wait(timeout=15)
                except subprocess.TimeoutExpired:
                    pipe.terminate()
                    try:
                        pipe.wait(timeout=10)
                    except subprocess.TimeoutExpired:
                        pipe.kill()
    print("PASS MCP")


if __name__ == "__main__":
    main()
