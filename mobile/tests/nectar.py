"""A real touch sequence on a day-two fixture.

Cancel before serving, reload after serving, close the bakery, apply the
earned fabric, carry a fresh jar across midnight. Debug build only.
"""
from pathlib import Path
from chapter import Touch
from mobile_page import browser
import argparse

SHOP = """
P.change({story:5,home:true,water:3,flour:1,knead:1,fruit:63,tray:[0,0,1,1],trim:[0,0,0,0],phase:4,sold:15,take:10,first:[2,2,10,1],memo:[[1,2,2,10,10,1]],hung:true,rings:3});P.landHere(-2.761,2.297,.171);P.toVillage(true);
P.change({garden:[[7,-11.5,7.1,0],[1,-11.6,8.3,0],[2,-10.8,8.3,0],[3,-10.1,8.3,0]]});
P.useGarden(0);P.useGarden(0);
if(P.book.nightHoney!==14||P.book.honey)throw Error('night jar');
P.tomorrow();
P.change({flour:1,knead:1,fruit:63,tray:[0,0,1,1],trim:[0,2,0,1],phase:3,heat:3});
P.useGarden(0);P.setStage('shop');
"""

def glaze(g):
    g.tap('glaze')
    g.expect("glaze")
    x,y=g.point('P.stage.centre')
    r=g.page.evaluate("P.stage.radius*.78")
    g.drag([x-r,y-r*.26],[x+r,y+r*.26])
    g.check("P.stage.traces.length===1")
    g.tap('pattern-2')
    g.tap('pour-gold',1.33)
    g.check("P.stage.traces.length===2")
    g.step(.38)


def day(g):
    p=g.page
    p.evaluate(SHOP)
    g.step(.957)
    g.check("P.book.honey===3&&!P.book.nightHoney")
    g.tap("list")
    def find(k):
        p.evaluate("k=>document.querySelector('[data-id='+k+']').scrollIntoView({block:'center'})",k)
        g.tap(k)
    find("flower-0")
    find("flower-3")
    g.check("P.stage.chosen===9&&P.embroidery(P.book.day,9).cost===4")
    g.tap('leave',.94)
    glaze(g)
    g.tap('leave',.84)
    g.check("P.book.rosettes===0 && P.book.take===0 && !P.book.poured")
    glaze(g)
    g.capture("syrup")
    g.tap('pass',.18)
    g.check("!P.book.take && !P.book.poured")
    g.step(.52)
    g.check("P.book.rosettes===2&&P.book.take===2&&P.book.poured===1")
    g.settle()
    g.reload()
    g.tap("begin")
    g.check("!P.mixer.canStream||P.mixer.loops[0].name===P.mixer.track")
    g.drive()
    g.expect("shop")
    g.check("P.book.honey===3&&P.book.rosettes===2&&P.book.poured===1&&P.stage.sale===1")
    g.tap('glaze')
    g.tap('pour-gold',1.38)
    g.step(.45)
    g.capture("heart")
    g.tap('pass',.73)
    g.check("P.book.rosettes===4&&P.book.take===4&&P.book.poured===3")
    for i in [2,3]:
        g.step(1.19)
        g.step(.91)
        g.check("P.stage.sale==="+str(i)+"&&!P.canGlaze(P.stage.sale)")
        j=p.evaluate("P.book.tray.findIndex((v,j)=>v===P.stage.want&&!(P.book.sold&(1<<j)))")
        g.drag(g.point("P.stage.hits["+str(j)+"]"),g.point("P.stage.buyer"),.68)
    g.step(1.21)
    g.check("P.book.phase===4&&P.book.take===8&&P.book.rosettes===4")
    g.tap("list")
    g.expect("blossoms")
    find("outfit")
    g.tap("paint-2")
    g.tap("thread-1")
    g.tap("paint-4")
    g.check("P.stage.candidate.join()==='2,0,0'")
    g.tap("paint-1")
    g.tap("thread-2")
    g.tap("paint-1")
    g.tap("thread-0",.91)
    g.capture("awning")
    g.tap("finish")
    g.tap("leave")
    g.tap("close-day")
    p.evaluate("P.useGarden(0);P.useGarden(0);P.tomorrow();P.useGarden(0)")
    g.step()
    g.check("P.book.day===3 && !P.book.poured && P.book.outfit.join()==='2,1,1'")
    g.settle()
    g.reload()
    g.check("P.book.honey===3&&P.book.rosettes===4&&P.book.outfit.join()==='2,1,1'&&!P.book.poured")
    print("PASS drawing and fabric across two reloads",g.events,"gestures",len(g.versions),"acknowledged saves")


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("directory",type=Path)
    ap.add_argument("--fast",action='store_true')
    ap.add_argument("--frames",type=Path)
    ap.add_argument("--land",action="store_true")
    args=ap.parse_args()
    if args.frames:args.frames.mkdir(parents=True,exist_ok=True)
    with browser(args.directory) as (b,url):
        day(Touch(b,url,(640,320) if args.land else (320,568),args.fast,args.frames))
