"""From an empty local diary through the first night, using touch input.

The probe advances simulation time between gestures, never awards items
or changes game state. Reload the document in the middle of a sale. In
--fast mode only GL drawing is stubbed. Use a second run without that flag
for a rendered test. This suite does not need a connected account.
"""
import argparse
import json
from pathlib import Path

from host_contract import wait
from mobile_page import browser, mobile


LAUNCH = """
window.requestAnimationFrame=()=>1;
window.xhs={
    launchOptions:{miniToolEnv:{buildVersion:'9550000'}},
    miniTool:{
        getWindowInfo:async()=>({
            safeArea:{left:0,top:27,bottom:innerHeight-(innerHeight>500?28:13),right:innerWidth},
            menuButtons:{capsule:{width:96,height:34,bottom:innerHeight>500?84:48}}
        }),
        getStorage:async({key})=>({data:await readDiary(key)}),
        setStorage:async({key,data})=>{
            Pocket.loadDiary(JSON.parse(data));
            await writeDiary(key,data);return {errMsg:'setStorage:ok'}
        },
        vibrateShort:async({type})=>({errMsg:'vibrateShort:ok'})
    }
};
"""


class Touch:
    def __init__(self,b,url,size,fast,dest=None,scale=1):
        self.errors=[]
        self.page=p=mobile(b,size,scale,self.errors,watch_audio=True)
        self.driver=p.context.new_cdp_session(p)
        self.url=url
        self.fast=fast
        self.dest=dest
        self.storage={}
        self.versions=[]
        self.events=0
        p.expose_function("readDiary",lambda key:self.storage.get(key,""))
        p.expose_function("writeDiary",self.write)
        p.add_init_script(LAUNCH)
        self.reload()

    def write(self,key,data):
        self.storage[key]=data
        self.versions.append(json.loads(data))

    def reload(self):
        p=self.page
        p.goto(self.url)
        p.evaluate("window.P=Pocket;true")
        wait(p,"P.port.ready")
        assert p.evaluate("P.port.store"),p.evaluate("P.port.error")
        if self.fast:
            p.evaluate("P.gfx.gl.drawArrays=P.gfx.gl.drawElements=()=>{};true")
        self.step(.16)
        self.expect("cover")

    def expect(self,key):
        stage=self.page.evaluate("P.stage.key")
        assert stage==key,(stage,key,self.hud())

    def hud(self):
        return self.page.evaluate("document.getElementById('hud').innerText.replace(/\\n/g,' · ')")

    def check(self,expr):
        assert self.page.evaluate("!!("+expr+")"),(expr,self.hud())

    def step(self,dt=.24):
        state=self.page.evaluate("""dt=>{
            const frame=P.renderNow(dt);
            P.loadDiary(JSON.parse(JSON.stringify(P.book)));
            return [frame.key,frame.gl,P.port.error,P.port.warning];
        }""",dt)
        assert not any(state[1:]),(state,self.hud())
        # A browser can cancel and reissue a local audio range in between
        # two simulated frames. A failed read is cleared by mobile_page
        # only if the very same blob URL subsequently finishes.
        for _ in range(40):
            if not self.errors or not all(e.startswith("failed media net::ERR_ABORTED blob:") for e in self.errors):
                break
            self.page.wait_for_timeout(25)
        assert not self.errors,self.errors

    def tap(self,name,dt=.21,walk=False):
        p=self.page
        point=p.evaluate("""name=>{
            const choices=[...document.querySelectorAll('button[data-id]')].filter(e=>e.dataset.id===name);
            for(const el of choices){
                const b=el.getBoundingClientRect();
                const x=b.x+b.width*.5,y=b.y+b.height*.5;
                const at=document.elementFromPoint(x,y);
                if(at&&at.closest('button')===el&&!el.disabled)return [x,y];
            }
            return null;
        }""",name)
        assert point,(name,self.hud(),p.viewport_size)
        p.touchscreen.tap(*point)
        self.events+=1
        if walk:p.evaluate("P.advance(654)")
        self.step(dt)

    def point(self,expr):
        q=self.page.evaluate("(()=>{const p="+expr+";return [p.x,p.y]})()")
        size=self.page.viewport_size
        assert 0<q[0]<size['width'] and 0<q[1]<size['height'],q
        return q

    def drag(self,start,finish,dt=.42):
        for i in range(11):
            x,y=[u+(v-u)*i/10 for u,v in zip(start,finish)]
            self.driver.send('Input.dispatchTouchEvent',dict(
                type="touchMove" if i else "touchStart",
                touchPoints=[dict(x=x,y=y,id=25,radiusX=4,radiusY=4,force=.65)]))
        self.driver.send('Input.dispatchTouchEvent',dict(type="touchEnd",touchPoints=[]))
        self.events+=1
        self.step(dt)

    def meet(self):
        n=0
        while self.page.evaluate("P.stage.key==='chat'"):
            self.tap("next",.51)
            n+=1
            assert n<33,self.hud()
        assert n>0,self.hud()

    def capture(self,name):
        print(name,self.events,self.page.evaluate("[P.stage.key,P.book.story,P.book.phase,P.book.coins,P.book.spare]"))
        if self.dest and not self.fast:
            self.page.screenshot(path=str(self.dest/(name+".png")))

    def settle(self):
        wait(self.page,"!P.port.writing&&P.port.next===null")
        self.check("!P.port.warning&&!P.port.error")

    def drive(self,name="goal"):
        self.tap(name,.11,True)


def run(g,path):
    g.capture("01-cover")
    # The bell and the guest book share the same single captured pointer.
    g.tap("begin")
    g.expect("intro")
    g.step(1.2)
    g.step(1.52)
    g.step(1.79)
    g.meet()
    g.expect("town")
    g.check("P.book.story===2")
    g.capture("02-parcel")
    g.drive()
    g.meet()
    g.check("P.book.story===3")
    g.drive()
    g.expect("sluice")
    g.tap("gate0",.52)
    g.tap("gate1",.22)
    g.tap("gate1",.87)
    g.tap("gate2",.81)
    g.capture("03-water")
    g.drive("again-go")
    g.expect("mill")
    for label in ("haul","rope","haul"):g.tap(label)
    g.step(.98)
    for i in range(3):
        g.drive("again-go")
        g.expect("orchard")
        g.tap("shake",3.41)
        g.tap("scoop")
        g.tap("scoop")
    g.check("P.book.fruit===63&&P.book.flour===1")
    g.capture("04-orchard")
    g.drive("again-go")
    g.expect("dough")
    for _ in range(4):g.tap("press",.25)
    g.step(.947)
    g.tap("plan")
    g.expect("bench")
    if path=="rolls":
        for _ in range(4):g.tap("roll",.38)
    else:
        for _ in range(3):g.tap("pie",.38)
        g.check("P.balance().amount===9")
        if path=="split":
            g.drag(g.point("P.stage.dots[0]"),g.point("P.stage.hits[0]"))
            g.check("P.balance().amount===10&&P.book.tray.join()==='1,0,0,1'")
    g.capture("05-tray")
    g.tap("pack")
    g.drive()
    g.expect("oven")
    g.tap("bake",.16)
    g.step(.81)
    g.tap("fan",1.)
    g.step(4.94)
    g.tap("pop",.51)
    g.step(.82)
    g.check("P.book.phase===2")
    g.capture("06-oven")
    g.drive("again-go")
    g.expect("shop")
    g.tap("open-stall",1.)
    g.step(.87)
    prices=[]
    for i in range(g.page.evaluate("P.book.tray.length")):
        g.check("P.stage.tx===-1")
        slot=g.page.evaluate("P.book.tray.findIndex((v,j)=>v===P.stage.want&&!(P.book.sold&(1<<j)))")
        assert slot>=0
        price=g.page.evaluate("P.stage.want===0?3:2")
        point=g.point("P.stage.hits["+str(slot)+"]")
        g.drag(point,g.point("P.stage.buyer"),.628)
        prices.append(price)
        if i==0:
            # A second tap during the hand-over should not sell a second item.
            g.page.touchscreen.tap(*point)
            g.step(.18)
        g.check("P.book.take==="+str(sum(prices)))
        if i==1:
            g.settle()
            g.capture("07-interruption")
            g.reload()
            g.check("P.book.phase===3&&P.book.take==="+str(sum(prices)))
            g.tap("begin")
            g.drive()
            g.expect("shop")
        else:g.step(1.193)
        g.step(.89)
    g.capture("08-sold")
    g.check("P.book.phase===4&&P.book.memo.length===1&&P.book.coins==="+str(sum(prices)))
    g.tap("close-day")
    if path!="split":
        g.meet()
        for _ in range(10-sum(prices)):
            g.drive()
            g.step(.81)
    g.check("P.book.coins+P.book.spare===10")
    g.drive()
    g.meet()
    g.expect("smith")
    for _ in range(3):g.tap("hammer",.512)
    g.step(.79)
    g.capture("09-smith")
    g.tap("take-copper")
    g.meet()
    g.check("P.book.coins===0&&P.book.spare===0&&P.book.story===4")
    g.drive()
    g.expect("chime")
    g.tap("ring",.65)
    for _ in range(3):
        g.tap("ring",.164)
        g.step(.72)
    g.check("P.book.hung&&P.book.rings===3")
    g.step(1.78)
    g.expect("returning")
    for dt in [1.89,1.452,1.55,2.11,1.957]:g.step(dt)
    g.meet()
    g.expect("supper")
    g.step(3.7)
    g.capture("10-family")
    g.tap("morning",.7)
    g.expect("town")
    g.settle()
    g.check("P.book.day===2&&P.book.home&&P.book.phase===0&&P.book.tray.length===0")
    g.check("P.book.first[2]==="+str(sum(prices)))
    g.capture("11-tomorrow")
    print("PASS",path,"gestures",g.events,"acknowledged snapshots",len(g.versions))


if __name__=="__main__":
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("bundle",type=Path)
    ap.add_argument("--route",choices=["split","pies","rolls"],default="split")
    ap.add_argument("--size",default="390x844")
    ap.add_argument("--fast",action="store_true")
    ap.add_argument("--shots",type=Path)
    ap.add_argument("--scale",type=float,default=1)
    args=ap.parse_args()
    if args.shots:args.shots.mkdir(parents=True,exist_ok=True)
    with browser(args.bundle) as (b,url):
        g=Touch(b,url,list(map(int,args.size.split("x"))),args.fast,args.shots,args.scale)
        run(g,args.route)
