// One captured pointer per gesture. A release, system interruption, scene
// change or browser blur cannot leave the child walking on her own.
let buttonStamp=0;
function runAction(id){
    if(!id||paused)return;
    buttonStamp=performance.now();
    if(id==='sound'){soundToggle();return}
    const where=routes[stage.key];
    if(where.action)where.action(id);
}
function scrolling(target){return !target.closest("[data-plot]")&&!!target.closest("[data-scroll]")}
function pointerBegin(target,x,y,id){
    if(paused||input)return;
    const control=target.closest('button');
    if(control&&control.disabled)return;
    if(scrolling(target)&&!control)return;
    audioReady();
    const p=input={x,y,ox:x,oy:y,px:x,py:y,button:control?control.dataset.id:"",node:control,
                   id,travel:0,at:gameTime,seq:stage.seq,scroll:!!target.closest('[data-scroll]')};
    if(p.node)p.node.classList.add('pressed');
    const route=routes[stage.key];
    if(route.down)route.down(p);
}
function pointerMove(x,y,id){
    const p=input;
    if(!p||p.id!==id||p.seq!==stage.seq)return;
    p.px=p.x;p.py=p.y;
    p.x=x;p.y=y;
    p.travel=max(p.travel,hypot(x-p.ox,y-p.oy));
    if(p.scroll&&p.travel>9)p.handled=true;
    const route=routes[stage.key];
    if(route.move)route.move(p);
}
function pointerRelease(id,cancel=false){
    if(!input||input.id!==id)return;
    const p=input;
    input=null;
    if(p.node)p.node.classList.remove('pressed');
    if(p.seq!==stage.seq)return;
    const route=routes[stage.key];
    if(cancel){if(route.cancel)route.cancel(p);return}
    if(route.up)route.up(p);
    if(!p.handled&&p.seq===stage.seq&&p.button&&p.travel<24)runAction(p.button);
}
function inputCancel(){
    if(input)pointerRelease(input.id,true);
    village.held=null;
    for(const k of Object.keys(keys))delete keys[k];
}
const keys=Object.create(null);
function handleKeys(){
    if(stage.key!=="town"||input)return;
    const x=(keys.d||keys.arrowright?1:0)-(keys.a||keys.arrowleft?1:0);
    const z=(keys.s||keys.arrowdown?1:0)-(keys.w||keys.arrowup?1:0);
    if(x||z){
        const turn=village.turn,d=hypot(x,z);
        goFree((x*cos(turn)+z*sin(turn))/d,(z*cos(turn)-x*sin(turn))/d,keys.shift?.55:1);
    }else village.held=null;
}
function wire(){
    if(window.PointerEvent){
        play.addEventListener("pointerdown",e=>{
            if(paused||!e.isPrimary||e.button!==0)return;
            if(!scrolling(e.target)){
                e.preventDefault();
                try{play.setPointerCapture(e.pointerId)}catch(ignore){}
            }
            pointerBegin(e.target,e.clientX,e.clientY,e.pointerId);
        });
        play.addEventListener('pointermove',e=>pointerMove(e.clientX,e.clientY,e.pointerId));
        play.addEventListener('pointerup',e=>{
            if(input&&(input.x!==e.clientX||input.y!==e.clientY))pointerMove(e.clientX,e.clientY,e.pointerId);
            pointerRelease(e.pointerId);
        });
        play.addEventListener('pointercancel',e=>pointerRelease(e.pointerId,true));
        play.addEventListener('lostpointercapture',e=>pointerRelease(e.pointerId,true));
    }else{
        for(const name of ['touchstart','touchmove','touchend','touchcancel'])play.addEventListener(name,e=>{
            if(paused)return;
            if(!scrolling(e.target))e.preventDefault();
            for(let i=0;i<e.changedTouches.length;i++){
                const p=e.changedTouches[i];
                if(name==='touchstart')pointerBegin(e.target,p.clientX,p.clientY,p.identifier);
                else if(name==='touchmove')pointerMove(p.clientX,p.clientY,p.identifier);
                else pointerRelease(p.identifier,name==='touchcancel');
            }
        },{passive:false});
        play.addEventListener("mousedown",e=>pointerBegin(e.target,e.clientX,e.clientY,0));
        window.addEventListener("mousemove",e=>pointerMove(e.clientX,e.clientY,0));
        window.addEventListener("mouseup",()=>pointerRelease(0));
    }
    play.addEventListener('click',e=>{
        const node=e.target.closest('button');
        if(paused||!node||node.disabled||e.detail!==0||performance.now()-buttonStamp<68)return;
        audioReady();
        runAction(node.dataset.id);
    });
    play.addEventListener('contextmenu',e=>e.preventDefault());
    window.addEventListener('blur',inputCancel);
    window.addEventListener("keydown",e=>{
        const key=e.key.toLowerCase();
        if(paused||e.altKey||e.ctrlKey||e.metaKey||e.repeat)return;
        keys[key]=true;
        if(/^(w|a|s|d|shift|arrow(left|right|down|up))$/.test(key)){
            handleKeys();return;
        }
        if(e.target.tagName==='BUTTON'&&[' ','enter'].indexOf(key)>=0)return;
        if(key==="escape"&&stage.key!=="town"&&stage.key!=="cover"){runAction("leave");return}
        if(key===" "||key==="e"||key==="enter"){
            e.preventDefault();audioReady();
            if(stage.key==="town"){
                if(key===" ")soar();else if(village.nearest)atSpot(village.nearest);else findJob();
            }else if(stage.key==="cover")beginTrip();
            else if(stage.key==="chat")talkNext(stage);
            else if(stage.key==="intro")introDone();
        }
    });
    window.addEventListener('keyup',e=>{delete keys[e.key.toLowerCase()];handleKeys()});
}
