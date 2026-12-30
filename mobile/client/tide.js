// A day is a transaction. Baking locks the tray, serving a pastry transfers
// its price once. Repair is separate so a walk to the beach always works.
const routes={};
// Populated only by the independent, one-day build before boot.
let daybreak=null;
const goods=["杏派","甜卷"];
const goodsMesh=["Pie","Roll"];
const guests=["pu","su","gu","lin"];
function blankDay(){
    return {water:0,bloom:0,honey:0,poured:0,turns:[3,0,1],flour:0,fruit:0,fallen:0,knead:0,tray:[],trim:[],phase:0,
        sold:0,take:0,heat:0,shells:0,smile:0,spin:0,flights:0,visits:0,steps:0};
}
function newDiary(){
    return Object.assign(blankDay(),{
        format:1,day:1,story:0,coins:0,spare:0,rings:0,hung:false,choice:0,home:false,
        garden:[],nightHoney:0,rosettes:0,outfit:[0,0,0],letters:0,stamps:0,pet:0,petDay:0,first:[],sails:[],memo:[],
        position:[-.275,-.14,0],score:0,prizes:[],volume:1,haptics:true,calm:false,
        detail:0,guide:true,stickMode:0,bonus:0,flavor:0,flags:[],night:false,
        expeditions:{},lastMarket:0
    });
}
function loadDiary(record){
    if(daybreak)return daybreak.read(record);
    if(record&&record.dawn)throw Error('另一册手记');
    const d=newDiary();
    const integer=(n,lo,hi)=>Number.isSafeInteger(n)&&n>=lo&&n<=hi;
    const array=(row,n)=>Array.isArray(row)&&row.length<=n;
    function check(ok){if(!ok)throw Error("手记需要原版本查看")}
    check(record&&record.format===1&&typeof record==='object');
    for(const key of Object.keys(d)){
        if(!Object.prototype.hasOwnProperty.call(record,key))continue;
        const value=record[key];
        if(Array.isArray(d[key]))check(Array.isArray(value));
        else if(typeof d[key]==="number")check(Number.isFinite(value));
        else check(typeof value===typeof d[key]&&value!==null);
        d[key]=value;
    }
    check(integer(record.story,0,5)&&integer(record.day,1,1000000));
    check(integer(d.stickMode,0,2));
    check(integer(d.coins,0,1e9)&&integer(d.spare,0,1e8)&&integer(d.rings,0,3));
    check(array(d.tray,4)&&d.tray.every(k=>k===0||k===1)&&d.tray.reduce((n,k)=>n+2-k,0)<=6);
    check(array(d.trim,4)&&d.trim.length===d.tray.length&&d.trim.every(k=>integer(k,0,4)));
    check(integer(d.fruit,0,63)&&integer(d.shells,0,511)&&integer(d.water,0,3));
    check(d.turns.length===3&&d.turns.every(x=>integer(x,0,3)));
    check(integer(d.phase,0,4)&&integer(d.sold,0,15)&&d.sold<(1<<d.tray.length));
    check(!d.phase||d.tray.length>0);
    check(d.phase!==4||d.sold===(1<<d.tray.length)-1);
    check(d.position.length===3&&d.position.every(n=>Number.isFinite(n)&&abs(n)<100));
    check(array(d.garden,32)&&d.garden.every(s=>array(s,5)&&s.length>=4&&s.every(Number.isFinite)&&integer(s[0],0,7)));
    check(array(d.memo,48)&&d.memo.every(s=>array(s,14)&&s.every(Number.isFinite)));
    check(array(d.flags,100)&&d.flags.every(k=>typeof k==="string"&&k.length<50));
    check(array(d.prizes,48)&&d.prizes.every(k=>typeof k==="string"&&k.length<50));
    check(integer(d.detail,0,2)&&d.volume>=0&&d.volume<=1);
    // Amounts can reach array lengths and animation counters. Validate
    // every nested collection before allowing even an autosave to run.
    const row=(a,n)=>Array.isArray(a)&&a.length===n;
    const tuple=(a,n,lo,hi)=>row(a,n)&&a.every(k=>integer(k,lo,hi));
    if(record.plan!==undefined){d.plan=record.plan;checkPlan(d,check,integer,tuple)}
    const receipt=(a,b,total,day)=>integer(a,0,3)&&integer(b,0,4)&&a+b<=4&&2*a+b<=6&&
        a+b<=4-reserved(d,day)&&2*a+b<=6-reserved(d,day)&&
        (a+b===4-reserved(d,day)||2*a+b===6-reserved(d,day))&&incomeFor(day,a,b,d)===total;
    check(integer(d.fallen,0,7)&&integer(d.heat,0,3)&&integer(d.stamps,0,31));
    check(integer(d.smile,0,6)&&integer(d.bloom,0,14)&&integer(d.letters,0,7));
    check(integer(d.knead,0,1)&&integer(d.flour,0,1)&&integer(d.take,0,100));
    check(integer(d.pet,0,1e9)&&integer(d.petDay,0,d.day)&&integer(d.honey,0,3e6));
    check(d.steps>=0&&integer(d.score,0,1e8)&&array(d.sails,64));
    check(d.home===(d.story===5)&&(!d.rings||d.hung)&&(!d.hung||d.story>=4));
    check(d.day===1||d.home);
    check(!d.knead||d.flour&&d.fruit===63);
    check(!d.tray.length||d.knead);
    check(d.phase>=3||!d.sold);
    check(d.phase!==3||count(d.sold)<d.tray.length);
    const [a,b]=split(d.tray);
    check(!d.phase||receipt(a,b,incomeFor(d.day,a,b,d),d.day));
    check(d.tray.reduce((n,k,i)=>n+((d.sold&(1<<i))?marketRate(d.day,d)[k+1]:0),0)===d.take);
    check(!d.first.length||row(d.first,4)&&receipt(d.first[0],d.first[1],d.first[2],1)&&integer(d.first[3],0,3));
    check(d.memo.every(item=>{
        if(!row(item,6))return false;
        const [night,pies,rolls,sum,high,fire]=item;
        return integer(night,1,d.day)&&receipt(pies,rolls,sum,night)&&high===dayHigh(d,night).value&&integer(fire,0,3);
    }));
    check(d.garden.length<=16&&d.garden.every(([k,x,z,yaw,spent])=>
        abs(x-plot.x)<=plot.wide&&abs(z-plot.z)<=plot.deep&&abs(yaw)<=TAU+.01&&
        (spent===undefined||integer(spent,0,yardItems[k][2]))));
    const e=d.expeditions;
    check(typeof e==="object"&&!Array.isArray(e));
    const has=k=>Object.prototype.hasOwnProperty.call(e,k);
    const fields="quote tickets seats shows pawPaid pinned supper previous hold members serving batch surprise bags leaves riding cellar vials perfect".split(" ");
    check(Object.keys(e).every(k=>fields.includes(k)));
    for(const [key,limit] of [["shows",8],["tickets",31],["bags",1e9],["leaves",63],["perfect",127]]){
        if(has(key))check(integer(e[key],0,limit));
    }
    for(const k of ["pawPaid","riding"])if(has(k))check(typeof e[k]==="boolean");
    if(has("pinned"))check(Number.isFinite(e.pinned)&&e.pinned>=0&&e.pinned<=9999.9);
    if(has("seats"))check(tuple(e.seats,4,0,3)&&new Set(e.seats).size===4);
    if(has("quote"))check(tuple(e.quote,2,0,6));
    const coupons=v=>tuple(v,6,0,2);
    for(const k of ["hold","members"])if(has(k))check(coupons(e[k]));
    const manifest=(v,n)=>row(v,n)&&integer(v[0],1,d.day)&&coupons(v[1])&&inspectList(timetable(v[0]),v[1]).valid;
    if(has("previous"))check(manifest(e.previous,2));
    if(has("supper"))check(manifest(e.supper,2)&&e.supper[0]===d.day);
    if(has("serving")){
        check(row(e.serving,2)&&coupons(e.serving[0]));
        const meal=inspectList(timetable(d.day),e.serving[0]);
        check(meal.valid&&integer(e.serving[1],0,63)&&!(e.serving[1]&~meal.mask));
    }
    if(has("batch")){
        check(manifest(e.batch,5));
        const [night,picks,sent,answered,due]=e.batch;
        const mask=inspectList(timetable(night),picks).mask;
        check(integer(sent,0,63)&&integer(answered,0,63)&&!(sent&~mask)&&!(answered&~sent)&&integer(due,0,100));
    }
    if(has("surprise")){
        check(row(e.surprise,3)&&integer(e.surprise[0],1,d.day)&&integer(e.surprise[1],0,5)&&integer(e.surprise[2],1,2));
    }
    if(has("cellar"))check(array(e.cellar,7)&&e.cellar.every((q,k)=>recipeOK(k,q)));
    if(has("vials")){
        const ship=(e.cellar||[]).length;
        check(ship<7&&recipeOK(ship,e.vials));
    }
    check(validEmbroidery(d,integer));
    if(e.riding&&(!d.home||d.phase===1||d.phase===2))e.riding=false;
    return d;
}
let book=newDiary();
let stage={key:"cover",age:0,seq:0};
let changed=true, input=null, partner=null, uiAge=0;
const flowerNames=['白雏菊','虞美人','薰衣草'];
function setStage(key,data={}){
    if(!routes[key])throw Error('缺少场景 '+key);
    forgetFinger(input);forgetFinger(partner);
    input=null;partner=null;
    const leave=routes[stage.key].leave;
    if(leave)leave(stage);
    stage=Object.assign({key,age:0,seq:stage.seq+1},data);
    changed=true;uiAge=0;
    const route=routes[key];
    if(route.still)hideToast();
    if(route.enter)route.enter(stage);
    if(artReady)startClock();
}
function touchUp(){changed=true;if(artReady)startClock()}
function count(bits){
    let n=0;
    while(bits>0){n++;bits&=bits-1}
    return n;
}
function noted(key){return book.flags.indexOf(key)>=0}
function note(key){
    if(noted(key))return false;
    book.flags.push(key);
    return true;
}
function fair(day=book.day){return marketRate(day,book)}
function pricing(k,day=book.day){return fair(day)[k+1]}
function split(row=book.tray){
    let pie=0;
    for(const k of row)pie+=k===0?1:0;
    return [pie,row.length-pie];
}
function balance(row=book.tray){
    const [a,b]=split(row);
    const r=reserved();
    return {dough:(book.flour?4:0)-r-a-b,fruit:count(book.fruit)-r-2*a-b,amount:a*pricing(0)+b*pricing(1),pie:a,roll:b};
}
function best(day=book.day,dough=4,fruit=6,order=-1,diaryRecord=book){
    let value=-1,plans=[];
    for(let a=0;a<=dough;a++)for(let b=0;b<=dough-a;b++){
        if(2*a+b>fruit||(order===0&&!a)||(order===1&&!b))continue;
        const profit=incomeFor(day,a,b,diaryRecord);
        if(profit>value){value=profit;plans=[]}
        if(profit===value)plans.push([a,b]);
    }
    return {value,plans};
}
function canPack(){
    const b=balance();
    return book.phase===0&&book.tray.length>0&&(!b.dough||!b.fruit);
}
function shape(k,i=-1){
    if(book.phase||!book.flour||book.fruit!==63||!book.knead)return false;
    if(k!==-1&&k!==0&&k!==1)return false;
    const b=balance();
    if(i<0){
        if(k<0||b.dough<=0||b.fruit<2-k)return false;
        book.tray.push(k);book.trim.push(0);
    }else if(i>=book.tray.length)return false;
    else if(k<0){book.tray.splice(i,1);book.trim.splice(i,1)}
    else if(b.fruit+k-book.tray[i]<0)return false;
    else book.tray[i]=k;
    return true;
}
function reshape(i,j=-1){
    if(book.phase||i<0||i>=book.tray.length)return false;
    if(j===-1){
        if(book.tray[i]!==0||book.tray.length>=4-reserved())return false;
        book.tray[i]=1;book.tray.push(1);book.trim.push(0);
        note("split");
    }else{
        if(i===j||j<0||book.tray[i]!==1||book.tray[j]!==1)return false;
        book.tray[j]=0;
        book.trim[j]=book.trim[j]||book.trim[i];
        book.tray.splice(i,1);book.trim.splice(i,1);
        note("merge");
    }
    return true;
}
function serve(slot,glazed=false){
    if(book.phase!==3||slot<0||slot>=book.tray.length||(book.sold&(1<<slot)))return 0;
    if(glazed){
        const order=count(book.sold);
        if(!canGlaze(order))return 0;
        book.poured|=1<<order;
        book.rosettes+=nectarOrders()[order][1];
    }
    const value=pricing(book.tray[slot]);
    book.take+=value;book.coins+=value;
    book.sold|=1<<slot;
    if(count(book.sold)===book.tray.length){
        book.phase=4;
        if(book.plan)book.plan.page="bill";
        const [a,b]=split();
        if(book.day===1)book.first=[a,b,book.take,book.heat];
        const optimum=dayHigh().value;
        book.memo.unshift([book.day,a,b,book.take,optimum,book.heat]);
        if(book.memo.length>30)book.memo.length=30;
        book.score+=book.take;
        if(book.take===optimum){
            book.stamps|=1<<((book.day-1)%5);
            if(book.plan&&book.day===2&&book.plan.guess===book.take){
                book.plan.matched=true;book.rosettes++;
            }
            if(book.plan&&book.day===3)book.plan.twins=a===3?1:2;
        }
    }
    checkpoint();
    return value;
}
function tomorrow(){
    if(book.phase!==4||!book.home)return;
    morningBags();
    book.day++;
    Object.assign(book,blankDay());
    book.bloom=book.nightHoney;book.nightHoney=0;book.honey=count(book.bloom);
    if(book.day>1){book.water=3;book.turns=[0,2,0]}
    book.position=[-2.975,2.534,.071];book.night=false;
    book.bonus=0;
    if(book.plan)stockFirstThing();
    checkpoint();
}
function coinGap(){return max(0,10-book.coins)}
function collecting(){return book.story>=3&&book.phase===0&&(!book.flour||book.fruit!==63)}
function job(){
    const morning=breakfastJob();
    if(morning)return morning;
    if(book.story===1)return ["lin","去找外婆","她在面包房窗前等你"];
    if(book.story===2)return ["tao","给陶叔送海盐包","到南边的码头去，趁它还热"];
    if(book.phase===4){
        if(book.story===3){
            if(book.plan)return ["tao","去见陶叔","修铃的账，今天结清或明早还卷"];
            if(coinGap()>book.spare)return ["shell","去海边找陶贝","还差 "+(coinGap()-book.spare)+" 枚，一只陶贝能换一枚"];
            return ["tao","去码头换铃舌","带上十枚贝币和麦粒"];
        }
        if(book.story===4)return ["bell",book.rings===3?"去看归航的船":"让风铃响三声",book.hung?"还要再摇 "+(3-book.rings)+" 声":"把杏花朝向海面"];
        return ["home","回家吃晚饭","也可以再逛逛，或者布置小院"];
    }
    if(book.plan&&!book.phase)return ["table","今天的生意","杏派 "+pricing(0)+" 枚 · 甜卷 "+pricing(1)+" 枚"];
    if(book.water!==3)return ["sluice","接通山上的水槽","转动三段木槽，把水引向磨坊"];
    if(!book.flour&&(!book.fruit||book.fruit===63))return ["mill","到水磨取面粉","磨好一袋，能揉四个面团"];
    if(book.fruit!==63)return ["tree","去东边的杏林","收集杏子　"+count(book.fruit)+" / 6"];
    if(!book.flour)return ["mill","到水磨取面粉","磨好一袋，能揉四个面团"];
    if(book.phase===0)return ["table",book.knead?"去案板排盘":"回面包房揉面","今天杏派 "+pricing(0)+" 枚，甜卷 "+pricing(1)+" 枚"];
    if(book.phase===1)return ["oven","送进砖炉烘烤","提着烤盘，到案板左边"];
    return ["counter","在窗前开店","还有 "+(book.tray.length-count(book.sold))+" 份点心等人来取"];
}
