"""The first invitation. Only physical gestures mutate the played diary.
The probe runs a simulation clock between gestures and exposes state to read.
The math checks run independently on disposable copies before play.
"""
import argparse
from pathlib import Path

from homecoming import Player
from homecoming_hands import screen
from mobile_page import browser


class Sailor(Player):
    def step(self,dt=.24):
        super().step(dt)
        self.check("Array.from(P.camera.look).every(Number.isFinite)")
        self.check("!P.voyage||JSON.stringify(P.loadDiary(P.book).voyage)===JSON.stringify(P.voyage)")

    def restore(self,where):
        then=self.save_point()["voyage"]
        self.resume(where)
        assert then==self.page.evaluate("P.voyage")
        assert not self.page.evaluate("P.practice")

    def screen(self,selector):
        return self.page.evaluate("""s=>{
            const b=document.querySelector(s).getBoundingClientRect();
            return [b.left+b.width/2,b.top+b.height/2]
        }""",selector)

    def cancel_drag(self,start,end,held,after):
        # A phone gesture or the app taking focus can cancel a live drag.
        # Check what was on the glass AND what was saved across the cancel.
        old=self.page.evaluate("P.voyage")
        def finger(kind,x,y):
            self.driver.send("Input.dispatchTouchEvent",dict(type=kind,
                touchPoints=[dict(x=x,y=y,id=37,radiusX=4,radiusY=4,force=.65)]))
        finger("touchStart",*start)
        for k in range(1,6):
            finger("touchMove",*[a+(b-a)*k/5 for a,b in zip(start,end)])
        self.step(.29)
        self.check(held)
        self.driver.send("Input.dispatchTouchEvent",dict(type="touchCancel",touchPoints=[]))
        self.events+=1
        self.step(.20)
        self.check(after)
        assert self.page.evaluate("P.voyage")==old
        assert self.save_point()["voyage"]==old

    def actions(self,row):
        for name in row.split():
            self.press(name)

    def point_chart(self,x,y):
        # Scroll into view. WebView rotation changes which physical side is up.
        a=self.page.evaluate("""([x,y])=>{
            const sheet=document.getElementById('margin'),svg=document.getElementById('sight');
            const b=P.fieldBox(svg),p=P.fieldBox(sheet);
            const dx=(25+x*(244-25)/5)*b.width/270;
            const dy=(172-150*y/(P.stage.sky?6:5))*b.height/208;
            sheet.scrollTop+=b.top+dy-p.top-p.height*.5;
            const f=P.fieldBox(svg);return [f.left+dx,f.top+dy];
        }""",[x,y])
        self.page.touchscreen.tap(*screen(self,*a))
        self.events+=1;self.step(.12)
        sky=self.page.evaluate("P.stage.sky")
        q=self.page.evaluate("P.stage.mark")
        assert q==[x*(20 if sky else 1),y*(20 if sky else 1)],(x,y,q)

    def factor(self,i,n):
        self.press("type-"+str(i))
        self.press("num-"+str(n))

    def ledger(self,sky=False):
        self.tap("foldbook");self.expect("logbook")
        before=self.page.evaluate("JSON.stringify([P.voyage.boxes,P.voyage.thread,P.voyage.port])")
        self.point_chart(5,4)
        self.check("document.querySelector('[data-id=press-plan]').disabled")
        self.actions("page-prove test-ledger")
        self.check("!P.voyage.stamp" if not sky else "!P.voyage.seal")
        self.tap("page-measure")
        self.factor(0,4)
        self.press("test-factor")
        self.check("P.stage.message.includes('却是')")
        for i,n in enumerate([2,4,1,2] if sky else [1,2,1,1]):
            self.factor(i,n)
        self.press("test-factor")
        self.check("P.graphOK(P.voyage,P.stage.sky)")
        self.tap("page-field")
        a,b=((3,3),(4.5,0)) if sky else ((2,2),(3,0))
        self.point_chart(*a);self.press("press-plan")
        self.point_chart(*b);self.press("press-plan")
        self.capture("oil-chart" if sky else "shipping-chart")
        self.tap("page-prove")
        if sky:self.press("oil-tag-3")
        self.press("test-ledger")
        self.check("!P.skyCertified(P.voyage)" if sky else "!P.bidCertified(P.voyage)")
        self.press("oil-tag-2" if sky else "dial-more")
        self.press("test-ledger")
        self.check("P.skyCertified(P.voyage)" if sky else "P.bidCertified(P.voyage)")
        self.capture("two-witnesses" if sky else "price-witness")
        assert self.page.evaluate("JSON.stringify([P.voyage.boxes,P.voyage.thread,P.voyage.port])")==before
        self.actions("ledger-0 birthday-record")
        self.expect("notebook")
        assert "灯款" in self.hud()
        self.tap("leave");self.expect("logbook")
        self.tap("leave")

    def birthday(self):
        self.get_baking()
        self.bench()
        for i,n in enumerate([2,1,1,2]):self.make_one(i,n)
        self.light()
        self.shop(10)
        self.close(10,carry_on=True)
        self.expect("homeward")
        self.check("!P.voyage&&P.book.home&&P.book.take===10")
        self.tap("dawn")
        self.expect("paperboat")
        self.restore("paperboat")
        self.step(5.03)
        self.capture("ferry-ledger")
        assert "20 枚" in self.hud()
        self.tap("turn")
        self.step(5.59);self.capture("invitation")
        self.step(4.25);self.step(1.49);self.capture("rival")
        self.step(3.7);self.step(3.318)
        self.expect("cargo")
        self.check("P.voyage.boxes.join()===P.dawn.board.join()&&P.book.coins===0")

    def sail(self,reload=False):
        # Keep the original independent lighthouse controls.
        super().sail(reload)

    def ship(self):
        self.capture("jetty")
        self.actions("bid-now give");self.expect("lostbid")
        self.check("P.voyage.previous.join()==='0'")
        self.restore("lostbid")
        self.tap("revise")
        self.tap("wander");self.restore("town")
        self.tap("day-chart");self.drive("walk-gu");self.meet()
        self.tap("to-post");self.expect("cargo")
        self.actions("pin-bid scope-1")
        self.step(1.4);self.capture("lookout")
        self.tap("choose")
        self.check("P.voyage.port===1&&P.quoteFreight(P.voyage).freight===14")
        self.actions("bid-now stamp-bid")
        self.check("P.voyage.page==='lostbid'&&P.voyage.previous.join()==='2,2,1'")
        self.capture("troupe")
        self.actions("foldbook leave revise")
        self.move_piece("hold-1","hold-0")
        self.check("P.voyage.boxes.join()==='1,2,1,2'")
        self.tap("undo-load")
        self.check("P.voyage.boxes.join()==='2,1,1,2'")
        self.cancel_drag(self.point_btn("lift-2"),self.point_btn("hold-1"),
            "P.stage.fails&&document.querySelector('.over-load')!==null",
            "!P.stage.drag&&!document.querySelector('.over-load')")
        self.move_piece("lift-2","hold-1")
        self.check("P.voyage.boxes.join()==='2,1,1,2'&&P.stage.note.includes('超重')")
        self.ledger(False)
        self.tap("foldbook");self.point_chart(2,1);self.press("mount-plan")
        self.expect("cargo")
        self.check("P.voyage.trial===4&&P.voyage.port===1&&P.quoteFreight(P.voyage).freight===12")
        self.tap("undo-load");self.check("P.voyage.boxes.join()==='2,1,1,2'")
        self.tap("hold-1")
        self.move_piece("lift-2","hold-2")
        self.step(.72);self.capture("crane")
        self.check("P.voyage.boxes.join()==='2,0,2,2'&&P.quoteFreight(P.voyage).freight===15")
        self.tap("lift-1")
        self.check("P.voyage.boxes.join()==='2,0,2,2'")
        self.restore("cargo")
        self.tap("bid-now")
        assert "两张货单就换了高下" in self.hud()
        self.tap("stamp-bid")
        self.expect("farewell")
        self.check("P.bidCertified(P.voyage)&&P.voyage.undo.length===0")
        self.restore("farewell")
        self.step(5.66);self.capture("wave-to-mother")
        self.step(5.35);self.capture("wave-to-shore")
        self.step(5.12);self.expect("moonrise")
        self.restore("moonrise")
        self.step(4.78);self.capture("on-the-pier")
        self.step(5.27);self.capture("deal");assert "捎上戏单" in self.hud()
        self.step(5.17);self.expect("ribbons")

    def blue(self):
        self.tap("wander")
        self.tap("day-chart");self.drive("walk-zhu")
        self.expect("request")
        self.tap("answer");self.expect("town")
        self.tap("to-post");self.expect("ribbons")
        self.actions("hear-0 answer")
        self.check("P.voyage.promise===3&&P.voyage.wishes===3")
        self.capture("letters")
        self.actions("hear-1 answer");self.check("P.voyage.promise===1")
        self.actions("hear-1 answer");self.check("P.voyage.promise===3")
        self.actions("tie cast")
        self.check("!P.voyage.knot&&document.querySelector('[data-id=launch]').disabled")
        self.actions("leave wind-1 wind-0 unwind unwind")
        self.check("P.voyage.thread.join()==='0,0'")
        self.cancel_drag(self.screen("#silk-end-0"),self.screen("#wish-0"),
            "P.stage.preview[0]===90&&P.voyage.thread[0]===0","!P.stage.preview")
        self.drag(self.screen("#silk-end-0"),self.screen("#wish-0"))
        self.check("P.voyage.thread.join()==='90,0'")
        self.actions("pin-sky tie wind-1")
        self.check("P.voyage.knot&&P.voyage.thread.join()==='85,10'")
        self.tap("unwind");self.restore("ribbons")
        self.check("P.voyage.thread.join()==='90,0'&&!P.voyage.knot")
        self.ledger(True)
        self.tap("foldbook");self.point_chart(3,3);self.press("mount-plan")
        self.check("P.voyage.thread.join()==='60,60'")
        self.tap("unwind");self.check("P.voyage.thread.join()==='90,0'")
        self.actions("cast launch")
        self.restore("nightpost")
        self.check("P.stage.legs.length===1&&!P.stage.rest")
        self.capture("flight")
        view=self.page.viewport_size
        w,h=view["width"],view["height"]
        self.cancel_drag((w*.52,h*.56),(w*.31,h*.48),
            "P.stage.press&&P.stage.travel>0&&Math.abs(P.stage.yaw)>.12",
            "!P.stage.press&&!P.stage.goal&&!P.stage.auto")
        self.step(.92);self.check("P.stage.speed<.01&&Math.abs(P.stage.yaw)<.01")
        self.fly()
        self.step(2.14);self.capture("breach")
        self.tap("pilot");self.expect("longtable")
        self.step(2.057);self.capture("loan")
        self.step(2.33);self.capture("guest")
        self.step(2.2)
        self.check("P.voyage.guest===1&&P.voyageGrade(P.voyage).p.broken===2")
        self.restore("longtable")
        self.actions("replies cart");self.step(.88);self.capture("heritage")
        self.actions("leave try-sky")
        self.check("P.voyage.last.join()==='90,0,3'&&!P.voyage.guest")
        self.expect("ribbons")

    def fly(self):
        self.tap("pilot")
        self.advance_until("P.stage.rest",dt=1.31,limit=20)
        self.check("P.stage.travel===P.stage.legs[P.stage.current].length")
        self.step(.61)

    def gold(self):
        self.actions("tie wind-1 wind-1")
        self.check("P.voyage.thread.join()==='80,20'")
        self.drag(self.screen("#silk-end-1"),self.screen("#wish-1"))
        self.check("P.voyage.thread.join()==='60,60'")
        self.actions("hear-0 answer cast launch")
        self.expect("nightpost")
        self.fly();self.check("!P.stage.legs[0].goal")
        self.tap("pilot");self.check("P.stage.current===1&&P.stage.legs[1].goal")
        self.advance_until("P.stage.rest",dt=.908,limit=18)
        self.step(2.154);self.capture("bloom")
        self.actions("pilot skip");self.expect("longtable")
        self.check("P.voyage.guest===2&&P.voyageGrade(P.voyage).p.kept")
        self.capture("flowers")
        now=self.save_point()["voyage"]
        self.tap("album");self.check("P.stage.photo===1")
        assert "多重最优" in self.hud()
        self.tap("distance");self.step(.875)
        self.check("P.stage.reach>.99")
        self.tap("photo-2")
        self.check("P.stage.photo===2")
        w,h=self.page.evaluate("[P.view.w,P.view.h]")
        self.drag(screen(self,w*.18,h*.48),screen(self,w*.44,h*.47))
        self.check("P.stage.photo===1")
        self.actions("photo-2 distance album")
        self.check("!P.stage.photo&&!P.stage.wide")
        assert self.save_point()["voyage"]==now
        self.tap("try-sky")
        self.actions("tie wind-0 cast launch land skip")
        self.check("!P.voyage.guest&&P.voyageGrade(P.voyage).p.full")
        self.capture("empty-seats")
        self.tap("replies")
        self.check("!document.querySelector('[data-id=cart]')")
        assert "多重最优" in self.hud()
        self.actions("leave try-sky")
        self.tap("short-1")
        self.actions("cast launch land skip replies")
        self.check("!P.voyage.guest&&!P.voyageGrade(P.voyage).p.full&&!document.querySelector('[data-id=cart]')")
        self.actions("leave title")
        self.expect("cover")

    def copies(self):
        old=self.save_point();writes=len(self.versions)
        for ch in [1,2,3]:
            self.actions("chapters chapter-"+str(ch))
            self.check("P.practice")
            if ch==1:
                self.actions("skip skip");self.meet()
            if ch==2:
                self.actions("skip scope-1 choose hold-3 pin-bid wander")
            if ch==3:
                self.actions("skip wind-0 hear-0 answer pin-sky wander")
            self.actions("settings title")
            self.check("!P.practice")
            self.expect("cover")
            assert self.save_point()==old and len(self.versions)==writes
        self.tap("morning");self.expect("longtable")
        self.check("P.bidCertified(P.voyage)&&P.skyCertified(P.voyage)")


def run(opt):
    with browser(opt.directory) as (client,url):
        g=Sailor(client,url,tuple(map(int,opt.size.split('x'))),opt.fast,opt.out)
        if opt.out:opt.out.mkdir(parents=True,exist_ok=True)
        print("math",g.page.evaluate(Path(__file__).with_name("voyage_domain.js").read_text()),flush=True)
        g.birthday()
        if opt.rotate:g.tap("rotate")
        g.ship()
        if opt.rotate:g.tap("rotate")
        g.blue()
        if opt.rotate:g.tap("rotate")
        g.gold()
        g.copies()
        assert not g.errors,g.errors
        print("PASS first invitation",opt.size,g.events,"touches",len(g.versions),"durable writes")


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("directory",type=Path)
    parser.add_argument("--fast",action="store_true")
    parser.add_argument("--rotate",action="store_true")
    parser.add_argument("--size",default="390x844")
    parser.add_argument("--out",type=Path)
    run(parser.parse_args())
