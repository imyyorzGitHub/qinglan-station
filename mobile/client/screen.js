const $=id=>document.getElementById(id);
const panel=$("hud"),canvas=$("sea"),splash=$('splash'),play=$("play");
let gfx=null,quality=1,frames=0,gameTime=0,prevTime=0,raf=0,paused=false;
let problem=false,sleeping=false,recoveries=0,returnDeadline=0,artReady=false,lensTimer=0;
const failures=[];
const sampling={thin:false,count:0,bad:0,draws:0,faces:0,cpu:0,deltas:[],rebuild:0,peakDraws:0,peakFaces:0};
// The WebView can stay portrait. Rotate one layer (the scene AND the HUD)
// about its top left corner. Keep this preference out of saved games.
// turn = 1 puts the top of the phone in the player's left hand.
const display={mode:"auto",side:1,turn:0,width:0,height:0};
function fieldPoint(x,y){
    if(display.turn===1)return {x:y,y:display.width-x};
    if(display.turn===-1)return {x:display.height-y,y:x};
    return {x,y};
}
function fieldBox(element){
    const box=element.getBoundingClientRect();
    if(!display.turn)return box;
    const a=fieldPoint(box.left,box.top),b=fieldPoint(box.right,box.bottom);
    return {left:min(a.x,b.x),top:min(a.y,b.y),right:max(a.x,b.x),bottom:max(a.y,b.y),
            width:box.height,height:box.width};
}
function screenAction(id){
    if(id==="rotate")display.mode=view.land?"portrait":"landscape";
    else if(id==="screen-left"||id==="screen-right"){
        display.side=id==="screen-left"?1:-1;
        display.mode="landscape";
    }else display.mode=id.slice(7);
    if(stage.key==="diary")redrawPage(stage);
    resize();
    touchUp();
    if(display.turn&&view.land)toast(display.side===1?"手机顶端朝左":"手机顶端朝右","rotate",1.68);
    else hideToast();
    haptic();
}
// CSS media queries and vw still refer to the unrotated host. Evaluate the
// few direction-sensitive breakpoints against the game's layout instead.
function fieldStyles(w,h){
    const root=document.documentElement;
    root.style.setProperty('--field-width',w+'px');
    root.classList.toggle('turned',!!display.turn);
    root.classList.toggle('low-goal',h<=373);
    root.classList.toggle('small-goal',h<=373&&w<=606);
    root.classList.toggle('tiny-goal',h<=319&&w<=546);
    root.classList.toggle('low-task',h<=610&&w<=h);
    root.classList.toggle('low-tray',h<=660&&w<=h);
    root.classList.toggle('low-family',h<=626);
    root.classList.toggle('wide-family',w>h&&h<=530);
    root.classList.toggle('large-page',w>=650&&h>=640);
    root.classList.toggle('low-booking',h<=700);
    root.classList.toggle('small-paper',w<=365||h<=355);
    root.classList.toggle('small-flower',w<=365||h<=375);
}
function resize(){
    const width=document.documentElement.clientWidth||window.innerWidth;
    const height=document.documentElement.clientHeight||window.innerHeight;
    if(!width||!height)return;
    const turn=display.mode==="landscape"&&height>width?display.side:
               display.mode==="portrait"&&width>height?-display.side:0;
    const w=turn?height:width,h=turn?width:height;
    const land=display.mode==="auto"?w>h*1.13:display.mode==="landscape";
    const hostTurn=display.width>0&&(display.width>display.height)!==(width>height);
    const layout=w!==view.w||h!==view.h||turn!==display.turn||land!==view.land;
    if(layout){
        inputCancel();
        display.width=width;display.height=height;display.turn=turn;
        play.style.width=turn?w+"px":"";
        play.style.height=turn?h+"px":"";
        play.style.transform=turn===1?"translateX("+width+"px) rotate(90deg)":
                             turn===-1?"translateY("+height+"px) rotate(-90deg)":"";
        fieldStyles(w,h);
    }
    view.w=w;view.h=h;view.land=land;
    view.dpr=min(quality?1.5:book.detail===0&&sampling.thin?.794:1,window.devicePixelRatio||1,sqrt((quality?2000000:1000000)/(w*h)));
    const a=round(w*view.dpr),b=round(h*view.dpr);
    if(a!==canvas.width||b!==canvas.height){
        sampling.rebuild++;
        if(a!==canvas.width)canvas.width=a;
        if(b!==canvas.height)canvas.height=b;
    }
    if(layout){
        // A manual flip doesn't move the host menu. Only discard its real
        // rectangle when the WebView itself changes orientation.
        if(hostTurn){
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
        if(!paused){if(volume().warning)checkpoint();quietAudio(false);startClock()}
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
