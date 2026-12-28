"""Census of street geometry as a player pans and pinches.

By default keep GL state, geometry, visibility, batching and draw counters,
replacing the two raster calls only. Use --extra 74 for a wider sweep.
With --mask, rasterise the village and compare her projected silhouette
with and without intervening scenery. Neither test measures frame time.
"""
import argparse
import json
from pathlib import Path

from mobile_page import browser, mobile

ORBIT = """({tier,grid,mode})=>{
    const P=Pocket,r=P.gfx;
    let seed=15301;
    const rand=()=>{seed=(seed*1664525+1013904223)>>>0;return seed/4294967296};
    P.quality=tier;
    P.change(P.newDiary());
    P.change({story:5,home:true,hung:true,rings:3,phase:4,flour:1,water:3,knead:1,fruit:63,
        tray:[0,0,1,1],trim:[0,0,0,0],sold:15,take:10,first:[2,2,10,1],memo:[[1,2,2,10,10,1]]});
    if(mode==="bicycle"){
        // Force all the props to be present simultaneously even if a
        // regular itinerary only includes some of these stops.
        Object.assign(P.book,{flags:["nighttrip"],garden:[
            [7,-11.5,7.1,0],[1,-11.6,8.3,0],[2,-10.8,8.3,0],[3,-10.1,8.3,0],
            [0,-9.333,6.45,0],[4,-12.31,6.35,0],[5,-12.49,8.697,0],[6,-9.51,9.04,0]
        ]});
        P.mountWheel();
        P.book.expeditions.leaves=63;
        P.book.expeditions.batch=[4,[1,1,2,2,1,2],0,0,0];
    }else if(mode==="tray"){
        Object.assign(P.book,{story:3,phase:1,sold:0,home:false});
    }
    if(P.onWheels()!==(mode==="bicycle"))throw Error("unexpected travel mode");
    P.NAV.ok=null;
    let samples=null;
    if(mode==="mask"){
        const gl=r.gl,w=208,h=Math.round(w*gl.drawingBufferHeight/gl.drawingBufferWidth);
        const raw=r.actor,viewport=gl.viewport.bind(gl);
        gl.viewport=()=>viewport(0,0,w,h);
        const pixels=new Uint8Array(w*h*4);
        const count=()=>{
            gl.readPixels(0,0,w,h,gl.RGBA,gl.UNSIGNED_BYTE,pixels);
            let n=0;
            for(let i=0;i<pixels.length;i+=4)if(pixels[i]+pixels[i+1]+pixels[i+2]>0)n++;
            return n;
        };
        r.actor=function(a,m,d){
            if(a.name!=="man")return raw.call(r,a,m,d);
            const faces=r.tris,calls=r.draws;
            gl.clearColor(0,0,0,1);
            // Keep the town depth buffer and count only her visible fragments.
            gl.clear(gl.COLOR_BUFFER_BIT);
            raw.call(r,a,m,d);
            const partial=count();
            r.tris=faces;r.draws=calls;
            // Render the same pose again, without the occluders.
            gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
            raw.call(r,a,m,d);
            const full=count();
            samples=[+(partial/full).toFixed(4),partial,full];
            if(!full||partial>full)throw Error("invalid "+samples);
        };
    }else{
        r.gl.drawElements=r.gl.drawArrays=()=>{};
    }
    const rows=[],sites=[
        [-4.71,1.82],[-.493,.713],[.733,-.21],[2.61,5.73],[3,17.78],[2.1,10.2],
        [10.23,.6],[-11.41,-2.16],[-13.88,-5.47],[6.217,-8.54],[6.71,2.602],[8.41,4.62],
        [-8.2,3.5],[-2.5,6.83],[-.05,5.04],[-6.04,7.29],[0,-11],[6.75,-3]
    ];
    if(mode==="mask")sites.push(
        [-7.47,-9.13],[3,12.7],[3.31,9.19],[-3,1.59],[-9.65,-4.9],[-5.7,1.791],
        [-11.49,-8.813],[11.3,3.9],[-4.7,1.82],[-4.2,-10.4],[.79,-1.16],[2.32,10.65],
        [9.16,-8.36],[4.12,13.372],[-5.72,4.76],[3.41,-7.612],[7.86,-1.73],[-12.31,-2.3]
    );
    for(let i=0;i<grid;i++)sites.push([rand()*31-15.5,rand()*25-10]);
    for(const [x,z] of sites){
        P.landHere(x,z);P.toVillage(true);
        const a=P.village,t=-.06+rand()*.12;
        for(let j=0;j<12;j++){
            const turn=t+Math.PI*j/6;
            const pitch=j%3===0?.212:rand()*.57+.207;
            const zoom=[.768,.87,1.002,1.267][j%4];
            Object.assign(a,{turn,pitch,zoom,focusY:a.y});
            if(mode==="glide")Object.assign(a,{y:6.6,air:.187,fly:true,focusY:6.6});
            samples=null;
            const info=P.renderNow(.03);
            if(info.gl||info.key!=="town"||r.low!==!tier)
                throw Error(JSON.stringify(info));
            const place=[a.x,a.z,turn,pitch,zoom].map(x=>+x.toFixed(4));
            rows.push(mode==="mask"?[...samples,...place]:[info.faces,info.draws,...place]);
        }
    }
    return rows;
}"""


def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument("bundle",type=Path)
    cli.add_argument("--mask",action="store_true")
    cli.add_argument("--extra",type=int,default=7)
    cli.add_argument("-o","--output",type=Path)
    args=cli.parse_args()
    examples,failures={},[]
    sizes=[(844,390)] if args.mask else [(390,844),(844,390),(1136,530)]
    modes=("mask",) if args.mask else ("walk","tray","bicycle","glide")
    tiers=(0,) if args.mask else (0,1)
    with browser(args.bundle) as (b,url):
        for size in sizes:
            errors=[]
            p=mobile(b,size,1,errors)
            p.add_init_script("window.requestAnimationFrame=()=>1")
            p.goto(url)
            p.evaluate("Pocket.renderNow()")
            for mode in modes:
                for tier in tiers:
                    name=f"{size[0]}-{mode}-{tier}"
                    rows=p.evaluate(ORBIT,dict(tier=tier,mode=mode,grid=args.extra))
                    assert not errors,errors
                    count=36 if args.mask else 18
                    assert len(rows)==12*(count+args.extra),name
                    examples[name]=rows
                    if args.mask:
                        bad=[r for r in rows if r[0]<.70]
                        if bad:
                            failures.append((name,len(bad),min(bad)))
                        print(name,len(rows),"min visible",min(rows),"below 70%",len(bad))
                        continue
                    limit=100 if tier else 50
                    fails=[r for r in rows if not (0<r[1]<=limit and 0<r[0]<=limit*1000)]
                    if fails:
                        failures.append((name,len(fails),max(fails),max(fails,key=lambda r:r[1])))
                    faces=sorted(r[0] for r in rows)
                    print(name,len(rows),"tri p95, max",faces[int(.95*len(rows))],faces[-1],
                          "max draws",max(r[1] for r in rows),"outside",len(fails))
            p.context.close()
    if args.output:
        args.output.write_text(json.dumps(examples,separators=(",",":")))
    assert not failures,failures
    print("PASS",sum(map(len,examples.values())),"street views")


if __name__=="__main__":
    main()
