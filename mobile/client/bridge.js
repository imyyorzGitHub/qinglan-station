// All account-specific information stays with the host. No sign-in prompt,
// remote endpoint, browser storage fallback or payment code in the game.
const port={
    api:null,version:0,available:false,ready:false,error:"",writing:false,
    reading:"",elapsed:0,key:"windbell.harbour.v1",next:null,confirmed:"",sent:null,revision:0,
    rect:null,layoutId:0,store:false,warning:"",lastBuzz:-10000
};
function buildOf(options){
    const env=options&&options.miniToolEnv,v=env&&env.buildVersion;
    if((typeof v!=='number'&&typeof v!=='string')||!(/^[1-9]\d{6,}$/).test(String(v)))return 0;
    return Number.isSafeInteger(Number(v))?floor(Number(v)/1000):0;
}
function bounded(task,ms){
    return new Promise((resolve,reject)=>{
        const timer=setTimeout(()=>reject(Error('容器没有回应')),ms);
        Promise.resolve(task).then(x=>{clearTimeout(timer);resolve(x)},
                                   e=>{clearTimeout(timer);reject(e)});
    });
}
function supported(minimum,method){
    return port.version>=minimum&&!!port.api&&typeof port.api[method]==="function";
}
async function connectPort(){
    const host=window.xhs;
    try{
        port.api=host&&host.miniTool;
        let version=buildOf(host&&host.launchOptions);
        if(!version&&port.api&&typeof port.api.getLaunchOptions==="function"){
            version=buildOf(await bounded(port.api.getLaunchOptions(),1200));
        }
        port.version=version;
    }catch(ignore){port.version=0}
    port.available=supported(9460,"getStorage")&&supported(9460,"setStorage");
    const layout=measurePort();
    if(port.available){
        const started=performance.now();
        try{
            port.reading="request";
            const stored=await bounded(port.api.getStorage({key:port.key}),2600);
            port.reading="format";
            if(!stored||!Object.prototype.hasOwnProperty.call(stored,"data")||
              (stored.errMsg&&stored.errMsg!=="getStorage:ok"))throw Error("读取失败");
            if(stored.data!==null&&stored.data!==""){
                if(typeof stored.data!=="string")throw Error('存档格式有误');
                port.reading="decode";
                const previous=loadDiary(JSON.parse(stored.data));
                book=previous;
                port.confirmed=stored.data;
            }
            port.store=true;port.reading="ready";
        }catch(ignore){
            if(ignore&&ignore.message==="容器没有回应")port.reading="timeout";
            port.error="没能读到之前的手记。旧进度会保留，这次先临时游玩。";
            port.store=false;
        }
        port.elapsed=round(performance.now()-started);
    }
    await layout;
    port.ready=true;
}
async function measurePort(){
    if(!supported(9490,'getWindowInfo'))return;
    const seq=++port.layoutId;
    try{
        const info=await bounded(port.api.getWindowInfo(),1300);
        if(!info||seq!==port.layoutId)return;
        port.rect=info;
        margins();
    }catch(ignore){/* Keep the CSS insets and reserve the menu strip. */}
}
function margins(){
    const info=port.rect||{},safe=info.safeArea||{},hot=info.gestureArea||{};
    const top0=view.top,left0=view.left,bottom0=view.bottom,right0=view.right;
    const frame=getComputedStyle($("safe"));
    const valid=n=>Number.isFinite(n)?n:0;
    const left=n=>max(0,valid(n));
    const right=(v,n)=>valid(n)>0?max(0,v-n):0;
    const tops=info.menuButtons||{},cap=tops.capsule;
    const present=r=>r&&r.width>0&&r.height>0&&Number.isFinite(r.bottom);
    const buttons=present(cap)?[cap]:[tops.back,tops.me,tops.share].filter(present);
    const y=buttons.reduce((v,r)=>max(v,r.bottom),0);
    // CSS insets and the host menu may describe the same cutout. Use the
    // greatest obstruction on each edge, never add the status bar twice.
    const css=edge=>valid(parseFloat(frame.getPropertyValue("--safe-area-inset-"+edge)));
    // WindowInfo, env() and the simulator use physical WebView coordinates.
    // Resolve obstructions there first, then permute edges for the player.
    const w=display.width,h=display.height;
    const cutout=max(css("top"),parseFloat(frame.paddingTop)||0,left(safe.top));
    const fallback=window.xhs&&!buttons.length?(w>h?39:display.turn?max(56,cutout+42):56):0;
    const top=ceil(clamp(max(cutout,y,fallback),0,h*.34));
    const leftEdge=ceil(clamp(max(css("left"),parseFloat(frame.paddingLeft)||0,left(safe.left),left(hot.right)),0,w*.22));
    const rightEdge=ceil(clamp(max(css("right"),parseFloat(frame.paddingRight)||0,right(w,safe.right)),0,w*.22));
    const bottom=ceil(clamp(max(css("bottom"),parseFloat(frame.paddingBottom)||0,right(h,safe.bottom)),0,h*.28));
    const edges=[top,rightEdge,bottom,leftEdge];
    const first=(4+display.turn)%4;
    view.top=edges[first];view.right=edges[(first+1)%4];
    view.bottom=edges[(first+2)%4];view.left=edges[(first+3)%4];
    const root=document.documentElement;
    for(const edge of ['top','left','right','bottom']){
        root.style.setProperty('--'+edge,view[edge]+'px');
    }
    root.classList.toggle("horizon",view.land);
    const usableWidth=view.w-view.left-view.right,usableHeight=view.h-view.top-view.bottom;
    root.style.setProperty('--brand-size',min(usableWidth*.071,usableHeight*.161,85).toFixed(2)+'px');
    fieldMargins(usableWidth,usableHeight,root);
    if(artReady&&(top0!==view.top||left0!==view.left||right0!==view.right||bottom0!==view.bottom))touchUp();
}
function fieldMargins(w,h,root){
    view.columns=view.land&&h<540;
    // Keep a usable number pad even on split-screen phones. The camera
    // uses the same measure as CSS so controls cannot cover a dial.
    view.desk=round(clamp(w*.51,207,406));
    view.space=w-view.desk-11;
    root.style.setProperty("--desk",view.desk+"px");
    root.classList.toggle("columns",view.columns);
    // A menu at just one end can shrink one of the two columns by
    // much more than half the total inset. Fit the narrower column.
    view.compact=view.land&&w-abs(view.left-view.right)<522;
    root.classList.toggle("compact",view.compact);
    root.classList.toggle("shallow",view.land&&h<300);
    view.low=!view.land&&h<610;
    view.shortest=view.low&&h<421;
    root.classList.toggle("low",view.low);
    root.classList.toggle("shortest",view.shortest);
    root.classList.toggle("short",view.h-view.top-view.bottom<540);
    root.classList.toggle("tight",view.w-view.left-view.right<352);
    root.style.setProperty('--unit',clamp(min((view.w-view.left-view.right)/390,(view.h-view.bottom-view.top)/741),.79,1.32).toFixed(3));
}
function storageHelp(){
    if(daypass.home)return "一日票不存进度。轻点「换一站」就能换一张，再从票亭回到封面。";
    return port.error||port.warning||(!port.store?"这里没能连接小红书存档。本次可以完整游玩，关闭页面后进度会清空。":"进度保存在小红书提供的本地空间。清理缓存或更换设备可能丢失手记。");
}
function syncIcon(){
    const node=$('save-state');
    if(node)node.textContent=saveLabel();
    const line=$('save-line');
    if(line)line.textContent=storageHelp();
}
function saveLabel(){
    if(daypass.home)return '正在试乘';
    if(port.error)return '旧手记已保护';
    if(!port.store)return '本次临时游玩';
    if(port.warning)return '暂未存好';
    if(port.writing||port.next!==null)return '正在存手记';
    return port.confirmed?"手记已保存":"自动存手记";
}
function checkpoint(){
    if(daypass.home)return;
    if(!port.store||!port.ready)return;
    const snapshot=JSON.stringify(book);
    if(snapshot===port.confirmed&&port.next===null&&!port.writing)return;
    if(port.writing){
        // The player can return to the very snapshot in flight. Forget an
        // older queued change, but never start a competing write.
        port.next=snapshot===port.sent?null:snapshot;
        return;
    }
    port.next=snapshot;
    port.warning="";
    drain();
}
async function drain(){
    if(port.writing||!port.store||port.next===null)return;
    port.writing=true;syncIcon();
    try{
        while(port.next!==null){
            const raw=port.sent=port.next;
            port.next=null;
            let ack;
            const lag=setTimeout(()=>{
                port.warning="小红书还没确认写入，请稍等片刻再离开。";
                syncIcon();
            },3600);
            try{
                // One writer. A slow write must never race a newer capture.
                ack=await port.api.setStorage({key:port.key,data:raw});
            }catch(ignore){}
            clearTimeout(lag);
            if(!ack||ack.errMsg!=="setStorage:ok"){
                if(port.next===null)port.next=raw;
                port.warning="手记还没确认保存。请在离开前点「记一笔」重试。";
                if(!document.hidden)toast("暂未记下进度，请在手记里重试","book",4.36);
                break;
            }
            port.confirmed=raw;port.warning='';port.revision++;
        }
    }finally{
        port.sent=null;
        port.writing=false;
        syncIcon();
    }
}
function haptic(type="light"){
    if(!book.haptics||!supported(9500,'vibrateShort')||performance.now()-port.lastBuzz<116)return;
    port.lastBuzz=performance.now();
    try{Promise.resolve(port.api.vibrateShort({type})).catch(()=>{});}catch(ignore){}
}
