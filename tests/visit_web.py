"""Long-form test on a fresh export. Read just the game's own save in the
test profile. Never update it from the test. Works even without WebGPU.
"""
import json, time
from journey import play, collect, voyage, luncheon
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
def travel(page, out, capture, record, sail=False, picnic=False, tide=None, mark=None,dining=False,morning=None,florist=None):
    def state():
        latest=page.evaluate("()=>localStorage.getItem('qinglan-windbell-1')")
        if latest:return json.loads(latest)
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
        key={'space':'Space','Return':'Enter','BackSpace':'Backspace','Up':'ArrowUp'}.get(k,k)
        page.keyboard.press(key)
        wait(sec)
    def hold(k,description,finished):
        key='Space' if k=='space' else k
        page.keyboard.down(key)
        try:
            until(description,finished,12)
        finally:
            page.keyboard.up(key)
        wait(.33)
    def until(description,test,timeout=5):
        end=time.monotonic()+timeout*5.3+1.
        while time.monotonic()<end:
            if test(state()):return
            page.wait_for_timeout(120)
        raise AssertionError((description,state()))
    def press_until(k,description,test,timeout=12):
        deadline=time.monotonic()+timeout*5.3
        while not test(state()):
            if time.monotonic()>=deadline:
                raise AssertionError((description,state()))
            press(k,.55)
            # WebGL may paint several frames before the IDBFS commit of
            # the preceding gesture becomes visible to another transaction.
            end=time.monotonic()+5.6
            while time.monotonic()<end:
                if test(state()):return
                page.wait_for_timeout(160)
    wait(1.05)
    if morning:
        from journey import milkround
        d=milkround(press,capture,wait,until,press_until,state,morning)
        (out/'breakfast.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
        record('WEB PASS breakfast delivery before and after reload')
        return
    if tide:
        press('Escape',.91)
        until('chapter start',lambda d:d.get('introduced'))
        press('m',.62)
        press('Return',12.96)
        capture('first-delivery')
        press('Escape',.81)
        until('first parcel',lambda d:d.get('delivered'))
        press('m',.48)
        capture('coast')
        tide(650,651)
        wait(8.1)
        capture('tenants')
        for j in (3,2,1):
            press(str(j),.64)
            capture('parasol-'+str(j))
            press('e',1.343)
            capture('visit-'+str(j))
            until('new shell '+str(j),lambda d:d.get('neighbours',0)==4-j,28)
            wait(2.71)
        capture('moved-in')
        press('Escape',1.32)
        capture('reunion')
        assert state().get('neighbours')==3 and not state()['earnings']
        limit=time.monotonic()+30.
        while time.monotonic()<limit:
            data=page.evaluate(READ_LEDGER)
            if data and json.loads(data).get('neighbours')==3:
                record('Shell chain in IndexedDB and synchronous backup')
                return
            page.wait_for_timeout(350)
        raise AssertionError('no matching IndexedDB chain')
    d=play(press,capture,wait,until,press_until,state,mark,florist)
    (out/'playthrough.json').write_text(json.dumps(d,ensure_ascii=False,indent=2),encoding='utf8')
    record('WEB PASS day one, income',d['earnings'])
    if florist:
        assert len(d['bouquet'][1])==4 and not d['posy']
        record('WEB PASS four stems, save and reload, journal, reunion and the following day')
    elif sail:
        d=voyage(press,capture,wait,until,press_until,state,hold)
        (out/'freight.json').write_text(json.dumps(d,ensure_ascii=False,indent=2),encoding='utf8')
        record('VOYAGE PASS with two drinks, a plate of biscuits and 14 coins')
    else:
        d=collect(press,capture,wait,until,press_until,state)
        (out/'errand.json').write_text(json.dumps(d,ensure_ascii=False,indent=2),encoding='utf8')
        record('COURIER PASS with deliveries, railway and second opening')
    if picnic:
        d=luncheon(press,capture,wait,until,press_until,state)
        (out/'luncheon.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
        record('PICNIC PASS with a full shift, sold in reverse queue order and an embroidered patch')
    if mark:
        from journey import parcels
        d=parcels(press,capture,wait,until,press_until,state)
        (out/'parcels.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
        record('PARCELS PASS with a printed shop mark and four parcels')
    if dining:
        from journey import excursion
        d=excursion(press,capture,wait,until,press_until,state)
        (out/'dining.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
        record('DINER PASS four diners and a breakfast order payable tomorrow')
    until_time=time.monotonic()+26.
    while time.monotonic()<until_time:
        body=page.evaluate(READ_LEDGER)
        disk=json.loads(body) if body else {}
        if dining:ok=disk.get('breakfast')==d['breakfast'] and disk.get('tickets')==[] and disk.get('wind_car')
        elif mark:ok=disk.get('emblem')==d['emblem'] and disk.get('phase')==4 and disk.get('day')==2
        elif florist:ok=disk.get('day')==2 and disk.get('bouquet')==d['bouquet']
        elif sail:ok=disk.get('shipments')==1
        elif picnic:ok=disk.get('patches')==2
        else:ok=disk.get('tray')==[0]
        if ok:
            record('IndexedDB checkpoint and synchronous copy both committed')
            break
        page.wait_for_timeout(300)
    else: raise AssertionError('no matching IndexedDB save')
