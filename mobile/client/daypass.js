// A pocketful of day tickets. A visitor gets a completely separate book,
// including fresh arrays, wallet, garden and every order. No save slot or
// other personal data are needed. The town and its rules are the usual ones.
const outings=[
    ["三只派之后","案板","pie","还差一枚贝币。最后一团面，能把三只派变成四份点心吗？"],
    ["借一阵风","面包房上空","fly","白色风圈能把你托上屋顶。等伞高过屋脊，从右下角的伞向上拖，去拿那封信。"],
    ["落进篮子里","向阳杏林","fruit","摇动最后一棵树，拖着篮子接杏。掉在草地上也能捡起来。"],
    ["清早的第二声铃","海边小路","bike","第一声车铃送早餐，第二声向街坊问早。先去谁家？"],
    ["三勺花蜜","售卖窗","seed","用手指画出糖霜花。蜜只有三勺，挑几份值得细细装点的点心吧。"],
    ["给妈妈留把椅子","小院","home","在海边铺一张茶桌，挪向看得见海的方向，等妈妈过来喝茶。"],
    ["阁楼小火车","外婆家","coin","面团和杏子各值几枚？出个价，让店长和站长都点头。"],
    ["四席试吃会","风车坡站","roll","两条街，六户人家，只有四个座位。这回谁会带来更多预订？"],
    ["花船的汽水","渡口","boat","上下拖铜环，调出一壶夏天的味道。换一条船，价钱也会变。"],
    ["发条车的第五位乘客","修船铺","wrench","听听四位老乘客的心愿。把他们换到对的座位，车灯就亮了。"],
    ["灯油只够三分钟","灯影剧场","time","转动手柄往前演，也能倒着走。想想怎么让灯鲸游到岸边。"],
    ["一起飞过晴岚港","夜空","star","骑在灯鲸背上，听海湾的呼唤。看见金色光圈，摇铃回应。"]
];
const daypass={home:null,index:0,mode:1};
function keepComfort(from,to){
    for(const k of ["volume","calm","detail","haptics","guide","stickMode"])to[k]=from[k];
}
function boothMusic(){cue("porcelain","hearth",.357)}
function openBooth(){
    if(!port.ready||daypass.home)return;
    playCue("fold",.81);
    setStage("booth");
}
function unpackTicket(index){
    const d=newDiary();
    keepComfort(book,d);
    Object.assign(d,{story:3,water:3,flour:1,turns:[0,2,0]});
    if(index===0){
        Object.assign(d,{knead:1,fruit:63,tray:[0,0,0],trim:[0,0,0]});
    }else if(index===2){
        d.fruit=15;
    }else{
        Object.assign(d,{story:5,home:true,hung:true,rings:3,stamps:1,coins:10,
                  knead:1,fruit:63,tray:[0,0,1,1],trim:[0,0,0,0],phase:4,sold:15,take:10,heat:2,
                  first:[2,2,10,2],memo:[[1,2,2,10,10,2]]});
        if(index===3){
            const row=partyOptions(timetable(1)).plans[0];
            d.expeditions={supper:[1,row],members:row.slice()};
        }
        if(index===4){
            d.nightHoney=14;
            d.garden=[[7,-11.5,7.1,0],[1,-11.6,8.3,0],[2,-10.8,8.3,0],[3,-10.1,8.3,0]];
        }
        if(index===11)d.expeditions.shows=7;
    }
    return loadDiary(d);
}
function resetTour(){
    NAV.ok=null;stopWalking();
    Object.assign(village,{zoom:1,pitch:.392,turn:0,look:false,air:0,fly:false,gesture:"",
        end:null,active:null,nearest:null,vy:0,speed:0});
    Object.assign(pathBell,{rise:0,turn:0,initial:true,lean:0,spin:0,active:null});
    hideToast();hush();
    $("petals").textContent="";
}
function boardTrip(){
    if(daypass.home||stage.key!=="booth")return;
    const i=daypass.index;
    const next=unpackTicket(i);
    daypass.home=book;daypass.mode=quality;
    book=next;
    resetTour();
    haptic("medium");playCue("clipper",.96);
    if(i===3||i===4)tomorrow();
    if(i===4)Object.assign(book,{knead:1,fruit:63,flour:1,tray:[0,0,1,1],trim:[0,2,0,1],phase:3,heat:3});
    const start=[[-5.924,1.24],[lifts[0][0],lifts[0][1]],[9.95,1.039],book.position,
        [-1.499,-.388],[-10.968,6.11],[-7.216,.854],[3.327,-6.436],[10.615,4.233],
        [3.187,17.22],[10.821,2.178],[10.821,2.178]][i];
    landHere(start[0],start[1],0);
    if(i===0){setStage("bench");return}
    if(i===1){
        toVillage(true);
        village.turn=atan2(village.x-envelopes[0][0],village.z-envelopes[0][1]);
        village.yaw=wrapAngle(village.turn+Math.PI);
        takeWind();return;
    }
    if(i===2){orchardFirst(2);return}
    if(i===3){
        toVillage(true);mountWheel();toast("按一下左上角的目标，先去第一家吧","bike",3.47);return;
    }
    if(i===4){setStage("shop");return}
    if(i===5){yard();return}
    setStage(["rail","dining","soda","relic","stage","whaleride"][i-6]);
}
function leaveTrip(cover=false){
    if(!daypass.home)return;
    resetTour();
    const former=daypass.home;
    book=former;
    daypass.home=null;
    // Drawing preferences and sound changes on a trial ticket are temporary.
    document.documentElement.classList.toggle("still",book.calm);
    quality=daypass.mode;
    if(gfx)gfx.low=!quality;
    sampling.bad=0;sampling.thin=false;
    setAudioVolume(book.volume);resize();
    landHere(...book.position);
    chime.pressed=false;chime.angle=0;
    if(cover){setStage("cover");cue("dawn","harbor",.21)}
    else openBooth();
}
function ticketMark(){
    return keyButton("tickets-back","换一站","ticket","tour-tag");
}


// The brass key, working engine, lacquered deck and music below are
// borrowed from the island's wind-up music box. Each destination gets
// its own little moving model, mounted on the common turntable.
function ticketModel(r,t,dt,lift){
    const p=daypass.index;
    const level=.131+lift;
    const paint=(name,x,y,z,yaw=0,size=1,pitch=0,roll=0)=>{
        const m=trs(x,level+y,z,yaw,size,pitch,roll);
        r.prop(name,m);
        return m;
    };
    const posy=(k,x,z,scale)=>paint(yardItems[k][1],x,0,z,.59,scale);
    const base=(x,z,w,h=w)=>r.disc(trs(x,level+.002,z,0,w,0,0,1,h),[.163,.079,.062,.426]);
    if(p===0){
        for(let i=0;i<3;i++){
            const u=(i-1)*1.341+.033,x=sin(u)*.164,z=cos(u)*.179-.011;
            const hop=.016*pow(.5+.5*sin(t*3.+u),7);
            base(x,z,.105);
            paint(r.low?"PieLo":"Pie",x,.012+hop,z,u,.812);
        }
        kitten(r,.0,level+.037,-.131,.364,0,.2,.594);
    }else if(p===1){
        const yaw=.27+.273*sin(t*.66);
        base(0,0,.117);
        const girl=showActor(r,"man",.011,level+.073+.024*sin(2.556*t),0,yaw,dt,
            {size:.154,action:"float",phase:mod(t/2.35,1),joy:.213,noShadow:true,snap:true});
        const grip=point(girl.bone("HandL"),0,-.042,.022);
        r.prop("ParasolLo",trs(grip[0],grip[1]-.0096,grip[2],yaw,.171,-.175+.073*sin(t),.143));
        posy(1,.13,.104,.159);posy(2,-.136,.105,.122);
    }else if(p===2){
        base(.07,.021,.181);
        paint("Basket",.07,0,.021,-.301,.557);
        for(let j=0;j<5;j++){
            const a=j*TAU/5;
            paint("Apricotgold",.07+.064*sin(a),.082,.021+.066*cos(a),a,.636);
        }
        paint("Apricotgold",.07,.151+.157*abs(sin(2.457*t)),.021,t,.718);
        kitten(r,-.146,level,-.014,1.036,0,.13,.574);
        posy(2,.071,-.139,.25);
    }else if(p===3){
        const spin=t*3.46;
        const m=paint("RoadFrame",-.01,.02,0,-1.18,.287);
        base(0,0,.243,.084);
        const front=product(m,trs(0,.6737,.4378,.121*sin(t)));
        r.prop("RoadFork",front);
        r.prop("RoadFront",product(front,trs(0,-.4187,.1122,0,1,spin)));
        r.prop("RoadRear",product(m,trs(0,.295,-.41,0,1,spin*.864)));
        const crank=product(m,trs(0,.259,.02,0,1,spin*.39));
        r.prop("RoadCrank",crank);
        for(const k of [-1,1])r.prop("RoadPedal",product(crank,trs(.136*k,.126*k,0,0,1,-spin*.39)));
        posy(1,-.086,-.131,.291);
        kitten(r,.082,level,.128,.193,0,.046,.436);
    }else if(p===4){
        base(.118,.09,.102);
        base(-.063,-.033,.145);
        paint("Roll",.118,0,.09,.04,.91);
        paint("Honeyjar",-.063,.001,-.033,.53,1.885);
        const bee=paint("Bumble",.109+.061*sin(2*t),.237+.046*sin(3.48*t),.066+.077*cos(2*t),-1,1.371);
        for(const sign of [-1,1])r.prop("Beefoil",product(bee,trs(.009*sign,.012,0,0,sign,0,sign*.57*sin(38*t),1,1)));
        posy(1,.092,-.149,.221);
    }else if(p===5){
        base(0,0,.248,.114);
        const m=paint("Teatable",-.02,0,0,-.189,.267);
        r.prop("Apricottea",product(m,trs(.199,.782,.161,-2.79,1.46)));
        r.prop("Willowplate",product(m,trs(-.077,.768,.024)));
        r.prop("Roll",product(m,trs(-.077,.802,.024,.618,.814)));
        posy(3,.137,-.096,.313);
        kitten(r,-.014,level,.183,.141,0,.374,.431);
    }else if(p===6){
        base(.008,.028,.242,.098);
        const m=trs(0,level-.018,.014,-.177);
        locomotive(r,m,"Engine",0,.576,t*.133);
        for(let j=0;j<3;j++){
            const age=mod(t*.65+j/3,1);
            const puff=.614*ramp(0,.145,age)*(1-ramp(.741,.999,age));
            r.prop("ToySteam",product(m,trs(.126-.103*age*age,.285+.156*age,-.041,0,puff)));
        }
    }else if(p===7){
        base(.028,-.027,.244,.091);
        paint("SmallTram",.028,0,-.027,-.122,.091);
        kitten(r,-.012,level,.138,.29,0,.258,.441);
        posy(2,-.178,.084,.128);posy(1,.155,.113,.137);
    }else if(p===8){
        base(0,0,.244,.129);
        paint("Spritz",0,.065,-.042,.16,.146);
        for(let j=0;j<4;j++){
            const jump=pow(.5+.5*cos(t*4.-j),5);
            paint("ToyBottle"+j,(j-1.5)*.064,.014+.067*jump,.123,.014,3.61,0,.08*sin(t*3.-j));
        }
    }else if(p===9){
        base(0,-.026,.242,.147);
        const stand=paint("CoachBed",0,0,-.031,-.041,1.12);
        r.prop("CoachEngine",stand);
        r.prop("CoachKey",product(stand,trs(.2237,.06169,0,0,1,t*1.7)));
        for(let j=0;j<4;j++){
            const tag=coachParty[j],w=sin(3*t+j);
            const doll=product(stand,trs((j-1.5)*.103,.078+.03*pow(.5+.5*w,5),0,.144*w,1.814));
            r.prop("Charm"+tag,doll);
            r.prop("Visage"+tag,product(doll,trs(0,.045,0,.141*sin(t+j),1,.073*w,.049*w)));
            for(const k of [-1,1])r.prop("Palm"+tag+(k<0?"L":"R"),product(doll,trs(k*.015,.035,0,0,1,0,k*(.537+.271*w))));
        }
        kitten(r,-.05,level,.128,.14,0,.014,.396);
    }else if(p===10){
        base(0,.004,.248,.099);
        const box=paint("ToyTheatre",0,0,.004,-.116,2.355);
        r.prop("ToyWhale",product(box,trs(.016-.0252*sin(t),.05973+.01627*sin(t*2),.0298,0,1,0,-.253*cos(t*2))));
        for(let i=0;i<8;i++){
            const a=-1.266+2.532*i/7;
            r.prop("ToyLamp",product(box,trs(.09384*sin(a),.01879+.10681*cos(a),-.01391,0,1.21+.206*cos(4*t-i))));
        }
    }else{
        base(0,0,.183,.128);
        lanternBody(r,t,trs(.0,level+.219+.034*sin(1.912*t),0,-1.384,.041,0,.062*cos(t)),t*1.37,100,1,.019,true,true);
        for(let i=0;i<5;i++){
            const angle=t*.48+i*TAU/5;
            paint("ToyLamp",.224*sin(angle),.076+.055*sin(2*t+i),.224*cos(angle),angle,1.46);
        }
    }
}
function boothFrame(r,t,dt,s){
    const h=view.h-view.bottom-view.top,w=view.w-view.left-view.right;
    const box=tripBox();
    const space=view.land?box.x-box.width*.5:w;
    const inset=view.land?h:box.y-box.height*.5;
    const pane={width:space*(view.land?.966:.927),height:inset-52,x:view.left+space*.5,y:view.top+inset*.5+31};
    const ppm=min(pane.width/.868,pane.height/.708);
    const step=book.calm?1:follow(7.163,dt);
    s.spin=lerp(s.spin,0,step);
    const turn=book.calm?.08:t*.496;
    const u=book.calm?.95:t;
    const angle=.189+.219*sin(u*.533)+s.spin;
    frameAt(0,.261,0,angle,.413,1.736,ppm,pane);
    r.start(u,.122,0);r.wind[3]=1;
    r.backdrop();
    r.prop("Loft",trs(-.463,-.951,.218,.336,.906),[.816,.741,.677,0]);
    r.gl.disable(r.gl.CULL_FACE);
    const painted=(name,m)=>r.prop("Toy"+name,m,STYLE,"lacquer");
    painted("Foot",trs());painted("Chart",trs());painted("Table",trs(0,.099,0));
    const arm=1.093;
    painted("Key",trs(sin(arm)*.439,.05663,cos(arm)*.439,arm,1,0,turn*4));
    for(let i=0;i<3;i++){
        const a=turn-.216*i,k=trs(sin(a)*.32594,.13231,cos(a)*.32594,a);
        painted(i?"Carriage":"Engine",k);
        for(const d of [-1,1])painted("Wheels",product(k,trs((i?.01361:.0192)*d,0,0,0,1,0,-turn*45.55)));
    }
    if(daypass.index!==11)r.gl.enable(r.gl.CULL_FACE);
    ticketModel(r,u,dt,book.calm?0:.032*abs(s.spin));
    r.gl.enable(r.gl.CULL_FACE);
}

function tripBox(){
    const h=view.h-view.top-view.bottom,w=view.w-view.left-view.right;
    if(view.compact){
        const width=min(w-106,max(239,w*.564));
        return {width,height:min(310,h-13),x:w-6-width*.5,y:h*.5};
    }
    const width=view.land?min(w*.514,443):min(w-22,431);
    const height=view.land?min(326,h-18):min(336,max(view.shortest?217:247,(h-70)*.521));
    return {height,width,x:view.land?w*.723:w*.5,y:view.land?h*.504:h-height*.5-min(h*.039,24)};
}
function ticketHTML(s){
    const i=daypass.index,entry=outings[i],box=tripBox();
    const pad='style="left:'+box.x+'px;top:'+box.y+'px;width:'+box.width+'px;height:'+box.height+'px"';
    const when=box.height<281||view.compact,small=box.width<327;
    const stations=outings.map(([title,place,picture],k)=>keyButton("pick-"+k,"",picture,
        "pick-stop"+(i===k?" now":""),'aria-label="'+escapeText(place+"，"+title)+'" aria-pressed="'+(i===k)+'"')).join("");
    const head=roundButton("leave","back","回到封面","trip-close")+
        '<div class="trip-label">'+icon("ticket")+(view.compact?'试乘':'一 日 试 乘')+'</div>';
    const route=keyButton("previous","","back","stub-arrow",'aria-label="上一站"')+
        '<div class="pass-detail"><b>'+entry[1]+'</b><h2>'+entry[0]+'</h2></div>'+
        keyButton("next","","go","stub-arrow",'aria-label="下一站"');
    return '<div class="task-fade"></div><div class="title-safe trip-board">'+head+
        '<div class="roundtrip'+(when?' crowded':'')+(small?' narrow':'')+'" '+pad+'>'+
        '<section class="trip-route">'+route+'</section>'+
        '<p>'+entry[3]+'</p><div class="trip-index">'+stations+'</div>'+
        '<div class="trip-foot"><div><b>第 '+(i+1)+' / 12 站</b><small>试乘不存档'+(i>3?' · 含剧透':'')+'</small></div>'+
        action("depart","出发","go","gold")+'</div></div></div>';
}
function selectTrip(value,dir){
    const s=stage,k=daypass.index;
    daypass.index=mod(value,outings.length);
    if(k===daypass.index)return;
    playCue("peg",.731,1.+daypass.index*.017);haptic();
    s.spin=book.calm?0:dir*.985;touchUp();
}
routes.booth={
    enter(s){s.spin=0;boothMusic()},
    html:ticketHTML,frame:boothFrame,
    action(id){
        const n=daypass.index;
        if(id==="leave"){
            setStage("cover");cue("dawn","harbor",.21);playCue("fold",.671);return;
        }
        if(id==="depart"){boardTrip();return}
        if(id==="next")selectTrip(n+1,1);
        else if(id==="previous")selectTrip(n-1,-1);
        else if(id.startsWith("pick-")){
            const k=Number(id.slice(5));
            if(k>=0&&k<outings.length)selectTrip(k,Math.sign(k-n));
        }
    },
    up(p){
        const dx=p.ox-p.x;
        if(abs(dx)>max(34,min(76,.115*view.w))&&abs(dx)>abs(p.y-p.oy)*1.19){
            p.handled=true;
            selectTrip(daypass.index+Math.sign(dx),Math.sign(dx));
        }
    }
};
