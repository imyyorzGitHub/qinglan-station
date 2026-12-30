"""Gesture tests for the first three mornings and the separate shopkeeper save.

Only browser touches change gameplay. Each step re-runs the real save decoder.
With --fast we stub only GL draw calls. With --shots, save the real frames.
"""
import argparse
import json
from pathlib import Path

from chapter import Touch
from host_contract import wait
from mobile_page import browser


CLASSIC = "windbell.harbour.v1"
JOURNEY = "windbell.bakery.v1"


class Keeper(Touch):
    restore_graphics=False

    def recover(self,label):
        # Keep the actual GPU objects out of a serialized save. Both the
        # balance demonstration and the silk mesh must be safe to rebuild.
        data=self.flush()
        p=self.page
        state=p.evaluate("[P.stage.key,P.stage.sheet||'',P.gfx.draws]")
        assert state[2]>0
        p.evaluate("window.lose=P.gfx.gl.getExtension('WEBGL_lose_context');lose.loseContext()")
        wait(p,"P.problem&&P.paused&&!P.gfx",15)
        p.evaluate("lose.restoreContext()")
        wait(p,"!P.problem&&!P.paused&&!!P.gfx",20)
        self.step(.026)
        assert p.evaluate("[P.stage.key,P.stage.sheet||'']")==state[:2]
        self.check("P.gfx.draws>0&&!P.gfx.gl.isContextLost()")
        if state[0]=="ribbon":
            self.check("P.gfx.cache.RibbonKnot&&P.gfx.cache.RibbonEnd!=null")
        else:
            self.check("P.stage.tally.last>0&&P.stage.tally.last<10")
        assert self.flush()==data
        print("PASS restored context during",label,"without re-crediting the player")

    def taps(self,actions):
        for action in actions.split():
            self.tap(action)

    def open(self):
        self.tap("loaf")
        wait(self.page, "P.stage.key!=='cover'")
        self.step(.26)
        self.check("P.loafSlot.classic&&!P.loafSlot.error")
        self.check("P.loafSlot.key==='"+JOURNEY+"'")

    def snap(self,name):
        self.step(.22)
        self.capture(name)
        if self.page.evaluate("P.stage.key==='ledger'"):
            overflow=self.page.evaluate("""[...document.querySelectorAll('.lf-inside,.lf-page,.lf-pair,.lf-title,button')].filter(e=>e.scrollWidth>e.clientWidth+3||e.scrollHeight>e.clientHeight+3).map(e=>[e.className,e.clientWidth,e.scrollWidth,e.clientHeight,e.scrollHeight])""")
            if overflow: print("layout",name,overflow)
        self.check("!P.loafSlot.warning&&!P.loafSlot.error")

    def flush(self):
        wait(self.page,"!P.loafSlot.writing&&P.loafSlot.next===null")
        self.check("!P.loafSlot.warning&&!P.loafSlot.error")
        assert JOURNEY in self.storage
        return json.loads(self.storage[JOURNEY])

    def restart(self):
        stored=self.flush()
        self.reload()
        self.check("!P.book.plan")
        self.open()
        actual=self.page.evaluate("P.book")
        changed=[k for k in stored if k not in actual or actual[k]!=stored[k]]
        assert not changed,(changed,self.hud(),stored["plan"],actual["plan"])

    def desk(self,first=False):
        self.open()
        self.expect("intro")
        self.tap("skip")
        self.snap("01-shop")
        self.meet()
        self.expect("ledger")
        self.check("P.book.story===3&&P.book.plan.page==='tray'&&P.balance().amount===0")
        self.snap("02-tray")
        if first:
            self.tap("lo-fire")
            self.check("P.book.phase===0&&P.stage.bad")

    def study(self,copy=False,reload=False):
        self.tap("lo-book")
        self.snap("04-choices")
        self.taps("var-1 var-2 write-rule")
        self.check("P.stage.bad&&!P.book.plan.vars")
        self.taps("var-0 var-3 aim-1 write-rule")
        self.check("P.stage.bad&&P.stage.tip.includes('件数')")
        self.taps("aim-0 write-rule")
        self.snap("05-begin-model")
        self.taps("tag-0 tag-1 tag-2 op-1 op-2 test-rule")
        self.check("P.stage.bad&&P.stage.tip.includes('算出')")
        self.taps("line-0 tag-1 test-rule")
        self.check("P.stage.tip.includes('等号')")
        self.snap("06-wrong")
        self.taps("op-1 op-2 test-rule")
        self.check("P.validModel(P.book.plan)")
        self.snap("07-table")
        if reload: self.restart()
        for x,y in enumerate([4,3,2,0]):
            if self.page.evaluate(f"P.book.plan.rows[{x}]>=0"):continue
            self.tap(f"case-{x}")
            self.tap(f"try-{y-1 if y>0 else 1}")
            self.check("P.stage.bad")
            self.tap(f"try-{y}")
        self.taps("case-0 pick-case")
        self.check("P.stage.bad")
        self.taps("case-2")
        self.snap("08-compare")
        self.tap("pick-case")
        self.taps("val-0-u ink-seal")
        self.check("P.stage.bad&&!P.book.plan.seal")
        self.taps("val-0-u val-1-u ink-seal")
        self.check("P.stage.bad&&!P.book.plan.seal&&P.stage.tip.includes('14')")
        self.tap("val-0-d")
        self.snap("09-valuations")
        self.tap("ink-seal")
        self.check("P.book.plan.seal&&P.weighed(P.book.plan)&&P.correctChoice(P.book.plan)")
        # Let every single unit leave stock exactly once and check the four
        # credits. Replaying is a visual act, never a second transaction.
        self.snap("10-proof")
        stored=self.flush()
        self.step(1.81)
        self.snap("10a-ingredients")
        if self.restore_graphics:self.recover("proof")
        self.check("P.stage.tally.last>0&&P.stage.tally.last<10&&P.stage.stock.fruit<6")
        self.step(3.)
        self.check("P.stage.tally.last===10&&P.stage.stock.dough+P.stage.stock.fruit===0")
        self.check("P.stage.tally.cash.join()==='3,3,2,2'")
        self.snap("10b-certified")
        self.page.touchscreen.tap(*self.point("P.stage.hits[1]"))
        self.step(.2)
        self.check("P.stage.tally.last===0&&P.stage.stock.fruit===6")
        assert self.flush()==stored
        self.tap("copy-proof" if copy else "lo-fold")

    def bake(self,manual=True,warm=True,reload=False):
        self.tap("lo-fire")
        self.check("P.book.phase===0&&P.stage.sheet==='sign'")
        self.snap("11-confirm")
        self.tap("lo-sign" if manual else "lo-auto")
        self.expect("oven")
        self.check("P.book.phase===1")
        if reload:self.restart()
        if not manual:
            self.tap("settle-fast")
            self.check("P.book.phase===4")
            return
        self.step(.85)
        self.tap("pop")
        self.check("P.book.phase===1&&document.getElementById('firehand')")
        self.step(6.41 if warm else 9.37)
        if warm:
            self.snap("12-ready")
            self.tap("pop",.62)
            self.check("P.book.heat===3&&P.book.plan.stampDay===P.book.day")
        else:self.check("P.book.heat===2&&P.book.plan.stampDay!==P.book.day")
        self.step(.91)
        self.tap("to-stall")
        self.expect("shop")
        self.tap("open-stall",1.)
        self.step(.87)
        self.snap("13-window")
        for i in range(self.page.evaluate("P.book.tray.length")):
            self.check("P.stage.tx===-1")
            slot=self.page.evaluate("P.book.tray.findIndex((v,j)=>v===P.stage.want&&!(P.book.sold&(1<<j)))")
            start=self.point(f"P.stage.hits[{slot}]")
            self.drag(start,self.point("P.stage.buyer"),.63)
            self.page.touchscreen.tap(*start)
            self.step(.15)
            self.check(f"P.book.sold.toString(2).split('1').length==={i+2}")
            if reload and i==0:
                self.restart()
                self.expect("shop")
            else:self.step(1.22)
            self.step(.86)
        self.check("P.book.phase===4&&P.stage.sheet==='bill'")

    def home(self,debt,reload=False):
        self.snap("14-money")
        self.tap("lo-keep")
        self.meet()
        self.check(f"P.book.story===4&&P.book.coins===0&&P.book.plan.reserve==={debt}")
        if reload:self.restart()
        self.expect("chime")
        self.tap("ring",.66)
        for _ in range(3):
            self.tap("ring",.17)
            self.step(.73)
        self.step(1.78)
        self.expect("returning")
        self.snap("15-return")
        self.tap("skip")
        self.meet()
        self.expect("supper")
        self.snap("16-night")
        self.tap("morning",.7)
        self.check("P.book.day===2&&P.book.plan.page==='offer'&&P.book.fruit===63&&P.book.home")
        self.snap("17-tomorrow")


def play(g,x,restore):
    debt=[2,1,0,1][x]
    first=[8,9,10,9][x]
    y=[4,3,2,0][x]
    g.desk(True)
    g.taps("pie "*x+"roll "*y)
    g.check(f"P.balance().amount==={first}")
    g.snap('03-mix')
    if x==2:
        g.study(True,restore)
    g.bake(True,x!=0,restore)
    g.check(f"P.book.first[2]==={first}&&P.book.coins==={first}&&P.book.memo[0][4]===10")
    if x!=2:
        g.study(False)
        g.check(f"P.book.take==={first}&&P.book.first[2]==={first}&&P.book.coins==={first}")
    if restore:g.restart()
    g.home(debt,restore)
    if restore:g.restart()
    g.check(f"P.ingredients().join()==='{4-debt},{6-debt}'&&P.pricing(0)===5&&P.pricing(1)===2")
    high={0:15,1:12,2:10}[debt]
    if x!=1:
        target=high if x!=3 else high+1
        g.taps("guess-up "*(target-first))
        g.check(f"P.book.plan.guess==={target}")
    if not debt:
        g.tap("reuse")
        g.check("P.balance().amount===14")
        g.tap("undo")
        g.check("!P.book.tray.length")
    else:g.tap("fresh-desk")
    g.taps({0:"pie pie pie",1:"pie pie roll",2:"pie pie"}[debt])
    g.snap("18-new-price")
    g.tap("lo-book")
    g.snap("18b-plot")
    g.tap("plot-prev")
    g.check(f"P.balance().amount==={high}&&P.stage.sample.amount<{high}")
    g.tap("plot-next")
    g.check(f"P.stage.sample.amount==={high}")
    g.tap("lo-fold")
    g.check(f"P.balance().amount==={high}&&P.dayHigh().value==={high}")
    g.bake(False)
    g.snap("19-receipt")
    second=g.page.locator(".lf-explain").inner_text()
    g.check(f"P.book.plan.matched==={str(x in (0,2)).lower()}")
    g.check(f"P.book.take==={high}&&P.book.coins==={high}&&P.book.memo.length===2")
    g.tap("lo-red")
    g.expect("ribbon")
    g.snap("20-silk")
    if g.restore_graphics:g.recover("ribbon")
    g.check(f"P.book.plan.ribbon&&P.book.coins==={high-1}&&P.book.plan.settled===2")
    g.tap("evening")
    g.expect("supper")
    if restore:g.restart()
    g.tap("morning")
    g.snap("21-promise")
    mom=x in [1,2]
    g.tap("vow-1" if mom else "vow-2")
    g.taps("pie pie pie" if mom else "pie pie roll roll")
    g.check("P.balance().amount===12&&P.dayHigh().value===12")
    g.bake(False)
    g.check("P.pledgeMet()")
    g.tap("twin-test")
    g.tap("twin-0")
    g.check("P.stage.bad&&P.book.plan.twins!==3")
    g.tap("twin-3" if mom else "twin-2")
    g.check("P.stage.bad&&P.book.plan.twins!==3")
    g.tap("twin-2" if mom else "twin-3")
    g.check("P.book.plan.twins===3")
    before=g.page.evaluate("P.book.rosettes")
    g.tap("twin-2" if mom else "twin-3")
    g.check(f"P.book.rosettes==={before}")
    g.snap("22-tied")
    g.taps("lo-fold lo-keep")
    gift="GullBun" if mom else "FoldedBoat"
    g.check(f"P.stage.options.gift==='{gift}'")
    g.snap("22b-present")
    g.meet()
    g.expect("supper")
    g.snap("23-dinner")
    g.tap("lo-report")
    g.snap("23a-letter")
    for i in [1,2,0]:
        g.tap("receipt-"+str(i))
        g.check(f"P.stage.sample.amount===P.book.memo[{2-i}][3]")
        if i==1:
            assert g.page.locator(".lf-explain").inner_text()==second,(second,g.hud())
            g.check(f"P.stage.sample.amount==={high}&&P.stage.sample.fruit==={6-debt}-P.stage.sample.pie*2-P.stage.sample.roll")
    if restore:
        saved=g.flush()
        g.tap("play-again")
        g.tap("skip")
        g.meet()
        g.tap("pie")
        g.check("P.loafSlot.practice&&P.book.day===1&&P.book.tray.length===1")
        g.tap("loaf-home")
        g.expect("cover")
        g.open()
        g.expect("supper")
        assert g.flush()==saved
    else:g.tap("back-dinner")
    g.tap("morning")
    g.expect("town")
    g.check(f"P.book.coins==={high-1+12}&&P.book.day===4&&P.book.plan.settled===3")
    g.snap("24-free")
    g.flush()
    assert CLASSIC not in g.storage
    print("PASS",x,y,"debt",debt,"gestures",g.events,"acknowledged writes",len(g.versions))


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("build")
    ap.add_argument("--size",default="390x844")
    ap.add_argument("--pies",type=int,choices=range(4),default=2)
    ap.add_argument("--reload",action="store_true")
    rendering=ap.add_mutually_exclusive_group()
    rendering.add_argument("--fast",action="store_true")
    rendering.add_argument("--recover",action="store_true",help="Recreate WebGL during the proof and ribbon scenes")
    ap.add_argument("--shots",type=Path)
    args=ap.parse_args()
    if args.shots:args.shots.mkdir(parents=True,exist_ok=True)
    with browser(args.build) as (b,url):
        g=Keeper(b,url,tuple(map(int,args.size.split("x"))),args.fast,args.shots)
        g.restore_graphics=args.recover
        play(g,args.pies,args.reload)
