"""Long-form test on a fresh export. Read just the game's own save in the
test profile. Never update it from the test. Works even without WebGPU.
"""
import json, time
from journey import play, collect
READ_LEDGER = """async () => {
   const name = '/userfs';
   if (indexedDB.databases && !(await indexedDB.databases()).some(entry => entry.name === name)) return null;
   return await new Promise((done,reject) => {
       const request = indexedDB.open(name);
       request.onerror = () => reject(request.error);
       request.onupgradeneeded = () => request.transaction.abort();
       request.onsuccess = () => {
           const db = request.result;
           const tx = db.transaction('FILE_DATA', 'readonly');
           tx.onerror = () => reject(tx.error);
           const data = tx.objectStore('FILE_DATA');
           const scan=data.openCursor();
           scan.onsuccess = () => {
               const row = scan.result;
               if (!row) { done(null); return; }
               if (row.key.endsWith('/windbell-1.json')) {
                   done(new TextDecoder().decode(row.value.contents)); return;
               }
               row.continue();
           };
           tx.oncomplete = () => db.close();
       };
   });
}"""
def travel(page, out, capture, record):
    def state():
        s=page.evaluate(READ_LEDGER)
        return json.loads(s) if s else {}
    def wait(sec):
        # Godot caps simulation steps to keep collisions stable. Slow CPU WebGL
        # can take more than a second to present one second of gameplay.
        page.evaluate("""seconds=>new Promise(done=>{
            let last=performance.now();
            function tick(now){
                seconds-=Math.max(0,Math.min(0.105,(now-last)/1000));
                last=now;
                if (seconds>0) requestAnimationFrame(tick);
                else done();
            }
            requestAnimationFrame(tick);
        })""",sec)
    def press(k,sec=.23):
        key={'space':'Space','Return':'Enter','BackSpace':'Backspace'}.get(k,k)
        page.keyboard.press(key)
        wait(sec)
    def until(description,test,timeout=5):
        end=time.monotonic()+timeout*2.8+1.
        while time.monotonic()<end:
            if test(state()):return
            page.wait_for_timeout(120)
        raise AssertionError((description,state()))
    def press_until(k,description,test,timeout=12):
        deadline=time.monotonic()+timeout*2.8
        while not test(state()):
            if time.monotonic()>=deadline:
                raise AssertionError((description,state()))
            press(k,1.11)
            page.wait_for_timeout(245)
    wait(1.05)
    d=play(press,capture,wait,until,press_until,state)
    (out/'playthrough.json').write_text(json.dumps(d,ensure_ascii=False,indent=2),encoding='utf8')
    record('WEB PASS day one, income',d['earnings'])
    d=collect(press,capture,wait,until,press_until,state)
    (out/'errand.json').write_text(json.dumps(d,ensure_ascii=False,indent=2),encoding='utf8')
    record('COURIER PASS with deliveries, railway and second opening')
