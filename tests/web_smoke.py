"""Playwright smoke test of a locally exported Godot Web package.

A disposable browser profile and loopback server keep existing saves separate.
Use --touch to exercise real touch events, with no mouse emulation in Godot.
"""
from pathlib import Path
from http.server import ThreadingHTTPServer
from threading import Thread
from playwright.sync_api import sync_playwright
import argparse,functools,json,shutil,sys,time,traceback
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'tools'))
from serve import Handler

parser=argparse.ArgumentParser()
parser.add_argument('--root',type=Path,default=root/'build/site')
parser.add_argument('--out',type=Path,default=root/'build/qa/web')
parser.add_argument('--chromium',default=shutil.which('chromium') or None)
parser.add_argument('--path',default='',help='Local preview path from server root')
parser.add_argument('--touch',action='store_true')
parser.add_argument('--roof',action='store_true',help='Play on the ridge before the Web download completes')
parser.add_argument('--size',default='960x540')
parser.add_argument('--short',action='store_true')
parser.add_argument('--watercolour',action='store_true',help="Sit for a watercolour, paint on the box, download it and hang it by the bakery")
parser.add_argument('--prints',action='store_true',help='Mount a portrait and check the selection after reopening the web game')
parser.add_argument('--mark',action='store_true',help='Make a shop mark, sell a second batch and check the printed parcels')
parser.add_argument('--stroll',type=Path,help='Walk the evening road to tea with Mum from a previous closed shop')
parser.add_argument('--parlour',type=Path,help='Visit the downstairs room, share tea, pin the portrait and return from a previous save')
parser.add_argument('--bonnet',action='store_true',help='Hop with the harbour gull and carry on to the repair shop')
parser.add_argument('--loaf',type=Path,help='Check the original No. 03 invitation, walk right to Pu and hand him his roll')
parser.add_argument('--meadow',type=Path,help='Start a copy of an outdoor save at the verge, jump in the flowers, walk down the slope and resume')
parser.add_argument('--skylens',type=Path,help='Catch a portrait in a thermal, download it and fly on to the roof')
parser.add_argument('--updraft',type=Path,help='Fly the lighthouse updraft from a day-two save, land and reopen the letter')
parser.add_argument('--airmail',type=Path,help='Invite Pu from a day-two save, fly a detour, then reopen the book on disk')
parser.add_argument('--kite',type=Path,help='Resume on day two, fly the pair of kites, pick up shells and return')
parser.add_argument('--lantern',type=Path,help='Resume a day-two save, perform, fly, collect a mobile and return')
parser.add_argument('--soda',type=Path,help='Resume a day-two playthrough.json, sell at the soda counter and reload')
parser.add_argument('--slips',type=Path,help='Use a previous --mark parcels.json to exchange tickets, serve dinner and verify the reservation')
parser.add_argument('--morning',type=Path,help='Resume an unmodified dining.json from a previous --dining run and deliver breakfast')
parser.add_argument('--dining',action='store_true',help='After day two restore the tram, issue tickets and serve four passengers')
parser.add_argument('--skiff',action='store_true',help='Change the wrapping paper, fold a boat for the captain, play at tea and check the next morning')
parser.add_argument('--florist',action='store_true',help='Make a corsage, reload, pin it and turn the logbook cover at the dock')
parser.add_argument('--tide',action='store_true',help='Reach the hermit crabs through the map, follow the chain and check the saved result')
parser.add_argument('--voyage',action='store_true',help='Play through day one and the first voyage to Lemon Island')
parser.add_argument('--picnic',action='store_true',help='Play through two full days with lunch service and an assignment trial')
parser.add_argument('--passage',nargs=2,type=Path,metavar=('SOURCE','DESTINATION'),help='Issue a PNG from one playthrough and exchange it for another')
parser.add_argument('--postmark',nargs=2,type=Path,metavar=('HOST','INVITATION'),help='Give Pu a high five, export his stamp and return to the host')
parser.add_argument('--letters',nargs=3,type=Path,metavar=('HOST','STATION','HOME'),help='Spin the pinwheel, move the 26th bag, hear the shop answer and keep the original save')
parser.add_argument('--raincheck',nargs=2,type=Path,metavar=('HOST','INVITATION'),help='Ride from invitation 16, ring twice and export a purple paper vane')
parser.add_argument('--mould',action='store_true',help='In --solstice, clear the moulded tray and revisit an earlier recipe')
parser.add_argument('--solstice',nargs=2,type=Path,metavar=('HOST','INVITATION'),help='Load a fifth-day guest ticket, join two halves and print a new copy')
parser.add_argument('--flowerboat',nargs=2,type=Path,metavar=('HOST','INVITATION'),help='Use a guest pass to light the evening float, sail and print')
parser.add_argument('--homecoming',nargs=2,type=Path,metavar=('HOST','INVITATION'),help='Carry the repaired bell with a guest pass, drag the eye and ring it')
parser.add_argument('--turn-page',action='store_true',help='With --letters, use the second page of the timetable instead of opening PNGs')
parser.add_argument('--trial',nargs=2,type=Path,metavar=('HOST','INVITATION'),help='Sample three excursions without overwriting the local traveller')
parser.add_argument('--musicbox',type=Path,help='Unwind the music box, save a photo, and follow its route')
parser.add_argument('--tally',action='store_true',help='Read the ten shutters and use the unspent sheaf to split the second pie')
parser.add_argument('--frills',action='store_true',help='Place four offcuts at the baking table and check the receipts')
parser.add_argument('--weave',action='store_true',help='Play day one and use the rolling pin to make both recipes by hand')
parser.add_argument('--journey',action='store_true',help='Play through day one and use the clockwork duck on day two')
parser.add_argument('--gamepad',action='store_true',help='Use standard gamepad events and analogue baking in the second day pass')
parser.add_argument('--boat',type=int,default=0,help='Cap the late Web shipment at KiB/s, e.g. 350')
parser.add_argument('--shipment',action='store_true',help='Interrupt the second Web package twice and recover without refreshing')
parser.add_argument('--gl',action='store_true',help='Use native GL through ANGLE under X11')
args=parser.parse_args()
if args.mould and not args.solstice:parser.error('Use --mould with --solstice HOST INVITATION')
if args.dining:args.mark=True
site=args.root.resolve()
out=args.out.resolve()
out.mkdir(exist_ok=True,parents=True)
prefix=args.path.strip('/')
path=prefix+'/' if prefix else ''
assert (site/prefix/'index.html').is_file(),f'export the Web preset to {site}'
errors=[]
since=time.time()
def record(*values):
    print('%7.2f'%(time.time()-since),*values,flush=True)
def run(browser,url):
    w,h=map(int,args.size.split('x'))
    page=browser.new_page(viewport={'width':w,'height':h},has_touch=args.touch,locale='zh-CN')
    page.set_default_timeout(240000)
    if args.skylens:args.updraft=args.skylens
    page.on('pageerror',lambda e:errors.append(str(e)))
    crossing=None
    if args.shipment:
        from shipment import Crossing
        crossing=Crossing(page,record)
    def failure(request):
        if crossing and crossing.expected(request):return
        errors.append(str(request.url)+' '+str(request.failure))
    page.on('requestfailed',failure)
    def note(msg):
        if msg.type in ('warning','error') or any(k in msg.text for k in ('Windbell','OpenGL','Godot')):
            record(msg.type,msg.text[:460])
        if any(x in msg.text for x in ('SCRIPT ERROR','FATAL','Parse Error','Error compiling','Linking program failed','SHADER ERROR')): errors.append(msg.text)
    page.on('console',note)
    wait=page.wait_for_timeout
    def click(x,y):
        if args.touch:page.touchscreen.tap(x*w/1440,y*h/810)
        else:page.mouse.click(x*w/1440,y*h/810)
    def key(k):
        page.keyboard.press(k)
    def next_frames(count=3):
        period=page.evaluate('''count=>new Promise(done=>{let r=performance.now(),left=count;function step(t){if(left-->0)requestAnimationFrame(step);else done((t-r)/count)}requestAnimationFrame(step)})''',count)
        record('presentation frame, ms',round(period,2))
    def capture(name):
        page.screenshot(path=str(out/(name+'.png')))
        record(name)
    def ready():
        page.wait_for_selector('#gate',state='detached')
        wait(660)
        record('ready',page.title())
    try:
        if args.loaf:
            from return_ticket import unpack_ticket
            # The opening snapshot of this original guest pass still has
            # the old spot by the oven. Load it as a regular save, so the
            # walk over to Pu is entirely under the player's control.
            seed=unpack_ticket(args.loaf)
            assert seed['day']==1 and seed['phase']==2 and seed['tray']==[0,1,0,1]
            assert seed['sold']==[] and abs(seed['player_pos'][1]-.745)<.001
            page.add_init_script("if (location.protocol==='http:' && !localStorage.getItem('qinglan-windbell-1')) localStorage.setItem('qinglan-windbell-1',"+json.dumps(json.dumps(seed))+");")
        if args.meadow:
            # Seed a new, isolated profile with the walking camera from
            # brush_past.gd. The original file and the town are untouched.
            seed=json.loads(args.meadow.read_text(encoding='utf8'))
            assert seed['home'] and seed['phase']==0 and not seed['indoors'] and seed['delivered']
            seed['player_pos']=[6.71,12.60,-0.392699,2.748893,.253,3.03]
            page.add_init_script("if (location.protocol==='http:' && !localStorage.getItem('qinglan-windbell-1')) localStorage.setItem('qinglan-windbell-1',"+json.dumps(json.dumps(seed))+");")
        if args.passage or args.trial or args.postmark or args.letters or args.raincheck or args.solstice or args.flowerboat or args.homecoming or args.musicbox:
            raw=([args.musicbox] if args.musicbox else args.passage or args.trial or args.postmark or args.letters or args.raincheck or args.solstice or args.flowerboat or args.homecoming)[0].read_text(encoding='utf8')
            page.add_init_script("if (location.protocol === 'http:' && !localStorage.getItem('qinglan-windbell-1')) localStorage.setItem('qinglan-windbell-1',"+json.dumps(raw)+");")
        if args.slips or args.morning or args.soda or args.lantern or args.kite or args.airmail or args.parlour or args.stroll or args.updraft:
            prev=(args.slips or args.morning or args.soda or args.lantern or args.kite or args.airmail or args.parlour or args.stroll or args.updraft).read_text(encoding='utf8')
            player=json.loads(prev)
            if args.updraft:
                assert player['home'] and player['delivered'] and 6 not in player['letters'] and player['phase']==0 and not player['indoors']
            elif args.slips:
                assert player['phase']==4 and player['day']==2 and player['tender']==8
                assert not player['wind_car'] and not player['tickets'] and not player['breakfast']
            elif args.morning:
                assert player['breakfast']==[2,[1,0,1,2,0,1]]
            elif args.stroll:
                assert player['home'] and 'footpath' not in player and player['phase']==4 and not player['indoors'] and not player.get('outdoor')
            elif args.parlour:
                assert player['home'] and 'tealights' not in player and player['phase']==0 and not player['indoors']
            elif args.airmail:
                assert player['home'] and not player.get('postbook') and player['phase']==0 and not player['indoors']
            elif args.kite:
                assert player['delivered'] and not player.get('twins') and not player['shell_bits'] and player['phase']==0 and not player['indoors']
            elif args.lantern:
                assert player['home'] and not player.get('lantern') and player['phase']==0 and not player['indoors']
            elif args.soda:
                assert player['home'] and not player.get('cellar') and player['phase']==0 and not player['indoors']
            page.add_init_script("if (location.protocol === 'http:' && !localStorage.getItem('qinglan-windbell-1')) localStorage.setItem('qinglan-windbell-1',"+json.dumps(prev)+");")
        # Hold a local PCK request once, leaving the curtain available
        # even on a warm machine. Subsequent page loads proceed normally.
        downloads=[]
        if args.gamepad:
            import gamepad
            page.add_init_script(gamepad.INSTALL)
        if args.roof:
            page.route('**/index.pck*',lambda route:downloads.append(route),times=1)
        page.goto(url,wait_until='domcontentloaded')
        if args.roof:
            page.wait_for_function("WindbellRoof.arrived",timeout=27000)
            page.evaluate('''() => {
                let hello=WindbellRoof.hello;
                window.delivered=0;
                WindbellRoof.hello=()=>window.delivered=hello();
            }''')
            click(1042,507)
            page.wait_for_function("WindbellRoof.pet>0",timeout=12000)
            assert len(downloads)==1,downloads
            capture('roof')
            downloads[0].continue_()
        if crossing:crossing.restore(capture,args.touch)
        if args.boat>0:
            from shipment import check_wake
            size=page.evaluate("window.WindbellStock.rooms")
            check_wake(page,args.boat,size,capture,record)
        ready()
        if crossing:crossing.verify()
        if args.roof:
            assert page.evaluate('window.delivered')==1
            record("A seed came down with the kitten")
        capture('title')
        next_frames(7)
        if args.gamepad:
            gamepad.run(page, out, capture, record)
            assert not errors, errors[:4]
            return
        if args.postmark:
            from return_ticket import postmark
            postmark(args.postmark,page,out,ready,capture,click,key,next_frames,record,args.touch)
            assert not errors,errors[:4]
            return
        if args.letters:
            from return_ticket import letters
            letters(args.letters,page,out,ready,capture,click,key,next_frames,record,args.touch,args.turn_page)
            assert not errors,errors[:4]
            return
        if args.raincheck:
            from return_ticket import raincheck
            raincheck(args.raincheck,page,out,ready,capture,click,key,next_frames,record,args.touch)
            assert not errors,errors[:4]
            return
        if args.solstice:
            from return_ticket import solstice
            solstice(args.solstice,page,out,ready,capture,click,key,next_frames,record,args.touch,args.mould)
            assert not errors,errors[:4]
            return
        if args.flowerboat:
            from return_ticket import flowerboat
            flowerboat(args.flowerboat,page,out,ready,capture,click,key,next_frames,record,args.touch)
            assert not errors,errors[:4]
            return
        if args.homecoming:
            from return_ticket import homecoming
            homecoming(args.homecoming,page,out,ready,capture,click,key,next_frames,record,args.touch)
            assert not errors,errors[:4]
            return
        if args.trial:
            from return_ticket import trial
            trial(args.trial,page,out,ready,capture,click,key,next_frames,record)
            assert not errors,errors[:4]
            return
        if args.passage:
            from return_ticket import passage
            passage(args.passage,page,out,ready,capture,click,key,next_frames,record)
            assert not errors,errors[:4]
            return
        click(382,572)
        if args.meadow or args.loaf or args.bonnet:
            def stride(s):
                page.evaluate("""seconds=>new Promise(resolve=>{
                    let last=performance.now();
                    function frame(now) {
                        seconds-=Math.min(.112,Math.max(0,(now-last)/1000));
                        if(seconds<=.0) return resolve();
                        last=now;
                        requestAnimationFrame(frame);
                    }
                    requestAnimationFrame(frame);
                })""",s)
            def read():
                return json.loads(page.evaluate("localStorage.getItem('qinglan-windbell-1')"))
            def read_card():
                from visit_web import READ_LEDGER
                meta="""(() => {
                    const a=row.value.contents;
                    const v=new DataView(a.buffer,a.byteOffset,a.byteLength);
                    const end=8+v.getUint32(4,true);
                    const card=JSON.parse(new TextDecoder().decode(a.subarray(8,end)));
                    return [card.day,card.place,v.getUint16(end),a.length-end];
                })()"""
                frame=page.evaluate(READ_LEDGER.replace('/windbell-1.json','/windbell-print-0.wbp')
                    .replace('new TextDecoder().decode(row.value.contents)',meta))
                return frame
            if args.bonnet:
                def choose(action,x,y):
                    if args.touch:click(x,y)
                    else:key(action)
                stride(1.149)
                choose('Escape',1353,60)
                stride(3.747)
                capture('gull-waiting')
                choose('Space',1353,709)
                stride(1.469)
                capture('first-echo')
                choose('Space',1353,709)
                stride(2.885)
                choose('p',63,279)
                stride(.42)
                capture('gull-perched')
                choose('f',916,725)
                stride(.492)
                capture('gull-close')
                choose('q',166,725)
                stride(1.279)
                capture('gull-frame')
                choose('e',1069,640)
                stride(1.137)
                choose('c',1283,78)
                stride(.516)
                capture('on-the-hat')
                choose('t',113,59)
                stride(3.621)
                capture('gull-guide')
                stride(9.779)
                capture('first-parcel')
                choose('Escape',1353,70)
                stride(1.521)
                capture('gull-dock')
                for i in range(100):
                    if (read() or {}).get('delivered'):break
                    wait(129)
                data=read()
                assert data['delivered'] and data['tender']==0 and data['day']==1,data
                frame=read_card()
                assert frame and frame[:3]==[1,'借我停一会儿',0xffd8] and frame[3]>8000,frame
                assert not errors,errors[:4]
                record('WEB PASS two jumps, a visitor on the hat, photo print and delivery at the quay',frame)
                return
            if args.loaf:
                stride(1.673)
                capture('at-rack')
                page.keyboard.down('d')
                try:
                    stride(1.917)
                finally:
                    page.keyboard.up('d')
                stride(1.569)
                capture('point')
                stride(.24)
                key('p')
                stride(.51)
                capture('candid')
                key('r')
                stride(.48)
                capture('candid-reverse')
                key('q')
                next_frames(9)
                capture('place-in-frame')
                key('e')
                stride(1.63)
                capture('mounted')
                key('p')
                stride(.6)
                before=read()
                assert before['phase']==2 and not before['sold'] and before['tender']==0
                key('e')
                stride(1.49)
                capture('lifting')
                stride(6.314)
                capture('first-order')
                assert read()['phase']==3 and not read()['sold']
                key('3')
                stride(1.939)
                receipt=read()
                capture('first-roll')
                assert receipt['sold']==[1] and receipt['tender']==2, (receipt['sold'],receipt['tender'])
                page.reload(wait_until='domcontentloaded')
                ready()
                click(382,572)
                stride(1.94)
                capture('same-tray')
                other=read()
                for k in ('sold','tender','tray','day','phase','first_bake'):
                    assert other[k]==receipt[k],k
                assert not errors,errors[:4]
                frame=read_card()
                assert frame and frame[:3]==[1,'趁热吃的甜卷',0xffd8] and frame[3]>8000,frame
                record('WEB PASS from original No. 03 to Pu with D, portrait, first sale and reload',frame,other['sold'],other['tender'])
                return
            stride(1.49)
            capture('flowers')
            key('Space')
            stride(.20)
            capture('jump')
            stride(.45)
            capture('landing')
            page.keyboard.down('w')
            try:
                stride(.454)
            finally:
                page.keyboard.up('w')
            stride(.323)
            capture('along')
            stride(.857)
            capture('after')
            key('Escape')
            stride(.495)
            walked=read()
            assert walked['sequence']>seed['sequence'] and walked['player_pos'][1]>13.,walked['player_pos']
            for k in ('archive','day','tender','phase','gates','tray'):
                assert walked[k]==seed[k],k
            page.reload(wait_until='domcontentloaded')
            ready()
            click(382,572)
            stride(1.198)
            capture('after-reload')
            key('Escape')
            stride(.47)
            other=read()
            assert other['sequence']>walked['sequence']
            assert all(abs(a-b)<.25 for a,b in zip(walked['player_pos'][:2],other['player_pos'][:2]))
            assert not errors,errors[:4]
            record('WEB PASS jumped on turf, crossed the verge, paused and resumed at',other['player_pos'][:2])
            return
        if args.musicbox:
            from miniature import play as clockwork
            clockwork(page,out,capture,click,key,next_frames,record,args.touch)
            assert not errors,errors[:4]
            return
        if args.slips:
            from visit_web import travel
            travel(page,out,capture,record,slips=(args.touch,click))
            assert not errors,errors[:4]
            return
        if args.morning or args.florist or args.soda or args.lantern or args.kite or args.airmail or args.parlour or args.stroll or args.updraft:
            from visit_web import travel
            def resume():
                page.reload(wait_until='domcontentloaded')
                ready()
                click(382,572)
                next_frames(15)
            mode='updraft' if args.updraft else 'stroll' if args.stroll else 'parlour' if args.parlour else 'airmail' if args.airmail else 'kite' if args.kite else 'lantern' if args.lantern else ('morning' if args.morning else ('soda' if args.soda else 'florist'))
            travel(page,out,capture,record,skylens=bool(args.skylens),**{mode:resume})
            assert not errors,errors[:4]
            return
        if args.tide or args.mark or args.journey or args.tally or args.frills or args.weave or args.voyage or args.picnic or args.skiff:
            from visit_web import travel
            travel(page,out,capture,record,args.voyage,args.picnic,click if args.tide else None,click if args.mark else None,args.dining,skiff=args.skiff,weave=click if args.weave else None,frills=click if args.frills else None,tally=click if args.tally else None)
            assert not errors,errors[:4]
            page.reload(wait_until='domcontentloaded')
            ready()
            click(382,572)
            next_frames(14)
            capture("tide-reload" if args.tide else "day-two-reload")
            if args.skiff:
                d=page.evaluate("()=>JSON.parse(localStorage.getItem('qinglan-windbell-1'))")
                assert d['day']==2 and d['paper_ship']==2 and 10 in d['letters']
                record('WEB PASS paper boat recovered on day two')
            if args.mark:
                d=page.evaluate("()=>JSON.parse(localStorage.getItem('qinglan-windbell-1'))")
                assert d['day']==2 and d['phase']==4 and len(d['emblem'])==2
                if args.dining:
                    assert d['breakfast']==[2,[1,0,1,2,0,1]] and d['wind_car'] and d['bags']==0
                    key('b')
                    next_frames(7)
                    capture('ledger-reload')
                    key('j')
                    next_frames(6)
                    capture('dining-reload')
                else:
                    key('m')
                    next_frames(6)
                    capture("mark-reload")
                record('WEB PASS second batch and shop mark recovered')
            if args.tide:
                key('m')
                next_frames(5)
                capture("remembered-cove")
                d=page.evaluate("()=>JSON.parse(localStorage.getItem('qinglan-windbell-1'))")
                assert d['neighbours']==3 and d['day']==1,d
                record('WEB PASS three moves and a return to the bay')
            assert not errors,errors[:4]
            return
        next_frames(7)
        capture('bell')
        if args.touch: click(1353,60)
        else: key('Escape')
        next_frames(7)
        wait(1610)
        capture('world')
        if args.watercolour:
            def span(n):
                start=time.monotonic()
                next_frames(n)
                wait(max(5,round(n*115-(time.monotonic()-start)*1000)))
            key('8')
            span(53)
            capture('sitter')
            key('c')
            span(39)
            key('f')
            span(6)
            capture('respond')
            key('e')
            span(40)
            capture('drawing')
            # Pixel coordinates here are relative to the usual 16:9 tablet.
            click(334,761)
            span(2)
            page.mouse.move(.363*w,.25*h)
            page.mouse.down()
            page.mouse.move(.39*w,.678*h,steps=12)
            span(3)
            capture('wet')
            page.mouse.up()
            span(4)
            page.mouse.click(.824*w,.35*h)
            span(4)
            capture('tint')
            key('t')
            span(17)
            capture('wash')
            with page.expect_download(timeout=40000) as photo:key('p')
            download=photo.value
            assert download.suggested_filename.startswith('Qinglan-Painting-')
            file=out/'sheet.png'
            download.save_as(str(file))
            import struct
            with file.open('rb') as f:
                assert f.read(8)==bytes.fromhex('89504e470d0a1a0a')
                f.seek(16)
                dims=struct.unpack('>II',f.read(8))
            assert dims in [(1296,800),(972,600)] and file.stat().st_size>101000,dims
            span(4)
            key('e')
            span(4)
            capture('frame')
            key('e')
            span(14)
            capture('window')
            span(37)
            capture('leaving')
            saved="()=>JSON.parse(localStorage.getItem('qinglan-windbell-1'))"
            data=page.evaluate(saved)
            assert data['day']==1 and 'art_window' in data['tutorial'] and not data['delivered'],data
            page.reload(wait_until='domcontentloaded')
            ready()
            click(382,572)
            span(14)
            capture('loaf')
            assert 'art_window' in page.evaluate(saved)['tutorial']
            key('8')
            span(38)
            key('e')
            span(37)
            key('e')
            span(4)
            capture('replace')
            assert not errors,errors[:4]
            record("WEB PASS painting from the street, PNG download, shop window and reload",dims)
            return
        if args.prints:
            key('p')
            next_frames(4)
            if args.touch: click(169,78)
            else:key('v')
            next_frames(9)
            if args.touch: click(1283,78)
            else:key('c')
            next_frames(5)
            capture('bystander')
            if args.touch:
                click(1361,351)
                next_frames(3)
                click(1361,351)
            else:page.mouse.wheel(0,-400)
            next_frames(6)
            capture('hold')
            if args.touch: click(87,405)
            else:key('b')
            next_frames(5)
            capture('near')
            if args.touch: click(166,725)
            else:key('q')
            next_frames(6)
            capture('first-look')
            key('Escape')
            next_frames(5)
            if args.touch: click(169,78)
            else:key('v')
            next_frames(5)
            key('3')
            next_frames(22)
            capture('pose')
            with page.expect_download(timeout=60000) as photo:
                if args.touch: click(720,724)
                else: key('Space')
            download=photo.value
            assert download.suggested_filename.startswith('Windbell-')
            file=out/'keepsake.png'
            download.save_as(str(file))
            import struct
            with file.open('rb') as f:
                assert f.read(8)==bytes.fromhex('89504e470d0a1a0a')
                f.seek(16)
                pw,ph=struct.unpack('>II',f.read(8))
            record('saved image size',pw,ph)
            assert max(pw,ph)>=1920 and abs(pw/ph-w/h)<.004
            next_frames(4)
            if args.touch: click(166,725)
            else: key('q')
            next_frames(7)
            capture('mount')
            click(1069,640)
            next_frames(6)
            capture('saved-photo')
            key('Escape')
            next_frames(6)
        if args.short:
            assert not errors,errors[:4]
            return
        if args.touch: click(1328,50)
        else: key('m')
        next_frames(3)
        capture('island')
        # The wide atlas has its own close target at (1355, 51.5).
        if args.touch: click(1355,52)
        else: key('Escape')
        next_frames(2)
        saved="()=>JSON.parse(localStorage.getItem('qinglan-windbell-1'))"
        before=page.evaluate(saved)
        assert before and before["introduced"] and before["player_pos"],before
        if args.touch:
            finger=page.context.new_cdp_session(page)
            def contact(stage,y):
                finger.send('Input.dispatchTouchEvent',dict(type=stage,touchPoints=[dict(x=w*.136,y=h*y,id=0)] if y is not None else []))
            contact('touchStart',.849)
            contact('touchMove',.617)
            next_frames(17)
            contact('touchEnd',None)
        else:
            page.keyboard.down('w')
            next_frames(17)
            page.keyboard.up('w')
        next_frames(3)
        capture('walk')
        click(1394,50)
        next_frames(4)
        capture('pause')
        paused=page.evaluate(saved)
        pos=paused['player_pos'][:2]
        distance=sum((x-y)**2 for x,y in zip(pos,before['player_pos'][:2]))**.5
        record("walked",round(distance,2),"m",paused["steps"]-before["steps"],"steps",pos)
        assert paused['sequence']>before['sequence'] and distance>.38 and paused['steps']>before['steps'],(before['player_pos'],pos)
        click(589,429)
        next_frames(4)
        wait(3300)
        manual=page.evaluate(saved)
        assert manual['sequence']>paused['sequence'] and manual['player_pos'][:2]==pos,"manual save"
        page.reload(wait_until='domcontentloaded')
        ready()
        capture('reload')
        again=page.evaluate(saved)
        assert again and again['sequence']>=manual['sequence'] and again['player_pos'][:2]==pos,"reload lost the walk"
        click(382,572)
        next_frames(12)
        capture('continued')
        if args.prints:
            key('p')
            next_frames(4)
            key('4')
            next_frames(27)
            key('q')
            next_frames(8)
            capture('two-photos')
            key('Escape')
            next_frames(4)
            # Do not wait even one explicit frame between shutter and
            # escape. The frame chooser may close, a PNG must survive.
            with page.expect_download(timeout=60000) as snap:
                key('Space')
                key('Escape')
            again=snap.value
            assert again.suggested_filename.startswith('Windbell-')
            latest=out/'instant.png'
            again.save_as(str(latest))
            with latest.open('rb') as f:
                assert f.read(8)==bytes.fromhex('89504e470d0a1a0a')
                f.seek(16)
                assert struct.unpack('>II',f.read(8))==(pw,ph)
                f.seek(-8,2)
                assert f.read(4)==b'IEND'
            next_frames(4)
            capture('after-camera')
    except Exception:
        traceback.print_exc()
        if not page.is_closed():
            capture('failure')
            record(page.locator('body').inner_text()[:450])
        raise
    finally:
        page.close()
    assert not errors,errors[:4]
    record('Web input and reload test done')
if args.boat>0:
    from shipment import on_a_slow_boat
    Handler=on_a_slow_boat(Handler,args.boat)
with ThreadingHTTPServer(('127.0.0.1',0),functools.partial(Handler,directory=str(site))) as server:
    Thread(target=server.serve_forever,daemon=True).start()
    try:
        with sync_playwright() as pw:
            graphics=['--ignore-gpu-blocklist','--use-gl=angle','--use-angle=gl'] if args.gl else ['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader']
            b=pw.chromium.launch(headless=not args.gl,executable_path=args.chromium,
                args=graphics+['--disable-dev-shm-usage','--disable-background-timer-throttling'])
            try:run(b,'http://127.0.0.1:%d/'%server.server_port+path)
            finally:b.close()
    finally:server.shutdown()

