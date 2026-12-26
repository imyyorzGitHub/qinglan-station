"""Verify the exact PCK payload in Chromium, independently of shader startup.

Use a loopback server and fresh, disposable profiles. The transport is the
actual Web build. Tiny stand-ins record the two buffers given to the engine.
"""
import collections, functools, hashlib, json, re, shutil, sys, tempfile, time
from argparse import ArgumentParser
from http.server import ThreadingHTTPServer
from pathlib import Path
from threading import Thread
from urllib.parse import urlsplit
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'tools'))
from serve import Handler
from shipments import index

def verify(folder,parts):
    data=b''.join((folder/url.split('?',1)[0]).read_bytes() for url,_,_ in parts)
    assert len(data)==sum(row[1] for row in parts)
    return hashlib.sha256(data).hexdigest(),set(index(data))

def fixtures(folder):
    page=(folder/'index.html').read_text(encoding='utf-8')
    script=next(script.split('</script>',1)[0] for script in page.split('<script>')
                if 'const info={"primary"' in script)
    info=json.loads(re.search(r'const info=({.+});',script)[1])
    town,lead=verify(folder,info['quay'])
    rooms,other=verify(folder,info['rooms'])
    assert lead.isdisjoint(other)
    return info, [town,rooms], ("""<!doctype html><meta charset="utf-8">
<button id="retry" hidden></button><div id="msg"></div><script>"""+script+"""
const result=[],errors=[],packets=[];
const retry=document.querySelector('#retry');
async function delivered(bytes,slot){
    if(bytes.byteLength<4||bytes[0]!==71||bytes[3]!==67)throw Error('Invalid PCK');
    const hash=await crypto.subtle.digest('SHA-256',bytes);
    result[slot]=Array.from(new Uint8Array(hash),v=>v.toString(16).padStart(2,'0')).join('');
}
window.windbellShipment({
    init(){return Promise.resolve();},
    preloadFile(bytes,path){packets.push(path);return delivered(bytes,0);},
    start({args}){packets.push(args[1]);},
    copyToFS(path,bytes){packets.push(path);delivered(bytes,1);}
},{executable:'index'},(p,t)=>document.querySelector('#msg').textContent=t,retry,e=>errors.push(String(e)));
</script>""").encode('utf8')

def benchmark(path,browser,repeat=False):
    info,hashes,html=fixtures(path)
    events=[]
    interrupt={}
    total=info['primary']+info['size']
    required={url.split('?')[0] for pack in ('quay','rooms') for url,_,_ in info[pack]}
    limit=max(row[1] for pack in ('quay','rooms') for row in info[pack])
    assert limit<=6*1024**2
    print(len(required),'Web fragments, largest',limit,'bytes, total',total,flush=True)
    class Local(Handler):
        def log_message(self,*args):
            pass
        def do_GET(self):
            filename=urlsplit(self.path).path.lstrip('/')
            if filename=='cargo':
                data=html
                self.send_response(200)
                self.send_header('Content-Type','text/html')
                self.send_header('Content-Length',str(len(data)))
                self.end_headers()
                self.wfile.write(data)
                return
            if filename in interrupt and interrupt[filename]:
                trouble=interrupt[filename].pop()
                events.append((filename,trouble,0))
                if trouble=='short':data=b'GDPC'
                elif trouble=='changed':
                    data=b'\xff'*(path/filename).stat().st_size
                else:
                    self.send_error(503)
                    return
                self.send_response(200)
                self.send_header('Content-Length',str(len(data)))
                self.send_header('Cache-Control','no-store')
                self.end_headers()
                self.wfile.write(data)
                return
            if filename in required:
                stream=self.send_head()
                events.append((filename,200 if stream else 304,
                               0 if not stream else Path(stream.name).stat().st_size))
                if stream:
                    with stream:self.copyfile(stream,self.wfile)
                return
            super().do_GET()

    with ThreadingHTTPServer(('127.0.0.1',0),functools.partial(Local,directory=str(path))) as server:
        Thread(target=server.serve_forever,daemon=True).start()
        try:
            url='http://127.0.0.1:%d/cargo'%server.server_port
            page=browser.new_page()
            errors=[]
            page.on('pageerror',lambda e:errors.append(str(e)))
            def navigation(mode,failures=0):
                events.clear()
                start=time.monotonic()
                page.goto(url,wait_until='domcontentloaded')
                for _ in range(failures):
                    page.locator('#retry').wait_for(state='visible',timeout=60000)
                    assert page.evaluate('WindbellStock.state===0')
                    page.locator('#retry').click()
                page.wait_for_function('WindbellStock.state===1 && result.length===2 || errors.length',timeout=60000)
                assert not errors,errors
                found=page.evaluate('[result,errors,packets]')
                assert found==[hashes,[],['index.pck','index.pck','/windbell-supper.pck']],found
                page.evaluate('WindbellStock.accept(true)')
                print(mode,round(time.monotonic()-start,2),'seconds,',len(events),'GET,',
                      sum(e[2] for e in events),'body bytes,',collections.Counter(e[1] for e in events),flush=True)
            navigation('Cold')
            assert collections.Counter(e[0] for e in events)==collections.Counter(required)
            navigation('Warm')
            # HTTP cache size depends on the browser and environment.
            # A private profile may evict data. Verify bytes either way.
            if repeat and not events:
                # A refreshed version of a single file is enough to
                # invalidate its cached URL, leaving all others alone.
                key=info['quay'][6][0]
                html=html.replace(key.encode(),(key+'-new').encode(),1)
                navigation('Changed URL')
                assert len(events)==1 and events[0][0]==key.split('?')[0],events
            page.close()
            if repeat:return
            for mode in ('Worker','Main thread'):
                page=browser.new_page()
                page.on('pageerror',lambda e:errors.append(str(e)))
                if mode=='Main thread':page.add_init_script('window.Worker=undefined')
                interrupt.update({'goods/quay-05.bin':['changed','short'],'goods/rooms-06.bin':['offline']})
                navigation(mode+' retries',3)
                count=collections.Counter(e[0] for e in events)
                expected=collections.Counter(required)
                expected.update(['goods/quay-05.bin']*2+['goods/rooms-06.bin'])
                assert count==expected,(count-expected,expected-count)
                page.close()
        finally:
            server.shutdown()
    print('PASS both PCKs restored without refetching verified fragments on retry')

if __name__=='__main__':
    parser=ArgumentParser()
    parser.add_argument('site',type=Path,nargs='?',default=root/'build/site')
    parser.add_argument('--cache',action='store_true',help='Repeat using a disposable disk profile')
    parser.add_argument('--budget',type=int,default=0,help='Optional browser HTTP cache in MiB')
    args=parser.parse_args()
    with sync_playwright() as pw:
        browser=pw.chromium.launch(executable_path=shutil.which('chromium') or None,
            args=['--disable-dev-shm-usage'])
        try:benchmark(args.site.resolve(),browser)
        finally:browser.close()
        if args.cache:
            extra=['--disk-cache-size='+str(args.budget*1024**2)] if args.budget>0 else []
            print('Temporary disk profile',args.budget or 'default',flush=True)
            with tempfile.TemporaryDirectory(prefix='windbell-cache-') as temp:
                session=pw.chromium.launch_persistent_context(temp,
                    executable_path=shutil.which('chromium') or None,
                    args=['--disable-dev-shm-usage']+extra)
                try:benchmark(args.site.resolve(),session,True)
                finally:session.close()
