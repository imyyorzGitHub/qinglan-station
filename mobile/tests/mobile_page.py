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


def mobile(browser, size=(390,844), scale=1, errors=None, *, watch_audio=False):
    page=browser.new_page(viewport=dict(zip(("width","height"),size)), device_scale_factor=scale,
                          has_touch=True,is_mobile=True,locale="zh-CN")
    def log(t):
        print(str(t)[:1800],flush=True)
        if errors is not None:
            errors.append(str(t))
    page.on("pageerror",lambda e:log(e.stack))
    page.on("console",lambda msg:log(msg.text) if msg.type=="error" else None)
    retired=set()
    if watch_audio:
        # Streaming a local recording may still have an open range request
        # even after it has started playing. Only recognise cancellation
        # *after* an explicit disposal by the mixer, never load/decode errors.
        page.add_init_script("""(()=>{
            const old=HTMLMediaElement.prototype.removeAttribute;
            HTMLMediaElement.prototype.removeAttribute=function(name){
                if(name==="src"&&this.src.startsWith("blob:"))
                    console.info("retiring-media "+this.src);
                return old.apply(this,arguments)
            };
        })()""")
        def retiring(message):
            if message.type=="info" and message.text.startswith("retiring-media blob:"):
                retired.add(message.text.split(" ",1)[1])
        page.on("console",retiring)

    interrupted={}
    def failed(req):
        message="failed "+req.resource_type+" "+str(req.failure)+" "+req.url[:160]
        if watch_audio and req.url.startswith("blob:") and req.failure in ("net::ERR_ABORTED","Load request cancelled"):
            if req.url in retired:
                print("Observed cancellation after audio source disposal",req.failure)
                return
            # WebKit sometimes cancels an individual range read and then
            # completes a new one on the same still-playing recording.
            # Keep the error until that exact URL has actually succeeded.
            interrupted.setdefault(req.url,[]).append(message)
        log(message)
    def finished(req):
        if req.url not in interrupted:return
        for message in interrupted.pop(req.url):
            if errors is not None:errors.remove(message)
        print("Local media read resumed successfully on the same URL")
    page.on("requestfailed",failed)
    if watch_audio:page.on("requestfinished",finished)
    return page
