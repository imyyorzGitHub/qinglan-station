(()=>{
    const gate=document.getElementById('gate');
    const surface=document.createElement('canvas');
    surface.id='sill';
    surface.setAttribute('aria-hidden','true');
    gate.prepend(surface);
    const breeze=document.createElement('div');
    breeze.id='invitation';
    gate.appendChild(breeze);
    const counter=document.createElement('span');
    counter.id='light';
    counter.setAttribute('aria-hidden','true');
    gate.appendChild(counter);
    const still=matchMedia('(prefers-reduced-motion: reduce)').matches;
    const options=()=>({w:Math.max(1,innerWidth),h:Math.max(1,innerHeight),dpr:devicePixelRatio||1,still});
    let worker=null, timer, pulse, last=0;
    let alive=true;
    function size(){
        worker?.postMessage({task:'size',options:options()});
    }
    function point(e){
        const press=e.type==='pointerdown';
        if(!alive||still||!window.WindbellRoof.arrived||e.target.closest('button')||gate.classList.contains('out'))return;
        if(!press&&performance.now()-last<25)return;
        if(press&&e.button>0)return;
        e.preventDefault();
        last=performance.now();
        worker?.postMessage({task:'point',x:e.clientX/innerWidth,y:e.clientY/innerHeight,press});
    }
    function close(){
        alive=false;
        clearInterval(pulse);
        clearTimeout(timer);
        window.removeEventListener('resize',size);
        gate.removeEventListener('pointerdown',point);
        gate.removeEventListener('pointermove',point);
        if(worker){
            worker.postMessage({task:'leave'});
            const lastWorker=worker;worker=null;
            setTimeout(()=>lastWorker.terminate(),180);
        }
    }
    function idle(){
        breeze.textContent='点点蒲公英，或摸摸麦粒';
    }
    function answer(text){
        clearTimeout(timer);
        breeze.textContent=text;
        timer=setTimeout(idle,3150);
    }
    function quiet(reason){
        if(!alive)return;
        if(reason)console.warn('Rooftop fallback',reason);
        gate.classList.remove('playful');
        surface.hidden=true;
        breeze.hidden=true;
        close();
    }
    // A kitten who has already met you here will greet you downstairs.
    // This is just for the first title frame. It never touches saved data.
    let claimed=false;
    function hello(){
        if(claimed)return 0;
        claimed=true;
        const {pet,caught}=window.WindbellRoof;
        return still?0:pet?1:caught?2:0;
    }
    window.WindbellRoof={close,hello,arrived:false,caught:0,pet:0};
    if(!('transferControlToOffscreen' in surface)||typeof Worker==='undefined'){quiet();return;}
    try{
        const offscreen=surface.transferControlToOffscreen();
        worker=new Worker('firstlight.js?EDITION');
        worker.onerror=e=>{e.preventDefault();quiet(e.message);};
        worker.onmessage=({data:letter})=>{
            if(!alive)return;
            const state=window.WindbellRoof;
            switch(letter.event){
                case 'ready':
                    state.arrived=true;
                    gate.classList.add('view');
                    if(still)return;
                    if(letter.software){
                        // A missing beat tells the roof that Godot is
                        // busy compiling its first frame. No input can
                        // reach us until the browser comes back to it.
                        pulse=setInterval(()=>worker?.postMessage({task:'awake'}),203);
                    }
                    gate.classList.add('playful');
                    idle();
                    break;
                case 'fallback':quiet(letter.reason);return;
                case 'caught':
                    if(!letter.playing)break;
                    state.caught++;
                    answer(state.caught===1?'哎呀，绒毛沾到胡子上啦！':'又给风吹散了。');
                    break;
                case 'pet':
                    state.pet++;
                    answer('麦粒，早呀。');
                    break;
                case 'wind':
                    answer('麦粒，在那边！');
                    break;
            }
        };
        worker.postMessage({task:'boot',board:offscreen,options:options()},[offscreen]);
        window.addEventListener('resize',size);
        if(!still){
            gate.addEventListener('pointerdown',point);
            gate.addEventListener('pointermove',point);
        }
    }catch(e){quiet(String(e));}
})();
