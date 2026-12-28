function timestep(now){
    raf=0;
    if(paused||document.hidden)return;
    const dt=prevTime?min(.074,max(.001,(now-prevTime)*.001)):1/60;
    prevTime=now;
    cursorM=0;
    gameTime+=dt;
    try{
        opening(gfx,gameTime,dt);
        if(++frames===1)splash.style.display='none';
    }catch(error){stop(error);return;}
    raf=requestAnimationFrame(timestep);
}
function boot(){
    try{
        resize();
        loadPictures();
        motions();
        initialise();
        const first=()=>{if(!raf&&!frames)raf=requestAnimationFrame(timestep)};
        if(document.fonts)document.fonts.load('76px Bell','风铃').then(first,first);
        setTimeout(first,460);
        window.addEventListener('resize',resize);
        document.addEventListener('visibilitychange',()=>{
            prevTime=0;
            if(document.hidden){cancelAnimationFrame(raf);raf=0;}
            else if(!raf)raf=requestAnimationFrame(timestep);
        });
    }catch(error){stop(error);}
}
boot();
