// The two prices in Grandma's station are integers in half-coins. There
// is no tolerance when a scale is level or the station spends its last coin.
function railOffer(d,p,q){
    const list=[(p+2*q)/2,(p+q)/2];
    const extra=list.map((v,i)=>v-pricing(i,d));
    const maximum=best(d).value,total=2*p+3*q;
    const covers=extra[0]>=0&&extra[1]>=0;
    return {list,extra,maximum,total,covers,fits:total<=maximum,green:covers&&total<=maximum};
}
function certificate(day){
    for(let p=0;p<=6;p++)for(let q=0;q<=6;q++)if(railOffer(day,p,q).green)return [p,q];
    return null;
}
function residual(day,a,b){
    const [p,q]=certificate(day),o=railOffer(day,p,q);
    const waste=(4-a-b)*p/2+(6-2*a-b)*q/2;
    const lost=a*o.extra[0]+b*o.extra[1];
    return {p:p/2,q:q/2,waste,lost,base:o.maximum,sold:a*pricing(0,day)+b*pricing(1,day)};
}
function visitRail(){
    if(!noted("loft")){
        dialogue("lin",[
            say("lin","这小火车，是妈妈小时候拿饼干铁盒换来的。你当站长，我当店长。","listen"),
            say("man","我要运一袋面粉和六颗杏！外婆出个价。","cheer"),
            say("lin","你来开价。卖掉原料，比烤成点心还不划算，我可不卖。","hand"),
            say("man","两种点心都要比一比，车站也不能超支。","listen","ask")
        ],()=>{note("loft");checkpoint();setStage("rail")},"porch","上阁楼");
    }else setStage("rail");
}
function railHint(s){
    const f=s.offer;
    if(f.green)return "两种原料都能收到。拉下信号，发车吧！";
    if(!f.covers){
        const k=f.extra[0]<0?0:1;
        if(f.total>=f.maximum&&f.extra[1-k]>0)
            return k?"甜卷还差一点。把杏价挪一点给面团？":"杏派还差一点。面团降半枚，杏子涨半枚呢？";
        return "烤成"+goods[k]+"能卖 "+pricing(k)+" 枚，卖原料才 "+f.list[k]+" 枚。外婆摇摇头。";
    }
    if(f.extra[0]>=1&&f.extra[1]>=.5&&s.quote[1])return "一车六颗杏。每颗少付半枚，就省了三枚。";
    if(f.extra[0]>=.5&&f.extra[1]>=.5&&s.quote[0])return "四份面团，每份便宜半枚，还够吗？";
    return "外婆肯卖了。可车站的钱还差 "+(f.total-f.maximum)+" 枚。";
}
function entryLamp(i,s){
    const f=s.offer,diff=f.extra[i],lit=diff>=0;
    return '<span class="offer-lamp '+(lit?'good':'')+'"><b>'+goods[i]+' '+pricing(i)+'</b><span>'+
        (lit?diff===0?'＝':'＜':'＞')+'</span><b>原料 '+f.list[i]+'</b></span>';
}
function changeQuote(s,i,k){
    if(s.running||s.arrived||s.quote[i]===k)return;
    if(k<0||k>6){playCue("thud",.425);return}
    const old=s.quote[i];s.quote[i]=k;
    s.flash=s.age;s.which=i;
    const again=!s.offer.green;
    s.offer=railOffer(book.day,...s.quote);
    const e=book.expeditions;
    e.quote=s.quote.slice();
    checkpoint();
    if(s.offer.green&&again){playCue("tinkle",.865);haptic("medium")}
    else{playCue(k>old?"coin":"peg",.911,.934+k*.047);haptic()}
    touchUp();
}
function departure(s){
    if(s.running||s.arrived)return;
    if(!s.offer.green){
        playCue("jam",.663);
        s.bump=s.age;return;
    }
    s.running=true;s.start=s.age;
    const record=book.expeditions;
    const i=mod(book.day-1,5);
    record.tickets=(record.tickets||0)|(1<<i);
    record.quote=s.quote.slice();
    checkpoint();haptic("medium");playCue("whistle",.661);touchUp();
}
function lampRail(r,m,lit){
    r.prop(lit?"Ready":"Waiting",m);
}
function weighScale(r,t,dt,s,k,slide){
    const beam=s.swing[k],diff=s.offer.extra[k];
    const tilt=-.368*Math.tanh(diff*.946);
    if(book.calm)beam.angle=tilt;
    else{
        const steps=max(1,ceil(dt/.016));
        for(let j=0;j<steps&&j<60;j++){
            const delta=min(.016,dt/steps);
            beam.rate+=(135*(tilt-beam.angle)-12.54*beam.rate)*delta;
            beam.angle+=beam.rate*delta;
        }
    }
    const a=beam.angle,armX=.41*cos(a),armY=.41*sin(a);
    const swing=.018*sin(t*3+k)+beam.rate*.047;
    const x=(k?1:-1)*(.67+slide*2.457);
    const base=trs(x,0,-.108);
    r.prop("Weighpost",base);
    darken(r,x,.006,-.108,.417,.277,.277);
    r.prop("Yoke",product(base,trs(0,.68,.067,0,1,0,a)));
    const left=product(base,trs(-armX,.68-armY,.067,-.122,1,0,swing));
    const right=product(base,trs(armX,.68+armY,.067,.122,1,0,-swing));
    r.prop("Suspended",left);r.prop("Suspended",right);
    r.prop(goodsMesh[k],product(left,trs(0,-.401,0,.234,1.16)));
    r.prop("Dough",product(right,trs(0,-.391,.033,-.081,1.211)));
    r.prop("Apricotgold",product(right,trs(k?.011:.068,-.293,-.038,-.04,.997)));
    if(!k)r.prop("Apricotgold",product(right,trs(-.076,-.302,-.023,3.21)));
    lampRail(r,product(base,trs(0,.1,.223)),diff>=0);
    const deck=trs(x,0,.481);
    r.prop("Tariff",deck);
    r.prop(k?"Apricotgold":"Dough",product(deck,trs(-.18,k?.189:.104,0,k?-.61:-.163,k?1.37:1.53)));
    const quote=s.quote[k],n=ceil(quote/2);
    for(let j=0;j<n;j++){
        const pop=!book.calm&&j===n-1&&s.which===k?.208*(1-ramp(0,.321,s.age-s.flash)):0;
        r.prop(quote-2*j>1?"Fullcoin":"Halfcoin",product(deck,trs(.18,.084+j*.033+pop,0,-.217*j)));
    }
    s.priceHits[k]=projectM(deck,0,.191,0);
    s.beams[k]=projectM(base,0,.928,.066);
    s.beams[k].y-=max(28,view.h*.052);
}
function locomotive(r,m,key,x,scale,run=0,z=0){
    const wagon=product(m,trs(x,.029,z,0,scale));
    r.prop(key,wagon);
    const spin=-(x+run)/(.109*scale);
    for(const sign of [-1,1]){
        for(const dx of (key==="Engine"?[-.24,0,.23]:[-.175,.175])){
            r.prop("Trainwheel",product(wagon,trs(dx,.109,.147*sign,0,1,0,spin)));
        }
    }
    return wagon;
}


function railFrame(r,t,dt,s){
    const passed=s.running||s.arrived?s.age-s.start:0;
    const slot=centreScreen(81,view.columns?105:215,.5,.576);
    if(view.low&&!s.running&&!s.arrived){
        const available=view.h-view.top-view.bottom;
        slot.height=max(71,available-275);
        slot.y=view.top+94+slot.height*.486;
    }
    if(view.columns){
        // Share the safe width with the quote controls until departure.
        const slide=s.arrived?1:book.calm?s.running?1:0:ramp(0,.62,passed);
        const h=view.h-view.top-view.bottom;
        slot.x=lerp(view.left+(view.compact?view.space*.5:slot.width*.247),slot.x,slide);
        slot.y=lerp(view.top+(view.compact?124+(h-124)*.51:101+(h-101)*.505),slot.y,slide);
        slot.height=lerp((h-100)*1.237,slot.height,slide);
        slot.width=lerp(view.compact?view.space:slot.width*.46,slot.width,slide);
    }
    const ride=book.calm?0:ramp(.07,1.06,passed)*(1-ramp(4.05,5.31,passed));
    const ppm=min(slot.width/3.068,slot.height/2.153)*(1+.973*ride);
    const yaw=.249*ride*sin(passed*1.187);
    frameAt(.178*ride*sin(passed*1.067),.437-.08*ride,-.056-.849*ride,yaw,.648-.439*ride,4.817,ppm,slot);
    r.start(t,.267,0);
    r.wind[3]=1;
    r.backdrop();
    r.prop("Loft",trs(-.7,-1.436,-.576,.115,1.242));
    r.prop("Worktable",trs(0,-.887,.076,.006,3.813,0,0,1,3.692));
    const m=trs(0,.023,-.916);
    // A rolling track on the tin toy keeps the engine in reach of a thumb.
    const run=book.calm?0:8.16*ramp(.0,5.26,passed);
    const offset=mod(run+1.36,2.72)-1.36;
    for(let dx=-2;dx<=2;dx++)r.prop("Modelrail",product(m,trs(dx*2.72-offset,0,0)));
    const rec=book.expeditions;
    const collected=rec.tickets||0;
    const x=.051+ride*(.246+.264*sin(passed*1.067));
    const head=locomotive(r,m,"Engine",x,.789,run);
    if(!book.calm){
        for(let i=0;i<4;i++){
            const phase=mod(t*.687+i*.25,1),size=(.27+phase*.612)*(1-ramp(.671,1,phase));
            r.prop("ToySteam",product(head,trs(.242-.456*phase,.524+.624*phase,.06*sin(phase*5.),0,size*7.93)));
        }
    }
    let countCars=0;
    for(let i=0;i<5;i++){
        if(!(collected&(1<<i)))continue;
        countCars++;
        const cx=x-.581*countCars;
        locomotive(r,m,"Freight"+i,cx,.721,run);
    }
    const slide=ramp(.0,.932,ride);
    const on=s.offer.green;
    for(let i=0;i<2;i++)weighScale(r,t,dt,s,i,slide);
    const reset=s.age-s.bump;
    const post=trs(-1.913*slide,0,.441+slide*.94,0,.786,0,reset<.35&&!book.calm?.254*sin(39*reset):0);
    r.prop("Semaphore",post);
    lampRail(r,product(post,trs(0,.467,0)),on);
    s.signal=projectM(post,0,.467,0);
    if(s.running){
        if(!s.call&&passed>2.635){s.call=true;playCue("horn",.652)}
        if(passed>=(book.calm?1.96:5.34)){
            s.running=false;s.arrived=true;
            playCue("clipper",1.119);scatter(slot.x,slot.y,true);touchUp();
        }
    }
}
function quotePad(s,v){
    const name=v?"杏子":"面团",k=s.quote[v];
    return '<div class="price-pad">'+roundButton("minus"+v,"minus",name+"减半枚","penny")+
      keyButton("price"+v,'<span>'+name+'<b>'+k/2+' 枚</b></span>',v?"fruit":"dough","price-display")+
      roundButton("plus"+v,"plus",name+"加半枚","penny")+'</div>';
}
function railHtml(s){
    const f=s.offer;
    const head=hudTitle("阁楼火车",meter(fair()[0]+" · "+count(book.expeditions.tickets||0)+" / 5","star"),"side-title");
    if(s.arrived)return head+promptTray("一袋四份面团，六颗杏。"+f.total+" 枚能收齐，烤成点心也收不到更多。",
        keyButton("proof","翻开车票","book","small")+action("leave","回小镇","wind","gold"));
    if(s.running)return head+promptTray("收好"+fair()[0]+"的车票，听，火车开啦！");
    return head+
      [0,1].map(i=>'<div class="fixed-point balance-tag" id="scale'+i+'">'+entryLamp(i,s)+'</div>').join("")+
      '<div class="task-fade"></div><section class="rail-panel">'+
      '<div class="price-line"><b>'+icon("coin")+'收购 '+f.total+' / '+f.maximum+'</b><span>4 份面团 ＋ 6 颗杏</span></div>'+
      '<div class="dual-prices">'+quotePad(s,0)+quotePad(s,1)+'</div>'+
      '<div class="judge">'+railHint(s)+'</div>'+
      '<div class="rail-trip">'+keyButton("ask","怎么玩","note","small")+action("depart","拉信号发车","go",f.green?"gold":"")+'</div></section>';
}
function toRailScroll(s,proof){
    setStage("ticket",{proof,origin:"rail"});
}
routes.rail={
    enter(s){
        const q=book.expeditions.quote||[0,0];
        Object.assign(s,{quote:q.slice(),offer:railOffer(book.day,...q),flash:-10,bump:-10,which:-1,
            swing:[{angle:0,rate:0},{angle:0,rate:0}],priceHits:[],beams:[],running:false,arrived:false});
        cue("bunting","hearth",.319);
    },
    frame:railFrame,html:railHtml,
    hud(s){
        if(s.arrived||s.running)return;
        for(let i=0;i<2;i++){
            const p=s.beams[i];
            const mid=view.left+(view.w-view.left-view.right)*(view.columns?.247:.5);
            if(view.low){
                p.x=mid+(i?1:-1)*min(77,(mid-view.left)*.5);
                p.y=view.top+72;
                positionTag("scale"+i,p,true);
                continue;
            }
            if(view.compact){
                p.x=view.left+view.space*.5;
                p.y=view.top+95+i*26;
                positionTag("scale"+i,p,true);
                continue;
            }
            if(view.columns){
                const gap=min(71,(mid-view.left)*.5);
                p.x=mid+(i?gap:-gap);
                p.y=view.top+88;
            }else{
                p.x=i?clamp(p.x,mid+70,view.w-view.right-64):clamp(p.x,view.left+64,mid-70);
            }
            positionTag("scale"+i,p,true,true);
        }
    },
    down(p){
        const s=stage;
        if(s.running||s.arrived)return;
        const i=p.button.startsWith("price")?Number(p.button.slice(5)):p.button?-1:hitProjected(s.priceHits,p,51);
        if(i!==-1){p.kind=i;p.price=s.quote[i]}
    },
    move(p){
        if(p.kind===undefined||p.travel<8)return;
        p.handled=true;
        changeQuote(stage,p.kind,clamp(p.price+round((p.oy-p.y)/27),0,6));
    },
    up(p){
        if(p.button||p.travel>17||p.handled||stage.arrived||stage.running)return;
        if(distancePx(stage.signal,p)<32){departure(stage);return}
        if(p.kind!==undefined)changeQuote(stage,p.kind,p.price<6?p.price+1:0);
    },
    action(id){
        const s=stage;
        if(id==="leave"){stageExit();return}
        if(id==="ask"){toRailScroll(s,false);return}
        if(id==="proof"){toRailScroll(s,true);return}
        if(id==="depart"){departure(s);return}
        if(/^(price|minus|plus)[01]$/.test(id)){
            const k=Number(id.slice(-1)),v=s.quote[k];
            changeQuote(s,k,id.startsWith("minus")?v-1:id.startsWith("price")&&v===6?0:v+1);
        }
    }
};
function proofCard(day,a,b){
    const f=residual(day,a,b);
    return '<div class="formula"><h3>'+fair(day)[0]+' · 一车原料 '+f.base+' 枚</h3>'+
       '<p>面团 '+f.p+' 枚一份，杏子 '+f.q+' 枚一颗。把做成的点心拆回原料，都不会卖得更少。</p>'+
       '<b>杏派　'+pricing(0,day)+' ≤ '+f.p+' ＋ 2 × '+f.q+'<br>甜卷　'+pricing(1,day)+' ≤ '+f.p+' ＋ '+f.q+'</b>'+
       '<p>两边分别乘上派和卷的数量，再相加。就算所有原料都卖掉，也就 4 × '+f.p+' ＋ 6 × '+f.q+' ＝ '+f.base+' 枚。这叫对偶给出的上界。</p>'+
       '<p>一盘 '+a+' 派 '+b+' 卷，能收 '+f.sold+' 枚。差的 '+(f.base-f.sold)+' 枚中，剩在盒里的原料值 '+f.waste+' 枚，做成点心比原料少卖了 '+f.lost+' 枚。</p>'+
       '<p>换一盘试试。'+best(day).plans.map(v=>v[0]+" 派 "+v[1]+" 卷").join("、")+'，正好能收满。原料的上界和烤盘的收入对上了。</p></div>';
}
routes.ticket={
    still:true,frame(){},hud:layPage,
    html(s){
        const [a,b]=split();
        const proofs=s.proof?proofCard(book.day,a,b):
            '<div class="journal-letter"><h2>站长须知</h2><p>左边是点心，右边是做一只点心的原料。站长只收原料，不买点心。</p></div>'+
            '<p class="note-p">每份面团、每颗杏都能按半枚调价。点加减号，或按住秤下的价牌上下拖。</p>'+
            '<p class="note-p">杏派用一份面团、两颗杏，甜卷只用一份面团和一颗杏。两架秤都要让外婆觉得卖原料划得来。</p>'+
            '<p class="note-p">整车是四份面团和六颗杏。车站不能超支，刚好就可以拉信号发车。车票按当天行情盖章。</p>';
        return pageShell(s.proof?"一张车票":"阁楼火车",meter(fair()[0],"star"),
            proofs+leafToggle("leave",s.proof?"收好车票":"让我试试",true),"","writing");
    },
    action(id){if(id==="leave")setStage("rail")}
};
