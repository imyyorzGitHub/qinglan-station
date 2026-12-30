"""Play one day, with real touchscreen input and no grants of money or progress.

The extra clock in the probe runs animation only. advance() is walking time
after the player chooses a place, never a teleport or a tap on a quest.
The finite-domain test runs on copies of the diary, before visiting town.
"""
import argparse
import json
from pathlib import Path

from chapter import Touch
from host_contract import wait
from mobile_page import browser


HERE = Path(__file__).resolve().parent
SLOT = "windbell.homecoming.v1"


class Player(Touch):
    def step(self,dt=.24):
        super().step(dt)
        assert "undefined" not in self.hud() and "NaN" not in self.hud(), self.hud()

    def point_btn(self,name):
        e=self.page.locator('button[data-id="'+name+'"]').last
        assert e.count(),(name,self.hud())
        box=e.bounding_box()
        assert box is not None,(name,self.hud())
        return (box["x"]+box["width"]/2,box["y"]+box["height"]/2)

    def press(self,name,dt=.19):
        # Scroll the folio, without firing the action or changing the game.
        self.page.evaluate("""id=>{
            const b=document.querySelector('button[data-id="'+id+'"]');
            if(!b)return;
            const body=b.closest("[data-scroll]");
            if(body){
                const l=P.fieldBox(body),a=P.fieldBox(b);
                if(a.top<l.top||a.bottom>l.bottom)body.scrollTop+=a.top-l.top-(l.height-a.height)/2;
            }
        }""",name)
        self.tap(name,dt)

    def save_point(self):
        self.settle()
        assert set(self.storage)=={SLOT}, list(self.storage)
        return json.loads(self.storage[SLOT])

    def resume(self,target):
        old=self.save_point()
        self.reload()
        self.check("P.port.key==='"+SLOT+"'")
        self.tap("morning")
        self.expect(target)
        state=self.page.evaluate("P.book")
        for k in ["story","day","take","coins","sold","rings","hung","dawn"]:
            assert old[k]==state[k],(target,k,old[k],state[k])

    def advance_until(self,condition,limit=100,dt=.431):
        for i in range(limit):
            if self.page.evaluate(condition):return
            self.step(dt)
        raise AssertionError((condition,self.page.evaluate("[P.stage.key,P.stage.age,P.book.phase]"),self.hud()))

    def get_baking(self,slow=False):
        self.check("P.book.story===0&&P.port.key==='"+SLOT+"'")
        if slow:
            self.drag(self.point("P.chime.point"),(self.page.viewport_size['width']*.33,self.page.viewport_size['height']*.54),.25)
        else:self.tap("morning")
        self.expect("intro")
        if slow:
            self.step(1.46)
            assert "叮当" in self.hud()
            self.step(3.31)
        else:self.tap("skip")
        self.expect("bluesky")
        if slow:self.step(3.63)
        else:self.tap("skip")
        self.expect("chat")
        if slow:
            self.tap("pause-chat")
            self.step(9)
            self.check("P.stage.index===0&&P.stage.paused")
            self.tap("pause-chat")
            self.advance_until("P.stage.key==='town'",limit=10,dt=9.1)
        else:self.meet()
        self.expect("town")
        self.check("P.book.day===1&&!P.book.guide&&!P.village.walking&&!P.dawn.prints.length&&!P.dawn.heard")
        self.check("!document.querySelector('[data-id=goal]')&&!document.querySelector('[data-id=offer]')")

    def bench(self):
        self.drive("day-desk")
        self.expect("workbench")
        self.check("P.dawn.desk&&P.book.phase===0")

    def pier(self,first=True):
        self.tap("day-chart")
        self.drive("walk-pu")
        if first:self.meet()
        self.expect("doorstep")
        self.check("P.dawn.heard===2&&!P.dawn.order")
        self.tap("take-order")
        self.check("P.dawn.order&&P.dawn.paperBag")
        self.expect("town")

    def move_piece(self,a,b):
        self.drag(self.point_btn(a),self.point_btn(b),.29)

    def knead(self,pos):
        self.tap("spot-"+str(pos))
        self.check(f"P.dawn.board[{pos}]===0")

    def make_one(self,pos,fruit):
        self.knead(pos)
        for _ in range(fruit):self.tap("apricot-bin")
        self.check(f"P.dawn.board[{pos}]==={fruit}")

    def light(self):
        self.tap("fire")
        self.check("P.stage.popup==='fire'")
        self.tap("leave")
        self.check("!P.stage.popup&&P.book.phase===0")
        self.tap("fire")
        self.tap("burn")
        self.expect("oven")
        self.check("P.book.phase===1&&!P.dawn.history.length&&!P.book.take")

    def shop(self,expected,reload=False,manual=False):
        if reload:self.resume("oven")
        self.advance_until("P.stage.key==='shop'")
        self.advance_until("P.book.phase===3&&P.stage.age-P.stage.welcome>=.52")
        if manual:
            pos=self.page.evaluate("""()=>{const p=P.stage.hits[P.stage.slot],d=P.display;
                return !d.turn?[p.x,p.y]:d.turn===1?[d.width-p.y,p.x]:[p.y,d.height-p.x];
            }""")
            self.page.touchscreen.tap(*pos)
            self.step(.081)
            self.check("P.stage.tx===P.stage.slot")
        self.advance_until("P.book.sold!==0")
        if reload:
            self.check("P.book.phase===3&&P.book.sold!==(1<<P.book.tray.length)-1")
            if self.page.evaluate("P.dawn.order"):self.check("P.book.sold===7&&P.book.take===8")
            self.resume("shop")
        self.advance_until("P.stage.key==='smith'")
        self.check(f"P.book.phase===4&&P.book.take==={expected}&&P.book.coins==={expected}")
        self.capture("smith-"+str(expected))
        if reload:self.resume("smith")
        self.check("P.dawn.spend===-1")
        for v in [10,11]:
            assert self.page.locator("button[data-id=pay-"+str(v)+"]").is_disabled()==(v>expected)

    def close(self,price,reload=False,rewind=False):
        cash=self.page.evaluate("P.book.take")
        self.tap("pay-"+str(price))
        if price or cash>=10:
            self.tap("rethink")
            self.check("P.dawn.spend===-1&&P.book.coins===P.book.take")
            self.tap("pay-"+str(price))
            self.tap("commit")
        self.check(f"P.dawn.spend==={price}&&P.book.coins==={cash-price}")
        if price:
            self.meet()
            self.expect("chime")
            self.step(.52)
            if price==11:
                # Touch the actual 3D clapper, not the accessible button. Both
                # gestures must use the same physics in a wide or narrow view.
                self.drag(self.point("P.stage.tongue"),self.point("P.stage.hook"),.63)
            else:
                self.tap("ring",.63)
            self.check("P.book.hung&&P.book.rings===0")
            if price==11:
                x,y=self.point("P.stage.strip")
                width=self.page.viewport_size['width']
                self.drag((x,y),(width*.85 if x<width/2 else width*.15,y),.372)
            else:
                self.tap("ring",.372)
            self.check("P.book.rings===1")
            if reload:self.resume("chime")
            self.advance_until("P.stage.key==='returning'")
            self.check("P.book.hung&&P.book.rings===3")
        else:
            self.expect("breakwater")
            self.check("!P.book.hung&&!P.book.rings")
            if reload:self.resume("breakwater")
            self.step(4.114);self.capture("wave")
            self.step(2.08)
        self.expect("returning")
        self.check("P.dawn.departed")
        if reload:self.resume("returning")
        self.advance_until("P.stage.key==='chat'")
        self.check("P.stage.npc==='lan'")
        lines=self.page.evaluate("P.stage.lines.map(q=>q.text).join('')")
        assert ("草帽" if not price else "红" if price==11 else "声") in lines,lines
        self.meet()
        self.expect("handinhand")
        self.step(2.461);self.capture("mother")
        self.advance_until("P.stage.key==='homeward'")
        self.check("P.book.story===5&&P.book.home&&P.book.day===1")
        self.step(1.201)
        self.capture("sunset-"+str(price))
        if reload:self.resume("homeward")
        self.tap("receipt")
        self.expect("notebook")
        assert "运筹学" in self.hud()
        self.check("!!document.querySelector('.captain-note')===(P.dawn.proved||P.dawn.packedProof)")
        self.check("P.stage.page==='bill'")
        self.press("try-bill")
        self.check("P.dawn.knobs.join()===[P.totals.x,P.totals.y].join()&&!document.querySelector('button[data-id=transfer]')")
        self.tap("leave")
        self.tap("replay")
        self.tap("leave")
        self.expect("homeward")
        self.check("P.book.home&&P.dawn.prints.length>0")
        self.tap("replay")
        if rewind:
            old=self.page.evaluate("[P.dawn.prints,P.dawn.knobs,P.dawn.matrix,P.dawn.board,P.dawn.order]")
            self.tap("rewind")
            self.expect("workbench")
            self.check("!P.book.coins&&!P.book.take&&!P.book.sold&&!P.book.heat&&!P.book.rings&&!P.book.hung&&!P.book.home&&!P.dawn.departed")
            self.check("P.dawn.desk&&P.dawn.last.length===4&&P.dawn.spend===-1&&P.book.story===3")
            assert self.page.evaluate("[P.dawn.prints,P.dawn.knobs,P.dawn.matrix,P.dawn.board,P.dawn.order]")==old
            self.resume("workbench");self.tap("notes");assert "上回" in self.hud()
            self.tap("leave")
            return
        self.tap("newday")
        self.expect("intro")
        self.check("P.book.story===0&&!P.dawn.prints.length&&!P.dawn.order&&!P.dawn.heard&&!P.book.take&&!P.book.coins")
        self.save_point()

def ordinary(g,deep):
    g.get_baking(slow=deep)
    g.bench()
    g.tap("post");g.tap("look-map");g.tap("leave");g.expect("workbench")
    g.move_piece("dough-bin","spot-3")
    g.check("P.dawn.board.join()==='-1,-1,-1,0'")
    g.tap("fire");g.check("!P.stage.popup&&P.book.phase===0")
    g.move_piece("apricot-bin","spot-3")
    g.move_piece("apricot-bin","spot-3")
    g.knead(1)
    g.move_piece("spot-3","spot-1")
    g.check("P.totals.y===2&&P.totals.total===4")
    g.tap("stamp")
    if deep:g.resume("workbench")
    g.tap("spot-3");g.tap("apricot-bin")
    g.make_one(2,2);g.make_one(0,1)
    g.check("P.totals.x===2&&P.totals.y===2&&!P.totals.fruit&&!P.totals.dough")
    g.tap("apricot-bin");g.check("P.totals.total===10")
    g.tap("stamp");g.tap("notes")
    g.check("P.dawn.prints.length===2&&!P.dawn.proved")
    g.press("pick-1");g.press("lay-out")
    g.check("P.totals.y===2&&P.totals.total===4")
    g.tap("undo");g.check("P.totals.total===10")
    if deep:calculator(g)
    g.light()
    g.shop(10,deep,True)
    g.close(10,deep,rewind=deep)
    if deep:
        # No time travel before the story ends, no repeated briefing after
        # a voluntarily replayed bake. Today's choice can change the ending.
        g.check("P.dawn.last.join()==='2,2,0,10'&&P.dawn.proved")
        g.tap("street");g.pier()
        g.bench()
        g.tap("spot-2");g.tap("spot-2")
        g.check("P.totals.x===1&&P.totals.y===3&&P.totals.total===11")
        g.tap("fire");assert "多 1 枚" in g.hud()
        g.tap("burn");g.shop(11)
        g.close(11)


def ribbon(g,deep):
    g.get_baking()
    g.pier()
    g.tap("offer");g.tap("release-order")
    g.check("!P.dawn.order&&P.dawn.heard===2")
    g.pier(False)
    g.bench()
    g.make_one(2,2)
    g.tap("fire")
    g.check("!P.stage.popup&&P.totals.total===3")
    g.make_one(3,1);g.make_one(1,1);g.make_one(0,1)
    g.check("P.totals.total===11&&P.totals.fruit===1")
    g.tap("stamp")
    if deep:
        g.tap("offer");g.tap("release-order");g.check("P.totals.total===9")
        g.tap("stamp")
        g.tap("offer");g.tap("take-order");g.check("P.totals.total===11")
        g.tap("notes");g.tap("tab-proof")
        g.press("dough-value+");g.press("dough-value+");g.press("dough-value+")
        g.press("seal-proof");g.check("P.dawn.packedProof&&!P.dawn.proved")
        g.press("paper-normal")
        g.check("!P.dawn.paperBag&&P.dawn.order")
        g.press("seal-proof");g.check("!P.dawn.proved&&P.dawn.packedProof")
        g.tap("leave")
        g.tap("street");g.expect("town")
        g.bench();g.check("P.totals.total===11")
        g.resume("workbench")
    g.light()
    g.check("P.book.tray.join()==='1,1,1,0'")
    g.shop(11,deep,True)
    g.close(11,deep)


def wave(g,deep):
    g.get_baking()
    g.tap("rotate")
    g.check("P.display.turn!==0&&P.view.land")
    g.bench()
    g.move_piece("dough-bin","spot-1")
    g.move_piece("apricot-bin","spot-1")
    g.check("P.totals.y===1&&P.totals.total===2")
    g.move_piece("spot-1","apricot-bin");g.check("P.totals.raw===1")
    g.move_piece("spot-1","dough-bin");g.check("P.totals.raw===0&&P.totals.dough===4")
    g.make_one(3,2)
    g.light()
    g.shop(3)
    g.close(0,deep)


def calculator(g):
    g.tap("notes");g.tap("tab-model")
    g.check("P.dawn.matrix.every(n=>n===-1)&&!P.dawn.tested")
    g.press("measure");g.check("!P.dawn.tested")
    for i,n in enumerate((1,2,4,1,1,2)):
        g.press("write-"+str(i))
        g.press("ink-"+str(n))
    g.press("measure")
    g.check("!P.dawn.tested&&P.stage.feedback.includes('散卖价')")
    g.press("write-2");g.press("ink-3");g.press("measure")
    g.check("P.dawn.tested&&P.dawn.compare")
    g.press("chart-3-1");g.check("P.dawn.knobs.join()==='3,1'&&P.totals.total===10")
    g.press("transfer");g.expect("notebook")
    g.press("chart-1-2");g.press("equation")
    assert "x + y ≤ 4" in g.hud(),g.hud()
    g.press("transfer");g.check("P.totals.x===1&&P.totals.y===2")
    g.tap("undo");g.check("P.totals.total===10")
    g.tap("notes");g.tap("tab-proof")
    g.press("seal-proof");g.check("!P.dawn.proved")
    g.press("fruit-value+");g.press("dough-value+")
    g.press("seal-proof");g.check("P.dawn.proved&&!P.dawn.packedProof")
    g.press("why-limit")
    assert "上界" in g.hud()
    g.tap("leave")
    g.resume("workbench")
    g.check("P.dawn.proved&&P.dawn.tested&&P.totals.total===10")


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--bundle",type=Path,default=Path(".private/homecoming/test"))
    parser.add_argument("--fast",action="store_true")
    parser.add_argument("--quick",action="store_true")
    parser.add_argument("--only",choices=["ordinary","ribbon","wave","math"])
    parser.add_argument("--size")
    parser.add_argument("--shots",type=Path)
    args=parser.parse_args()
    if args.shots:args.shots.mkdir(parents=True,exist_ok=True)
    with browser(args.bundle) as (client,url):
        for name,fn,size in [
            ("ordinary",ordinary,(390,844)),
            ("ribbon",ribbon,(844,390)),
            ("wave",wave,(375,812)),
        ]:
            if args.only and args.only not in [name,"math"]:continue
            if args.size:size=tuple(map(int,args.size.split("x")))
            g=Player(client,url,size,args.fast,args.shots)
            if not args.only and name=="ordinary" or args.only=="math":
                print("math",g.page.evaluate((HERE/"homecoming_domain.js").read_text()),flush=True)
                if args.only=="math":break
            try:fn(g,not args.quick)
            except Exception:
                if args.shots:g.page.screenshot(path=args.shots/("failed-"+name+".png"))
                print("stage",g.page.evaluate("[P.stage.key,P.stage.age,P.book.phase,P.book.story,P.dawn.board]"),g.hud()[:260],flush=True)
                raise
            g.settle()
            assert not g.errors and not g.page.evaluate("P.failures.length")
            print("PASS",name,size,g.events,"touches",len(g.versions),"writes")
            g.page.close()
