"""Capture the shop icon and cover with the game's WebGL camera.

The production entry point exposes no camera API. Run against a probe build.
Only the lens, the positioning of the built-in wordmark, and the controls
differ from the interactive title screen. No pre-rendered stand-ins.
"""
import argparse
from pathlib import Path
import struct

from mobile_page import browser, mobile

SHOTS={
    "Icon":((512,512),[.252,2.158,-1.307,1.482,.041,1.215,1,.508,.551]),
    "Cover":((600,800),[.31,2.145,-1.356,1.414,-.077,1.898,1,.502,.627]),
}

CSS="""
#hud .begin,#hud .sound-btn,#hud .tour-cover,#hud .turn-btn,#chime-hit,#toast,#petals {display:none!important}
.title-safe {inset:0}
.brand {top:4.18%;font-size:15.45vw;animation:none}
.brand h1 {margin:.11em 0 0}
.edition {font-size:3.13vw;letter-spacing:.14em;text-shadow:0 .1em .25em #113831}
.edition i {width:7.8vw;margin:0 2.5vw;height:2px}
.edition span {width:1vw;height:1vw;margin:0 2.6vw}
.see-breeze {font-size:.311em}
.title-wash {background:linear-gradient(180deg,#062a4882,rgba(0,32,60,.066) 24%,transparent 37%,transparent 91%,rgba(74,33,12,.17))}
"""


def capture(client,url,dest):
    dest.mkdir(exist_ok=True,parents=True)
    for title,(size,cam) in SHOTS.items():
        errors=[]
        p=mobile(client,size,1.5,errors)
        p.add_init_script("window.requestAnimationFrame=()=>1")
        p.goto(url)
        p.evaluate("()=>document.fonts.load('92px Bell','风铃面包房')")
        p.evaluate("window.P=Pocket; P.renderNow(.07)")
        p.add_style_tag(content=CSS if title=="Cover" else "#hud {display:none}")
        p.evaluate("c=>{P.render(.972,{cam:c})}",cam)
        assert p.evaluate("P.gfx.gl.getError()===0 && !P.gfx.low")
        data=p.screenshot(path=dest/(title+".png"))
        w,h=struct.unpack_from(">II",data,16)
        assert (w,h)==tuple(3*i//2 for i in size)
        assert w==h if title=="Icon" else w*4==h*3
        assert 95000<len(data)<(5 if title=="Icon" else 10)*1024**2
        assert not errors,errors[:2]
        print(title,w,h,len(data),"bytes")
        p.close()


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory")
    parser.add_argument("destination",type=Path)
    args=parser.parse_args()
    with browser(args.directory) as (client,url):capture(client,url,args.destination)
