"""Exercise export, a clean recipient, refusal, acceptance and one-step undo.

The two ledgers are checkpoints made in previous playthrough tests. Only the
source and destination at boot are seeded. After that, controls and the Web
file picker are the only inputs.
"""
import json
import struct
import zlib


def unpack_ticket(path):
    raw = path.read_bytes()
    assert raw[:8] == b'\x89PNG\r\n\x1a\n'
    found = None
    p = 8
    while p < len(raw):
        n, typ = struct.unpack_from('>I4s', raw, p)
        data = raw[p + 8:p + 8 + n]
        assert zlib.crc32(typ + data) == int.from_bytes(raw[p + n + 8:p + n + 12], 'big')
        if typ == b'IHDR':
            assert struct.unpack_from('>II', data) == (1920, 912)
        if typ == b'iTXt' and data.startswith(b'Windbell journey v1\x00'):
            tag, flags = data.split(b'\0', 1)
            assert flags[:2] == bytes(2)
            lang, desc, words = flags[2:].split(b'\0', 2)
            assert lang == b'zh-CN' and found is None
            found = json.loads(words.decode('utf8'))
        p += 12 + n
    assert p == len(raw) and typ == b'IEND' and found is not None
    return found


def passage(paths, page, out, ready, capture, click, key, frames, record):
    source, host = [json.loads(p.read_text(encoding='utf8')) for p in paths]
    keys = ['phase', 'seconds', 'emblem', 'player_pos', 'day', 'tender', 'letters', 'tray']
    local = 'qinglan-windbell-1'
    backup = 'qinglan-windbell-previous-1'

    def get(name=local):
        return page.evaluate('key=>JSON.parse(localStorage.getItem(key))', name)

    def expect(saved, reference, exact=False):
        for k in keys:
            if k in ('seconds', 'player_pos') and not exact:
                continue
            if k == 'player_pos':
                assert all(abs(v - u) < 0.0001 for v, u in zip(saved[k], reference[k]))
            else:
                assert saved[k] == reference[k], (k, saved[k], reference[k])

    def boot():
        page.reload(wait_until='domcontentloaded')
        ready()
        frames(12)

    def choose(path):
        with page.expect_file_chooser(timeout=35000) as dialog:
            click(891, 714)
        dialog.value.set_files(str(path))
        frames(15)

    assert source['phase'] != host['phase'] or source['day'] != host['day']
    expect(get(), source, True)
    click(1194, 54)
    frames(12)
    capture('desk')
    click(1325, 352)
    frames(8)
    capture('new-view')
    with page.expect_download(timeout=45000) as result:
        click(549, 714)
    download = result.value
    assert download.suggested_filename.startswith('晴岚回程票-')
    printed = out/'issued.png'
    download.save_as(str(printed))
    ledger = unpack_ticket(printed)
    expect(ledger, source, True)
    assert ledger['ticket_view'] == source['day'] % 3
    frames(5)
    capture('issued-note')
    page.evaluate('host=>localStorage.setItem("qinglan-windbell-1",JSON.stringify(host))',host)
    boot()
    expect(get(),host,True)
    key('j')
    frames(10)
    capture('another-player')
    choose(out/'title.png')
    capture('ordinary-png')
    expect(get(),host,True)
    choose(printed)
    capture('candidate')
    expect(get(),host,True)
    click(378,719)
    frames(8)
    capture('cancel')
    expect(get(),host,True)
    assert not get(backup)
    # Keep the local book, try the visitor's day and print a photo from
    # that trip. A reload must reveal the host and no new backup.
    choose(printed)
    click(691,719)
    frames(30)
    capture('borrow')
    expect(get(),host,True)
    assert not get(backup)
    key('F2')
    frames(10)
    key('j')
    frames(14)
    click(720,714)
    frames(19)
    capture('personal-photo')
    click(380,714)
    frames(47)
    capture('personal-letter')
    with page.expect_download(timeout=65000) as issued:
        click(1060,714)
    card=out/'personal.png'
    issued.value.save_as(str(card))
    copy=unpack_ticket(card)
    expect(copy,source)
    assert copy['ticket_photo'] is True and copy['ticket_view']==(copy['day']-1)%3
    expect(get(),host,True)
    assert not get(backup)
    boot()
    expect(get(),host,True)
    assert not get(backup)
    key('j')
    frames(12)
    choose(card)
    capture('personal-arrival')
    expect(get(),host,True)
    click(1048,719)
    frames(24)
    expect(get(),source)
    expect(get(backup),host,True)
    capture('destination')
    boot()
    expect(get(),source)
    click(1194,54)
    frames(9)
    capture('spare')
    click(1060,714)
    frames(11)
    capture('read-spare')
    key('Enter')
    frames(19)
    expect(get(),host)
    expect(get(backup),source)
    capture('host-restored')
    record('WEB PASS ticket: PNG, picker, validation, cancel, temporary visit, photograph, recover and exchange back')

def trial(paths, page, out, ready, capture, click, key, frames, record):
    host, invitation = paths
    original = host.read_text(encoding='utf8')
    assert json.loads(original)['day'] > 1
    assert unpack_ticket(invitation)['tender'] == 10  # no. 12, at Tao's
    def check_host():
        assert page.evaluate("localStorage.getItem('qinglan-windbell-1')") == original
        assert page.evaluate("localStorage.getItem('qinglan-windbell-previous-1')") is None

    def carry(name):
        click(718, 505)
        frames(13)
        capture(name+'-print')
        with page.expect_download(timeout=48000) as result:
            click(1060, 714)
        ticket = out/(name+'.png')
        result.value.save_as(str(ticket))
        check_host()
        click(54, 54)
        frames(6)
        return unpack_ticket(ticket)

    check_host()
    click(301, 657)
    frames(7)
    click(1072, 224)
    frames(11)
    capture('one-day')
    click(1047, 685)
    frames(34)
    capture('a-spare')
    click(643, 588)
    frames(10)
    click(671, 460)
    frames(22)
    capture('ten-lit')
    check_host()
    click(1408, 229)
    frames(8)
    capture('pause-trial')
    roll = carry('sweet')
    assert roll['day'] == 1 and roll['tray'] == [0, 1, 0, 1] and roll['phase'] == 0, roll['tray']
    # Change stations within a running game. This reloads the Godot root
    # without a site reload. The old visit must not touch the next.
    click(589, 429)
    frames(6)
    click(1082, 335)
    frames(9)
    capture('night-card')
    click(1047, 685)
    frames(39)
    capture('night')
    click(1408, 229)
    frames(7)
    capture('night-pause')
    linked = carry('lamps')
    assert linked['home'] and linked['footpath'] and linked['day'] == 1
    click(719, 591)
    frames(31)
    capture('after-visit')
    check_host()
    # Test an invitation in a real PNG as well. It has two distinct uses.
    click(1194, 54)
    frames(10)
    with page.expect_file_chooser(timeout=35000) as dialog:
        click(891, 714)
    dialog.value.set_files(str(invitation))
    frames(13)
    capture('invitation')
    click(718, 720)
    frames(104)
    capture('tao')
    check_host()
    key('F2')
    frames(9)
    capture('tao-pause')
    copper = carry('hammer')
    assert copper['tender'] == 10 and copper['day'] == 1 and not copper['repaired']
    page.reload(wait_until='domcontentloaded')
    ready()
    frames(12)
    capture('my-day')
    check_host()
    record('Three guest visits left the original and spare intact')
    click(1194, 54)
    frames(10)
    with page.expect_file_chooser(timeout=35000) as dialog:
        click(891, 714)
    dialog.value.set_files(str(invitation))
    frames(15)
    click(1067, 720)
    frames(18)
    capture('kept')
    current = page.evaluate("JSON.parse(localStorage.getItem('qinglan-windbell-1'))")
    prior = page.evaluate("JSON.parse(localStorage.getItem('qinglan-windbell-previous-1'))")
    assert current['day'] == 1 and current['tender'] == 10
    for field in ('day','phase','tray','tender','seconds'):
        assert prior[field] == json.loads(original)[field]
    page.reload(wait_until='domcontentloaded')
    ready()
    frames(8)
    click(1194, 54)
    frames(11)
    click(1060, 714)
    frames(11)
    capture('restore-after-keep')
    click(892, 720)
    frames(20)
    capture('at-home')
    home = page.evaluate("JSON.parse(localStorage.getItem('qinglan-windbell-1'))")
    for field in ('day','phase','tray','tender'):
        assert home[field] == json.loads(original)[field]
    record("WEB PASS visits: split a pie, hold hands, carry three tickets, keep and reverse Tao's invitation")

def guest_controls(paths, page, capture, click, key, frames, touch, stop=0):
    """Call the PNG picker from the title. Use normalized screen contacts."""
    host, invitation = paths
    original = host.read_text(encoding='utf8')
    assert json.loads(original)['day'] > 1
    def check_host():
        assert page.evaluate("localStorage.getItem('qinglan-windbell-1')") == original
        assert page.evaluate("localStorage.getItem('qinglan-windbell-previous-1')") is None

    def wait(seconds):
        page.evaluate("""sec=>new Promise(done=>{
            let last=performance.now();
            function step(t){
                sec-=Math.min(.101,Math.max(.0,(t-last)/1000));
                last=t;
                if(sec>0)requestAnimationFrame(step);
                else done();
            }
            requestAnimationFrame(step);
        })""",seconds)

    w,h = page.viewport_size.values()
    finger = page.context.new_cdp_session(page) if touch else None
    def move(phase, x, y):
        x,y = x*w,y*h
        if touch:
            p = [dict(x=x,y=y,id=0)] if phase!='End' else []
            finger.send('Input.dispatchTouchEvent',dict(type='touch'+phase,touchPoints=p))
        else:
            page.mouse.move(x, y)
            if phase=='Start':page.mouse.down()
            if phase=='End':page.mouse.up()

    def pull(x,y,u,v):
        move('Start',x,y)
        for i in range(1,10):
            move('Move', x+(u-x)*i/9, y+(v-y)*i/9)
            wait(.036)
        move('End',u,v)

    check_host()
    if stop:
        if stop == 17:
            click(301,657) if touch else key('t')
            wait(.524)
            capture('front')
            click(1126,112) if touch else key('v')
            wait(.768)
            capture('reverse')
        else:
            # Leave the in-game printer. Re-enter on the same page.
            click(54,54)
            wait(.663)
            click(589,429)
            wait(.543)
            capture('again')
            if touch:
                pull(.34,.48,.68,.43)
                wait(.626)
                capture('turn-out')
                pull(.64,.46,.33,.48)
                wait(.626)
                capture('turn-back')
        click(1040,173+54*(stop-10)) if touch else key(str(stop-9))
        wait(.497)
        capture('surface-'+str(stop))
        click(1047,685) if touch else key('e')
        frames(29)
        return check_host, wait, pull
    key('j')
    wait(.51)
    with page.expect_file_chooser(timeout=35000) as dialog:
        click(891, 714)
    dialog.value.set_files(str(invitation))
    frames(15)
    capture('invitation')
    click(718, 720)
    return check_host, wait, pull


def homecoming(paths, page, out, ready, capture, click, key, frames, record, touch):
    """No. 12, through the PNG picker just as a visitor gets it.
    Use only visible controls to visit Tao, mount the eye and ring.
    A second PNG can be carried home without replacing the host's day.
    """
    assert unpack_ticket(paths[1])['tender'] == 10
    check_host, wait, pull = guest_controls(paths, page, capture, click, key, frames, touch)
    wait(3.86)
    capture('from-counter')
    check_host()
    # This is a trial. The journey on the printed repair invitation starts
    # automatically. A second guide signal on the way would cancel it.
    wait(10.6)
    capture('to-tao')
    key('e')
    wait(2.81)
    capture('workbench')
    key('Escape')
    wait(1.42)
    key('t')
    wait(13.4)
    capture('hold')
    pull(.336,.609,.513,.303)
    wait(.94)
    capture('attached')
    for i in range(3):
        direction=1 if i!=1 else -1
        pull(.503,.763,.503+direction*.263,.759)
        wait(.624 if i<2 else 1.824)
        capture('strike'+str(i+1))
    check_host()
    key('Escape')
    wait(1.89)
    capture('sailing')
    key('Enter')
    wait(1.23)
    key('t')
    wait(18.91)
    capture('welcome')
    key('Escape')
    wait(6.42)
    capture('day')
    key('Escape')
    wait(.78)
    key('F2')
    wait(.72)
    capture('stop')
    key('j')
    wait(1.21)
    capture('print')
    with page.expect_download(timeout=48000) as downloaded:
        click(1060, 714)
    path=out/'at-home.png'
    downloaded.value.save_as(str(path))
    got=unpack_ticket(path)
    assert got['home'] and got['rang'] and got['repaired'] and got['tender']==0
    page.reload(wait_until='domcontentloaded')
    ready()
    frames(11)
    capture('unchanged')
    check_host()
    record("WEB PASS three strikes, reunion, a new ticket and the original day preserved")


def flowerboat(paths, page, out, ready, capture, click, key, frames, record, touch):
    """No. 13. Move the same honey between two drinks. Leave the shop
    with two lights and an unaltered receipt, even after shelling out
    for a third jar and giving it back.
    """
    earlier = unpack_ticket(paths[1])
    assert len(earlier['cellar']) == 3 and not earlier['flowerboat']
    check_host, wait, pull = guest_controls(paths, page, capture, click, key, frames, touch)
    wait(1.41)
    capture('seafront')
    click(1306, 52)
    wait(1.42)
    capture('first-sight')
    pull(.382, .598, .548, .362)
    wait(1.47)
    capture('third-glass')
    pull(.548, .362, .443, .36)
    wait(1.31)
    capture('one-flower')
    click(458, 292)
    wait(1.28)
    capture('both')
    click(883, 290)
    wait(1.39)
    click(1151, 52)
    wait(.81)
    capture('net-proceeds')
    click(1128, 706)
    wait(.36)
    click(111, 754)
    wait(1.16)
    capture('ready')
    click(1279, 754)
    wait(1.792)
    capture('bloom')
    click(1306, 52)
    wait(1.31)
    click(935, 583)
    wait(1.172)
    click(337, 756)
    wait(.83)
    click(1280, 755)
    wait(.965)
    capture('floating')
    click(53, 52)
    wait(.863)
    capture('counter')
    check_host()
    key('F2')
    wait(.761)
    key('j')
    wait(.946)
    with page.expect_download(timeout=48000) as downloaded:
        click(1060, 714)
    path = out/'two-lights.png'
    downloaded.value.save_as(str(path))
    got = unpack_ticket(path)
    assert got['flowerboat'], 'No parade in the printed ticket'
    assert got['cellar']==earlier['cellar'] and got['tender']==earlier['tender']
    page.reload(wait_until='domcontentloaded')
    ready()
    frames(11)
    capture('unchanged')
    check_host()
    record("WEB PASS reopened No.13, lit the float, carried a stamped invitation home, kept the host ledger")


def postmark(paths, page, out, ready, capture, click, key, frames, record, touch):
    """A raised palm is a gesture rather than a fifth sale."""
    before = unpack_ticket(paths[1])
    assert before['tender'] == 9 and before['flour_dab'] == 1
    assert 'lane:postmark' not in before['tutorial']
    keep, wait, drag = guest_controls(paths, page, capture, click, key, frames, touch)
    wait(3.94)
    capture('back-for-a-moment')
    click(1193, 634) if touch else click(720, 703)
    wait(1.89)
    capture('first-customer')
    click(799, 461)
    wait(1.21)
    click(723, 451)
    wait(1.37)
    capture('waiting-for-me')
    drag(.405, .71, .542, .378)
    wait(.694)
    capture('flour')
    wait(1.483)
    capture('cheek')
    wait(.826)
    click(713, 614)
    wait(1.287)
    click(814, 412)
    wait(.906)
    capture('one-short')
    keep()
    key('F2')
    wait(.777)
    key('j')
    wait(1.024)
    with page.expect_download(timeout=48000) as downloaded:
        click(1060, 714)
    path = out/'opening-day.png'
    downloaded.value.save_as(str(path))
    after = unpack_ticket(path)
    assert 'lane:postmark_flour' in after['tutorial']
    assert after['tutorial'].count('lane:postmark') == 1
    assert all(after[tag] == before[tag] for tag in ('day', 'tray', 'sold', 'tender', 'earned'))
    page.reload(wait_until='domcontentloaded')
    ready()
    frames(11)
    capture('unchanged')
    keep()
    record("WEB PASS reopened No.14, traded a high five, kept the nine-coin till, protected the host")


def solstice(paths, page, out, ready, capture, click, key, frames, record, touch, mould=False):
    """Two sweet rolls use a whole coin's worth of fruit more than they earn."""
    before = unpack_ticket(paths[1])
    assert before['day'] == 5 and int(before['departures']) & 16
    assert before['tray'] == [0, 1, 0, 1]
    keep, wait, drag = guest_controls(paths, page, capture, click, key, frames, touch)
    wait(3.49)
    capture('fare')
    drag(797/1440, 588/810, 943/1440, 588/810)
    wait(1.87)
    capture('extra')
    keep()
    if mould:
        assert before['archive'][0][:4] == [4, 1, 3, 12]
        for _ in range(3):
            click(718, 676) if touch else key('Backspace')
            wait(.567)
        capture('empty')
        click(937, 369) if touch else key('q')
        wait(1.269)
        capture('press')
        drag(.63, .44, .36, .47)
        wait(.846)
        capture('old-price')
        assert before['archive'][2][:4] == [2, 0, 4, 8]
        click(1074, 733) if touch else key('ArrowRight')
        wait(.947)
        capture('picnic-day')
        drag(721/1440, 583/810, 823/1440, 438/810)
        wait(1.694)
        capture('enamel')
        drag(.51, .395, .55, .453)
        wait(.868)
        capture('unpressed')
        drag(.472, .36, .484, .698)
        wait(3.502)
        capture('buns')
        keep()
    key('F2')
    wait(.777)
    key('j')
    wait(1.03)
    with page.expect_download(timeout=48000) as downloaded:
        click(1060, 714)
    path = out/'15-sun.png'
    downloaded.value.save_as(str(path))
    after = unpack_ticket(path)
    assert after['tray'] == ([1, 1, 1, 1] if mould else [0, 0, 0]), after['tray']
    if mould:
        assert after['trimmings'] == [0, 0, 11, 0], after['trimmings']
        assert 'press:swallow' in after['tutorial']
    assert all(after[tag] == before[tag] for tag in ('day', 'phase', 'tender', 'earned', 'departures', 'archive', 'first_bake'))
    page.reload(wait_until='domcontentloaded')
    ready()
    frames(12)
    capture('unchanged')
    keep()
    if mould:
        record("WEB PASS No.15, joined two rolls, reprinted the four picnic rolls, a swallow on the third, and returned home")
    else:
        record("WEB PASS No.15, joined a pair of halves on day five, printed the new tray, protected home save")


def raincheck(paths, page, out, ready, capture, click, key, frames, record, touch):
    """Serve Pu by bicycle. The rider's optional second ring is not a sale."""
    before = unpack_ticket(paths[1])
    assert before['wheels'][3] and before['vanes'] == before['doorbells'] == 0
    assert before['run_sheet'] == [[1, 0, 1, 2, 0, 1], 0, False]
    keep, wait, drag = guest_controls(paths, page, capture, click, key, frames, touch)
    wait(2.284)
    capture('rain')
    click(1058, 733) if touch else key('t')
    wait(5.244)
    capture('red-flag')
    click(1289, 733) if touch else key('Space')
    wait(.634)
    capture('parcel')
    click(1289, 733) if touch else key('Space')
    wait(1.927)
    capture('purple')
    wait(1.712)
    capture('post')
    keep()
    key('F2')
    wait(.775)
    key('j')
    wait(1.162)
    capture('proof')
    with page.expect_download(timeout=48000) as downloaded:
        click(1060, 714)
    path = out / '16-first-leaf.png'
    downloaded.value.save_as(str(path))
    after = unpack_ticket(path)
    assert after['wheels'][3] and after['vanes'] == after['doorbells'] == 32
    assert after['run_sheet'] == [before['run_sheet'][0], 32, False]
    assert all(after[k] == before[k] for k in ('bags','tender','day','phase','breakfast','archive','earned'))
    page.reload(wait_until='domcontentloaded')
    ready()
    frames(12)
    capture('unchanged')
    keep()
    record('WEB PASS one parcel, a purple paper vane, exact fare and untouched host')


def letters(paths, page, out, ready, capture, click, key, frames, record, touch, turn_page=False):
    """Two stops from the same route. Use real finger or mouse movement."""
    host, station, home = paths
    before = unpack_ticket(station)
    assert before['vanes']==45 and before['tickets']==[0,0,[0,1,2,1,0,2]]
    check, wait, pull = guest_controls([host,station],page,capture,click,key,frames,touch,17 if turn_page else 0)
    wait(3.74)
    capture('station')
    if touch:
        pull(122/1440,290/810,91/1440,365/810)
    else:
        key('v')
    wait(2.75)
    capture('two-letters')
    pull(.435,.452,.701,.457)
    wait(.452)
    capture('pass')
    wait(2.42)
    capture('same-fare')
    check()
    key('F2')
    wait(.818)
    key('j')
    wait(1.379)
    capture('new-names')
    with page.expect_download(timeout=54000) as item:
        click(1060, 714)
    path = out/'17-two-wings.png'
    item.value.save_as(str(path))
    after = unpack_ticket(path)
    assert after['tickets']==[0,0,[0,1,0,1,2,2]]
    assert all(after[k]==before[k] for k in ('bags','tender','day','phase','vanes','run_sheet','doorbells'))
    if not turn_page:
        page.reload(wait_until='domcontentloaded')
        ready()
        frames(12)
        check()
        capture('second-title')
    before = unpack_ticket(home)
    assert before['wheels'][3] and before['vanes']==63 and before['bags']==49 and before['tender']==24
    check, wait, pull = guest_controls([host,home],page,capture,click,key,frames,touch,18 if turn_page else 0)
    wait(2.288)
    capture('door')
    click(1289,733) if touch else key('Space')
    wait(1.052)
    capture('wings')
    wait(2.563)
    capture('ribbon')
    wait(2.376)
    capture('horn')
    wait(3.254)
    capture('handlebar')
    check()
    key('F2')
    wait(.874)
    key('j')
    wait(1.473)
    with page.expect_download(timeout=54000) as item:
        click(1060, 714)
    path = out/'18-after-the-bell.png'
    item.value.save_as(str(path))
    after = unpack_ticket(path)
    assert after['wheels'][3] and all(after[k]==before[k] for k in ('bags','tender','day','phase','vanes','run_sheet','doorbells'))
    check()
    if turn_page:
        click(54,54)
        wait(.773)
        click(719,591)
        frames(33)
        capture('after-leaves')
        check()
    record('WEB PASS two equal orders, new contact, six letters, 49 bags and untouched local store', 'two pages' if turn_page else 'file picker')
