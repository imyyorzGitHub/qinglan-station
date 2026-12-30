// The open recipe book always works on a *sample*. Trying another row of
// the ledger can't alter yesterday's sales, today's tray or the ship's order.
const firstTerms=[[1,1],[3,2],[2,1]];
const firstStock=[4,6];
const dotSigns=["?","＝","≤"];
const labelsOnPaper=["收到的贝币","用掉的面团","用掉的杏子"];
const methodPages=["pieces","model","cases","scales","stamp"];
function terms(k){
    return firstTerms[k].map((v,i)=>(v>1?v:"")+(i?"y":"x")).join(" + ");
}
function rollLimit(x){return min(4-x,6-2*x)}
function planned(p){return p.vars===3&&p.aim===1}
function resultOf(p,i,x,y){
    const row=firstTerms[p.maps[i]];
    return row?x*row[0]+y*row[1]:0;
}
function modelFault(p){
    if(!planned(p))return "先想想，哪两样能自己定？又要比什么？";
    if(p.maps.indexOf(-1)!==-1)return "还有没写的行。把算式贴在对应的账目旁。";
    if(p.ops.indexOf(0)!==-1)return "两种原料都用光才行吗？点问号选一个符号。";
    // A small counterexample explains the bug in the player's own rule.
    for(let i=0;i<3;i++)for(const [x,y] of [[1,0],[0,1]]){
        const n=resultOf(p,i,x,y);
        const correct=[3*x+2*y,x+y,2*x+y][i];
        if(n!==correct){
            const unit=["枚","份","颗"][i];
            return "只做 1 只"+goods[y]+"，"+labelsOnPaper[i]+"该是 "+correct+unit+"，你的式子算出 "+n+unit+"。";
        }
    }
    if(p.ops[0]===1)return "三只派只花 3 份面团，确实能烤。等号却要用完 4 份。";
    if(p.ops[1]===1)return "四只卷只花 4 颗杏，也能烤。等号却要用完 6 颗。";
    return "";
}
function validModel(p){return !modelFault(p)}
function caseFor(p,x,y){
    const a=resultOf(p,1,x,y),b=resultOf(p,2,x,y);
    return {pie:x,roll:y,dough:firstStock[0]-a,fruit:firstStock[1]-b,amount:resultOf(p,0,x,y)};
}
function coveredCases(p){return p.rows.every((v,i)=>v===rollLimit(i))}
function correctChoice(p){
    return coveredCases(p)&&p.chosen>=0&&p.rows.every((v,i)=>
        resultOf(p,0,i,v)<=resultOf(p,0,p.chosen,p.rows[p.chosen]));
}
function proofValue(p){
    const [a,b]=p.weights;
    return {pie:a+2*b,roll:a+b,bound:4*a+6*b,
        sale:p.chosen<0?0:resultOf(p,0,p.chosen,p.rows[p.chosen])};
}
function weighed(p){
    const v=proofValue(p);
    return v.pie>=3&&v.roll>=2&&v.bound===v.sale;
}
function unfinished(p){
    return p.seal?"stamp":!planned(p)?"pieces":!validModel(p)?"model":!correctChoice(p)?"cases":"scales";
}
function loafNav(id){
    if(id==="loaf-home"||id==="leave"){visitCover();return true}
    if(id==="loaf-save"){checkpoint();toast(storageHelp(),"book",3.5);return true}
    return false;
}
function loafBar(title,label,town=false){
    const retry=!loafSlot.practice&&(loafSlot.warning||loafSlot.error||port.error);
    const link=retry?loButton("loaf-save",loafSlot.warning?"重试保存":"临时游玩","note","lf-off"):
        town?loButton("lo-town","逛小镇","wind","lf-off"):"<span>"+label+"</span>";
    if(loafSlot.practice)title="重玩 · "+title;
    return '<div class="loaf-bar">'+roundButton("loaf-home","home","回到封面","lf-exit")+
        '<div><b>'+title+'</b>'+link+'</div>'+rotateButton()+'</div>';
}
function loafDay(){return "第 "+book.day+" 天 · "+fair()[0]}
function openLoaf(page){
    const p=book.plan;
    if(!p)return;
    if(book.phase===4&&p.settled===book.day){
        if(book.day===3&&page==="report"){readThreeDays();return}
        if(book.day!==3||!methodPages.includes(page)){resumeLoaf();return}
    }
    if(page==="sign"&&!canPack()||page==="bill"&&book.phase!==4||
       page==="plot"&&(book.day<2||!p.seal)||
       page==="twins"&&(book.day!==3||book.phase!==4)||
       page==="offer"&&(book.phase!==0||book.day!==2&&book.day!==3))page=book.phase?"bill":"tray";
    if(methodPages.includes(page)&&methodPages.indexOf(page)>methodPages.indexOf(unfinished(p)))page=unfinished(p);
    if(book.phase===4&&page==="tray")page="bill";
    if(p.seal&&methodPages.includes(page))page="stamp";
    p.page=page;
    hideToast();
    if(stage.key!=="ledger")setStage("ledger");
    const s=stage;
    Object.assign(s,{focus:-1,stamping:false,tip:"",bad:false,note:"",noteTime:-10,
        sheet:page,solo:-1,replica:null,
        trial:p.rows.indexOf(-1),target:p.maps.indexOf(-1)});
    if(s.trial===-1)s.trial=p.chosen===-1?0:p.chosen;
    if(s.target===-1)s.target=0;
    if(page==="stamp")showIngredients(s);
    if(page==="plot"){
        const [x,y]=split();
        Object.assign(s,{pie:x,roll:y,day:book.day,anchorX:x,anchorY:y});
    }
    refreshLoaf();
}
function refreshLoaf(){
    const s=stage,p=book.plan;
    if(s.key!=="ledger")return;
    s.sample=null;
    if(methodPages.includes(s.sheet)){
        let x=p.firstTray[0],y=p.firstTray[1];
        if(s.sheet==="model"||s.sheet==="pieces"){
            if(!x&&!y){x=1;y=1}
        }else if(s.sheet==="cases"){
            [x,y]=s.replica||[s.trial,max(0,p.rows[s.trial])];
        }else{x=p.chosen;y=p.rows[x]}
        s.sample={pie:x,roll:y,dough:4-x-y,fruit:6-2*x-y,amount:3*x+2*y};
    }else if(s.sheet==="plot"){
        const {d,f,value}=planValues(s);
        s.sample={pie:s.pie,roll:s.roll,dough:d,fruit:f,amount:value};
    }else if(s.sheet==="twins"&&s.solo!==-1){
        const x=s.solo,y=rollLimit(x);
        s.sample={pie:x,roll:y,dough:4-x-y,fruit:6-2*x-y,amount:incomeFor(3,x,y)};
    }
    if(!book.phase&&s.sheet==="tray")noteTray();
    checkpoint();touchUp();
}
function inkResponse(msg,bad=false){
    const s=stage;
    s.tip=msg;s.bad=bad;
    playCue(bad?"tap_shell":"pencil",.79);haptic();
    refreshLoaf();
}
function turnLedger(page){
    playCue("fold",.79);haptic();
    openLoaf(page);
}
function tableLeaves(){
    const p=book.plan;
    if(book.day===3&&p.settled===3)return "report";
    return book.phase===4?"bill":book.day===3&&!p.pledge?"offer":"tray";
}
function unbind(s){
    const page=s.sheet;
    if(page==="report"){supper();return}
    if(page==="bill"||page==="tray"||page==="offer"){visitCover();return}
    turnLedger(tableLeaves());
}
function loafFormat(s){
    const w=view.w-view.left-view.right,h=view.h-view.top-view.bottom;
    const side=w>=456&&(w>h*1.09||h<505)||w>=360&&h<316&&w>h*1.31;
    const compressed=w<352||h<(side?426:691);
    const slim=h<(side?311:556)||side&&w<535;
    const tray=s.sheet==="tray",proof=methodPages.includes(s.sheet)||s.sheet==="plot";
    const ideal=tray?(compressed?231:287):proof?(compressed?335:411):compressed?302:338;
    const margin=side&&h<355&&w>=450&&["pieces","model","cases","scales","stamp","plot"].includes(s.sheet);
    const pad=slim?5:compressed?8:13;
    const pw=side?min(max(floor(w*.55),clamp(w-195,242,286)),526):min(w-pad*2,513);
    // Reserve the physical tray above a scrollable leaf, including the last
    // two credit labels, on short portrait and half-screen windows.
    const ph=side?min(h-2*pad,proof?458:401):min(round(h*(tray?.506:.664)),ideal,max(156,h-164));
    const floorX=view.left+(side?w-pw-pad:(w-pw)*.5);
    const floorY=view.top+(side?(h-ph)*.5:h-ph-pad);
    const room=side?w-pw-2*pad:w;
    const top=slim?52:59;
    const bottom=side?h-(margin?67:8):h-ph-pad-5;
    const height=max(101,bottom-top);
    return {w,h,side,pw,ph,pad,floorX,floorY,compressed,slim,room,margin,
        slot:{width:room*.957,height:height*.927,x:view.left+room*.5+1,y:view.top+top+.514*height}};
}
function ledgerSlot(s){return loafFormat(s).slot}
function loafInk(title,body,foot){
    return {title,body,foot};
}
function loButton(id,text,art="",c="",attrs=""){
    return keyButton(id,text,art,"lf-key "+c,attrs);
}
function loGo(id,text,art="go"){return loButton(id,text,art,"lf-go")}
function loText(s,defaultText){
    const caption='<div class="lf-explain'+(s.tip?(s.bad?" lf-oops":" lf-good"):"")+'" role="status">'+
        (s.tip||defaultText)+'</div>';
    return leafCaption(s,caption);
}
function leafCaption(s,caption){
    if(!s.inMargin)return caption;
    s.caption=caption;
    return "";
}
function buttonsForLesson(s,go,words){
    return loButton("lo-fold","合上","book","lf-soft")+loGo(go,words);
}

// OPEN COUNTER · Every item can be lifted off the actual pan, dragged or
// ordered by its matching price card. Closing a leaf never copies a draft.
function loafLine(s){
    const b=balance(),p=book.plan;
    if(s.focus>=0){
        if(book.tray[s.focus]===0&&b.dough)return "多用一份面，能把派里的两颗杏分到两只卷里。";
        if(book.tray[s.focus]===1&&b.roll>1)return "把两只卷的杏子放进一只派，还能省出一团面。";
        return "选了第 "+(s.focus+1)+" 只。换个口味，或撤下它。";
    }
    if(s.note&&s.age-s.noteTime<4.177)return s.note;
    if(!book.tray.length){
        if(book.day===1)return "码头收满满一炉。每只派和卷都要用一团面。";
        if(book.day===2)return reserved()?"还了 "+reserved()+" 只卷。剩下的原料，怎样最赚钱？":"今天一只派涨到 5 枚。还照昨天的方子吗？";
        if(book.day===3)return p.pledge===1?"答应妈妈，挣钱最多的同时留一团面。":"答应阿浦，挣钱最多的同时分给四人。";
        return fair()[3];
    }
    if(!canPack())return "点食谱添一只，点盘里的换口味。点火前都能改。";
    if(book.day===1){
        if(b.pie===3)return "卖最贵的还差一枚……点一只派，能用上剩的面吗？";
        if(b.amount===10)return p.seal?"这盘正好碰到上限。修铃的钱有了，红绸明天再挣。":"够修铃了。还能多挣一枚，买条红绸吗？";
        return "还差 "+(10-b.amount)+" 枚。点点盘里的卷，有别的做法吗？";
    }
    if(book.day===2)return b.dough?"剩面团未必吃亏。跟昨天的摆法比呢？":"今天杏派贵了。还有另一种排法吗？";
    if(book.day===3)return p.pledge===1?"妈妈的小海鸥要一份面团，够留下吗？":"四个学徒还在等。能让每个人都分到一份吗？";
    return "点盘里换口味。没点火就还能改。";
}
function dayTarget(){
    if(book.day===1)return "修铃 10 枚 · 红绸另加 1 枚";
    if(book.day===2)return book.plan.guess?"早船 · 我猜最多 "+book.plan.guess+" 枚":"早船收货 · 杏派涨价了";
    if(book.day===3)return book.plan.pledge===1?"杏花会 · 给妈妈留团面":"杏花会 · 四个小水手";
    return fair()[0]+" · 今天的订单";
}
function pastryCards(s){
    const b=balance();
    const card=(k,i)=>{
        const clear=s.focus===-1;
        const label=i?"roll":"pie",n=i?b.roll:b.pie;
        const okay=clear?b.dough&&b.fruit>=2-i:book.tray[s.focus]!==i&&b.fruit+i>=book.tray[s.focus];
        const unit='<span>'+icon(label)+'<b>'+k+'</b><em>'+pricing(i)+' 枚</em></span>';
        const offer='<small>面团 1 · 杏 '+(2-i)+'</small>';
        return keyButton(label, '<div>'+unit+offer+'</div><i>'+icon(clear?"plus":"again")+'</i>',"",
            "lf-card"+(okay?"":" lf-dim"),'aria-label="'+(clear?"加一只":"换成")+k+'，已有 '+n+' 只"');
    };
    return '<div class="lf-pair">'+goods.map(card).join("")+'</div>';
}
function trayLeaf(s){
    const b=balance(),p=book.plan;
    const editing=s.focus!==-1;
    const canSplit=editing&&book.tray[s.focus]===0&&b.dough>0;
    const canMerge=editing&&book.tray[s.focus]===1&&b.roll>=2;
    const swap=canSplit?loButton("split","拆成两卷","","lf-light"):canMerge?loButton("merge","合成一派","","lf-light"):"";
    const label=p.seal?(book.day===1?"看证明":"试价图"):book.day>1?"补写手账":!canPack()?"纸上开店":b.amount<10?"另想办法":"第 11 枚？";
    const prep=editing?loButton("remove","撤下",swap?"":"minus")+swap:loButton("lo-book",label,"book","lf-light");
    const main=editing?loGo("cancel-edit",swap?"取消":"改好了",swap?"":"yes"):
        loButton("lo-fire","开炉","flame",canPack()?"lf-go":"lf-lock");
    const tools=(editing?"":loButton("undo","","again","lf-icon",'aria-label="撤回上次操作"'))+prep+main;
    return loafInk(dayTarget(),
        '<div class="lf-sum">'+icon("coin")+'预计 <strong>'+b.amount+'</strong> 枚 <i></i>'+
            '<span>'+b.pie+' 派　'+b.roll+' 卷</span></div>'+
        loText(s,loafLine(s))+pastryCards(s),tools);
}
function signLeaf(s){
    const b=balance(),p=book.plan,day=book.day,due=10-b.amount;
    const cost=day===1?(due?"还差 "+due+" 枚。陶叔可以先补铜料，明早要免费给他 "+due+" 只卷。":"刚好修铃，红绸还差一枚。明早不用还卷。"):
        day===2?reserved()?"给船厂的 "+reserved()+" 只甜卷已另包好，不收钱。":"杏派的价签换了，今天不用给船厂留餐。":
        day===3?(p.pledge===1?(b.dough?"还剩面团，能给妈妈留。":"这炉用光面团，妈妈就做不成小海鸥了。"):
        (b.pie+b.roll===4?"每人都能分到一份。":"这样少一份，得有一个人空手回去。")):"客人都在窗外等着。";
    const canDelegate=p.seal&&day>1;
    return loafInk("开炉前",
        orderLine(b)+loText(s,cost)+'<p class="lf-note">点火就定单。'+
        (canDelegate?"外婆能按单代烤和收店。自己看火，金黄出炉得绣花。":p.seal?"金黄出炉得绣花。明天起，外婆能照着手账替你烤。":"外婆说：「能把第一炉最多卖多少讲明白，以后我就照你的单子烤。」")+'</p>',
        loButton("lo-fold","改一改","","lf-soft")+(canDelegate?loButton("lo-auto","交给外婆","heart","lf-light"):"")+
        loGo("lo-sign",canDelegate?"自己烤":"点火","flame"));
}
function orderLine(b){
    return '<div class="lf-order"><span>'+icon("pie")+b.pie+' × '+pricing(0)+'</span><span>＋</span><span>'+
      icon("roll")+b.roll+' × '+pricing(1)+'</span><strong>＝ '+b.amount+' 枚</strong></div>';
}
function variablesLeaf(s){
    const p=book.plan;
    const tags=["杏派只数","面团库存","杏子库存","甜卷只数"];
    const ink=tags.map((text,i)=>{
        const bit=[1,0,0,2][i],on=p.vars&bit;
        return loButton("var-"+i,text+(on?'<em>'+(bit===1?"x":"y")+'</em>':""),
            ["pie","dough","fruit","roll"][i],"lf-pick"+(on?" on":""),'aria-pressed="'+!!on+'"');
    });
    const target=["卖的钱最多","做的件数最多"].map((t,i)=>loButton("aim-"+i,t,i?"bag":"coin","lf-pick"+(p.aim===i+1?" on":""),'aria-pressed="'+(p.aim===i+1)+'"'));
    return loafInk("我能决定什么",
        '<div class="lf-grid">'+ink.join("")+'</div><h4>怎样才算生意好？</h4><div class="lf-pair">'+target.join("")+'</div>'+
        loText(s,planned(p)?"这两个数叫决策变量。x 是派，y 是卷，只能填 0 或正整数。":"外婆把笔递过来。「给能由你决定的两样东西，各留一个空格。」"),
        buttonsForLesson(s,"write-rule","写下计划"));
}
function modelLeaf(s){
    const p=book.plan;
    const specs=["贝币","面团","杏子"];
    const rows=p.maps.map((k,i)=>{
        const tag=k===-1?"贴算式":terms(k);
        return '<div class="lf-rule '+(i===s.target?"here":"")+'"><b>'+specs[i]+'</b>'+
            loButton("line-"+i,tag,"","lf-hole"+(k===-1?" blank":""),'aria-label="'+specs[i]+" "+tag+'"')+
            (i===0?'<span>尽量多</span>':loButton("op-"+i,dotSigns[p.ops[i-1]],"","lf-op",'aria-label="'+specs[i]+'限制，点按切换等于和不超过"')+
            '<strong>'+firstStock[i-1]+'</strong>')+'</div>';
    });
    const slips=firstTerms.map((_,k)=>loButton("tag-"+k,terms(k),"","lf-slip"+(p.maps.indexOf(k)>=0?" taken":""),'data-plot="true"'));
    return loafInk("把食谱写成算式",
        '<div class="lf-unit"><b>x 派</b> 1 团 2 杏，卖 3　<b>y 卷</b> 1 团 1 杏，卖 2</div>'+
        '<div class="lf-rules">'+rows.join("")+'</div><div class="lf-pair">'+slips.join("")+'</div>'+
        loText(s,validModel(p)?"目标函数记收入，约束记库存。现在拿这张单子试算吧。":
          "选一行再点算式，也能拖进去。点问号选「＝ 要用完」或「≤ 不超出」。"),
        buttonsForLesson(s,"test-rule","试算几炉"));
}
function stickLine(i,k){
    const s=stage,p=book.plan;
    const prev=p.maps.indexOf(k);
    if(prev!==-1)p.maps[prev]=p.maps[i];
    p.maps[i]=k;
    s.target=p.maps.indexOf(-1);
    if(s.target===-1)s.target=(i+1)%3;
    p.chosen=-1;
    inkResponse("");
}
function testRule(){
    const p=book.plan,problem=modelFault(p);
    if(problem){inkResponse(problem,true);return}
    turnLedger("cases");
}

function casesLeaf(s){
    const p=book.plan,all=coveredCases(p);
    const cases=p.rows.map((y,x)=>{
        const done=y>=0;
        const anchor=icon("pie")+'<b>'+x+' 派</b>';
        const display=done?'<span>'+y+' 卷</span><strong>'+caseFor(p,x,y).amount+' 枚</strong>':'<span>几只卷？</span>';
        return loButton("case-"+x,anchor+display,"","lf-case"+(s.trial===x?" active":"")+(done?" done":""),
            'aria-label="'+x+' 只派，'+(done?y+" 只卷":"未排")+'"');
    });
    const dots=[0,1,2,3,4].map(v=>loButton("try-"+v,''+v,"","lf-digit",'aria-label="'+v+' 只甜卷"')).join("");
    const question=all?"只要还能加一只卷，收入就还能多 2 枚。四行都排满，哪行能收最多？":
        "六颗杏最多做三只派。固定派的只数，能多卖一只卷就多收 2 枚。";
    return loafInk(all?"四种摆法，选哪盘":"一盘也不漏",
        '<div class="lf-grid">'+cases.join("")+'</div>'+
        (all?"":'<div class="lf-ask">'+s.trial+' 只派，最多再做几只卷？</div><div class="lf-pair lf-digits">'+dots+'</div>')+
        loText(s,question),
        loButton("back-model","改算式","","lf-soft")+(all?loGo("pick-case","就选这盘","yes"):loButton("lo-fold","先合上","book","lf-light")));
}
function testCase(x,y){
    const p=book.plan,s=stage;
    if(!validModel(p)||coveredCases(p))return;
    const q=caseFor(p,x,y);
    s.replica=null;
    if(q.dough<0||q.fruit<0){
        const line=q.dough<0?"面团差 "+(-q.dough)+" 份":"杏子差 "+(-q.fruit)+" 颗";
        inkResponse(x+" 派 "+y+" 卷，"+line+"。这张单子烤不出来。",true);
        return;
    }
    s.replica=[x,y];
    if(q.dough&&q.fruit){
        inkResponse("余 "+q.dough+" 份面和 "+q.fruit+" 颗杏。还能再卖一只吗？",true);return;
    }
    p.rows[x]=y;s.trial=x;
    s.bounce=s.age;s.slot=x+y-1;
    playCue("stamp",.84);
    const next=p.rows.indexOf(-1);
    if(next!==-1)s.trial=next;
    inkResponse(next===-1?"这就是枚举。零到三只派全比过了。选你最想卖的一盘。":
        "记下了 "+x+" 派 "+y+" 卷，共 "+q.amount+" 枚。现在看看 "+next+" 只派。");
}
function chooseCase(){
    const s=stage,p=book.plan;
    if(!validModel(p)||!coveredCases(p))return;
    p.chosen=s.trial;
    if(!correctChoice(p)){
        const n=caseFor(p,p.chosen,p.rows[p.chosen]).amount;
        p.chosen=-1;
        inkResponse("这盘值 "+n+" 枚，账上还有更高的一行。",true);return;
    }
    turnLedger("scales");
}
// A certificate can also be read with no algebra. Each item departs from
// one of the two stock boards exactly once. No coin ever goes into the till.
function showIngredients(s){
    const model=book.plan;
    const baked=trayFor(model.chosen,model.rows[model.chosen]);
    const source=firstStock.slice(),trips=[];
    for(let i=0;i<baked.length;i++){
        for(let k=0;k<3-baked[i];k++){
            const kind=k===0?0:1;
            trips.push({kind,from:--source[kind],to:i,j:k,time:.46+.96*i+.183*k});
        }
    }
    s.tally={at:s.age,trips,cash:[0,0,0,0],last:0};
}
function ledgerFrame(r,t,dt,s){
    const proof=s.sheet==="stamp",estimate=s.sheet==="scales";
    if(!proof&&!estimate){benchFrame(r,t,dt,s);return}
    let dough=4,fruit=6,elapsed=0;
    if(proof){
        const a=s.tally;
        elapsed=book.calm?10:s.age-a.at;
        a.cash.fill(0);
        for(const trip of a.trips){
            if(elapsed<trip.time)continue;
            if(trip.kind)fruit--;else dough--;
            if(elapsed>=trip.time+.519)a.cash[trip.to]++;
        }
        const n=a.cash.reduce((sum,v)=>sum+v,0);
        if(a.last<n&&!book.calm){
            if(n===3||n===6||n===8||n===10)playCue(n===10?"tinkle":"peg",.54,.87+.03*n);
        }
        a.last=n;
    }
    // These are the stock counters for the paper example only.
    s.stock={dough,fruit};
    benchFrame(r,t,dt,s);
    if(!proof||book.calm)return;
    for(const trip of s.tally.trips){
        const u=(elapsed-trip.time)/.519;
        if(u<=0||u>=1)continue;
        const d=trip.from,k=trip.to,apricot=trip.kind===1;
        const a=apricot?.297+(d%3-1)*.143:-.297+(d%2-.5)*.201;
        const b=apricot?-.509+(floor(d/3)-.5)*.17:-.506+(floor(d/2)-.5)*.179;
        const x=lerp(a,(k%2-.5)*.476,ease(u))+sin(u*Math.PI)*(trip.j-1)*.078;
        const z=lerp(b,.208+(floor(k/2)-.5)*.389,ease(u));
        const y=prepY+.108+.273*sin(u*Math.PI)+u*.095;
        if(u<.43){
            const scale=(apricot?.873:1.021)*(1.-ramp(.27,.45,u));
            r.prop(apricot?"Apricotgold":"Dough",trs(x,y,z,TAU*u,scale));
        }else{
            const scale=1.23*ramp(.42,.54,u)*(1-ramp(.84,1.01,u));
            r.prop("Coin",trs(x,y,z,TAU*u,scale,.391+.822*sin(u*TAU)));
        }
    }
}
function chalkUp(s,p){
    const i=hitProjected(s.ingredients,p,max(18,s.ppm*.287));
    if(i!==-1){
        const v=book.plan.weights;
        v[i]=mod(v[i]+1,4);inkResponse("");return;
    }
    const j=hitProjected(s.hits,p,max(17,s.ppm*.206));
    if(j<0)return;
    const pie=j<s.sample.pie,amt=proofValue(book.plan);
    const cost=pie?amt.pie:amt.roll,price=pie?3:2;
    const comp=cost<price?"还低于":cost>price?"超过了":"正好抵";
    inkResponse((pie?"一只派用一团面、两颗杏":"一只卷用一团面、一颗杏")+"，估价 "+cost+" 枚，"+comp+"售价 "+price+" 枚。",cost<price);
}

function estimateLeaf(s){
    const p=book.plan,v=proofValue(p);
    const bars=p.weights.map((price,i)=>
      '<div class="lf-quote"><span>'+icon(i?"fruit":"dough")+(i?"每颗杏":"每份面")+'</span>'+
        loButton("val-"+i+"-d","","minus","lf-change",'aria-label="调低'+(i?"杏":"面团")+'估值"')+
        '<b>'+price+'</b>'+loButton("val-"+i+"-u","","plus","lf-change",'aria-label="调高'+(i?"杏":"面团")+'估值"')+'</div>');
    const [a,b]=p.weights;
    const light=(label,amt,needed)=>'<div class="lf-scale'+(amt>=needed?" good":"")+'">'+
        '<b>'+label+'</b> '+a+'＋'+(needed===3?"2×":"")+b+'＝'+amt+(amt>=needed?" ≥ ":" ＜ ")+needed+
        icon(amt>=needed?"yes":"close")+'</div>';
    return loafInk("第十一枚贝币",
        '<div class="lf-pair">'+bars.join("")+'</div>'+
        '<div class="lf-lights">'+light("派",v.pie,3)+light("卷",v.roll,2)+'</div>'+
        '<div class="lf-bound">整仓 4×'+a+'＋6×'+b+'＝<strong>'+v.bound+'</strong><span>这盘 '+v.sale+' 枚</span></div>'+
        loText(s,weighed(p)?"每烤一只派，拿走 3 枚的原料。每烤一只卷，拿走 2 枚。整仓只有 10 枚！":"给原料标个假想价。每只点心的用料价值都不能低于售价，整仓能否刚好抵这一盘？"),
        loButton("back-cases","看四盘","","lf-soft")+loGo("ink-seal","盖章验算","wheat"));
}
function pressProof(){
    const p=book.plan,v=proofValue(p);
    if(!correctChoice(p))return;
    if(!weighed(p)){
        let reason;
        if(v.roll<2)reason="一只卷卖 2 枚，用料才值 "+v.roll+" 枚。这价盖不住甜卷。";
        else if(v.pie<3)reason="一只派卖 3 枚，用料仅值 "+v.pie+" 枚。再看看那两颗杏。";
        else reason="只能证明最多 "+v.bound+" 枚，还不能排除 11 枚。能给哪样原料降一降价？";
        inkResponse(reason,true);return;
    }
    p.seal=true;
    playCue("paid");playCue("tinkle");haptic("medium");
    scatter(view.w*.5,view.h*.43,true);
    openLoaf("stamp");
}
function certifiedLeaf(s){
    const live=book.day===1&&!book.phase;
    const p=book.plan;
    return loafInk("第十一枚，从哪儿来",
      '<div class="lf-equations"><div>面团　x ＋ y ≤ 4</div><div>杏子　2x ＋ y ≤ 6</div>'+
      '<div>收入　3x ＋ 2y ≤ 10</div><i>最优<br>已证</i></div>'+
      '<p class="lf-reason">面和杏各算 1 枚。把两行限制相加，任何配方都收不到第 11 枚。你排的 <b>'+
      p.chosen+' 派 '+p.rows[p.chosen]+' 卷</b> 正好 10 枚，所以上限能达到。</p>'+
      leafCaption(s,'<div class="lf-permit">'+icon("wheat")+'运筹学 · 整数线性规划<br>明天起能请外婆照单代烤。</div>'),
      (live?loButton("lo-fold","留原盘","","lf-soft"):"")+loGo(live?"copy-proof":"lo-fold",live?"照这盘摆":"收好手账","book"));
}

// The second morning uses *today's* prices, stock and outstanding order.
// Dragging the dashed line changes a paper tray, never the real receipt.
function pricePlot(s){
    const [flour,fruit]=ingredients(),x=s.pie,y=s.roll;
    const value=incomeFor(book.day,x,y),open=!book.phase;
    const label=!open?"回收据":"照图摆";
    const rate=pricing(0),unit=pricing(1);
    const info=s.tip||("拖红点试配方，虚线上收入相同。"+(book.day===2?
        "第一天一只派抵不过两只卷，今天呢？":book.day===3?
        "同一条线能不能穿过两种满盘？":"往外推推，哪排白点能卖得最多？"));
    const delta=value-incomeFor(book.day,s.anchorX,s.anchorY);
    const adjust=delta===0?"和原盘等价":(delta<0?"比原盘少 ":"比原盘多 ")+abs(delta)+" 枚";
    const guide='<p class="lf-explain'+(s.bad?" lf-oops":"")+'">'+info+'</p>';
    return loafInk("今天的试价图",
        '<div class="lf-figure">'+trialArt(s,true)+'<div class="lf-pencil">'+
        '<b>'+x+' 派　'+y+' 卷</b><strong>'+value+' 枚</strong><small>'+adjust+'</small>'+
        '<div class="lf-pair">'+loButton("plot-prev","","back","lf-change",'aria-label="上一种摆法"')+
          loButton("plot-next","","go","lf-change",'aria-label="下一种摆法"')+'</div></div></div>'+
        '<div class="lf-formula">尽量多收 '+rate+'x＋'+unit+'y　<span>x＋y ≤ '+flour+'　2x＋y ≤ '+fruit+'</span></div>'+
        leafCaption(s,guide),
        (open?loButton("lo-fold","留原盘","","lf-soft"):"")+loGo(open?"plot-copy":"lo-fold",label,"pie"));
}
function shiftPlot(s,x,y){
    const [flour,fruit]=ingredients();
    if(x<0||y<0||x+y>flour||2*x+y>fruit){
        const message=x+y>flour?"面团不够。":2*x+y>fruit?"杏子不够。":"数量最少是零。";
        if(!s.bad||s.tip.indexOf(message)!==0)inkResponse(message+"只能在绿色区域里的白点上摆。",true);
        return;
    }
    if(s.pie===x&&s.roll===y&&!s.bad)return;
    s.pie=x;s.roll=y;s.bad=false;s.tip="";
    s.slot=x+y-1;s.bounce=s.age;
    playCue("peg",.47,.9+.05*x+.03*y);haptic();refreshLoaf();
}
function dragPlot(p){
    const bounds=p.plot;
    const x=round(((p.x-bounds.left)/bounds.width*304-54)/51);
    const y=round((228-(p.y-bounds.top)/bounds.height*263)/33);
    shiftPlot(stage,x,y);
}
function plotAction(s,id){
    if(id==="plot-copy"&&!book.phase){
        if(!s.pie&&!s.roll){inkResponse("这还是个空盘。先挪一下红点吧。",true);return}
        if(makeTray(s.pie,s.roll))turnLedger("tray");
    }else if(id==="plot-prev"||id==="plot-next"){
        const [flour,fruit]=ingredients();
        const x=mod(s.pie+(id==="plot-next"?1:-1),min(flour,floor(fruit/2))+1);
        shiftPlot(s,x,min(flour-x,fruit-2*x));
    }
}
function wager(){
    const n=book.plan.guess;
    return '<div class="lf-wager"><span>我猜最多能收<small>猜中又做到，绣花 ＋1</small></span>'+
        loButton("guess-down","","minus","lf-change",'aria-label="少猜一枚"')+
        '<strong>'+(n||"？")+' 枚</strong>'+
        loButton("guess-up","","plus","lf-change",'aria-label="多猜一枚"')+'</div>';
}
function priceFinding(){
    // A receipt still belongs to the morning it was sold, even when
    // the player opens it at dinner on a later day.
    const p=book.plan,row=book.memo.find(v=>v[0]===2);
    const maximum=row?row[4]:dayHigh(book,2).value,gap=maximum-(row?row[3]:book.take);
    const start=!p.guess?"":p.matched?"猜中啦！":p.guess===maximum?"猜准了，离做到还差 "+gap+" 枚。":
        "你猜 "+p.guess+"，上限是 "+maximum+"。";
    if(!p.reserve){
        return start+(gap?"一只派 5 枚，两只卷才 4 枚。换掉两只卷，收得更多。":"两卷换一派，少烤一份多收一枚。杏用完了，留一团面更划算。");
    }
    const why=p.reserve===1?"五颗杏不够做三只派。两派加一卷能收 12 枚。":"两团面最多烤两只。都用来做派，刚好收 10 枚。";
    return start+why;
}

function oldMix(){
    const ticket=book.memo[0];
    if(!ticket||ticket[0]!==book.day-1)return null;
    const x=ticket[1],y=ticket[2];
    const [f,a]=ingredients();
    return {x,y,was:ticket[3],now:incomeFor(book.day,x,y),fits:x+y<=f&&2*x+y<=a};
}
function newspaper(s){
    const old=oldMix();
    if(book.day===2){
        const owed=reserved();
        const ready=old&&old.fits;
        return loafInk("早船改了价",
            '<div class="lf-news">'+icon("boat")+'<p>「小满！船长今天出 <b>5 枚</b> 收一只杏派。甜卷还照旧，2 枚。」<small>阿浦的晨报 · 首班船</small></p></div>'+
            '<div class="lf-debt">'+(owed?'先还陶叔 '+owed+' 只卷。还剩 <b>'+(4-owed)+' 份面、'+(6-owed)+' 颗杏</b>。':(old?'昨天 '+old.x+' 派 '+old.y+' 卷。':'')+'今天四团面、六颗杏，还用老方子吗？')+'</div>'+
            wager(),
            (ready?loButton("reuse","沿用旧方","note","lf-soft"):"")+loGo("fresh-desk","另排一盘","pie"));
    }
    return loafInk("两份心愿",
      '<p class="lf-note">杏花会上，派卖 4 枚，卷卖 2 枚。外婆想卖到最多。你还想替谁留点心？</p>'+
      '<div class="lf-list">'+
      loButton("vow-1","<span><b>妈妈 · 一团面</b><small>「给我留团面，捏只小海鸥吧。」</small></span>","heart","lf-letter")+
      loButton("vow-2","<span><b>阿浦 · 四个学徒</b><small>「得有四份，他们就不用掰着吃了。」</small></span>","boat","lf-letter")+'</div>',
      '<span class="lf-reminder">选一份约定，看看能不能两全。</span>');
}
function makeTray(x,y){
    if(book.phase||x<0||y<0||x+y>4-reserved()||2*x+y>6-reserved())return false;
    stage.history.push(keepTray());
    book.tray=trayFor(x,y);book.trim=book.tray.map(()=>0);
    noteTray();
    return true;
}
function forecast(s){
    if(book.day===1){
        const gap=10-book.take;
        if(gap)return "修铃还差 "+gap+" 枚。陶叔愿意先修，明早你得从自己的原料里匀出 "+gap+" 只甜卷。";
        return book.plan.seal?"这十枚刚好够修风铃。你已经证明，红绸的钱得等明天。":"已经收了十枚。差的第十一枚，是没想到办法，还是这一炉根本挣不到？";
    }
    if(book.day===2)return priceFinding();
    if(book.day===3){
        const who=book.plan.pledge===1?"给妈妈留下一团面":"给四个学徒一人一份";
        if(promiseKept())return book.take===12?"既收足了钱，又能"+who+"。如果换个约定，钱会少吗？":
            "守住了约定，四人都有份。要多挣 "+(12-book.take)+" 枚，还能做出四只吗？";
        return (book.take===12?"已经是最高收入。":"还差 "+(12-book.take)+" 枚就能收满。")+"要同时"+who+"，还有别的配方吗？";
    }
    return book.take===dayHigh().value?"这炉在今天的行情下收满了。":"明天换价，还能在手记里重看这一炉。";
}
function dailyBill(s){
    const p=book.plan,b=balance(),day=book.day;
    const canBuy=day>=2&&!p.ribbon&&book.coins>=1;
    const gild=book.heat===3;
    const done=p.twins===3;
    let study="";
    if(day===3&&!done)study=loButton("twin-test",p.twins?"换个约定":"找两盘","again","lf-light");
    else if(day<=2||!p.seal)study=loButton("lo-book",p.seal?(day===1?"看证明":"试价图"):"纸上复盘","book","lf-light");
    const invite=day===1&&!p.seal;
    return loafInk(day===1?"第一炉的账":"今日收据",
      orderLine(b)+loText(s,forecast(s))+
      '<div class="lf-result">'+
      (p.seal?icon("wheat")+(day===1?" 明天可代烤":" 外婆可代烤"):day===1?"运筹学 · 证明上限，解锁代烤":"")+
      (gild||day===2&&p.matched?" · 绣花 +"+((gild?1:0)+(day===2&&p.matched?1:0)):"")+(canBuy?"　红绸 1 枚":"")+
      (done&&day===3?"　双解印记":"")+'</div>',
      invite?loButton("lo-keep",book.take===10?"修风铃":"和陶叔商量","bell","lf-soft")+
        loGo("lo-book",book.take===10?"第 11 枚？":"纸上复盘","book"):
      study+(canBuy?loButton("lo-keep","存钱","","lf-soft"):"")+
      loGo(canBuy?"lo-red":"lo-keep",day===1?(book.take===10?"修风铃":"和陶叔商量"):canBuy?"买红绸":"收店",day===1?"bell":canBuy?"heart":"home"));
}
function seekTwin(s){
    const mask=book.plan.twins,success=mask===3;
    const buttons=[0,1,2,3].map(x=>{
        const y=rollLimit(x);
        return loButton("twin-"+x,x+" 派 ＋ "+y+" 卷",s.solo===x?"yes":"","lf-pick"+(s.solo===x?" on":""));
    }).join("");
    const asked=mask===1||mask===0&&book.plan.pledge===2?"要分给四个人":"要留下一团面";
    return loafInk("一样多的贝币",
        '<p class="lf-note">'+(success?"同样是 12 枚。留一团面，或做足四份，你找到了两种不同的办法。":"派 4 枚，卷 2 枚。能挣到 12 枚，还能换个约定吗？这次"+asked+"。")+'</p>'+
        '<div class="lf-grid">'+buttons+'</div>'+
        loText(s,success?"两派两卷、三派零卷，都收 12 枚。最优解可以有两个。双解印记，绣花 ＋1。":"在纸上重新排一排，已经卖出的那一炉不会变。"),
        loGo("lo-fold",success?"收好印记":"回收据","book"));
}
function testTwin(s,i){
    const p=book.plan;
    if(p.twins===3)return;
    const y=rollLimit(i),total=incomeFor(3,i,y);
    s.solo=i;
    if(total!==12){inkResponse("能卖 "+total+" 枚，还差 "+(12-total)+" 枚。",true);return}
    const bit=i===3?1:2;
    if((p.twins&bit)||!p.twins&&p.pledge!==bit){
        inkResponse("能收满，但还没做到这次的约定。",true);return;
    }
    p.twins|=bit;
    if(p.twins!==3){inkResponse("第一个约定有着落了。另一份呢？");return}
    book.rosettes++;
    playCue("chime");scatter(view.w*.5,view.h*.5,true);inkResponse("");
}


// The dinner table is the end of this arc. Keep the real receipts and let
// the player call back any of the three trays without spending another day.
function readThreeDays(){
    const p=book.plan;
    if(!p||book.day!==3||p.settled!==3)return;
    if(stage.key!=="supper"&&!(stage.key==="ledger"&&methodPages.includes(stage.sheet)))return;
    if(p.page!=="tray"){p.page="tray";checkpoint()}
    setStage("ledger");
    Object.assign(stage,{sheet:"report",tip:"",bad:false,listed:0});
    chooseReceipt(0);
}
function chooseReceipt(index){
    const s=stage,row=book.memo[2-index];
    if(!row)return;
    const [day,x,y,value]=row,[d,f]=ingredients(book,day);
    s.listed=index;s.bounce=s.age;s.slot=x+y-1;
    s.sample={pie:x,roll:y,amount:value,dough:d-x-y,fruit:f-2*x-y};
    playCue("fold",.83);touchUp();
}
function threeReceipts(s){
    const p=book.plan;
    const cards=[0,1,2].map(i=>{
        const [day,x,y,sum]=book.memo[2-i];
        return loButton("receipt-"+i,'<span>'+fair(day)[0]+'<b>'+sum+' 枚</b><small>'+x+' 派 '+y+' 卷</small></span>',"",
            "lf-pick lf-stub"+(i===s.listed?" on":""),'aria-pressed="'+(i===s.listed)+'"');
    }).join("");
    const day=s.listed+1,[,,,value,best]=book.memo[2-s.listed];
    const label=["运筹学 · 建模和上限","价格、库存与最优方案","同样的收入，不同的约定"][s.listed];
    const why=day===1?p.reserve?"少挣 "+p.reserve+" 枚，次日先还 "+p.reserve+" 只卷。把两条用料限制相加，收入最多 10 枚。":
        "一份面、一颗杏各算一枚，正好抵住售价。四份面加六颗杏，一共只能卖到十枚。":
        day===2?priceFinding():p.twins===3?"两派两卷和三只派都值十二枚。最优解有两个，选哪盘要看你答应了谁。":
        promiseKept()?"你守住了约定。留面和分给四人，其实各有一盘能拿满十二枚。":
        "两派两卷和三只派能收一样多。把你想守的约定也写进条件，下一次就不会忘。";
    return loafInk("小满的三张收据",
        '<div class="lf-pair">'+cards+'</div><div class="lf-day-note"><b>'+label+'</b><span>'+value+' / '+best+' 枚</span></div>'+
        loText(s,why),
        (day===1?loButton("finish-book",p.seal?"看证明":"我来证明","book","lf-light"):"")+
        (loafSlot.practice?"":loButton("play-again","重玩不覆盖","again","lf-soft"))+
        loGo("back-dinner","回餐桌","heart"));
}

const loafLeaves={tray:trayLeaf,sign:signLeaf,pieces:variablesLeaf,model:modelLeaf,cases:casesLeaf,
    scales:estimateLeaf,stamp:certifiedLeaf,bill:dailyBill,offer:newspaper,twins:seekTwin,plot:pricePlot,report:threeReceipts};
function ledgerHtml(s){
    const a=loafFormat(s);
    s.inMargin=a.margin;s.caption="";
    const leaf=loafLeaves[s.sheet](s);
    const lesson=methodPages.indexOf(s.sheet),inBook=lesson!==-1,showTray=s.sheet==="tray";
    const home=book.day>1&&!book.phase&&showTray;
    const hint=s.sheet==="scales"?"轻点原料改估值":s.sheet==="stamp"&&!book.calm?"轻点烤盘重看":"第一炉试算 · "+(lesson+1)+" / 5";
    const banner=loafBar(s.sheet==="report"?"手账 · 第 "+(s.listed+1)+" 天":inBook?"外婆的手账":loafDay(),inBook?hint:
        s.sheet==="report"?"轻点小票看原盘":s.sheet==="bill"?"钱匣 "+book.coins+" 枚":showTray?"试排不扣料":"风铃面包房",home);
    const css='left:'+round(a.floorX)+'px;top:'+round(a.floorY)+'px;width:'+a.pw+'px;height:'+a.ph+'px';
    const b=s.sample||balance();
    const tags=[b.dough,b.fruit].map((v,i)=>'<div class="lf-stock fixed-point" id="lf-stock'+i+'">'+
       icon(i?"fruit":"dough")+(i?"杏":"面")+'<b>'+v+'</b></div>').join("");
    const aside='<aside style="left:'+view.left+'px;top:'+view.top+'px;width:'+round(a.room)+'px;height:'+a.h+'px">'+
        banner+(s.caption?'<div class="lf-margin">'+s.caption+'</div>':"")+'</aside>';
    const credits=s.sheet==="stamp"?s.tally.cash.map((_,i)=>
        '<div class="lf-credit fixed-point" id="lf-credit'+i+'">'+icon("coin")+'<b></b></div>').join(""):"";
    const signature=showTray?'':loButton("lo-fold","","back","lf-prev",'aria-label="返回案板"');
    const turnBack=inBook||s.sheet==="twins"||s.sheet==="sign"||s.sheet==="plot";
    return '<section class="loaf-desk lf-'+s.sheet+(a.side?" lf-side":"")+(a.compressed?" lf-small":"")+
        (a.slim?" lf-tiny":"")+(a.room<220?" lf-thin":"")+(a.room<164?" lf-nano":"")+(inBook?" lf-class":"")+'">'+aside+tags+credits+
        '<div class="lf-anchor" style="'+css+'"><article class="lf-page">'+
            '<header>'+(turnBack?signature:icon(s.sheet==="bill"?"coin":showTray?"wheat":"note"))+
            '<h2>'+leaf.title+'</h2><i></i></header>'+
            '<section class="lf-inside" data-scroll>'+leaf.body+'</section>'+
            '<footer>'+leaf.foot+'</footer></article></div></section>';
}
function showLedger(s){
    const shelf=ledgerSlot(s);
    if(!s.ingredients)return;
    if(s.sheet==="stamp"||s.sheet==="scales"){
        const remain=[s.stock.dough,s.stock.fruit];
        for(let i=0;i<2;i++){
            const count=$("lf-stock"+i).querySelector("b");
            if(count.textContent!==String(remain[i]))count.textContent=remain[i];
        }
    }
    if(s.sheet==="stamp")s.hits.forEach((v,j)=>{
        const amount=s.tally.cash[j],tag=$("lf-credit"+j);
        if(!tag)return;
        const text=tag.querySelector("b");
        if(text.textContent!==String(amount))text.textContent=amount;
        positionTag(tag,{x:v.x,y:v.y+s.ppm*.116,depth:1},amount>0);
    });
    s.ingredients.forEach((v,j)=>{
        const gap=min(shelf.width*.5-(shelf.width<159?23:38),max(shelf.width<159?24:44,abs(v.x-shelf.x)));
        positionTag("lf-stock"+j,{x:shelf.x+(j?1:-1)*gap,
            y:max(view.top+(view.short?66:74),v.y-s.ppm*.224),depth:1});
    });
}
function ledgerTap(id){
    const p=book.plan,s=stage,page=s.sheet;
    if(id==="leave"){unbind(s);return}
    if(loafNav(id))return;
    if(page==="report"){
        if(id==="finish-book")turnLedger(unfinished(p));
        else if(id==="play-again")anotherLoaf();
        else if(id==="back-dinner")supper();
        else if(id.indexOf("receipt-")===0)chooseReceipt(+id.slice(-1));
        return;
    }
    if(id==="lo-fold"){turnLedger(tableLeaves());return}
    if(id==="lo-book"){turnLedger(p.seal&&book.day>1?"plot":unfinished(p));return}
    if(page==="tray"){
        if(id==="lo-town"&&book.home){stageExit();return}
        if(id==="lo-fire"){
            if(!canPack()){
                inkResponse(book.tray.length?"原料还够做点心。码头收整炉，还有空位。":"先挑点心放上烤盘。",true);
            }else turnLedger("sign");
            return;
        }
        if(id==="cancel-edit"){s.focus=-1;touchUp();return}
        if(["pie","roll","undo","remove","split","merge"].includes(id)){
            s.tip="";benchAction(id);
        }
    }else if(page==="plot"){
        plotAction(s,id);
    }else if(page==="pieces"){
        if(id==="write-rule"){
            if(planned(p))turnLedger("model");
            else if(p.vars!==3)inkResponse("如果让外婆替你烤，她得知道两种点心各要几只。",true);
            else if(!p.aim)inkResponse("想让风铃响起来，今天该比什么？",true);
            else inkResponse("做四只卷只收 8 枚，做三只派却能收 9 枚。件数和收入不同。",true);
        }
        if(id.indexOf("var-")===0){
            const i=+id.slice(-1);
            if(i===1||i===2){inkResponse((i===1?"面团只有 4 份":"杏子只有 6 颗")+"，写大一点也变不出新的来。这是已知条件。",true);return}
            p.vars^=i===0?1:2;inkResponse("");
        }
        if(id==="aim-0"||id==="aim-1"){p.aim=id==="aim-0"?1:2;inkResponse("")}
    }else if(page==="model"){
        if(id==="test-rule")testRule();
        if(id.indexOf("line-")===0){s.target=+id.slice(-1);inkResponse("")}
        if(id.indexOf("tag-")===0)stickLine(s.target,+id.slice(-1));
        if(id.indexOf("op-")===0){
            const i=+id.slice(-1)-1;
            p.ops[i]=p.ops[i]===1?2:1;
            inkResponse(p.ops[i]===1?"等号表示刚好用完，一点也不剩。":"小于等于允许剩下，但不能超过库存。");
        }
    }else if(page==="cases"){
        if(id==="back-model"){turnLedger("model");return}
        if(id.indexOf("case-")===0){
            s.replica=null;s.trial=+id.slice(-1);inkResponse("");
        }
        if(id.indexOf("try-")===0)testCase(s.trial,+id.slice(-1));
        if(id==="pick-case")chooseCase();
    }else if(page==="scales"){
        if(id==="back-cases"){turnLedger("cases");return}
        if(id.indexOf("val-")===0){
            const i=+id[4];
            p.weights[i]=clamp(p.weights[i]+(id[6]==="u"?1:-1),0,3);
            inkResponse("");
        }
        if(id==="ink-seal")pressProof();
    }else if(page==="stamp"){
        if(id==="copy-proof"&&book.day===1&&p.seal){
            makeTray(p.chosen,p.rows[p.chosen]);turnLedger("tray");
        }
    }else if(page==="sign"){
        if(id==="lo-auto"||id==="lo-sign")signLoaf(id==="lo-auto");
    }else if(page==="bill"){
        if(id==="lo-keep"||id==="lo-red")settleLoaf(id==="lo-red");
        else if(id==="twin-test"&&book.day===3)turnLedger("twins");
    }else if(page==="twins"){
        if(id.indexOf("twin-")===0)testTwin(s,+id.slice(-1));
    }else if(page==="offer"){
        if(book.day===2){
            if(id==="guess-down"||id==="guess-up"){
                p.guess=clamp((p.guess||book.first[2])+(id==="guess-up"?1:-1),0,20);
                playCue("peg",.642);haptic();refreshLoaf();return;
            }
            if(id==="reuse"){
                const last=oldMix();
                if(!last||!last.fits||!makeTray(last.x,last.y))return;
            }else if(id!=="fresh-desk")return;
        }else if(book.day===3){
            if(id==="vow-1"||id==="vow-2")p.pledge=+id.slice(-1);else return;
        }
        turnLedger("tray");
    }
}
function trackSlip(p){
    if(!p.node||p.travel<8)return;
    p.handled=true;
    p.node.style.transform="translate("+(p.x-p.ox)+"px,"+(p.y-p.oy)+"px) rotate(-4deg)";
    p.node.classList.add("moving");
    p.line=-1;
    for(let i=0;i<3;i++){
        const at=panel.querySelector('[data-id="line-'+i+'"]');
        if(!at)continue;
        const r=fieldBox(at.parentNode);
        const over=p.x>=r.left-9&&p.x<=r.right+9&&p.y>=r.top&&p.y<r.bottom;
        at.parentNode.classList.toggle("drop",over);
        if(over)p.line=i;
    }
}
routes.ledger={
    enter(s){
        routes.bench.enter(s);
        s.sample=null;
    },
    html:ledgerHtml,
    frame:ledgerFrame,
    hud:showLedger,
    action:ledgerTap,
    down(p){
        if(stage.sheet==="plot"&&!p.button){
            const el=panel.querySelector(".trial-art");
            if(!el)return;
            const box=fieldBox(el);
            if(p.x<box.left||p.x>box.right||p.y<box.top||p.y>box.bottom)return;
            p.plot=box;dragPlot(p);
        }else if(stage.sheet==="tray"){stage.tip="";benchStart(p)}
        else if(stage.sheet==="model"&&p.button&&p.button.indexOf("tag-")===0)p.tag=+p.button.slice(-1);
    },
    move(p){
        if(p.plot)dragPlot(p);
        else if(p.tag!==undefined)trackSlip(p);
        else if(stage.sheet==="tray")routes.bench.move(p);
    },
    up(p){
        if(p.tag!==undefined&&p.handled){
            if(p.line>=0)stickLine(p.line,p.tag);else touchUp();
        }else if(stage.sheet==="tray")benchUp(p);
        else if(!p.button&&p.travel<=11){
            const s=stage;
            if(s.sheet==="stamp"&&!book.calm&&hitProjected(s.hits,p,max(22,s.ppm*.315))!==-1)showIngredients(s);
            if(s.sheet==="scales")chalkUp(s,p);
        }
    },
    cancel(){touchUp()}
};
