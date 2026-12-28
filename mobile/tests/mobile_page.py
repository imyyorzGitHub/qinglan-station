"""Serve just the test bundle under the restrictions used by the target host."""
import contextlib
import functools
import http.server
import os
from pathlib import Path
import threading

from playwright.sync_api import sync_playwright

CSP = ("default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; "
       "font-src 'self'; connect-src 'none'; img-src 'self' data: blob:; "
       "media-src 'self' data: blob:; frame-src 'none'; object-src 'none'; worker-src 'none'")


class Server(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def end_headers(self):
        self.send_header("Content-Security-Policy",CSP)
        self.send_header("Cache-Control","no-store")
        super().end_headers()

    def do_GET(self):
        if self.path == "/favicon.ico":
            self.send_response(204)
            self.end_headers()
        else:
            super().do_GET()


@contextlib.contextmanager
def browser(directory, *, webgl=True, engine="chromium"):
    handler=functools.partial(Server,directory=str(Path(directory).resolve()))
    server=http.server.ThreadingHTTPServer(('127.0.0.1',0),handler)
    thread=threading.Thread(target=server.serve_forever,daemon=True)
    thread.start()
    args=["--disable-gpu-sandbox","--enable-unsafe-swiftshader","--use-gl=angle","--use-angle=swiftshader",
          "--disable-background-networking","--no-default-browser-check","--no-first-run"]
    if not webgl:
        args.append("--disable-webgl")
    try:
        with sync_playwright() as driver:
            if engine=="chromium":
                client=driver.chromium.launch(executable_path=os.environ.get("CHROMIUM","/usr/bin/chromium"),
                                              headless=True,args=args)
            elif engine=="webkit" and webgl:
                client=driver.webkit.launch(headless=True)
            else:
                raise ValueError(engine)
            try:
                yield client,"http://127.0.0.1:%d/index.html" % server.server_port
            finally:
                client.close()
    finally:
        server.shutdown()
        server.server_close()
        thread.join()


def mobile(browser, size=(390,844), scale=1, errors=None):
    page=browser.new_page(viewport=dict(zip(("width","height"),size)), device_scale_factor=scale,
                          has_touch=True,is_mobile=True,locale="zh-CN")
    def log(t):
        print(str(t)[:1800],flush=True)
        if errors is not None:
            errors.append(str(t))
    page.on("pageerror",lambda e:log(e.stack))
    page.on("console",lambda msg:log(msg.text) if msg.type=="error" else None)
    page.on("requestfailed",lambda req:log("failed "+req.url))
    return page
