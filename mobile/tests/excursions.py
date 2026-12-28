"""An evening in town and the following morning.

Only the initial post-credits day is injected. Use the actual map, dialog,
ticket taker, tap controls and all storage transactions after that. The
solutions are read from probe functions, not hard-coded into production UI.
"""
import argparse
from pathlib import Path

from chapter import Touch
from mobile_page import browser

AFTER = """
P.change({story:5,home:true,water:3,flour:1,knead:1,fruit:63,tray:[0,0,1,1],trim:[0,0,0,0],phase:4,coins:10,sold:15,take:10,first:[2,2,10,1],memo:[[1,2,2,10,10,1]],hung:true,rings:3});P.landHere(-2.761,2.297,.171);P.toVillage(true);
"""


def scroll(g,control):
    visible=g.page.evaluate("""id=>{
        const node=document.querySelector('button.place-link[data-id='+id+']')||
                   document.querySelector('button[data-id='+id+']');
        if(!node)return false;
        node.scrollIntoView({block:'center'});return true;
    }""",control)
    assert visible,(control,g.hud())


def visit(g,key,stage):
    g.expect('town')
    g.tap('chart')
    scroll(g,'where-'+key)
    g.drive('where-'+key)
    if g.page.evaluate('P.stage.key')=='chat':g.meet()
    g.expect(stage)


def resume(g):
    g.settle()
    g.reload()
    g.tap('begin')
    g.check("!P.mixer.canStream||P.mixer.loops[0].name===P.mixer.track")
    g.expect('town')


def train(g):
    visit(g,'loft','rail')
    g.tap('depart')
    g.check('!P.stage.running && !P.book.expeditions.tickets')
    quote=g.page.evaluate('P.certificate(P.book.day)')
    for i,n in enumerate(quote):
        for _ in range(n):g.tap('plus'+str(i))
    g.tap('depart',1.17)
    g.check('P.stage.running && P.book.expeditions.tickets===1')
    g.step(4.51)
    g.tap('proof')
    g.expect('ticket')
    g.tap('leave')
    g.check('P.stage.offer.green')
    g.tap('leave')
    g.expect('town')
    print('Train',g.events,quote)


def soda(g):
    p=g.page
    visit(g,'su','soda')
    previous=p.evaluate('P.book.coins')
    for i in range(7):
        g.check(f"P.stage.ship==={i} && !P.stage.practice")
        target=p.evaluate('P.stage.proof.choice')
        q=p.evaluate("P.stage.q")
        for j,n in enumerate(q):
            if n:
                g.tap('tap'+str(j))
                g.tap('empty')
        for j,n in enumerate(target):
            if n:
                g.tap('tap'+str(j))
                if n==p.evaluate("P.freeMarks(P.stage.card,P.stage.q,P.stage.pick)"):
                    g.tap('full')
                else:
                    for _ in range(n//10):g.tap('litre')
                    for _ in range(n%10):g.tap('more')
        assert p.evaluate('P.stage.q')==target
        if i==2:
            resume(g)
            visit(g,'su','soda')
            assert p.evaluate('P.stage.q')==target
        g.tap('cap',.76)
        g.tap('press',.68)
        g.step(1.09)
        g.check(f"P.stage.mode==='note' && P.book.expeditions.cellar.length==={i+1}")
        scroll(g,'onward')
        g.tap('onward')
        print('Ship',i+1,target,g.events)
    g.expect('town')
    g.check(f"P.book.expeditions.perfect===127 && P.book.coins==={previous}+Math.floor(P.receipts(P.book.expeditions.cellar)/1000)")
    visit(g,'su','soda')
    g.check("P.stage.mode==='logbook' && P.stage.closed")
    scroll(g,'archive0')
    g.tap('archive0')
    g.check("P.stage.ship===0 && P.stage.practice")
    credit=p.evaluate('P.book.coins')
    g.tap('cap',.76)
    g.tap('press',.68)
    g.step(1.09)
    g.check(f"P.book.coins==={credit} && P.book.expeditions.cellar.length===7")
    g.tap('leave')
    g.expect('town')


def play(g):
    p=g.page
    visit(g,'gu','stage')
    for i in range(8):
        g.check(f"P.stage.part==={i}")
        for _ in range(12):
            if p.evaluate('P.stage.ready'):break
            g.tap('turn',.39)
        g.check('P.stage.ready')
        if i==2:
            for _ in range(4):g.tap("turn",.39)
        if i==6:g.tap("paw")
        g.tap("go",.6)
        if i==2:
            resume(g)
            visit(g,'gu','stage')
            g.check("P.stage.x>4")
    g.expect('whaleride')
    g.step(2.64)
    for i in range(5):
        g.check('P.stage.close')
        g.tap('ring',6.369 if i<4 else .1)
        g.check(f'P.stage.score==={i+1}')
    g.check('P.book.expeditions.shows===8 && P.book.expeditions.pawPaid')
    g.tap('leave',1.52)
    g.expect('lamplight')
    g.tap('leave')
    g.expect('town')
    print('Theatre',g.events)


def coach(g):
    p=g.page
    visit(g,'pu','dining')
    g.tap('ride')
    g.check("P.stage.mode==='seats' && !P.book.expeditions.serving")
    target=p.evaluate('P.stage.options.plans[0]')
    for i,n in enumerate(target):
        for _ in range(3):
            if p.evaluate('i=>P.stage.picks[i]',i)==n:break
            g.tap('guest'+str(i))
    g.check('P.stage.row.valid && P.stage.row.orders===P.stage.options.peak')
    orders,mask,seats=p.evaluate('[P.stage.row.orders,P.stage.row.mask,P.stage.row.seats]')
    g.tap('ride',1.8)
    for n in range(seats):
        g.tap('offer',1.32)
        g.tap('offer',1.41)
        if n==0:
            g.check('P.book.expeditions.serving[1]!==0')
            resume(g)
            visit(g,'pu','dining')
            g.check("P.stage.mode==='dine' && !!P.stage.served")
    g.check("P.stage.mode==='receipt' && !P.book.expeditions.serving")
    g.tap("compare")
    g.tap("leave")
    g.tap("adjust")
    g.check("P.stage.practice")
    g.tap("leave")
    price=p.evaluate("P.book.coins")
    visit(g,"home","supper")
    g.tap("morning",.93)
    g.expect("town")
    g.check(f"P.book.day===2 && P.book.coins==={price+orders//4} && P.book.expeditions.bags==={orders} && !P.book.expeditions.supper")
    for n in range(16):
        if not p.evaluate('!!P.breakfastJob()'):break
        g.drive()
        g.expect('town')
        if n==0:
            resume(g)
            g.check("P.onWheels()")
    g.check(f"!P.breakfastJob() && P.book.expeditions.leaves==={mask}")
    resume(g)
    g.check(f"P.book.day===2 && !P.breakfastJob() && P.book.coins==={price+orders//4} && P.book.expeditions.leaves==={mask}")
    print("Delivery",seats,orders,g.events)


def journey(g,stops):
    g.page.evaluate(AFTER)
    g.step(.35)
    g.expect("town")
    for item in stops:item(g)
    g.settle()
    print("PASS",g.page.viewport_size,g.events,"gestures",len(g.versions),"acknowledged saves")


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("directory",type=Path)
    ap.add_argument("--fast",action="store_true")
    ap.add_argument("--size",default="390x844")
    paths={v.__name__:v for v in (train,soda,play,coach)}
    ap.add_argument("--stops",nargs="+",choices=paths)
    args=ap.parse_args()
    with browser(args.directory) as (b,url):
        size=tuple(map(int,args.size.split("x")))
        journey(Touch(b,url,size,args.fast),[paths[k] for k in args.stops or paths])
