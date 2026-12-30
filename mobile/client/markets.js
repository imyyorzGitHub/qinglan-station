// A single source of truth for the tray, in the hand, on the counter,
// on the baking stone and in the income ledger.
const prepY=.896;
const flowerStamp=["","爪印","杏花","海燕","小鲸鱼"];
function startWorktop(){
    if(book.plan){
        if(book.phase===1)setStage("oven");
        else if(!book.phase)openLoaf(book.day===3&&!book.plan.pledge?"offer":"tray");
        return;
    }
    if(book.phase===1){book.phase=0;remember()}
    setStage(book.knead?"bench":"dough");
}
function kitchen(){cue("kitchen","hearth",.331)}
function clothScene(r,t,x,z,d,pitch,angle,ppm,slot,light=.189){
    frameAt(x,prepY+.055,z,angle,pitch,d,ppm,slot);
    r.start(t,light,0);
    r.wind[3]=1;
    r.backdrop();
    spindle(r,0,.739,0,15,.113,[.492,.268,.165,0]);
    r.prop("Worktable",trs(0,0,0,.027,1.536,0,0,1,3.881));
    if(view.land||slot.width>slot.height*1.36){
        for(const side of [-1,1]){
            r.prop("Worktable",trs(3.79*side,0,-.107*side,.027,1.5,0,0,1,3.881));
        }
    }
}
function darken(r,x,y,z,radius,depth=radius,opacity=.494){
    r.disc(trs(x+radius*.064,y,z+radius*.073,0,radius*1.245,0,0,1,depth*1.24),[.244,.094,.067,opacity]);
}
function pinMarks(r,x,y,z,angle,scale){
    r.prop("PinDust",trs(x,y,z,angle,scale));
}
function flowerAt(r,id,m,k=0){
    if(!id)return;
    const offset=k===0?.096:.103;
    r.prop("Floret"+id,product(m,trs(0,offset,k?.063:.072,.019*id,1.31,k?-.124:-.19)));
}
function treat(r,k,m,stamp=0,raw=false,tiny=false){
    const tint=raw?[1.113,1.157,1.211,0]:STYLE;
    // Keep the hand-pressed design on every pastry, even with the lighter
    // base used on the distant oven rack and service counter.
    const light=tiny||r.low&&(stage.key==="oven"||stage.key==="shop");
    const carriedFar=tiny&&stage.key==="town"&&(r.low||village.zoom>.93);
    r.prop(goodsMesh[k]+(carriedFar?"Tiny":light?"Lo":""),m,tint);
    if(!tiny)flowerAt(r,stamp,m,k);
}
function turnPin(steps,direction=1){
    const s=stage;
    if(book.knead||steps<=0)return;
    s.amount=clamp(s.amount+steps);
    s.push=direction;
    s.last=s.age;
    if(floor(s.amount*5)>s.hits){
        s.hits=floor(s.amount*5);playCue(s.hits%2?"roller":"knead",.896,.916+.044*s.hits);
        haptic();
    }
    if(s.amount>.998){
        s.done=s.age;book.knead=1;
        playCue("powder",.943);playCue("pop",1.222);
        scatterAt(s.wood,true);remember();touchUp();
    }
}
function kneading(r,t,dt,s){
    const slot=centreScreen(65,view.land?65:121,.5,.514);
    const ppm=min(slot.width/1.407,(slot.height+39)/1.392);
    const ready=s.done>=0?ramp(.013,.697,s.age-s.done):0;
    clothScene(r,t,0,.015,2.93,1.038+ready*.136,.087,ppm,slot);
    r.prop("Board",trs(0,prepY,0,.033,2.14,0,0,1,2.62));
    r.prop("Sack",trs(-.519,prepY,-.821,.823,.896,-.244,.25));
    r.prop("Basket",trs(.552,prepY,-.846,-.462,1.19));
    for(let j=0;j<6;j++){
        const a=j*TAU/5;
        r.prop('Apricotgold',trs(.552+(j<5?.154:0)*cos(a),prepY+(j<5?.218:.296),-.846+(j<5?.151:0)*sin(a),a,1.268,-.196,j*.361));
    }
    for(let j=0;j<(r.low?4:8);j++){
        const k=j*2.414,x=.41*cos(k),z=.491*sin(k);
        pinMarks(r,x,prepY+.051,z,k,1.221+.223*(j%3));
    }
    const following=input&&input.knead&&input.travel>6;
    const lift=book.calm?0:Math.exp(-6*max(0,s.age-s.last));
    const pin=following?s.reach:book.knead?-.56:.273+.019*sin(t*2.41)+.221*lift*s.push;
    s.pin=lerp(s.pin,pin,follow(17.,dt));
    s.centre=camera.project(0,prepY+.069,0);
    s.span=max(71,sizePx(0,prepY+.05,0,.472));
    if(ready<1){
        const scale=1-ready*.94;
        const press=1.-.204*lift;
        const b=(1+s.amount*.29)*scale;
        darken(r,0,prepY+.052,0,.38*scale,.297*scale);
        r.prop("Dough",trs(0,prepY+.045,0,t*.094,3.526*b,0,0,(2.337-1.24*s.amount)*press*scale,3.18*b));
    }
    if(ready>.021){
        for(let i=0;i<4;i++){
            const x=(i%2-.5)*.468*ready,z=(floor(i*.5)-.5)*.424*ready;
            const a=1.896*ready;
            darken(r,x,prepY+.052,z,.206*ready);
            r.prop("Dough",trs(x,prepY+.05+.027*sin(ready*Math.PI),z,i*.634,a));
        }
    }
    const high=prepY+.121+max(.027,.184-s.amount*.132)*(1-ready)*(1.-clamp(abs(s.pin)*1.37));
    darken(r,0,prepY+.055,s.pin-.041,.748,.168,.526);
    const m=trs(0,high,s.pin,.029-.176*ready,1.693,s.pin/.073);
    r.prop("Rolling",m);
    s.wood=projectM(m);
    if(input&&input.button==='press'&&s.done<0&&gameTime-input.at>.23)turnPin(dt*.594,sin(t*11)>.0?1:-1);
}
function sizePx(x,y,z,width){
    return distancePx(camera.project(x,y,z),camera.project(x+width,y,z));
}
routes.dough={
    enter(s){kitchen();Object.assign(s,{amount:0,last:-6,pin:.21,push:0,reach:0,hits:0,done:-1})},
    html(s){
        return hudTitle("外婆的案板",meter((book.knead?4:0)+" / 4","dough"))+
          promptTray(book.knead?"四个面团醒好了。今天只烧一炉":"上下推擀面杖，揉出四个面团"+progressStrip(s.amount),
                     book.knead?action("plan","摆上烤盘","wheat","gold"):keyButton("press","按住揉面","dough","small"));
    },
    frame:kneading,
    hud(s){strip(s.amount)},
    down(p){
        if(p.button||book.knead)return;
        p.knead=true;
    },
    move(p){
        if(!p.knead||book.knead)return;
        const s=stage;
        s.reach=clamp((p.y-s.centre.y)/s.span*.48,-.414,.414);
        turnPin(abs(p.y-p.py)/(s.span*3.197),p.y>p.py?1:-1);
    },
    up(p){if(p.knead&&p.travel<8)turnPin(.218,stage.hits%2?1:-1)},
    action(id){
        if(workshopButton(id))return;
        if(id==="plan"&&book.knead)setStage("bench");
        if(id==="press")turnPin(.254,stage.hits%2?1:-1);
    }
};


// The conversion operations act on physical baked goods. Turning two rolls
// back into a pie gives the spare dough back to the player.
function keepTray(){
    return [book.tray.slice(),book.trim.slice()];
}
function applyTray(s,old,anchor,kind){
    const original=old[0],made=book.tray,previous=balance(original).amount;
    const delta=balance().amount-previous;
    s.focus=-1;
    s.history.push(old);if(s.history.length>30)s.history.shift();
    s.bounce=s.age;s.slot=anchor;s.offer=delta;
    if(kind==="swap"||kind==="merge"||kind==="split"){
        s.note=kind==="split"?"一只杏派 ＋ 面团 → 两只甜卷":kind==="merge"?"两只甜卷 → 一只派，退回面团":"换好了";
        s.note+=delta>0?"　多收 "+delta+" 枚":delta<0?"　少收 "+(-delta)+" 枚":"　收入不变";
        s.noteTime=s.age;
    }else{s.note="";s.noteTime=-10}
    const done=canPack();
    if(kind==="stamp"){
        playCue("stamp",1.18);
    }else if(kind==="split"||kind==="merge"){
        playCue("fluted",.946);playCue("pop");haptic("medium");
    }else playCue(delta>0?"plump":"pat",1.1,1.011+.046*made.length);
    noteTray();
    if(s.hits[anchor])scatterAt(s.hits[anchor],kind==="split");
    haptic();
    checkpoint();touchUp();
}
function kneadOne(k,i=-1){
    const s=stage,old=keepTray();
    if(!shape(k,i)){
        const b=balance();
        const msg=!b.dough&&i<0?"面团用完了，点盘里的点心可以换配方":k===0?"做一只派要两颗杏":"还缺一颗杏";
        toast(msg,k?"dough":"fruit");return false;
    }
    applyTray(s,old,i===-1?book.tray.length-1:i,i<0||k<0?"fill":"swap");
    return true;
}
function splitRoll(i,j=-1){
    const s=stage,old=keepTray();
    if(!reshape(i,j)){toast(j===-1?"要有一只派和一份面团":"用两个不同的甜卷合成一只派","wheat");return false}
    applyTray(s,old,j<0?i:j-(i<j?1:0),j===-1?"split":"merge");
    return true;
}
function undoDough(){
    const s=stage;
    if(s.focus!==-1||s.stamping){s.focus=-1;s.stamping=false;touchUp();return}
    if(!s.history.length){
        if(book.tray.length){
            // Without the previous session's undo stack, peel off one item.
            // Adding this undo back to the stack would make it toggle forever.
            if(kneadOne(-1,book.tray.length-1))s.history.pop();
        }else toast("烤盘还是空的","dough");
        return;
    }
    const [row,tops]=s.history.pop();
    book.tray=row;book.trim=tops;
    s.note="";s.noteTime=-5;
    noteTray();
    s.bounce=-6;playCue("fold",1.);haptic();
    checkpoint();touchUp();
}
function choosePastry(i){
    const s=stage;
    if(i<0||i>=book.tray.length)return;
    if(s.stamping){
        const old=keepTray();
        book.trim[i]=book.trim[i]===s.pattern?0:s.pattern;
        applyTray(s,old,i,"stamp");return;
    }
    s.focus=s.focus===i?-1:i;
    playCue("peep",.44);haptic();touchUp();
}
function tableHint(s,b){
    if(s.stamping)return "点点心压花，再点一次可以抹平";
    if(s.focus!==-1)return "第 "+(s.focus+1)+" 格 · "+goods[book.tray[s.focus]]+"　选配方换一种";
    if(s.note&&s.age-s.noteTime<4.177)return s.note;
    if(b.pie===3&&b.dough===1)return "还有一份面团。你会留着吗？";
    if(b.roll>=2&&b.dough===0&&b.fruit)return "还有杏子。点一只甜卷，可以改成杏派";
    if(canPack())return book.day===1&&b.amount<10?"钱不够？海滩上的陶贝也能抵钱":"点选盘中点心修改，满意就端去烤";
    if(book.tray.length===0)return "一炉只烤一盘 · "+fair()[3];
    if(b.fruit===1)return "只剩一颗杏，正好能做一只卷";
    return "点下方配方做点心，叠两只卷也能合成派";
}
function workSlot(viewport=view){
    if(viewport.compact){
        const h=viewport.h-viewport.top-viewport.bottom;
        return {width:viewport.space*1.25,height:h-58,x:viewport.left+viewport.space*.5,y:viewport.top+53+(h-53)*.54};
    }
    if(viewport.land)return centreScreen(48,36,.335,.515);
    const h=viewport.h-viewport.top-viewport.bottom;
    if(viewport.low){
        const height=max(121,h-209);
        return {width:viewport.w-viewport.left-viewport.right,height,
            x:viewport.left+(viewport.w-viewport.left-viewport.right)*.5,y:viewport.top+55+height*.53};
    }
    const foot=h<595?151:h<706?166:192;
    const slot=centreScreen(72,foot,.5,.527);
    return slot;
}


function benchFrame(r,t,dt,s){
    if(s.note&&s.age-s.noteTime>4.2){s.note="";touchUp()}
    const school=s.key==="ledger";
    const slot=school?ledgerSlot(s):workSlot();
    const scale=school?min(slot.width/1.407,slot.height/1.43):min(slot.width/(view.compact?1.74:view.land?2.27:1.329),slot.height/(view.land?1.78:1.654));
    clothScene(r,t,0,.011,3.486,1.243,-.016,scale,slot);
    s.ppm=scale;
    const b=school&&(s.sheet==="stamp"||s.sheet==="scales")?s.stock:s.sample||balance();
    const cakes=s.sample?trayFor(s.sample.pie,s.sample.roll):book.tray;
    const top=prepY+.063;
    const dishX=.297;
    const y=.018;
    s.hits=[];s.dots=[];s.apricots=[];
    const fingers=input&&input.placed&&input.travel>9?input:null;
    darken(r,-dishX,prepY+.004,-.55,.402,.288);
    darken(r,dishX,prepY+.004,-.55,.398,.281);
    for(const side of [-1,1]){
        r.prop('Board',trs(dishX*side,prepY+.012,-.518,.047*side,.992,0,0,1,.827),side===1?[1,.938,.87,0]:STYLE);
    }
    s.ingredients=[camera.project(-dishX,top,-.521),camera.project(dishX,top,-.521)];
    for(let j=0;j<4;j++){
        const x=-dishX+(j%2-.5)*.201,z=-.506+(floor(j*.5)-.5)*.179;
        s.dots.push(camera.project(x,top+.034,z));
        darken(r,x,top,z,.122,.103,j<b.dough?.546:.184);
        if(j<b.dough&&!(fingers&&fingers.source==="dough"&&fingers.index===j))r.prop("Dough",trs(x,top,z,j*.964,1.039));
    }
    for(let j=0;j<6;j++){
        const x=dishX+(j%3-1)*.143,z=-.509+(floor(j/3)-.5)*.17;
        s.apricots.push(camera.project(x,top+.07,z));
        darken(r,x,top,z,.091,.079,j<b.fruit?.484:.198);
        if(j<b.fruit&&!(fingers&&fingers.source==="fruit"&&fingers.index===j))
            r.prop("Apricotgold",trs(x,top+.058,z,j*1.554,.857,-.38,.18));
    }
    const offset=.208;
    darken(r,0,prepY+.003,.211,.838,.637,.611);
    r.prop("Pan",trs(.0,prepY+.013,.214,.008,1.137,0,0,1.266,1.576));
    const active=s.focus,ins=prepY+.052;
    for(let j=0;j<4;j++){
        const x=(j%2-.5)*.476,z=offset+(floor(j/2)-.5)*.389;
        const q=camera.project(x,ins+.055,z);
        s.hits.push(q);
        const peel=fingers&&fingers.source==="slot"&&fingers.index===j;
        let glowing=active===j||!!fingers&&fingers.over===j;
        if(cakes.length<=j){
            r.disc(trs(x,ins,z,0,.254),glowing?[1,.721,.162,-.964]:[.856,.47,.171,-.573]);
            continue;
        }
        if(glowing)r.disc(trs(x,ins+.002,z,0,.322),[1,.816,.297,-.99]);
        darken(r,x,ins,z,.234,.221,.785);
        r.prop("Doily",trs(x,ins+.003,z,j*.118,1.476));
        if(peel)continue;
        const rise=s.slot===j||j===cakes.length-1?clamp((s.age-s.bounce)/.34):1;
        const bounce=book.calm?0:sin(Math.PI*rise);
        const k=cakes[j],motion=1.266+bounce*.088+(active===j?.092:0);
        const board=trs(x,ins+.009+.044*bounce+(active===j?.045:0),z,
            j*.631+active*.019-.161*bounce,motion,.13*bounce,0,motion*(1-.273*bounce));
        treat(r,k,board,s.sample?0:book.trim[j],true);
    }
    // Keep the projected depth of the picked object constant while it is in the hand.
    if(fingers){
        const h=ins+.246,at=camera.ray(fingers.x,fingers.y-8,h);
        if(at){
            const x=at.x,z=at.z;
            darken(r,x,ins+.162,z,.131,.127,.426);
            const slot=fingers.source==="slot";
            if(slot)treat(r,book.tray[fingers.index],trs(x,h,z,.246,1.284,-.194,.149),book.trim[fingers.index],true);
            else r.prop(fingers.source==="dough"?"Dough":"Apricotgold",trs(x,h,z,t*.386,1.44,-.18));
        }
    }
    if(!r.low){
        r.prop("Rolling",trs(-.852,prepY+.117,-.041,1.373,1.276));
        r.prop("Rollboard",trs(.989,prepY+.042,.111,1.617,1.242));
        r.prop("Sweetcase",trs(1.014,prepY+.053,.204,1.634,1.46));
        for(let i=0;i<4;i++)r.prop("Floret"+(1+i),trs(1+.011*i,prepY+.092,.381-.126*i,.231,1.81));
        for(let i=0;i<4;i++)pinMarks(r,-.768+.065*cos(i*3.38),prepY+.007,.179*i-.583,i*.61,.817);
    }
}
function planButton(k,blocked=false){
    const id=k===0?'pie':'roll';
    return keyButton(id,'<span class="recipe-main">'+icon(id)+'<b>'+goods[k]+'</b>'+icon("coin")+'<strong>'+pricing(k)+'</strong></span>'+
     '<span class="recipe-needs">面团 × 1<span>杏 × '+(2-k)+'</span></span>',"","recipe"+(blocked?" spent":""));
}
function benchPanel(s){
    const b=balance(),focus=s.focus,stamp=s.stamping,edit=focus!==-1;
    const on=edit?book.tray[focus]:-1;
    const limit=canPack();
    const dry=(!b.dough&&!edit);
    const splitOk=b.pie>0&&b.dough>0;
    const mixOk=b.roll>1;
    const racks=stamp?'<div class="moulds">'+flowerStamp.map((name,i)=>i===0?"":
        keyButton("seal"+i,name,"","seal"+i+(i===s.pattern?" chosen":""))).join("")+'</div>':
        '<div class="choices">'+planButton(0,dry||b.fruit<2-(edit?2-on:0))+planButton(1,dry||!b.fruit&&!edit)+'</div>';
    let main="";
    if(stamp)main=action("finish-seal","收好花模","yes");
    else if(edit){
        const change=on===0&&splitOk?keyButton("split","拆成两卷","roll","small"):on===1&&mixOk?
                     keyButton("merge","合成一派","pie","small"):"";
        main=change+keyButton("remove","撤下","minus","small");
    }else if(limit)main=action("pack","端去烤","flame","gold");
    else main=keyButton("recipe-book","试配方","book","small");
    return hudTitle("摆烤盘",meter("预计 "+b.amount+" 枚","coin")+
       (limit?roundButton("recipe-book","book","试配方","bench-book"):""))+
      '<div id="left-flour" class="fixed-point source-count">'+icon("dough")+'面团 '+b.dough+'</div>'+
      '<div id="left-fruit" class="fixed-point source-count">'+icon("fruit")+'杏 '+b.fruit+'</div>'+
      '<section class="work-orders"><div class="counter-text">'+tableHint(s,b)+'</div>'+racks+
      '<div class="work-tools">'+roundButton("undo","again",edit||stamp?"返回":"撤销上次")+
      ((!edit&&!stamp&&book.tray.length)?keyButton("stamp","压花","star","small"):"")+
      main+'</div></section>';
}


function benchAction(id){
    if(workshopButton(id))return;
    const s=stage,focus=s.focus;
    if(id==="undo")undoDough();
    if(id==="remove"&&focus!==-1)kneadOne(-1,focus);
    if(id==="recipe-book"){diary(1);return}
    if(id==="split"&&focus!==-1)splitRoll(focus);
    if(id==="merge"&&focus!==-1)splitRoll(focus,book.tray.findIndex((k,j)=>j!==focus&&k===1));
    if(id==="stamp"||id==="finish-seal"){
        s.stamping=!s.stamping;s.focus=-1;playCue("icing",.968);touchUp();
    }
    if(id.indexOf("seal")===0){
        s.pattern=Number(id.slice(4));
        playCue("stamp",.46);touchUp();
    }
    if(id==="pie"||id==="roll"){
        const k=id==="pie"?0:1;
        if(book.tray[focus]===k){s.focus=-1;touchUp();return}
        kneadOne(k,focus);
    }
    if(id==="pack"&&canPack()){
        if(onWheels())mountWheel(false);
        book.phase=1;playCue("clatter",1.062);
        remember();
        toVillage(true);toast("双手端好，走到旁边的砖炉","flame");
    }
}
function benchStart(p){
    if(p.button)return;
    const s=stage,b=balance(),rad=max(29,s.ppm*.236);
    const slot=hitProjected(s.hits,p,rad);
    if(slot!==-1){
        if(slot<book.tray.length){p.source="slot";p.index=slot;p.placed=!s.stamping}
        else p.empty=true;
    }else if(!s.stamping){
        for(const source of ["fruit","dough"]){
            const fruit=source==="fruit";
            const points=fruit?s.apricots:s.dots;
            const i=hitProjected(points,p,max(28,s.ppm*.224),j=>j<(fruit?b.fruit:b.dough));
            if(i!==-1){p.placed=true;p.index=i;p.source=source;break}
        }
    }
    if(p.placed)haptic();
}
function benchUp(p){
    if(p.button)return;
    const s=stage;
    const hit=p.over;
    if(p.source==="slot"){
        if(p.travel<=12||hit===p.index||!p.placed){choosePastry(p.index);return}
        if(hit===undefined||hit<0||hit>=book.tray.length){
            if(p.y<s.hits[0].y-s.ppm*.152)kneadOne(-1,p.index);
            else choosePastry(p.index);
            return;
        }
        if(book.tray[p.index]===1&&book.tray[hit]===1){splitRoll(p.index,hit);return}
        const a=p.index,b=hit,old=keepTray();
        for(const row of [book.tray,book.trim]){const k=row[a];row[a]=row[b];row[b]=k}
        applyTray(s,old,b,"order");return;
    }
    if(p.placed){
        if(hit>=0&&hit<book.tray.length){
            if(p.source==="dough")splitRoll(hit);
            else if(book.tray[hit]===1)kneadOne(0,hit);
            else toast("这只派里已经有两颗杏了","fruit");
        }else if(p.source==="dough"&&balance().pie&&p.travel<=12)splitRoll(book.tray.indexOf(0));
        else if(p.source==="fruit"&&balance().roll&&p.travel<=12)kneadOne(0,book.tray.indexOf(1));
        else toast("试试把原料放到盘里的点心上","wheat");
        return;
    }
    if(s.focus!==-1){s.focus=-1;touchUp()}
    else if(p.empty)toast("轻点配方，就能在空位上做点心","dough");
}
routes.bench={
    enter(s){
        kitchen();Object.assign(s,{history:[],hits:[],dots:[],apricots:[],slot:-1,focus:-1,
            bounce:-2,pattern:1,stamping:false,note:"",noteTime:-11});
    },
    html:benchPanel,frame:benchFrame,
    hud(s){
        if(!s.ingredients)return;
        ["left-flour","left-fruit"].forEach((id,i)=>{
            const p=s.ingredients[i];
            const mid=(s.ingredients[0].x+s.ingredients[1].x)*.5;
            const gap=view.compact||view.low?29:view.land?39:47;
            const x=mid+(i?1:-1)*max(gap,abs(p.x-mid));
            positionTag(id,{x,y:p.y-s.ppm*.239,depth:1});
        });
    },
    down:benchStart,move(p){
        if(p.placed)p.over=hitProjected(stage.hits,p,max(35,stage.ppm*.273));
    },up:benchUp,action:benchAction
};


function hotPan(r,plate,filled,stamp,raw,scale=1,skip=-1){
    r.prop("Pan",plate);
    const slots=[];
    for(let i=0;i<filled.length;i++){
        const k=filled[i],x=(i%2-.5)*.405,z=(floor(i/2)-.5)*.226;
        const g=product(plate,trs(x,.032,z,i*.123,scale*.882));
        slots.push(projectM(g,0,.066,0));
        if(skip===i)continue;
        treat(r,k,g,stamp[i],raw);
    }
    return slots;
}
function lightOven(){
    const s=stage;
    if(s.mode!==0)return;
    s.mode=1;s.start=s.age;
    playCue("clatter",1.);haptic();touchUp();
}
function fanOven(n=1){
    const s=stage;
    if(s.mode!==2)return;
    s.fan=clamp(s.fan+.536*n);
    if(s.age-s.rustle>.173){
        s.rustle=s.age;playCue('fan'+(s.swing%3+1),1.5);
        s.swing++;haptic();
    }
}
function baked(manual=true){
    const s=stage;
    if(s.mode!==2||book.phase!==1)return;
    if(s.heat<.538){
        toast("里面还软，等麦穗走到金色的地方","flame",1.218);
        return;
    }
    const golden=manual&&s.heat>=.706&&s.heat<=.922;
    book.heat=golden?3:(manual?1:2);
    if(book.plan&&golden&&manual&&book.plan.stampDay!==book.day){
        book.rosettes++;book.plan.golden++;book.plan.stampDay=book.day;
    }
    book.phase=2;
    s.start=s.age;s.mode=3;
    playCue("flaky",1.1);playCue(golden?"chime":"ding",1.);
    haptic("medium");scatterAt(s.door,true);remember();touchUp();
}
function ovenTick(s,dt){
    const elapsed=s.age-s.start;
    if(book.plan&&book.plan.auto){
        if(s.mode===1&&elapsed>.65){s.mode=2;s.start=s.age;touchUp()}
        if(s.mode===2){s.heat=clamp((s.age-s.start)*.77);if(s.heat>=.635)baked(false)}
        if(s.mode===3&&s.age-s.start>1.05)sellLoaf();
        return;
    }
    if(s.mode===1&&elapsed>.792){
        s.mode=2;s.start=s.age;touchUp();playCue("crackle",1.277);playCue("latch",.71);
    }else if(s.mode===2){
        if(input&&input.button==="fan"&&gameTime-input.at>.152)fanOven(dt*5);
        s.fan=max(0,s.fan-dt*1.167);
        s.heat+=(.113+.166*s.fan)*dt;
        if(s.heat>=.706&&!s.ready){
            s.ready=true;playCue("ding",1.278);haptic();touchUp();
        }
        if(s.heat>=.923&&s.ready===true){s.ready=2;touchUp()}
        if(s.heat>=1)baked(false);
    }
}
function ovenHtml(s){
    const done=s.mode===3;
    const heat=book.heat;
    if(book.plan&&book.plan.auto)return promptTray("外婆照着你的单子开炉。",action("settle-fast","快进到收店","go","gold"));
    const name=heat===3?"金黄酥脆，街坊们有口福了":heat===2?"炉铃提醒了小满，正好赶上":"软乎乎的，像云朵一样";
    const start=s.mode<2;
    let words=done?name:start?"把烤盘向上推进炉膛":"左右滑动扇风，麦穗进入金色时出炉";
    if(!done&&s.ready)words=s.ready===true?"现在出炉，外皮正好酥脆！":"快出炉，面包已经香透了";
    const meterBar=!done&&!start?'<div class="oven-meter"><div class="heat-zone"></div><i id="firehand">'+icon("wheat")+'</i></div>':"";
    if(book.plan){
        const pay=book.heat===3?"火候正好，收到一朵绣花，可以在裁缝铺换花色。":"面包出炉了。船上的人都在等呢。";
        return loafBar("砖炉",book.tray.length+" 份")+meterBar+
            promptTray(done?pay:!s.ready?"拿准火候，金色出炉能多得一朵绣花。":words,
            done?action("to-stall","打开售卖窗","pie","gold"):
            keyButton("fan","扇风","wind","small")+action("pop","出炉","wheat",s.ready===true?"gold":""));
    }
    return hudTitle("面包房的砖炉",meter(book.tray.length+" 份","pie"))+
        meterBar+
        promptTray(words,done?nextJob("去开店"):start?action("bake","送进炉膛","flame","gold"):
            keyButton("fan","按住扇风","wind","small")+action("pop","出炉","wheat",s.ready===true?"gold":""));
}


function ovenFrame(r,t,dt,s){
    ovenTick(s,dt);
    const a=s.age-s.start;
    const moved=s.mode===3?1.-ramp(.357,1.038,a):s.mode===0?s.drag:ramp(0,.427,a);
    const shut=s.mode===3?1.-ramp(.045,.434,a):s.mode===0?0:ramp(.447,.812,a);
    const plate=stage.mode===3?1.-moved:0;
    const x=-8.29,z=-1.18,angle=.091;
    const area=centreScreen(48,view.land?68:142,.5,.491);
    const ppm=min(area.width/1.73,(area.height+34)/1.987);
    frameAt(x+.077,1.121-.18*plate,z+.999+plate*.373,angle+.067-.061*plate,.283+.402*plate,
        3.711,ppm*(1+.337*plate),area);
    country(r,t,null,true,.312+.16*shut);
    const m=at(x,z,angle,.991);
    r.wind[3]=-.12-.613*shut-.215*s.fan;
    r.active=null;
    r.prop('Oven',m);
    const hinge=product(m,trs(0,.798,.927,0,1,1.634*(1-shut)));
    r.prop('Door',hinge);
    r.prop("Charcoal",product(m,trs(0,.884,.884,0,.936)));
    const prepared=product(m,trs(0,.94+.014*(1-moved),.912+.481*(1-moved),0,.874,.042*(1-moved)));
    if(shut<.76)hotPan(r,prepared,book.tray,book.trim,s.mode<3);
    s.door=projectM(hinge,0,.404,.182);
    s.range=max(60,ppm*.619);
    if(s.mode===0&&!input)s.drag=lerp(s.drag,0,follow(22,dt));
    if(s.mode===2||s.mode===1){
        const wiggle=.086*sin(5.215*t)+.476*s.fan*sin(14.436*t);
        const fan=product(m,trs(-.421,.696,1.591,.391,1.184,-.251+wiggle,.436+wiggle));
        r.prop("SunsetFan",fan);
        r.prop("Tassel",product(fan,trs(0,-.097,0,0,1,0,.03+2*wiggle)));
    }


    if(s.mode===1||s.mode===2){
        const strength=s.heat+.21*s.fan;
        if(!book.calm)for(let j=0;j<(r.low?4:10);j++){
            const v=mod(t*.622+.274*j,1);
            const c=(.057+.15*v)*cos(j*2.114+t);
            const p=product(m,trs(c,1.269+.497*v,1.238+.063*sin(j*2.3),v*4,.016*(1-v)*(.52+strength),.079,.469*cos(j+t),.041,.007*(1-v)));
            cylinder(r);r.prop("spool",p,[1.521,.785+.061*j,.118,0]);
        }
    }
}
routes.oven={
    enter(s){
        Object.assign(s,{mode:0,start:0,fan:0,drag:0,swing:0,rustle:-2,ready:false,heat:0});
        kitchen();
        if(book.plan)lightOven();
    },
    frame:ovenFrame,html:ovenHtml,
    hud(s){
        const n=$("firehand");
        if(n)n.style.left=(s.heat*100).toFixed(2)+"%";
    },
    move(p){
        if(p.button)return;
        const s=stage;
        if(s.mode===0){
            s.drag=clamp((p.oy-p.y)/s.range);
            if(s.drag>.64){lightOven();s.start=s.age-.284}
        }
        if(s.mode===2&&!(book.plan&&book.plan.auto))fanOven(abs(p.x-p.px)/42);
    },
    up(p){if(!p.button&&p.travel<18){if(stage.mode===0)lightOven();else if(stage.mode===2&&stage.ready)baked()}},
    action(id){
        if(book.plan){
            if(loafNav(id))return;
            if(id==="to-stall"){sellLoaf();return}
            if(book.plan.auto){
                if(id==="settle-fast"){
                    if(book.phase===1){stage.mode=2;stage.heat=.64;baked(false)}
                    harvestLoaf();
                }
                return;
            }
        }
        if(workshopButton(id))return;
        if(id==="bake")lightOven();
        if(id==="fan")fanOven();
        if(id==="pop")baked();
    }
};


// Outside the counter the child pulls the braided cords. Then the point
// of view moves inside, so a swipe from the sill is an offer to a visitor.
const windowX=shopX+2.59,windowZ=shopZ+3.75;
function smallTill(r,m,take,kick=0){
    r.prop("Ledgercase",m);
    r.prop("Cashdrawer",product(m,trs(0,0,.129*kick)));
    r.prop("Giltcat",product(m,trs(0,.427+.031*kick,0,.17*kick,.961,.09*kick)));
    for(let i=0;i<2;i++){
        const value=i?floor(take/10):take%10;
        r.prop("Cipherring",product(m,trs(i?-.0457:.0457,.26,.014,0,1,-value*TAU*.1)));
    }
}
function shopShutters(r,amount,tug){
    const root=trs(windowX,0,windowZ);
    const a=Math.acos(lerp(.99967,.1234,amount));
    const top=product(root,trs(0,2.446,-.312,0,1,-a));
    r.prop("Sashhead",top);
    r.prop("Sashfoot",product(top,trs(0,-.701,0,0,1,2*a)));
    r.prop('Sashtrack',top);
    for(const dir of [-1,1]){
        const x=1.601*dir;
        r.prop('Sashturn',product(root,trs(x,2.432,.336,0,1,-dir*amount*TAU*1.45)));
        const yy=(dir===1?1.466:1.291)+.611*amount-tug*.34;
        r.prop('Sashcord',product(root,trs(x,2.432,.406,0,1,0,0,2.241-yy)));
        r.prop('Sashpull',product(root,trs(x,yy,.406,0,1)));
    }
}
function raiseWindow(q){
    const s=stage;
    if(s.open||q<.001)return;
    s.sash=clamp(q);
    if(s.sash>=.916){
        s.open=true;s.switchAt=s.age;
        playCue("shutter",1.128);playCue('latch',1.);haptic("medium");touchUp();
    }
}
function startServing(s){
    if(daybreak){daybreak.customer(s);return}
    if(book.phase===4)return;
    const first=book.phase===2;
    if(first){book.phase=3;checkpoint()}
    const sold=count(book.sold);
    const options=[];
    for(let i=0;i<book.tray.length;i++){
        if(!(book.sold&(1<<i)))options.push(i);
    }
    s.sale=sold;s.traces=null;
    s.who=guests[(sold+book.day-1)%guests.length];
    const prefer=[0,1,0,1][guests.indexOf(s.who)];
    const best=options.find(j=>book.tray[j]===prefer);
    s.want=best===undefined?book.tray[options[0]]:prefer;
    s.welcome=s.age;
    s.tx=-1;s.hold=0;s.response="";s.heard=false;
    s.wish=marketLine(s.who,s.want);
    touchUp();
}
function marketLine(id,k){
    if(book.plan&&book.day<=3){
        const bun=goods[k];
        const arrivals=[
            ["趁热给我一只"+bun+"！我去码头给大家分船餐。",
             "送汽水的船靠岸啦。顺路捎只"+bun+"。",
             "来只"+bun+"吧。瞭望台上能看见你妈妈的船了。",
             "最后一袋我来送。小满，给我一只"+bun+"。"],
            ["大副要一只"+bun+"，他说能熬到下个港口。",
             "首班船快开了，给我一只"+bun+"！",
             "水手的行李上船啦。我的"+bun+"能装进兜里吗？",
             "帮厨的小姑娘爱吃"+bun+"，我替她捎去。"],
            ["我把这只"+bun+"送去杏花会。麦粒，一起走吗？",
             "来一只"+bun+"。小满，今天的汽水也是杏子味！",
             "花车来了！我要一只"+bun+"，路上边走边吃。",
             "给我来一只"+bun+"。开完店，我们也去看花。"]
        ];
        if(book.day===3&&book.plan.pledge===2)return ["最小的那个喜欢"+bun+"，给他一只。",
            "第二个孩子要一只"+bun+"。他把帽子戴反了，好可爱！",
            "第三份我捎走。来一只"+bun+"。","最后这只"+bun+"，我带给掌舵的孩子。"][stage.sale];
        return arrivals[book.day-1][guests.indexOf(id)];
    }
    const lines={
        pu:["来只杏派！我给风车坡的伙伴带去。","甜卷拿稳了，我还要骑车上山。"],
        su:["杏派配冰汽水，你说搭不搭？","甜卷来一个，汽水摊快要开张啦。"],
        gu:["一只杏派，正好赶上开场。","来一个甜卷。像不像幕布卷起来？"],
        lin:["给外婆留的杏派，能分我一小口吗？","忙了半天，我也排个队。一个甜卷！"]
    };
    return lines[id][k];
}
function offer(k){
    const s=stage;
    if(s.tx!==-1||k<0||k>=book.tray.length||book.phase!==3||book.sold&(1<<k))return;
    if(book.tray[k]!==s.want){
        playCue("tap_shell",.79,.792);
        s.wish=actorName[s.who]+"想要的是"+goods[s.want]+"，再看看烤盘吧。";
        s.miss=s.age;touchUp();return;
    }
    s.tx=k;s.hold=s.age;
    haptic();playCue("china",.981);touchUp();
}
function registerSale(s){
    if(daybreak){daybreak.earn(s);return}
    if(s.tx<0||s.response)return;
    const value=serve(s.tx,!!s.traces);
    if(!value)return;
    s.price=value;
    const thanks=["慢慢来，等着你的下一炉。","软乎乎的，像咬到一朵云。","要是每天都有就好了。","好酥！连碎屑也舍不得掉。"];
    s.response=s.traces?"蜜真香！这 "+nectarOrders()[s.sale][1]+" 朵绣花送你。":thanks[book.heat];
    s.returned=s.age;
    playCue("drawer",.919);playCue("coin",1.266);haptic("medium");
    if(s.hits[s.tx])scatterAt(s.hits[s.tx],true);
    touchUp();
}
function shopDayEnd(){
    if(book.phase!==4)return;
    const gap=max(0,coinGap()-book.spare);
    if(book.plan){openLoaf("bill");return}
    if(!book.home&&gap>0){
        dialogue("lin",[
            say("man","这一炉都卖光了……还差 "+gap+" 枚。","listen","worry"),
            say("lin","陶叔的孙女在海边藏了九只陶贝。他答应过，捡到一只就能当一枚贝币。","hand"),
            say("man","走，麦粒！退潮了，比比谁先找到。","cheer","laugh")
        ],()=>toVillage(true),"shop","赶海去");
    }else{
        toVillage(true);toast(book.home?"今天辛苦了，太阳要下山了":"凑齐铜料了，快去找陶叔","coin");
    }
}
function shopHud(s){
    const end=book.phase===4,start=book.phase===2;
    if(book.plan&&book.plan.auto&&!end)return promptTray("外婆在招呼客人，已收 "+book.take+" 枚。",action("settle-fast","快进到收店","go","gold"));
    const till=book.plan?loafBar(end?"收店":"售卖窗","实收 "+book.take+" 枚"):hudTitle(start?"面包房开张":end?"今日售罄":"风铃面包房",meter("实收 "+book.take+" 枚","coin"));
    if(start)return till+promptTray("向下拉绳，和外婆一起打开花窗"+progressStrip(s.sash),
         action("open-stall","拉绳开店","sun","gold"));
    if(end&&s.age-s.returned>.738){
        const b=balance();
        return till+'<div class="receipt"><div class="receipt-head">'+icon("wheat")+
             fair()[0]+' · 已售罄</div><div class="receipt-row">杏派 '+b.pie+' × '+pricing(0)+'　甜卷 '+b.roll+' × '+pricing(1)+'</div>'+
            '<div class="receipt-sum">'+icon('coin')+' 合计 '+book.take+' 枚</div></div>'+
            promptTray(book.home?"晚风吹过来，今天可以收摊了":coinGap()>book.spare?"还差 "+(coinGap()-book.spare)+" 枚，问问外婆吧":"换铃舌的钱够了！",
                (book.honey?keyButton("list","绣花 "+embroidery(book.day,book.poured).value+" 朵","seed","small"):"")+
                action("close-day",book.home?"打烊":"收好贝币","bag","gold"));
    }
    const line=s.response||s.wish;
    const sold=s.response?'<strong class="order-cash">＋'+s.price+' 枚</strong>':"";
    return till+'<div class="order">'+icon(s.want===0?"pie":"roll")+
      '<div><b>'+actorName[s.who]+'</b>　'+escapeText(line)+'</div>'+sold+'</div>'+
      promptTray(s.tx===-1?(book.honey?"直接递上"+goods[s.want]+"，或看看花样单":"点一下"+goods[s.want]+"，或拖到"+actorName[s.who]+"手上"):"",honeyBoard(s),"flower-sale");
}


function outsideShop(r,t,dt,s){
    const c=centreScreen(62,111,.5,.485);
    const p=min(c.width/4.01,(c.height+41)/3.42);
    const lens=atlas.stall.lens;
    frameAt(shopX+lens[0],lens[1],shopZ+lens[2],lens[3],lens[4],lens[5],p,c);
    country(r,t,null,true,.287);
    if(input&&input.button==="open-stall"&&gameTime-input.at>.182)raiseWindow((gameTime-input.at)*1.44);
    s.draw=lerp(s.draw,s.open?1:s.sash,follow(9.827,dt));
    if(!s.open&&!input)s.sash=lerp(s.sash,0,follow(8.16,dt));
    const k=sin(s.draw*Math.PI),atRest=book.calm?0:k;
    bakery(r,t,s.draw,.086*sin(t*4.69),book.home,false,true);
    shopShutters(r,s.draw,atRest);
    hotPan(r,trs(windowX,.992,windowZ,0,.695),book.tray,book.trim,false);
    s.range=max(67,p*1.17);
    for(let i=0;i<2;i++){
        const d=i===0?-1:1;
        showActor(r,i?"lin":"man",windowX+1.309*d,0,windowZ+.661,Math.PI-.728*d,dt,
            {action:"reach",phase:clamp(1.-k*.6),once:true,joy:.451,close:false,
                tilt:-.147,up:.086});
    }
    kitten(r,windowX-.521,.012,windowZ+.675,-1.596,.036,0,.968);
    if(s.open&&s.age-s.switchAt>.632){playCue("hello",1.043);startServing(s)}
}
function guestShop(r,t,dt,s){
    const end=book.phase===4;
    const since=s.age-s.welcome;
    const through=s.tx>=0?s.age-s.hold:0;
    const hand=ramp(0,.49,through),cash=s.response?clamp((s.age-s.returned)/.34):0;
    const received=s.response?1:0;
    const depart=(!end&&s.response)?ramp(.37,1.05,s.age-s.returned):0;
    const who=s.who;
    const arrival=book.calm?1:ramp(.0,.761,since);
    const x=windowX,z=windowZ+.719;
    const gx=x+1.398*(1.-arrival)-1.416*depart;
    const h=actorSizes[who];
    const c=centreScreen(view.land?76:129,view.land?book.honey?63:37:book.honey?141:87,.498,.523);
    const focus=1.26;
    const scale=min(c.width/1.611,(c.height+(view.land?51:34))/1.423);
    const near=view.land?2.731:2.29;
    const target=windowZ+.269;
    frameAt(x,focus,target,Math.PI,.286,near,scale,c);
    country(r,t,null,true,end?.591:.318);
    const counter=trs(x,.0,windowZ-.194,Math.PI,1.44,0,0,1.115,1.353);
    r.prop("Worktable",counter);
    const drawer=clamp(sin(Math.PI*cash));
    smallTill(r,trs(windowX+.852,1.002,windowZ+.017,-.305,.884),book.take,drawer);
    if(!r.low){
        r.prop('Daisies',trs(x-.993,.991,windowZ+.239,0,.52));
        r.prop("Basket",trs(x-1.343,1.002,windowZ-.249,.391,.954));
    }
    const walk=arrival<.942||depart>.057;
    const face=1.-ramp(.48,1.051,through);
    const glance=!s.response&&s.tx<0;
    const gesture=walk?"walk":s.tx!==-1?"hold":since<2.15?"wave":"idle";
    const opt={action:gesture,phase:walk?mod(.041+since*1.171,1):s.tx!==-1?mod(since/3.,1):
        since<2.15?clamp((since-.673)/1.52):undefined,
        close:!r.low,once:!walk&&gesture==="wave",joy:.159+.481*received,
        tilt:glance?.236:.178+.186*face,cock:.091*glance,
        eyes:-.157,up:glance?-.6:-.12,mouth:since<2.876||s.response?.16+.111*sin(t*18):0};
    const yaw=Math.PI-1.13*(1-arrival)-1.361*depart;
    const step=max(.0,1.19-1.051*h);
    const person=showActor(r,who,gx,step,z,yaw,dt,opt);
    s.buyer=camera.project(gx,1.236*h+step,z);
    const pan=trs(x,1.006,windowZ-.072,Math.PI,1.24,0,0,1.143,1.074);
    r.prop("Pan",pan);
    s.hits=[];
    const pointer=input&&input.relay&&input.travel>7?input:null;
    for(let j=0;j<book.tray.length;j++){
        const k=book.tray[j];
        const sx=(j-(book.tray.length-1)*.5)*.22;
        const origin=product(pan,trs(sx,.032,0,0,1));
        s.hits.push(projectM(origin,0,.068,0));
        if(book.sold&(1<<j)&&j!==s.tx)continue;
        let lift=product(pan,trs(sx,.031,.0,j*.271,.968));
        if(s.tx===j){
            const rest=product(parcel(person),trs(0,0,.008,0,.843));
            const dest=[rest[12],max(rest[13],1.067),rest[14]];
            lift=trs(lerp(origin[12],dest[0],hand),lerp(origin[13],dest[1],hand)+sin(hand*Math.PI)*.362,
                lerp(origin[14],dest[2],hand),Math.PI+hand*.747,1.06-hand*.154);
            if(hand>.94)r.prop("Plate",product(lift,trs(0,-.026,0,0,1.216)));
        }else if(pointer&&pointer.index===j){
            const dst=camera.ray(pointer.x,pointer.y-11,1.187);
            if(dst)lift=trs(dst.x,1.193,dst.z,.033,1.12,-.22,.12);
        }
        if(daybreak)daybreak.pastry(r,s,k,j,lift,pan,person,hand);
        else treat(r,k,lift,book.trim[j]);
        if(s.traces&&s.tx===j)gild(r,s.traces,lift,k,true);
    }
    if(book.honey){
        const car=trs(x+.663,1.002,windowZ-.143,1.629,1.17);
        r.prop("Honeybus",car);
        for(const dx of [-1,1])for(const dz of [-1,1])
            r.prop("Tinywheel",product(car,trs(.077*dx,.014,.056*dz)));
        const vessel=product(car,trs(0,.0473,0,Math.PI,1.217));
        r.prop("Honeyjar",vessel);
        const left=book.honey-embroidery(book.day,book.poured).cost;
        if(left)r.prop("RawHoney",product(vessel,trs(0,.02+.029*left,0)));
    }
    s.hitRadius=max(34,scale*.173);
    if(!s.heard&&arrival>=1){playCue("stand",.69,.863+h*.161);s.heard=true}
    if(s.tx!==-1&&through>=.472)registerSale(s);
    if(s.response){
        const wait=s.age-s.returned;
        if(end&&wait>.74&&!s.final){s.final=true;touchUp()}
        else if(!end&&wait>1.076)startServing(s);
        if(wait<.806&&!r.low){
            const q=ramp(0,.806,wait);
            for(let i=0;i<s.price;i++){
                const a=.081*i;
                if(q<a)continue;
                const fly=clamp((q-a)/(1.-a));
                r.prop("Coin",trs(x+.71*fly,1.291+.47*sin(Math.PI*fly),z-.679*fly,t*4.117+.396*i,1.31,.634));
            }
        }
    }
}


routes.shop={
    enter(s){
        Object.assign(s,{sash:0,draw:0,open:false,switchAt:0,tx:-1,hits:[],miss:-1,final:false});
        if(book.phase===3){
            startServing(s);
            if(s.delivery&&canGlaze(s.sale)){
                s.traces=s.delivery.traces;s.welcome=-1.285;offer(s.delivery.slot);
            }
        }else if(book.phase===4){
            s.tx=book.tray.length-1;s.who=guests[mod(s.tx+book.day-1,4)];
            s.response="谢谢！";s.returned=-3;s.welcome=-4;s.price=0;s.final=true;
        }
        cue("bunting","harbor",.362);
    },
    html:shopHud,
    frame(r,t,dt,s){
        if(book.plan){
            fastCounter(s);
            if(book.phase===4&&s.age-s.returned>.73){shopDayEnd();return}
        }
        if(book.phase===2)outsideShop(r,t,dt,s);
        else guestShop(r,t,dt,s);
    },
    hud(s){if(book.phase===2)strip(s.sash)},
    down(p){
        if(p.button)return;
        if(book.phase===2&&!stage.open){p.cord=true;return}
        if(book.phase===3&&stage.tx===-1){
            const a=hitProjected(stage.hits,p,stage.hitRadius,i=>!(book.sold&(1<<i)));
            if(a!==-1){p.relay=true;p.index=a;haptic()}
        }
    },
    move(p){if(p.cord)raiseWindow((p.y-p.oy)/stage.range)},
    up(p){
        if(p.relay&&(p.travel<=18||p.y<p.oy-22))offer(p.index);
        else if(p.cord&&p.travel<17)raiseWindow(1);
    },
    action(id){
        if(book.plan&&loafNav(id))return;
        if(id==="settle-fast"){harvestLoaf();return}
        if(id==="leave"&&book.phase===4){shopDayEnd();return}
        if(workshopButton(id))return;
        if(id==="list"){planEmbroidery("shop");return}
        if(id==="glaze"&&stage.tx===-1&&canGlaze(stage.sale)){
            const slot=book.tray.findIndex((k,i)=>k===stage.want&&!(book.sold&(1<<i)));
            if(slot>=0)setStage("glaze",{slot,who:stage.who});
            return;
        }
        if(id==="open-stall")raiseWindow(1);
        else if(id==="close-day")shopDayEnd();
        else if(id.indexOf("serve-")===0)offer(Number(id.substring(6)));
    }
};
