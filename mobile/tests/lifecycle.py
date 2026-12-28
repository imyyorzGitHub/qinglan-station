"""Touch the real recovery UI, lose actual GL contexts, disable WebGL.

Run against a development package. Does not require a logged-in host.
"""
import argparse
from pathlib import Path
from host_contract import wait
from mobile_page import browser, mobile


CHROME = """
window.writes=[];
window.xhs={launchOptions:{miniToolEnv:{buildVersion:'9550012'}},miniTool:{
    getWindowInfo:async()=>({
        safeArea:{top:19,left:0,right:innerWidth,bottom:innerHeight-(innerHeight<500?13:28)},
        menuButtons:{capsule:{width:82,height:35,bottom:innerHeight<500?48:84}}
    }),
    getStorage:async()=>({data:""}),
    setStorage:async({key,data})=>{writes.push([key,data]);return {errMsg:"setStorage:ok"}}
}};
"""


def snap(p,name):
    if args.frames:
        args.frames.mkdir(parents=True,exist_ok=True)
        p.screenshot(path=args.frames/(name+".png"))


def tap(p,selector):
    loc=p.locator(selector).first
    bb=loc.bounding_box()
    assert bb and not loc.is_disabled(),selector
    x=bb['x']+bb['width']*.5
    y=bb['y']+bb['height']*.5
    assert p.evaluate("([x,y,s])=>document.elementFromPoint(x,y).closest(s)!==null",[x,y,selector]),(selector,x,y)
    p.touchscreen.tap(x,y)


def no_gl(b,url,android=False):
    errors=[]
    p=mobile(b,(320,568),1,errors)
    p.add_init_script(CHROME+("window.PointerEvent=undefined;" if android else ""))
    p.goto(url)
    wait(p,'window.Pocket && Pocket.problem && Pocket.port.ready')
    p.evaluate('window.P=Pocket;window.first=JSON.stringify(P.book);true')
    tap(p,'#restart')
    wait(p,"P.failures.length===2")
    tap(p,'#compat')
    wait(p,"!!document.querySelector('#paper-bakery')")
    def do(key):
        tap(p,'#paper-bakery [data-id="'+key+'"]')
    snap(p,"mini-no-gpu")
    do("mix0")
    do("mix1")
    do("take0")
    assert p.evaluate("P.paper.slots")==[1]
    do("again")
    assert p.evaluate("P.paper.slots")==[]
    for n,plan in enumerate(["0011","1111","000","0111","000"],1):
        for choice in plan:
            do("mix"+choice)
        if n==1:
            p.wait_for_timeout(315)
            snap(p,"mini-treats")
        if n==2:
            p.set_viewport_size({"width":568,"height":320})
            wait(p,"P.view.land && P.view.top===48")
            snap(p,"mini-side")
        do("wrap")
        assert p.evaluate("P.paper.closed && P.paper.stamps")==2**n-1
        do("next")
    assert p.evaluate("P.paper.day===1&&!P.paper.slots.length&&!P.paper.stamps")
    do("retry")
    wait(p,"P.failures.length===3")
    tap(p,'#compat')
    assert p.evaluate("JSON.stringify(P.book)===window.first && !writes.length")
    assert all('图形暂不可用' in msg for msg in errors),errors
    print("PASS no WebGL, 5 markets without writes, "+("old touch" if android else "pointers"))
    p.close()


def loss(b,url):
    errors=[]
    p=mobile(b,(360,740),1,errors)
    p.add_init_script(CHROME)
    p.goto(url)
    wait(p,"window.Pocket && Pocket.frames>2 && Pocket.port.ready",22)
    p.evaluate("window.P=Pocket;window.first=JSON.stringify(P.book);true")
    rebuild=p.evaluate("P.sampling.rebuild")
    p.evaluate('for(let i=0;i<20;i++)P.resize()')
    assert p.evaluate("P.sampling.rebuild")==rebuild
    point=p.evaluate("P.chime.point")
    c=p.context.new_cdp_session(p)
    c.send("Input.dispatchTouchEvent",{"type":"touchStart","touchPoints":[{"x":point["x"],"y":point["y"]}]})
    assert p.evaluate("P.chime.pressed && !!P.input")
    p.evaluate('window.dispatchEvent(new Event("pagehide"))')
    at=p.evaluate("P.frames")
    p.wait_for_timeout(230)
    assert p.evaluate("P.frames")==at
    assert p.evaluate('!P.chime.pressed && !P.raf && !P.input && P.mixer.muted')
    c.send("Input.dispatchTouchEvent",{"type":"touchCancel","touchPoints":[]})
    p.evaluate('window.dispatchEvent(new Event("pageshow"))')
    wait(p,"P.frames>"+str(at))
    assert p.evaluate("!P.mixer.muted")
    print("PASS hide/show, sound, captured touch, no same-size reallocations")
    for n in range(1,4):
        p.evaluate('window.ext=P.gfx.gl.getExtension("WEBGL_lose_context");ext.loseContext()')
        wait(p,"P.problem && P.paused && !P.raf && P.mixer.muted")
        before=p.evaluate("P.frames")
        if n==3:
            tap(p,"#compat")
            tap(p,'#paper-bakery [data-id="mix1"]')
        p.wait_for_timeout(110)
        p.evaluate("ext.restoreContext()")
        if n==3:
            wait(p,"document.getElementById('back-to-harbour').textContent==='回到小镇'")
            assert p.evaluate('P.paper.slots[0]===1 && P.paused')
            tap(p,"#back-to-harbour")
        wait(p,"!P.problem && !P.paused && P.frames>"+str(before+1),15)
        status=p.evaluate("[P.gfx.gl.getError(),P.gfx.gl.isContextLost()]")
        assert status==[0,False],status
        assert p.evaluate('JSON.stringify(P.book)===first && !writes.length')
        if n>1:
            assert p.evaluate("P.quality===0 && P.gfx.low")
        print("PASS context restored",n,"draws",p.evaluate("P.gfx.draws"))
    snap(p,"mini-recovered")
    tap(p,'[data-id="begin"]')
    wait(p,"P.stage.key==='intro'||P.stage.key==='chat'")
    assert not errors,errors
    p.close()


def resting(b,url):
    errors=[]
    p=mobile(b,(375,812),1,errors)
    p.add_init_script(CHROME)
    p.goto(url)
    wait(p,"window.Pocket && Pocket.frames>=1",24)
    p.evaluate("window.P=Pocket;P.diary(0)")
    wait(p,"P.stage.key==='diary'&&!P.raf",8)
    at=p.evaluate("P.frames")
    p.wait_for_timeout(208)
    assert p.evaluate("P.frames")==at
    tap(p,'[data-id="leaf-1"]')
    wait(p,"P.stage.tab===1&&!!document.querySelector('.trial-art')&&!P.raf")
    assert p.evaluate("P.frames")>at
    # Even the *first* rotated paint must discard the old top/right edges.
    p.evaluate("""() => {
        window.onTurn=null;
        window.addEventListener("resize",()=>{
            requestAnimationFrame(()=>window.onTurn=[P.view.top,P.view.right]);
        },{once:true})
    }""")
    p.set_viewport_size(dict(width=820,height=377))
    wait(p,"P.view.land&&window.onTurn&&!P.raf")
    assert p.evaluate("window.onTurn")==[48,0]
    tap(p,'[data-id="leaf-0"]')
    wait(p,"P.stage.tab===0&&!P.raf")
    tap(p,'[data-id="chart"]')
    wait(p,"P.stage.key==='chart'&&!P.raf")
    tap(p,'[data-id="leave"]')
    wait(p,"P.stage.key==='town'&&P.raf",12)
    assert not errors,errors
    print("PASS diary and map sleep and wake by touch or resize")
    p.close()


def minimum(b,url):
    errors=[]
    p=mobile(b,(392,788),2,errors)
    # Only the reported limits and optional extension change. All GL
    # compilation, texture uploads and draw calls still go to the driver.
    p.add_init_script("""const gl=WebGLRenderingContext.prototype,g=gl.getParameter,ex=gl.getExtension;
        gl.getParameter=function(k){
            if(k===this.MAX_VERTEX_UNIFORM_VECTORS)return 128;
            if(k===this.MAX_TEXTURE_SIZE)return 1024;
            return g.call(this,k)
        };
        gl.getExtension=function(k){return k==="OES_standard_derivatives"?null:ex.call(this,k)};
    """)
    p.goto(url)
    wait(p,'window.Pocket && (Pocket.frames>2||Pocket.problem)',20)
    p.evaluate("window.P=Pocket;true")
    wait(p,"P.gfx.textures.sky.width===1024")
    assert p.evaluate("!P.problem && P.gfx.cap===34 && !P.gfx.aa && P.view.dpr<=1.5")
    rigs=p.evaluate("""()=>Object.keys(P.atlas.rigs).map(name=>{
        const v=P.paletteFor(name,34);
        if(v.map.some(k=>!Number.isInteger(k)||k>=v.bones.length))throw Error(name);
        return v.bones.length
    })""")
    shaders=p.evaluate("""()=>Object.keys(P.glPrograms).map(key=>!!P.gfx.program(key))""")
    assert all(shaders) and max(rigs)<=34
    assert p.evaluate("P.gfx.gl.getError()===0")
    assert not errors
    print("PASS compact palette",len(rigs),"rigs",max(rigs),"bones and",len(shaders),"programs")
    p.close()


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("directory",type=Path)
    parser.add_argument("--frames",type=Path)
    parser.add_argument("--only")
    args=parser.parse_args()
    if args.only in (None,'paper'):
        with browser(args.directory,webgl=False) as (b,url):
            no_gl(b,url)
            no_gl(b,url,True)
    if args.only!='paper':
        with browser(args.directory) as (b,url):
            if args.only in (None,'loss'):
                loss(b,url)
            if args.only in (None,'min'):
                minimum(b,url)
            if args.only in (None,'rest'):
                resting(b,url)
