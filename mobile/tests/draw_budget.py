"""Count actual renderer submissions. These are NOT phone frame times.

Use a local --probe build. We skip only the two GL draw calls when counting
the workload and time no frames. Shadows are shown separately from the
second frame at the same location.
"""
import argparse
import json
from pathlib import Path

from mobile_page import browser, mobile

CENSUS = """(low)=>{
    const P=window.Pocket,r=P.gfx, gl=r.gl;
    const log=[],calls={},stack=[],shadow={};
    gl.drawElements=()=>{};gl.drawArrays=()=>{};
    r.low=!!low;
    function wrap(method, label){
        const raw=r[method];
        r[method]=function(...a){
            stack.push(label(...a));
            const res=raw.apply(r,a);
            stack.pop();
            return res;
        };
    }
    wrap("actor",actor=>actor.name);
    wrap("disc",()=>"contact");
    wrap("prop",name=>name);
    wrap("cast",name=>name);
    for(const method of ["draw","screen"]){
        const raw=r[method];
        r[method]=function(...a){
            const name=stack[stack.length-1]||r.active.key;
            const tally=r.casting?shadow:calls;
            const item=tally[name]||(tally[name]=[0,0]);
            item[0]++;item[1]+=method==="screen"?2:a[0]/3;
            return raw.apply(r,a);
        };
    }
    function sample(name,setup){
        setup();
        r.atlas.x=Infinity;
        for(const cold of [true,false]){
            for(const table of [calls,shadow])for(const key of Object.keys(table))delete table[key];
            const info=P.renderNow(.033);
            if(info.gl)throw Error(name+": GL "+info.gl);
            log.push({name,cold,low,draws:info.draws,tri:info.faces,calls:{...calls},shadow:{...shadow},passes:r.passes});
        }
    }
    sample("bell",()=>{});
    P.change({story:3});
    const walks=[
        ["oven",-4.71,1.82,.003],["eaves",.733,-.21,.63],["ocean",2.61,5.73,3.10],
        ["pier",3.11,17.788,2.94],["pier_town",3.511,16.612,-.064],
        ["orchard",10.23,.6,-2.62],["water",-11.404,-2.156,-.525],
        ["mill",-13.88,-5.471,.597],["station",6.217,-8.525,.36],
        ["square",6.71,2.602,1.273],["grove",8.41,4.618,-1.744]
    ];
    for(const [name,x,z,turn] of walks)sample(name,()=>{
        P.landHere(x,z);P.toVillage(true);
        Object.assign(P.village,{turn,focusY:P.village.y,pitch:.391});
    });
    P.change({story:5,home:true,hung:true,rings:3,phase:4,flour:1,water:3,knead:1,fruit:63,
       tray:[0,0,1,1],trim:[0,0,0,0],sold:15,take:10,first:[2,2,10,1],memo:[[1,2,2,10,10,1]]});
    sample("bike",()=>{P.landHere(-2.975,2.534);P.toVillage(true);P.mountWheel()});
    for(const key of ["stage","whaleride","lamplight","relic","dining","soda"])
        sample(key,()=>P.setStage(key));
    return log;
}"""


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bundle",type=Path)
    parser.add_argument("-o","--output",type=Path)
    args=parser.parse_args()
    output={}
    with browser(args.bundle) as (b,url):
        for size in [(390,844),(844,390)]:
            for low in (False, True):
                errors=[]
                p=mobile(b,size,1,errors)
                p.add_init_script("window.requestAnimationFrame=()=>1")
                p.goto(url)
                rows=p.evaluate(CENSUS,low)
                name=("low" if low else "mid")+"-"+str(size[0])
                output[name]=rows
                print(name)
                for row in rows:
                    if not row["cold"]:
                        print("%10s %4d %7d  %d passes" % (row["name"],row["draws"],row["tri"],row["passes"]))
                assert not errors, errors
                p.close()
    if args.output:
        args.output.write_text(json.dumps(output,ensure_ascii=False))


if __name__=="__main__":
    main()
