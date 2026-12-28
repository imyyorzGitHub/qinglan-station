const $=id=>document.getElementById(id);
const panel=$("hud"),canvas=$("sea"),splash=$('splash'),play=$("play");
let gfx=null,quality=1,frames=0,gameTime=0,prevTime=0,raf=0,paused=false;
let problem=false,recoveries=0,returnDeadline=0,artReady=false,lensTimer=0;
const failures=[];
const sampling={count:0,bad:0,draws:0,faces:0,cpu:0,deltas:[],rebuild:0,peakDraws:0,peakFaces:0};
function resize(){
    const w=play.clientWidth||window.innerWidth,h=play.clientHeight||window.innerHeight;
    const layout=w!==view.w||h!==view.h;
    view.w=w;view.h=h;view.land=w>h*1.13;
    view.dpr=min(quality?1.5:1,window.devicePixelRatio||1,sqrt(2000000/(w*h)));
    const a=round(w*view.dpr),b=round(h*view.dpr);
    if(a!==canvas.width||b!==canvas.height){
        sampling.rebuild++;
        if(a!==canvas.width)canvas.width=a;
        if(b!==canvas.height)canvas.height=b;
    }
    if(layout){
        inputCancel();
        margins();
        clearTimeout(lensTimer);
        lensTimer=setTimeout(measurePort,93);
        touchUp();
    }
}
function stop(error,canRetry=true){
    failures.push(String(error));
    console.error(error);
    paused=true;problem=true;
    cancelAnimationFrame(raf);raf=0;
    inputCancel();
    quietAudio(true);
    splash.style.display="flex";
    splash.className="rest";
    splash.querySelector("span").textContent=canRetry?"画面暂时停了，手记还在。":"设备当前没有启用三维画面。";
    retryButtons();
}
function retryButtons(){
    if($("restart"))return;
    const el=document.createElement("button");
    el.id="restart";el.className="primary";el.textContent="重试画面";
    el.addEventListener("click",()=>repair(true));
    splash.appendChild(el);
    if(typeof paperMode==="function"){
        const alt=document.createElement("button");
        alt.className="small";alt.id="compat";alt.textContent="进入轻量模式";
        alt.addEventListener("click",paperMode);
        splash.appendChild(alt);
    }
}
function initialise(){
    const ctx=canvas.getContext("webgl",{alpha:false,antialias:true,depth:true,stencil:false,
        preserveDrawingBuffer:false,powerPreference:"low-power",premultipliedAlpha:false});
    if(!ctx||ctx.isContextLost())throw Error("图形暂不可用");
    gfx=new Harbour(ctx,!quality);
}
function repair(manual=false){
    if(!problem)return;
    clearTimeout(returnDeadline);
    if(manual||++recoveries>1)quality=0;
    try{
        if(manual&&gfx&&!gfx.gl.isContextLost())gfx.dispose();
        initialise();
        resize();
        touchUp();problem=false;paused=false;
        artReady=false;prevTime=0;
        quietAudio(document.hidden);
        startClock();
    }catch(e){stop(e,false)}
}
function contextLost(e){
    e.preventDefault();
    if(problem)return;
    problem=true;paused=true;
    cancelAnimationFrame(raf);raf=0;inputCancel();quietAudio(true);
    splash.style.display="flex";
    splash.querySelector("span").textContent="正在恢复小镇的画面…";
    clearTimeout(returnDeadline);
    if(recoveries>=2)retryButtons();
    else returnDeadline=setTimeout(()=>{
        if(problem){
            splash.querySelector("span").textContent="暂时没能恢复三维画面。";
            retryButtons();
        }
    },5500);
}
function pauseGame(hide){
    prevTime=0;
    if(hide){
        inputCancel();
        if(stage.key==='town')remember();
        else if(book.story)checkpoint();
        cancelAnimationFrame(raf);raf=0;
        quietAudio(true);
    }else{
        resize();measurePort();
        if(!paused){if(port.warning)checkpoint();quietAudio(false);startClock()}
    }
}
function complexity(dt,cost){
    if(!gfx)return;
    const p=sampling;
    p.draws=gfx.draws;p.faces=gfx.tris;
    p.peakDraws=max(p.peakDraws,p.draws);p.peakFaces=max(p.peakFaces,p.faces);
    p.cpu=cost;
    if(dt>0&&dt<450){
        p.deltas[p.count++%180]=dt;
        if(frames>12)p.bad=clamp(p.bad+(dt>54?1:-.54),0,28);
    }
    if(book.detail===0&&quality&&p.bad>=25){
        quality=0;gfx.low=true;resize();
        p.bad=0;
    }
}
