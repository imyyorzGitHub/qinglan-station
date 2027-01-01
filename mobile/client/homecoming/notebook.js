// The ledger belongs to the player. No solver writes here.
// One cell in the margin = one arrangement they actually tried.
function showNotes(page,origin){
    if(origin==="town"){stopWalking();remember()}
    hideToast();playCue("notepaper",.809);
    setStage("notebook",{page,origin,selected:0,pointing:stage.focus});
}
function leaveNotes(s){
    playCue("fold",.73);
    if(s.origin==="volume"){openLogbook(s.backTo,0);return}
    if(s.origin==="workbench"){openBoard(s.pointing);return}
    if(s.origin==="homeward"){closeEvening();return}
    if(s.origin==="anchorage"){setStage("anchorage",{revisit:true});return}
    if(s.origin==="smith"){smithChoice(true);return}
    shoreWalk();
}
function salesRecord(p,pack){
    let winner=null,value=-1;
    for(const row of p.prints)if(!!row[2]===pack){
        const v=quayPrice(row[0],row[1],pack);
        if(v>value){value=v;winner=row}
    }
    return {winner,value};
}
function ticketCaption(row){
    return row[0]+' 派　'+row[1]+' 卷';
}
function pencilButton(id,label,art="",kind="",attr=""){
    return keyButton(id,label,art,"pencil "+kind,attr);
}
function blankTag(bag){
    return bag?"含船餐":"散卖";
}
function narrowTabs(s){
    const pages=(book.phase===4?[["bill","收据","ticket"]]:[]).concat([
        ["prints","留样","note"],["model","试算","pie"],["proof","上限","coin"]]);
    return '<div class="book-tabs">'+pages.map(row=>
        pencilButton("tab-"+row[0],row[1],row[2],row[0]===s.page?"chosen":"",'aria-pressed="'+(row[0]===s.page)+'"')).join("")+
        '<i></i>'+shoreIcon("leave","收起手账","close","light-dot")+'</div>';
}
function snapshotMarks(x,y,bag){
    let strip="";
    for(let i=0;i<4;i++){
        const full=i<x+y;
        strip+='<i class="'+(full?i<x?"peel":bag&&i-x<3?"sailor":"bun":"vacant")+'">'+(full?icon(i<x?"pie":"roll"):"")+'</i>';
    }
    return '<div class="ink-plan">'+strip+'</div>';
}
function stampsOf(p){
    return p.prints.map((a,i)=>{
        const v=quayPrice(a[0],a[1],!!a[2]);
        return pencilButton("pick-"+i,snapshotMarks(...a)+'<span>'+ticketCaption(a)+'<small>'+
            blankTag(!!a[2])+'　余 '+(4-a[0]-a[1])+' 面 '+(6-2*a[0]-a[1])+' 杏</small></span>'+
            '<strong>'+v+icon("coin")+'</strong>',"","printed"+(i===stage.selected?" chosen":""));
    }).join("");
}
function inkNote(text,tone=""){
    return '<p class="ink-note '+tone+'">'+text+'</p>';
}
function sumStrip(x,y,bag){
    return dayReceipt(countPan(doughList(x,y),!!bag));
}
function spread(left,right){
    return '<section class="sheet-left">'+left+'</section><section class="sheet-right">'+right+'</section>';
}
function familyPost(p){
    if(stage.cutting&&p.prints[stage.selected])return paperCuts(stage,p);
    let front='<h3>小满的试烤纸</h3>';
    if(!p.prints.length){
        const b=balanceDay();
        const empty=!(b.x||b.y)||b.raw;
        front+=snapshotMarks(b.x,b.y,b.ready)+
            inkNote(empty?"外婆在纸角写了两个字，「留样」。案板上试过的摆法，盖个章就能夹在这儿。":
                "还没盖过章。盖完也不必点火，纸上能留着这一盘。")+
            (empty?pencilButton("desk","到案板边","wheat","seal"):pencilButton("press-here","把手里这盘印下来","note","seal"));
        return spread(front,'<h3>窗台上的便笺</h3>'+recipePair()+
            inkNote("灯泡要 30 枚，港里凑了 20。只按黑板价，这一炉能筹到 10 枚吗？")+
            inkNote("今天有四团面、六颗杏，柴火只够一炉。做多少卖多少。","sepia")+
            pencilButton("tab-model","另拿一张纸试算","book","plain"));
    }
    const row=p.prints[stage.selected]||p.prints[0];
    front+='<div class="ticket-detail">'+sumStrip(...row)+inkNote(
        "用了 "+(row[0]+row[1])+" 团面、"+(2*row[0]+row[1])+" 颗杏。"+(row[2]?"三只甜卷已经包在船餐里。":"按黑板上的价钱散卖。"))+'</div>';
    if(p.last.length)front+=previousSlip(p,quayPrice(...row));
    if(p.prints.length>1&&!p.last.length){
        const other=p.prints[stage.selected===0?1:0];
        const delta=(n,s)=>!n?s+"没变":(n>0?"多":"少")+s+abs(n);
        front+='<div class="differences">'+
            '<small>与'+(stage.selected===0?'上一张':'最新一张')+'「'+other[0]+' 派 '+other[1]+' 卷 · '+blankTag(!!other[2])+'」比</small>'+
            delta(row[0]+row[1]-other[0]-other[1],"用面 ")+ "，"+
            delta(2*(row[0]-other[0])+row[1]-other[1],"用杏 ")+"，"+
            delta(quayPrice(...row)-quayPrice(...other),"收 ")+"。</div>";
    }
    front+='<div class="paper-tools">'+pencilButton("study","拿来试算","book","plain")+
          (book.phase?"":pencilButton("lay-out","照着摆","wheat","seal"))+'</div>';
    front+=pencilButton("cuts","拿掉几只，会怎样？","pie","rub");
    if(!book.phase&&(!!row[2]!==p.order))front+=inkNote("照着摆点心，手里的订条仍然不变。","sepia");
    if(book.phase)front+=inkNote("这一炉已经卖完。还可以在纸上算一算别的摆法。","sepia");
    return spread(front,'<h3>留样夹 <small>'+p.prints.length+' 张</small></h3><div class="ink-list">'+stampsOf(p)+'</div>');
}
function signedReceipt(p){
    if(!book.home||!goldenSail(book))return "";
    const scope=p.proved&&p.packedProof?"散卖和船餐换了规矩，你连两种账都算清了。":
        p.packedProof?"明明还剩一颗杏，你却能说清为什么一枚也赚不到更多。":
        "就算没把每一盘都烤出来，你也能说清散卖最多能收多少。";
    return '<div class="captain-note">'+icon("boat")+'<span>「'+scope+'下次装船，借我翻翻你的手账吧。」<b>妈妈</b></span></div>';
}
function ticketBill(p){
    const b=balanceDay(),pay=p.spend;
    const lamp=pay>0;
    const rows=(a,b)=>'<div class="bill-row"><span>'+a+'</span><b>'+b+'</b></div>';
    const front='<h3>风铃面包房 <small>生日夜</small></h3>'+
        '<div class="ink-bill">'+snapshotMarks(b.x,b.y,b.ready)+dayReceipt(b)+
        rows("卖掉的点心",b.x+" 派 "+b.y+" 卷")+
        rows("留在案板上的",b.dough+" 面 "+b.fruit+" 杏")+
        rows("灯泡扣除已筹款","30 − 20 ＝ 10 枚")+
        (lamp?rows("我交的灯款","− 10 枚"):book.take>=lampPrice?rows("我这份灯款","足额，待付"):rows("灯款还差",lampPrice-book.take+" 枚"))+
        (goldenSail(book)?rows("证明最优","金帆船"):"")+
        rows("我留下的贝币",book.coins+" 枚")+
        (p.departed?rows("今夜的航程",pilotCourse(p.marks).length.toFixed(1)+" / "+tideLimit+" 里"):"")+'</div>'+previousSlip(p,book.take);
    let myCase=book.take===11?"我留了一颗杏。没用完材料，也有可能是最好的摆法。":
        p.order?(b.dough?"船上只收一包。手里还有面，店里还能卖什么？":"付完十枚灯款，篮里还剩杏。换掉包外那只甜卷呢？"):
        b.dough&&!b.fruit?"面团还在，杏却用完了。有一只点心能分成两只吗？":
        book.take===lampPrice?"靠散卖就凑到了十枚。能不能说清楚，为什么挣不到第十一枚？":
        "灯还没亮。换一种摆法，钱会多多少？";
    const explain="我决定做几只派、几只卷，数量都得是非负整数。四团面和六颗杏是限制。"+
        (p.order?"三只卷先留给船上，整包收八枚，其余按黑板价卖。":"黑板上每只杏派卖三枚，每只甜卷卖两枚。");
    const tried=salesRecord(p,p.order);
    const delta=tried.value-book.take;
    if(delta>0)myCase+=" 留样里有张同样卖法的，能多收 "+delta+" 枚。";
    const note=(p.order?p.packedProof:p.proved)?
        "我已经证明，"+blankTag(p.order)+"最多能收 "+tried.value+" 枚。"+(delta>0?"这一炉还有改动的余地。":"今天这盘刚好做到。"):
        "在这些限制下，怎样让这一炉收到的贝币最多？能摆出来是第一步。要说它最优，还得说明别的摆法都赚不到更多。";
    return spread(front+signedReceipt(p),'<h3>'+(book.home?"晚饭后记一笔":"隔着雾，再算一次")+'</h3>'+inkNote(myCase)+
        '<div class="ink-lesson"><b>运筹学 · 整数规划</b>'+
        inkNote(explain)+inkNote(note)+'</div>'+
        '<div class="paper-tools">'+pencilButton("try-bill","拿这盘试算","book","plain")+
        pencilButton("tab-proof","能多赚吗","coin","seal")+'</div>');
}

// The x and y wheels belong to the pencil drawing. A forecast may be
// impossible (or based on bad measurements) without changing the kitchen.
const kitchenTerms=["面团","杏子","散卖价"];
function cribName(i){return (i<3?"杏派":"甜卷")+" · "+kitchenTerms[i%3]}
function chooseNumeral(s,p){
    const k=s.writing;
    const keys=[1,2,3,4,5,6,7,8,9,0].map(n=>
        pencilButton("ink-"+n,""+n,"",n===p.matrix[k]?"chosen":"")).join("");
    return dayBox(cribName(k),'<p>做一只'+(k<3?"杏派":"甜卷")+(k%3===2?"，散卖收几枚？":k%3?"，要几颗杏？":"，要几团面？")+'</p>'+
        '<div class="figures">'+keys+'</div>',
        pencilButton("ink-blank","橡皮","again","plain")+pencilButton("leave","合上笔盒","back","seal"),365,"writing-case");
}
function recipeStamps(p){
    const row=i=>{
        const stamp=j=>{
            const a=p.matrix[j],v=a===-1?"·":a;
            return pencilButton("write-"+j,v,"","number-stamp"+(a<0?" blank":""),'aria-label="'+cribName(j)+'，'+(a<0?"还没写":v)+'"');
        };
        return '<div class="price-grid"><b>'+icon(i?"roll":"pie")+(i?"卷":"派")+'</b>'+
            stamp(i)+stamp(i+1)+stamp(i+2)+'</div>';
    };
    return '<div class="recipe-copy"><div class="price-grid legend"><b>一只</b><span>用面</span><span>用杏</span><span>散卖</span></div>'+row(0)+row(3)+'</div>';
}
function countWheel(id,art,name,value,limit){
    const press=(k,extra)=>pencilButton(id+k,"",k==="+"?"plus":"minus","wheel-key",
        'aria-label="'+(k==="+"?"增加":"减少")+name+'" '+extra);
    return '<div class="count-wheel"><b>'+icon(art)+name+'</b>'+press("-",value===0?"disabled":"")+
        '<strong>'+value+'</strong>'+press("+",value>=limit?"disabled":"")+'</div>';
}
function priceChoice(p){
    if(p.heard!==2)return "";
    return '<div class="ink-assume"><small>假设</small>'+
        pencilButton("paper-normal","只散卖","",p.paperBag?"":"chosen")+
        pencilButton("paper-pack","接船餐","",p.paperBag?"chosen":"")+'</div>';
}
function roughPrice(m,x,y,pack){
    const unknown=m.some(v=>v<0);
    if(unknown)return inkNote("点空格记下每只点心的用料和价钱。试算只写在纸上。","sepia");
    const f=trialSum(m,x,y,pack);
    const row=(ico,name,n,total,message)=>'<div class="bill-row'+(n>total?' over':'')+'"><span>'+icon(ico)+name+'</span><b>'+
        n+' / '+total+'　'+(n>total?'差 '+(n-total):'余 '+(total-n))+message+'</b></div>';
    return '<div class="rough-price">'+row("dough","面团",f.flour,4," 团")+row("fruit","杏子",f.fruit,6," 颗")+
        (pack&&y<3?'<div class="over">船餐还缺 '+(3-y)+' 只甜卷</div>':"")+
        '<div class="estimate">'+(f.possible?"纸上预计":"这盘做不出")+'<strong>'+
        (f.possible?f.money+icon("coin"):"")+'</strong></div></div>';
}
function formulaInk(p){
    const m=p.matrix;
    if(m.includes(-1))return inkNote("合上笔盒前，还缺几笔用料和售价。");
    const fun=i=>{
        const term=(n,name)=>n===0?"":(n===1?"":String(n))+name;
        return [term(m[i],"x"),term(m[i+3],"y")].filter(Boolean).join(" + ")||"0";
    };
    const pack=p.paperBag;
    return '<div class="ink-math">'+
        '<b>杏派 x 只，甜卷 y 只</b><small>都得是非负整数</small>'+
        '<div><span>用面</span><em>'+fun(0)+' ≤ 4</em></div>'+
        '<div><span>用杏</span><em>'+fun(1)+' ≤ 6</em></div>'+
        (pack?'<div><span>船餐</span><em>y ≥ 3</em></div>':"")+
        '<div><span>收入尽量大</span><em>'+fun(2)+(pack?' − '+(3*m[5])+' + 8':'')+'</em></div>'+
        (pack?'<small>只替换一次三只卷的散卖价，改收整包 8 枚。</small>':"")+'</div>';
}
function matchRecipe(p){
    const id=p.matrix.indexOf(-1);
    if(id!==-1)return "有个空格还没写。"+cribName(id)+"。";
    // Check a single loaf of each kind. Agreement for only one mixture
    // is not evidence that the rest of the hand-drawn model is right.
    for(let k=0;k<2;k++){
        const bill=trialSum(p.matrix,1-k,k,false);
        const b=countPan(doughList(1-k,k),false);
        const observed=[4-b.dough,6-b.fruit,b.total],guess=[bill.flour,bill.fruit,bill.money];
        for(let j=0;j<3;j++)if(observed[j]!==guess[j]){
            return "只摆一只"+(k?"甜卷":"杏派")+"，"+kitchenTerms[j]+"在纸上是 "+guess[j]+"，案板上是 "+observed[j]+"。";
        }
    }
    return "";
}
function inkChart(p){
    const bag=p.paperBag;
    const rows=[];
    for(let y=4;y>=0;y--){
        const line=['<i>'+y+'</i>'];
        for(let x=0;x<=4;x++){
            const done=p.prints.some(row=>row[0]===x&&row[1]===y&&!!row[2]===bag);
            const f=trialSum(p.matrix,x,y,bag);
            const cursor=p.knobs[0]===x&&p.knobs[1]===y;
            const note=done?f.money+" 枚":f.possible?"能做":"做不出";
            line.push(pencilButton("chart-"+x+"-"+y,done?f.money:f.possible?"·":"×","",
                "grid-dot"+(f.possible?" inside":"")+(done?" inked":"")+(cursor?" cursor-dot":""),
                'aria-label="'+x+' 派 '+y+' 卷，'+note+'"'));
        }
        rows.push('<div>'+line.join("")+'</div>');
    }
    return '<div class="pencil-plot"><div class="up-y">甜卷 y</div>'+rows.join("")+
        '<div class="across-x"><i></i><i>0</i><i>1</i><i>2</i><i>3</i><i>4</i></div><span>杏派 x</span></div>'+
        inkNote("每格是一种摆法。青点能做，叉号超了限制。数字来自自己的留样。","sepia");
}
function draftPage(s,p){
    const x=p.knobs[0],y=p.knobs[1],bag=p.paperBag;
    let front='<h3>纸上的一炉 <small>'+blankTag(bag)+'</small></h3>'+priceChoice(p);
    front+=countWheel("pie-wheel","pie","杏派 x",x,6)+countWheel("roll-wheel","roll","甜卷 y",y,6);
    front+=roughPrice(p.matrix,x,y,bag);
    if(bag)front+=inkNote("三只甜卷作一包，只收一次 8 枚。假设不会改变订条。","sepia");
    if(s.feedback)front+=inkNote(s.feedback,"note-tape");
    if(p.tested){
        front+='<div class="paper-tools">'+
            pencilButton("equation",s.algebra?"收起算式":"看算式","note","plain")+
            (book.phase?"":pencilButton("transfer","摆到案板","wheat","seal"))+'</div>';
        if(s.algebra)front+=formulaInk(p);
    }
    const chart=p.tested&&p.compare;
    let back='<h3>'+(chart?"哪几盘能做":"我的价目表")+
        (p.tested?pencilButton("turn-chart",chart?"改用料":"画成图",chart?"note":"map","tiny"):"")+'</h3>';
    if(chart)back+=inkChart(p);
    else{
        back+=recipeStamps(p);
        if(s.recipe)back+=recipePair();
        if(!p.tested)back+='<div class="paper-tools">'+
            pencilButton("copy-slip",s.recipe?"收起":"看黑板","note","plain")+
            pencilButton("measure","核对实物","wheat","seal")+'</div>';
        if(!p.tested&&p.prints.length){
            const pie=p.prints.some(a=>a[0]&&!a[1]),roll=p.prints.some(a=>!a[0]&&a[1]);
            if(pie||roll)back+=pencilButton("rubbing","从纯"+(pie?"派":"")+(pie&&roll?"和纯":"")+(roll?"卷":"")+"留样折算单价和用料","book","rub");
        }
        back+=inkNote(p.tested?"两种点心都单独对过了。可以换个数量试摆，或在图上挑一格。":"多做一只，原料盘和钱匣各变了多少？","sepia");
    }
    return spread(front,back);
}

// A bound agreed to by BOTH recipes covers any mix. The special sale
// removes exactly three rolls before valuing the leftover, ordinary stock.
function tagTrial(p){
    const bag=p.paperBag,a=p.weights[0],b=p.weights[1],u=checkEstimate(a,b);
    const dough=bag?1:4,fruit=bag?3:6,fixed=bag?8:0;
    const best=salesRecord(p,bag);
    const ceiling=fixed+a*dough+b*fruit;
    return {a,b,bag,u,dough,fruit,fixed,ceiling,best,
        equal:u.covers&&best.value===ceiling,
        sealed:bag?p.packedProof:p.proved};
}
function coinString(value,shape){
    const coins=Array.from({length:value},()=>'<i></i>').join("");
    return '<span class="coin-string">'+icon(shape)+(value?coins:'<small>0</small>')+'</span>';
}
function explainBound(t){
    if(!t.u.covers){
        const short=t.u.pie<3&&t.u.roll<2?"两种点心的":t.u.pie<3?"杏派的":"甜卷的";
        return short+"材料签比售价还小，卖一只就可能超出预想。用它还拦不住所有摆法。";
    }
    if(t.equal)return "没有一盘能超过 "+t.ceiling+" 枚。你的「"+ticketCaption(t.best.winner)+"」真收得到，一枚也没差。";
    if(t.best.value<0)return "这只能说明最多 "+t.ceiling+" 枚。手账还没留下一张"+blankTag(t.bag)+"的小票和它作对照。";
    return "就算把原料都算上，也超不过 "+t.ceiling+" 枚。离你的留样还差 "+(t.ceiling-t.best.value)+" 枚。是摆法能改，还是价签贴高了？";
}
function sealDrawing(){
    const p=book.dawn,t=tagTrial(p);
    if(t.equal){
        if(t.bag){p.packedProof=true;p.packTags=p.weights.slice()}
        else{p.proved=true;p.tags=p.weights.slice()}
        playCue("stamp",1.076);haptic("medium");
    }else playCue("tap_shell",.687);
    stage.tried=true;
    stage.feedback=explainBound(t)+(goldenSail(book)?" 这只金帆船是你的了！":"");
}
function boundGap(t){
    if(!t.u.covers||!t.best.winner)return null;
    const [x,y]=t.best.winner;
    const rolls=y-(t.bag?3:0),dough=t.dough-x-rolls,fruit=t.fruit-x*2-rolls;
    const left=t.a*dough+t.b*fruit;
    const extra=(t.u.pie-3)*x+(t.u.roll-2)*rolls;
    return {dough,fruit,left,extra};
}
function differencePaper(t){
    const v=boundGap(t);
    if(!v)return "";
    if(!v.extra&&!v.left){
        return inkNote(t.bag?"还剩一颗杏，但你给杏写的是 0。留着这颗杏，没浪费一枚价签。":"你的留样把材料都用上了。每只点心的售价也刚好等于用掉的签，一枚不差。","note-tape");
    }
    return inkNote("看收入最高的那张留样。没用的 "+v.dough+" 团面、"+v.fruit+" 颗杏，签上共写了 "+v.left+" 枚。"+
        "用上的签又比售价多了 "+v.extra+" 枚。两处加起来，正好差 "+(v.left+v.extra)+" 枚。");
}
function tagPair(t){
    const unit=(id,label,price,sum,pie)=>{
        return '<div class="hold-row"><b>'+icon(id)+label+'</b><div>'+coinString(t.a,"dough")+
          coinString(t.b,"fruit")+(pie?coinString(t.b,"fruit"):"")+'</div>'+
          '<em class="'+(sum<price?"over":"")+'">'+sum+(sum<price?' ＜ ':sum===price?' ＝ ':' ＞ ')+price+'</em></div>';
    };
    return '<div class="press-proof">'+unit("pie","派",3,t.u.pie,true)+unit("roll","卷",2,t.u.roll,false)+'</div>';
}
// In front of the keeper, the player's actual receipt replaces the
// hypothetical notebook. An upper bound with slack is no proof of equality.
function lampPledge(s,t){
    const u=t.u;
    const left='<h3>第十一枚，卖得出来吗</h3>'+
        inkNote("小满摸出两枚印章。给每团面、每颗杏各盖几个印，才能让一只点心用掉的印，至少和售价一样多？")+
        countWheel("dough-value","dough","每团面",t.a,5)+countWheel("fruit-value","fruit","每颗杏",t.b,5)+
        tagPair(t);
    const equal=t.equal&&t.sealed;
    const message=!u.covers?
        (u.pie<3?"一只派能卖 3 枚，却只用 "+u.pie+" 个印。":"一只卷能卖 2 枚，却只用 "+u.roll+" 个印。")+
            "这样，收入可能比印多。":
        t.ceiling>book.take?"每挣一枚，至少用一个印。但现在印有 "+t.ceiling+" 个，陶叔还不能断定没人能挣到 11 枚。":
        "一枚印只能用一次。每赚一枚钱，至少得耗掉一个印。总共就 "+t.ceiling+" 个印，最多赚 "+t.ceiling+" 枚。";
    const side='<div class="keeper-imprint">'+icon("dough")+' 4 × '+t.a+' ＋ '+icon("fruit")+' 6 × '+t.b+
        ' ＝ <strong>'+t.ceiling+' 印</strong></div>'+
        '<div class="bill-row"><span>我这炉的收据</span><b>'+book.take+' 枚</b></div>';
    const right='<h3>全部原料 <small>散卖上限</small></h3>'+side+
        (equal?'<div class="proof-brass">'+icon("boat")+' 赢得金帆船</div>'+
              inkNote(message+" 我这炉做到了！")+pencilButton("leave","把账递给陶叔","lamp","seal wide-row"):
              inkNote(s.tried?message:"「要是连原料上的印全用光，也比你的收据多不出一枚呢？」",s.tried?"note-tape":"sepia")+
              pencilButton("seal-proof","对一对这张收据","note","seal wide-row"));
    return spread(left,right);
}
function proofSpread(s,p){
    const t=tagTrial(p),u=t.u;
    if(s.claim&&!p.paperBag)return lampPledge(s,t);
    let left='<h3>能多赚一枚吗</h3>'+priceChoice(p);
    left+=inkNote(t.bag?"先把船餐的 3 团面、3 颗杏划掉，单记 8 枚。剩下的还照常散卖。":
        "给每团面、每颗杏贴个假想的价签。要让每只点心用掉的签，加起来至少值它的售价。");
    left+=countWheel("dough-value","dough","每团面",t.a,5)+countWheel("fruit-value","fruit","每颗杏",t.b,5);
    left+=tagPair(t);
    left+=inkNote("左边是用掉的签，右边是散售价。价签只用来推理，不会改店里的价。","sepia");
    let right='<h3>这一炉的收入上限 <small>'+blankTag(t.bag)+'</small></h3>'+
         '<div class="upper-tag"><div>'+(t.bag?"8 ＋ ":"")+t.dough+' × '+t.a+' ＋ '+t.fruit+' × '+t.b+
         ' ＝ <strong>'+t.ceiling+'</strong></div><small>'+(u.covers?"整份库存的签足以盖住全部售价":"还不能保证盖住每一只的售价")+'</small></div>';
    if(t.best.value<0)right+=inkNote("还没有这种卖法的留样。");
    else right+='<div class="bill-row"><span>留样里最高的</span><b>'+t.best.value+' 枚</b></div>'+snapshotMarks(...t.best.winner);
    const earned=t.equal&&t.sealed;
    if(s.feedback)right+=inkNote(s.feedback,"note-tape");
    if(earned)right+='<div class="stamp-ink">已证最优</div>'+
        (s.origin==="smith"?pencilButton("leave",goldenSail(book)?"收下金帆船":"回去交灯款","wrench","seal wide-row"):"");
    else right+=pencilButton("seal-proof","拿留样来对一对","note","seal wide-row");
    right+=pencilButton("why-limit",s.why?"收好折页":"为什么这样能证明","book","rub");
    if(s.why)right+='<div class="ink-lesson">'+
        inkNote("不论做多少派、多少卷，把它们各自的价签加在一起，都不会超过库存上所有签的总值。")+
        inkNote("只要每只点心所用的签都够付它的售价，这个总值就一定是收入的上界。你真的有一盘能卖到这数，就证明了它最优。")+
        differencePaper(t)+inkNote(t.bag?"这里要把那一包的钱单算。证明只管接了船餐的情况。":"这份证明只管普通散卖。新的交易条件要另算。","sepia")+'</div>';
    if((p.proved||p.packedProof)&&!earned)right+=inkNote("曾盖过最优印　"+(p.proved?"散卖 ":"")+(p.packedProof?"含船餐":""),"sepia");
    if(p.proved&&p.packedProof){
        const normal=salesRecord(p,false),extra=salesRecord(p,true);
        right+=inkNote("两种卖法都证明了。散卖最多 "+normal.value+" 枚，接船餐最多 "+extra.value+" 枚。两边都算过，才算比较完今天的全部选择。","note-tape");
    }
    return spread(left,right);
}
function notebookHtml(s){
    const p=book.dawn,v=safeFrame();
    const layout=(v.w>=596?" spread-out":" stacked")+(v.h<430?" low-book":"")+(v.w<353||v.w>=596&&v.w<704?" slim-book":"");
    const contents=s.page==="model"?draftPage(s,p):s.page==="proof"?proofSpread(s,p):
        s.page==="bill"?ticketBill(p):familyPost(p);
    return '<div class="book-mat'+layout+'"><section class="small-book">'+narrowTabs(s)+
        '<div class="book-leaves" data-scroll id="book-body">'+contents+'</div></section></div>'+
        (s.writing>=0?chooseNumeral(s,p):"");
}
function carryTrial(x,y){
    if(book.phase||book.story!==3)return;
    if(!(x+y))return "空盘子里还没有点心。";
    if(x+y>4||2*x+y>6)return "这张纸上的用量超过了库存，案板保持原样。";
    turnPan(null,doughList(x,y));openBoard();
}
function noteEntry(s,p,index){
    const row=p.prints[index];
    if(!row)return;
    p.knobs=row.slice(0,2);p.paperBag=!!row[2];
    s.page="model";s.feedback="";s.scroll=0;
}
function rubRow(p){
    // Only a single product's stamped, observed inventory may be used to
    // copy its coefficients. Remove the pack premium before dividing.
    for(let k=0;k<2;k++){
        const sample=p.prints.find(a=>a[k]>0&&!a[1-k]);
        if(sample){
            const b=countPan(doughList(sample[0],sample[1]),false),n=sample[k];
            p.matrix.splice(3*k,3,(4-b.dough)/n,(6-b.fruit)/n,b.street/n);
        }
    }
}
function pencilTouch(id){
    const s=stage,p=book.dawn;
    const prev=$("book-body");
    if(prev)s.scroll=prev.scrollTop;
    if(s.writing>=0){
        if(id==="leave")s.writing=-1;
        else if(/^ink-([0-9]|blank)$/.test(id)){
            const n=id==="ink-blank"?-1:Number(id.slice(4));
            if(p.matrix[s.writing]!==n){p.tested=false;p.compare=false;s.feedback="";s.algebra=false}
            p.matrix[s.writing]=n;s.writing=-1;
            playCue("tap_shell",.536,.922+.03*n);haptic();
        }
        keepToday();return;
    }
    if(id==="leave"){leaveNotes(s);return}
    if(/^tab-(prints|model|proof|bill)$/.test(id)){
        if(id==="tab-bill"&&book.phase!==4)return;
        if(id==="tab-proof"&&s.page==="bill")p.paperBag=p.order;
        s.cutting=false;
        s.page=id.slice(4);s.scroll=0;s.feedback="";s.tried=false;s.selected=0;
        playCue("notepaper",.779);touchUp();return;
    }
    if(id==="cuts"&&s.page==="prints"){openCutSheet(s,p);keepToday();return}
    if(s.cutting&&s.page==="prints"){changeCutSheet(id,s,p);return}
    if(id==="desk"){openBoard();return}
    if(id==="press-here"){
        const b=balanceDay();
        if(!b.raw&&imprint(b.x,b.y,b.ready)){playCue("stamp",1.03);s.selected=0}
    }else if(id.indexOf("pick-")===0){
        const i=Number(id.slice(5));if(!p.prints[i])return;
        s.selected=i;playCue("fold",.627);s.scroll=0;
    }else if(id==="study")noteEntry(s,p,s.selected);
    else if(id==="try-bill")noteEntry(s,p,0);
    else if(id==="lay-out"||id==="transfer"){
        const a=id==="lay-out"?p.prints[s.selected]:p.knobs;
        if(!a||book.phase||id==="transfer"&&!p.tested)return;
        const error=carryTrial(a[0],a[1]);
        if(error&&stage===s){toast(error,"wheat",3.36);s.feedback=error;s.scroll=0;touchUp()}
        return;
    }else if(/^write-[0-5]$/.test(id)){s.writing=Number(id.slice(6));playCue("fold",.614)}
    else if(id==="measure"){
        const message=matchRecipe(p);
        p.tested=!message;
        p.compare=p.tested;
        s.feedback=message||"一只派、一只卷都和实物对得上。图纸按你的算法画好了。";
        s.scroll=0;playCue(message?"tap_shell":"stamp",.806);
    }else if(id==="rubbing"){rubRow(p);s.feedback="";playCue("fold",.813)}
    else if(id==="turn-chart"&&p.tested){p.compare=!p.compare;s.feedback="";s.scroll=0;playCue("fold",.751)}
    else if(id==="equation"&&p.tested){s.algebra=!s.algebra;s.feedback=""}
    else if(id==="copy-slip")s.recipe=!s.recipe;
    else if(id==="why-limit")s.why=!s.why;
    else if(id==="seal-proof")sealDrawing();
    else if((id==="paper-pack"||id==="paper-normal")&&p.heard===2){
        p.paperBag=id==="paper-pack";s.feedback="";s.tried=false;playCue("fold",.788);
    }else if(/^chart-[0-4]-[0-4]$/.test(id)&&p.tested){
        p.knobs=[Number(id.charAt(6)),Number(id.charAt(8))];s.feedback="";s.scroll=0;
        playCue("tap_shell",.687,1+.021*(p.knobs[0]+p.knobs[1]));haptic();
    }else if(/^(pie-wheel|roll-wheel|dough-value|fruit-value)[+-]$/.test(id)){
        const dir=id.slice(-1)==="+"?1:-1,weight=id.indexOf("-value")>=0;
        const i=/^(roll|fruit)/.test(id)?1:0,a=weight?p.weights:p.knobs;
        a[i]=clamp(a[i]+dir,0,weight?5:6);
        playCue("tap_shell",.707,.931+.063*a[i]);haptic();
        s.feedback="";if(weight)s.tried=false;
    }else return;
    keepToday();
}
routes.notebook={
    still:true,
    enter(s){
        s.claim=s.origin==="smith"&&s.page==="proof"&&!book.dawn.order&&book.take===10;
        s.writing=-1;s.feedback="";s.scroll=0;
    },
    html:notebookHtml,action:pencilTouch,
    hud(s){
        if(s.printed===uiVersion)return;
        s.printed=uiVersion;
        if($("book-body"))$("book-body").scrollTop=s.scroll||0;
    },
    frame(r,t){
        const slot=centreScreen(0,0);
        clothScene(r,t,0,.021,3.42,1.287,-.133,min(slot.width/1.447,slot.height/1.866),slot,.21);
        r.prop("SilkSample",trs(.756,prepY+.066,-.418,.823,1.63));
        r.prop("Letterpress",trs(-.736,prepY+.034,.494,.431,1.86));
    }
};
