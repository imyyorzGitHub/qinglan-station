"""Scene census for the first volume. This measures submissions and
triangles, including shadows, not speed on a physical phone. As in
draw_budget.py the driver calls are stubbed but visibility, batching and
skinning are active, covering both a cold view and a subsequent frame.
"""
import argparse
import json
from pathlib import Path

from draw_budget import CENSUS_HEAD
from mobile_page import browser, mobile


SCENES="""
    sample("cover",()=>{});
    const birth=P.dayDiary();birth.story=3;P.editCopy(birth);
    for(const [name,x,z,turn] of [["bakery",-4.71,1.82,.003],["ocean",2.61,5.73,3.10],["pier",3.11,17.788,2.94]]){
        sample(name,()=>{
            P.landHere(x,z);P.toVillage(true);
            Object.assign(P.village,{turn,focusY:P.village.y,pitch:.391});
        });
    }
    sample("tray",()=>P.openBoard());
    const a=P.journeyCopy(2),v=a.voyage;
    P.editCopy(a);sample("boat",()=>P.setStage("paperboat"));
    P.renderNow(5.02);P.runAction("turn");P.renderNow(5.08);
    sample("card",()=>{});P.renderNow(5.09);
    sample("rival",()=>{});P.renderNow(4.06);
    sample("offer",()=>{});
    v.page="cargo";P.editCopy(a);
    sample("crane",()=>P.setStage("cargo"));
    sample("quote",()=>P.setStage("glass",{target:1}));
    v.previous=[2,2,0];v.page="lostbid";P.editCopy(a);sample("theatre",()=>P.setStage("lostbid"));
    const b=P.journeyCopy(3),w=b.voyage;
    Object.assign(w,{page:"farewell",terms:[1,2,1,1],stamp:4,comparisons:[[3,0,1],[2,2,1]]});
    P.editCopy(b);
    sample("ferry",()=>P.setStage("farewell"));P.renderNow(6.12);
    sample("mother",()=>{});P.renderNow(5.44);sample("wave",()=>{});
    P.renderNow(2.88);sample("wake",()=>{});
    w.page="moonrise";P.editCopy(b);
    sample("lantern",()=>P.setStage("moonrise"));P.renderNow(5.123);
    sample("rider",()=>{});P.renderNow(6.07);sample("deal",()=>{});
    Object.assign(w,{page:"ribbons",wishes:3,promise:1,brass:[2,4,1,2],seal:2,oilTag:2,
        thread:[60,60],routes:[[60,60],[90,0]]});
    P.editCopy(b);
    sample("reels",()=>P.setStage("ribbons"));
    for(const which of [0,1])sample("wish"+which,()=>P.setStage("request",{which,back:"ribbons"}));
    w.page="nightpost";P.editCopy(b);
    sample("launch",()=>P.setStage("nightpost"));
    P.runAction("pilot");P.renderNow(3.9);sample("flying",()=>{});
    P.renderNow(7.017);P.runAction("pilot");P.renderNow(2.1);sample("hills",()=>{});
    P.renderNow(7.1);P.renderNow(2.5);sample("flower",()=>{});
    w.thread=[90,0];P.editCopy(b);P.setStage("nightpost");
    P.runAction("pilot");P.renderNow(12.2);P.renderNow(1.41);sample("breach",()=>{});
    w.page="longtable";w.guest=1;P.editCopy(b);
    sample("wide",()=>{P.setStage("longtable",{unfold:true});P.renderNow(2.127)});
    P.renderNow(6.47);sample("breakfast",()=>{});
    w.last=[60,60,2];P.editCopy(b);
    sample("album",()=>P.setStage("longtable",{photo:1}));
    sample("old car",()=>P.setStage("oldcart"));
"""
TABLE=CENSUS_HEAD+SCENES+"    return log;\n}"


def run(src,dest):
    output={}
    with browser(src) as (b,url):
        for size in [(390,844),(844,390)]:
            for low in (False,True):
                errors=[]
                p=mobile(b,size,1,errors)
                p.add_init_script("window.requestAnimationFrame=()=>1")
                p.goto(url)
                p.wait_for_function("()=>window.Pocket&&Pocket.port.ready",polling=35,timeout=40000)
                rows=p.evaluate(TABLE,low)
                name=("low" if low else "mid")+"-"+str(size[0])
                output[name]=rows
                assert len(rows)==62 and sum(r["cold"] for r in rows)==31, name
                print(name,len(rows),flush=True)
                for row in rows:
                    if not row["cold"]:
                        print("%10s %4d %7d  %d passes" % (row["name"],row["draws"],row["tri"],row["passes"]))
                    base=row["name"] in ("cover","bakery","ocean","pier","tray")
                    assert 0 < row["draws"] <= (65 if base else 48), (name,row)
                    assert 0 < row["tri"] <= 110000, (name,row)
                assert not errors, errors
                p.close()
    if dest:dest.write_text(json.dumps(output,ensure_ascii=False))


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("directory",type=Path)
    ap.add_argument("--out",type=Path)
    opt=ap.parse_args()
    run(opt.directory,opt.out)
