const $=id=>document.getElementById(id);
const panel=$("hud"),canvas=$("sea"),splash=$('splash'),play=$("play");
let gfx=null,quality=1,frames=0,gameTime=0,prevTime=0,raf=0,paused=false;
let problem=false,sleeping=false,recoveries=0,returnDeadline=0,artReady=false,lensTimer=0;
const failures=[];
const sampling={thin:false,count:0,bad:0,draws:0,faces:0,cpu:0,deltas:[],rebuild:0,peakDraws:0,peakFaces:0};
function resize(){
    const w=play.clientWidth||window.innerWidth,h=play.clientHeight||window.innerHeight;
    const layout=w!==view.w||h!==view.h;
    const land=w>h*1.13,turned=view.w>0&&land!==view.land;
    view.w=w;view.h=h;view.land=land;
    view.dpr=min(quality?1.5:book.detail===0&&sampling.thin?.794:1,window.devicePixelRatio||1,sqrt((quality?2000000:1000000)/(w*h)));
    const a=round(w*view.dpr),b=round(h*view.dpr);
    if(a!==canvas.width||b!==canvas.height){
        sampling.rebuild++;
        if(a!==canvas.width)canvas.width=a;
        if(b!==canvas.height)canvas.height=b;
    }
    if(layout){
        inputCancel();
        // A portrait safe-area rectangle gives wrong right/bottom edges
        // in landscape. Never leave the rotated menu there for a debounce
        // interval. Ask for its new location now and again once it settles.
        if(turned){
            port.rect=null;
            port.layoutId++;
            if(port.version)measurePort();
        }
        margins();
        clearTimeout(lensTimer);
        lensTimer=setTimeout(()=>{if(port.ready)measurePort()},93);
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
    {
        const alt=document.createElement("button");
        alt.className="small";alt.id="compat";alt.textContent="玩一局纸上面包房";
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
    if($("paper-bakery")){
        if(!manual){$("back-to-harbour").textContent="回到小镇";return}
        $("paper-bakery").remove();
    }
    clearTimeout(returnDeadline);
    if(manual||++recoveries>1)quality=0;
    try{
        if(manual&&gfx&&!gfx.gl.isContextLost())gfx.dispose();
        initialise();
        resize();
        touchUp();problem=false;paused=false;
        artReady=false;prevTime=0;
        for(const id of ["compat","restart"])if($(id))$(id).remove();
        splash.querySelector("span").textContent="小镇的灯亮起来了…";
        quietAudio(sleeping||document.hidden);
        startClock();
    }catch(e){stop(e,false)}
}
function contextLost(e){
    e.preventDefault();gauge.loss++;
    // All handles became invalid. Never dispose them in a new context.
    gfx=null;
    if(problem)return;
    problem=true;paused=true;
    cancelAnimationFrame(raf);raf=0;inputCancel();quietAudio(true);
    splash.style.display="flex";
    splash.className="rest";
    splash.querySelector("span").textContent="正在恢复小镇的画面…";
    clearTimeout(returnDeadline);
    if(recoveries>=2){splash.querySelector("span").textContent="画面再次中断，请手动恢复。";retryButtons()}
    else returnDeadline=setTimeout(()=>{
        if(problem){
            splash.querySelector("span").textContent="暂时没能恢复三维画面。";
            retryButtons();
        }
    },5500);
}
function pauseGame(hide){
    if(hide&&!sleeping)gauge.pauses++;
    gauge.previous=gauge.down=0;
    sleeping=hide;prevTime=0;
    if(!frames&&!gfx)return;
    if(hide){
        inputCancel();
        if(paused){quietAudio(true);return}
        if(stage.key==='town')remember();
        else if(book.story)checkpoint();
        cancelAnimationFrame(raf);raf=0;
        quietAudio(true);
    }else{
        resize();if(port.ready)measurePort();
        if(!paused){if(port.warning)checkpoint();quietAudio(false);startClock()}
    }
}
function complexity(dt,cost){
    if(!gfx)return;
    const p=sampling;
    p.draws=gfx.draws;p.faces=gfx.tris;
    p.peakDraws=max(p.peakDraws,p.draws);p.peakFaces=max(p.peakFaces,p.faces);
    p.cpu=cost;
    if(dt>0&&dt<4600&&!routes[stage.key].still){
        p.deltas[p.count++%180]=dt;
        const threshold=quality?54:90;
        if(frames>4)p.bad=clamp(p.bad+(dt>190?5:dt>106?2:dt>threshold?1:-.81),0,28);
    }
    if(book.detail===0&&p.bad>=25){
        if(quality){quality=0;gfx.low=true;gauge.drops++;resize()}
        else if(!p.thin){p.thin=true;gauge.drops++;resize()}
        p.bad=0;
    }
}
