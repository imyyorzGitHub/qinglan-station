// One tide. The kitchen, the written estimate and the immutable sale keep
// separate records. A pencil mark never creates a pastry, an order or money.
const morningKey="windbell.birthday.v1";
inkPaths.lamp='<path d="M3 13H1m30 0h-2M16 2V1M7 5 5 3m20 2 2-2M12 26h8m-7 3h6"/><path d="M11 23c0-5-4-5-4-11.1a9 9 0 0 1 18 0c0 6.1-4 6.1-4 11.1Z" class="fill"/><path d="M16 23v-8l-4-3m4 3 4-3"/>';
inkPaths.course='<path d="M6 24 14 8l8 16 4-14"/><circle cx="6" cy="24" r="3" class="fill"/><circle cx="14" cy="8" r="3" class="fill"/><circle cx="22" cy="24" r="3" class="fill"/><circle cx="26" cy="10" r="3" class="fill"/>';
// The harbour has already committed its share. Nothing is added to the till.
const bulbPrice=30,portFund=20,lampPrice=bulbPrice-portFund;
// A pledge is tied to a demonstrable upper bound, never to the mere fact
// that the bill says ten. Preserve the argument if the pencil moves later.
function proofWitness(p,pack){
    const best=salesRecord(p,pack);
    if(!best.winner)return false;
    const a=pack?p.packTags:p.tags;
    if(a.length===0)return trayCover(p,pack).complete;
    const t=checkEstimate(a[0],a[1]);
    return t.covers&&best.value===(pack?8+a[0]+3*a[1]:t.all);
}
function lampAccount(d){
    return {short:max(0,lampPrice-d.take),cost:lampPrice};
}
// A separate, optional trophy. The player must actually sell an optimal
// tray under the rules they used, and account for the ceiling.
function goldenSail(d){
    const p=d.dawn;
    return d.phase===4&&d.take>=lampPrice&&
        (p.order?p.packedProof:p.proved)&&proofWitness(p,p.order)&&
        salesRecord(p,p.order).value===d.take;
}
const rawBoard=()=>[-1,-1,-1,-1];
const quoteStock=[4,6];
const boothMenu=[[1,2,3],[1,1,2]];
function dayDiary(){
    const d=newDiary();
    d.guide=false;
    d.dawn={
        version:2,wishes:0,marks:[0,0],sent:false,tags:[],packTags:[],board:rawBoard(),history:[],desk:false,heard:0,order:false,
        spend:-1,departed:false,post:false,spoke:0,last:[],
        prints:[],matrix:[-1,-1,-1,-1,-1,-1],knobs:[0,0],paperBag:false,
        weights:[0,0],tested:false,proved:false,packedProof:false,compare:false
    };
    return d;
}
// -1 means an empty circle, 0 is raw dough, 1 / 2 count apricots on it.
function ovenList(slots,bag){
    const tray=slots.filter(k=>k>0).map(k=>2-k);
    if(bag)tray.sort((a,b)=>b-a);
    return tray;
}
function doughList(x,y){
    return rawBoard().map((_,i)=>i<x?2:i<x+y?1:-1);
}
function quayPrice(x,y,bag){
    return 3*x+2*y+(bag&&y>=3?2:0);
}
function countPan(slots,bag){
    let x=0,y=0,raw=0;
    for(const k of slots){
        if(k===2)x++;else if(k===1)y++;else if(k===0)raw++;
    }
    const dough=4-x-y-raw,fruit=6-2*x-y;
    const ready=bag&&y>=3;
    return {x,y,raw,dough,fruit,ready,stock:dough>=0&&fruit>=0,
        total:quayPrice(x,y,bag),street:quayPrice(x,y,false),
        canFire:x+y>0&&!raw&&dough>=0&&fruit>=0&&(!bag||ready)};
}
function counterSum(d){
    let n=0;
    const pack=d.dawn.order;
    for(let j=0;j<d.tray.length;j++){
        if(!(d.sold&(1<<j)))continue;
        if(pack&&j<3){if(j===0)n+=8}
        else n+=boothMenu[d.tray[j]][2];
    }
    return n;
}
function balanceDay(){return countPan(book.dawn.board,book.dawn.order)}
function trialSum(matrix,x,y,pack){
    const read=i=>x*matrix[i]+y*matrix[i+3];
    const flour=read(0),fruit=read(1),street=read(2);
    const money=pack&&y>=3?street-3*matrix[5]+8:street;
    return {flour,fruit,street,money,possible:flour<=4&&fruit<=6&&(!pack||y>=3)};
}
function measured(matrix){return matrix.join()===boothMenu[0].concat(boothMenu[1]).join()}
function checkEstimate(a,b){
    return {pie:a+2*b,roll:a+b,all:4*a+6*b,covers:a+2*b>=3&&a+b>=2};
}
function readMorning(src){
    // Whitelist the fields used by this story. Never copy an older diary,
    // unknown host data, or the student's predictions into live inventory.
    const d=dayDiary(),p=src&&src.dawn;
    function check(v){if(!v)throw Error("这本手账没有装订好")}
    const n=(v,lo,hi)=>Number.isSafeInteger(v)&&v>=lo&&v<=hi;
    const arr=(a,size)=>Array.isArray(a)&&a.length===size;
    const vector=(a,size,lo,hi)=>arr(a,size)&&a.every(v=>n(v,lo,hi));
    const validSlots=v=>vector(v,4,-1,2)&&countPan(v,false).stock;
    check(src&&src.format===1&&!src.plan&&p&&p.version===2&&n(p.wishes,0,31)&&src.day===1);
    for(const key of ["story","phase","heat","coins","take","sold","rings","stickMode","detail","pet","letters"]){
        check(n(src[key],0,1000000));d[key]=src[key];
    }
    for(const key of ["calm","haptics","hung","home"]){
        check(typeof src[key]==="boolean");d[key]=src[key];
    }
    check(d.stickMode<=2&&d.detail<=2&&d.phase<=4&&d.rings<=3&&d.heat<=3&&d.letters===0);
    check(Number.isFinite(src.volume)&&src.volume>=0&&src.volume<=1);
    d.volume=src.volume;
    check(arr(src.position,3)&&src.position.every(v=>Number.isFinite(v)&&abs(v)<50));
    d.position=src.position.slice();
    check(Number.isFinite(src.steps)&&src.steps>=0&&src.steps<=1e9);
    d.steps=src.steps;
    for(const key of ["desk","order","departed","post","paperBag","tested","proved","packedProof","compare"])check(typeof p[key]==="boolean");
    check(n(p.heard,0,2)&&n(p.spoke,0,127)&&(!p.order||p.heard===2));
    check(validSlots(p.board)&&Array.isArray(p.history)&&p.history.length<=36&&p.history.every(validSlots));
    check(vector(p.matrix,6,-1,9)&&vector(p.knobs,2,0,6)&&vector(p.weights,2,0,5));
    check(!p.tested||measured(p.matrix));
    check(!p.paperBag||p.heard===2);
    check(Array.isArray(p.prints)&&p.prints.length<=32);
    for(const a of p.prints){
        check(arr(a,3)&&n(a[0],0,4)&&n(a[1],0,4)&&n(a[2],0,1)&&a[0]+a[1]>0&&
            a[0]+a[1]<=4&&2*a[0]+a[1]<=6&&(!a[2]||a[1]>=3&&p.heard===2));
    }
    check(vector(p.marks,2,-5,5)&&typeof p.sent==="boolean");
    for(const key of ["tags","packTags"])check(arr(p[key],0)||vector(p[key],2,0,5));
    check(p.proved?proofWitness(p,false):!p.tags.length);
    check(p.packedProof?proofWitness(p,true):!p.packTags.length);
    const last=p.last;
    check(Array.isArray(last));
    if(last.length){
        check(arr(last,4)&&[0,lampPrice].includes(last[3]));
        check(p.prints.some(row=>row.every((a,i)=>a===last[i])));
        check((last[3]===lampPrice)===(quayPrice(last[0],last[1],!!last[2])>=lampPrice));
    }
    for(const key of Object.keys(d.dawn))if(key!=="last")d.dawn[key]=p[key];
    d.dawn.last=last.slice();
    const food=countPan(p.board,p.order);
    check([0,3,4,5].includes(d.story));
    check(d.story!==0||!d.phase&&p.board.every(x=>x===-1)&&!p.heard);
    check(d.phase===0||d.story>=3&&food.canFire);
    const goods=d.phase?ovenList(p.board,p.order):[];
    check(vector(src.tray,goods.length,0,1)&&src.tray.join()===goods.join());
    d.tray=goods;d.trim=goods.map(()=>0);
    check(d.sold<(1<<goods.length));
    check(!p.order||!(d.sold&7)||(d.sold&7)===7);
    check(d.phase>=3||d.sold===0);
    check(!d.phase||(d.phase===4)===(count(d.sold)===goods.length));
    check((d.phase>=2)===(d.heat>0));
    check(d.take===counterSum(d));
    if(d.phase)check(p.prints.some(a=>a[0]===food.x&&a[1]===food.y&&a[2]===+p.order));
    check([-1,0,lampPrice].includes(p.spend)&&p.spend<=d.take);
    check((p.spend>=0)===(d.story>=4)&&(!d.home||p.departed));
    check(!p.departed||p.sent);
    check(!p.sent||p.spend>0&&pilotCourse(p.marks).clear);
    check(p.spend>0||p.marks.every(v=>v===0));
    if(p.spend>0){
        const a=lampAccount(d);
        check(!a.short&&p.spend===a.cost);
    }
    if(p.spend===0)check(d.take<lampPrice);
    check(d.story<4||d.phase===4);
    check(d.home===(d.story===5)&&!d.hung&&!d.rings);
    check(d.home||!p.wishes);
    check(d.coins===d.take-max(p.spend,0));
    if(src.voyage!==undefined)d.voyage=resumeVoyage(src.voyage,d);
    return d;
}
function keepToday(){
    if(stage.key==="town")remember();else checkpoint();
    touchUp();
}
function imprint(x,y,pack){
    const p=book.dawn;
    if(!(x+y)||2*x+y>6||x+y>4||pack&&(!p.order||y<3))return false;
    const a=[x,y,pack?1:0];
    const at=p.prints.findIndex(row=>row.join()===a.join());
    if(at>=0)p.prints.splice(at,1);
    p.prints.unshift(a);
    return true;
}
function turnPan(s,board,highlight=-1,voice="knead",store=true){
    const p=book.dawn;
    if(book.phase||book.story!==3||!countPan(board,false).stock)return false;
    if(board.join()===p.board.join())return false;
    if(store){
        p.history.push(p.board.slice());
        if(p.history.length>36)p.history.shift();
    }
    const old=balanceDay();
    p.board=board.slice();
    if(s){
        s.focus=highlight;
        s.last=highlight;s.bounce=s.age;s.diff=s.age;
        s.oldValue=old.total;
        s.note="";
    }
    if(voice)playCue(voice,.83,.95+balanceDay().total*.017);
    if(voice)haptic();
    keepToday();
    return true;
}
function bindShip(yes){
    const p=book.dawn;
    if(p.heard!==2||book.story!==3||book.phase)return;
    p.order=!!yes;p.paperBag=!!yes;
    playCue(yes?"stamp":"fold",1.);
    haptic();keepToday();
}
function lightOnce(){
    const p=book.dawn,b=balanceDay();
    if(book.story!==3||book.phase!==0||!b.canFire)return;
    imprint(b.x,b.y,p.order);
    book.tray=ovenList(p.board,p.order);book.trim=book.tray.map(()=>0);
    book.phase=1;
    p.history=[];p.desk=false;
    keepToday();setStage("oven");
}
// Book the three rolls together. No frame, retry or page hide can record a
// fractional lunch pack, nor can a lone roll earn the group price twice.
function receiveTide(d,i){
    if(d.phase!==3||i<0||i>=d.tray.length||d.sold&(1<<i))return 0;
    const k=d.dawn.order&&i<3?7:1<<i;
    d.sold|=k;
    const total=counterSum(d),paid=total-d.take;
    d.coins+=paid;d.take=total;
    if(count(d.sold)===d.tray.length)d.phase=4;
    return paid;
}
// This is the only debit. A shortfall never grants a lamp, a departure
// or a family portrait. Surplus stays in the shop, never in the harbour fund.
function paySmith(price){
    const p=book.dawn;
    if(book.story!==3||book.phase!==4||p.spend>=0||stage.key!=="smith")return;
    const a=lampAccount(book);
    if(price===0){
        if(book.take>=lampPrice)return;
    }else if(a.short||price!==a.cost||price>book.coins)return;
    p.spend=price;book.coins-=price;book.story=4;
    checkpoint();
    if(!price){setStage("anchorage");return}
    playCue("paid",1.16);haptic("medium");setStage("lamp");
}
function safeResume(){
    resetTour();tintCurtain(0);
    const p=book.dawn;
    if(book.voyage){
        if(book.voyage.inTown)wanderPort(true);
        else setStage(book.voyage.page,{resumed:true});
        return;
    }
    if(!book.story){
        setStage("intro");
        return;
    }
    landHere(book.position[0],book.position[1],book.position[2]);
    if(book.home){if(p.wishes===31)closeEvening();else setStage("candles",{resumed:true});return}
    if(p.departed){returning();return}
    if(book.story===4){
        if(!p.spend)setStage("anchorage");
        else setStage("pilot");
        return;
    }
    if(book.phase===4){smithChoice();return}
    if(book.phase===2||book.phase===3){setStage("shop");return}
    if(book.phase===1){setStage("oven");return}
    if(p.desk){openBoard();return}
    toVillage(true);
}
function newSunrise(){
    const old=book;
    book=dayDiary();
    for(const k of ["calm","detail","haptics","stickMode","volume"])book[k]=old[k];
    chime.angle=0;chime.pressed=false;
    checkpoint();safeResume();
}
// The old receipt, order and mathematical work survive a rewind.
// Money, the lamp, all routed legs and arrival flags must not.
function rewindMorning(){
    const missed=book.story===4&&book.dawn.spend===0&&stage.key==="anchorage";
    if(!missed&&!(book.home&&stage.key==="homeward"&&stage.ask))return;
    const old=book,p=old.dawn,b=balanceDay();
    const d=dayDiary();
    for(const key of ["calm","detail","haptics","stickMode","volume","pet","steps"])d[key]=old[key];
    d.story=3;d.dawn=p;d.position=[-5.334,1.72,-2.725];
    p.last=[b.x,b.y,+p.order,p.spend];p.spend=-1;p.departed=false;p.wishes=0;
    p.desk=true;p.history=[];p.sent=false;p.marks=[0,0];
    book=d;
    chime.angle=0;chime.pressed=false;
    resetTour();tintCurtain(0);
    landHere(...d.position);
    checkpoint();openBoard();
    playCue("notepaper",.87);
}
function previousSlip(p,now){
    if(!p.last.length)return "";
    const a=p.last,then=quayPrice(...a);
    const how=a[3]?(a[2]?"船餐点灯":"散卖点灯"):"错过生日";
    const gap=now-then;
    const more=gap?"这次"+(gap>0?"多 ":"少 ")+abs(gap)+" 枚":"两次一样多";
    return '<div class="before-today"><b>上回 · '+how+'</b><span>'+a[0]+' 派 '+a[1]+' 卷 · '+
        (a[2]?'含船餐':'散卖')+' '+then+' 枚</span><strong>'+more+'</strong></div>';
}
function morningCover(){
    const title=[..."风铃面包房"].map((v,i)=>'<i class="glyph g'+i+'">'+v+'</i>').join("");
    const text=book.voyage?returnLabel(book.voyage):book.home?(book.dawn.wishes===31?"回看归港合照":"继续吹蜡烛"):book.story?"继续今天":"拆妈妈的来信";
    return '<div class="title-wash"></div><div class="title-safe">'+
        '<div class="brand"><div class="edition"><i></i>晴 岚 港<span></span>第 一 卷<i></i></div>'+
        '<h1 aria-label="风铃面包房">'+title+'</h1><div class="see-breeze">'+icon("wheat")+' 第 一 张 请 柬 '+icon("wheat")+'</div></div>'+
        '<div class="begin">'+(port.error?'<span class="storage-alert">'+escapeText(port.error)+'</span>':'')+
        action("morning",text,"mail","begin-btn gold")+
        '<span class="unavailable" id="save-state">'+saveLabel()+'</span></div>'+
        keyButton("chapters","分章试玩","book","select-chapter")+soundButton()+rotateButton()+'</div>';
}
function homeToTitle(){
    if(stage.key==="town")remember();else checkpoint();
    putBackJourney();resetTour();hush();tintCurtain(0);
    chime.pressed=false;chime.angle=0;
    setStage("cover");cue("dawn","harbor",.212);
}
function shoreButton(id,label,art="",style="",extra=""){
    return keyButton(id,label,art,"shore-btn "+style,extra);
}
function shoreIcon(id,label,art,style=""){
    return roundButton(id,art,label,"day-dot "+style);
}
function dayBox(name,inner,footer="",limit=428,tone=""){
    const innerHeight=view.h-view.top-view.bottom;
    const isShort=innerHeight<405;
    return '<div class="shore-overlay '+tone+(isShort?' compressed':'')+'"><section class="day-box" style="max-width:'+limit+'px">'+
        '<header><h2>'+name+'</h2>'+shoreIcon("leave","收起","close","light-dot")+'</header>'+
        '<div class="shore-inside" data-scroll>'+inner+'</div>'+
        (footer?'<footer>'+footer+'</footer>':'')+'</section></div>';
}
function dayStatus(){
    return '<div class="day-status">'+icon("lamp")+'灯泡 '+bulbPrice+' − 已筹 '+portFund+' ＝ 还需 '+lampPrice+'</div>';
}
daybreak={read:readMorning,open:safeResume,paper:paperOven,intro:introMorning,stops:dockStops,street:seaLane,
    visit:stopBy,customer:quayBuyer,earn:quaySale,pastry:passLunch,welcome:arrivalScene};
book=dayDiary();
port.key=morningKey;
document.documentElement.classList.add("homecoming");
routes.cover={
    frame:birthdayCover,html:morningCover,
    action(id){if(id==="morning"&&port.ready)safeResume();if(id==="chapters"&&port.ready)setStage("contents")}
};
