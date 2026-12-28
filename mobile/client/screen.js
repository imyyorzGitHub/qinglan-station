const $=id=>document.getElementById(id);
const panel=$("hud"),canvas=$("sea"),splash=$('splash'),play=$("play");
let gfx=null,quality=1,frames=0,gameTime=0,prevTime=0,raf=0,paused=false;
const failures=[];
function resize(){
    const w=play.clientWidth||window.innerWidth,h=play.clientHeight||window.innerHeight;
    view.w=w;view.h=h;view.land=w>h*1.13;
    view.dpr=min(quality?1.5:1,window.devicePixelRatio||1,sqrt(2000000/(w*h)));
    const a=round(w*view.dpr),b=round(h*view.dpr);
    if(a!==canvas.width)canvas.width=a;
    if(b!==canvas.height)canvas.height=b;
}
function stop(error){
    failures.push(String(error));
    console.error(error);
    splash.style.display="flex";
    splash.querySelector("span").textContent="画面暂时没能打开。";
    paused=true;
}
function initialise(){
    const ctx=canvas.getContext("webgl",{alpha:false,antialias:true,depth:true,stencil:false,
        preserveDrawingBuffer:false,powerPreference:"low-power",premultipliedAlpha:false});
    if(!ctx)throw Error("图形暂不可用");
    gfx=new Harbour(ctx,!quality);
}
