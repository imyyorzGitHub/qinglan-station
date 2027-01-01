"""Approximate GL allocation sizes and test repeated scene transitions.

Only buffer/texture/renderbuffer payload and logical handles are counted.
No claim is made about allocator overhead, framebuffer scaling, driver
tiling, total RSS or a real phone. Skip rasterization for rapid coverage.
"""
import argparse
import json
from pathlib import Path
from mobile_page import browser, mobile

TRACK = """
(()=>{
    window.requestAnimationFrame=()=>1;
    const a=WebGLRenderingContext.prototype;
    const usage=window.resources={Buffer:0,Texture:0,Program:0,Shader:0,Renderbuffer:0,Framebuffer:0,
        buffers:0,images:0,depth:0,peak:0};
    const sizes=new WeakMap(),bindings={};
    window.allocated=obj=>sizes.get(obj);
    function assign(k,t,value){
        usage[k]+=value-(sizes.get(t)||0);
        sizes.set(t,value);
        usage.peak=Math.max(usage.peak,usage.buffers+usage.images+usage.depth);
    }
    function replace(name,f){
        const original=a[name];
        a[name]=function(...args){
            const out=original.apply(this,args);
            f(this,out,...args);
            return out;
        };
    }
    for(const type of ["Buffer","Texture","Program","Shader","Renderbuffer","Framebuffer"]){
        replace("create"+type,(_,obj)=>{if(obj)usage[type]++});
        replace("delete"+type,(_,out,obj)=>{
            if(!obj)return;
            usage[type]--;
            if(sizes.has(obj))assign(({Buffer:"buffers",Texture:"images",Renderbuffer:"depth"})[type],obj,0);
        });
    }
    for(const type of ["Buffer","Texture","Renderbuffer"])replace("bind"+type,(_,out,t,obj)=>{bindings[t]=obj});
    replace("bufferData",(_,out,t,bytes)=>assign("buffers",bindings[t],typeof bytes==="number"?bytes:bytes.byteLength));
    replace("texImage2D",(_,out,...data)=>{
        const [t,level]=data;
        const bytes=data.length===6?data[5].width*data[5].height*4:data[3]*data[4]*4;
        if(level===0)assign("images",bindings[t],bytes);
    });
    replace("generateMipmap",(_,out,t)=>assign("images",bindings[t],Math.ceil(sizes.get(bindings[t])*4/3)));
    replace("renderbufferStorage",(_,out,t,fmt,w,h)=>assign("depth",bindings[t],2*w*h));
    a.drawArrays=a.drawElements=()=>{};
})();
"""

CLASSIC = """low=>{
    const P=Pocket,g=P.gfx;
    g.low=low;P.t=0;
    const row=(key,options,dt=.283)=>{
        P.setStage(key,options);
        const start=P.renderNow(dt),next=P.renderNow(.036);
        if(start.gl||next.gl)throw Error(key+" "+start.gl+"/"+next.gl);
    };
    P.change(P.newDiary());
    row("cover");
    P.change({story:3});
    for(const [x,z,dir] of [[1,-.08,.72],[3,16.9,-.26],[-13.82,-6.22,1.3],[10.87,.3,-2.6],[4.1,-11.,-.3]]){
        P.landHere(x,z,dir);P.toVillage(true);
        if(P.renderNow().gl)throw Error("walk");
    }
    for(const key of ["sluice","mill","orchard"])row(key);
    P.change({fruit:63,water:3,flour:1});
    row("dough");
    P.change({knead:1,tray:[0,0,1,1],trim:[0,1,2,3]});
    row("bench");
    P.change({phase:1});row("oven");
    P.change({phase:2});row("shop");
    P.change({phase:3});row("shop");
    P.change({story:5,home:true,hung:true,rings:3,phase:4,sold:15,take:10,first:[2,2,10,1],memo:[[1,2,2,10,10,1]]});
    P.landHere(-2.975,2.534);P.toVillage(true);P.mountWheel();P.renderNow();
    for(const key of ["rail","stage","whaleride","lamplight","relic","dining","soda","honey","supper"])row(key);
    P.tomorrow();
    P.change({flour:1,knead:1,fruit:63,tray:[1,0,0,1],trim:[0,0,0,1],honey:3,bloom:14,phase:3});
    row("shop");
    row("glaze",{who:"su",slot:0});
    P.runAction('pour-gold');P.renderNow(1.27);
    P.runAction('pour-gold');P.renderNow(1.27);
    row("weave",{});
    P.toVillage(true);P.renderNow();
    P.loadDiary(P.book);
"""

# Count the precise objects still owned at the end of the route. The light
# trail pass allocates one index and one streamed vertex buffer lazily.
AUDIT="""
    if(g.gl.getError())throw Error("frame");
    const sum=Object.values(g.cache).reduce((n,v)=>n+v.byteSize,0);
    if(!Number.isSafeInteger(g.resident)||g.resident!==sum)throw Error("mesh budget");
    const wash=g.postwash?[g.postwash.ix,g.postwash.vb]:[];
    const expected=2*(g.blocks.pages.length+Object.keys(g.cache).length)+1+wash.length;
    if(resources.Buffer!==expected)throw Error("unowned buffer handles: "+resources.Buffer+" / "+expected);
    const meshBytes=m=>allocated(m.verts)+allocated(m.faces);
    if(Object.values(g.cache).some(m=>meshBytes(m)!==m.byteSize))throw Error("per-mesh allocation");
    const pages=g.blocks.pages.reduce((n,p)=>n+meshBytes(p.mesh),0);
    const trail=wash.reduce((n,id)=>n+allocated(id),0);
    if(resources.buffers!==sum+pages+allocated(g.quad)+trail)throw Error("unowned geometry");
    const textures=Object.values(g.textures).map(t=>t.id).concat(g.shade,Object.values(g.labelImages));
    if(resources.Texture!==textures.length||resources.images!==textures.reduce((n,t)=>n+allocated(t),0))
        throw Error("unowned pixels");
    return Object.assign({},resources,{models:Object.keys(g.cache).length,resident:g.resident,
        labels:Object.keys(g.labelImages).length,pages:g.blocks.pages.length,ui:document.getElementsByTagName("*").length});
}"""


def story_route():
    from voyage_render import SCENES
    return """low=>{
    const P=Pocket,g=P.gfx;
    P.quality=low?0:1;
    P.setStage("cover");
    function sample(key,setup){
        setup();
        const first=P.renderNow(.033),next=P.renderNow(.033);
        if(first.gl||next.gl)throw Error(key+" "+first.gl+"/"+next.gl);
        if(g.low!==low)throw Error("Unexpected quality at "+key);
    }
    """+SCENES+"""
    if(!g.postwash)throw Error("light trails were not exercised");
    const checkSigns=(west,east)=>{
        const keys=g.chalkKeys;
        if(!keys||keys.join()!==west+","+east||!g.labelImages[west]||!g.labelImages[east])
            throw Error("stale signs: "+JSON.stringify(keys));
    };
    checkSigns("manifest-0","manifest-1");
    for(const chapter of [2,3]){
        const walk=P.journeyCopy(chapter);
        walk.voyage.page=chapter===2?"cargo":"ribbons";
        walk.voyage.inTown=true;
        P.editCopy(walk);
        for(const [x,z,turn] of [[-4.71,1.82,.003],[3.11,17.788,2.94]]){
            sample("walk",()=>{
                P.landHere(x,z);P.toVillage(true);
                Object.assign(P.village,{turn,focusY:P.village.y,pitch:.391});
            });
        }
        const suffix=chapter===2?"":"-night";
        checkSigns("rota"+suffix,"post"+suffix);
    }
    """+AUDIT


def exercise(b,url,n,story=False):
    errors=[]
    p=mobile(b,errors=errors)
    p.add_init_script(TRACK)
    p.goto(url)
    p.wait_for_function("()=>window.Pocket&&Pocket.port.ready",polling=35,timeout=45000)
    loop=story_route() if story else CLASSIC+AUDIT
    c=p.context.new_cdp_session(p)
    runs=[]
    for i in range(n):
        row=p.evaluate(loop,bool(i%2))
        c.send("HeapProfiler.collectGarbage")
        heap=c.send("Runtime.getHeapUsage")
        row["js"]=heap["usedSize"]
        row["arraybuf"]=heap.get("backingStorageSize",0)
        row["low"]=i%2
        runs.append(row)
        print(i,row["low"],row["models"],row["pages"],row["Buffer"],row["Texture"],
              *(round(row[k]/1048576,2) for k in ("buffers","images","depth","js","arraybuf")),flush=True)
        assert row["pages"]<=10 and not errors
        assert row["images"]<=(16 if row["low"] else 44)*1024**2
        # Includes the peak during a quality transition, excludes the driver's
        # framebuffer and browser overhead. This does not estimate phone RSS.
        assert row["peak"]<=64*1024**2,row["peak"]
    for first,last in zip(runs[-4:-2],runs[-2:]):
        # Repeating the same route should end with the same resources, even
        # after dropping from the higher quality tier and warming back up.
        for key in ("Program","Shader","Texture","Framebuffer","Renderbuffer","Buffer","images",
                    "depth","labels","pages","models","buffers","resident"):
            assert first[key]==last[key],(key,first[key],last[key])
        assert last["buffers"]<=18*1024**2
        assert last["js"]-first["js"]<2*1024**2
    left=p.evaluate("""()=>{
        Pocket.gfx.gl.useProgram(null);
        Pocket.gfx.dispose();
        return Object.entries(resources).filter(([k,v])=>k!=="peak"&&v!==0);
    }""")
    assert not left,left
    print("PASS no GL handles or payload after dispose")
    p.close()
    return runs


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument('directory',type=Path)
    ap.add_argument('--repetitions',type=int,default=10)
    ap.add_argument('-o',type=Path)
    ap.add_argument('--homecoming',action='store_true')
    args=ap.parse_args()
    assert args.repetitions>=6
    with browser(args.directory) as (b,url):
        print("pass low models pages buffers textures geometryMiB textureMiB depthMiB heapMiB backingMiB")
        data=exercise(b,url,args.repetitions,story=args.homecoming)
        if args.o:args.o.write_text(json.dumps(data,indent=2))
        print("PASS allocation plateau, peak GL payload",round(max(k['peak'] for k in data)/1048576,1),"MiB")
