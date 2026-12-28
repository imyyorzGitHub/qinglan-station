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

    def read(self, label):
        until = time.monotonic() + 60
        while time.monotonic() < until:
            hud = self.run("e2e_dom", selector="#hud", maxNodes=70)
            if label in hud:
                print("HUD", label, flush=True)
                return
            time.sleep(0.5)
        raise AssertionError("Expected visible text " + label)

    def tap(self, name):
        self.run("e2e_interact", action="tap", selector=f"[data-id='{name}']")

    def capture(self, name):
        self.run("e2e_screenshot", shot="mcp" + name)

    def exercise(self, directory, count):
        view = {"width": 390, "height": 844, "deviceScaleFactor": 1}
        info = json.loads(self.run("e2e_open", distDir=str(directory), viewport=view))
        try:
            assert info["entry"] == "index.html" and info["fileCount"] == count
            self.read("摇响")
            self.capture("Cover")
            self.tap("tickets")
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
                Simulator(pipe, args.out).exercise(directory, meta["files"])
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
