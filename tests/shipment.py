"""Disconnect only the late shipment in a disposable local Web build.

The first reply is truncated. The second deliberately fails to reach
the local server. Neither should unlock the town before its rooms exist.
"""
from urllib.parse import urlparse

class Crossing:
    def __init__(self,page,output):
        self.page=page
        self.record=output
        self.tries=[]
        self.packages=[]
        page.on('request',self.count)
        page.route('**/supper.pck*',self.deliver)
    def count(self,r):
        path=urlparse(r.url).path
        if path.endswith('.pck') or path.endswith('index.wasm'):
            self.packages.append(path)
    def deliver(self,route):
        self.tries.append(route.request.url)
        if len(self.tries)==1:
            route.fulfill(status=200,content_type='application/octet-stream',body=b'GDPC')
        elif len(self.tries)==2:
            route.abort('internetdisconnected')
        else:
            route.continue_()
    def expected(self,request):
        return ('supper.pck?' in request.url and len(self.tries)==2 and
                'ERR_INTERNET_DISCONNECTED' in str(request.failure))
    def restore(self,capture,touch):
        page=self.page
        for index in [1,2]:
            page.wait_for_function('window.WindbellStock?.tries==='+str(index),timeout=185000)
            retry=page.locator('#retry')
            retry.wait_for(state='visible')
            assert page.evaluate('window.WindbellStock.state===0 && !!document.querySelector("#gate")')
            capture('crossing'+str(index))
            if index==2:
                # The base archive may have entered the main scene.
                # Buttons and hotkeys must not start a new day over a save.
                page.keyboard.press("Enter")
                page.keyboard.press("t")
                assert page.evaluate('document.querySelector("#gate").getAttribute("class")?.indexOf("out")<0 || !document.querySelector("#gate").getAttribute("class")')
            if touch:retry.tap()
            else:retry.click()
    def verify(self):
        assert len(self.tries)==3 and len(set(self.tries))==1,self.tries
        assert self.page.evaluate('WindbellStock.state===2')
        assert sum(x.endswith('/index.pck') for x in self.packages)==1,self.packages
        assert sum(x.endswith('/index.wasm') for x in self.packages)==1,self.packages
        self.record('Recovered rooms and music. One town, one engine, three shipment attempts')

def on_a_slow_boat(server,kib):
    """Throttle the rooms, independently of the primary engine requests."""
    import time, threading
    class Boat(server):
        # Share one bandwidth budget across consecutive and parallel
        # room-part requests. Keep it independent of the WASM and town.
        lock=threading.Lock()
        due=0.
        def copyfile(self,source,output):
            path=urlparse(self.path).path
            if not (path.endswith('/supper.pck') or '/goods/rooms-' in path):
                return super().copyfile(source,output)
            start=time.monotonic()
            sent=0
            while chunk:=source.read(16384):
                sent+=len(chunk)
                with Boat.lock:
                    Boat.due=max(Boat.due,time.monotonic())+len(chunk)/(kib*1024)
                    delay=Boat.due-time.monotonic()
                if delay>0:time.sleep(delay)
                output.write(chunk)
            self.log_message("Shipped %d bytes in %.2fs at %d KiB/s",sent,time.monotonic()-start,kib)
    return Boat

def check_wake(page,kib,size,capture,record):
    duration=size/kib/1024
    page.wait_for_function(r'''() => {
        const label=document.querySelector('#msg')?.textContent;
        return WindbellStock.state===0 && label?.includes('阁楼') && parseFloat(label.match(/\d+/)?.[0])>=45
    }''',timeout=round(duration*1000)+85000)
    assert page.locator('#gate').is_visible()
    capture('on-the-way')
    record('Carrying the rooms past the harbour',page.locator('#msg').inner_text())
    page.wait_for_function('WindbellStock.state===2',timeout=round(duration*1000)+85000)
    measured=page.evaluate('WindbellStock.elapsed')/1000
    record('Second shipment took %.1fs, expected at least %.1fs'%(measured,duration))
    assert measured>duration*.97
