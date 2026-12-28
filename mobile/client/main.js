// Carry the deadline forward on irregular refresh rates. A fixed 38.9 ms
// elapsed-time test would throw away the second refresh at 60 Hz and
// halve a 30 Hz WebView. Both quality tiers target 30 submissions per s.
const framePeriod=1000/30;
let nextFrame=0;
function readyForFrame(now,elapsed){
    if(prevTime&&(elapsed<23.8||now+3.4<nextFrame))return false;
    // Restart the cadence after a stall. Never replay skipped frames.
    nextFrame=(!prevTime||now-nextFrame>=25?now:nextFrame)+framePeriod;
    return true;
}
function startClock(){
    if(gfx&&port.ready&&!raf&&!paused&&!sleeping&&!document.hidden)raf=requestAnimationFrame(timestep);
}
function frame(dt){
    cursorM=0;
    gameTime+=dt;stage.age+=dt;uiAge+=dt;
    const s=stage;
    gfx.arrive(s.key);
    routes[s.key].frame(gfx,gameTime,dt,s);
    if(stage!==s){
        cursorM=0;
        gfx.arrive(stage.key);
        routes[stage.key].frame(gfx,gameTime,0,stage);
    }
    gfx.finishBlock();gfx.finishSky();gfx.trim();
    hud();tickMix(dt);
    frames++;
    if(!artReady){
        artReady=true;
        splash.style.display='none';
    }
}
function timestep(now){
    raf=0;
    if(paused||sleeping||document.hidden||!gfx)return;
    if(!artReady){
        try{if(!gfx.prime()){startClock();return}}
        catch(error){stop(error);return}
    }
    const elapsed=prevTime?now-prevTime:0;
    if(!readyForFrame(now,elapsed)){startClock();return}
    const dt=prevTime?min(.085,max(.001,elapsed*.001)):1/60;
    prevTime=now;
    const since=performance.now();
    try{frame(dt);complexity(elapsed,performance.now()-since)}
    catch(error){stop(error);return}
    const then=stage.key==="soda"&&/^(note|logbook|trade)$/.test(stage.mode);
    // A paper map, letter or receipt can sleep indefinitely. DOM scrolling
    // is native. Input, resize, scene changes and foregrounding wake it up.
    const still=routes[stage.key].still||then;
    measureSubmission(!still);
    if(still&&!changed&&!toastEnd&&!mixer.blending){
        prevTime=0;
        return;
    }
    startClock();
}
function missingPage(){
    paused=true;
    const message=splash.querySelector("span");
    splash.classList.add('packet-error');
    message.textContent="小镇的图纸没装完整。请退出小工具，再打开一次。";
    message.setAttribute("role","alert");
}
function sceneryReady(){
    // The first local data script contains the catalogue and poses. While
    // the host reads the diary, the remaining static model scripts run.
    // The optional sound files never hold up the first interactive frame.
    return new Promise(resolve=>{
        const end=$("scenery-end");
        let finished=false;
        const check=()=>{
            if(finished)return;
            finished=true;
            const valid=cargo.steps&&Object.keys(atlas.meshes).every(k=>cargo[k]);
            resolve(!!valid);
        };
        if(document.readyState==="complete"||!end&&cargo.steps&&Object.keys(atlas.meshes).every(k=>cargo[k])){
            check();return;
        }
        if(end){
            end.addEventListener("load",check,{once:true});
            end.addEventListener("error",check,{once:true});
        }
        // Some hosts rewrite script tags. Deferred scripts have finished
        // at DOMContentLoaded, including any that failed to load.
        document.addEventListener("DOMContentLoaded",check,{once:true});
    });
}
function boot(){
    try{
        if(!atlas||!atlas.meshes||!cargo.steps){missingPage();return}
        resize();
        loadPictures();
        // The simulator can inject its CSS cutouts after deferred scripts.
        // An inset change need not resize the layout viewport.
        document.addEventListener('DOMContentLoaded',()=>{
            margins();
            // A map or letter can sleep while the last audio files arrive.
            if(mixer.unlocked&&artReady)startClock();
        },{once:true});
        window.addEventListener('load',margins,{once:true});
        window.addEventListener('resize',()=>{resize();margins()});
        window.addEventListener('orientationchange',()=>setTimeout(resize,80));
        window.addEventListener('pagehide',()=>pauseGame(true));
        window.addEventListener('pageshow',()=>pauseGame(false));
        document.addEventListener('visibilitychange',()=>pauseGame(document.hidden));
        canvas.addEventListener('webglcontextlost',contextLost,false);
        canvas.addEventListener('webglcontextrestored',()=>{if(recoveries<2||$("paper-bakery"))repair()},false);
        // A slow WebGL driver can block the event loop while shaders link.
        // Finish the two host reads first. Otherwise the overdue JS timeout
        // can win over an already successful native storage response.
        if(window.xhs)splash.querySelector("span").textContent="外婆正在翻手记…";
        const scenery=sceneryReady();
        const reading=connectPort().then(()=>{
            splash.querySelector("span").textContent="麦粒正在摆好面包…";
        });
        Promise.all([scenery,reading]).then(([complete])=>{
            if(!complete){missingPage();return}
            wire();
            splash.classList.add("prepared");
            document.documentElement.classList.toggle('still',book.calm);
            if(book.detail===1){quality=0;resize()}
            splash.querySelector("span").textContent="晴岚港的灯亮起来了…";
            margins();touchUp();
            motions();
            initialise();
            const first=()=>{if(!frames&&!paused)startClock()};
            if(document.fonts)document.fonts.load('76px Bell','风铃').then(first,first);
            setTimeout(first,430);
        }).catch(error=>stop(error,false));
    }catch(error){stop(error,false)}
}
boot();
