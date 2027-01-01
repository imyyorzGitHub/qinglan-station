"""Check safe rectangles, rotated hit targets and finger scrolling.

Only uses the probe build. The playthroughs in homecoming.py and
homecoming_release.py check progression without jumping to late scenes.
"""
import argparse
import json
from pathlib import Path

from homecoming import Player
from layout import INSETS, SIZES
from mobile_page import browser

PHONES = [(320,568),(568,320),(390,844),(844,390),(360,640),(375,667),
          (430,932),(640,360),(667,375),(768,1024),(1024,768),(1366,768)]
RIG = r"""()=>{
    const problems=[], sheets=[],scroll=[],a=P.view;
    const main=document.getElementById('hud');
    function check(label){
        const frame=P.renderNow(.044);
        if(!Array.from(frame.view).every(Number.isFinite))throw Error("invalid camera "+label);
        if(frame.gl)throw Error('WebGL error '+frame.gl);
        const page=main.querySelector('.writing-case')||main;
        const unique=[...page.querySelectorAll("button[data-id]")];
        const area=el=>[el.clientWidth,el.clientHeight,el.scrollWidth,el.scrollHeight];
        const targets=[];
        sheets.push([label,unique.length]);
        const edges=[a.left,a.top,a.w-a.right,a.h-a.bottom];
        const error=(item,code,...rest)=>problems.push([label,item,code,...rest]);
        for(const el of page.querySelectorAll("[data-scroll],.smith-sheet,.day-card,.book-tabs,.bench-tools,.recipe-pair,.pilot-lower,.bay-gap,.bay-letter,.keeper-imprint,.lamp-deal,.port-console,.post-replies,.number-letter,.after-bid>div,.flying-keys,.log-modes")){
            if(el.scrollWidth-el.clientWidth>3)error(el.className,'wide',...area(el));
            if(el.hasAttribute("data-scroll")){
                if(el.scrollHeight-el.clientHeight>1)scroll.push([label,el.scrollHeight-el.clientHeight]);
            }else if(el.scrollHeight-el.clientHeight>4)error(el.className,'tall',...area(el));
        }
        // A centred label may fit in its own box while a floating rotate
        // control covers the actual last glyph, including on a turned host.
        for(const labelNode of page.querySelectorAll(".bay-title small,.bay-title b,.map-heading b,.family-title small,.family-title h2,.route-title,.chapter-top b,.cart-call b,.letter-flag span,.post-replies p,.small-print,.post-replies header b")){
            if(!labelNode.offsetHeight)continue;
            const content=document.createRange();
            content.selectNodeContents(labelNode);
            for(const el of unique){
                const button=el.getBoundingClientRect();
                for(const ink of content.getClientRects()){
                    const w=Math.min(ink.right,button.right)-Math.max(ink.left,button.left);
                    const h=Math.min(ink.bottom,button.bottom)-Math.max(ink.top,button.top);
                    if(w>1&&h>1)error(el.dataset.id,"over text",labelNode.innerText,Math.ceil(w),Math.ceil(h));
                }
            }
        }
        for(const el of unique){
            const id=el.dataset.id,body=el.closest("[data-scroll]");
            const space=el.classList.contains("fixed-point");
            if(el.disabled)continue;
            if(getComputedStyle(el).visibility==='hidden'||!el.offsetHeight){
                error(id,'hidden');continue;
            }
            if(body){
                const parent=P.fieldBox(body),e=P.fieldBox(el);
                if(id.startsWith("chapter-")){
                    if(e.top<parent.top-1||e.top+e.height>parent.top+parent.height+1)
                        error(id,"chapter initially obscured");
                }else body.scrollTop+=e.top-parent.top-(parent.height-e.height)/2;
            }
            const b=P.fieldBox(el),rect=el.getBoundingClientRect();
            const x=rect.left+rect.width*.5,y=rect.top+rect.height*.5;
            const hit=document.elementFromPoint(x,y);
            if(!hit||hit.closest("button")!==el)error(id,'miss',hit&&hit.closest("button")?.dataset.id);
            const border=[b.left-edges[0],b.top-edges[1],edges[2]-b.right,edges[3]-b.bottom];
            if(Math.min(...border)<(space?-7:-1.4))error(id,'edge',border.map(Math.round));
            if(!space && el.scrollWidth-el.clientWidth>4)error(id,'crop',...area(el));
            if(!body){
                for(const [j,t] of targets){
                    const w=Math.min(b.right,t.right)-Math.max(b.left,t.left);
                    const h=Math.min(b.bottom,t.bottom)-Math.max(b.top,t.top);
                    if(w>3&&h>3)error(id,'overlap',j,Math.round(w),Math.round(h));
                }
                targets.push([id,b]);
            }
        }
    }
    function draw(key,props={},label=key){P.setStage(key,props);check(label)}
"""

CHECK=RIG+r"""
    const d=P.dayDiary();
    P.editCopy(d);draw("cover");
    d.story=3;
    const z=d.dawn;
    Object.assign(z,{heard:2,order:true});
    P.editCopy(d);
    P.landHere(-3.01,2.75,-2.41);
    P.toVillage(true);check("street");
    draw("birdview");
    for(const leaf of ['settings','slip','grandma','letter','slate'])draw("doorstep",{leaf},leaf);
    draw("lookout",{place:"chair"});
    draw("lookout",{place:"tower"},"black-bulb");
    P.runAction("coast-view");check("daytime-sea");
    P.openBoard();check("empty");
    for(const action of ["tips","post","offer"]){
        P.runAction(action);check(action);P.runAction("leave");P.renderNow(.01);
    }
    Object.assign(z,{board:[1,2,1,1],prints:[[1,3,1],[0,1,0],[2,0,0],[2,2,0]],last:[2,2,0,10]});
    P.editCopy(d);P.openBoard();check("filled");
    P.runAction("press-tool");check("stamped");
    P.runAction("fire");check("fire");
    const book=(page,opts={})=>draw("notebook",Object.assign({page,origin:"workbench",selected:0},opts),page);
    book("prints");P.runAction("cuts");check("order-cuts");
    P.runAction("tab-prints");P.renderNow(.01);P.runAction("pick-3");P.renderNow(.01);
    P.runAction("cuts");check("street-cuts");
    P.runAction("cut-0");P.renderNow(.01);P.runAction("cuts-why");check("cut-explanation");
    book("model",{recipe:true});P.runAction("write-0");check("pen");
    Object.assign(z,{knobs:[1,3],matrix:[1,2,3,1,1,2],tested:true,compare:true,paperBag:true});
    P.editCopy(d);
    book("model",{algebra:true});book("proof",{why:true});
    Object.assign(d,{phase:4,tray:[1,1,1,0],sold:15,coins:11,take:11,heat:2});
    P.editCopy(d);draw("smith");P.runAction("pay-10");check("spend");
    d.story=4;d.coins=1;z.spend=10;
    P.editCopy(d);draw("pilot");
    P.runAction("pilot-help");check("help-pilot");P.runAction("leave");
    for(const pair of [[-5,5],[5,-5],[2,-2],[4,-4]]){
        z.marks=pair;P.editCopy(d);draw("pilot",{},"lights-"+pair.join());
    }
    z.marks=[2,-2];z.sent=true;P.editCopy(d);draw("pilot",{},"boat");
    d.story=5;z.departed=true;d.home=true;
    P.editCopy(d);draw("candles");z.wishes=31;
    P.editCopy(d);draw("homeward");P.runAction("replay");check("time");
    book("bill");
    Object.assign(d,{story:3,coins:10,take:10,hung:false,home:false,rings:0,tray:[0,0,1,1]});
    Object.assign(z,{board:[2,2,1,1],order:false,departed:false,wishes:0,sent:false,marks:[0,0],paperBag:false,spend:-1});
    P.editCopy(d);draw("smith",{},"ask-for-proof");
    P.runAction("argue");check("pact");
    P.runAction("seal-proof");check("too-low");
    P.runAction("fruit-value+");P.runAction("dough-value+");P.runAction("seal-proof");check("pact-covered");
    P.runAction("leave");check("pact-stamp");
    Object.assign(d,{story:4,coins:9,take:9,sold:7,tray:[0,0,0]});
    Object.assign(z,{board:[2,2,2,-1],spend:0});
    z.prints.unshift([3,0,0]);
    P.editCopy(d);draw("anchorage",{revisit:true});
    P.runAction("receipt");check("ending-bill");
    P.setStage("cover");P.renderNow(.01);
    return {problems,sheets,scroll};
}"""


def run(args):
    records={}
    script=RIG+(Path(__file__).with_name("voyage_layout.js")).read_text() if args.voyage else CHECK
    with browser(args.directory) as (b,url):
        g=Player(b,url,(390,844),True)
        p=g.page
        p.evaluate("P.port.store=false;P.port.haptic=false")
        sizes=list(PHONES)
        if not args.quick:
            sizes.extend(s for s in SIZES if s not in sizes)
        for w,h in sizes:
            p.set_viewport_size({"width":w,"height":h})
            p.evaluate(INSETS)
            modes=["auto"]
            if w<h and (w,h) in PHONES:
                modes.extend(["left","right"])
            for mode in modes:
                p.evaluate("s=>{P.runAction('screen-'+s);P.renderNow(.02)}",mode)
                key=f"{w}x{h}-{mode}"
                data=records[key]=p.evaluate(script)
                assert len(data["sheets"])>=20
                issues=data["problems"]
                print(key,len(issues),"issues",len(data["scroll"]),"scroll",issues[:2],flush=True)
        assert not g.errors,g.errors
    if args.output:args.output.write_text(json.dumps(records,ensure_ascii=False,indent=1))
    bad=[key for key,v in records.items() if v["problems"]]
    assert not bad,bad
    print("PASS",sum(len(v["sheets"]) for v in records.values()),"day layouts in",len(records),"window arrangements")


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("directory",nargs="?",type=Path,default=Path('.private/homecoming/test'))
    ap.add_argument("-o","--output",type=Path)
    ap.add_argument("--quick",action="store_true")
    ap.add_argument("--voyage",action="store_true")
    run(ap.parse_args())
