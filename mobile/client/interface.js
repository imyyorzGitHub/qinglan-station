let toastEnd=0,toastTime=0,shakeEnd=0,uiVersion=0;
const banner=$("toast"),shower=$("petals");
function toast(text,mark='',length=2.38){
    banner.innerHTML=(mark?icon(mark):"")+escapeText(text);
    banner.classList.add("lit");
    toastEnd=gameTime+length;
    toastTime=performance.now()+length*1000;
    if(artReady)startClock();
}
function hideToast(){
    if(!toastEnd)return;
    banner.classList.remove("lit");
    toastEnd=0;
}
function scatter(x,y,large=false){
    if(book.calm)return;
    const n=large?21:8;
    for(let i=0;i<n;i++){
        const petal=document.createElement('i');
        const a=TAU*i/n+Math.random()*.25,d=(large?52:34)*(1+Math.random());
        petal.style.cssText='left:'+x+'px;top:'+y+'px;--dx:'+round(cos(a)*d)+'px;--dy:'+round(-36+sin(a)*d*.69)+'px;--turn:'+round(a*358)+'deg';
        petal.addEventListener('animationend',()=>petal.remove(),{once:true});
        shower.appendChild(petal);
    }
    while(shower.childElementCount>55)shower.removeChild(shower.firstChild);
}
function scatterAt(p,large=false){if(p&&p.depth>0)scatter(p.x,p.y,large)}
function tintCurtain(a){
    const node=$("shade");
    node.style.opacity=a>0?String(a):"0";
}
function hud(){
    const current=routes[stage.key];
    if(changed){
        changed=false;
        panel.className='mode-'+stage.key;
        panel.innerHTML=current.html?current.html(stage):'';
        uiVersion++;
        uiAge=0;
    }
    if(current.hud)current.hud(stage);
    if(toastEnd&&(gameTime>toastEnd||performance.now()>toastTime))hideToast();
}
function positionTag(id,pos,visible=true,clamped=false){
    const node=typeof id==='string'?$(id):id;
    if(!node)return;
    let x=pos.x,y=pos.y;
    if(clamped){
        x=clamp(x,view.left+49,view.w-view.right-49);
        y=clamp(y,view.top+78,view.h-view.bottom-101);
    }else visible=visible&&pos.depth>0&&x>view.left-10&&x<view.w-view.right+10&&y>=view.top&&y<view.h;
    if(!visible){if(node.style.visibility!=='hidden')node.style.visibility='hidden';return}
    if(node.style.visibility!=='visible')node.style.visibility='visible';
    node.style.transform="translate3d("+round(x)+"px,"+round(y)+"px,0) translate(-50%,-50%)";
}
function escapeClass(name){
    return String(name).replace(/[^a-z0-9_-]/gi,'');
}
function setText(id,text){
    const n=$(id);
    if(n&&n.textContent!==String(text))n.textContent=text;
}
function skipButton(name='略过'){
    return keyButton("skip",name,"","skip");
}
function soundButton(){
    return roundButton('sound',book.volume?'sound':'mute',book.volume?'关闭声音':'开启声音','sound-btn');
}
function soundToggle(){
    const on=!book.volume;
    setAudioVolume(on?1:0);if(on)playCue('tinkle',.89);
    checkpoint();touchUp();
}
function buttons(row){
    return row.map(b=>keyButton(b[0],b[1],b[2]||'',b[3]||'small')).join('');
}
function currency(fruit=false){
    const gap=book.home?book.coins+book.spare:book.coins;
    return '<span class="wallet">'+icon('coin')+gap+(fruit?icon('fruit')+count(book.fruit)+'/6':
              !book.home&&book.spare?icon('shell')+book.spare:"")+'</span>';
}
function hudTitle(title,extra='',layout=''){
    return '<div class="toolbar'+(layout?' '+layout:'')+'">'+homeButton()+(daypass.home?ticketMark():'<div class="bar-title">'+title+'</div>')+extra+'</div>';
}

function townHud(){
    const a=village,aim=job(),spot=a.nearest,top=spot&&spot.key===aim[0],moving=a.walking;
    const hint=!book.guide?"":onWheels()?(a.walking?"拖动可接手骑车":a.speed<.1?"点目标带路 · 拖动骑车":"骑车中 · 松手停车"):a.air?(a.fly?"拖动滑翔 · 再按收伞":"长按撑伞 · 滑动转向"):moving?"拖动可接手带路":
         book.steps<5.86?"点地面走路 · 点目标带路":
         book.steps<20?"拖动上方看四周 · 拖动下方跑":
         book.steps<41?"长按跳跃撑起风伞":"";
    const context=spot&&!a.gesture&&!moving?
        action("interact",top?aim[1]:spotNames[spot.key],spot.key==='cat'?'cat':spot.key==='lift'?'wind':spot.key==='shell'?'shell':'go',"context"):"";
    const money=book.coins+book.spare;
    const pending=a.pending;
    const walkingWhere=pending?pending.key===aim[0]?aim[1]:spotNames[pending.key]:"散步";
    const guide=moving?"停一停":aim[1];
    return '<div class="map-wash"></div><div class="board-top">'+
        '<div class="row-status">'+(daypass.home?ticketMark():'<span class="day">'+icon(book.night?'star':'sun')+'第 '+book.day+' 天<span></span>'+fair()[0]+'</span>')+
        (book.story>=3?currency():'')+'</div>'+
        keyButton("goal",'<span><b>'+guide+'</b><small>'+escapeText(moving?'正在前往 · '+walkingWhere:aim[2])+'</small></span>'+icon('go'),moving?"close":"compass","goal")+
        '</div><nav class="menu-top">'+roundButton("chart","map","小镇地图")+
        roundButton("diary","book","店长手记")+(book.home?roundButton("yard","home","整理小院"):"")+'</nav>'+
        '<div id="cursor" class="fixed-point"><span></span></div>'+
        '<div id="waypoint" class="fixed-point"><button type="button" data-id="beacon" aria-label="前往目标"><i>'+icon("pin")+'</i><strong id="toward"></strong></button></div>'+
        '<div class="board-bottom">'+roundButton("focus","compass","转向前方","recenter")+
        '<div class="center-hud">'+context+(hint?'<small class="trick">'+hint+'</small>':'')+'</div>'+
        keyButton("fly",'<span>'+(onWheels()?"下车":a.air?(a.fly?"收伞":"撑伞"):"跳跃")+'</span>',onWheels()?"bike":a.air?"fly":"wind","jump")+
        '</div>';
}
function townPins(){
    const a=village,p=a.walking?a.pending:a.active;
    if(!p||!book.guide||a.gesture){positionTag('waypoint',{x:0,y:0},false)}
    else{
        const at=spotProjection(p);
        const direction=atan2(p.x-a.x,p.z-a.z);
        const screenDir=wrapAngle(direction-a.turn);
        let hide=pair(a,p)<1.06&&a.nearest===p;
        if(at.depth<.54||at.y>=view.h-view.bottom-96){
            let side=sin(screenDir);
            // On a short screen the off-camera hint would float over
            // Grandma's face. Keep the central strip clear when possible.
            if(view.land)side=clamp(side*2.28,-1,1);
            at.x=view.w*(.5+side*.399);
            at.y=view.h-view.bottom-(view.land?112:130);
        }else if(at.depth>19.1){
            at.y=max(at.y,view.top+167);
        }else at.y-=28;
        at.y=max(view.top+136,at.y);
        setText("toward",a.walking?ceil(pair(a,p))+" m":onWheels()&&breakfastJob()?job()[1]:spotNames[p.key]||job()[1]);
        positionTag('waypoint',at,!hide,true);
    }
    const cur=$("cursor");
    if(!cur)return;
    const pad=townFinger("steer");
    if(pad){
        const dx=pad.x-pad.padX,dy=pad.y-pad.padY,d=max(1,hypot(dx,dy));
        const k=min(d,28)/d;
        positionTag(cur,{x:pad.padX,y:pad.padY,depth:1});
        cur.firstChild.style.transform='translate3d('+dx*k+'px,'+dy*k+'px,0)';
    }else cur.style.visibility="hidden";
}
