// Six households on two streets. Keys, coupons, budgets and preorders are
// exported from vouchers.gd together with the poses. Never round a ratio.
const emptyInvites=()=>[0,0,0,0,0,0];
function timetable(day){
    const line=atlas.rides,k=mod(day-1,line.days.length);
    return {day,asks:line.orders[k],shops:line.shops,rules:line.days[k]};
}
function inspectList(line,picks){
    const [dough,rolls,pies,larger,pair]=line.rules;
    let orders=0,hill=0,quay=0,buns=0,tarts=0,mask=0;
    const issues=[];
    for(let i=0;i<6;i++){
        const k=picks[i];
        if(!k)continue;
        const n=line.asks[i][k-1];
        if(!n)issues.push(actorName[line.shops[i]]+"只收"+goods[2-k]+"券。");
        orders+=n;
        if(i>=3)quay++;else hill++;
        if(k===1)buns++;else tarts++;
        mask|=1<<i;
    }
    const used=buns+2*tarts,seats=buns+tarts;
    if(seats>4)issues.push("只有四个座位，得收回 "+(seats-4)+" 张券。");
    if(used>dough)issues.push("还差 "+(used-dough)+" 份面团。把杏派换成甜卷呢？");
    if(buns>rolls||tarts>pies)issues.push(buns>rolls?"甜卷券只有 "+rolls+" 张。":"杏派券只有 "+pies+" 张。");
    if(!seats)issues.push("点街坊换券，两条街各请至少一人。");
    else if(!hill||!quay)issues.push("还要请一位"+(hill?"港口":"山坡")+"的街坊。");
    if(pair&&picks[5]&&!picks[1])issues.push("阿浦想和阿穗同车。要不要也请她？");
    if(larger*(quay-hill)<0)issues.push((larger>0?"港口":"山坡")+"至少要占一半座位。");
    return {orders,hill,quay,buns,tarts,used,seats,mask,issues,valid:!issues.length};
}
function partyOptions(line){
    let bestOrder=-1,legal=0;
    const peaks=[0,0,0,0,0],plans=[];
    for(let code=0;code<729;code++){
        const picks=[];
        let left=code;
        for(let i=0;i<6;i++){picks.push(left%3);left=floor(left/3)}
        const {orders,seats,valid}=inspectList(line,picks);
        if(!valid)continue;
        legal++;
        peaks[seats]=max(peaks[seats],orders);
        if(orders>bestOrder){bestOrder=orders;plans.length=0}
        if(orders===bestOrder)plans.push(picks);
    }
    return {peak:bestOrder,legal,peaks,plans};
}
function layoutOf(picks){
    const seats=[];
    picks.forEach((k,i)=>{if(k)seats.push(i)});
    if(seats.length===2)seats.unshift(-1);
    else if(seats.length===3)seats.splice(2,0,-1);
    while(seats.length<4)seats.push(-1);
    seats.length=4;
    seats.push(6);
    return seats;
}
function saveDinner(s){
    if(s.practice)return;
    const log=book.expeditions;
    if(s.mode==="seats"){
        log.hold=s.picks.slice();
        delete log.serving;
    }
    if(s.mode==="dine")log.serving=[s.picks.slice(),s.served];
    checkpoint();
}
function boardNow(s){
    if(!s.row.valid){
        toast(s.row.issues[0],"note");
        playCue("jam",.596);return;
    }
    s.mode="dine";s.served=0;s.at=s.age;
    s.focus=-1;
    s.train=-1.84;
    saveDinner(s);playCue("whistle",.71);haptic("medium");touchUp();
}
function storePreorder(s){
    if(s.served!==s.row.mask||s.mode!=="dine"||!s.row.valid)return;
    const log=book.expeditions;
    if(!s.practice&&(!log.supper||log.supper[0]!==book.day)){
        log.supper=[book.day,s.picks.slice()];
        log.members=log.members||emptyInvites();
        s.picks.forEach((k,i)=>{if(k)log.members[i]=k});
        delete log.hold;delete log.serving;
        checkpoint();
    }
    s.mode="receipt";s.at=s.age;touchUp();
    playCue("paid",.789);haptic("medium");scatter(view.w*.5,view.h*.47,true);
}
function breakfastCredit(qty){
    return floor((qty+mod(book.expeditions.bags||0,4))/4);
}
function morningBags(){
    // Only the previous evening's signed manifest can create a credit.
    const log=book.expeditions;
    delete log.hold;delete log.serving;
    if(!log.supper||log.supper[0]!==book.day)return;
    const picks=log.supper[1],meal=inspectList(timetable(book.day),picks);
    if(!meal.valid)return;
    const due=breakfastCredit(meal.orders);
    book.coins+=due;
    log.bags=(log.bags||0)+meal.orders;
    if(log.bags>=100&&log.bags-meal.orders<100){
        log.surprise=hundredth(book.day,picks,log.bags-meal.orders);
    }
    if(mod(book.day-1,5)===4&&meal.mask===29)note("reunion");
    log.previous=log.supper;
    log.batch=[book.day,picks.slice(),0,0,due];
    delete log.supper;
}
function visitDining(){
    const board=()=>{note("dining");checkpoint();setStage("dining")};
    if(noted("dining")){board();return}
    dialogue("pu",[
        say("pu","早上送信，六家人都追着问我，明天有没有你家的点心。","wave","laugh"),
        say("man","让我想想……要是请他们来车上试吃，就知道明天烤多少了！","cheer","laugh"),
        say("pu","四个空座位。谁拿甜卷券，谁拿杏派券？我把各家的预订单都抄下来了。","hand"),
        say("man","这次算试吃的小面团。甜卷用一份，派用两份。车票给我，我来邀请！","listen")
    ],board,"shop","去车站");
}
function turnTicket(s,i){
    const picks=s.picks.slice();
    let k=picks[i];
    do{k=(k+1)%3}while(k&&!s.line.asks[i][k-1]);
    picks[i]=k;return picks;
}
function assignTicket(s,picks,history=true){
    if(s.mode!=="seats"||s.picks.join()===picks.join())return;
    if(history){s.undo.push(s.picks);if(s.undo.length>30)s.undo.shift()}
    const valid=s.row.valid;
    s.row=inspectList(s.line,picks);s.picks=picks;s.layout=layoutOf(picks);
    s.at=s.age;
    if(s.row.valid&&!valid)playCue("tinkle",.616);
    else playCue("punch",.68,1+s.row.seats*.067);
    haptic();saveDinner(s);touchUp();
}
function ticketCell(s,i){
    const asks=s.line.asks[i],k=s.picks[i],name=actorName[s.line.shops[i]];
    const item=(v,j)=>'<em class="'+(k===j+1?"picked":v?"":"void")+'">'+icon(j?"pie":"roll")+(v||"—")+'</em>';
    const prev=book.expeditions.previous;
    const wanted=prev&&prev[0]===book.day-1&&!prev[1][i];
    const named=name+'，'+(k?goods[2-k]+"券":"未发券")+'，甜卷 '+asks[0]+' 袋，杏派 '+asks[1]+' 袋';
    return keyButton("guest"+i,'<b>'+(wanted?icon("seed"):"")+name+'</b><span>'+asks.map(item).join("")+'</span>',"",
        'coupon coupon-'+k,'aria-label="'+named+'" aria-pressed="'+!!k+'" id="pass'+i+'"');
}
function guestUnder(p){
    for(let i=0;i<6;i++){
        const cell=$('pass'+i);
        if(!cell)continue;
        const box=cell.getBoundingClientRect();
        if(p.x>=box.left&&p.x<box.right&&p.y>=box.top&&p.y<box.bottom)return i;
    }
    return -1;
}
function tradeTicket(s,p){
    const j=guestUnder(p);
    p.handled=true;
    if(p.into===j)return;
    if(p.into>=0)$("pass"+p.into).classList.remove("recipient");
    p.into=j;p.exchange=null;
    let hint="拖到另一位街坊的名字上换券";
    if(j>=0&&p.from!==j){
        $("pass"+j).classList.add("recipient");
        const next=s.picks.slice();
        next[j]=s.picks[p.from];next[p.from]=s.picks[j];
        const a=inspectList(s.line,next);
        if(!next.every((k,i)=>!k||s.line.asks[i][k-1]))hint=a.issues[0];
        else{
            const gap=a.orders-s.row.orders;
            p.exchange=next;
            hint="换后 "+a.orders+" 袋"+(gap!==0?"（"+(gap>0?"＋":"−")+abs(gap)+"）":"")+
                (a.valid?" · 松手换券":" · "+a.issues[0]);
        }
    }
    setText("invitation",hint);
}
function inviteHint(s){
    if(!s.row.valid)return s.row.issues[0];
    if(noted("oldcoach")&&s.row.mask===29&&mod(book.day-1,5)===4)return "头班车的四位都来了，明早共 "+((book.expeditions.bags||0)+s.row.orders)+" 袋。";
    if(noted("oldcoach")&&((book.expeditions.bags||0)>=49&&book.expeditions.bags<100)&&mod(book.day-1,5)>=3)
        return "明早共 "+(book.expeditions.bags+s.row.orders)+" / 100 袋。长夏节还记得约定吗？";
    const old=book.expeditions.previous;
    if(old&&old[0]===book.day-1){
        const n=count(inspectList(timetable(old[0]),old[1]).mask|s.row.mask);
        return "两晚共请到 "+n+" 家。小叶子是昨晚没来的人。";
    }
    return s.row.orders===s.options.peak?"阿浦说，这一班的预订不会更多了！":"拖一张券给另一个人，能多订几袋？";
}
function couponHtml(s){
    const row=s.row,rule=s.line.rules;
    const stat=(label,value,limit)=>'<b'+(value>limit?' class="excess"':'')+'>'+label+' '+value+'/'+limit+'</b>';
    const guests=i=>'<div class="street-row"><strong>'+(i?"港口":"山坡")+'</strong>'+[i,i+1,i+2].map(k=>ticketCell(s,k)).join("")+'</div>';
    return '<div class="task-fade"></div><section class="booking">'+
        '<div class="stock">'+stat("座",row.seats,4)+stat("面团",row.used,rule[0])+stat("卷",row.buns,rule[1])+stat("派",row.tarts,rule[2])+'</div>'+
        '<div class="passbook">'+guests(0)+guests(3)+'</div>'+
        '<p id="invitation">'+inviteHint(s)+'</p>'+
        '<div class="booking-actions">'+roundButton("rules","book","试吃约定")+
        roundButton("undo","again","撤销上次发券")+roundButton("tin","star","陶叔的头班车")+action("ride",s.practice?"试乘":"招呼上车","go",row.valid?"gold":"")+'</div></section>';
}


function diningHtml(s){
    const seat=s.mode==="seats",dine=s.mode==="dine";
    const log=book.expeditions,qty=s.row.orders;
    const title=hudTitle(s.practice?"餐车试乘":"纸鸢号",meter(seat?"预订 "+qty+" 袋":dine?"送到 "+count(s.served)+" / "+s.row.seats:qty+" 袋","roll"),seat?"side-title":"");
    if(seat)return title+couponHtml(s);
    if(dine){
        const choices=s.layout.map(i=>i<0||i===6||s.served&(1<<i)?"":tapPoint("meal"+i,actorName[s.line.shops[i]],s.picks[i]===1?"roll":"pie","meal"+(s.focus===i?" token-here":""))).join("");
        const near=s.focus>=0,arrived=near&&abs(s.train-seatX(s.layout.indexOf(s.focus)))<.027;
        const next=s.passing>=0?"接好啦！":near?
            (arrived?"点小火车递给"+actorName[s.line.shops[s.focus]]:"点心在路上啦"):
            "点客人叫车，也可以沿餐桌拖动小火车。";
        return title+choices+promptTray(next,roundButton("adjust","again","重排座位")+
            action("offer",near?"送"+goods[2-s.picks[s.focus]]:"叫小火车",near?s.picks[s.focus]===1?"roll":"pie":"bell",arrived?"gold":""));
    }
    const orig=log.supper?inspectList(s.line,log.supper[1]).orders:0;
    const reward=s.practice?"试乘预订 "+qty+" 袋。今晚原单仍是 "+orig+" 袋。":
        "明早送 "+qty+" 袋，能收 "+breakfastCredit(qty)+" 枚。余下 "+mod((log.bags||0)+qty,4)+" 袋记入下次。";
    return title+promptTray(reward,keyButton("compare","看票根","note","small")+
        keyButton("adjust","试一回","again","small")+action("leave","回镇上","go","gold"),"shortcuts");
}
function receiptComparison(s){
    const log=book.expeditions,last=log.previous;
    const row=s.row,opt=s.options,done=s.mode==="receipt";
    const [n,b,t,region,pair]=s.line.rules;
    const duet=last&&last[0]===book.day-1?inspectList(timetable(last[0]),last[1]):null;
    const letter=done?"同行的约定":"各家的试吃单";
    const timing=duet?'<div class="formula"><h3>听过两次车铃的人家</h3>'+
      '<p>昨晚 '+duet.orders+' 袋，今晚 '+row.orders+' 袋。两晚共有 '+count(duet.mask|row.mask)+' 家上过车。</p>'+
      '<p>先争取最多的预订，再从并列的名单里挑一家，让更多人听到车铃。已经上过两次车的街坊只算一次。</p></div>':"";
    const lead='<div class="journal-letter"><h2>'+letter+'</h2><p>四个客座，两条街都得有人。点名字依次换券、收回。拖到另一个人身上能一起交换。</p></div>'+
        '<p class="note-p">卷券 '+b+' 张，派券 '+t+' 张。甜卷试吃一份，杏派两份，一共只有 '+n+' 份面团。名字下方是收到券后愿意订的袋数。横杠表示不订。</p>'+
        '<p class="note-p">'+(region?(region>0?"港口":"山坡")+"客人至少占一半。":"两条街人数随意。")+
        (pair?"阿浦要和阿穗同车，她自己来没关系。":"阿浦今天可以独自上车。")+
        '每四袋换一枚贝币，余数累积。送完车上最后一份就下单，明早结算。试乘可以重来，不再收钱。</p>';
    const report=done?'<div class="formula"><h3>'+fair()[0]+' · 纸鸢号</h3>'+
        s.picks.map((k,i)=>k?'<p>'+actorName[s.line.shops[i]]+'　'+goods[2-k]+'券　'+s.line.asks[i][k-1]+' 袋</p>':"").join("")+
        '<b>合计 '+row.orders+' 袋 · 最多 '+opt.peak+' 袋</b>'+
        '<p>每家可选不来、甜卷或杏派。逐一核对 3⁶ ＝ 729 种名单，有 '+opt.legal+' 种能开车。这样的一次选或不选，就能用 0 和 1 来记。</p>'+
        '<p>请两人最多 '+opt.peaks[2]+' 袋，三人 '+opt.peaks[3]+' 袋，四人 '+opt.peaks[4]+' 袋。'+
        (opt.peaks[3]>opt.peaks[4]?"留个空座给麦粒吧。省下的面团让更多人吃到杏派。":"有 "+opt.plans.length+" 种名单并列第一。")+'</p></div>':"";
    return pageShell("试吃车票",meter(fair()[0],"star"),report+timing+lead+
      leafToggle("leave","回到餐车",true),"","writing");
}
routes.stubs={
    still:true,frame(){},html:s=>receiptComparison(s.returnTo),hud:layPage,
    action(id){if(id==="leave")setStage("dining",{resume:stage.returnTo})}
};
function seatX(index){return 1.84-.92*index}
function serveSeat(s,i){
    if(s.mode!=="dine"||s.passing>=0||!s.picks[i]||(s.served&(1<<i)))return;
    const near=abs(s.train-seatX(s.layout.indexOf(i)))<.069;
    if(s.focus!==i||!near){
        s.focus=i;s.called=s.age;
        playCue("ding",.619,.91+.061*i);haptic();touchUp();
        return;
    }
    s.passing=i;s.sent=s.age;
    touchUp();playCue("slide",.674);haptic();
}
function offerNext(s){
    const n=s.focus>=0?s.focus:s.layout.find(i=>s.picks[i]&&!(s.served&(1<<i)));
    if(n!==undefined)serveSeat(s,n);
}
function coachScene(r,t,run,speed){
    r.start(t,.548+.097*sin(run*.271),0);
    r.backdrop();
    vista(r,t);
    for(let i=0;i<5;i++){
        const d=mod(i*7.984-run+20,39.92)-20;
        if(!camera.inView(d,1.037,6.031,4))continue;
        const z=7.4+3.236*sin(i*3.91);
        r.prop("Rock"+i%3,trs(d,-.649,z,i,3.051,0,0,1.896,3.125));
        if(i===1||i===4)r.prop(i===1?"Beacon":"WindmillLo",trs(d,.016,z,i===1?3.157:2.468,.903));
        else if(i===2)r.prop("Yacht",trs(d+1.552,-.451,z-1.412,-1.157,.834));
        else{
            r.prop("Italian",trs(d,.02,z,i,1.226));
            r.prop("Bush",trs(d-.833,.01,z-.032,i,.874));
        }
    }
    r.prop("Skiff",trs(mod(26-run-.894*t,40)-20,-.408+.029*sin(2.3*t),11.341,1.263,.912));
    for(let j=-3;j<=3;j++){
        const foot=1.86*j-mod(run+.93,1.86)+.93;
        for(const z of [-.647,.647]){
            r.prop("Post",trs(foot,-.644,z,0,1.768,0,0,.444,1.768));
        }
    }
    const railHeight=.214;
    for(let j=-1;j<=1;j++){
        r.prop("Modelrail",trs(j*11.286-mod(run+5.643,11.286)+5.643,-railHeight,0,0,4.15,0,0,railHeight/.029,10.67));
    }
    for(const x of [-1.465,1.465]){
        const m=trs(x,.23,0);
        r.prop("Bogie",m);
        for(const sign of [-1,1])r.prop("Mailwheel",product(m,trs(0,0,.56*sign,0,1,0,-run/.23)));
    }
    const bounce=.003+speed*.006*sin(7.21*t);
    const root=trs(0,bounce,0);
    r.prop("DiningCar",root);r.prop("DiningAwning",root);
    r.prop("DinnerFlag",product(root,trs(-1.741,2.658,0,.139*sin(3.173*t)-.196*speed)));
    r.prop("DiningStop",product(root,trs(-2.058,1.24,-.829)));
    r.prop("DiningSignal",product(root,trs(-2.058,1.461,-.857,0,1,0,.043+speed*.831)));
    ink(r,"dining",trs(0,.904+bounce,-1.003,Math.PI,.392,0,0,.121,1),512,128,(c,w,h)=>{
        c.fillStyle="#ffe5a3";c.textAlign="center";c.textBaseline="middle";c.font="bold 96px serif";c.fillText("纸 鸢 号",w*.5,h*.483);
    });
    for(let j=0;j<5;j++)r.prop("DiningSeat"+j%2,trs(seatX(j),.5262+bounce,.105));
    return bounce;
}
function dineFrame(r,t,dt,s){
    const choosing=s.mode==="seats",riding=s.mode==="dine";
    const elapsed=s.age-s.at,party=s.layout;
    const slide=s.passing>=0?s.age-s.sent:0;
    const fly=book.calm?0:clamp((s.age-s.startTrip)/1.716);
    const speed=(riding||s.mode==="receipt")?fly:0;
    if(!s.drag&&riding&&s.focus>=0){
        const target=seatX(party.indexOf(s.focus)),d=target-s.train;
        const k=abs(d)<.027?1:book.calm?1:follow(10.61,dt);
        s.train+=d*k;
        if(!s.here&&abs(s.train-target)<.027){s.here=true;playCue("chime",.495);touchUp()}
        else if(abs(s.train-target)>.027)s.here=false;
    }
    const tiltTarget=choosing||s.focus<0?0:seatX(party.indexOf(s.focus));
    s.center=lerp(s.center,tiltTarget,book.calm?1:follow(4.41,dt));
    const inset=choosing&&view.land,available=view.h-view.top-view.bottom;
    let slot=centreScreen(76,choosing?297:112,.5,.516);
    if(choosing){
        if(inset){
            const w=view.w-view.left-view.right;
            const panel=view.compact?view.space:w*.489;
            slot={x:view.left+panel*.5,y:view.top+available*(view.compact?.633:.551),
                width:panel,height:available*(view.compact?.631:.796)};
        }else{
            const height=available-(available<612?242:297)-70;
            slot.height=max(75,height);
            slot.y=view.top+(view.low?50:69)+slot.height*.513;
        }
    }
    const zoom=book.calm||choosing?.0:ramp(.019,1.446,elapsed)*.294;
    const px=min(slot.width/5.674,slot.height/3.328);
    const side=s.center*.375;
    frameAt(side,1.471+zoom*.4,-.163,3.142+.116*cos(t*.316)*(book.calm?0:1)-.05*side,.106,8.641,px*(1+zoom),slot);
    if(!book.calm)s.mileage+=dt*speed*2.643;
    const bounce=coachScene(r,t,s.mileage,speed);
    const trainBase=trs(0,1.266+bounce,-.574);
    locomotive(r,trainBase,"Engine",s.train+.301,.296);
    const carriage=product(trainBase,trs(s.train,.029,0));
    r.prop("PastryTender",carriage);
    const extension=ramp(0,.351,slide)*(1-ramp(.428,.745,slide));
    r.prop("ServingSlide",product(carriage,trs(0,0,.15*extension)));
    s.trainPoint=projectM(carriage,0,.1,0);
    s.startRail=projectM(trainBase,1.84,0,0);s.endRail=projectM(trainBase,-1.84,0,0);
    for(let j=0;j<5;j++){
        const i=party[j],x=seatX(j);
        if(j<4)r.prop("Crease",trs(x-.211,1.221+bounce,-.325));
        if(i<0)continue;
        const id=i===6?"man":s.line.shops[i];
        const passed=i!==6&&!!(s.served&(1<<i));
        const serving=i===s.passing;
        const eat=serving?ramp(.115,1.204,slide):0;
        const look=clamp((x-s.train)*.395,-.427,.427);
        const act=showActor(r,id,x,.9684-.438*actorSizes[id]+bounce,.105,Math.PI,dt,{
            action:serving?"sit_taste":"seated",phase:serving?eat:undefined,once:serving,
            tilt:serving?.168:.058+.071*sin(t*.779+i),turn:look+.039*sin(1.23*t+i),
            joy:passed||serving||i===6?.849:.316,eyes:look*.676,up:-.126,
            mouth:serving?ramp(.353,.641,eat)*(1-ramp(.689,.939,eat)):0,
            noShadow:true,snap:s.snap||book.calm||s.lastSeat[j]!==i
        });
        if(i===6)continue;
        const k=s.picks[i];
        const pos=s.targets[i]=camera.project(x,2.937+bounce,.113);
        const hit=s.people[i]=projectM(act.bone("Head"));
        if(serving){
            const p=point(act.bone("Head"),0,-.063,.221),q=ramp(.274,.818,slide);
            const size=.894*(1-ramp(.708,1.151,slide));
            if(size>.01)r.prop(k===2?"PieLo":"RollLo",
                trs(lerp(s.train,p[0],q),lerp(1.413+bounce,p[1],q)+.088*sin(q*Math.PI),lerp(-.574+.15*extension,p[2],q),t*.568,size));
        }else if(!passed){
            r.prop("SampleSlip"+k,trs(x-.002,1.337+bounce,-.211,Math.PI,1.164,.174,.118*sin(i+t*2.36)));
        }else r.prop("Fullcoin",trs(x-.205,1.24+bounce,-.326,0,.802));
        if(serving&&slide>=1.277){
            s.served|=1<<i;
            s.focus=-1;s.passing=-1;s.here=false;
            playCue("clipper",.84);haptic("medium");scatterAt(hit);
            if(s.served===s.row.mask)storePreorder(s);else saveDinner(s);
            touchUp();
        }
    }
    if(riding&&s.focus>=0&&s.passing<0){
        r.prop(s.picks[s.focus]===2?"PieLo":"RollLo",product(carriage,trs(0,.131,0,-.28,.916)));
    }
    s.snap=false;
    s.lastSeat=party;
}


function drawGuestTags(s){
    if(s.mode!=="dine")return;
    let last=-1e3;
    for(let j=0;j<4;j++){
        const i=s.layout[j];
        if(i<0||s.served&(1<<i))continue;
        const node=$("meal"+i);
        if(!node||!s.targets[i])continue;
        const pos=s.targets[i];
        // Alternate rows on narrow screens so names remain tappable.
        let x=clamp(pos.x,view.left+42,view.w-view.right-42);
        let y=max(pos.y,view.top+91);
        if(x-last<87){
            y+=48;last=-1e3;
        }else last=x;
        positionTag(node,{x,y,depth:pos.depth},s.passing<0);
    }
}
routes.dining={
    enter(s){
        if(s.resume){
            const restore=s.resume;
            delete s.resume;
            const seq=s.seq;
            Object.assign(s,restore,{seq,snap:true});
            return;
        }
        const log=book.expeditions;
        const complete=log.supper&&log.supper[0]===book.day;
        const line=timetable(book.day);
        const picks=(complete?log.supper[1]:log.serving?log.serving[0]:log.hold||emptyInvites()).slice();
        const mode=complete?"receipt":log.serving?"dine":"seats";
        Object.assign(s,{line,mode,picks,options:partyOptions(line),row:inspectList(line,picks),undo:[],startTrip:0,
          layout:layoutOf(picks),lastSeat:[],targets:[],people:[],train:-1.84,center:0,focus:-1,at:0,
          snap:true,passing:-1,mileage:0,served:complete?inspectList(line,picks).mask:log.serving?log.serving[1]:0});
        cue("bunting","harbor",.367);
    },
    html:diningHtml,frame:dineFrame,hud:drawGuestTags,
    down(p){
        const s=stage;
        if(s.mode==="seats"&&/^guest[0-5]$/.test(p.button)){
            p.from=Number(p.button.slice(-1));p.into=-2;
        }
        if(s.mode==="dine"&&!p.button&&s.passing<0&&abs(s.trainPoint.y-p.y)<39){
            p.track=true;
        }
    },
    move(p){
        const s=stage;
        if(p.travel<9&&!p.handled)return;
        if(p.from!==undefined){tradeTicket(s,p);return}
        if(!p.track||s.passing>=0)return;
        p.handled=true;s.drag=true;
        const k=clamp((p.x-s.startRail.x)/max(1,s.endRail.x-s.startRail.x));
        s.train=lerp(1.84,-1.84,k);
        let who=-1,d=.581;
        for(let j=0;j<4;j++){
            const i=s.layout[j],dx=abs(s.train-seatX(j));
            if(i>=0&&dx<d&&!(s.served&(1<<i))){who=i;d=dx}
        }
        if(s.focus!==who){s.focus=who;s.here=false;if(who>=0)haptic();touchUp()}
    },
    cancel(p){
        stage.drag=false;
        if(p.from!==undefined)touchUp();
    },
    up(p){
        const s=stage;
        if(p.from!==undefined&&p.handled){
            if(p.exchange)assignTicket(s,p.exchange);
            touchUp();return;
        }
        if(s.mode!=="dine")return;
        s.drag=false;
        if(p.handled&&p.track&&s.focus>=0){
            s.train=seatX(s.layout.indexOf(s.focus));
            serveSeat(s,s.focus);return;
        }
        if(p.button||p.handled||s.passing>=0)return;
        const i=hitProjected(s.people,p,37,j=>s.picks[j]&&!(s.served&(1<<j)));
        if(i>=0){serveSeat(s,i);return}
        if(distancePx(s.trainPoint,p)<46)offerNext(s);
    },
    action(id){
        const s=stage;
        if(id==="leave"){stageExit();return}
        if(s.passing>=0)return;
        if(id==="tin"){setStage("relic",{fromDining:true});return}
        if(id==="rules"||id==="compare"){playCue("notepaper");setStage("stubs",{returnTo:s});return}
        if(id==="adjust"){
            if(s.mode==="receipt")s.practice=true;
            s.mode="seats";s.served=0;s.focus=-1;s.passing=-1;
            s.at=s.age;s.train=-1.84;s.center=0;
            saveDinner(s);playCue("notepaper",.77);touchUp();return;
        }
        if(s.mode==="dine"){
            if(id==="offer")offerNext(s);
            if(/^meal[0-5]$/.test(id))serveSeat(s,Number(id.slice(-1)));
            return;
        }
        if(s.mode!=="seats")return;
        if(id==="ride"){s.startTrip=s.age;boardNow(s);return}
        if(id==="undo"){
            if(s.undo.length)assignTicket(s,s.undo.pop(),false);else toast("还没有换过券","note");
        }
        if(/^guest[0-5]$/.test(id))assignTicket(s,turnTicket(s,Number(id.slice(-1))));
    }
};
