"""Check every shopkeeper leaf with real phone insets and forced rotation."""
import argparse
import json
from pathlib import Path
from chapter import Touch
from layout import INSETS, SIZES
from mobile_page import browser

PHONES=[(390,844),(375,667),(360,780),(320,568),(393,852),(430,932),(844,390),(740,360),(640,320),(568,320),(1024,768),(1280,720)]
CHECK="""()=>{
    const problems=[],scroll=[],leaves=[];
    const view=P.view;
    const audit=label=>{
        P.renderNow(.23);
        const main=document.querySelector('.lf-inside');
        const allowed=main.scrollHeight>main.clientHeight+2;
        if(allowed)scroll.push([label,main.scrollHeight-main.clientHeight]);
        const safeWidth=view.w-view.left-view.right;
        const safeHeight=view.h-view.top-view.bottom;
        const buttons=[...document.querySelectorAll('#hud button')];
        leaves.push([label,buttons.length]);
        const nodes=[...buttons,...document.querySelectorAll('.lf-page h2, .lf-day-note, .lf-stock, .lf-formula, .loaf-bar>div, .lf-unit')];
        if(label==="counted"){
            const chips=Array.from(document.querySelectorAll(".lf-credit"));
            if(chips.length!==4)problems.push([label,"missing-credits"]);
            nodes.push(...chips);
        }
        const used=[];
        for(const el of nodes){
            const id=el.dataset.id||el.className||el.tagName;
            const box=P.fieldBox(el);
            const tiny=el.closest('.lf-inside')&&allowed;
            if(el.scrollWidth>el.clientWidth+3 || el.scrollHeight>el.clientHeight+6)
                problems.push([label,id,"crop",el.scrollWidth-el.clientWidth,el.scrollHeight-el.clientHeight]);
            if(tiny)continue;
            if(box.left<view.left-1||box.right>view.w-view.right+1||box.top<view.top-1||box.bottom>view.h-view.bottom+1)
                problems.push([label,id,"edge",Math.round(box.left-view.left),Math.round(box.top-view.top),Math.round(box.right-view.left-safeWidth),Math.round(box.bottom-view.top-safeHeight)]);
            for(const [other,prior,title] of used){
                if(other.contains(el)||el.contains(other))continue;
                const dx=Math.min(prior.right,box.right)-Math.max(prior.left,box.left);
                const dy=Math.min(prior.bottom,box.bottom)-Math.max(prior.top,box.top);
                if(dx>2.1&&dy>2.1)problems.push([label,id,"overlap",title,Math.round(dx),Math.round(dy)]);
            }
            used.push([el,box,id]);
            if(el.tagName==="BUTTON"){
                const r=el.getBoundingClientRect();
                const hit=document.elementFromPoint(r.x+r.width/2,r.y+r.height/2);
                if(!hit||hit.closest("button")!==el)problems.push([label,id,"miss"]);
            }
        }
    };
    const d=P.newDiary();
    const z=d.plan=P.blankPlan();
    Object.assign(d,{story:3,fruit:63,flour:1,knead:1,water:3,turns:[0,2,0]});
    P.change(d);
    const a=P.book;
    P.openLoaf("tray");audit("empty");
    a.tray=[0,0,0];a.trim=[0,0,0];
    const leaf=(id,tag=id)=>{P.openLoaf(id);audit(tag)};
    leaf("tray","pies");
    P.stage.focus=1;P.refreshLoaf();audit("split");
    leaf("sign");
    leaf("pieces");
    Object.assign(z,{vars:3,aim:1});
    leaf("model");
    Object.assign(z,{maps:[1,0,2],ops:[2,2]});
    leaf("cases");
    Object.assign(z,{rows:[4,3,2,0],chosen:2,weights:[1,1]});
    leaf("cases","picked");
    leaf("scales");
    z.seal=true;leaf("stamp")
    P.renderNow(4.51);audit("counted");
    Object.assign(a,{phase:4,first:[3,0,9,2],take:9,sold:7,coins:9,heat:2,memo:[[1,3,0,9,10,2]]});
    leaf("bill","cash1")
    z.seal=false;leaf("bill","first-invitation");z.seal=true;
    Object.assign(a,{day:2,home:true,story:5,hung:true,rings:3,phase:0,take:0,sold:0,tray:[],trim:[],heat:0,coins:0});
    Object.assign(z,{settled:1,reserve:1,guess:14});
    leaf("offer","morning2");
    Object.assign(a,{tray:[0,0,1],trim:[0,0,0]});
    leaf("tray","tray2");
    leaf("plot");
    leaf("sign","order2");
    Object.assign(a,{phase:4,take:12,sold:7,coins:12,heat:2});
    a.memo.unshift([2,2,1,12,12,2]);
    leaf("bill","cash2");
    Object.assign(a,{day:3,phase:0,take:0,sold:0,tray:[],trim:[],heat:0});
    z.settled=2;leaf("offer","morning3");z.pledge=1;
    Object.assign(a,{phase:4,take:8,sold:15,coins:20,heat:2,tray:[1,1,1,1],trim:[0,0,0,0]});
    a.memo.unshift([3,0,4,8,12,2]);
    leaf("bill","cash3");
    leaf("twins");
    z.settled=3;P.setStage("supper");
    P.readThreeDays();audit("report");
    z.seal=false;P.chooseReceipt(0);audit("after-dinner");z.seal=true;
    P.chooseReceipt(1);audit("report2");
    P.setStage("cover");P.renderNow(.23);
    return {leaves,problems,scroll};
}"""


def run(args):
    records={}
    with browser(args.directory) as (b,url):
        g=Touch(b,url,(390,844),True)
        p=g.page
        p.evaluate("P.port.store=false")
        sizes=list(PHONES)
        if not args.quick:sizes.extend(s for s in SIZES if s not in PHONES)
        for w,h in sizes:
            p.set_viewport_size({"width":w,"height":h})
            p.evaluate(INSETS)
            for mode in (["portrait","landscape"] if w<h and (w,h) in PHONES else ["auto"]):
                p.evaluate("s=>{P.runAction('screen-'+s);P.renderNow(.12)}",mode)
                key=f"{w}x{h}-{mode}"
                data=records[key]=p.evaluate(CHECK)
                assert len(data["leaves"])>=18
                print(key,len(data["problems"]),"errors",len(data["scroll"]),"scroll",data["problems"][:2])
        assert not g.errors,g.errors
    if args.output:args.output.write_text(json.dumps(records,ensure_ascii=False,separators=(",",":")))
    bad={key:v["problems"][:4] for key,v in records.items() if v["problems"]}
    assert not bad,bad
    print("PASS",sum(len(v["leaves"]) for v in records.values()),"shopkeeper layouts in",len(records),"window arrangements")


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("directory")
    ap.add_argument("-o","--output",type=Path)
    ap.add_argument("--quick",action="store_true")
    run(ap.parse_args())
