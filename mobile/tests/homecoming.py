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
SLOT = "windbell.birthday.v1"


def check_day_text(text):
    # The shared renderer also ships multi-day code. Only the bakery sign
    # may still mention a wind chime on this playable day.
    copy="".join(text.split()).replace("风铃面包房","")
    for old in ("undefined","NaN","风铃","修铃","铃舌","铜料","外港","外湾下锚",
                "守灯公约","筹11枚","灯款11枚","交11枚","补一枚"):
        assert old not in copy,(old,text)


class Player(Touch):
    def step(self,dt=.24):
        super().step(dt)
        check_day_text(self.hud())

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
        self.tap("morning")
        self.expect("intro")
        if slow:
            self.step(1.46)
            assert "今晚妈妈的邮船" in self.hud()
            self.step(3.31)
            assert "一起吹" in self.hud()
            self.step(4.6)
        else:self.tap("skip")
        self.expect("bluesky")
        if slow:
            self.step(2.91)
            assert "灯塔的灯泡烧了" in self.hud()
            self.step(3.79)
            assert "海雾" in self.hud()
            self.step(4.48)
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
        assert "还需 10" in self.hud() and "今夜靠岸" not in self.hud()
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
        stranded=expected<10
        target="anchorage" if stranded else "smith"
        self.advance_until("P.stage.key==='"+target+"'")
        self.check(f"P.book.phase===4&&P.book.take==={expected}&&P.book.coins==={expected}")
        self.capture(target+"-"+str(expected))
        if reload:self.resume(target)
        if stranded:
            self.check("P.dawn.spend===0&&!P.dawn.sent")
        else:
            self.check("P.dawn.spend===-1&&P.book.story===3")
            self.check("!!document.querySelector('[data-id=pay-10]')===true")
            self.check("!document.querySelector('[data-id=pay-11]')&&!document.querySelector('[data-id=pay-0]')")

    def claim(self):
        self.expect("smith")
        self.check("!P.dawn.proved&&P.book.take===10&&P.dawn.spend===-1")
        self.tap("argue")
        self.check("P.stage.page==='proof'&&!P.dawn.paperBag")
        self.press("seal-proof")
        self.check("!P.dawn.proved&&!P.goldenSail(P.book)")
        self.press("fruit-value+")
        self.press("fruit-value+")
        self.press("seal-proof")
        self.check("!P.dawn.proved")
        assert "不能断定" in self.hud(),self.hud()
        self.press("fruit-value-");self.press("dough-value+")
        self.press("seal-proof")
        self.check("P.dawn.proved&&P.dawn.tags.join()==='1,1'&&P.goldenSail(P.book)")
        self.capture("pledge")
        self.tap("leave")
        self.expect("smith")
        self.check("P.book.coins===10&&P.dawn.spend===-1")

    def mooring(self,i,k):
        return self.page.evaluate("""([i,k])=>{
            const pt=P.stage.rails[i][k+5],d=P.display;
            return !d.turn?[pt.x,pt.y]:d.turn===1?[d.width-pt.y,pt.x]:[pt.y,d.height-pt.x];
        }""",[i,k])

    def sail(self,reload=False):
        self.expect("pilot")
        self.check("P.dawn.spend>0&&!P.dawn.sent&&!P.dawn.departed&&!P.book.home&&!P.stage.course.clear")
        self.tap("pilot-help");self.tap("leave")
        self.capture("chart")
        self.tap("signal");self.step(2.6)
        self.check("P.stage.blocked&&P.stage.course.first&&!P.dawn.sent")
        self.step(9.6)
        self.expect("pilot")
        for i,k in enumerate([4,-4]):self.page.touchscreen.tap(*self.mooring(i,k));self.step(.2)
        self.check("P.dawn.marks.join()==='4,-4'&&!P.stage.course.first&&P.stage.course.late")
        self.tap("signal");self.step(3)
        self.check("P.stage.blocked&&!P.dawn.sent&&!P.dawn.departed")
        if reload:self.resume("pilot")
        self.tap("reset-lights")
        self.check("P.dawn.marks.join()==='0,0'")
        for i,k in enumerate([2,-2]):self.drag(self.mooring(i,0),self.mooring(i,k))
        self.check("P.dawn.marks.join()==='2,-2'&&P.stage.course.clear&&!P.dawn.sent")
        if reload:self.resume("pilot")
        self.tap("signal")
        self.check("P.dawn.sent&&!P.dawn.departed&&!P.book.home&&P.stage.course.clear")
        if reload:self.resume("pilot")
        self.step(2.8)
        self.capture("pass")
        self.check("!P.dawn.departed&&!P.book.home")
        self.advance_until("P.stage.key==='returning'")

    def stranded(self,reload=False):
        self.expect("anchorage")
        self.check("P.book.story===4&&!P.dawn.spend&&!P.dawn.departed&&!P.dawn.sent")
        if reload:self.resume("anchorage")
        self.step(16.82)
        self.expect("anchorage")
        self.check("!P.book.hung&&!P.book.rings&&!P.book.home&&P.book.coins===P.book.take")
        self.capture("missed-birthday")
        assert "妈妈没赶上生日" in self.hud() and "再过一个月" in self.hud()
        self.tap("receipt");self.expect("notebook")
        assert "灯款还差" in self.hud() and "运筹学" in self.hud()
        self.tap("leave");self.expect("anchorage")
        old=self.page.evaluate("P.dawn.board")
        self.tap("rewind");self.expect("workbench")
        assert self.page.evaluate("P.dawn.board")==old
        self.check("P.dawn.last[3]===0&&!P.book.home&&!P.book.coins&&!P.book.sold&&!P.book.take&&!P.dawn.sent")
        if reload:self.resume("workbench")

    def close(self,price,reload=False,rewind=False,carry_on=False):
        if not price:
            self.stranded(reload);return
        cash=self.page.evaluate("P.book.take")
        if rewind and not self.page.evaluate("P.dawn.proved"):self.claim()
        self.tap("pay-10")
        self.check(f"P.dawn.spend===10&&P.book.coins==={cash-10}&&P.book.take==={price}")
        self.expect("lamp")
        self.step(4.21);self.capture("light")
        self.advance_until("P.stage.key==='pilot'")
        self.sail(reload)
        self.expect("returning")
        self.check("P.dawn.departed")
        if reload:self.resume("returning")
        self.advance_until("P.stage.key==='chat'")
        self.check("P.stage.npc==='lan'")
        lines=self.page.evaluate("P.stage.lines.map(q=>q.text).join('')")
        assert "草帽" in lines and "两盏灯" in lines,lines
        self.meet()
        self.expect("handinhand")
        self.step(2.461);self.capture("mother")
        self.advance_until("P.stage.key==='candles'")
        self.check("!P.book.hung&&!P.book.rings&&P.book.home&&P.dawn.departed&&!P.dawn.wishes")
        self.step(2.84)
        self.capture("cake")
        self.tap("wick-4")
        self.check("P.dawn.wishes===16")
        if reload:self.resume("candles")
        self.drag(self.point_btn("wick-3"),self.point_btn("wick-0"))
        self.check("P.dawn.wishes===31")
        self.advance_until("P.stage.key==='homeward'")
        self.check("P.book.story===5&&P.book.home&&P.book.day===1")
        self.step(1.201)
        self.capture("sunset-"+str(price))
        if carry_on:return
        if reload:self.resume("homeward")
        self.tap("receipt")
        self.expect("notebook")
        assert "运筹学" in self.hud()
        self.check("!!document.querySelector('.captain-note')===P.goldenSail(P.book)")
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
            self.check("!P.book.coins&&!P.book.take&&!P.book.sold&&!P.book.heat&&!P.book.rings&&!P.book.hung&&!P.book.home&&!P.dawn.departed&&!P.dawn.wishes")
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
        g.tap("fast-burn");g.expect("smith")
        g.check("P.book.coins===11&&P.book.sold===15&&P.dawn.spend===-1")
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
    if deep:
        # Rewinding preserves the actual tray. Follow the tempting single
        # high-price choice and then try a different use for the same fruit.
        g.make_one(0,2);g.make_one(1,2)
        assert "比上回多 6 枚" in g.hud()
        g.tap("fire");g.tap("fast-burn")
        g.check("P.book.take===9&&P.totals.dough===1&&!P.totals.fruit")
        g.stranded()
        g.knead(2);g.move_piece("spot-0","spot-2")
        g.check("P.totals.total===10&&!P.dawn.proved")
        g.tap("fire");g.tap("fast-burn");g.expect("smith")
        # No proof, no special order and no hidden contribution needed.
        g.check("!P.dawn.proved&&!P.goldenSail(P.book)&&P.book.coins===10")
        g.close(10)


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
