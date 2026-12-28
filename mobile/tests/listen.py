"""Decode each recorded cue, test the two playback layers and interrupted audio.

With network access disabled at the browser boundary *after* bootstrap, a
WebKit blob can fail before the Opus decoder sees it. Exercise that route too.
This uses no microphone, recording device or third-party service.
"""
import argparse

from mobile_page import browser, mobile
from host_contract import wait as until

LAYERS = """P.mixer.loops.every(l=>l.audio&&!l.audio.error&&!l.audio.paused&&
    l.audio.readyState>=2&&l.audio.currentTime>0)"""
REPORT = """()=>P.mixer.loops.map(l=>[l.name,l.audio.paused,l.audio.readyState,
    l.audio.error&&l.audio.error.message,l.audio.currentTime])"""
ALL_EFFECTS = """async()=>{
    const music='dawn kitchen evening coda nocturne bunting porcelain harbor mill hearth'.split(' ');
    const keys=Object.keys(Tides).filter(k=>k.startsWith('s_')&&!music.includes(k.slice(2)));
    let n=0;
    for(const key of keys){
        const b=await P.decodeEffect(key.slice(2));
        if(!b||b.duration<=0)throw Error('Could not play '+key);
        n++;
    }
    return [n,P.mixer.missing,P.mixer.cache.size];
}"""


def test(client,url,offline):
    errors=[]
    page=p=mobile(client,(360,720),errors=errors,watch_audio=True)
    p.add_init_script("window.requestAnimationFrame=()=>1")
    p.goto(url)
    p.evaluate("window.P=Pocket;true")
    p.evaluate("()=>document.fonts.ready")
    p.evaluate("P.renderNow()")
    p.wait_for_load_state("networkidle")
    if offline:p.context.set_offline(True)
    def wait(s):
        until(p,s,timeout=13)
    def music(track,ambient):
        p.evaluate("""([track,ambient])=>{
            P.cue(track,ambient,.342);
            for(let k=0;k<42;k++)P.tickMix(.055);
        }""",[track,ambient])
        assert p.evaluate('P.mixer.loops.map(a=>a.name)')==[track,ambient]
    try:
        p.locator("[data-id=begin]").tap()
        wait(LAYERS)
        print("Offline" if offline else "Online",p.evaluate(REPORT))
        assert p.evaluate("P.mixer.loops.every(a=>!!a.object)")== (not offline)
        assert p.evaluate("P.mixer.context.state")=="running"
        # Test mobile lifecycle and a manual mute/unmute with audio in flight.
        p.evaluate("P.quietAudio(true)")
        wait("P.mixer.loops.every(l=>l.audio.paused)")
        p.evaluate("P.quietAudio(false)")
        wait(LAYERS)
        p.evaluate("P.setAudioVolume(0)")
        wait("P.mixer.loops.every(l=>l.audio.paused)")
        p.evaluate("P.setAudioVolume(.41)")
        wait(LAYERS)
        played,missing,retained=p.evaluate(ALL_EFFECTS)
        assert played>=98 and missing==0 and retained<=23
        banks=p.evaluate("""()=>Object.entries(P.atlas.voices).flatMap(([k,v])=>
              Object.keys(v).map(line=>[k,line]))""")
        assert len(banks)>=14
        p.evaluate("([who,line])=>P.sayLine(who,line)",banks[0])
        wait("P.mixer.voice!==null")
        p.evaluate("P.hush()")
        wait("P.mixer.voice===null")
        for track,ambient in [("kitchen","hearth"),("coda","mill"),("evening","harbor"),
                              ("nocturne","harbor"),("bunting","hearth"),("porcelain","harbor")]:
            music(track,ambient)
            wait(LAYERS)
        music("","harbor")
        p.evaluate("P.audioReady()")
        assert p.evaluate("P.mixer.track===''&&!P.mixer.loops[0].url")
        assert not errors,errors[:2]
        print("PASS",played,"effects + voices,",len(banks),"spoken lines, 7 tracks + 3 ambience loops")
    except BaseException:
        print(p.evaluate(REPORT))
        raise
    finally:
        page.close()


def no_native_codec(client,url):
    """Some WebViews have a working AudioContext without every codec."""
    errors=[]
    p=mobile(client,(320,568),errors=errors)
    p.add_init_script("""
        window.requestAnimationFrame=()=>1;
        HTMLMediaElement.prototype.canPlayType=()=>"";
        const player=window.AudioContext||window.webkitAudioContext;
        player.prototype.decodeAudioData=function(data,got,failed){
            const error=new Error("Unsupported sound format");
            failed(error);
            return Promise.reject(error);
        };
    """)
    try:
        p.goto(url)
        p.evaluate("window.P=Pocket;P.renderNow();true")
        p.locator('[data-id=begin]').tap()
        p.evaluate("""async()=>{
            P.renderNow(.8);
            await P.decodeEffect('mew');
            P.quietAudio(true);
            P.quietAudio(false);
            P.renderNow(.2)
        }""")
        assert p.evaluate("P.mixer.missing>=1&&P.mixer.missing===P.mixer.cache.size&&!P.mixer.canStream")
        p.locator('[data-id=skip]').tap()
        p.evaluate("P.renderNow(.71)")
        assert p.evaluate("P.stage.key==='chat'&&P.mixer.loops.every(l=>!l.audio&&!l.url)")
        assert not errors,errors
        print("PASS missing codec, callback and promise failure, no uncaught rejection")
    finally:p.close()


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory")
    parser.add_argument("--engine",choices=("webkit","chromium"),default="chromium")
    args=parser.parse_args()
    with browser(args.directory,engine=args.engine) as (client,url):
        print(args.engine,client.version)
        no_native_codec(client,url)
        for offline in (False,True):test(client,url,offline)
