"""Check split/merge, hand-written rules, alternative endings and save isolation."""
import argparse
import json
from pathlib import Path
from firstloaf import CLASSIC,JOURNEY,Keeper
from host_contract import wait
from mobile_page import browser


def center(g,id):
    box=g.page.locator(f'[data-id="{id}"]').bounding_box()
    return box["x"]+box["width"]/2,box["y"]+box["height"]/2


def rotated(g,expr):
    return g.page.evaluate("""e=>{const p=P.stage[e[0]][e[1]],d=P.display;
        return d.turn===1?[d.width-p.y,p.x]:d.turn===-1?[p.y,d.height-p.x]:[p.x,p.y];
    }""",expr)


def hands(g):
    g.desk()
    g.tap("rotate")
    g.check("P.display.turn===1&&P.view.land")
    g.taps("pie pie pie")
    g.snap("split-before")
    g.drag(rotated(g,["dots",0]),rotated(g,["hits",0]))
    g.check("P.balance().amount===10&&P.book.tray.join()==='1,0,0,1'")
    g.snap("split-after")
    g.drag(rotated(g,["hits",0]),rotated(g,["hits",3]))
    g.check("P.balance().amount===9&&P.book.tray.join()==='0,0,0'")
    g.page.touchscreen.tap(*rotated(g,["hits",1]))
    g.step()
    g.tap("split")
    g.check("P.balance().amount===10")
    g.page.touchscreen.tap(*rotated(g,["hits",1]))
    g.step()
    g.tap("merge")
    g.check("P.balance().amount===9")
    g.taps("lo-book var-0 var-3 aim-0 write-rule")
    for i,k in enumerate([1,0,2]):
        g.drag(center(g,"tag-"+str(k)),center(g,"line-"+str(i)))
        g.check(f"P.book.plan.maps[{i}]==={k}")
    g.snap("dragged-rules")
    g.taps("op-1 op-1 op-2 op-2 test-rule")
    g.check("P.stage.sheet==='cases'")
    g.check("P.book.plan.rows.join()==='-1,-1,2,0'")
    g.taps("try-4 try-3 case-2 pick-case")
    for i in [0,1]:
        g.page.touchscreen.tap(*rotated(g,["ingredients",i]))
        g.step()
    g.page.touchscreen.tap(*rotated(g,["hits",0]))
    g.step()
    g.check("P.book.plan.weights.join()==='1,1'&&P.stage.tip.includes('正好抵')")
    g.tap("ink-seal")
    g.snap("proved")
    g.check("P.stage.sheet==='stamp'&&P.book.plan.seal")
    g.taps("lo-fold rotate")
    g.check("P.balance().amount===9&&P.display.turn===0")
    g.tap("lo-book")
    g.taps("copy-proof")
    g.check("P.balance().amount===10")
    g.bake(True,False)
    g.home(0)
    g.taps("reuse rotate")
    g.check("P.balance().amount===14")
    g.drag(rotated(g,["hits",2]),rotated(g,["hits",3]))
    g.check("P.balance().amount===15")
    g.tap("lo-book")
    g.snap("moving-line")
    box=g.page.locator(".trial-art").bounding_box()
    def vertex(x,y):
        return (box['x']+box['width']*(1-(228-y*33)/263),box["y"]+box["height"]*(54+x*51)/304)
    g.drag(vertex(3,0),vertex(2,2))
    g.check("P.stage.sample.amount===14&&P.balance().amount===15")
    g.tap("plot-copy")
    g.check("P.balance().amount===14")
    g.taps("rotate lo-fire lo-auto")
    # Let the delegated shop run naturally. The first payment must survive
    # a restart even with no 'skip to closing' command.
    restarted=False
    for _ in range(55):
        g.step(.41)
        if not restarted and g.page.evaluate("P.book.phase===3&&P.book.take>0"):
            g.restart()
            restarted=True
        if g.page.evaluate("P.stage.sheet==='bill'"):break
    assert restarted,g.hud()
    g.check("P.book.take===14&&P.book.coins===14&&P.book.memo.length===2&&P.book.phase===4")
    g.taps("lo-keep morning vow-2 roll roll roll roll")
    g.bake(False)
    g.check("P.book.take===8&&P.pledgeMet()&&!P.book.plan.twins")
    g.taps("twin-test twin-2")
    g.check("P.book.plan.twins===2&&P.book.rosettes===0")
    g.tap("twin-3")
    g.check("P.book.plan.twins===3&&P.book.rosettes===1")
    g.taps("lo-fold lo-keep")
    g.check("P.stage.key==='chat'&&P.stage.lines[0].text.includes('守了约')")
    g.meet()
    g.tap("morning")
    g.drive()
    g.expect("ledger")
    g.check("P.book.day===4&&P.book.plan.seal")
    print("PASS actual rotated drag transforms, three tag drops, plot point, passive sale reload, promise kept at lower revenue, day four desk")


def independent(g):
    # A first-time player can leave the notebook shut and still reach the
    # ending. Come back after making money but breaking the promise.
    g.desk()
    g.taps("pie pie pie")
    g.bake(True,False)
    g.check("P.book.take===9&&!P.book.plan.seal")
    g.home(1)
    g.taps("fresh-desk pie pie roll")
    g.bake(True,False)
    g.check("P.book.take===12&&P.book.coins===12&&!P.book.plan.guess")
    price=g.page.locator(".lf-explain").inner_text()
    assert "五颗杏" in price
    g.taps("lo-keep morning vow-2 pie pie pie")
    g.tap("lo-fire")
    assert "空手" in g.hud()
    g.tap("lo-fold")
    g.bake(True,False)
    g.check("P.book.take===12&&!P.pledgeMet()&&P.book.plan.twins===1&&!P.book.plan.seal")
    g.tap("lo-keep")
    g.check("P.stage.key==='chat'&&!P.stage.options.gift&&P.stage.lines[0].text.includes('钱倒是收足')")
    g.meet()
    original=g.flush()
    g.taps("lo-report receipt-1")
    assert g.page.locator(".lf-explain").inner_text()==price
    g.taps("receipt-0 finish-book")
    g.check("P.stage.sheet==='pieces'")
    g.taps("var-0 var-3 aim-0 write-rule tag-1 tag-0 tag-2 op-1 op-1 op-2 op-2 test-rule")
    g.restart()
    g.check("P.stage.sheet==='cases'&&P.book.day===3&&P.book.plan.settled===3")
    g.taps("try-4 try-3 try-2 case-2 pick-case val-0-u val-1-u ink-seal lo-fold")
    g.check("P.stage.sheet==='report'&&P.book.plan.seal&&P.stage.sample.amount===9")
    g.taps("finish-book lo-fold back-dinner")
    s=g.flush()
    assert {k for k in s if original.get(k)!=s[k]}=={'plan'}
    g.tap("morning")
    g.drive()
    g.taps("pie pie pie lo-fire lo-auto settle-fast lo-keep")
    g.expect("town")
    assert len(g.flush()["memo"])==4
    print("PASS three independent days, earned full price but missed pledge, proof from dinner, no rewrite, delegated fourth morning")


def storage(g):
    # Create and preserve a real classic-save opening. The only mocked
    # information here is the host acknowledgement timing/result.
    g.taps("begin skip")
    g.meet()
    g.expect("town")
    g.settle()
    initial=g.storage[CLASSIC]
    g.reload()
    g.desk()
    g.flush()
    start=g.storage[JOURNEY]
    g.page.evaluate("""()=>{
        const host=P.port.api,write=host.setStorage;
        window.unblock=null;
        host.setStorage=async state=>{
            if(state.key===P.loafSlot.key&&!window.unblock)
                await new Promise(ok=>{window.unblock=ok});
            return write(state);
        };
    }""")
    g.taps("pie pie roll lo-book var-0")
    g.check("P.loafSlot.writing&&P.loafSlot.next!==null&&!P.port.writing")
    g.tap("loaf-home")
    g.expect("cover")
    assert g.storage[JOURNEY]==start and g.storage[CLASSIC]==initial
    g.tap("begin")
    g.expect("town")
    g.page.evaluate("window.unblock()")
    saved=g.flush()
    assert saved["tray"]==[0,0,1] and saved["plan"]["vars"]==1
    assert g.storage[CLASSIC]==initial
    g.reload()
    g.open()
    g.check("P.book.plan.vars===1&&P.stage.sheet==='pieces'&&P.book.tray.join()==='0,0,1'")
    g.page.evaluate("""()=>{
        const host=P.port.api,write=host.setStorage;
        host.setStorage=async data=>{
            host.setStorage=write;
            return {errMsg:'setStorage:fail'};
        };
    }""")
    g.tap("var-3")
    wait(g.page,"!!P.loafSlot.warning&&!P.loafSlot.writing")
    g.step()
    g.tap("loaf-save")
    assert g.flush()['plan']['vars']==3
    # An untrustworthy draft must not replace either diary, even on exit.
    snap=g.storage[JOURNEY]
    for wrong in [json.loads(initial),dict(saved,plan=dict(saved['plan'],reserve=2)),
                  dict(saved,plan=dict(saved['plan'],seal=True)),dict(saved,plan=dict(saved['plan'],golden=2))]:
        damaged=json.dumps(wrong)
        g.storage[JOURNEY]=damaged
        g.reload()
        g.tap("loaf")
        wait(g.page,"!!P.loafSlot.error")
        g.step()
        g.tap("skip")
        g.meet()
        g.taps("pie loaf-home")
        g.check("!P.loafSlot.writing")
        assert g.storage[JOURNEY]==damaged and g.storage[CLASSIC]==initial
    g.storage[JOURNEY]=snap
    g.reload()
    g.open()
    g.check("P.book.day===1&&P.book.plan.vars===3&&P.book.tray.join()==='0,0,1'")
    print("PASS classic diary protected, delayed save, latest draft, retry, four corrupt or cross-slot cases")


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("build")
    ap.add_argument("--case",choices=("hands","storage","independent"),default="hands")
    ap.add_argument("--shots",type=Path)
    args=ap.parse_args()
    if args.shots:args.shots.mkdir(parents=True,exist_ok=True)
    with browser(args.build) as (b,url):
        g=Keeper(b,url,(390,844),not args.shots,args.shots)
        {"hands":hands,"storage":storage,"independent":independent}[args.case](g)
