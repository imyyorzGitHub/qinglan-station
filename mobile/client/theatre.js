// A clockwork play. The oil stop, sail time and the audience ledger
// belong to the model, and never pay real coins to the bakery.
const playStarts=[0,3,0,2,4,0,0,0];
const playEnd=[3,5,Infinity,4,Infinity,3,3,0];
const sceneGoals=["借两分钟灯芯","挂面包旗","装上钟点钉","摘旗拔钉","摇开票铃","收一百文","盖爪印","一起出发"];
function theatreTill(part,paid){
    const n=part<=5?98:99;
    const lower=100*(n+(part>=7&&paid?1:0));
    const upper=part>=7&&!paid?9900:10000;
    return {seats:part>=7?100:n,lower,upper,gap:upper-lower};
}
function visitTheatre(){
    const begin=()=>{note("theatre");checkpoint();setStage("stage")};
    if(noted("theatre")){begin();return}
    dialogue("gu",[
        say("gu","你妈妈小时候，天天跑来摇这出戏。可惜那只灯鲸，一回也没游到岸。","listen"),
        say("man","它要是也在等人回家呢？给我试试看！","cheer"),
        say("gu","慢慢来。手柄往前摇，灯鲸就往前游。往回摇，连海浪都能退回去。","hand")
    ],begin,"garden","看灯影戏");
}
function lanternBody(r,t,m,phase,seats,light=1,angle=0,cabinet=false,miniature=false){
    const elapsed=mod(t,7.96);
    const wink=max(ramp(1.572,1.704,elapsed)*(1-ramp(1.796,2.062,elapsed)),
                   ramp(5.045,5.167,elapsed)*(1-ramp(5.25,5.481,elapsed)));
    const u=r.use("whale"),gl=r.gl;
    gl.uniform4f(u.tide,phase,book.calm?.376:cabinet?.644:1,angle,wink);
    gl.disable(gl.CULL_FACE);
    const charm=miniature&&stage.key==="town";
    r.prop(charm?"StarmakerTiny":miniature||r.low||cabinet?"StarmakerLo":"Starmaker",m,[seats,light,.914,0],"whale");
    gl.enable(gl.CULL_FACE);
}
function beginScene(s,index,take=null){
    const e=book.expeditions;
    s.part=index;s.paid=!!e.pawPaid;
    s.x=take===null?playStarts[index]:take;
    s.high=s.x;s.foot=s.x;s.from=s.age;s.dial=s.dial||0;
    s.till=theatreTill(index,s.paid);
    s.ready=hasPlayed(s);s.nextBell=-1;s.stall=-2;
    s.request=0;s.money=s.till.lower;
    touchUp();
}
function hasPlayed(s){
    if(s.part===2)return s.high>=2;
    if(s.part===4)return s.x===0;
    return s.part===7||s.x===playEnd[s.part];
}
function turnScene(s,delta){
    if(s.part===7||!delta)return;
    const old=s.x,was=s.ready;
    const limit=playEnd[s.part],n=min(9999.9,round((s.x+delta)*10)/10);
    const over=s.part===3&&old>4;
    s.x=over?clamp(n,4,old):clamp(n,0,limit);
    const change=s.x-old;
    if(!change){
        if(s.age-s.stall>.498){playCue("jam",.418);s.stall=s.age}
        return;
    }
    s.high=max(s.high,s.x);s.dial+=change*.5;
    s.ready=hasPlayed(s);
    if(s.ready&&!was){
        playCue(s.part===0?"latch":"chime",.792);
        if(s.part!==0)scatterAt(s.whale);
        haptic("medium");
    }else if(s.age>s.nextBell){
        s.nextBell=s.age+.127;
        playCue("cog"+(1+floor(abs(s.dial*12))%3),.782,.933+.125*mod(s.dial,1));
        haptic();
    }
    touchUp();
}
function nextScene(s){
    if(s.part===7){
        setStage("whaleride");return;
    }
    if(!s.ready){turnScene(s,s.part===4||s.part===3&&s.x>4?-1:1);return}
    const e=book.expeditions;
    const next=s.part+1,x=s.x;
    if(next===7)e.pawPaid=!!s.paid;
    e.shows=max(e.shows||0,next);
    if(next===3)e.pinned=x;
    checkpoint();haptic();
    playCue(next===7?"tidebell":next===6?"paid":next===1?"spark":"clipper",.894);
    beginScene(s,next,next===3?x:null);
}
function stageLine(s){
    const {part:i,x,ready,till}=s;
    const needs=playEnd[i]-x;
    switch(i){
        case 0:return ready?"灯灭了。游回家至少要 5 分钟，油只够 3 分钟。两个条件撞在一起。":"灯鲸游回岸要五分钟。摇一摇手柄，看看灯能亮多久。";
        case 1:return ready?"灯鲸刚靠岸，油也刚好用完。只有第 5 分钟这一种演法。":"灯塔借了两分钟的灯芯。再摇 "+displayDecimal(needs)+" 分钟，送它回家。";
        case 2:return ready?"再摇多久都行，每多一分钟又赚两文。船不开走，收入就没有上限。":"挂着面包旗，每多演一分钟赚两文。先摇两分钟试试。";
        case 3:return ready?"四分钟，八文钱。钟点钉挡住了表针，这回到顶啦。":
            needs<0?"已经过了钟点，往回摇 "+displayDecimal(-needs)+" 分钟。":"到第 4 分钟就要开船，赶在那一刻拿够招牌钱。";
        case 4:return ready?"不加演正好零文。时间没有上限，收入却有。":"空场没了招牌钱，每分钟还得倒贴两文。试着倒转手柄。";
        case 5:return ready?"草帽姑娘举起了一枚亮晶晶的铜钱。让她上船吧。":
            "票价一百文，卖出了 98 张。差的两百文，真的都能收到吗？把小船摇近一点。";
        case 6:return ready?(s.paid?"姑娘替小猫掏钱，最后一扇窗也有了票。":"留给小猫一张免费爪印票？还可以换成姑娘请客。"):
            "还剩一扇窗。摇到小猫跳上船，再挑一张票给它。";
        default:return s.paid?"姑娘多付了一张。上下界合在一起，一万文，一百扇窗都亮了。":
            "免费爪印也能点亮窗。最多只能卖 99 张，正好收了 "+till.upper+" 文。";
    }
}
function stageReadout(s){
    const i=s.part,x=s.x;
    if(i>=5)return s.till.seats+" 扇亮窗　"+s.till.lower+" ≤ 收入 ≤ "+s.till.upper+" 文";
    const mins=displayDecimal(x)+" 分钟";
    if(i<2)return mins+"　灯油 "+displayDecimal(playEnd[i]-x)+" 分钟　离岸 "+displayDecimal(5-x)+" 分钟";
    return mins+"　净收入 "+displayDecimal((i===4?-2:2)*x)+" 文"+(i===3?"　限时 4 分钟":"");
}
function shadowHTML(s){
    const i=s.part,heading=atlas.reels[i];
    const compact=view.h-view.top-view.bottom<547;
    const title=hudTitle(compact?heading:"灯影剧场",meter((i+1)+" / 8","star"))+
        (compact?"":'<div class="billboard">'+heading+'</div>');
    const line=stageLine(s);
    const left=roundButton("explain","book","翻开戏本");
    const next=action("go",i===6&&s.paid?"她请客":sceneGoals[i],i===7?"fly":i===6?s.paid?"coin":"cat":"go","gold");
    const cue=i<7?roundButton("rew","minus","倒转一分钟")+
        keyButton("turn","摇一分钟","again","small")+roundButton("fwd","plus","向前一分钟"):"";
    const alternate=keyButton("paw",s.paid?"改成爪印":"她来请客",s.paid?"cat":"coin","small");
    let controls=i===7?keyButton("replay","重演","again","small"):i===6&&s.ready?alternate:s.ready&&i===2?keyButton("turn","再摇","again","small"):s.ready?"":cue;
    if(s.ready)controls+=next;
    return title+'<div class="task-fade"></div><section class="stage-board"><div class="act-data">'+stageReadout(s)+'</div>'+
        '<p>'+line+'</p><div class="show-buttons">'+left+controls+'</div></section>';
}
function gearAngle(teeth,x,y,theta){
    const angle=atan2(x-.8048,y-1.043);
    return -((24+teeth)*angle+(teeth-1)*Math.PI-24*theta)/teeth;
}
function showBox(r,t,dt,s){
    const i=s.part,board=i>=5;
    const slot=centreScreen(view.land?77:151,view.land?112:207,.5,view.land?.537:.466);
    if(view.land){
        slot.x=view.left+(view.compact?view.space*.5:slot.width*.291);
        slot.width=view.compact?view.space:slot.width*.563;slot.height=(view.h-view.top-view.bottom)*.802;
        slot.y=lerp(view.top,view.h-view.bottom,.578);
    }
    const px=min(slot.width/2.337,slot.height/1.423);
    const zoom=book.calm?0:board?.094*ramp(0,.864,s.age-s.from):0;
    frameAt(-.024-zoom,1.317,.065,0,.037,4.515,px*(1+zoom),slot);
    const lit=i===0?1-.976*ramp(2.47,3,s.x):i===4?.647:.965;
    r.start(t,.882,.928-.212*lit);r.backdrop();vista(r,t);
    r.prop("Jetty",trs(0,-.006,0,1.57,1));
    r.gl.disable(r.gl.CULL_FACE);
    r.prop("PepperCart",trs());r.prop("WonderShow",trs());
    const theta=s.dial*TAU;
    const key=trs(.8048,1.043,.259,0,1,0,-theta);
    r.prop("TideCog24",key);
    r.prop("TideCog16",trs(.89413,1.222,.259,0,1,0,gearAngle(16,.89413,1.222,theta)));
    r.prop("TideCog17",trs(.71522,1.2274,.259,0,1,0,gearAngle(17,.71522,1.2274,theta)));
    r.prop("Turnkey",product(key,trs(0,0,.027)));
    s.hub=projectM(key,0,0,.027);
    s.handle=projectM(key,0,.108,.112);
    const dial=v=>RAD*(135-clamp(v,0,5)*54);
    r.prop("Minute",trs(.796,1.485,.264,0,1,0,dial(s.x)));
    if(!board&&Number.isFinite(playEnd[i]))r.prop("ClockPeg",trs(.796,1.485,.256,0,1,0,dial(playEnd[i])));
    r.prop("IslandScreen",trs(),[.611+.389*lit,.592+.408*lit,.726+.274*lit,0]);
    for(let j=0;j<3;j++){
        const wave=.043*sin(t*1.976+j*1.417+theta*.37);
        r.prop("Wavetop"+j,trs(-.25+wave,.972-.0183*j+.0036*sin(1.561*t+1.485*j),-.024+j*.077));
        const time=t*.374+j*2.391+theta*.245;
        r.prop("Cumulus"+j,trs(-.551+.414*j+.077*cos(time),1.423+.094*(j%2)-.012*sin(time),-.181+.046*j,0,.796-.163*j));
    }
    const windmill=trs(.381,.944,-.044,0,.896);
    r.prop("Cloudmill",windmill);
    r.prop("Turnstile",product(windmill,trs(0,.192,.111,0,1,0,-theta*.624-.327*t)));
    r.prop("Whitepoint",trs(-.864,.93,.026,0,.894));
    for(let j=0;j<4;j++){
        const a=1.51*j+.441*t+theta*.174;
        r.prop("ReefGull",trs(.31*cos(.77*t+theta*.221)-.26+.087*(j-2),1.466+.024*sin(2.84*a)+j*.019,-.083+.041*sin(a),.412*sin(a),1.046-j*.067,.263*sin(a*3.31),.151*cos(2.568*a)));
    }
    const bx=board?-.531:i<2?-.482+.272*cos(.684*t-.413+theta*.39):-.266+.377*cos(.634+theta*.519);
    const boat=trs(bx,1.034+.012*sin(t*2.617),.119,.131*sin(.991*t),1,0,.055*sin(t*1.81-.63+theta*.413));
    r.prop("BellTender",boat);
    if(i===2||i===3)r.prop("StarPennant",product(boat,trs(-.062,.021,0,.146*sin(t*2.77))));
    for(let j=0;j<3;j++){
        const u=mod(j/3+t*.55,1);
        r.prop("ToyPuff",product(boat,trs(.033+.053*u,.128+.107*u,0,0,.46*sin(u*Math.PI))));
    }
    const x=board?-.188:i>=2?-.167+.105*cos(s.x*1.351):.16-.607*s.x/5;
    const yaw=board?-1.326:i>=2?-1.03+.252*sin(s.x*1.38):-1.137;
    const fish=trs(x,(board?1.29:1.353)+.016*sin(t*1.713)+(board||i<2?0:.038*sin(s.x*1.307)),
        board?.034:-.059,yaw,board?.0738:i<2?.057:.065,.053*sin(1.86*t),.033*sin(1.376*t));
    s.whale=projectM(fish,0,0,0);
    lanternBody(r,t,fish,t*1.56+theta*.181,s.till.seats,lit,0,true);
    if(!board)return;
    for(let j=0;j<2;j++){
        if(j===1&&i<6)continue;
        const u=i>5+j?1:ramp(.128,.904,s.x/3);
        const start=point(boat,-.059,.017,0),end=point(fish,j?.4:-.4,2.579,2.);
        const leap=sin(Math.PI*u);
        const m=trs(lerp(start[0],end[0],u),lerp(start[1],end[1],u)+.187*leap,lerp(start[2],end[2],u)+.083*leap,j?.093+.43*u:.311-.663*u,(j?1.63:1.2)-u*(j?.556:.48),0,-.264*leap);
        r.prop(j?"PocketCat":"PocketGirl",m);
    }
    if(i===6)r.prop("PawFare",trs(.192+.039*cos(t*1.673),1.454+.011*sin(t*3.178),.084,(s.paid?0:Math.PI)+.254*cos(t*2.273),1,.138*cos(t*2.894),.16*sin(t*2.357)));
}


routes.stage={
    enter(s){
        if(s.recover){const stored=s.recover;delete s.recover;Object.assign(s,stored,{seq:s.seq});return}
        const e=book.expeditions;
        const i=s.replay?0:min(7,e.shows||0);
        beginScene(s,i,i===3&&e.pinned!==undefined?e.pinned:null);
        cue("nocturne","harbor",.326);
    },
    frame(r,t,dt,s){
        if(s.request){
            // A tap has weight. Feed the clock enough small increments to
            // catch an end stop, including on a low-refresh display.
            const delta=Math.sign(s.request)*min(abs(s.request),max(1,round(dt*41)));
            turnScene(s,delta*.1);s.request-=delta;
            if(s.ready&&s.part!==2)s.request=0;
        }
        showBox(r,t,dt,s);
    },
    html:shadowHTML,
    down(p){
        const s=stage;
        if(p.button||s.part===7)return;
        p.dial=distancePx(p,s.hub)<clamp(distancePx(s.handle,s.hub)*1.69,27,44);
        p.angle=atan2(p.y-s.hub.y,p.x-s.hub.x);
        p.sum=0;p.tick=0;p.start=s.x;s.request=0;
    },
    move(p){
        if(p.button||p.start===undefined||p.travel<5||p.detent)return;
        const s=stage;
        p.handled=true;
        let k;
        if(p.dial&&distancePx(p,s.hub)>max(62,2.751*distancePx(s.hub,s.handle))&&abs(p.sum)<1.041)p.dial=false;
        if(p.dial){
            const angle=atan2(p.y-s.hub.y,p.x-s.hub.x);
            p.sum+=wrapAngle(angle-p.angle);p.angle=angle;
            k=round(10*p.sum/Math.PI);
        }else k=round((p.x-p.ox-(p.y-p.oy)*.54)*10/47);
        turnScene(s,(k-p.tick)*.1);p.tick=k;
        if(s.part===3&&p.start>4&&s.x===4)p.detent=true;
    },
    up(p){
        if(!p.button&&!p.handled&&p.dial)runAction("turn");
    },
    action(id){
        const s=stage;
        if(id==="leave"){stageExit();return}
        if(id==="replay"){setStage("stage",{replay:true});return}
        if(id==="paw"&&s.part===6){s.paid=!s.paid;playCue(s.paid?"coin":"mew",.875);touchUp();return}
        if(id==="explain"){setStage("playbill",{origin:s});return}
        if(id==="go"){nextScene(s);return}
        if(id==="turn"||id==="fwd"||id==="rew"){
            const back=id==="rew"||id==="turn"&&(s.part===4||s.part===3&&s.x>4);
            s.request=clamp(s.request+(back?-10:10),-50,50);
        }
    }
};
routes.playbill={
    still:true,frame(){},hud:layPage,
    html(s){
        const act=s.origin.part;
        const lines=[
            "游到岸需要 x ≥ 5，灯油只容许 x ≤ 3。两个条件各自都好办，合起来没有一种演法能满足。这叫不可行。",
            "多借两分钟，上限变成五分钟。现在选择范围是 5 ≤ x ≤ 5，恰好只剩一个点。",
            "招牌每分钟挣两文。只要还可以多演一分钟，2x 就还能再大一点。任何给定的收入都有办法超过，目标无上界。",
            "开船钉把时长限制在 0 到 4 分钟。每分钟两文，在第四分钟取得最大值八文。",
            "时长仍可任意增加。没有招牌收入，每分钟净得 −2 文。演得越久越亏，零分钟时得零文，可行域无界，最优值有限。",
            "一百扇窗，一张票最多收一百文。已卖九十八张，已知能收九千八百文。就算卖完也只有一万文。相差的两百文是可能改善的上限。",
            "草帽姑娘已经买票。最后一张若送给小猫，就得从可售票中扣除。若有人请客，还能多收一百文。",
            "免费席和代付都让小猫登了船。把免费席写入约定以后，收入的上界也会改变。比较两次收入时，先问清约定是否相同。"
        ];
        const entries=lines.slice(0,act+1).reverse().map((q,j)=>
            '<div class="formula"><h3>'+atlas.reels[act-j]+'</h3><p>'+q+'</p></div>').join("");
        return pageShell("顾先生的戏本",meter((act+1)+" / 8","star"),
            '<p class="note-p">沿手柄绕圈转，或直接在幕布上往右划加演、往左划倒带。也可以点下方的摇柄。戏箱只用纸钱，不会动面包房的钱。</p>'+
            leafToggle("leave","回到戏箱",true)+entries,"","writing");
    },
    action(id){if(id==="leave")setStage("stage",{recover:stage.origin})}
};
