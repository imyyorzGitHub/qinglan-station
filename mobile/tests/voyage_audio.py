"""Validate both WebAudio decoders and chain timing without a media URL."""
import argparse
from pathlib import Path

from mobile_page import browser, mobile
from host_contract import wait as until


DECODERS = r"""async () => {
    const all=P.audioFiles,plan=P.score,check=(v,t)=>{if(!v)throw Error(t)};
    let sample=0,total=0,parts=0,worst=0;
    const pending=new Set(all);
    for(const [name,steps] of Object.entries(plan.sheets)){
        for(let j=0;j<steps.length;j++){
            const k=name+(j?"_"+j:""),b=await P.unpackSound(k);
            check(b&&b.numberOfChannels===2,"stereo "+k);
            sample=b.sampleRate;pending.delete(k);
            const duration=(steps[j]+plan.lap)/plan.rate;
            const d=Math.abs(b.duration-duration);
            check(d<.0011,"loop duration "+k+" off by "+d);
            worst=Math.max(d,worst);total+=steps[j]/plan.rate;parts++;
        }
    }
    for(const name of pending){
        const b=await P.unpackSound(name);
        check(b&&b.duration>0&&b.numberOfChannels===1,"mono "+name);
    }
    check(!P.mixer.missing,"undecoded");
    return {total:Math.round(total*100)/100,sample,worst,parts,short:pending.size};
}"""


def check_audio(bundle,engine):
    with browser(bundle,engine=engine) as (client,url):
        errors=[]
        p=mobile(client,errors=errors)
        p.add_init_script("window.requestAnimationFrame=()=>1;")
        p.goto(url)
        until(p,"window.Pocket&&Pocket.port.ready",timeout=26)
        p.evaluate("""()=>{window.P=Pocket;P.gfx.gl.drawElements=P.gfx.gl.drawArrays=()=>{};P.renderNow(.1)}""")
        p.context.set_offline(True)
        p.locator('[data-id="morning"]').tap(force=True)
        p.evaluate("P.renderNow(.3)")
        def wait(expr):
            until(p,expr,timeout=26)
        def check(expr):
            assert p.evaluate("!!("+expr+")"),expr
        try:
            wait("P.mixer.loops.every(l=>l.roll&&l.roll.count===2)")
            check("P.mixer.context.state==='running'")
            print(engine,"decode",p.evaluate(DECODERS),flush=True)
            wait("P.mixer.loops.every(l=>l.roll.count>=3)")
            live="P.mixer.loops.every(l=>l.roll.nodes.length<=2&&!l.roll.late&&!l.roll.error)"
            check(live)
            p.evaluate("P.quietAudio(true)")
            wait("P.mixer.context.state==='suspended'")
            p.evaluate("P.quietAudio(false)")
            wait("P.mixer.context.state==='running'")
            p.evaluate("""()=>{
                for(const k of ["nocturne","bunting","evening","dawn","coda"]){
                    P.cue(k,"harbor");P.tickMix(2);P.tickMix(.14)
                }
            }""")
            wait("P.mixer.loops[0].name==='coda'&&P.mixer.loops[0].roll.count>=2")
            check(live)
            p.evaluate("P.setAudioVolume(0)")
            check("P.mixer.loops.every(l=>!l.roll&&!l.level)")
            p.evaluate("P.setAudioVolume(1)")
            wait("P.mixer.loops.every(l=>l.roll&&l.roll.count===2)")
            check("P.mixer.cache.size<=23&&!P.mixer.missing")
            assert not errors, errors
            print("PASS",engine,"two bounded layers, next strip, suspend, rapid changes, mute, resume")
        except Exception:
            print(engine,p.evaluate("""()=>[P.mixer.context&&P.mixer.context.state,P.mixer.missing,
                P.mixer.loops.map(l=>[l.name,l.roll&&l.roll.error,l.roll&&l.roll.late,l.roll&&l.roll.count])]"""))
            raise
        finally:
            p.close()


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("bundle",type=Path)
    parser.add_argument("--engine",choices=("chromium","webkit"),default="chromium")
    opts=parser.parse_args()
    check_audio(opts.bundle,opts.engine)
