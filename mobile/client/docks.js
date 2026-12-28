// Cargo papers are tied to the bottle just sealed. Reruns and changes
// made to the supplier's quotation never reach the bakery till.
function tapLedger(name,selected,value,subtitle,art="note"){
    return keyButton(name,'<span><b>'+value+'</b><small>'+subtitle+'</small></span>',art,"soda-entry"+(selected?" flagged":""));
}
function recipeText(q){
    return q.map((v,j)=>v?volumeTag(v)+" 升"+atlas.syrup.drinks[j]:"").filter(Boolean).join("、")||"暂时不调";
}
function sodaSummary(s){
    const {card,q,proof,ship}=s;
    const total=priceOf(ship,q);
    const loss=sodaLoss(card,proof,q);
    const exact=!loss.total;
    const name="第 "+(ship+1)+" 船 · "+cruises[ship];
    const x=book.expeditions;
    const earnings=s.practice?"这次是试调，首单已经入账。":
        "一成归面包房。这次到账 "+s.earn+" 枚，余 "+pennyTag(receipts(x.cellar)%1000)+" 枚计入下船。";
    const close=ship===6?"回到镇上":"下一艘船";
    const sold=s.mode==="note";
    const next=(sold&&!s.practice?linkRow("onward",close,ship===6?"卖完七船了，到阿穗那里随时能试调。":cruises[ship+1],"boat"):
        linkRow("mixback",s.practice?"再调一次":"回汽水车",s.closed?"找回第七船的配方":"保留眼前的铜环位置","fruit"));
    const head='<div class="journal-letter"><h2>'+name+'</h2><p>'+recipeText(q)+'。共 '+billTag(total)+' 枚。</p>'+
        (sold?'<p>'+earnings+'</p>':'<p>每升按铜牌的价格收钱。大小铜环可以上下拖，按加减微调 0.1 升。泉水免费，柠檬汁和花蜜要省着用。</p>')+'</div>';
    const why=exact?"原料够用，收入也碰到了上限。":"还差 "+pennyTag(loss.total)+" 枚。其中，用不完的原料值 "+pennyTag(loss.idle)+" 枚。";
    let body=head+next+
        '<div class="formula"><h3>阿穗的铅笔账</h3><b>'+why+'</b>';
    const prices=proof.prices;
    body+='<p>柠檬每勺算 '+billTag(prices[0])+' 枚，蜜每勺 '+billTag(prices[1])+' 枚。每种汽水都没有比它用到的原料更贵。</p>'+
        '<b>'+volumeTag(card.qty[0])+' × '+billTag(prices[0])+' ＋ '+volumeTag(card.qty[1])+' × '+billTag(prices[1])+' ＝ '+pennyTag(proof.z)+' 枚</b>'+
        '<p>就算把原料一滴不剩地卖掉，也只值这么多。用这个上界减掉实际收入，就能追查差额。</p>';
    if(s.inspect){
        body+='<table class="prices"><thead><tr><th>每升</th><th>售价</th><th>原料值</th><th>检验数</th></tr></thead><tbody>';
        for(let j=0;j<card.limit;j++){
            body+='<tr><td>'+atlas.syrup.drinks[j]+'</td><td>'+billTag(card.rates[j])+'</td><td>'+billTag(pairDot(prices,measures[j]))+'</td><td>'+billTag(proof.reduced[j])+'</td></tr>';
        }
        body+='</tbody></table><p>检验数是售价减去按上面这对价格折算的原料值。每一项亏掉的差额乘上升数，加上剩余原料价值，就是少卖的总数。</p>';
        for(let j=0;j<card.limit;j++)if(loss.mix[j]>0)
            body+='<p>'+atlas.syrup.drinks[j]+'　'+volumeTag(q[j])+' 升 × '+billTag(-proof.reduced[j])+' 枚，少卖 '+pennyTag(loss.mix[j])+' 枚。</p>';
    }
    body+=leafToggle("inspect",s.inspect?"收起明细":"对一对每种口味",s.inspect)+"　"+
          leafToggle("answer",s.answer?"盖上参考配方":"看一种满额配方",s.answer)+
          (s.answer?'<p>'+recipeText(proof.choice)+'。营业额 '+pennyTag(proof.z)+' 枚。</p>':"")+'</div>';
    body+=linkRow("supplier","改一张报价单","单独改变一种售价或库存，看看原来的估价还准不准。","note");
    if(ship>=2||x.cellar&&x.cellar.length>=3)body+=linkRow("honeyboat","小蜜号靠岸","每罐蜜两枚，应该再添几罐？","seed");
    if(s.practice||sold)body+=linkRow("tryagain","试调这一船","保留上次的订单，不会重复收钱。","again");
    if(x.cellar&&x.cellar.length){
        const count=x.cellar.length;
        body+='<h3>封好的 '+count+' 份订单</h3><p class="note-p">共 '+billTag(receipts(x.cellar))+' 枚，一成佣金累计到账 '+floor(receipts(x.cellar)/1000)+' 枚。</p>';
        if(count<7&&s.practice)body+=linkRow("openCargo","正在等的船",cruises[count],"boat");
        body+=x.cellar.map((order,i)=>linkRow("archive"+i,(i+1)+" · "+cruises[i],
             billTag(priceOf(i,order))+" 枚 · "+recipeText(order),x.perfect&(1<<i)?"star":"boat")).join("");
    }
    return pageShell(sold?"出港小票":"航海账单",meter(floor((x.cellar||[]).length)+" / 7","boat"),body,"","writing");
}
function optionsOf(s){
    const n=s.q,left=s.card.qty[1]-costOf(n)[1];
    const gain=s.card.rates[3]-s.card.rates[0]-s.card.rates[1];
    const gainLabel=x=>!x?"一样多":(x<0?"少收 ":"多收 ")+billTag(abs(x))+" 枚";
    let mounts='<div class="journal-letter"><h2>'+cruises[s.ship]+'</h2><p>'+recipeText(n)+'，共 '+billTag(priceOf(s.ship,n))+' 枚。</p></div>'+
        '<p class="note-p">双柠蜜一升要两勺柠檬、一勺蜜。拿一升柠檬蜜和一升清柠换它，原料完全一样，两边能卖多少钱呢？</p>'+
        tapLedger("twist",n[0]>=10&&n[1]>=10,"合成一升双柠蜜",gainLabel(gain)+" · 取出柠檬蜜和清柠各一升。","fruit")+
        tapLedger("untwist",n[3]>=10,"拆回两升汽水",gainLabel(-gain)+" · 拆出柠檬蜜和清柠各一升。","again");
    if(s.ship>=3)mounts+=tapLedger("nectar",n[3]>=10&&left>=10,"添蜜换两升柠檬蜜",
        gainLabel(s.card.rates[0]*2-s.card.rates[3])+" · 用一升双柠蜜，添一勺蜜。","seed");
    return pageShell("换一壶",meter("余蜜 "+volumeTag(left)+" 勺","seed"),mounts+
        '<p class="note-p">深色的是眼下能换的。换完回到汽水车，瓶盖压好以前都能撤销。</p>'+leafToggle("leave","回汽水车"),"","writing");
}
function sodaJournal(s){return s.mode==="trade"?optionsOf(s):sodaSummary(s)}
function sodaNoteAction(s,id){
    const archive=book.expeditions.cellar||[];
    if(id==="onward"||id==="openCargo"){
        if(archive.length>=7){stageExit();return}
        setStage("soda");return;
    }
    if(id==="mixback"||id==="tryagain"){
        if(id==="tryagain"||s.closed||s.mode==="note"){setStage("soda",{ship:s.ship,saved:s.q,replay:true});return}
        returnRack(s);return;
    }
    if(id==="inspect"||id==="answer"){s[id]=!s[id];playCue("notepaper",.718);redrawPage(s);return}
    if(id==="supplier"){setStage("tariff",{source:s,pick:0,adjust:0});return}
    if(id==="honeyboat"){setStage("honey",{source:s});return}
    if(id==="twist"||id==="untwist"||id==="nectar"){
        returnRack(s);tradeSoda(s,id==="twist"?1:id==="untwist"?-1:2);return;
    }
    if(/^archive[0-6]$/.test(id)){
        const i=Number(id.slice(7));
        if(archive[i])setStage("soda",{ship:i,replay:true});
    }
}
function supplierTrial(card,k,ticks){
    const old=sodaProof(card),trial=ordersFor(card.ship);
    const range=sodaRange(card,old,k);
    const item=k<4?trial.rates:trial.qty;
    const i=k<4?k:k-4;
    const base=item[i];
    item[i]=clamp(base+ticks*10,0,k<4?1000:160);
    const target=item[i];
    const forecast=old.z+(target-base)*(k<4?old.choice[k]:old.prices[i]);
    const exact=sodaProof(trial);
    const inside=range.lo<=target&&target<=range.hi;
    let mix=exact.choice;
    if(inside){
        mix=[0,0,0,0];
        old.base.forEach((v,j)=>{if(v<4)mix[v]=pairDot(old.inv[j],trial.qty)});
    }
    return {base,target,range,forecast,correct:exact.z,inside,mix};
}
function editRates(s){
    const k=s.pick;
    const card=s.source.card,p=k<4,tag=p?billTag:volumeTag;
    const v=supplierTrial(card,k,s.adjust);
    const left=['柠檬库存','花蜜库存'];
    const label=i=>i<4?atlas.syrup.drinks[i]:left[i-4];
    const options='<div class="ledger-toggles">'+s.source.proof.columns.map(i=>leafToggle("cost"+i,label(i),i===s.pick)).join("")+'</div>';
    const minText=Number.isFinite(v.range.lo)?tag(v.range.lo):"−∞";
    const maxText=Number.isFinite(v.range.hi)?tag(v.range.hi):"＋∞";
    const unit=p?" 枚 / 升":" 勺";
    const body=options+'<div class="adjust-ledger">'+roundButton("less","minus","降低","penny")+
        '<b>'+label(k)+'　'+tag(v.target)+unit+'</b>'+roundButton("more","plus","提高","penny")+'</div>'+
        '<div class="formula"><h3>只改这一项</h3><p>原来 '+tag(v.base)+unit+'。旧的最优组合能用的范围是 '+minText+' 到 '+maxText+unit+'。区间端点可能有并列方案。</p>'+
        '<b>按旧账推算 '+pennyTag(v.forecast)+' 枚<br>重新核算最多 '+pennyTag(v.correct)+' 枚</b>'+
        '<p>'+recipeText(v.mix)+'。</p><p>'+(v.inside?(p?"还在范围内，可以继续用原配方。售价变了，原料估价可能跟着变。":"还在范围内，每勺的影子价格仍然管用。配方的升数要按新库存重算。"):
        "已经过了边界，原来那对口味或原料估价不能直接套用了。")+'</p>'+
        '<p>第七船把清柠和蜜露的价格一起改了。单项允许范围只管其他条件不动的时候，两项一起变要重新算。</p></div>'+
        leafToggle("restore","还原这一项")+" "+leafToggle("leave","回到账单",true);
    return pageShell("试算报价",meter("第 "+(card.ship+1)+" 船","boat"),body,"","writing");
}
function backToBill(s){setStage("soda",{returnTo:s.source})}
routes.tariff={
    html:editRates,hud:layPage,still:true,frame(){},
    action(id){
        const s=stage;
        if(id==="leave"){backToBill(s);return}
        if(/^cost[0-5]$/.test(id)){s.pick=Number(id.slice(-1));s.adjust=0}
        else if(id==="restore")s.adjust=0;
        else if(id==="less"||id==="more"){
            const k=s.pick;
            const v=supplierTrial(s.source.card,k,s.adjust+(id==="less"?-1:1));
            s.adjust=(v.target-v.base)/10;
        }else return;
        playCue("pencil",.799);redrawPage(s);
    }
};


function honeyMargin(mask){
    const a=count(mask&3),b=count(mask>>2),cost=200*(a+b);
    const mix=[40+20*a,0,10*b,20-10*a];
    const bill=priceOf(2,mix);
    const extra=bill-cost-3500;
    return {cost,mix,bill,extra,n:a+b,lamps:clamp(extra/50,0,2)};
}
function addNectar(s,j){
    const next=s.mask^(1<<j),result=honeyMargin(next);
    if(result.n>4){toast("最多买四罐。点已选的位置，可以退一罐。","seed");return}
    const gained=s.result.extra<result.extra;
    s.since=s.age;s.j=j;s.mask=next;s.result=result;
    playCue(gained?"tinkle":"drop",.962);haptic();
    if(s.result.lamps===2){
        scatterAt(s.spots[j],true);
        if(note("honeyboat"))checkpoint();
    }
    touchUp();
}
function honeyFrame(r,t,dt,s){
    const slot=centreScreen(124,view.land?92:202,.5,.517);
    if(view.land){slot.x=view.left+slot.width*.266;slot.width*=.508}
    const px=min(slot.width/2.84,slot.height/1.577);
    frameAt(0,-.247,.016,-.112,.579,6.67,px,slot);
    r.start(t,.944,.546);r.backdrop();vista(r,t);
    const hull=trs(0,-.433+.02*sin(t*2.057),0,0,1,.006*sin(t*1.616),.015*cos(t*1.936));
    r.prop("HoneyPunt",hull);
    r.prop("FlowerStand",hull);
    ink(r,"honeyBoat",product(hull,trs(0,.132,.639,0,.331,0,0,.071)),512,128,(c,w,h)=>{
        c.fillStyle="#ffeecd";c.textAlign="center";c.textBaseline="middle";c.font="bold 94px serif";
        c.fillText("小 蜜 号",w*.5,h*.504);
    });
    for(let i=0;i<4;i++)r.prop("OneLemon",product(hull,trs(1.01+i%2*.178,.243,(floor(i/2)-.5)*.185,.174)));
    for(let j=0;j<6;j++){
        const x=[-.667,-.249,.083,.304,.525,.746][j];
        const bought=s.mask&(1<<j);
        const lift=s.j===j?.196*sin(Math.PI*clamp((s.age-s.since)/.371)):0;
        const m=product(hull,trs(x,.29327+lift,-.2));
        s.spots[j]=projectM(m,0,.138,0);
        if(j<2){
            if(!bought)r.prop("TwoLemons",m);
            else for(const sign of [-1,1])r.prop("OneLemon",product(m,trs(.081*sign,0,0,.123*sign)));
        }else{
            r.prop("Tumbler",product(m,trs(0,0,0,0,1.177)),bought?[1.73,.68,.16,0]:[.747,1,1,0]);
            if(bought)r.prop("TonicFill",product(m,trs(0,.048,0,0,1.186)),[1.71,.693,.26,0]);
        }
        if(bought)r.prop("Honeyjar",product(hull,trs(x,.306,.204,.178,.837)));
    }
    for(let j=0;j<10;j++){
        const angle=TAU*j/10+.054*t;
        const float=trs(1.617*sin(angle),-.412+.013*sin(t*3+j),1.11*cos(angle),angle,1,.089*sin(t*1.4+j));
        r.prop("FlowerBoat"+j%3,float);
        if(j<s.result.lamps*5){
            r.prop("Candle",product(float,trs(0,.041,0)));
            r.prop("PinSpark",product(float,trs(0,.094,.004,0,.143)));
        }
    }
}
routes.honey={
    enter(s){s.result=honeyMargin(0);s.mask=0;s.spots=[];cue("nocturne","harbor",.381)},
    frame:honeyFrame,
    html(s){
        const a=s.result,jars=[0,1,2,3,4,5].map(i=>keyButton("jar"+i,i<2?"壶"+(i+1):"杯"+(i-1),"",
            "jar"+((s.mask&(1<<i))?" poured":""))).join("");
        const story=a.n===0?"一罐蜜两枚。倒进大壶能拆出两升柠檬蜜，直接倒进杯里只能调一升蜜露。":
            a.lamps===2?"两道花灯都亮了。再添第三罐，还能拆大壶吗？":
            a.n>2?"只有两只大壶。点亮过的杯子，把多买的蜜退回去。":"先挑一只大壶试一试。";
        return hudTitle("小蜜号",meter("花灯 "+a.lamps+"/2","star"))+
            '<div class="soda-story">'+story+'</div>'+
            '<div class="task-fade"></div><section class="nectar-panel"><div class="nectar-row">'+jars+'</div>'+
            '<p>卖 '+billTag(a.bill)+' − 买蜜 '+billTag(a.cost)+' − 原来的 35 ＝ '+(a.extra>0?"+":"")+billTag(a.extra)+' 枚</p>'+
            '<div class="nectar-row">'+keyButton("reset","退回花蜜","again","small")+action("leave","回账单","book","gold")+'</div></section>';
    },
    up(p){
        if(!p.button&&p.travel<19){
            const j=hitProjected(stage.spots,p,41);
            if(j>=0)addNectar(stage,j);
        }
    },
    action(id){
        const s=stage;
        if(id==="leave")backToBill(s);
        if(id==="reset"){s.mask=0;s.result=honeyMargin(0);playCue("drop",.848);touchUp()}
        if(/^jar[0-5]$/.test(id))addNectar(s,Number(id.slice(-1)));
    }
};
