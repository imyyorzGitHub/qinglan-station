// Most activities own one pointer. Only the 3D walk allows a second
// independent thumb, so a recipe drag or sale can never be duplicated.
// The host can synthesize a zero-detail click *after* touchend, with
// the coordinates of the finger. A timestamp of the last button action
// misses gesture-owned controls (sluice, jump, mallet) and slow frames.
// Remember both thumbs, never the element or its detached subtree.
const recentLifts=[];
function noteLift(x,y){
    if(recentLifts.length===2)recentLifts.shift();
    recentLifts.push({x,y,at:performance.now()});
}
function repeatsTouch(e){
    // Keep keyboard and assistive activation, including button.click().
    if(!e.clientX&&!e.clientY)return false;
    const now=performance.now();
    return recentLifts.some(lift=>now-lift.at<850&&
        abs(lift.x-e.clientX)<8&&abs(lift.y-e.clientY)<8);
}
function runAction(id){
    if(!id||paused)return;
    if(id==="rotate"||/^screen-(auto|portrait|landscape|left|right)$/.test(id)){screenAction(id);return}
    if(id==="tickets-back"){leaveTrip();return}
    if(id==='sound'){soundToggle();return}
    const where=routes[stage.key];
    if(where.action)where.action(id);
}
// Most WebViews scroll along the device axis, even inside a rotated
// element. Keep native scrolling until the axes actually diverge.
function scrollPage(target){
    return target.closest("[data-plot]")?null:target.closest("[data-scroll]");
}
function scrolling(target){return !display.turn&&!!scrollPage(target)}
let coastFrame=0;
function stopPageGlide(){
    if(coastFrame)cancelAnimationFrame(coastFrame);
    coastFrame=0;
}
function glidePage(p){
    const node=p.page;
    let speed=p.scrollSpeed||0,last=performance.now();
    if(book.calm||!p.handled||last-p.scrolledAt>90||abs(speed)<.1)return;
    function tick(now){
        coastFrame=0;
        if(!node.isConnected||document.hidden||stage.seq!==p.seq)return;
        const dt=clamp(now-last,1,45),start=node.scrollTop;
        last=now;
        node.scrollTop=start+speed*dt;
        speed*=Math.exp(-dt/153);
        if(abs(speed)>.05&&start!==node.scrollTop)coastFrame=requestAnimationFrame(tick);
    }
    coastFrame=requestAnimationFrame(tick);
}
function finger(id){
    return input&&input.id===id?input:partner&&partner.id===id?partner:null;
}
function pointerBegin(target,clientX,clientY,id){
    if(paused||partner||finger(id))return;
    stopPageGlide();
    const control=target.closest('button');
    if(control&&control.disabled)return;
    if(scrolling(target)&&!control)return;
    const button=control?control.dataset.id:"";
    // Only a down on the visible pad may start a ground run. Remember
    // the role, not the DOM node: the HUD rebuilds on approach and jump.
    const pad=stage.key==="town"&&!!target.closest("#walk-pad");
    if(input&&(stage.key!=="town"||!pairThumbs(input,button,pad)))return;
    if(!routes[stage.key].still&&!gauge.down)gauge.down=performance.now();
    audioReady(stage.key==="cover"?button:"");
    const {x,y}=fieldPoint(clientX,clientY);
    const p={x,y,ox:x,oy:y,px:x,py:y,button,pad,node:control,id,travel:0,
             at:gameTime,downTime:performance.now(),seq:stage.seq,scroll:!!target.closest('[data-scroll]')};
    if(input)partner=p;else input=p;
    if(p.node)p.node.classList.add('pressed');
    const page=display.turn&&scrollPage(target);
    if(page){
        p.page=page;p.scrollStart=page.scrollTop;p.scrolledAt=p.downTime;
        return;
    }
    const route=routes[stage.key];
    if(route.down)route.down(p);
}
function pointerMove(clientX,clientY,id,final=false){
    const p=finger(id);
    if(!p||p.id!==id||p.seq!==stage.seq)return;
    const {x,y}=fieldPoint(clientX,clientY);
    if(final&&x===p.x&&y===p.y)return;
    p.px=p.x;p.py=p.y;
    p.x=x;p.y=y;
    p.travel=max(p.travel,hypot(x-p.ox,y-p.oy));
    if(p.scroll&&p.travel>9)p.handled=true;
    if(p.page){
        if(p.handled){
            const now=performance.now(),dt=max(8,now-p.scrolledAt);
            p.page.scrollTop=p.scrollStart+p.oy-y;
            p.scrollSpeed=clamp((p.py-y)/dt,-2.4,2.4);
            p.scrolledAt=now;
            if(p.node)p.node.classList.remove("pressed");
        }
        return;
    }
    const route=routes[stage.key];
    if(route.move)route.move(p);
}
function forgetFinger(p){
    if(!p)return;
    if(p.detach)p.detach();
    if(p.node)p.node.classList.remove('pressed');
}
function pointerRelease(id,cancel=false){
    const p=finger(id);
    if(!p)return;
    if(p===input)input=partner;
    partner=null;
    forgetFinger(p);
    if(p.seq!==stage.seq)return;
    if(p.page){
        if(!cancel&&p.handled)glidePage(p);
        else if(!cancel&&p.button)runAction(p.button);
        return;
    }
    const route=routes[stage.key];
    if(cancel){if(route.cancel)route.cancel(p);return}
    if(route.up)route.up(p);
    if(!p.handled&&p.seq===stage.seq&&p.button&&p.travel<24)runAction(p.button);
}
function inputCancel(){
    stopPageGlide();
    if(partner)pointerRelease(partner.id,true);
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
// Before Pointer Events, changedTouches stay attached to the *original*
// element. Replacing a jump button while the thumb is down disconnects it
// from the HUD. Listen directly until this exact touch ends or is cancelled.
function legacyTouchStart(event){
    if(paused)return;
    if(!scrolling(event.target)&&event.cancelable)event.preventDefault();
    for(let i=0;i<event.changedTouches.length;i++){
        const point=event.changedTouches[i],id=point.identifier,target=point.target||event.target;
        if(finger(id))continue;
        pointerBegin(target,point.clientX,point.clientY,id);
        const slot=finger(id);
        if(!slot)continue;
        const kinds=["touchmove","touchend","touchcancel"];
        const handle=e=>{
            for(let j=0;j<e.changedTouches.length;j++){
                const t=e.changedTouches[j];
                if(t.identifier!==id)continue;
                if(!scrolling(target)&&e.cancelable)e.preventDefault();
                if(e.type==="touchmove")pointerMove(t.clientX,t.clientY,id);
                else{
                    // WebKit may coalesce the final motion into touchend.
                    if(e.type==="touchend"&&stage.key==="town")pointerMove(t.clientX,t.clientY,id,true);
                    pointerRelease(id,e.type==="touchcancel");
                    noteLift(t.clientX,t.clientY);
                }
                return;
            }
        };
        slot.detach=()=>{
            for(const k of kinds)target.removeEventListener(k,handle);
        };
        for(const k of kinds)target.addEventListener(k,handle,{passive:false});
    }
}
function wire(){
    if(window.PointerEvent){
        play.addEventListener("pointerdown",e=>{
            if(paused||e.button!==0||(!e.isPrimary&&stage.key!=="town"))return;
            if(!scrolling(e.target)){
                e.preventDefault();
                try{play.setPointerCapture(e.pointerId)}catch(ignore){}
            }
            pointerBegin(e.target,e.clientX,e.clientY,e.pointerId);
        });
        play.addEventListener('pointermove',e=>pointerMove(e.clientX,e.clientY,e.pointerId));
        play.addEventListener('pointerup',e=>{
            pointerMove(e.clientX,e.clientY,e.pointerId,true);
            pointerRelease(e.pointerId);
            noteLift(e.clientX,e.clientY);
        });
        play.addEventListener('pointercancel',e=>pointerRelease(e.pointerId,true));
        play.addEventListener('lostpointercapture',e=>pointerRelease(e.pointerId,true));
    }else{
        play.addEventListener("touchstart",legacyTouchStart,{passive:false});
        play.addEventListener("mousedown",e=>pointerBegin(e.target,e.clientX,e.clientY,0));
        window.addEventListener("mousemove",e=>pointerMove(e.clientX,e.clientY,0));
        window.addEventListener("mouseup",()=>pointerRelease(0));
    }
    play.addEventListener('click',e=>{
        const node=e.target.closest('button');
        if(paused||!node||node.disabled||e.detail!==0||repeatsTouch(e))return;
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
                if(key===" ")soar();else if(village.nearest)atSpot(village.nearest);else if(!daybreak)findJob();
            }else if(stage.key==="cover")daybreak?daybreak.open():startLoaf();
            else if(stage.key==="chat")talkNext(stage);
            else if(stage.key==="intro")introDone();
        }
    });
    window.addEventListener('keyup',e=>{delete keys[e.key.toLowerCase()];handleKeys()});
}
