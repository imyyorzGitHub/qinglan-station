"""Check the safe rectangle around the touch interface.

This counts layout and hit boxes in the probe build. The device insets
are deliberately synthetic. It does not estimate frame time or replace
checking an actual device. See thumbs.py for multi-touch gesture tests.
"""
import argparse
import json
from pathlib import Path

from chapter import Touch
from daypass import AUDIT
from mobile_page import browser

SIZES = [
    (320,426),(360,456),(320,480),(344,523),(353,545),(375,500),
    (393,639),(390,844),(414,896),(580,637),(834,852),(1024,751),
    (773,578),(932,430),(512,346),(487,308),(480,360),(428,295),
    (568,320),(800,345),(740,360),(822,434),(632,450),(1000,920),
    (520,471),(582,440)
]
CHECK="""(bounds) => {
    const audit=SHARED_BUTTON_CHECK;
    const safe=bounds||P.view;
    const problems=[],shorts=[],cut=[],crosses=[],counts={};
    function check(section){
        const key=P.stage.key+':'+section;
        P.renderNow(.31);
        const bad=audit(safe);
        if(bad.length)problems.push([key,...bad]);
        const seen=[];
        const compare=["button","#walk-pad",".wallet",".soda-mark",".soda-tanks",".bar-title",
            ".soda-story",".soda-name",".source-count",".trip-label",".price-line",
            ".offer-lamp",".caption",".act-data",".wood-hint",".counter-text",".booking .stock"];
        for(const e of document.getElementById('hud').querySelectorAll(compare.join(","))){
            const b=e.getBoundingClientRect();
            if(b.width<=1||!b.height||getComputedStyle(e).visibility==='hidden'||e.closest('[data-scroll]'))continue;
            const name=e.dataset.id||e.id||e.classList[0];
            if(e.tagName!=="BUTTON"&&(b.left<safe.left-1||b.top<safe.top-1||b.right>innerWidth-safe.right+1||b.bottom>innerHeight-safe.bottom+1))
                crosses.push([key,name,"bounds",Math.round(b.left),Math.round(b.top),Math.round(b.right),Math.round(b.bottom)]);
            for(const other of seen){
                if(e.contains(other[0])||other[0].contains(e))continue;
                const o=other[1];
                const dx=Math.min(b.right,o.right)-Math.max(b.left,o.left),dy=Math.min(b.bottom,o.bottom)-Math.max(b.top,o.top);
                if(dx>3&&dy>3)crosses.push([key,name,other[2],Math.round(dx),Math.round(dy)]);
            }
            seen.push([e,b,name]);
        }
        const els=document.querySelectorAll('#hud button[data-id]');
        counts[key]=els.length;
        for(const e of els){
            const box=e.getBoundingClientRect();
            if(!box.width||!box.height||getComputedStyle(e).visibility==='hidden'||e.closest('[data-scroll]'))continue;
            const name=e.dataset.id;
            if(box.width<34||box.height<34)shorts.push([key,name,Math.floor(box.width),Math.floor(box.height)]);
            if(e.scrollHeight>e.clientHeight+6||e.scrollWidth>e.clientWidth+6)cut.push([key,name,e.scrollWidth-e.clientWidth,e.scrollHeight-e.clientHeight]);
        }
    }
    function run(id){P.runAction(id);P.renderNow(.38)}
    check("new");
    run('tickets');
    for(let i=0;i<12;i++){
        run('pick-'+i);
        check(i);
        run("depart");
        check(i);
        run('tickets-back');
    }
    run('leave');
    // Wallet limits, word lengths and controls differ in the story.
    function go(k,args){P.setStage(k,args);check("day")}
    P.change(P.newDiary());
    run("begin");
    run("skip");
    check("letter");
    P.change({story:3});
    P.landHere(-.493,.713);P.toVillage(true);check("parcel");
    P.change({stickMode:2});check("always-stick");
    P.change({stickMode:1});check("tap-only");
    P.change({stickMode:0});
    for(const k of ["sluice","mill","orchard"])go(k);
    P.change({water:3,fruit:63,flour:1});
    go("dough");
    P.change({knead:1,tray:[0,0,1,1],trim:[0,1,2,3]});
    go("bench");
    run("stamp");
    check("stamp");
    for(const phase of [1,2,3]){
        P.change({phase});
        go(phase===1?"oven":"shop");
        if(phase===1){
            run("bake");
            check("fan");
        }
    }
    P.change({story:3,phase:4,sold:15,take:10,coins:10,first:[2,2,10,1],memo:[[1,2,2,10,10,1]]});
    go("smith");P.change({story:4,coins:0});
    go("chime");
    P.change({story:5,home:true,hung:true,rings:3});
    for(const k of ["supper","dining","rail","relic","breadcat","soda","stage","whaleride"]){
        if(k==="breadcat")P.book.expeditions.surprise=[1,0,1];
        go(k);
    }
    P.change(P.newDiary());P.setStage("cover");P.renderNow(.81);
    return {problems,shorts,cut,crosses,counts};
}""".replace("SHARED_BUTTON_CHECK",AUDIT)

INSETS="""async () => {
    const w=innerWidth,h=innerHeight,wide=w/h>1.13,half=!wide&&h/w<=1.7;
    P.resize();
    P.port.api.getWindowInfo=async()=>({
        safeArea:wide?{top:0,left:31,right:w-31,bottom:h-14}:{top:half?12:37,left:0,right:w,bottom:h-22},
        menuButtons:{capsule:{width:96,height:31,bottom:wide?48:half?41:85}}
    });
    await P.measurePort();
    return [P.view.top,P.view.bottom,P.view.left,P.view.right];
}"""

def layouts(directory, output=None):
    records={}
    failures=[]
    with browser(directory) as (b,url):
        guest=Touch(b,url,(390,844),True)
        p=guest.page
        for w,h in SIZES:
            p.set_viewport_size({"width":w,"height":h})
            safe=p.evaluate(INSETS)
            record=p.evaluate(CHECK)
            key=f"{w}x{h}"
            records[key]=record
            assert len(record["counts"])>=46,(key,record["counts"])
            for issue in ["problems","shorts","cut","crosses"]:
                if record[issue]:
                    failures.append((key,issue,record[issue][:5]))
            print(key,safe,len(record["counts"]),"layouts",sum(record["counts"].values()),"buttons")
        assert not guest.errors,guest.errors
    if output:
        output.write_text(json.dumps(records,separators=(",",":")))
    assert not failures,failures[:10]
    print("PASS",sum(len(r["counts"]) for r in records.values()),"layouts",
          "in",len(SIZES),"windows")


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory",type=Path)
    parser.add_argument("-o","--output",type=Path)
    args=parser.parse_args()
    layouts(args.directory,args.output)
