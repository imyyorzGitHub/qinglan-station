"""The shop counter uses a culled prefix of one mesh's index buffer.

Draw that shot twice at the same animation time in each orientation.
The check compares pixels, including the frame with the shutter raised.
"""
import argparse
from pathlib import Path
from mobile_page import browser,mobile

BOTH="""([low,openness])=>{
    const P=Pocket,g=P.gfx,gl=g.gl;
    P.quality=low?0:1;
    P.setStage('shop');
    P.stage.draw=P.stage.sash=openness;
    P.renderNow(.07);
    const subset=P.atlas.stall.count;
    const capture=(limit)=>{
        P.atlas.stall.count=limit;
        const report=P.renderNow(0);
        const w=gl.drawingBufferWidth,h=gl.drawingBufferHeight;
        const bytes=new Uint8Array(w*h*4);
        gl.readPixels(0,0,w,h,gl.RGBA,gl.UNSIGNED_BYTE,bytes);
        if(gl.getError()||report.gl)throw Error('WebGL error');
        return {bytes,tri:report.faces};
    };
    const all=capture(0),front=capture(subset);
    if(all.tri<=front.tri||!subset)throw Error("shop never used");
    let change=0,total=0,delta=0;
    for(let k=0;k<all.bytes.length;k+=4){
        let d=0;
        for(let i=k;i<k+3;i++)d=Math.max(d,Math.abs(all.bytes[i]-front.bytes[i]));
        if(!d)continue;
        total+=d;change++;delta=Math.max(delta,d);
    }
    return [all.tri,front.tri,change,total,delta];
}"""


def compare(b,url,size,errors,dest):
    p=mobile(b,size,1,errors)
    p.add_init_script("window.requestAnimationFrame=()=>1")
    p.goto(url)
    p.evaluate("()=>document.fonts.ready")
    p.evaluate("""()=>{
        Pocket.change({story:3,flour:1,fruit:63,water:3,knead:1,tray:[0,0,1,1],trim:[0,1,2,3],phase:2});
    }""")
    for low,openness in ((True,0),(False,1)):
        full,reduced,pixels,total,peak=p.evaluate(BOTH,[low,openness])
        print(size,"low" if low else "full",full,"→",reduced,"Δ",pixels,total,peak,flush=True)
        if dest:p.screenshot(path=dest/("shop-%d-%s.png"%(size[0],"lo" if low else "hi")))
        assert pixels==0,(size,low,pixels,total,peak)
    p.close()


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory")
    parser.add_argument("--shots",type=Path)
    args=parser.parse_args()
    if args.shots:args.shots.mkdir(parents=True,exist_ok=True)
    failures=[]
    with browser(args.directory) as (b,url):
        for size in [(844,390),(320,568),(393,639),(390,844),(834,852)]:
            compare(b,url,size,failures,args.shots)
    assert not failures,failures
    print("PASS full shop and facade share identical pixels")
