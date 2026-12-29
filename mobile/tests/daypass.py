"""A ticket can never write to the active campaign. Exercise twelve models,
twelve actual destinations and a live change of orientation under the SDK.
"""
import argparse
import json
from pathlib import Path

from chapter import Touch
from mobile_page import browser
from host_contract import wait

ROUTE="bench town orchard town shop yard rail dining soda relic stage whaleride".split()
# The host may report a large status bar and a right/left gesture exclusion.
INSETS="""() => {
    P.port.api.getWindowInfo=async()=>({
        safeArea:innerHeight>500?
            {top:42,left:0,right:innerWidth,bottom:innerHeight-28}:
            {top:0,left:32,right:innerWidth-31,bottom:innerHeight-13},
        menuButtons:{capsule:{bottom:innerHeight>500?84:48,width:96,height:31}}
    });
    return P.measurePort()
}"""
AUDIT="""(bounds) => {
    const bad=[];
    for(const e of document.querySelectorAll('#hud button[data-id]')) {
        const b=e.getBoundingClientRect(), v=bounds||P.view;
        if(e.disabled||getComputedStyle(e).visibility==='hidden'||e.closest('[data-scroll]'))continue;
        const test=(x,y)=>document.elementFromPoint(x,y);
        const el=test(b.x+b.width*.5,b.y+b.height*.5);
        if(b.x+1<v.left||b.y+1<v.top||b.right-1>v.w-v.right||b.bottom-1>v.h-v.bottom||
           !el||el.closest('button')!==e)
            bad.push([e.dataset.id,Math.round(b.x),Math.round(b.y),Math.round(b.width),Math.round(b.height),el&&el.id]);
    }
    return bad;
}"""


def bounds(g):
    current=g.page.evaluate('P.stage.key')
    bad=g.page.evaluate(AUDIT)
    assert not bad,(current,bad,g.hud())


def turn(g,size):
    p=g.page
    p.set_viewport_size(dict(zip(("width","height"),size)))
    p.evaluate("P.resize()")
    p.evaluate(INSETS)
    wait(p,"P.view.top===(innerHeight>500?84:48)")
    g.step(.41)


def stamp(g,index):
    p=g.page
    if index==0:
        g.check("P.balance().amount===9")
        g.drag(g.point('P.stage.dots[0]'),g.point('P.stage.hits[0]'))
        g.check("P.balance().amount===10")
    if index==1:
        p.evaluate("P.advance(60)")
        g.step(.14)
        g.check("P.village.fly && P.village.y>7")
    if index==2:
        g.tap('shake',3.5)
        g.tap('scoop')
        g.tap('scoop')
        g.check("P.book.fruit===63")
    if index==3:
        g.check("P.onWheels() && P.breakfastJob()")
        for _ in range(2):g.drive()
        g.check("P.book.expeditions.leaves")
    if index==4:
        g.tap("glaze")
        for _ in range(2):
            g.tap("pour-gold",1.457)
            g.step(.52)
        g.tap("pass",.87)
        g.check("P.book.poured===1 && P.book.take>0")
    if index==5:
        g.tap("place")
        g.check("P.book.garden.length===1")
    if index==6:
        g.tap("plus0")
        g.check("P.book.expeditions.quote[0]===1")
    if index==7:
        g.tap("guest1")
        g.check("P.book.expeditions.hold[1]!==0")
    if index==8:
        g.tap("litre")
        g.check("P.book.expeditions.vials[0]===10")
    if index==9:
        g.check("P.stage.order.length===4")
    if index==10:
        g.tap("turn",.48)
        g.check("P.stage.x===1")
    if index==11:
        g.step(2.38)
        g.check("P.stage.close")
        g.tap("ring")
        g.check("P.stage.score===1")


def tickets(g,size,saved):
    p=g.page
    if saved:
        g.tap("begin")
        g.tap("skip")
        g.meet()
        g.settle()
        g.reload()
        g.check("P.book.story===2")
    turn(g,size)
    bounds(g)
    before,versions,store=p.evaluate("P.book"),len(g.versions),g.storage.copy()
    p.evaluate("window.mainDiary=P.book;true")
    g.tap("tickets")
    g.expect("booth")
    bounds(g)
    # Drag the rotating model, not an invisible selector.
    w,h=size
    y=179 if h>500 else h*.54
    g.drag((w*.42,y),(w*.11,y))
    g.check("document.querySelector('.pick-stop.now').dataset.id==='pick-1'")
    g.tap("previous")
    for i,destination in enumerate(ROUTE):
        if i:g.tap(f"pick-{i}",.65)
        bounds(g)
        g.check(f"document.querySelector('.pick-stop.now').dataset.id==='pick-{i}'")
        g.tap("depart",.846)
        g.expect(destination)
        bounds(g)
        g.check("P.saveLabel()==='正在试乘' && P.book!==window.mainDiary")
        if i in [0,4,8,10]:
            turn(g,size[::-1])
            bounds(g)
            turn(g,size)
        stamp(g,i)
        p.evaluate("P.pauseGame(true);P.pauseGame(false);P.checkpoint()")
        g.step(.126)
        g.tap("tickets-back",.7)
        g.expect("booth")
        g.settle()
        assert before==p.evaluate('P.book') and store==g.storage and versions==len(g.versions),i
        g.check("P.book===window.mainDiary")
        print(i+1,destination,"ok",g.events)
    g.tap("leave")
    g.expect("cover")
    g.tap("tickets")
    g.tap("pick-6")
    g.tap("depart")
    g.tap("plus1")
    g.settle()
    g.reload()
    assert before==p.evaluate('P.book') and store==g.storage and versions==len(g.versions)
    g.tap("begin")
    g.expect("town" if saved else "intro")
    assert not g.errors,g.errors
    print("PASS",size,"saved" if saved else "empty",g.events,"gestures, 0 writes from trips")


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("directory",type=Path)
    ap.add_argument("--size",default="320x568")
    ap.add_argument("--saved",action="store_true")
    ap.add_argument("--fast",action="store_true")
    args=ap.parse_args()
    with browser(args.directory) as (b,url):
        size=tuple(map(int,args.size.split("x")))
        tickets(Touch(b,url,size,args.fast),size,args.saved)
