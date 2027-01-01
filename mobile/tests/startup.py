"""Load the real ZIP with late and interrupted local data scripts.

Never write to a real store. Hold a required model response, then the
first sound response. The diary read can overlap loading, but the 3D
interaction cannot start before its essentials arrive.
"""
import argparse
from pathlib import Path
import re
import tempfile
from zipfile import ZipFile

from archive import inspect_bundle
from host_contract import wait as wait_until
from mobile_page import browser,mobile

HOST="""
window.reads=0;
window.writes=0;
window.xhs={launchOptions:{miniToolEnv:{buildVersion:9550000}},miniTool:{
    async getStorage(){window.reads++;return {data:""}},
    async setStorage(){window.writes++;return {errMsg:"setStorage:ok"}},
    async getWindowInfo(){return {safeArea:{top:39,left:0,right:innerWidth,bottom:innerHeight-23}}}
}};
"""


def wait(p,predicate):
    wait_until(p,predicate,35)


def cold(b,url,model,sound,story=False):
    errors=[]
    p=mobile(b,(390,844),1,errors)
    if story:
        # Observe stereo buffer playback on the actual Web Audio clock.
        # A second segment of one track is scheduled in the future.
        p.add_init_script(HOST+"""
            window.stereo=[];
            const node=AudioBufferSourceNode.prototype,start=node.start;
            node.start=function(...args){
                const result=start.apply(this,args);
                if(this.buffer&&this.buffer.numberOfChannels===2)
                    stereo.push({when:args[0]||0,context:this.context});
                return result;
            };
        """)
    else:
        p.add_init_script(HOST+"""
            window.loops=new Set();
            const play=HTMLMediaElement.prototype.play;
            HTMLMediaElement.prototype.play=function(){
                if(this.loop)window.loops.add(this);
                return play.call(this);
            };
        """)
    delayed={}
    for file in (model,sound):
        p.route("**/"+file,lambda route:delayed.update({route.request.url.split("/")[-1]:route}))
    p.goto(url,wait_until="commit")
    wait(p,"window.reads===1")
    wait(p,"document.getElementById('splash')&&document.getElementById('splash').innerText.includes('摆好')")
    assert p.locator("#splash").is_visible()
    assert p.evaluate("!writes&&!document.querySelector('[data-id=begin],[data-id=morning]')")
    for _ in range(180):
        if len(delayed)==2:break
        p.wait_for_timeout(26)
    assert model in delayed and sound in delayed,delayed
    print("PASS host read overlapped model loading, interaction still locked")
    delayed[model].continue_()
    start="morning" if story else "begin"
    wait(p,f"!!document.querySelector('[data-id={start}]')")
    assert p.evaluate("reads===1&&!writes&&document.readyState!=='complete'")
    print("PASS interactive before the held audio response")
    box=p.locator('[data-id=chapters]' if story else '[data-id=tickets]').bounding_box()
    p.touchscreen.tap(box["x"]+box["width"]/2,box["y"]+box["height"]/2)
    if story:
        wait(p,"!!document.querySelector('[data-id=chapter-3]')")
        assert p.evaluate("!Tides.s_dawn&&!Tides.s_harbor&&!stereo.length")
    else:
        wait(p,"!!document.querySelector('[data-id=depart]')")
        assert p.evaluate("!Tides.s_dawn&&!Tides.s_hearth&&!window.loops.size")
    delayed[sound].continue_()
    p.wait_for_load_state()
    if story:
        assert p.evaluate("!!Tides.s_dawn&&!!Tides.s_harbor")
        wait(p,"stereo.filter(s=>s.context.state==='running'&&s.context.currentTime>s.when).length>=2")
    else:
        assert p.evaluate("!!Tides.s_dawn&&!!Tides.s_hearth")
        wait(p,"window.loops.size===2 && Array.from(window.loops).every(el=>!el.paused&&el.readyState>=2&&el.currentTime>0)")
    print("PASS music and ambience after delayed sound, no second tap")
    p.locator('[data-id=tickets-back], [data-id=leave]').first.wait_for()
    assert p.evaluate("reads===1&&!writes")
    assert not errors,errors
    p.close()


def missing(b,url,name):
    errors=[]
    p=mobile(b,(320,568))
    p.on("pageerror",lambda e:errors.append(e.message))
    p.add_init_script(HOST)
    p.route("**/"+name,lambda route:route.abort("failed"))
    p.goto(url)
    wait(p,"document.querySelector('#splash.packet-error')!==null")
    assert p.locator("#splash").is_visible()
    assert "再打开" in p.locator("#splash").inner_text()
    assert p.evaluate("!writes&&!document.querySelector('[data-id=begin],[data-id=morning]')")
    assert p.evaluate("reads")==int(name!="cargo01.js")
    assert not errors,errors
    print("PASS",name,"interrupted, actionable message, no writes or uncaught errors")
    p.close()


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument('bundle',type=Path)
    ap.add_argument('--engine',choices=('chromium','webkit'),default='chromium')
    args=ap.parse_args()
    print(inspect_bundle(args.bundle)["sha256"])
    with tempfile.TemporaryDirectory() as d,ZipFile(args.bundle) as bundle:
        bundle.extractall(d)
        content=bundle.read("index.html").decode()
        last=re.search(r'id="scenery-end" src="\./(cargo\d+.js)"',content)[1]
        first_sound="cargo%02d.js"%(int(last[5:7])+1)
        with browser(d,engine=args.engine) as (b,url):
            for file in ("cargo01.js","cargo03.js",last):
                missing(b,url,file)
            cold(b,url,"cargo03.js",first_sound,story="第一张请柬" in content)
