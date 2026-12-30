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
    const who=bundle?"pu":(["su","gu","zhu","lin"])[index];
    const name=goods[k];
    const wants={
        pu:"说好的三个甜卷。嘿，我的蓝布包！",
        su:"一只"+name+"。趁汽水还凉，正好！",
        gu:"给我个"+name+"吧，好带去灯塔上。",
        zhu:"要一个"+name+"，一会儿去海边野餐。",
        lin:"给我留一份"+name+"，和老姐妹分。"
    };
    // The same neighbours walk back to the shop when the shutters open.
    if(p.spoke&(1<<guestKeys.indexOf(who))){
        wants.su=p.order?"汽水送到船上了。这个"+name+"，犒劳我自己！":"三瓶汽水送完啦，轮到我尝尝"+name+"了。";
        wants.gu="给我一个"+name+"。船长帽子上的金边，已经看得见啦！";
        wants.zhu="我循着香味来的！要这只"+name+"。";
        wants.lin="给外婆留一个"+name+"吧，我一早就惦记上啦。";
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
        pu:"一人一只，不用再掰着分啦！",su:"我去海边给你占个位子。",
        gu:"看守说，快能看见船头的白漆啦。",zhu:"边走边吃，碎屑都归海鸥。",
        lin:"这是我家小店长的手艺。"
    };
    s.price=paid;s.response=thanks[s.who];s.returned=s.age;
    playCue("drawer",.841);playCue("coin",1.28);haptic("medium");
    if(s.hits[s.tx])scatterAt(s.hits[s.tx]);
    keepToday();
}
function salesHtml(s){
    const list=marketTag("售卖窗",book.take+" 枚");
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
function smithChoice(){
    if(book.phase!==4||book.story!==3)return;
    hideToast();setStage("smith");
}
function eveningOptions(s){
    const b=balanceDay();
    const cash=book.coins;
    const ticket=(v,iconName,name)=>shoreButton("pay-"+v,
        '<b>'+name+'</b><span>'+v+' 枚</span>',iconName,'buy-row '+(v>cash?'unpaid':''),
        v>cash?'disabled aria-label="'+name+'，钱不够"':"");
    const voice=cash>=10?"「磨成一枚新铃舌，还得添十枚贝币的铜料。」":"「铃舌我先收好。快听，海那边有动静。」";
    let options=ticket(10,"bell","换铃舌")+ticket(11,"heart","铃舌和红绸")+
       shoreButton("pay-0",cash>=10?"留着钱，去挥手":"去防波堤挥手","wind","shore-wave");
    if(s.cost!==-1){
        const what=s.cost===11?"请陶叔装上新铃舌，带上红绸。":s.cost===10?"请陶叔装上杏花铃舌。":"风铃今天留着。去岸边迎妈妈。";
        options='<p class="settle-say">'+what+' 钱匣里会留下 '+(cash-s.cost)+' 枚。</p><div class="pay-twice">'+
          shoreButton("rethink","再想想","back","light")+shoreButton("commit",s.cost?"付钱":"去海边",s.cost?"coin":"boat","jade")+'</div>';
    }
    return '<div class="smith-safe"><section class="day-card smith-sheet"><h2>陶叔来了 <span>实收 '+cash+icon("coin")+'</span></h2>'+
        dayReceipt(b)+(s.cost<0?'<p class="smith-line">'+voice+'</p>':'')+'<div class="smith-options">'+options+'</div></section>'+
        '<div class="smith-turn">'+rotateButton()+'</div></div>';
}
routes.smith={
    enter(s){
        s.cost=-1;cue("evening","harbor",.322);
        if(book.coins>=10)sayLine("tao","磨成一枚新铃舌，还得添十枚贝币的铜料。");
    },
    leave:hush,html:eveningOptions,
    action(id){
        const s=stage;
        if(id==="rethink"||id==="leave"){s.cost=-1;touchUp()}
        if(/^pay-(0|10|11)$/.test(id)&&s.cost===-1){
            const n=Number(id.slice(4));
            if(n<=book.coins){
                playCue("tap_shell",.88);s.cost=n;touchUp();
                if(!n&&book.coins<10)paySmith(n);
            }
        }
        if(id==="commit"&&s.cost!==-1)paySmith(s.cost);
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
        const mood=mouth(s.age,book.coins>=10?"磨成一枚新铃舌，还得添十枚贝币的铜料。":"铃舌我先收好。快听，海那边有动静。");
        const old=showActor(r,"tao",x,0,z,Math.PI,dt,Object.assign(
            {action:"copper",phase:mod(t*.266,1),joy:.286,tilt:.113,close:true},mood));
        r.prop("Copper",product(parcel(old),trs(0,.021,0,-.052,1.071)));
        r.prop("SilkSample",trs(x-.431,.998,z-.582,2.136,1.429));
        smallTill(r,trs(x+.521,1.,z-.713,-.129,.644),book.take,0);
    }
};
function handOverBell(){
    playCue("paid",1.18);haptic();
    const lines=[say("tao","你瞧，铜片上这朵杏花，是你妈妈小时候刻的。","hand"),
        say("man",book.dawn.spend===11?"她一眼就能看见。陶叔，帮我系个大大的蝴蝶结吧！":"小时候的妈妈……她也得踮脚才够得着风铃吗？","cheer","laugh")];
    dialogue("tao",lines,()=>mountChime(),"shop","回到屋檐下",{night:.791,copper:true});
}
