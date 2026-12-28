// The numerals and the handles share the same coordinate system. The
// taps move in litre detents, the knurled collar in tenths of a litre.
function visitSoda(){
    const begin=()=>{note("soda");checkpoint();setStage("soda")};
    if(noted("soda")){begin();return}
    dialogue("su",[
        say("su","海风把花船吹来啦。七条船的水手，想在出港前喝上凉汽水。","wave","laugh"),
        say("man","我来拉汽水车！这两个罐子，一边是柠檬汁，一边是花蜜？","listen","ask"),
        say("su","是呀。泉水管够，可是这两罐用完就没了。你来调，我给你留一成。","hand"),
        say("man","那我先试一壶。价钱要是变了，咱们就换个配方。","cheer")
    ],begin,"garden","去汽水铺");
}
function readySoda(s){
    if(s.returnTo){const prev=s.returnTo;delete s.returnTo;Object.assign(s,prev,{seq:s.seq});cue("bunting","harbor",.366);return}
    const e=book.expeditions,archive=e.cellar||[];
    const k=s.ship===undefined?min(6,archive.length):s.ship;
    const card=ordersFor(k);
    const trial=k<archive.length;
    const q=(s.saved||(trial?archive[k]:e.vials||(k>0&&recipeOK(k,archive[k-1])?archive[k-1]:null))||[0,0,0,0]).slice();
    const storage=costOf(q);
    const levels=q.concat(card.qty.map((v,i)=>v-storage[i]));
    Object.assign(s,{ship:k,practice:trial,mode:"rack",card,q,pick:s.pick||0,history:[],proof:sodaProof(card),
        focus:0,low:-4,click:-4,levels,needles:[],top:[],bottom:[],names:[],tags:[],required:0,press:0,lock:false});
    if(archive.length===7&&!s.saved&&s.ship===6&&!s.replay){s.mode="logbook";s.closed=true}
    cue("bunting","harbor",.366);
}
function syrupWell(r,j,x,y,z,h,radius,amount){
    const height=h*max(.011,amount/80);
    const shade=color(bubbles[j]);
    shade.push(-2-y-height);
    spindle(r,x,y+.5*h,z,radius,h,shade);
}
function seltzerPlacard(c,w,h){
    c.textAlign="center";c.textBaseline="middle";
    c.fillStyle="#fffadd";c.font="bold 108px serif";
    c.shadowColor="#9b3429";c.shadowBlur=6;
    c.fillText("海 风 汽 水",w*.5,h*.517);
}
function counterSoda(r,t,dt,s){
    const using=s.mode==="cap"||s.mode==="embark";
    const done=s.mode==="embark"?s.age-s.done:0;
    const focus=using?book.calm?1:ramp(0,.639,s.age-s.open):0;
    const slot=centreScreen(108,view.land?90:236,.5,.466);
    if(view.low&&!using){
        const head=103,foot=view.shortest?186:217;
        const available=max(69,view.h-view.top-view.bottom-head-foot);
        slot.height=available*1.36;
        slot.y=view.top+head+available*.41;
    }
    if(view.land&&using){
        slot.height=(view.h-view.top-view.bottom)*.663;
        slot.y=lerp(view.top,view.h-view.bottom,.491);
    }
    if(view.land&&!using){
        slot.width=view.compact?view.space:slot.width*.528;slot.x=view.left+slot.width*.486;
        slot.y=lerp(view.top,view.h-view.bottom,view.compact?.762:.628);
        slot.height=(view.h-view.bottom-view.top)*.762;
    }
    const px=min(slot.width/1.974,slot.height/.937);
    const close=min(slot.width/.941,slot.height/.637);
    slot.x-=slot.width*.107*focus;
    const left=1.199,high=.884,near=.676;
    frameAt(lerp(0,left,focus),lerp(1.291,1.073,focus),lerp(.134,near,focus),
        -.516*focus,.037+.104*focus,lerp(3.66,1.209,focus),lerp(px,close,focus),slot);
    r.start(t,.197,0);
    r.backdrop();
    vista(r,t);
    r.prop("Jetty",trs(.207,-.338,.361,1.571,.938,0,0,.856,.988));
    r.prop("Spritz",trs());
    r.prop("SpritzWorks",trs());
    r.prop("DraftCap",trs());
    const sign=trs(0,1.916,.804,0,1,.015+.039*sin(t*1.958)+.026*cos(t*1.191));
    r.prop("FizzSign",sign);
    ink(r,"seltzer",product(sign,trs(0,-.003,.079,0,.586,0,0,.106)),768,128,seltzerPlacard);
    r.prop("Lemonbasket",trs(-1.238,.873,.411,.873));
    const leftOver=costOf(s.q).map((v,j)=>s.card.qty[j]-v);
    for(let j=0;j<6;j++){
        const v=j<4?s.q[j]:leftOver[j-4];
        s.levels[j]=lerp(s.levels[j],v,book.calm||abs(s.levels[j]-v)<.014?1:follow(14.131,dt));
        const level=s.levels[j];
        if(j<4){
            const x=(j-1.5)*.28,y=1.0032+.005162*level;
            if(j===3&&!s.ship){
                r.prop("NewFlavour",trs(.42,1.252,.213));
            }else{
                syrupWell(r,j,x,1.0032,.067,.413,.0816,level);
                const grip=trs(x,y,.067);
                const hot=j===s.pick;
                r.prop("GaugeSleeve",grip,hot?[1.311,1.256,.791,0]:STYLE);
                r.prop("MeterClip",grip);
            }
            s.needles[j]=camera.project(x,y,.186);
            s.bottom[j]=camera.project(x,1.0032,.186);
            s.top[j]=camera.project(x,1.4162,.186);
            s.names[j]=camera.project(x,1.535,.14);
        }else{
            const side=j===4?-1:1;
            syrupWell(r,j,.75*side,1.0356,.00461,.3967,.1429,level);
            r.prop("FizzValve",trs(.826*side,1.121,.122,0,.821,0,.174+level*.026));
        }
    }
    const m=trs(left,high,near,-.713);
    r.prop("PressDais",m);
    const amount=s.press;
    const lever=amount*(1-ramp(.133,.698,done));
    const handle=product(m,trs(.213,.2118,-.02157,0,1,lerp(-.708,.769,lever)));
    const tube=product(m,trs(0,.289-(.0271*ramp(.0,.117,amount)+.0068*ramp(.864,.983,amount))*(1-ramp(.073,.433,done)),0));
    r.prop("PumpArm",handle);r.prop("PressStem",tube);
    r.prop("PressNeedle",product(m,trs(.1468,.23833,.0594,0,1,0,2.18-4.37*(lever+.098*sin(lever*Math.PI)))));
    const bottle=trs(left,high+.0323,near,-.507);
    const hue=color(bubbles[s.pick]);
    hue.push(-2-high-.0323-.19*ramp(.11,.896,amount));
    r.prop("FizzyBottle",bottle,hue);
    if(amount>.91)r.prop("CrownLid",product(bottle,trs(0,.225+.0126*(1-ramp(.87,1,amount)),0)));
    s.capHit=projectM(bottle,0,.235,0);
    s.bar=projectM(handle,.096,0,.144);
    if(s.mode==="cap"&&s.lock)holdHandle(s,min(1,s.press+dt*1.756));
    if(s.mode==="embark"&&done>.917){s.mode="note";s.scroll=0;playCue("horn",.613);touchUp()}
}
function axisLabel(s,n){
    const enabled=n<s.card.limit;
    const title=enabled?atlas.syrup.drinks[n]:"待开";
    return '<div class="fixed-point soda-name'+(n===s.pick?" chosen":"")+'" id="bottle'+n+'"><b>'+title+'</b>'+
        '<small>'+(enabled?billTag(s.card.rates[n])+" 枚":"第二船")+'</small></div>'+
        (enabled?'<div id="amount'+n+'" class="fixed-point soda-mark'+(n===s.pick?" chosen":"")+'">'+volumeTag(s.q[n])+'</div>':"");
}
function sodaPanel(s){
    const n=s.pick;
    const sum=priceOf(s.ship,s.q),total=s.proof.z/10;
    const left=costOf(s.q).map((v,i)=>volumeTag(s.card.qty[i]-v));
    const current=atlas.syrup.drinks[n];
    return hudTitle("第 "+(s.ship+1)+" 船",meter((s.practice?"试调 ":"")+billTag(sum)+" / "+billTag(total),"coin"),"side-title")+
        '<div class="soda-story soda-request">'+(view.compact||view.low?"":cruises[s.ship]+' · ')+menus[s.ship]+'</div>'+
        [0,1,2,3].map(j=>axisLabel(s,j)).join("")+
        '<div class="task-fade"></div><section class="soda-panel">'+
        '<div class="soda-tanks"><span>余柠檬 '+left[0]+' 勺</span><span>余花蜜 '+left[1]+' 勺</span></div>'+
        '<div class="soda-taps">'+
        [0,1,2,3].map(j=>keyButton("tap"+j,'<b>'+atlas.syrup.drinks[j]+'</b><small>'+
            (j===3&&!s.ship?"第二船开":recipeLabel[j])+'</small>'+
            (view.compact||view.low?'<small class="rate">'+(j<s.card.limit?billTag(s.card.rates[j])+' 枚':'待开')+'</small>':""),"","tap-label"+(s.pick===j?" here":""),j===3&&!s.ship?"disabled":"")).join("")+'</div>'+
        '<div class="soda-dial">'+roundButton("less","minus","减少一个刻度","penny")+
        keyButton("empty","归零","","clean")+
        keyButton("litre",'<b>'+current+'</b><strong>'+volumeTag(s.q[n])+' 升</strong>',"","readout")+
        keyButton("full","加满","","clean")+roundButton("more","plus","增加一个刻度","penny")+'</div>'+
        '<div class="soda-line">上下拖铜环调升数 · 轻点加减微调</div>'+
        '<div class="soda-buttons">'+roundButton("replay","again","撤回上一步")+
        roundButton("log","book","航海账单")+
        (s.ship?keyButton("exchange","换一壶","","small"):"")+
        action("cap","压瓶盖","go",sum&&sum===total?"gold":"")+'</div></section>';
}
function pumpHtml(s){
    const closed=s.mode==="embark",name=atlas.syrup.drinks[s.pick];
    return hudTitle("压盖机",meter(billTag(priceOf(s.ship,s.q))+" 枚","coin"))+
        '<div class="soda-story">'+(closed?"听到汽笛了！":"给"+name+"留一瓶样品，再把整船的订单送走。")+'</div>'+
        promptTray(closed?"一整船的汽水，装好了！":"向下拉手柄，压紧瓶盖。"+(s.practice?"这次试调不入账。":"盖好后，这单就定了。"),
            closed?"":keyButton("rack","再调调","back","small")+action("press","压到底","go","gold"),"shortcuts");
}
function holdHandle(s,value){
    if(s.mode!=="cap")return;
    const was=s.press;s.press=clamp(value);
    if(was<.146&&s.press>=.146){haptic();playCue("fizz",.715)}
    if(was<.891&&s.press>=.891)playCue("cog3",.97);
    if(s.press>=.999)signCargo(s);
}
function seltzerHud(s){
    if(s.mode==="logbook"||s.mode==="note"||s.mode==="trade"){layPage(s);return}
    if(s.mode!=="rack")return;
    for(let j=0;j<4;j++){
        positionTag("bottle"+j,s.names[j]);
        positionTag("amount"+j,s.needles[j]);
    }
}

function hitGauge(s,p){
    for(let j=0;j<s.card.limit;j++){
        const edge=abs(s.bottom[3].x-s.bottom[0].x)/6;
        if(abs(p.x-s.bottom[j].x)<=max(17,edge)&&p.y>s.names[j].y-31&&p.y<s.bottom[j].y+31)return j;
    }
    return -1;
}
function orderPress(s){
    if(!priceOf(s.ship,s.q)){toast("还没有调出汽水","fruit");return}
    if(!s.q[s.pick])s.pick=s.q.findIndex(n=>n>0);
    s.press=0;s.open=s.age;s.mode="cap";s.lock=false;
    playCue("drawer",.792);touchUp();
}
function returnRack(s){
    s.mode="rack";s.lock=false;s.open=0;s.press=0;s.scroll=0;touchUp();
}
routes.soda={
    enter:readySoda,
    html(s){
        if(s.mode==="rack")return sodaPanel(s);
        if(s.mode==="cap"||s.mode==="embark")return pumpHtml(s);
        return sodaJournal(s);
    },
    hud:seltzerHud,
    frame(r,t,dt,s){
        if(s.mode!=="note"&&s.mode!=="logbook"&&s.mode!=="trade")counterSoda(r,t,dt,s);
    },
    down(p){
        const s=stage;
        if(s.mode==="cap"){
            if(!s.lock&&!p.button&&s.bar&&distancePx(p,s.bar)<max(69,view.w*.217)){
                p.handle=true;p.v=s.press;
            }
            return;
        }
        if(s.mode!=="rack")return;
        const selected=/^tap[0-3]$/.test(p.button)?Number(p.button.slice(-1)):p.button==="litre"?s.pick:p.button?-1:hitGauge(s,p);
        if(selected!==-1){
            p.index=selected;p.initial=s.q;
            p.travelTo=max(73,s.bottom[selected].y-s.top[selected].y);
            sodaEdit(s,s.q,selected,false);
        }
    },
    move(p){
        const s=stage;
        if(p.handle){p.handled=true;holdHandle(s,p.v+(p.y-p.oy)/max(59,view.h*.127));return}
        if(s.mode!=="rack"||p.index===undefined||p.travel<7)return;
        p.handled=true;
        const i=p.index;
        // Snap to whole litres during a pull. A short tap on +/- is 0.1 L.
        const delta=round(8*(p.oy-p.y)/p.travelTo);
        adjustMixture(s,i,p.initial[i]+10*delta,false);
    },
    cancel(p){
        const s=stage;
        if(p.handle&&s.mode==="cap")holdHandle(s,0);
        if(p.index!==undefined&&p.handled)sodaEdit(s,p.initial,p.index,false);
    },
    up(p){
        const s=stage;
        if(p.handle&&s.mode==="cap"){
            if(s.press>.86)s.lock=true;
            else if(!p.handled)s.lock=true;
            else holdHandle(s,0);
        }
        if(s.mode!=="rack"||p.index===undefined)return;
        if(p.handled){
            if(p.initial.join()!==s.q.join()){
                s.history.push(p.initial);
                if(s.history.length>64)s.history.shift();
                checkpoint();
            }
        }else if(!p.button){
            const k=p.index,bottom=s.bottom[k],top=s.top[k];
            if(p.y>top.y-8&&p.y<=bottom.y+9&&abs(s.needles[k].y-p.y)>10){
                adjustMixture(s,k,10*round(clamp((bottom.y-p.y)/(bottom.y-top.y))*8));
            }
        }
    },
    action(id){
        const s=stage;
        if(id==="leave"){
            if(s.mode==="cap"||s.mode==="trade"||s.mode==="logbook"&&!s.closed){returnRack(s);return}
            stageExit();return;
        }
        if(s.mode==="cap"){
            if(id==="rack")returnRack(s);
            else if(id==="press")s.lock=true;
            return;
        }
        if(s.mode==="embark")return;
        if(s.mode!=="rack"){sodaNoteAction(s,id);return}
        switch(id){
            case "cap":orderPress(s);return;
            case "exchange":s.mode="trade";touchUp();return;
            case "log":s.mode="logbook";s.scroll=0;s.closed=false;touchUp();playCue("notepaper");return;
            case "replay":
                if(!s.history.length){toast("还没有改过配方","note");return}
                sodaEdit(s,s.history.pop(),s.pick,false);checkpoint();return;
        }
        const k=s.pick;
        if(id==="litre")adjustMixture(s,k,s.q[k]+10);
        if(id==="more"||id==="less")adjustMixture(s,k,s.q[k]+(id==="more"?1:-1));
        if(id==="full")adjustMixture(s,k,freeMarks(s.card,s.q,k));
        if(id==="empty")adjustMixture(s,k,0);
        if(/^tap[0-3]$/.test(id))sodaEdit(s,s.q,Number(id.slice(3)),false);
    }
};
