"""Check pacing at deterministic simulated WebView refresh rates.

Frame submissions in response to rAF callbacks, not a physical FPS test.
No display, account, real timers or GPU are needed. Execute the real scheduler.
"""
import json
from pathlib import Path
import subprocess

SOURCE=Path(__file__).resolve().parents[1] / "client"/"main.js"

ENV="""
let raf=0,paused=false,sleeping=false,document={hidden:false},artReady=true,gfx={};
let quality=1,frames=0,prevTime=0,port={ready:true},now=0,queued=null;
let stage={key:'town'},routes={town:{},chart:{still:true}},changed=false,toastEnd=0,mixer={};
let simulation=0;
const min=Math.min,max=Math.max,abs=Math.abs;
const performance={now:()=>now};
const frame=(dt)=>{simulation+=dt;frames++};
const complexity=()=>{},measureSubmission=()=>{};
const stop=e=>{throw e};
const requestAnimationFrame=next=>{
    if(queued!==null)throw Error("multiple rAF callbacks");
    queued=next;return 1
};
const tick=(time)=>{
    now=time;
    const cb=queued;queued=null;
    if(!cb)throw Error("lost callback");
    cb(time)
};
"""
RUN="""
const result=[];
const measure=(hz,jitter,low)=>{
    const origin=now+2000,out=[],duration=10;
    stage.key="town";quality=low?0:1;
    prevTime=0;simulation=0;
    startClock();
    for(let i=0;i<=Math.round(duration*hz);i++){
        const framesBefore=frames;
        tick(origin+(1000*i/hz)+(jitter?Math.sin(i*2.01)*1.6:0));
        if(frames!==framesBefore)out.push(now);
    }
    const spans=out.slice(1).map((time,i)=>time-out[i]).sort((a,b)=>a-b);
    result.push({hz,jitter,low,fps:(out.length-1)*1000/(out[out.length-1]-out[0]),
        shortest:spans[0],p95:spans[Math.ceil(spans.length*.95)-1],longest:spans[spans.length-1],
        drift:Math.abs((out[out.length-1]-out[0])*.001-(simulation-1/60))});
};
for(const hz of [15,24,30,50,59.94,60,75,90,120,144,165,240]){
    for(const low of [false,true])for(const jitter of [false,true])measure(hz,jitter,low);
}
stage.key="chart";tick(now+80);
if(queued||raf||prevTime)throw Error("static page failed to sleep");
stage.key="town";startClock();startClock();
const before=simulation;
tick(now+120000);
if(simulation-before>.02)throw Error("resume consumed time in background");
console.log(JSON.stringify(result));
"""


def main():
    src=SOURCE.read_text()
    scheduler=src.split("function frame(")[0]+src[src.index("function timestep("):src.index("function boot(")]
    rows=json.loads(subprocess.check_output(["node","-e",ENV+scheduler+RUN],text=True))
    for row in rows:
        if not row["jitter"] and row["low"]:
            print(f'{row["hz"]:6} Hz | {row["fps"]:4.1f} frames submitted per s | p95 {row["p95"]:4.1f} ms')
    for row in rows:
        hz=row["hz"]
        if hz==50:target=25
        else:target=min(30,hz)
        assert row["drift"]<.0001,row
        assert target-.3<=row["fps"]<=target+.3,row
        if hz>=59:
            assert row["longest"]<=54 and row["shortest"]>=15,row
    print(f"PASS {len(rows)} schedules, no double loop, sleep & wake")


if __name__=="__main__":main()
