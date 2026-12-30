// The shopkeeper's book belongs to a separate journey. A morning reservation
// is an in-kind payment, never a cash receipt or a fifth free pastry.
const loafSlot={
    key:"windbell.bakery.v1",writing:false,next:null,sent:null,confirmed:"",revision:0,
    warning:"",error:"",classic:null,story:null,reading:null,loading:false,practice:false
};
const voyageFair=["早航日",5,2,"首班船的水手要带杏派出海，今天每只出五枚。"];
const leaves=["tray","pieces","model","cases","scales","stamp","sign","bill","offer","twins","plot"];
function blankPlan(){
    return {version:1,page:"tray",vars:0,aim:0,maps:[-1,-1,-1],ops:[0,0],
        rows:[-1,-1,-1,-1],chosen:-1,weights:[0,0],seal:false,
        settled:0,pledge:0,ribbon:false,auto:false,
        guess:0,matched:false,twins:0,stampDay:0,golden:0,firstTray:[0,0],reserve:0};
}
function trayFor(x,y){return Array(x).fill(0).concat(Array(y).fill(1))}
function reserved(d=book,day=d.day){
    return day===2&&d.plan?d.plan.reserve:0;
}
function ingredients(d=book,day=d.day){
    const paid=reserved(d,day);
    return [4-paid,6-paid];
}
function marketRate(day,d){
    return d.plan&&day===2?voyageFair:atlas.fairs[mod(day-1,atlas.fairs.length)];
}
function incomeFor(day,x,y,d=book){
    const f=marketRate(day,d);
    return x*f[1]+y*f[2];
}
function dayHigh(d=book,day=d.day){
    return best(day,...ingredients(d,day),-1,d);
}
function checkPlan(d,check,integer,tuple){
    const p=d.plan;
    check(p&&p.version===1&&leaves.indexOf(p.page)!==-1);
    check(integer(p.vars,0,3)&&integer(p.aim,0,2)&&tuple(p.maps,3,-1,2)&&tuple(p.ops,2,0,2));
    check(tuple(p.rows,4,-1,4)&&integer(p.chosen,-1,3)&&tuple(p.weights,2,0,3));
    check(typeof p.seal==="boolean"&&typeof p.ribbon==="boolean"&&typeof p.auto==="boolean");
    check(integer(p.settled,0,d.day)&&integer(p.stampDay,0,d.day));
    check(integer(p.pledge,0,2)&&integer(p.guess,0,20)&&integer(p.twins,0,3)&&tuple(p.firstTray,2,0,4));
    check(integer(p.reserve,0,2)&&p.reserve===(d.story>=4?10-d.first[2]:0));
    check(d.story>=3&&d.flour===1&&d.knead===1&&d.fruit===63);
    check(p.settled===d.day-1||p.settled===d.day&&d.phase===4);
    check(d.story<4||p.settled>=1);
    const nights=d.day-1+(d.phase===4?1:0);
    check(d.memo.length===min(nights,30)&&d.memo.every((v,i)=>v[0]===nights-i));
    check(nights?d.first.length===4:!d.first.length);
    check(d.day!==1||((d.story>=4)===(p.settled===1)));
    check(d.day!==1||!d.first.length||d.first[2]===d.take);
    check(!d.phase||d.phase===4||p.page==="tray");
    check(!p.auto||d.phase>0);
    const present=p.maps.filter(k=>k!==-1);
    check(new Set(present).size===present.length);
    check(!p.auto||p.seal&&d.day>1);
    check(!p.ribbon||d.day>=2&&p.settled>=2);
    const [flour,fruit]=ingredients(d),[a,b]=split(d.tray);
    check(a+b<=flour&&a*2+b<=fruit);
    check(p.rows.every((y,x)=>y===-1||y===rollLimit(x)));
    check(!p.seal||validModel(p)&&correctChoice(p)&&weighed(p));
    check(integer(p.golden,0,d.day)&&p.golden<=p.stampDay);
    check((d.heat===3)===(p.stampDay===d.day));
    check(typeof p.matched==="boolean"&&(!p.matched||p.guess===dayHigh(d,2).value&&(d.day>2||d.day===2&&d.phase===4)));
    check(!p.guess||d.day>=2);
    check(!p.twins||d.day>=3&&p.pledge&&(d.day>3||d.phase===4));
    check(!p.pledge||d.day>=3);
    check(d.day!==3||p.pledge||p.page==="offer"&&!d.phase&&!d.tray.length);
    if(d.day===2&&d.phase===4)check(p.matched===(d.take===p.guess&&d.take===dayHigh(d,2).value));
    check(p.firstTray[0]+p.firstTray[1]<=4&&2*p.firstTray[0]+p.firstTray[1]<=6);
}
function stockFirstThing(){
    Object.assign(book,{water:3,turns:[0,2,0],fruit:63,flour:1,knead:1});
    const p=book.plan;
    p.auto=false;p.page=book.day===2||book.day===3?"offer":"tray";
}
function noteTray(){
    const p=book.plan;
    if(!p||book.day!==1||book.phase!==0)return;
    p.firstTray=split();
    const [x,y]=p.firstTray;
    if(y===rollLimit(x))p.rows[x]=y;
}
function advanceSchool(){
    if(book.day<=3){
        openLoaf("offer");
    }else{
        toVillage(true);
        if(deliveries()&&deliveries().open>=0)mountWheel();
        toast("外婆把原料备好了。今天去哪儿，由你来定。","sun",3.7);
    }
}
function applyComfort(){
    document.documentElement.classList.toggle("still",book.calm);
    quality=book.detail===1?0:1;
    if(gfx)gfx.low=!quality;
    sampling.bad=0;sampling.thin=false;
    setAudioVolume(book.volume);resize();
}
// Read this slot only when the player opens the bakery. Interrupted scenery
// loads and day passes must never request a second save.
function findLoaf(){
    const slot=loafSlot;
    if(!port.store||slot.story)return null;
    if(!slot.reading)slot.reading=readVolume(slot.key).then(data=>{
        if(!data)return;
        const d=loadDiary(JSON.parse(data));
        if(!d.plan)throw Error("不是店长的手账");
        slot.story=d;slot.confirmed=data;
        if(stage.key==="cover")touchUp();
    }).catch(()=>{
        slot.error="店长手账没能读出。旧记录保留，这次只临时游玩。";
    });
    return slot.reading;
}
async function startLoaf(){
    if(!port.ready||loafSlot.loading||stage.key!=="cover"||loafSlot.classic||daypass.home)return;
    const slot=loafSlot;
    slot.loading=true;touchUp();
    const reading=findLoaf();
    if(reading)await reading;
    slot.loading=false;
    if(stage.key!=="cover"||daypass.home)return;
    slot.classic=book;
    resetTour();
    const fresh=!slot.story;
    if(fresh){
        slot.story=newDiary();
        keepComfort(book,slot.story);
    }
    book=slot.story;applyComfort();
    if(fresh||book.story<3){
        setStage("intro",{start:chime.angle});
        cue("dawn","harbor",.219);
    }else{
        landHere(...book.position);
        resumeLoaf();
    }
    const msg=slot.error||port.error||slot.warning;
    if(msg)toast(msg,"book",4.6);
}
// A second try has no write permission on either diary. Returning to
// the cover restores the original run even when the host offers no storage.
function anotherLoaf(){
    const slot=loafSlot;
    if(!slot.classic||!book.plan||book.day<2||slot.practice)return;
    remember();
    slot.practice=true;
    const copy=newDiary();
    keepComfort(book,copy);book=copy;
    resetTour();applyComfort();
    setStage("intro",{start:0});
    cue("dawn","harbor",.219);
    toast("这次重玩不存档。回到封面就能接着原来的进度。","book",4.2);
}
function visitCover(){
    if(daypass.home){leaveTrip(true);return}
    if(book.story)checkpoint();
    if(loafSlot.classic){
        book=loafSlot.classic;loafSlot.classic=null;loafSlot.practice=false;
        applyComfort();
    }
    resetTour();
    chime.angle=0;chime.pressed=false;
    setStage("cover");cue("dawn","harbor",.21);
}
function beginLoaf(){
    tintCurtain(0);
    landHere(-5.924,1.24,.32);
    book.plan=blankPlan();book.story=3;
    stockFirstThing();
    remember();
    dialogue("lin",[
        say("man","是麦粒脖子上的铃铛……咱们的风铃还是哑的。妈妈的船傍晚就到了。","listen","worry"),
        say("lin","陶叔说，补铃舌要十枚贝币。再添一枚，还能系一条红绸。","listen"),
        say("man","妈妈说，进港时先找那抹红。外婆，我想连红绸一起挣回来！","cheer","laugh"),
        say("lin","四团面、六颗杏，只开一炉。码头要一整炉，能做几只就收几只。小店长，你来配。","hand")
    ],()=>openLoaf("tray"),"shop","看看案板");
}
function resumeLoaf(){
    const p=book.plan;
    if(!p)return;
    if(book.day>3&&p.settled===book.day){toVillage(true);return}
    if(book.phase===1){setStage("oven");return}
    if(book.phase===2||book.phase===3){setStage("shop");return}
    if(book.phase===4&&p.settled===book.day){
        if(book.day===3&&methodPages.includes(p.page)){openLoaf(p.page);return}
        if(book.story===3){loafForge();return}
        if(book.story===4){mountChime();return}
        if(book.day<=3){supper(book.day===1);return}
    }
    if(book.day>3&&p.page==="tray"){toVillage(true);return}
    openLoaf(p.page);
}

// A late return to the paper shop never touches the packed tray. Only
// signing the order can advance production, and receipts are settled once.
function signLoaf(auto){
    const p=book.plan;
    if(!p||p.page!=="sign"||book.phase||!canPack())return;
    if(auto&&!(p.seal&&book.day>1))return;
    if(onWheels())mountWheel(false);
    p.auto=auto;p.page="tray";
    book.phase=1;
    playCue("stamp");haptic("medium");remember();
    setStage("oven");
}
function sellLoaf(){
    if(!book.plan||book.phase!==2)return;
    setStage("shop");
}
function harvestLoaf(){
    const p=book.plan;
    if(!p||!p.auto||book.phase<2||book.phase>3)return;
    if(book.phase===2)book.phase=3;
    for(let i=0;i<book.tray.length;i++)if(!(book.sold&(1<<i)))serve(i);
    playCue("paid",1.1);
    openLoaf("bill");
}
function loafForge(){
    if(!book.plan||book.story!==3||book.phase!==4)return;
    const short=10-book.take;
    dialogue("tao",[
        say("man",short?"卖了 "+book.take+" 枚。差的 "+short+" 枚，我用明早的甜卷还，行吗？":"十枚贝币，一枚也不少！","hand","ask"),
        say("tao",short?"好。明早 "+short+" 只甜卷，我跟船工们分。红绸先留在我这儿吧。":"我就知道你会来。你听，磨圆的铜片，也有自己的声音。","listen"),
        say("tao","你瞧，铜片上这朵杏花，是你妈妈小时候刻的。","hand")
    ],()=>{
        if(book.story!==3||book.coins<book.take)return;
        const p=book.plan;
        book.coins-=book.take;p.reserve=short;book.story=4;
        p.settled=1;p.page="tray";
        playCue("paid",1.214);
        checkpoint();mountChime();
    },"quay",short?"签下欠条，带风铃回家":"付清铜料，带风铃回家",{copper:true});
}
function settleLoaf(buy){
    const p=book.plan;
    if(!p||p.page!=="bill"||book.phase!==4||p.settled===book.day)return;
    if(book.day===1){loafForge();return}
    if(buy&&(p.ribbon||book.coins<1))return;
    p.page="tray";
    p.settled=book.day;
    if(buy){
        p.ribbon=true;book.coins--;playCue("drawer");haptic("medium");
    }
    if(book.day===3&&promiseKept())note(p.pledge===1?"mother-loaf":"bread-crew");
    checkpoint();
    if(buy){setStage("ribbon");return}
    eveningLoaf();
}
function promiseKept(){
    if(book.day!==3||!book.plan.pledge)return false;
    return book.plan.pledge===1?balance().dough>=1:book.tray.length===4;
}
function eveningLoaf(){
    const p=book.plan;
    if(book.day===3){
        const kept=promiseKept(),ma=p.pledge===1;
        const line=kept&&book.take<dayHigh().value?"学徒们都分到了。你守了约。少收的这几枚，能不能连同四份点心一起挣回来？":
            kept?ma?"留给我的那团面，我揉了只小海鸥。你小时候总从翅膀开始吃。":
            "四个学徒，一人一只。最小的那个把纸袋叠成了船，托我带给你。":
            book.take===dayHigh().value?"钱倒是收足了。下回开炉前，咱们把约好的事也一起写在单子上吧。":
            "没关系，船长也有算错潮水的时候。咱们翻一翻账，哪一步还能改呢？";
        dialogue("lan",[say("lan",line,"hand",kept?"laugh":"gentle"),
            say("man",p.twins===3&&kept&&book.take<12?"要是刚才就想到两派两卷，小船长们有得吃，外婆也能收满十二枚。":
                  p.twins===3&&kept?(ma?"留一团面，也能卖到十二枚。妈妈，这次我们一人一边翅膀。":"三只派也能卖十二枚，可那样就少一个人了。小船长们，明天见！"):
                  p.twins===3?"两盘明明能卖一样多。要是开炉前就想到，我也能守约了。":
                  p.seal?"我还会给自己算个上限。下次再差一枚，我就知道该不该换方子了。":
                  "最贵的点心，不一定最挣钱。下回我也想试着把这笔账算明白。","cheer","laugh")
        ],()=>supper(),"porch","一起吃晚饭",{gift:kept?(ma?"GullBun":"FoldedBoat"):null});
    }else if(book.day===2)supper();
    else {toVillage(true);toast("收店了。可以串门，也可以回家吃晚饭。","sun")}
}
routes.ribbon={
    enter(s){
        routes.chime.enter(s);
        s.free=true;s.sway=.066;s.angle=.23;s.velocity=1.51;
        playCue("strike",.95);scatter(view.w*.55,view.h*.45,true);
    },
    frame:chimeFrame,
    html(){
        return promptTray("妈妈把红绸系在了风铃上。「下次还没听见铃声，我就能看见家了。」",
            action("evening","一起回家","heart","gold"));
    },
    action(id){if(id==="evening"||id==="leave")eveningLoaf()}
};
function fastCounter(s){
    if(!book.plan||!book.plan.auto)return;
    if(book.phase===2&&!s.open)raiseWindow(1);
    if(book.phase===3&&s.tx===-1&&s.age-s.welcome>.64){
        const i=book.tray.findIndex((kind,j)=>kind===s.want&&!(book.sold&(1<<j)));
        if(i!==-1)offer(i);
    }
}
function dinnerNote(){
    const p=book.plan;
    if(book.day===1)return p.reserve?"明早留 "+p.reserve+" 只甜卷还陶叔。剩下的才是我的生意。":
        "修铃的钱两清了。妈妈，等我把红绸也挣回来。";
    if(book.day===2)return p.ribbon?"今天，屋檐下多了一抹红。":"陶叔把那条红绸留在了抽屉里。";
    if(book.day===3)return promiseKept()?p.pledge===1?"妈妈那只面团小海鸥，少了一边翅膀。":"四个空纸袋，叠出一支小船队。":"今天的账，明早还能翻来看。";
    return "";
}
