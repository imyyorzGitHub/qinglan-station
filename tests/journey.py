"""Play an exported game via ordinary controls. The same walk can be used
with an X11 window or a locally served Web build in an isolated browser.
These functions read the game’s own autosaves, never edit them.
"""

def play(press, shot, wait, until, press_until, state, mark=None, florist=None, skiff=False, weave=None, frills=None, tally=None):
    shot('opening')
    press('Escape',.76)
    until('chapter start',lambda d:d.get('introduced'))
    press('m',.64)
    shot('map')
    press('Return',12.7)
    shot('first-delivery')
    press('Escape',.43)
    until('parcel arrived',lambda d:d.get('delivered'))
    press('t',13.7)
    shot('source')
    press_until('1','inlet',lambda d:d.get('gates',[3])[0]==0,30)
    for piece,level in [(2,1),(2,2),(3,2)]:
        press(str(piece),.5)
        until('turn '+str(piece),lambda d:d['gates'][piece-1]==level)
    until('water on',lambda d:d.get('water'))
    wait(1.54)
    shot('waterwheel')
    press('Escape',.85)
    press('t')
    until('flour',lambda d:d.get('milled'),15)
    wait(.84)
    shot('mill')
    for i in range(3):
        mask=1<<i
        press('t')
        until('shaking '+str(i),lambda d:d['shaken']&mask,14)
        wait(1.52)
        shot('fruit'+str(i))
        for _ in range(2):
            old=state()['fruit_bits']
            if (old&(3<<(2*i)))==(3<<(2*i)): break
            press('t')
            until('fruit '+str(i),lambda d:d['fruit_bits']!=old,6)
            wait(.64)
        assert state()['picked'][i]
    press('t',4.38)
    press_until('1','first_pie',lambda d:len(d['tray'])==1,12)
    shot('prep')
    press('BackSpace',.58)
    until('ingredients refunded',lambda d:not d['tray'])
    press('b',.5)
    shot('ledger')
    press('b',.37)
    if tally:
        for i in range(3):
            press('1',.86)
            until('pie '+str(i+1),lambda d:len(d['tray'])==i+1,12)
        wait(.831)
        shot('no-fruit')
        assert state()['tray']==[0,0,0] and not state()['tender']
        tally(797,587)
        wait(.426)
        shot('second-pie')
        wait(1.7)
        tally(643,588)
        wait(.745)
        shot('one-sheaf')
        tally(671,460)
        until('split the pie',lambda d:d['tray']==[0,1,0,1],10)
        assert not state()['tender']
        wait(1.437)
        shot('ten-up')
    for i,k in enumerate('' if tally else '1212'):
        if weave and i<2:
            weave(i)
            assert state()['tray']==[0,1][:i+1] and state()['flour_dab']==1
            continue
        if i==1:
            press('space',.81)
            shot('roller')
        press(k,.57)
        until('recipe '+str(i),lambda d:len(d['tray'])==i+1,13)
        if i==1:
            assert state()['flour_dab']==1
            wait(1.08)
            shot('fold')
            press('Return',.68)
    if frills:
        wait(.568)
        frills(937,369)
        wait(.932)
        shot('moulds')
        for j,style in enumerate((3,2,1,4)):
            if j:
                frills(1322,429)
                wait(.861)
            slot=(3+j)%4
            frills((521,657,786,921)[style-1],260)
            until('stamp '+str(slot),lambda d:d['trimmings'][slot]==8+style,8)
            wait(1.09)
            shot('cake'+str(j))
        assert state()['trimmings']==[10,9,12,11]
        frills(719,748)
        wait(.931)
    shot('tray')
    press('Return',.74)
    until('tray taken',lambda d:d['phase']==1)
    assert state()['tray']==[0,1,0,1]
    press('t',1.89)
    shot('bake')
    until('baked gently',lambda d:d['phase']==2,35)
    wait(1.1)
    press('t')
    until('counter open',lambda d:d['phase']==3,13)
    wait(1.69)
    for j in range(4):
        d=state()
        available=[i for i in range(4) if i not in d['sold']]
        intended=available[(1+2*j)%len(available)]
        key=str(4-intended)
        shot('customer'+str(j))
        if skiff and j==3:
            wait(1.41)
            press('v',1.513)
            press('2',.534)
            shot('origami')
            press('t',3.72)
            shot('tricorn')
            wait(6.68)
            shot('paper-boat')
            press_until('e','paper boat on plate',lambda d:d.get('paper_ship')==2)
            wait(.637)
            assert len(state()['sold'])==3
            shot('plate')
        press_until(key,'serve'+str(j),lambda d:len(d['sold'])==j+1,22)
        wait(1.84)
        if frills:
            assert state()['trimmings'][state()['sold'][-1]]==(9,10,11,12)[j]
            shot('chosen'+str(j))
    until('sold out',lambda d:d['phase']==4 and d['tender']==10)
    wait(2.26)
    shot('till')
    if florist:
        press('m',.74)
        shot('invitation')
        press('u',14.41)
        shot('waxpaper')
        for kind in ['1','2','3','4','c','r']:
            press(kind,.48)
        shot('posy')
        press('space',1.54)
        shot('bow')
        wait(2.571)
        shot('tied')
        press('e',1.354)
        until('flowers in pocket',lambda d:d.get('bouquet'))
        wax=state()['bouquet']
        assert wax[0]==1 and [r[0] for r in wax[1]]==[0,1,2,3]
        assert state()['tender']==10
        florist()
        wait(1.042)
        assert state()['bouquet']==wax
        shot('pocket-reload')
    press('t',14.7 if florist else 12.95)
    shot('repair')
    wait(1.47)
    press('e',1.36)
    shot('planishing')
    if florist:
        press('r',1.89)
        shot('listen-again')
        wait(2.99)
    else:wait(4.86)
    shot('new-tongue')
    assert not state()['repaired'] and state()['tender']==10
    press('e',.621)
    shot('handover')
    press('Escape',.51)
    until('paid',lambda d:d.get('repaired') and d.get('tender')==0)
    press('t',13.61)
    shot('bell')
    press('space',1.67)
    shot('copper')
    for i in range(3):
        press('space',1.54)
    until('rang',lambda d:d.get('rang'))
    wait(1.73)
    press('Escape',1.85)
    shot('ship')
    press('Return',1.21)
    press('t',13.42)
    shot('reunion')
    wait(6.58)
    shot('mother')
    if florist:
        # Check the captain’s first two replies, including the
        # silence after 'the second time', then switch back to waiting.
        press('t',4.148)
        shot('auto')
        wait(3.2)
        shot('answer')
        wait(2.062)
        press('t',.71)
        shot('deck')
    press('Escape',1.55)
    if florist:
        wait(.66)
        shot('lapel')
        wait(4.53)
        shot('diary')
        press('e',1.233)
        shot('pressed')
        press('e',2.17)
        shot('recognize')
        press('Escape',1.689)
        assert state()['bouquet']==wax
    until('home',lambda d:d.get('home'))
    shot('home')
    wait(5.68)
    shot('last')
    press('g',10.64)
    shot('folding_table')
    press('e',1.26)
    until('window seat',lambda d:any(p[0]==6 for p in d['purchases']))
    shot('seaside')
    if skiff:
        assert state()['paper_ship']==2
        press('f',1.629)
        shot('shove')
        wait(3.037)
        shot('return')
        wait(3.314)
    for name in ['pour','tea','toast','share']:
        if name=='toast':press('r',.43)
        press('e',1.447)
        shot(name)
        wait(4.837)
    until('letter from mum',lambda d:10 in d['letters'])
    if frills:assert state()['trimmings']==[10,9,12,11]
    wait(7.31)
    shot('knot')
    assert state()['tender']==0
    press('Escape',.82)
    press('t',12.9)
    shot('loft')
    if mark:
        press('i',2.43)
        shot('inkbox')
        press('1')
        press('e',1.07)
        shot('printing')
        wait(1.84)
        shot('cat')
        press('4')
        press('c')
        press('-')
        press('-')
        mark(876,302)
        wait(2.58)
        shot('apricot_blossom')
        press('f',1.84)
        shot('draped')
        press('r',1.54)
        shot('noren')
        press('e',1.17)
        until('seal attached',lambda d:len(d.get('emblem',[]))==2)
        pieces=state()['emblem']
        assert pieces[0]==[0,0,4,0,256,256]
        assert pieces[1][:4]==[3,1,2,0] and pieces[1][4]>300 and pieces[1][5]<220
    press('t',3.46)
    shot('sleep')
    press('Return',2.)
    until('morning',lambda d:d.get('day')==2)
    d=state()
    assert d['archive'][0][3]==10 and d['trades']==0
    assert d['phase']==0 and d['water'] and d['home'] and d['tray']==[]
    shot('morning')

    return d

def collect(press, shot, wait, until, press_until, state):
    assert state()['day']==2 and not state()['departures']
    press('n',1.96)
    shot('duck')
    press('Return',4.12)
    shot('attic')
    for i in range(4):press('1',.62)
    shot('offer')
    press('Return',2.94)
    shot('train')
    until('first stamp',lambda d:d.get('departures')==2,10)
    wait(5.7)
    press('Escape',1.47)
    shot('street')
    press('n',2.87)
    shot('errands')
    press('q',.76)
    shot('shortest')
    press('Return',1.15)
    for i in range(3): press('space',.53)
    until('departure',lambda d:len(d.get('delivery',[]))==5,16)
    wait(1.06)
    press('space',1.11)
    shot('errand')
    until('one stop',lambda d:d.get('milled') or d.get('fruit_bits'),25)
    shot('loaded')
    press('r',1.18)
    press('space',1.27)
    until('returned',lambda d:not d.get('delivery') and d.get('fruit_bits')==63 and d.get('milled'),65)
    wait(1.39)
    shot('welcome')
    press('Return',3.23)
    press_until('1','baking again',lambda d:len(d['tray'])==1,15)
    wait(.61)
    shot('bakery')
    d=state()
    assert d['tray']==[0] and d['tender']==0
    return d


def voyage(press, shot, wait, until, press_until, state, hold):
    """Take the family boat out and fulfil the order in a packaged build."""
    assert state()['day']==2 and not state().get('shipments')
    wait(1.91)
    press('o')
    until('on the boat',lambda d:d.get('deck',[0])[:1]==[1],28)
    wait(2.56)
    shot('deck')
    wait(5.91)
    press('t',6.09)
    shot('swallows')
    press('f',1.39)
    shot('silverwing')
    until('island',lambda d:d.get('deck',[])[:1]==[2],72)
    wait(8.32)
    shot('island')
    press('f',14.24)
    shot('soda')
    press('1',.87)
    press('2',.87)
    shot('lemon')
    press('Return',1.04)
    shot('glasses')
    until('toast',lambda d:d.get('soda'),13)
    assert 11 in state()['letters']
    wait(.89)
    for key,qty in [('1',1),('n',2),('3',3)]:
        press(key)
        until('collect '+key,lambda d:len(d['freight'])==qty,23)
        wait(1.28)
        shot('basket'+str(qty))
    manifest=state()['freight']
    assert manifest==[0,3,2],manifest
    press('m',.64)
    shot('hold')
    press('m',.44)
    press('r')
    until('embark',lambda d:d.get('deck',[])[:1]==[1],34)
    wait(8.28)
    press('t',4.76)
    shot('return')
    until('port',lambda d:d.get('crates')==manifest and d.get('deck')==[],78)
    wait(1.56)
    shot('harbor')
    d=state()
    before=d['tender']
    press('o')
    until('open galley',lambda d:bool(d.get('catering')),27)
    wait(1.26)
    shot('table')
    press('2',.86)
    # Release on the event. A slower renderer needs longer in wall time.
    hold('space','iron locked',lambda d:d['catering'][2]==1)
    wait(.86)
    for idx,kind in enumerate([0,0,1]):
        if not kind:
            press('1',.72)
            hold('space','glass full',lambda d:d['catering'][1]==1)
            wait(.84)
            shot('cup'+str(idx+1))
        else:
            until('cake ready',lambda d:d['catering'][3]>=7.78,10)
            wait(.91)
        press(str(kind+1),1.17)
        until('tray '+str(idx+1),lambda d:len(d['catering'][0])==idx+1)
        assert state()['tender']==before
    assert state()['catering'][5]>.1
    wait(.66)
    shot('tray_complete')
    press('Return',1.96)
    shot('captain')
    until('settled',lambda d:d.get('shipments')==1,10)
    wait(.89)
    shot('receipt')
    press('b',.51)
    press('Up',.43)
    shot('overweight')
    press('Escape',.47)
    press('Return',.92)
    d=state()
    assert d['tender']==before+14 and d['last_run']==[2,2,1] and d['island_income']==14
    assert d['phase']==0 and not (d['crates'] or d['freight'] or d['catering'] or d['deck'])
    press('b',.5)
    press('o',.51)
    shot('freight_book')
    press('Escape',.49)
    press('Escape',.83)
    return d

def luncheon(press,shot,wait,until,press_until,state):
    """From the courier's first pie to the first sewn patch. Use the
    in-game keys. All assertions read the unmodified player save."""
    assert state()['tray']==[0] and state()['day']==2
    for n,key in enumerate('212',2):
        press_until(key,'bun'+str(n),lambda d:len(d['tray'])==n)
    press('Return',.9)
    until('packed for the school',lambda d:d['phase']==1)
    press('t',1.97)
    shot('second_oven')
    until('second batch',lambda d:d['phase']==2,43)
    wait(1.37)
    shot('signpost')
    press('f',.45)
    until('table laid',lambda d:len(d.get('outdoor',[]))==2,24)
    wait(3.12)
    shot('seating')
    for i,key in enumerate('1234'):
        press(key,.79)
        until('chair '+str(i+1),lambda d:len(d['outdoor'][1])==i+1,7)
    wait(2.86)
    shot('sit')
    press('2',1.31)
    shot('exchange')
    press('1',.98)
    until('changed places',lambda d:d['outdoor'][1]==[1,0,2,3],7)
    wait(3.47)
    shot('matched')
    press('e',.68)
    until('lunch',lambda d:d['phase']==3,17)
    for n,chair in enumerate('4213',1):
        press_until(chair,'paid_at_table'+chair,lambda d:len(d['sold'])==n,16)
        wait(.83)
        shot('share'+chair)
        wait(2.1)
    d=state()
    assert d['phase']==4 and not d['outdoor'] and d['dining']==[2,[1,0,2,3]]
    assert d['tender']==8 and d['patches']==2
    wait(2.17)
    shot('four_chairs')
    press('b',.66)
    shot('permutation')
    press('1',.41)
    press('h',.42)
    shot('assignment')
    press('Escape',.5)
    press('e',1.372)
    assert d['dining']==state()['dining']
    shot('pack_up')
    return state()

def parcels(press,shot,wait,until,press_until,state):
    """Re-open on day two with yesterday’s hand-printed shop mark."""
    assert state()['tray']==[0] and state()['day']==2
    design=state()['emblem']
    assert len(design)==2 and design[0][0]==0 and design[1][0]==3
    for n,key in enumerate('212',2):
        press_until(key,'brioche'+str(n),lambda d:len(d['tray'])==n)
    press('Return',.89)
    until('proofed',lambda d:d['phase']==1)
    press('t',1.91)
    shot('second_oven')
    until('second batch',lambda d:d['phase']==2,43)
    wait(1.37)
    shot('new_sign')
    press('t',1.41)
    until('second opening',lambda d:d['phase']==3,15)
    wait(1.73)
    for n in range(4):
        market=state()
        rack=[i for i in range(4) if i not in market['sold']]
        item=rack[(market['day']+2*n)%len(rack)]
        press_until(str(4-item),'gift'+str(n),lambda d:len(d['sold'])==n+1,18)
        shot('gift'+str(n))
        wait(2.01)
    d=state()
    assert d['emblem']==design and d['phase']==4 and d['tender']==8
    shot('takeaway')
    return d

def excursion(press,shot,wait,until,press_until,state,swap=None):
    """Drive the real input path from the bakery door to the overlook.
    Every step reads the app's own current save, with no injected fixtures.
    """
    wait(5.26)
    press('m',.68)
    shot('where-is-the-tram')
    press('r',7.56)
    shot('windmill-road')
    press_until('r','tram repaired',lambda d:d.get('wind_car'),36)
    wait(3.72)
    shot('windmill-station')
    press('f',1.42)
    shot('invitations')
    roster=[1,0,1,2,0,1]
    for n in ('13346' if swap else '13446'):
        press(n,.389)
    if swap:
        before=[0,0,[1,0,2,1,0,1]]
        until('seventeen bags',lambda d:d.get('tickets')==before,16)
        wait(.64)
        shot('initial-list')
        swap(before,[0,0,roster])
    until('issued slips',lambda d:d.get('tickets')==[0,0,roster],16)
    wait(.53)
    shot('tickets')
    press('e',1.671)
    until('boarding',lambda d:d.get('tickets')==[1,0,roster],14)
    shot('boarding')
    wait(4.161)
    press('f',2.17)
    shot('table-railway')
    until('first delivery',lambda d:bool(d.get('tickets') and d['tickets'][1]),27)
    shot('first-delivery')
    until('reservations',lambda d:d.get('breakfast')==[2,roster],85)
    wait(2.491)
    shot('all-together')
    press('b',.63)
    shot('confirmed')
    press('h',.4)
    shot('binary-model')
    press('Escape',.62)
    press('e',.73)
    press('e',.95)
    shot('return-platform')
    d=state()
    assert d['breakfast']==[2,roster] and d['tender']==0 and not d['tickets'] and d['wind_car'] and d['bags']==0
    return d

def milkround(press,shot,wait,until,press_until,state,resume):
    d=state()
    assert d['day']==2 and d['phase']==4 and d['bags']==0
    cash=d['tender']+5
    guestlist=d['breakfast'][1]
    shot('after-dinner')
    press('t',13.162)
    shot('loft')
    press('t',3.376)
    shot('bed')
    press('Return',1.873)
    until('dawn',lambda save:save['day']==3)
    shot('dawn')
    saved=state()
    assert saved['bags']==23 and saved['run_sheet']==[guestlist,0,False] and saved['tender']==cash
    wait(4.431)
    shot('borrow')
    press('y',3.439)
    shot('ride')
    until('bicycle',lambda d:d.get('wheels') and d['wheels'][3])
    bells=0
    for who,ride in [(5,4.86),(3,6.864),(0,23.94),(2,18.63)]:
        press('t',ride)
        shot('to-%d'%who)
        press('space',.948)
        shot('courier-%d'%who)
        if who in (5,0):
            press('space',.117)
        wait(1.72)
        bells|=1<<who
        until('receipt at '+str(who),lambda d:d.get('doorbells')==bells,8)
        assert state()['run_sheet']==[guestlist,bells,False] and state()['tender']==cash
        shot('drop-%d'%who)
        if who in (3,2):
            wait(1.637)
            press('space',.284)
        until('neighbour replied '+str(who),lambda d:d.get('vanes')==bells,6)
        assert state()['run_sheet']==[guestlist,bells,False] and state()['tender']==cash
        wait(2.624)
        shot('leaf-%d'%who)
        if who==5:
            wait(1.147)
            resume()
            shot('back-on-bike')
            assert state()['wheels'][3] and state()['doorbells']==32 and state()['vanes']==32
    press('t',12.671)
    shot('home')
    press('e',2.73)
    until('park',lambda d:d['wheels'] and not d['wheels'][3])
    shot('kerb')
    resume()
    shot('finish')
    d=state()
    assert d['tender']==cash and d['bags']==23 and d['doorbells']==45 and d['vanes']==45 and d['day']==3
    press('b',.437)
    press('j',.581)
    shot('bill')
    return d
