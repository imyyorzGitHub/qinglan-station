// A single bake. Raking the coals is expressive and shortens the wait.
// Neither manual timing nor the number of frames can change the contract.
function marketTag(title,price,art="coin"){
    return '<div class="aside-market"><b>'+title+'</b><span>'+icon(art)+price+'</span></div>';
}
function coolRack(s){
    if(s.mode===2){
        s.heat+=.151*s.delta;
        if(s.heat>=.884)baked(false);
    }
    if(s.mode===3&&s.age-s.start>1.637)setStage("shop");
}
Object.assign(routes.oven,{
    enter(s){
        Object.assign(s,{mode:0,start:0,fan:0,drag:0,swing:0,rustle:-2,ready:false,heat:0});
        kitchen();lightOven();
    },
    frame(r,t,dt,s){s.delta=dt;ovenFrame(r,t,dt,s);coolRack(s)},
    html(s){
        return marketTag("砖炉",book.tray.length+" 份","wheat")+
            '<div class="quiet-caption">'+(s.mode===3?'出炉了，第一缕香气飘到了巷子里。':
            s.fan>.1?'火星蹦得真高。':'炉火噼啪作响。')+'</div>';
    },
    hud(){},action(){},up(){},
    move(p){if(!p.button&&stage.mode===2)fanOven((abs(p.x-p.px)+abs(p.y-p.py))*.02)}
});
function quayBuyer(s){
    if(book.phase===4)return;
    if(book.phase===2){book.phase=3;checkpoint()}
    const p=book.dawn;
    const bundle=p.order&&!(book.sold&7);
    const slot=bundle?1:book.tray.findIndex((v,i)=>!(book.sold&(1<<i)));
    const k=book.tray[slot],sold=count(book.sold);
    const index=sold-(p.order?2:0);
    const who=bundle?"pu":(["su","gu","zhu","pu"])[index];
    const name=goods[k];
    const wants={
        pu:bundle?"说好的三个甜卷。嘿，我的蓝布包！":"给我来只"+name+"！船还没开，赶上了。",
        su:"一只"+name+"。趁汽水还凉，正好！",
        gu:"给我个"+name+"吧，好带去灯塔上。",
        zhu:"给我来一只"+name+"吧。去灯塔路上吃。"
    };
    // The same neighbours walk back to the shop when the shutters open.
    if(p.spoke&(1<<guestKeys.indexOf(who))){
        wants.su=p.order?"汽水送到船上了。这个"+name+"，犒劳我自己！":"三瓶汽水送完啦，轮到我尝尝"+name+"了。";
        wants.gu="给我一个"+name+"。船长帽子上的金边，已经看得见啦！";
        wants.zhu="我循着香味来的！要这只"+name+"。";
        if(!bundle)wants.pu="徒弟们吃过了，我还饿着。来只"+name+"！";
    }
    Object.assign(s,{who,sale:sold,slot,bundle,traces:null,want:k,wish:wants[who],
       welcome:s.age,tx:-1,hold:0,response:"",heard:false});
    touchUp();
}
function passLunch(r,s,k,j,lift,pan,person,hand){
    if(s.bundle&&j<3){
        if(j!==1)return;
        let bag=lift;
        if(s.tx===j&&hand>.975){
            bag=product(parcel(person),trs(0,-.026,0,.131,.913));
        }
        // The order occupies the same three slots that will be struck from
        // the sale on receipt. The spare pastry remains independently visible.
        r.prop("SailLunch",bag);
    }else treat(r,k,lift);
}
function sendBag(s){
    if(book.phase!==3||s.tx!==-1||s.age-s.welcome<.48)return;
    s.tx=s.slot;s.hold=s.age;
    playCue(s.bundle?"fold":"china",.86);
}
function quaySale(s){
    if(s.response||s.tx<0||book.phase!==3)return;
    const paid=receiveTide(book,s.tx);
    if(!paid)return;
    const thanks={
        pu:s.bundle?"一人一只，不用再掰着分啦！":"汽笛响了，我去叫陶叔。",su:"我这就去码头送信儿！",
        gu:"远处起雾了，船就在外湾。",zhu:"小满，今天可要吃上妈妈切的蛋糕啊。"
    };
    s.price=paid;s.response=thanks[s.who];s.returned=s.age;
    playCue("drawer",.841);playCue("coin",1.28);haptic("medium");
    if(s.hits[s.tx])scatterAt(s.hits[s.tx]);
    keepToday();
}
function salesHtml(s){
    const list=marketTag("售卖窗",book.take+" / "+lampPrice+" 枚");
    if(book.phase===2)return list+'<div class="quiet-caption">巷子里已经有人等着了。</div>';
    return list+'<div class="order street-order">'+icon(s.bundle?"bag":s.want?"roll":"pie")+
       '<div><b>'+actorName[s.who]+'</b><span>'+escapeText(s.response||s.wish)+'</span></div>'+
       (s.response?'<strong class="order-cash">＋'+s.price+'</strong>':"")+'</div>';
}
Object.assign(routes.shop,{
    html:salesHtml,
    frame(r,t,dt,s){
        if(book.phase===2){
            if(s.age>.48&&!s.open)raiseWindow((s.age-.48)*1.22);
            outsideShop(r,t,dt,s);
        }else{
            if(book.phase===3&&!input&&s.age-s.welcome>1.476)sendBag(s);
            guestShop(r,t,dt,s);
            if(book.phase===4&&s.final&&s.age-s.returned>1.57)smithChoice();
        }
    },
    hud(){},action(){},
    down(p){
        const s=stage;
        if(book.phase===2){p.cord=true;return}
        if(book.phase!==3||s.tx!==-1||!s.hits)return;
        const n=hitProjected(s.hits,p,s.hitRadius||36,i=>!(book.sold&(1<<i)));
        if(n===s.slot||s.bundle&&n>=0&&n<3){p.relay=true;p.index=s.slot;haptic()}
    },
    up(p){
        if(p.cord)raiseWindow(1);
        else if(p.relay&&(p.travel<16||p.y<p.oy-18))sendBag(stage);
    }
});
// Replaying a receipt does not require watching the same service again.
// Run the same debits and the same atomic sale, then show the changed bill.
function replayTrade(){
    const b=balanceDay();
    if(!book.dawn.last.length||!b.canFire||book.phase||book.story!==3)return;
    lightOnce();
    book.phase=3;book.heat=2;
    for(let i=0;i<book.tray.length;i++)receiveTide(book,i);
    playCue("drawer",.854);haptic();
    checkpoint();smithChoice();
}
function smithChoice(revisit=false){
    if(book.phase!==4||book.story!==3)return;
    hideToast();
    setStage("smith",{revisit});
    if(lampAccount(book).short)paySmith(0);
}
function eveningOptions(){
    const b=balanceDay(),sail=goldenSail(book);
    const higher=b.ready&&b.dough===0&&b.fruit>=2;
    const clue=higher?"「十枚，灯款够了。金帆船还差一点……包外那只甜卷，能换个馅儿吗？」":sail?"陶叔把金帆船放在柜台上。「你算到头了！给你的蛋糕添艘小船。」":
        "「灯款够了！能讲清楚这炉已经卖到顶，金帆船就归你啦。」";
    const action=sail||higher?shoreButton("check-bill","看收据","note","pact-rest light"):
        shoreButton("argue","赢金帆船","book","pact-rest light");
    return '<div class="smith-safe"><section class="day-card smith-sheet lamp-purchase"><h2>陶叔来了 <span>实收 '+book.take+icon("coin")+'</span></h2>'+
        dayReceipt(b)+'<p class="smith-line">'+clue+'</p><div class="lamp-deal">'+
        shoreButton("pay-10","交 10 枚修灯","lamp","jade pact-main")+action+'</div></section>'+
        '<div class="smith-turn">'+rotateButton()+'</div></div>';
}
routes.smith={
    enter(){cue("evening","harbor",.322)},
    leave:hush,html:eveningOptions,
    action(id){
        if(id==="argue"){
            book.dawn.paperBag=book.dawn.order;showNotes("proof","smith");return;
        }
        if(id==="check-bill"){showNotes("bill","smith");return}
        if(id==="pay-10")paySmith(lampPrice);
    },
    frame(r,t,dt,s){
        const land=view.land;
        const {w,h,l,t:top}=safeFrame();
        const pad=land?min(383,w*.497):0;
        const midX=(l+(w-pad)*.5)/view.w,midY=(top+(land?h*.51:max(86,(h-min(277,h*.478))*.524)))/view.h;
        const x=windowX,z=windowZ+.755;
        const ppm=min((w-pad)/1.375,(land?h-22:h-min(287,h*.49))/1.533);
        camera.frame(x,1.51,z,Math.PI+.061*sin(t*.425),.161,2.58,
            ppm*2.58/min(view.h*1.28,max(view.w*1.06,view.h*.91)),midX,midY);
        country(r,t,null,true,.82);
        r.prop("Worktable",trs(x,0,windowZ-.177,Math.PI,1.44,0,0,1.116,1.354));
        const mood={mouth:.045};
        const old=showActor(r,"tao",x,0,z,Math.PI,dt,Object.assign(
            {action:"copper",phase:mod(t*.266,1),snap:true,joy:lampAccount(book).short?.212:.564,tilt:.113,close:true},mood));
        r.prop("SignalBulb",product(parcel(old),trs(0,-.016,0,-.052,.742,.299,.018)));
        r.prop("GoldenSail",trs(x-.365,1.,z-.537,3.36,1.27));
        smallTill(r,trs(x+.521,1.,z-.713,-.129,.644),book.take,0);
    }
};
