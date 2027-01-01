// Chapter 2. Four independent hooks, one shared safe load. The crane
// animates the transaction but is not its clock. Releasing or cancelling
// a drag can never leave half the transaction written to storage.
function deckSpace(night=false){
    const {w,h,l,t}=safeFrame();
    const wide=w>=352&&w>h*1.18;
    const side=wide?clamp(round(w*.37),w<415?166:w<495?188:w<600?213:247,312):0;
    const thin=wide?h<361||side<=250:w<365||h<580,small=h<455;
    const gap=thin?5:9,bar=thin?43:51;
    // The brass console is physical. Reserve space before fitting the scene.
    const foot=wide?0:thin?(night?181:176):night?clamp(h*.34,229,257):clamp(h*.336,209,231);
    const body=wide?areaCSS(l+w-side+1,t+gap,side-gap-1,h-2*gap):
        areaCSS(l+(w-min(w,554))/2+gap,t+h-foot,min(w,554)-gap*2,foot-gap);
    const head=areaCSS(l+gap,t+gap,w-side-gap*2,bar-gap);
    const width=w-side,height=h-foot-bar-gap;
    const scene={width,height,left:l,top:t+bar,x:l+width*.5,y:t+bar+height*.5};
    return {wide,small,thin,side,bar,foot,scene,body,head,gap,skin:(wide?" across":" stacked")+
        (small?" pocket":"")+(thin?" miniature":"")+(h<306?" letterbox":"")+
        (width<270?" stub":"")+(wide&&side<238?" narrow":"")};
}
function harbourNav(d,night=false){
    return '<nav class="trip-strip" style="'+d.head+'">'+
        shoreButton("wander","小镇","map","teal")+'<i></i>'+
        shoreButton("foldbook","手账","book","teal")+rotateButton()+'</nav>';
}
function billHeight(b){
    return b.width<300||b.height<270?6:b.height>312?72:45;
}
function windsTitle(d){
    const w=d.scene.width,h=d.scene.height;
    if(billHeight(d.scene)===6)return "";
    return '<div class="canvas-bid" style="'+areaCSS(d.scene.left,d.scene.top+8,w,52)+'">'+
        keyButton("conditions",icon("whale")+"　灯鲸首航 · 谁家挂旗？","","marquee")+
        (h>312?'<span>替港里多挣运费，赢一晚的空中邮局</span>':"")+'</div>';
}
function priceBoard(v){
    const a=v.port,b=v.flags===3;
    const label=keyButton("scope-0",'<span>镇上</span><small>派 3　卷 2</small>',"flag","quay-flag"+(a?"":" chosen"));
    const other=keyButton("scope-1",'<span>外岛</span><small>'+(b?'派 5　卷 2':'看收货旗')+'</small>',b?"flag":"compass","quay-flag"+(a?" chosen":""));
    return '<div class="quay-flags">'+label+other+'</div>';
}
function loadCrate(k,v){
    const rate=freightRates[v.port][2-k];
    return keyButton("lift-"+k,'<span>'+(k===2?'杏派匣':'甜卷匣')+'　<b>'+rate+' 枚</b><small>用 1 钩　重 '+k+' 格</small></span>',
        k===2?"pie":"roll","lift-case "+(k===2?"rouge":"peacock"));
}
function berthDots(n,total){
    let x="";
    for(let i=0;i<total;i++)x+='<i'+(i<n?' class="filled"':'')+'></i>';
    return x;
}
function cargoHtml(s){
    const v=book.voyage,d=deckSpace(),c=quoteFreight(v);
    const ship=d.scene,clamped=ship.height<264;
    const top=ship.top+billHeight(ship);
    const flags=areaCSS(ship.left+7,top,ship.width-14,clamped?41:51);
    const used=!c.hooks&&c.load?"钩满":"钩";
    const bars='<div class="dock-gauges"><span>'+icon("hook")+(4-c.hooks)+'/4 '+used+'</span>'+
        '<div class="dock-ticks">'+berthDots(6-c.load,6)+'</div><span>重 '+(6-c.load)+'/6</span></div>';
    const bidTitle=d.wide&&d.side<248?'戏班出':(v.previous.length?'再争首航':'抢首航')+' · 戏班先出';
    const receipt='<section class="port-console cargo-console" style="'+d.body+'">'+
        '<div class="terminal-top">'+keyButton("conditions",'<b>'+bidTitle+'</b> <strong>14</strong>',"whale","rival")+
        '<div class="bid-cash"><small>我方</small><b id="dock-cash">'+c.freight+'</b>枚</div></div>'+bars+
        '<div class="lift-controls">'+loadCrate(2,v)+loadCrate(1,v)+'</div>'+
        '<div class="trip-keys">'+shoreIcon("undo-load","撤销上次调货","again","light-dot"+(v.undo.length?"":" dim"))+
        shoreButton("pin-bid","留单","pin","")+shoreButton("bid-now","交单","flag","jade")+'</div></section>';
    const guide=s.note||(v.previous.length?(v.previous.length===1?'上回把舱让给了戏班':"上回运费 "+manifest(...v.previous).freight+" 枚 · "+portsOfCall[v.previous[2]]) :
        !v.undo.length?"沿用了昨晚的搭配 · 点匣卸货，拖新匣登船":"点货匣卸下 · 拖新匣上船");
    const hookButtons=v.boxes.map((k,i)=>keyButton("hold-"+i,"","","fixed-point hold-point",
        'id="hold-'+i+'" aria-label="第'+(i+1)+'钩，'+(k?(k===2?'杏派':'甜卷')+'匣，点按卸下':'空钩')+'"')).join("");
    const y=ship.top+ship.height-(clamped?25:36);
    return '<div class="at-port'+d.skin+'">'+harbourNav(d)+windsTitle(d)+
        '<div class="flag-window'+(clamped?' tiny':'')+'" style="'+flags+'">'+priceBoard(v)+'</div>'+
        hookButtons+'<div class="case-label" style="'+areaCSS(ship.left+5,y,ship.width-10,30)+'"><span id="lift-note">'+guide+'</span></div>'+
        receipt+'</div>';
}
function freightWindow(s){
    for(let i=0;i<4;i++){
        const el=$("hold-"+i),pos=s.hooks[i];
        if(!el)continue;
        el.classList.toggle("marked",s.over===i&&s.drag>0);
        el.classList.toggle("over-load",s.over===i&&s.fails);
        const size=min(clamp(s.unit*.9,39,109),abs(s.hooks[3].x-s.hooks[0].x)/3-1.5);
        el.style.width=round(size)+"px";el.style.height=round(size*.92)+"px";
        positionTag(el,pos,true);
    }
}
function firstNightOffer(){
    return '<p>戏班先出 <b>14 枚</b> 包舱，平手也归他们。谁替港里挣的运费多，今晚灯鲸就替谁送信。</p>'+
        '<p class="minor">港仓供货。四只钩，限重六格，只送一处。'+
        (book.dawn.order?'昨晚的船餐已经结清。':'')+'这次只比运费。</p>';
}
// Price both loads at BOTH flags. Do not smuggle last night's set-meal
// premium into either column. The other flag has to have been seen first.
function freightMirror(v,c){
    if(v.flags!==3)return "";
    const d=balanceDay();
    const old=manifest(d.x,d.y,v.port);
    if(d.x===c.pies&&d.y===c.rolls)return "";
    const row=(label,a)=>'<span>'+label+'　'+a.pies+' 派 '+a.rolls+' 卷</span>'+
        [0,1].map(i=>'<b class="'+(i===v.port?'present-price':'')+'">'+
            manifest(a.pies,a.rolls,i).freight+' 枚</b>').join("");
    const diff=i=>manifest(c.pies,c.rolls,i).freight-manifest(d.x,d.y,i).freight;
    const reason=diff(0)*diff(1)<0?"换了面收货旗，两张货单就换了高下。":
        c.wins?"就差这一钩。它空着，怎么反倒赢了？":"换旗不换货。你想把哪张单子挂在哪一面旗下？";
    return '<div class="price-mirror"><span>同一条船</span><b>镇上</b><b>外岛</b>'+
        row("原样",old)+row("现在",c)+'</div><p class="minor">'+reason+'</p>';
}
function freightChoice(){
    const v=book.voyage,c=quoteFreight(v);
    const offer=c.wins&&!bidCertified(v)?
        '<p class="minor">陶叔掏出铜罗盘。“派匣值几枚，两种满载的装法才能打平？用手账算给我看，它就归你。”</p>':"";
    return dayBox("哪家挂旗？",'<div class="shipment"><b>'+portsOfCall[v.port]+'票　'+c.pies+' 派匣　'+c.rolls+' 卷匣</b><strong>'+c.freight+' 枚</strong></div>'+freightMirror(v,c)+firstNightOffer()+offer,
        shoreButton("leave","再看看","","light")+shoreButton("give","让舱","","brick")+
        shoreButton("stamp-bid","投我的单","flag","jade",c.pies+c.rolls?"":"disabled"),429,"bid-review");
}
function billOfLading(s){
    const v=book.voyage,c=quoteFreight(v);
    let why;
    if(v.previous.length===1)why="你把舱让给了戏班。今夜飞过每扇窗的，是顾先生的新戏单。";
    else if(c.freight===troupeBid)why="两张货单都是十四枚。戏班先来，照规矩，首航的旗归他们。";
    else why="你的货单能替港里挣 "+c.freight+" 枚。戏班愿付十四枚，灯鲸今晚会载着他们的戏单出发。";
    return '<div class="after-bid"><header><small>栈桥揭榜</small><h2>挂起了戏班的旗</h2></header>'+
        '<div><p>'+why+'</p><small>小满把没送出的请柬，仔细地折了起来。</small>'+
        '<footer>'+shoreButton("foldbook","运筹手账","book","teal")+shoreButton("revise","回到投标前","again","amber")+'</footer></div></div>';
}
function craneTable(r,t,dt,s){
    const d=deckSpace(),b=d.scene;
    const title=billHeight(b);
    const edge=b.height<264?41:51;
    const h=max(52,b.height-title-edge-27);
    const small=b.height<212;
    const place={x:b.x,y:b.top+title+edge+h*(small?.381:.497),width:b.width,height:h};
    // Keep the physical post, gilded clamp and all four unloading targets
    // inside the unobstructed part of either orientation.
    const fit=min(place.width/5.118,max(37.5,place.height/(small?2.241:2.689)));
    frameAt(3.212,1.117,21.682,3.1416,.347,7.938,fit,place);
    country(r,t,{x:3.212,y:.052,z:21.682},true,.149);
    const base=trs(3.212,.067,21.682,Math.PI);
    r.prop("FreightPier",base);
    const v=book.voyage;
    const hooks=s.hooks=[];
    s.unit=fit;
    if(s.age>.19&&!s.gull){playCue("gull",.411);s.gull=true}
    const tau=s.last===undefined?1:clamp((s.age-s.last)/(book.calm?.155:.637));
    let hookX=s.holdX===undefined?1.5:s.holdX;
    let hookY=1.44,crateX=0,crateY=.158,theta=0;
    if(tau<1&&s.move){
        const f=s.move.removed?1-tau:tau;
        crateX=lerp(s.move.source,s.move.at-1.5,ramp(0,.62,f));
        crateY+=.566*(1-ramp(.46,.93,f));
        theta=book.calm?0:.104*sin(tau*Math.PI*2);
        hookX=crateX;
        hookY=crateY+(s.move.kind===2?.865:.654)+.321*ramp(.82,1.,f);
    }
    const grabbed=s.drag&&s.drag>0;
    if(grabbed){hookX=s.preview;hookY=1.575}
    const hook=product(base,trs(hookX,2.043,.005));
    r.prop("CraneHead",hook);
    r.prop("HoistLine",product(base,trs(hookX,hookY+.25,.005,0,1,0,0,max(.02,1.794-hookY),1)));
    r.prop("CraneClaw",product(base,trs(hookX,hookY,.005,0,1,0,theta)));
    const display=(kind,x,y,tilt=0)=>{
        const u=product(base,trs(x,y,0,0,1,0,tilt));
        r.prop(kind===2?"TartCrate":"RollCrate",u);
        r.disc(product(base,trs(x,.169,0,0,.679)),[.172,.082,.033,clamp(.53-y*.42,.04,.43)]);
    };
    for(let i=0;i<4;i++){
        const k=v.boxes[i];
        hooks.push(projectM(base,i-1.5,k?.534:.287,.148));
        if(k&&!(tau<1&&s.move&&!s.move.removed&&i===s.move.at)&&!(grabbed&&s.from===i))
            display(k,i-1.5,.165);
    }
    if(grabbed)display(s.drag,hookX,hookY-(s.drag===2?.865:.654),.05);
    else if(tau<1&&s.move)display(s.move.kind,crateX,crateY,theta);
    if(place.width>fit*6.67){
        const x=5.152;
        showActor(r,"man",x,.058,20.576,3.947,dt,{action:"listen",joy:.38,turn:.14,tilt:-.109});
    }
    if(!s.ping&&tau>.8&&s.move&&!s.move.removed){s.ping=true;playCue("land",.416)}
}
function deckNote(s,message,refusal=false){
    s.note=message;
    if(refusal){playCue("jam",.531);haptic()}
    touchUp();
}
function shiftCargo(s,i,k,sound=true){
    const v=book.voyage;
    if(i<0||i>3||v.page!=="cargo")return;
    const a=v.boxes.slice(),old=a[i],prior=quoteFreight(v);
    if(old===k){deckNote(s,k?"这一钩已经是这种货。":"这只钩空着。",true);return}
    a[i]=k;
    const c=cargoTotals(a,v.port);
    if(!c.possible){
        deckNote(s,"超重 "+(-c.load)+" 格 · 吊钩撑得住，船吃不住",true);return;
    }
    v.undo.push(v.boxes.slice());if(v.undo.length>20)v.undo.shift();v.boxes=a;
    const cost=c.freight-prior.freight;
    s.holdX=i-1.5;s.last=s.age;s.ping=false;
    s.move={at:i,kind:k||old,removed:!k,source:(k||old)===2?-2.38:2.38};
    const message=cost>0?"运费 +"+cost+" 枚":"运费 −"+(-cost)+" 枚";
    const left=c.load===0?" · 载重到顶":!c.hooks?" · 吊钩用完":" · 还空 "+c.hooks+" 钩";
    const same=v.comparisons.find(q=>q[0]!==c.pies&&2*q[0]+q[1]===6-c.load);
    if(same){
        const last=manifest(same[0],same[1],v.port);
        const delta=c.freight-last.freight;
        deckNote(s,"同重换货 · 比 "+same[0]+" 派 "+same[1]+" 卷"+(delta>0?"多":"少")+abs(delta)+" 枚");
    }else deckNote(s,message+left);
    checkpoint();if(sound){playCue("pulley",.677,1.025-c.load*.033);haptic()}
}
function proposeLoad(s,k){
    const i=book.voyage.boxes.indexOf(0);
    if(i<0){deckNote(s,"四只钩都在用 · 点货匣能卸下来",true);return}
    shiftCargo(s,i,k);
}
function unload(s){
    const v=book.voyage;
    if(!v.undo.length){deckNote(s,"这就是最初的货单。");return}
    v.boxes=v.undo.pop();s.move=null;playCue("unhook",.622);
    checkpoint();deckNote(s,"撤回一步 · 运费 "+quoteFreight(v).freight+" 枚");
}
function startLift(p){
    if(!/^(hold-[0-3]|lift-[12])$/.test(p.button))return;
    p.slot=p.button.startsWith("hold-")?+p.button.slice(-1):-1;
    p.kind=p.slot<0?+p.button.slice(-1):book.voyage.boxes[p.slot];
}
function movingLift(p){
    if(p.travel<7||p.slot===undefined||!p.kind)return;
    const s=stage;p.handled=true;
    s.from=p.slot;s.drag=p.kind;
    s.preview=clamp((p.x-s.hooks[0].x)/max(1,s.hooks[3].x-s.hooks[0].x)*3-1.5,-1.723,1.723);
    const j=hitProjected(s.hooks,p,max(46,s.unit*.898));
    if(s.over===j&&s.estimate)return;
    s.over=j;s.estimate=true;
    const v=book.voyage,plan=v.boxes.slice();
    let action;
    if(p.slot>=0){
        if(j<0){action="卸下";plan[p.slot]=0}
        else action=j===p.slot?"放回":"换位";
    }else if(j>=0){
        action=plan[j]?"换成":"装上";
        plan[j]=p.kind;
    }
    const next=cargoTotals(plan,v.port);
    s.fails=!next.possible;
    const hint=s.fails?"会超重 "+(-next.load)+" 格 · 船吃不住":
        !action?"把货匣拖到吊钩下面":action+(p.slot<0?(p.kind===2?"杏派":"甜卷"):"")+
        " · 重 "+(6-next.load)+"/6 · 运费 "+next.freight+" 枚";
    setText("lift-note",hint);
    $("lift-note").classList.toggle("over-load",s.fails);
    const cash=$("dock-cash");
    if(cash){
        cash.textContent=s.fails?"—":String(next.freight);
        cash.classList.toggle("trial-cash",!!action);
    }
    if(j>=0){playCue(s.fails?"jam":"peg",.277,1.03+j*.134);haptic()}
}
function dropLift(p){
    const s=stage;
    if(!p.handled||!s.drag)return;
    if(p.slot>=0){
        if(s.over<0)shiftCargo(s,p.slot,0);
        else if(s.over!==p.slot){
            const v=book.voyage,a=v.boxes.slice();
            a[p.slot]=a[s.over];a[s.over]=p.kind;
            v.undo.push(v.boxes.slice());if(v.undo.length>20)v.undo.shift();v.boxes=a;
            checkpoint();deckNote(s,"货位对调，运费没变。");
        }
    }else if(s.over>=0)shiftCargo(s,s.over,p.kind);
    clearLift();
}
function clearLift(){
    stage.drag=0;stage.over=-1;stage.fails=false;stage.estimate=false;
    touchUp();
}
function actFreight(id){
    const v=book.voyage,s=stage;
    if(/^lift-[12]$/.test(id))proposeLoad(s,+id.slice(-1));
    if(/^hold-[0-3]$/.test(id)){
        const i=+id.slice(-1);
        if(!v.boxes[i])deckNote(s,"点下方的货匣装船，也可以直接拖过来。");
        else shiftCargo(s,i,0);
    }
    if(id==="undo-load")unload(s);
    if(id==="pin-bid"){
        const a=quoteFreight(v);
        if(!a.pies&&!a.rolls){deckNote(s,"先有货，才能留货单。");return}
        keepBid(v);checkpoint();playCue("stamp",.773);
        deckNote(s,"已留单 · "+a.freight+" 枚　手账里能比价");
    }
    if(id==="bid-now"||id==="conditions")setStage("bidcheck");
    if(id==="scope-0"||id==="scope-1")setStage("glass",{target:+id.slice(-1)});
    if(id==="foldbook")openLogbook("cargo");
    if(id==="wander")wanderPort();
}
routes.cargo={
    enter(s){
        s.holdX=-.51;s.over=-1;
        cue("bunting","harbor",.305);if(s.whistle)playCue("whistle",.616);
    },
    html:cargoHtml,frame:craneTable,hud:freightWindow,action:actFreight,
    down:startLift,move:movingLift,up:dropLift,cancel:clearLift
};
routes.bidcheck={
    still:true,html:freightChoice,frame:craneTable,
    action(id){
        if(id==="leave")setStage("cargo");
        else if(id==="give"||id==="stamp-bid")settleBid(id==="give");
    }
};

// A real horizon. Moving the field glass changes what can be read. Taking
// a flag only switches the customer, never the contents of the hold.
function signalQuote(c,w,h,i){
    c.fillStyle=i?"#a83526":"#14605b";c.fillRect(0,0,w,h);
    c.fillStyle="#fff2ca";c.textAlign="center";c.textBaseline="middle";
    c.font="bold 76px sans-serif";c.fillText(portsOfCall[i]+"　收货",w/2,78);
    c.fillStyle="#ffdc74";c.fillRect(25,141,w-50,4);
    c.font="bold 74px sans-serif";
    c.fillText("杏派  "+freightRates[i][0]+" 枚",w/2,210);
    c.fillStyle="#fff1ce";c.fillText("甜卷  2 枚",w/2,319);
}
function glassView(r,t,dt,s){
    const {w,h,l,t:top}=safeFrame();
    const height=max(85,h-(h<335?117:162));
    const cy=top+(h<335?39:49)+height*.5;
    const fit=min(w/5.429,height/4.923);
    const f=book.calm?s.target:s.grip?s.pan:lerp(s.pan,s.target,follow(9.22,dt));
    s.pan=f;
    const fx=(f-.5)*10;
    frameAt(fx,1.33,0,0,.048,10.513,fit,{x:l+w*.5,y:cy});
    r.start(t,.092,0);r.backdrop();vista(r,t);
    birds(r,t,true);
    for(let i=0;i<2;i++){
        const x=(i-.5)*10,u=sin(t*1.616+i*1.75),turn=-.336+.054*sin(.7*t);
        const m=trs(x,-.352+.086*u,0,turn,.895,0,.049*u);
        r.prop(i?"Yacht":"Skiff",m);
        const card=trs(x,.15+.086*u,.813,.084,1.858,.02,.041*u);
        r.prop("Mooring",card);
        ink(r,"manifest-"+i,product(card,trs(0,.79,.123,0,.336,0,0,.262)),512,384,(c,w,h)=>signalQuote(c,w,h,i));
        if(i===1)bannerAt(r,t,trs(x+.75,.261,0,0,1.412));
    }
    if(f>.871&&book.voyage.flags!==3){book.voyage.flags=3;checkpoint();playCue("clipper",.546)}
}
function glassHtml(s){
    const d=deckSpace(),v=book.voyage,b=s.target,n=cargoTotals(v.boxes,b);
    const other=1-b;
    const diff=n.freight-quoteFreight(v).freight;
    const caption=b===v.port?"正在用这张票":(diff?"换票"+(diff>0?"多":"少")+abs(diff)+" 枚":"换票也一样多");
    return '<div class="glass-vignette'+d.skin+'"></div><div class="sea-glass'+d.skin+'"><header>'+
        shoreIcon("leave","放下望远镜","back")+'<b>左右滑动看旗</b>'+rotateButton()+'</header>'+
        '<footer><span>这批货　'+n.freight+' 枚　·　'+caption+'</span><div>'+
        shoreButton("other","看"+portsOfCall[other],"compass","teal")+
        shoreButton("choose",b===v.port?'沿用'+portsOfCall[b]:'换成'+portsOfCall[b],"flag","amber")+'</div></footer></div>';
}
routes.glass={
    enter(s){s.pan=book.calm?s.target:.5+(s.target-.5)*.33;playCue("unhook",.694)},
    frame:glassView,html:glassHtml,
    down(p){if(!p.button){p.start=stage.pan;stage.grip=true}},
    move(p){
        if(p.button||p.travel<6)return;
        p.handled=true;
        const s=stage;
        s.pan=clamp(p.start+(p.ox-p.x)/min(256,view.w*.497));
        const i=round(s.pan);
        if(s.target!==i){s.target=i;touchUp()}
    },
    up(p){stage.grip=false},
    cancel(){stage.grip=false},
    action(id){
        const s=stage,v=book.voyage;
        if(id==="other"){s.target=1-s.target;playCue("fold",.632);touchUp()}
        else if(id==="choose"||id==="leave"){
            if(id==="choose"){
                v.port=s.target;if(v.port)v.flags=3;
                playCue("latch",.85);haptic();checkpoint();
            }
            setStage("cargo");
        }
    }
};
function theatreFlag(r,t,dt,s){
    const c=centreScreen(65,view.land?112:186,.5,.442);
    frameAt(3.2,2.391,21.612,3.134,.085,9.235,
        min(c.width/6.32,c.height/5.36),c);
    country(r,t,{x:3.2,y:.058,z:21.612},true,.96);
    const m=trs(3.344,2.856+.121*sin(t),23.418,1.811,.397,.051,-.083);
    lanternBody(r,t,m,t,60,1,0);
    const spot=point(m,-.396,2.579,2.014);
    showActor(r,"gu",spot[0],spot[1]-.377,spot[2],3.696,dt,
        {action:"seated",noShadow:true,size:.74,turn:.29,joy:.782});
    const girl=showActor(r,"man",3.723,.052,21.19,4.336,dt,
        {action:"hold",tilt:.166,worry:.737});
    r.prop("FoldMail",product(parcel(girl),trs(0,.057,0,.085,1.23)));
    kitten(r,2.906,.056,21.18,2.423,0,.08);
    for(let i=0;i<7;i++){
        const b=mod(.28*t+i*.16,1);
        r.prop("PlaybillLo",trs(1.156+4.128*b,3.974-3.712*b,19.87+sin(i),t+i,1.207,.612+.721*sin(t*2.51+i),t*2+i));
    }
}
routes.lostbid={
    enter(){cue("evening","harbor",.257);playCue("fluted",.544)},
    html:billOfLading,frame:theatreFlag,
    action(id){
        if(id==="revise"){playCue("fold",.771);voyageTurn("cargo")}
        else if(id==="foldbook")openLogbook("lostbid");
    }
};
