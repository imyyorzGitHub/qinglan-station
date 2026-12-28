"""Exercise the package's own SDK adapter in isolated WebViews.

No server-side writes. Responses are synthetic, not XHS device receipts.
"""
import argparse
import json
from pathlib import Path
import time

from mobile_page import browser, mobile

FAKE = """
(()=>{
    const o=OPTS;
    window.requestAnimationFrame=()=>1;
    const w=window.checks={calls:[],data:o.initial,acked:[],jobs:[],spy:[]};
    for(const key of ["localStorage","sessionStorage","indexedDB"]){
        Object.defineProperty(window,key,{get(){w.spy.push(key);throw Error("browser storage")}});
    }
    if(o.inject)document.addEventListener("DOMContentLoaded",()=>{
       for(const k of Object.keys(o.inject))document.documentElement.style.setProperty('--safe-area-inset-'+k,o.inject[k]);
    });
    if(!o.sdk)return;
    const launch={miniToolEnv:{buildVersion:o.sdk}};
    const api={
        async getLaunchOptions(){w.calls.push("version");return launch},
        async getWindowInfo(){
            w.calls.push("viewport");
            const cap=o.cap;
            return {windowWidth:innerWidth,windowHeight:innerHeight,
              statusBarHeight:41,
              gestureArea:{left:0,right:cap?0:22},
              safeArea:{left:0,top:41,bottom:innerHeight-26,right:innerWidth-4},
              menuButtons:o.noMenu?{}:cap?{capsule:{bottom:88,width:91,height:38}}:
                  {back:{bottom:69,width:39,height:39},share:{bottom:73,width:37,height:40}}};
        },
        async getStorage({key}){
            if(key!=="windbell.harbour.v1")throw Error("wrong key");
            w.calls.push("get");
            if(o.throwRead)throw Error("denied");
            if(o.badCounter)return {data:w.data,errMsg:"getStorage:fail"};
            return {data:w.data};
        },
        async setStorage({key,data}){
            if(key!=="windbell.harbour.v1")throw Error("unexpected key");
            const d=JSON.parse(data);
            Pocket.loadDiary(d);
            w.calls.push("set");
            if(!o.fast&&!(await new Promise(resolve=>w.jobs.push(resolve))))return {errMsg:"setStorage:fail"};
            w.data=data;w.acked.push(d.coins);
            return {errMsg:"setStorage:ok"};
        },
        async vibrateShort(input){w.calls.push("buzz-"+input.type)}
    };
    if(o.onlyRead)delete api.setStorage;
    window.xhs={miniTool:api,launchOptions:o.asyncLaunch?null:launch};
})();
"""


def wait(page,condition,timeout=6):
    end=time.monotonic()+timeout
    while time.monotonic()<end:
        if page.evaluate(condition):
            return
        page.wait_for_timeout(35)
    raise AssertionError("Timed out: "+condition)


def verify(b,url,label,options,version,*,store=False,protected=False,race=False):
    errors=[]
    p=mobile(b,(375,812),2,errors)
    p.add_init_script(FAKE.replace("OPTS",json.dumps(options)))
    p.goto(url)
    p.evaluate("window.P=Pocket;true")
    wait(p,'P.port.ready')
    p.evaluate("P.hud();P.haptic('medium')")
    start=p.evaluate("[P.port.version,P.port.store,!!P.port.error,P.book.story]")
    assert start[:3]==[version,store,protected],(label,start)
    hasHost=bool(options.get("sdk"))
    marks=p.evaluate("[P.view.top,P.view.left,P.view.bottom,P.view.right]")
    edges=([88,0,26,4] if options.get("cap") else [73,22,26,4]) if version>=9490 else [56 if hasHost else 0,0,0,0]
    if options.get("noMenu"):edges[0]=56
    if options.get("expected"):edges=options['expected']
    assert marks==edges,(label,marks,edges)
    before=p.evaluate("checks.data")
    if race:
        assert start[3]==3
        p.evaluate("""()=>{for(const coins of [5,6,7,8]){P.book.coins=coins;P.checkpoint()}}""")
        assert p.evaluate("checks.jobs.length===1&&P.port.writing")
        p.evaluate("checks.jobs.shift()(true)")
        wait(p,"checks.jobs.length===1")
        assert p.evaluate("checks.acked.join()")== "5"
        p.evaluate("checks.jobs.shift()(false)")
        wait(p,"!P.port.writing")
        assert p.evaluate("!!P.port.warning&&!!P.port.next")
        p.evaluate("P.checkpoint();checks.jobs.shift()(true)")
        wait(p,"P.port.revision===2")
        assert p.evaluate("!P.port.warning&&P.port.next===null&&checks.acked.join()==='5,8'")
        p.evaluate("""()=>{
            for(const coins of [9,10,9]){P.book.coins=coins;P.checkpoint()}
            checks.jobs.shift()(true);
        }""")
        wait(p,"!P.port.writing")
        assert p.evaluate("checks.acked.join()")== "5,8,9"
        assert p.evaluate("JSON.parse(checks.data).coins===9")
    else:
        p.evaluate("P.book.coins=1;P.checkpoint()")
        if store:
            wait(p,"P.port.revision===1")
            assert p.evaluate("JSON.parse(checks.data).coins===1")
        else:
            assert p.evaluate("checks.data") == before
    calls=p.evaluate("checks.calls")
    assert ("get" in calls)==(version>=9460 and not options.get("onlyRead",False)),calls
    assert ("set" in calls)==store,calls
    assert ("buzz-medium" in calls)==(version>=9500),calls
    assert ("viewport" in calls)==(version>=9490),calls
    assert not p.evaluate("checks.spy"),label
    assert not errors,errors
    p.close()
    print("PASS", label, version, marks, calls)


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("bundle",type=Path)
    args=ap.parse_args()
    with browser(args.bundle) as (b,url):
        def check(label,version,save=False,protect=False,*,race=False,**kwargs):
            verify(b,url,label,dict(fast=not race,**kwargs),version,store=save,protected=protect,race=race)
        check("outside",0)
        css={"top":"48px","left":"8px","right":"17.5px","bottom":"37px"}
        check("CSS only",0,inject=css,expected=[48,8,37,18])
        check("CSS + capsule",9550,True,sdk=9550000,cap=True,initial=None,
              inject=css,expected=[88,8,37,18])
        check("no buttons",9490,True,sdk=9490000,initial=None,noMenu=True)
        check("invalid",0,sdk="9.55")
        check("old",9459,sdk="9459999")
        check("missing writer",9460,sdk=9460000,onlyRead=True)
        check("iOS empty",9460,True,sdk=9460023,initial="")
        check("new",9490,True,sdk=9490000,initial=None)
        check("launch async",9500,True,sdk=9500160,asyncLaunch=True,initial=None)
        check("serialized writes",9550,True,sdk="9550987",cap=True,
              initial=json.dumps(dict(format=1,day=1,story=3)),race=True)
        for k,setting in enumerate([
            dict(throwRead=True),dict(badCounter=True),dict(initial={}),dict(initial="{"),
            dict(initial=json.dumps(dict(format=2,story=4,day=1))),
            dict(initial=json.dumps(dict(format=1,story=2,day=1,expeditions=dict(batch=[])))),
            dict(initial=json.dumps(dict(format=1,story=2,day=1,first=[100000000,2,3,1]))),
            dict(initial=json.dumps(dict(format=1,story=1,day=1,expeditions=dict(vials=[100,1,1,1])))),
        ]):
            check("protect "+str(k),9550,False,True,sdk=9550000,cap=True,**setting)


if __name__=="__main__":
    main()
