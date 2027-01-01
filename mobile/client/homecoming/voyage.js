// The birthday account is closed. A freight bid buys a place in the
// parade, never extra lamp money. A practice book cannot write to the host.
const troupeBid=14;
const portsOfCall=["镇上","外岛"];
const freightRates=[[3,2],[5,2]];
const voyagePages=["paperboat","cargo","lostbid","farewell","moonrise","ribbons","nightpost","longtable"];
function hasSailed(v){return !!v&&voyagePages.indexOf(v.page)>=4}
function firstManifest(d){
    // The shapes are copied in *their* order. No packaged lunch, stale
    // stock, special price, till or counter is carried onto a new vessel.
    return d.dawn.board.map(b=>max(0,b));
}
function newVoyage(d){
    return {version:1,page:"paperboat",inTown:false,boxes:firstManifest(d),undo:[],port:0,flags:1,
        comparisons:[],previous:[],trial:3,stamp:0,terms:[-1,-1,-1,-1],
        wishes:0,promise:0,thread:[0,0],routes:[],casts:[],last:[],
        brass:[-1,-1,-1,-1],oilTag:0,seal:0,knot:false,guest:0};
}
function cargoTotals(a,bid=0){
    const pies=a.filter(k=>k===2).length,rolls=a.filter(k=>k===1).length;
    return manifest(pies,rolls,bid);
}
function manifest(pies,rolls,bid=0){
    const freight=freightRates[bid][0]*pies+freightRates[bid][1]*rolls;
    const hooks=4-pies-rolls,load=6-2*pies-rolls;
    const possible=hooks>=0&&load>=0&&pies>=0&&rolls>=0;
    return {pies,rolls,hooks,load,bid,freight,possible,wins:possible&&freight>troupeBid};
}
function quoteFreight(v){return cargoTotals(v.boxes,v.port)}
function bidRow(v){
    const c=quoteFreight(v);
    return [c.pies,c.rolls,v.port];
}
function pinDistinct(list,row,capacity){
    const j=list.findIndex(a=>a.join()===row.join());
    if(j>=0)list.splice(j,1);
    list.unshift(row.slice());
    list.length=min(capacity,list.length);
}
function bidCertified(v){
    // The proof has to include the actual two loadings, not just a
    // slider landing on four. It survives the practice price moving.
    const has=(a,b)=>v.comparisons.some(c=>c[0]===a&&c[1]===b);
    return v.stamp===4&&has(2,2)&&has(3,0)&&v.terms.join()==="1,2,1,1";
}
function certifyBid(v){
    if(v.trial!==4)return;
    const saved=v.stamp;
    v.stamp=4;
    if(!bidCertified(v))v.stamp=saved;
}
function keepBid(v){
    const a=bidRow(v);
    if(a[0]+a[1])pinDistinct(v.comparisons,a,24);
}
// x,y are *times*, not numbers of houses. Touch intervals are twentieths
// of a beat. Every comparison below is integer arithmetic. The written
// chart is the continuous LP, not a claim that its points are all detents.
const threadTick=20;
const lightRates=[4,2],oilRates=[2,1];
const lightLimits=[6*threadTick,9*threadTick];
const wishLength=[18,6];
function litPlan(q,promise=0){
    const elapsed=q[0]+q[1],oil=2*q[0]+q[1];
    const sea=4*q[0],mill=2*q[1],length=sea+mill;
    const possible=q[0]>=0&&q[1]>=0&&elapsed<=lightLimits[0]&&oil<=lightLimits[1];
    const reached=sea>=wishLength[0]*threadTick?1:mill>=wishLength[1]*threadTick?2:0;
    return {time:elapsed/threadTick,oil:oil/threadTick,sea:sea/threadTick,mill:mill/threadTick,
        slack:(lightLimits[0]-elapsed)/threadTick,spare:(lightLimits[1]-oil)/threadTick,
        total:length/threadTick,chairs:floor(length/threadTick),full:possible&&oil===lightLimits[1],
        reached,kept:!!promise&&promise===reached,honoured:promise&reached,broken:promise&~reached,possible};
}
function limitThread(q,i){
    const other=q[1-i];
    return min(lightLimits[0]-other,floor((lightLimits[1]-other*oilRates[1-i])/oilRates[i]));
}
function tieSilk(q,i,target,tied){
    const a=q.slice();
    if(tied&&litPlan(q).full){
        // An actual exchange along the oil line. Move one end by Δ and
        // the other by −2Δ. Its endpoints include the time constraint.
        const x=clamp(i===0?target:round((lightLimits[1]-target)*.5),
                      lightLimits[1]-lightLimits[0],lightLimits[1]/2);
        a[0]=x;a[1]=lightLimits[1]-2*x;
    }else a[i]=clamp(target,0,limitThread(q,i));
    return a;
}
function wholeLines(v){
    return v.routes.filter(p=>litPlan(p).full);
}
function keepRoute(v,row){
    pinDistinct(v.routes,row,11);
    if(v.routes.length<=10)return;
    // The two distinct witnesses on the certificate, and a route
    // already flown, must survive a notebook full of experiments.
    const full=wholeLines(v).slice(0,2);
    for(let j=v.routes.length-1;j>=1;j--){
        const q=v.routes[j];
        if(full.includes(q)||q.join()===v.thread.join())continue;
        v.routes.splice(j,1);break;
    }
}
function skyCertified(v){
    return v.seal===2&&v.brass.join()==="2,4,1,2"&&wholeLines(v).length>=2;
}
function voyageGrade(v){
    const p=litPlan(v.thread,v.promise);
    return {p,flag:quoteFreight(v).wins,one:bidCertified(v),two:skyCertified(v)};
}
function resumeVoyage(src,d){
    function valid(a){if(!a)throw Error("航海簿受潮了，已保护原件")}
    const v=newVoyage(d),k=voyagePages.indexOf(src&&src.page);
    const n=(a,l,h)=>Number.isSafeInteger(a)&&a>=l&&a<=h;
    const vec=(a,l,lo,hi)=>Array.isArray(a)&&a.length===l&&a.every(p=>n(p,lo,hi));
    const list=(a,cap,check)=>Array.isArray(a)&&a.length<=cap&&a.every(check);
    const distinct=a=>a.every((b,i)=>!a.slice(0,i).some(c=>c.join()===b.join()));
    const lift=a=>vec(a,4,0,2)&&cargoTotals(a).possible;
    const ticket=a=>vec(a,3,0,4)&&a[2]<=1&&manifest(...a).possible&&a[0]+a[1]>0;
    const silk=a=>vec(a,2,0,120)&&litPlan(a).possible;
    const visited=a=>silk(a)&&a[0]+a[1]>0;
    valid(k>=0&&src.version===1&&d.home&&d.dawn.wishes===31);
    valid(typeof src.inTown==="boolean"&&(!src.inTown||k===1||k===5));
    valid(lift(src.boxes)&&list(src.undo,20,lift));
    valid(n(src.port,0,1)&&[1,3].includes(src.flags)&&(!src.port||src.flags===3));
    valid(list(src.comparisons,24,ticket)&&distinct(src.comparisons));
    valid(src.comparisons.every(a=>!a[2]||src.flags===3));
    valid(vec(src.previous,0,0,0)||vec(src.previous,1,0,0)||
        ticket(src.previous)&&!manifest(...src.previous).wins&&(!src.previous[2]||src.flags===3));
    valid(vec(src.terms,4,-1,4)&&n(src.trial,1,7)&&[0,4].includes(src.stamp));
    valid(!src.stamp||bidCertified(src));
    valid(k!==2||src.previous.length&&(src.previous.length===1||
        src.previous.join()===bidRow(src).join()&&!quoteFreight(src).wins));
    valid(k<3||quoteFreight(src).wins&&src.comparisons.some(a=>a.join()===bidRow(src).join()));
    valid(n(src.wishes,0,3)&&n(src.promise,0,3)&&(src.wishes&src.promise)===src.promise);
    valid(silk(src.thread)&&list(src.casts,20,silk)&&list(src.routes,10,visited)&&distinct(src.routes));
    valid(vec(src.brass,4,-1,4)&&typeof src.knot==="boolean"&&(!src.knot||litPlan(src.thread).full));
    valid(n(src.oilTag,0,4)&&[0,2].includes(src.seal)&&(!src.seal||skyCertified(src)));
    valid(vec(src.last,0,0,0)||vec(src.last,3,0,120)&&visited(src.last.slice(0,2))&&
        src.last[2]<=3&&(src.wishes&src.last[2])===src.last[2]);
    valid(n(src.guest,0,2));
    valid(k===7?src.guest===litPlan(src.thread).reached:!src.guest);
    valid(k<6||visited(src.thread)&&src.routes.some(a=>a.join()===src.thread.join()));
    if(k<5)valid(!src.wishes&&!src.promise&&!src.thread.some(Boolean)&&!src.routes.length&&
        !src.casts.length&&!src.last.length&&!src.oilTag&&!src.seal&&src.brass.every(a=>a===-1));
    if(k===0)valid(src.trial===3&&src.terms.every(a=>a===-1)&&!src.port&&src.flags===1&&!src.previous.length&&!src.undo.length&&
        !src.comparisons.length&&src.boxes.join()===firstManifest(d).join());
    for(const key of Object.keys(v)){
        const value=src[key];
        v[key]=Array.isArray(value)?value.map(a=>Array.isArray(a)?a.slice():a):value;
    }
    return v;
}
function voyageTurn(where,data={}){
    const v=book.voyage;
    v.page=where;v.inTown=false;
    stopWalking();tintCurtain(0);hush();hideToast();
    checkpoint();setStage(where,data);
}
function newTide(){
    if(!book.home||book.dawn.wishes!==31||book.voyage)return;
    book.voyage=newVoyage(book);
    voyageTurn("paperboat");
}
function settleBid(giveUp){
    const v=book.voyage,c=quoteFreight(v);
    if(v.page!=="cargo"||!giveUp&&(!c.possible||c.pies+c.rolls<1))return;
    if(!giveUp)keepBid(v);
    if(!giveUp&&c.wins){
        v.undo=[];
        voyageTurn("farewell");
    }else{
        v.previous=giveUp?[0]:bidRow(v);
        voyageTurn("lostbid");
    }
}
function launchPost(){
    const v=book.voyage,p=litPlan(v.thread,v.promise);
    if(v.page!=="ribbons"||!p.possible||!p.total)return;
    keepRoute(v,v.thread);
    v.casts=[];
    voyageTurn("nightpost");
}
function sealPost(){
    const v=book.voyage;
    if(v.page!=="nightpost")return;
    v.guest=litPlan(v.thread).reached;
    voyageTurn("longtable",{unfold:true});
}
function refly(){
    const v=book.voyage;
    if(v.page!=="longtable")return;
    v.last=v.thread.concat(v.promise);v.guest=0;v.knot=false;
    voyageTurn("ribbons");
}
function journeyCopy(chapter){
    const d=dayDiary();
    keepComfort(book,d);
    if(chapter===1)return d;
    // A clearly marked, valid example for a non-persistent chapter replay.
    // No synthetic first-day receipts are ever installed in the real diary.
    Object.assign(d,{story:5,phase:4,home:true,take:10,heat:1,sold:15,tray:[0,0,1,1]});
    Object.assign(d.dawn,{board:[2,2,1,1],prints:[[2,2,0]],wishes:31,
                spend:lampPrice,sent:true,departed:true,marks:[2,-2]});
    d.voyage=newVoyage(d);
    if(chapter===3){
        Object.assign(d.voyage,{boxes:[2,2,2,0],port:1,flags:3,page:"moonrise"});
        keepBid(d.voyage);
    }
    return readMorning(d);
}
let savedJourney=null;
function tryChapter(chapter){
    if(!port.ready||savedJourney||!Number.isInteger(chapter)||chapter<1||chapter>3)return;
    const copy=journeyCopy(chapter);
    savedJourney=book;loafSlot.practice=true;
    book=copy;safeResume();
}
function putBackJourney(){
    if(!savedJourney)return;
    book=savedJourney;savedJourney=null;loafSlot.practice=false;
    applyComfort();
}
function returnLabel(v){
    if(v.page==="longtable")return "翻看长桌合影";
    if(v.page==="nightpost")return "继续灯鲸夜航";
    return hasSailed(v)?"继续 · 两个心愿":"继续 · 清晨的送别";
}
