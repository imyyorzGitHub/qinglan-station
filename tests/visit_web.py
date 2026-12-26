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
def travel(page, out, capture, record, sail=False, picnic=False, tide=None, mark=None,dining=False,morning=None,florist=None,soda=None,lantern=None,kite=None,skiff=False,airmail=None,parlour=None,stroll=None,weave=None,frills=None,updraft=None,tally=None,skylens=False,slips=None):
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
    if updraft:
        import math
        day=state()['day']
        money=state()['tender']
        before=state()['steps']
        press('m',.64)
        capture('lighthouse-chart')
        # Select the current, not the lighthouse label next to it.
        dim=page.viewport_size
        x=(720-282+22.78*710/90)*dim['width']/1440
        y=(405+18.65*710/90)*dim['height']/810
        page.mouse.click(x,y)
        wait(1.72)
        capture('heading-uphill')
        wait(10.18)
        capture('base')
        press('Escape',.69)
        p=state()['player_pos']
        record('lighthouse arrival',p[:2])
        assert math.hypot(p[0]-22.78,p[1]-18.65)<.61 and state()['steps']>before
        press('Escape',.65)
        page.keyboard.down('Space')
        try:
            wait(.54)
            capture('catching-wind')
            wait(1.74)
            capture('over-the-sea')
            if skylens:
                import struct
                # Keep the glide key down all the way through the photograph.
                press('p',.47)
                capture('sky-pose')
                press('r',.42)
                press('f',.58)
                capture('sky-face')
                press('f',.49)
                capture('sky-vista')
                press('v',.34)
                capture('sky-original')
                press('v',.47)
                with page.expect_download(timeout=95000) as result:
                    page.keyboard.press('e')
                picture=out/'flight.png'
                result.value.save_as(str(picture))
                with picture.open('rb') as fh:
                    assert fh.read(8)==bytes.fromhex('89504e470d0a1a0a')
                    fh.seek(16)
                    width,height=struct.unpack('>II',fh.read(8))
                assert max(width,height)>=1920 and picture.stat().st_size>125000
                wait(.76)
                press('q',1.44)
                capture('sky-print')
                press('e',1.36)
                capture('sky-printed')
                assert 6 not in state()['letters']
                press('c',.34)
                capture('sky-flying')
                record('WEB aerial print',width,height,picture.stat().st_size)
            page.keyboard.down('w')
            try:
                # Let the game's own save of the postcard end the glide.
                wait(1.799)
                for _ in range(87):
                    if 6 in state()['letters']:break
                    page.wait_for_timeout(135)
            finally:page.keyboard.up('w')
        finally:page.keyboard.up('Space')
        wait(1.65)
        capture('tiles')
        current=state()
        assert current['ever_glide'] and 6 in current['letters'] and current['best_flight']>8.,current
        press('Escape',.74)
        p=state()['player_pos']
        record('roof',p[:2],p[-1])
        assert p[-1]>4.
        updraft()
        capture('roof-reload')
        current=state()
        assert current['day']==day and current['tender']==money and 6 in current['letters']
        # A real letter in an existing game, after the roof gesture is
        # over. Go through the diary and save a detail of the paper. The
        # normal user save must survive the entire trip to the camera.
        assert current['letters'][0]==6
        press('b',.57)
        capture('post-ledger')
        press('p',.71)
        capture('post-read')
        press('p',1.01)
        capture('post-front')
        dim=page.viewport_size
        tap=page.touchscreen.tap if page.evaluate('navigator.maxTouchPoints > 0') else page.mouse.click
        tap(1055*dim['width']/1440,293*dim['height']/810)
        wait(.39)
        capture('post-stamp')
        wait(1.337)
        with page.expect_download(timeout=95000) as result:
            page.keyboard.press('e')
        import struct
        shot=out/'light-on-paper.png'
        result.value.save_as(str(shot))
        with shot.open('rb') as f:
            assert f.read(8)==bytes.fromhex('89504e470d0a1a0a')
            f.seek(16)
            size=struct.unpack('>II',f.read(8))
        assert max(size)>=1920 and shot.stat().st_size>84000
        wait(.7)
        press('r',.65)
        capture('post-seal')
        press('v',1.48)
        capture('post-smile')
        press('p',.63)
        capture('post-return')
        press('Escape',.43)
        press('Escape',.55)
        capture('post-home')
        now=state()
        assert now['day']==day and now['tender']==money and now['letters']==current['letters']
        record('WEB PASS lighthouse flight, letter, roof reload and photo',size,shot.stat().st_size)
        return
    if stroll:
        day=state()['day']
        money=state()['tender']
        press('m',.53)
        capture('walk-road')
        press('5',.75)
        until('the captain',lambda d:len(d.get('footpath',[]))==6,16)
        wait(1.63)
        capture('walk-pier')
        press('e',.314)
        press('e',.692)
        capture('walk-signal')
        press('t',3.742)
        press('space',.203)
        capture('walk-jump')
        wait(3.631)
        capture('walk-street')
        until('on the road',lambda d:d.get('footpath',[0,40])[1]<28,45)
        saved=state()
        assert saved['footpath'][3:]==[1,2,2] and saved['tender']==money and saved['day']==day,saved
        capture('walk-saved')
        stroll()
        wait(1.381)
        capture('walk-reload')
        until('on the doorstep',lambda d:d.get('night_home')==day,48)
        wait(2.7)
        capture('walk-home')
        for i in range(3):
            press('e',.267)
        wait(.451)
        capture('walk-bread')
        wait(2.693)
        press('g',1.53)
        until('in the room',lambda d:d.get('downstairs'),18)
        capture('walk-tea')
        d=state()
        assert d['night_home']==day and d['lamp_message']==3 and not d['footpath'] and d['tender']==money,d
        (out/'walk.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
        # On a save from before the parlour, the first invitation is
        # still playing. Finish that conversation before walking out.
        press('t',.69)
        press('Escape',1.21)
        until('outside',lambda d:not d.get('downstairs'),8)
        press('5',1.16)
        press('Escape',1.26)
        capture('walk-out')
        d=state()
        assert d['night_home']==day and not d['downstairs'] and not d['footpath'] and d['tender']==money,d
        record('WEB PASS previous save, pier, pulses, jump, automatic save, resume in transit, arrival, matching lights, downstairs and street')
        return
    if parlour:
        day=state()['day']
        money=state()['tender']
        press('m',.41)
        capture('lamp-road')
        press('6',.48)
        until('the indoor room',lambda d:d.get('downstairs'),24)
        wait(.92)
        capture('lamp-welcome')
        press('t',.95)
        capture('lamp-start')
        press('1',.213)
        press('4',.332)
        press('8',.237)
        until('light at 3 stations',lambda d:d.get('tealights')==[0,3,7],32)
        wait(2.349)
        capture('lamp-guests')
        press('b',.51)
        capture('lamp-chart')
        press('ArrowRight',.42)
        capture('lamp-count')
        press('b',.346)
        press('r',.63)
        press('3',.42)
        press('s',.38)
        press('4',.82)
        capture('lamp-curtain')
        press('e',.74)
        assert state()['woven']==[2,3,0],state()
        press('f',1.197)
        capture('lamp-ring')
        until('sitting',lambda d:d.get('cupful')==day,25)
        wait(1.26)
        capture('lamp-toast')
        wait(6.99)
        press('t',2.18)
        capture('lamp-kitten')
        wait(2.41)
        press('t',1.27)
        press('f',1.43)
        capture('lamp-portrait')
        press('e',3.53)
        capture('lamp-hung')
        # The separate image is saved only in the local IDBFS folder.
        photo=page.evaluate(READ_LEDGER.replace('/windbell-1.json','/windbell-print-3.wbp')
            .replace('new TextDecoder().decode(row.value.contents)','row.value.contents.byteLength'))
        assert photo and int(photo)>8000,photo
        d=state()
        assert d['downstairs'] and d['lightbook']==1 and d['tender']==money,d
        (out/'waiting.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
        parlour()
        wait(1.17)
        capture('lamp-resume')
        press('x',1.49)
        capture('lamp-restored')
        press('e',1.131)
        press('g',1.37)
        capture('lamp-loft')
        p=state()
        assert not p['downstairs'] and len(p['indoors'])==3 and p['woven']==[2,3,0] and p['cupful']==day and p['tender']==money,p
        press('6',1.363)
        capture('lamp-down')
        press('Escape',1.22)
        capture('lamp-street')
        p=state()
        assert not p['indoors'] and not p['downstairs'] and p['tealights']==[0,3,7] and p['day']==day,p
        record('WEB PASS room, lamps, ledger, fabrics, tea, cat, print on disk',photo,'bytes, reload, loft and street')
        return
    if airmail:
        current=state()
        day=current['day']
        money=current['tender']
        press('m',.81)
        capture('stamp-road')
        press('7',9.3)
        capture('stamp-case')
        press('2',.43)
        press('e',2.84)
        capture('stamp-on')
        page.keyboard.down('Space')
        wait(2.55)
        page.keyboard.up('Space')
        capture('stamp-practice')
        press('e',.384)
        press('e',5.53)
        capture('stamp-slip')
        press('e',7.22)
        capture('stamp-tame')
        press('c',1.72)
        press('e',5.78)
        capture('stamp-air')
        press('r',.36)
        press('f',1.121)
        capture('stamp-hold')
        press('r',.25)
        press('v',5.281)
        capture('stamp-ship')
        wait(6.4)
        capture('stamp-head')
        until('Pu signs',lambda d:d.get('postbook')==[[day,2]],39)
        wait(.625)
        capture('stamp-reads')
        wait(3.87)
        press('v',.61)
        capture('stamp-album')
        press('Escape',.57)
        press('e',1.18)
        capture('stamp-walk')
        d=state()
        assert d['windmarks']==[0,day,0,0] and d['first_letter']==day and d['postmarks']==[0]*4 and d['tender']==money,d
        (out/'invited.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
        airmail()
        press('b',.46)
        press('v',.56)
        capture('stamp-saved')
        press('Escape',.42)
        p=state()
        assert all(d[key]==p[key] for key in ('day','phase','postbook','windmarks','postmarks','tender','first_letter'))
        record('WEB PASS invitation, mail flight, sea wind and reservation on reload')
        return
    if kite:
        credit=state()['tender']
        free=state()['earned']
        press('m',.59)
        capture('fish-map')
        press('0',.328)
        until('to the fork',lambda d:abs(d['player_pos'][0]+4.965)<.156 and abs(d['player_pos'][1]-22.142)<.156 and 'twins' in d,42)
        capture('twine')
        wait(1.718)
        press('t',.63)
        until('both airborne',lambda d:d.get('twins'),15)
        capture('leap')
        wait(1.618)
        capture('shore')
        press('2',.791)
        capture('two-girls')
        press('3',.64)
        capture('over')
        press('4',.64)
        capture('below')
        press('1',.59)
        for i in range(3):
            press('f',.36)
            until('find '+str(i+1),lambda d:d['earned']==free+i+1,28)
            capture('shell-'+str(i))
            wait(1.317)
        assert state()['shell_bits'].bit_count()==3 and state()['tender']==credit
        sequence=state()['sequence']
        press('e',.742)
        capture('peg')
        until('return to Xiaoman',lambda d:d['sequence']>sequence,8)
        wait(.93)
        capture('home')
        kite()
        capture('reopened')
        assert state()['twins'] and state()['earned']==free+3 and state()['tender']==credit
        assert not state()['shell_bits'] & ~sum(1<<j for j in [0,2,4,6,7])
        record('WEB PASS school and three shells saved',state()['shell_bits'])
        return
    if lantern:
        credit=state()['tender']
        press('m',.49)
        capture('stage-map')
        press('9',.583)
        until('to the cart',lambda d:d['player_pos'][1]>19.7 and d['player_pos'][0]>8 and 'lantern' in d,28)
        wait(1.04)
        capture('stage-here')
        press('e',1.16)
        for stage,seconds in enumerate([2.894,2.14,2.123,2.065,3.914,3.44,3.446]):
            assert state()['lantern']==stage
            if stage==6:press('x',.6)
            page.keyboard.down('Space')
            try:wait(seconds)
            finally:page.keyboard.up('Space')
            wait(.243)
            capture('stage-stop-'+str(stage))
            press('e',.611)
            until('to next scene '+str(stage),lambda d:d['lantern']==stage+1,3)
            assert state()['tender']==credit
        assert state()['red_ticket']
        wait(.971)
        press('b',.524)
        capture('stage-fare')
        press('b')
        press('e',2.541)
        wait(1.068)
        capture('stage-aboard')
        for j in range(3):press('f',1.67)
        capture('stage-wake')
        press('c',2.69)
        capture('stage-cat')
        press('e',1.113)
        until('back to the cart',lambda d:d['lantern']==8)
        capture('stage-gift')
        assert state()['tender']==credit and state()['red_ticket']
        (out/'whale.json').write_text(json.dumps(state()))
        lantern()
        capture('stage-after')
        assert state()['lantern']==8 and state()['tender']==credit
        press('9',1.774)
        press('e',3.892)
        press('4',2.678)
        capture('stage-encore')
        seq=state()['sequence']
        press('e',1.147)
        until('another return',lambda d:d['sequence']>seq)
        press('e',1.218)
        assert state()['lantern']==8 and state()['red_ticket']
        capture('stage-home')
        record('WEB PASS hand crank, 100 seats, flight and repeat access with the same balance')
        return
    if soda:
        credit=state()['tender']
        press('z',.61)
        until('reached the stand',lambda d:d['player_pos'][1]>18,22)
        wait(1.11)
        capture('soda-order')
        press('e',.89)
        capture('soda-counter')
        # A cup from the remaining lemon and honey, put it back,
        # then commit it again. Only the first press of the real capping
        # iron below should post anything to the baker's cellar.
        press('f',.946)
        capture('soda-pans')
        press('d',.387)
        capture('soda-cross')
        wait(.523)
        press('a',.868)
        press('d',.911)
        capture('soda-spoon')
        press('e',.631)
        for char in '122':press(char,.157)
        press('=',.32)
        press('z',.57)
        press('b',.46)
        capture('soda-log')
        press('b',.47)
        for char in '1111':press(char,.167)
        wait(.594)
        capture('soda-full')
        press('e',.946)
        capture('soda-ready')
        press('e',.367)
        capture('soda-fill')
        until('poured once',lambda d:d.get('cellar')==[[60,20,0,0]],14)
        assert state()['tender']==credit+3
        wait(2.84)
        capture('soda-offer')
        wait(3.97)
        capture('soda-receipt')
        press('b',.77)
        press('ArrowRight',.411)
        capture('soda-proof')
        press('ArrowRight',.493)
        press('6',.39)
        press('-',.62)
        capture('soda-trial')
        press('b',.63)
        press('r',.86)
        press('e',1.2)
        capture('soda-duplicate')
        press('e',1.62)
        capture('soda-letter')
        press('e',1.05)
        # Second buyer accepts the previous recipe. Sign it and refresh
        # while holding the actual bottle, before the receipt opens.
        press('e',1.2)
        press('e',.66)
        until('second receipt',lambda d:len(d['cellar'])==2,13)
        assert state()['tender']==credit+6
        wait(1.149)
        capture('soda-before-reload')
        soda()
        wait(.63)
        capture('soda-reload')
        press('z',2.36)
        capture('soda-third')
        press('e',.871)
        capture('soda-brought-forward')
        press('f',.942)
        press('d',.827)
        press('d',.846)
        capture('soda-for-flowers')
        press('a',.451)
        press('a',.852)
        press('Escape',.643)
        press('Escape',.91)
        wait(.683)
        d=state()
        assert d['cellar']==[[60,20,0,0]]*2 and d['tender']==credit+6
        (out/'soda.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
        record('WEB PASS soda orders, no repeated payment and reload')
        return
    if slips:
        from journey import excursion
        touch,click=slips
        def exchange(before,after):
            finger=page.context.new_cdp_session(page) if touch else None
            w,h=page.viewport_size.values()
            def point(phase,x):
                loc=[dict(x=x*w/1440,y=h*.408,id=0)]
                if touch:
                    if phase=='End':loc=[]
                    finger.send('Input.dispatchTouchEvent',dict(type='touch'+phase,touchPoints=loc))
                else:
                    page.mouse.move(loc[0]['x'],loc[0]['y'])
                    if phase=='Start':page.mouse.down()
                    if phase=='End':page.mouse.up()
            for withdraw in (True,False):
                point('Start',618)
                for x in (650,719,787,836):
                    point('Move',x)
                    wait(.05)
                wait(.31)
                capture('pull-back' if withdraw else 'wager')
                assert state()['tickets']==before
                if withdraw:
                    for x in (753,680,618):
                        point('Move',x)
                        wait(.067)
                point('End',618 if withdraw else 836)
                wait(.95)
                assert state()['tickets']==(before if withdraw else after)
                capture('still-seventeen' if withdraw else 'six-bags-more')
            click(1354,52)
            wait(.72)
            assert state()['tickets']==before
            # An equivalent operation using individual taps only.
            for x,y in ((1350,121),(618,343),(836,343)):
                click(x,y)
                wait(.43)
            assert state()['tickets']==before
            capture('confirm-the-exchange')
            click(1287,741)
            wait(.93)
            assert state()['tickets']==after
        d=excursion(press,capture,wait,until,press_until,state,exchange)
        until('signed reservation',lambda _:json.loads(page.evaluate(READ_LEDGER) or '{}').get('breakfast')==d['breakfast'],13)
        (out/'dining.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
        record('WEB PASS declined exchange, simultaneous handover, undo, tap through, board and serve',d['breakfast'])
        return
    if morning:
        from journey import milkround
        d=milkround(press,capture,wait,until,press_until,state,morning)
        (out/'breakfast.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
        record('WEB PASS four deliveries and four pinwheel colours, before and after reload')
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
        tide(1220,420)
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
    def handmade(i):
        # Take two real apricots for the lattice. On the next visit take
        # just one, then tap the pastry itself, to make a spiral instead.
        def pull(key,duration):
            page.keyboard.down(key)
            try: wait(duration)
            finally: page.keyboard.up(key)
        press('space',.54)
        press('e',3.41)
        capture('apricots'+str(i))
        weave(420,426)
        wait(.896)
        capture('filling'+str(i))
        assert len(state()['tray'])==i
        if not i: weave(1003,515)
        else: weave(710,431)
        until('pastry on board '+str(i),lambda d:len(d['tray'])==i+1,15)
        wait(2.15)
        capture('press'+str(i))
        if i==0:
            pull('w',1.31)
            wait(.663)
            capture('ribbons')
            pull('d',1.307)
        else:
            pull('s',1.868)
        wait(2.31)
        capture('plated'+str(i))
    d=play(press,capture,wait,until,press_until,state,mark,florist,skiff,handmade if weave else None,frills=frills,tally=tally)
    (out/'playthrough.json').write_text(json.dumps(d,ensure_ascii=False,indent=2),encoding='utf8')
    record('WEB PASS day one, income',d['earnings'])
    if frills:
        assert d['trimmings']==[0,0,0,0]
        record('WEB PASS claw, apricot, swallow, whale and last tea')
    if weave:
        record('WEB PASS handmade pie and roll, ten coins and reunion')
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
        if skiff:ok=ok and disk.get('paper_ship')==2
        if ok:
            record('IndexedDB checkpoint and synchronous copy both committed')
            break
        page.wait_for_timeout(300)
    else: raise AssertionError('no matching IndexedDB save')
