// Paper can be wrong. No goal, crane or boat ever reads the pencil rate.
// Returning to a workstation is the only way to adopt a drawing.
function openLogbook(from,chapter=hasSailed(book.voyage)?2:1){
    const v=book.voyage;
    if(!v||chapter<0||chapter>2||chapter===2&&!hasSailed(v))return;
    playCue("notepaper",.823);hideToast();
    setStage("logbook",{from,chapter,sky:chapter===2});
}
function closeLogbook(s){
    playCue("fold",.731);
    if(s.from==="town"){shoreWalk();return}
    setStage(book.voyage.page);
}
function logTitle(s){
    const list=[["纸船","mail"],["货舱","hook"],["灯绸","whale"]];
    if(!hasSailed(book.voyage))list.pop();
    return '<div class="book-tabs">'+list.map((t,i)=>
        pencilButton("ledger-"+i,t[0],t[1],s.chapter===i?"chosen":"",'aria-pressed="'+(s.chapter===i)+'"')).join("")+
        '<i></i>'+shoreIcon("leave","收起运筹手账","close","light-dot")+'</div>';
}
function logIndex(){
    const d=book.dawn,a=balanceDay();
    const line=(key,value)=>'<div class="bill-row"><span>'+key+'</span><b>'+value+'</b></div>';
    const left='<h3>纸船里的名字</h3>'+shipLedger();
    const right='<h3>翻到背面 <small>小满 · 十岁</small></h3>'+firstInvitation()+
      '<div class="ink-bill">'+line("我摆的烤盘",a.x+" 派　"+a.y+" 卷")+
      line("船餐",d.order?"已交三卷":"没接单")+line("实际收入",book.take+" 枚")+
      line("我的灯款",d.spend+" 枚")+line("港口共募",portFund+" 枚")+
      line("灯泡",bulbPrice+" 枚")+line("引航",pilotCourse(d.marks).length.toFixed(1)+" 里")+'</div>'+
      inkNote("“下次靠岸，来海边吃早饭吧。早班九个，晚班九个。妈妈，你跟我坐。”","note-tape")+
      inkNote("给自己留个问题。哪张单子值得接，要看什么能改、什么已经定下，最后比的是哪一笔。")+
      pencilButton("birthday-record","看生日夜的运筹手账","book","wide-row seal");
    return spread(left,right);
}
function ledgerTabs(s){
    const choices=[["field","试算图","pin"],["measure","建模","wrench"],["prove","找上限","star"]];
    return '<div class="log-modes">'+choices.map(k=>pencilButton("page-"+k[0],k[1],k[2],
        s.mode===k[0]?"chosen":"",'aria-pressed="'+(s.mode===k[0])+'"')).join("")+'</div>';
}
function dialPrice(s){
    const v=book.voyage;
    const b=(k,name,art)=>pencilButton("dial-"+k,"",art,"knurl",'aria-label="'+name+'"');
    return '<div class="ledger-dial"><span>纸上派价</span>'+b("less","派价减一","minus")+'<b id="quote-dial">'+v.trial+' 枚</b>'+
        b("more","派价加一","plus")+'</div>';
}
function draftInk(s){
    const v=book.voyage,sky=s.sky,ready=graphOK(v,sky);
    const subject=sky?"灯绸 · 两路能照多远？":"吊车 · 空一钩会亏吗？";
    const transfer=!v.inTown&&v.page===(sky?"ribbons":"cargo");
    const guide=ready?(sky?"浅绿色是能做到的全部安排。拖着红线试，看它最后碰到哪里。":"只有绿色整点能装船。换换派价，看看穿过红线的是哪几只匣。"):
        (sky?"在纸上试着分灯时。要看哪一片能飞，去「建模」画出边界。":"纸上的价钱随便改。要看所有可装的点，去「建模」画边界。");
    const left='<h3>'+subject+'</h3>'+plotFace(s)+
        '<div class="plot-slip" id="tack-bill"><div><b id="q-axis"></b><strong id="q-total"></strong></div>'+
        '<div id="q-stock"></div><div id="q-impact"></div></div>'+
        (sky?"":dialPrice(s))+'<div class="paper-tools">'+pencilButton("press-plan","留个点","pin","plain")+
        (transfer?pencilButton("mount-plan",sky?"带去放灯":"照着装船","go","seal"):"")+'</div>'+
        '<p id="ink-response" class="log-result">'+s.message+'</p>';
    let right='<h3>拖动试一试 <small>金点 · 我的留样</small></h3>'+inkNote(guide,"sepia");
    right+=pinnedInk(s);
    if(sky){
        if(v.wishes)right+=inkNote("虚线是心愿。"+((v.wishes&1)?"海堤要蓝线至少 18 丈。":"")+
            ((v.wishes&2)?"风车要金线至少 6 丈。":""),"sepia");
        right+=inkNote("红虚线上的图，灯绸一样长。蓝线和金线亮多久都可以，手指最小试到 0.05 刻。","note-tape");
    }else{
        right+=inkNote("红虚线上的货单，按纸上的价算，运费一样多。货匣不能切，两个整点之间不一定能装。","note-tape");
        right+=inkNote("真报价　镇上派 3、卷 2。"+(v.flags===3?"外岛派 5、卷 2。":"外岛那面旗，还没看清。"),"sepia");
    }
    return spread(left,right);
}
function pinnedInk(s){
    const v=book.voyage,sky=s.sky,rows=sky?v.routes:v.comparisons;
    if(!rows.length)return inkNote("还没留过点。让笔尖走到想试的位置，记下来就能互相比。","sepia");
    const current=s.mark.join();
    const used=[];
    let html='<div class="pin-book">';
    for(let j=0;j<rows.length;j++){
        const a=rows[j],key=a.slice(0,2).join();
        if(used.includes(key))continue;
        used.push(key);
        const p=sky?litPlan(a):null;
        const pair=sky?"海 "+nearNumber(a[0]/threadTick)+"　风 "+nearNumber(a[1]/threadTick):a[0]+" 派　"+a[1]+" 卷";
        const value=sky?nearNumber(p.total)+" 丈":(v.trial*a[0]+2*a[1])+" 枚";
        html+=pencilButton("spot-log-"+j,"<span>"+pair+"</span><b>"+value+"</b>","",key===current?"chosen":"");
    }
    return html+"</div>";
}
const beamSpecs=[
    ["杏派匣","吊钩","只",1],["杏派匣","重量","格",2],["甜卷匣","吊钩","只",1],["甜卷匣","重量","格",1]
];
const oilSpecs=[
    ["海堤","用油","勺",2],["海堤","长度","丈",4],["风车","用油","勺",1],["风车","长度","丈",2]
];
function measuredPair(s,i){
    const v=book.voyage,a=s.sky?v.brass:v.terms,spec=s.sky?oilSpecs:beamSpecs;
    const cell=j=>pencilButton("type-"+j,'<span>'+spec[j][1]+'</span><b>'+(a[j]<0?"？":a[j])+'</b>'+spec[j][2],"","set-ink");
    return '<div class="rub-row"><b>'+icon(s.sky?(i?"flower":"boat"):(i?"roll":"pie"))+spec[i][0]+
        (s.sky?" · 每刻":" · 每匣")+'</b><div>'+cell(i)+cell(i+1)+'</div></div>';
}
function stampChoice(s){
    const v=book.voyage,k=s.slot,spec=(s.sky?oilSpecs:beamSpecs)[k],a=s.sky?v.brass:v.terms;
    const buttons=[0,1,2,3,4].map(n=>pencilButton("num-"+n,String(n),"",n===a[k]?"chosen":"")).join("");
    return dayBox(spec[0]+" · "+spec[1],'<p>'+spec[0]+(s.sky?"每亮一刻":"每装一匣")+"，"+
        spec[1]+"是多少"+spec[2]+"？</p>"+'<div class="ink-digits">'+buttons+'</div>',
        pencilButton("num-blank","擦掉","again","plain")+pencilButton("leave","放下笔","back","seal"),360,"writing-case");
}
function algebraOf(v,sky){
    const a=(sky?v.brass:v.terms).map(p=>p<0?"？":p===1?"":String(p));
    const f=(x,y)=>x+'x + '+y+'y';
    const aim=sky?f(a[1],a[3]):f(v.trial===1?"":v.trial,2);
    return '<div class="written-lp"><b>想让 '+aim+' 尽可能大</b>'+
        (sky?'<div>夜风　x + y ≤ 6</div><div>灯油　'+f(a[0],a[2])+' ≤ 9</div>':
          '<div>吊钩　'+f(a[0],a[2])+' ≤ 4</div><div>吃水　'+f(a[1],a[3])+' ≤ 6</div>')+
        '<div>x ≥ 0，y ≥ 0'+(sky?'，时间可分':'，且都是整数')+'</div></div>';
}
function traceModel(s){
    const v=book.voyage,sky=s.sky,a=sky?v.brass:v.terms;
    const spec=sky?oilSpecs:beamSpecs;
    for(let j=0;j<4;j++){
        const m=spec[j];
        if(a[j]===-1)return m[0]+"的"+m[1]+"还是空的。";
        if(a[j]!==m[3])return "只"+(sky?"点亮一刻":"挂一只")+m[0]+"。你记了 "+a[j]+m[2]+m[1]+"，"+
            (sky?"灯盘":"秤上")+"却是 "+m[3]+m[2]+"。";
    }
    return "";
}
function pressBook(s){
    const v=book.voyage,sky=s.sky,ok=graphOK(v,sky);
    const intro=sky?"今晚能定的是两路放灯的时间。把海堤的刻数叫 x，风车的叫 y。":
        "我能改的是两种匣子的数量。把派匣数叫 x，卷匣数叫 y。";
    const left='<h3>把现场画成模型</h3>'+inkNote(intro)+measuredPair(s,0)+measuredPair(s,2)+
        '<div class="paper-tools">'+pencilButton("test-factor","核对记录","yes","plain")+
        (ok?pencilButton("page-field","看可行域","map","seal"):"")+'</div>'+
        (s.message?inkNote(s.message,"note-tape"):"");
    const q=dayExperiment(s);
    const right='<h3>我的算式 <small>随记录一起变</small></h3>'+algebraOf(v,sky)+
        inkNote("拿纸上的 ("+nearNumber(q.x)+", "+nearNumber(q.y)+") 试，现场读数是 "+q.source+"。","sepia")+
        inkNote(sky?"油和时间都得够。灯绸越长越好，是否兑现约定另外记。":
            "按纸上的派价 "+v.trial+" 枚算，卷匣始终 2 枚。改派价只会改值多少钱，不会让船多装货。")+
        inkNote("x、y 是决策变量。要尽量大的那一行是目标函数。其余几行是约束，一起圈出的地方叫可行域。","note-tape");
    return spread(left,right);
}

function proofProblem(s,v){
    if(!graphOK(v,s.sky))return "想让人信服，得先把自己的两种记录核对好。";
    if(s.sky){
        if(wholeLines(v).length<2)return "还没有两张不同的航图碰到同一条最高线。留两张，看看油罐。";
        if(!v.oilTag)return "一勺油该盖几丈的章？";
        if(v.oilTag<2)return "只亮一刻金花就能超过你给的上限。";
        if(v.oilTag>2)return "按你的价，九勺能抵 "+v.oilTag*9+" 丈。你的两张图有这么长吗？";
    }else{
        if(!wholeTicket(v,2)||!wholeTicket(v,3))
            return "在试算图上找两种装法，都让船重六格。给它们各留一张货单。";
        if(v.trial!==4)return "留的两张单，一张 "+(2*v.trial+4)+" 枚，一张 "+3*v.trial+" 枚。这还不是打平的价。";
    }
    return "";
}
function compareRecord(s){
    const v=book.voyage;
    const show=(a,b,rate)=>'<div class="bill-row"><span>'+a+'</span><b>'+b+' '+rate+'</b></div>';
    if(!s.sky){
        const rows=[2,3].filter(x=>wholeTicket(v,x));
        return '<div class="ink-bill">'+rows.map(x=>show(x+" 派　"+(6-2*x)+" 卷",x*v.trial+(6-2*x)*2,"枚")).join("")+
            (rows.length<2?show("还缺满载的货单",2-rows.length,"张"):"")+'</div>';
    }
    const rows=wholeLines(v).slice(0,2);
    return '<div class="ink-bill">'+rows.map(q=>show("海 "+nearNumber(q[0]/20)+"　风 "+nearNumber(q[1]/20),
        nearNumber(litPlan(q).total),"丈")).join("")+(rows.length<2?show("还缺用完油的图",2-rows.length,"张"):"")+'</div>';
}
function stampedProof(s,v){
    if(s.sky){
        const points=wholeLines(v).slice(0,2);
        const pair=a=>"("+nearNumber(a[0]/20)+", "+nearNumber(a[1]/20)+")";
        return '<h3>'+icon("flower")+'一整段的答案</h3>'+
            inkNote("你留的 "+points.map(pair).join(" 和 ")+"，都是 18 丈。每一勺，无论给谁，都只能点亮两丈。")+
            '<div class="written-lp">4x + 2y = 2(2x + y) ≤ 18</div>'+
            inkNote("这条上限真的够到了。把油从一头借给另一头，长度就不变。只要风还够，每一种调法都同样好。")+
            inkNote("在 2x + y = 9 上，时间要求 x ≥ 3，非负要求 x ≤ 4.5。最优解是从 (3, 3) 到 (4.5, 0) 的整段。","note-tape")+
            inkNote("如果把两句承诺都当硬约束，蓝 18 加金 6 至少 24 丈。可行域就空了。要守哪一句，谁来决定？","sepia");
    }
    return '<h3>'+icon("flag")+'一张会变的货单</h3>'+
        inkNote("同重时，一只派匣能换两只卷匣。两只卷值 4 枚。"+(v.flags===3?"派从 3 涨到 5，原本少 1，现在多 1。":"哪面收货旗愿意出得更多？"))+
        inkNote("镇上每只钩算 1、每格重算 1，正好盖住两种匣价。总共最多 4 + 6 = 10 枚，2 派 2 卷做到了。")+
        (v.flags===3?inkNote("外岛每格重，派能挣 2.5，卷只挣 2。船最多吃六格重，所以 15 枚封顶。你的三派单做到了。"):"")+
        inkNote("同一组约束，目标系数改变，最优点会换。派价正好 4，两个点都最优。中间若要半只，整匣装不出来。","note-tape");
}
function explainInk(s){
    const v=book.voyage,sky=s.sky,won=sky?skyCertified(v):bidCertified(v);
    const choose=sky?'<div class="ink-digits">'+[1,2,3,4].map(n=>pencilButton("oil-tag-"+n,n+" 丈","",
        n===v.oilTag?"chosen":"")).join("")+'</div>':dialPrice(s);
    const left='<h3>'+(sky?"一勺油值几丈？":"派卖多少能打平？")+'</h3>'+
        inkNote(sky?"试着给每勺油一个长度，哪条路都不能超过。九勺的上限，你能拿两张不同的图碰到吗？":
            "找两张都用了六格重的货单。只改纸上派价，试着让两张单的运费相同。")+compareRecord(s)+choose+
        (sky&&v.oilTag?inkNote("九勺油，照这个章最多 "+9*v.oilTag+" 丈。","sepia"):"")+
        '<div class="paper-tools">'+pencilButton("idea-ledger","想一想","seed","plain")+
        pencilButton("test-ledger",won?"再核对":"盖章试试","yes","seal")+'</div>'+
        (s.message?inkNote(s.message,"note-tape"):"");
    const right=won?inkNote(sky?"双星灯亮了。两路各一点星光，飞起来就能看见。":"看准了换价的分界。陶叔把铜罗盘送给了小满。","note-tape")+stampedProof(s,v):
        '<h3>凭什么没有更好的？</h3>'+
        inkNote(sky?"顾先生的小把戏。拿两张不同的航图，证明它们都够到了上限，双星灯就会亮。":"陶叔的赌约。找出让两种满载货单打平的派价，铜罗盘就归你。","note-tape")+
        inkNote("光找出一个做得到的办法，哪怕它比别的都好，还差另一半。想想怎样给所有办法一起封个顶。")+
        inkNote(sky?"看看只亮海堤一刻，再看看只亮风车一刻。一样的油，能拖出多长？":
            "就算还空着一只钩，吃水到头也不能再挂。能不能给每一格重量报个价，连最贵的货都盖住？","sepia")+
        inkNote("手头能做到的数，是最大值的下界。所有办法都越不过去的数，是上界。两头碰到一起，就是最优的证据。","note-tape");
    return spread(left,right);
}
function stampProof(s){
    const v=book.voyage,missing=proofProblem(s,v);
    if(missing){s.message=missing;playCue("tap_shell",.687);return}
    if(s.sky)v.seal=v.oilTag;else certifyBid(v);
    s.message=s.sky?"两张图碰到了同一条上限。获得双星灯！":"找到了换价的分界。获得铜罗盘！";
    playCue("stamp",1.14);haptic("medium");checkpoint();
}
function logEntry(s){
    const a=safeFrame(),v=book.voyage;
    if(s.slot>=0)return stampChoice(s);
    const paper=(a.w>=590?" spread-out":" stacked")+(a.h<427?" low-book":"")+
        (a.w<364||a.w>=590&&a.w<706?" slim-book":"");
    const body=!s.chapter?logIndex():s.mode==="measure"?pressBook(s):s.mode==="prove"?explainInk(s):draftInk(s);
    return '<div class="sea-book book-mat'+paper+'"><section class="small-book">'+logTitle(s)+
        (s.chapter?ledgerTabs(s):"")+'<div class="book-leaves" id="margin" data-scroll>'+body+'</div></section></div>';
}
function seekLedger(s){
    if(s.revision===uiVersion)return;
    s.revision=uiVersion;
    if($("margin"))$("margin").scrollTop=s.scroll;
    plotDistance(s);
}
function ideaLedger(s){
    const v=book.voyage;
    if(!graphOK(v,s.sky))return s.sky?"去灯盘看看。给一条路试半刻，再对照一刻。":"在吊车上只留一只货，读一遍钩数和吃水。";
    if(s.sky)return !wholeLines(v).length?"只拉一条绸子，看看先花完的是风还是油。":
        "在灯盘把油用光，扣住「借油」。收短一头，观察总长度，试着留第二张图。";
    if(!wholeTicket(v,2)||!wholeTicket(v,3))return "试算图上，斜得更陡的是重量线。找线上靠右的两个绿点。";
    return "一只派匣占的重量，能装几匣卷？先算这些卷值多少。";
}
function editLog(id){
    const s=stage,v=book.voyage;
    if(s.slot>=0){
        if(id==="leave")s.slot=-1;
        else if(/^num-([0-4]|blank)$/.test(id)){
            const a=s.sky?v.brass:v.terms;
            a[s.slot]=id==="num-blank"?-1:Number(id.slice(-1));
            if(s.sky)v.seal=0;else v.stamp=0;
            s.slot=-1;s.message="";
            if(graphOK(v,s.sky)){s.message="两种记录都合上了，试算图添了两条边。";playCue("tidebell",.64)}
            else playCue("peg",.53);
            checkpoint();
        }
        touchUp();return;
    }
    s.scroll=$("margin")?$("margin").scrollTop:0;
    if(id==="leave"){closeLogbook(s);return}
    if(/^ledger-[012]$/.test(id)){
        openLogbook(s.from,+id.slice(-1));return;
    }
    if(id==="birthday-record"){
        showNotes("bill","volume");stage.backTo=s.from;return;
    }
    if(!s.chapter)return;
    if(/^page-(field|prove|measure)$/.test(id)){
        s.mode=id.slice(5);s.scroll=0;s.message="";playCue("fold",.651);
    }else if(/^type-[0-3]$/.test(id)){
        if(s.sky?skyCertified(v):bidCertified(v)){s.message="已盖过章，原记录封存了。";touchUp();return}
        s.slot=Number(id.slice(-1));playCue("tap_shell",.64);
    }else if(id==="dial-more"||id==="dial-less"){
        v.trial=clamp(v.trial+(id==="dial-more"?1:-1),1,7);
        s.message="";checkpoint();playCue("peg",.672,.866+.057*v.trial);
    }else if(id==="press-plan"){archiveInk(s);return}
    else if(id==="mount-plan"){moveToWorld(s);return}
    else if(id.indexOf("spot-log-")===0){
        const j=Number(id.slice(9)),a=(s.sky?v.routes:v.comparisons)[j];
        if(!a)return;
        s.mark=a.slice(0,2);s.scroll=0;s.message="";
        playCue("tap_shell",.637);
    }else if(id==="test-factor"){
        const clue=traceModel(s);
        s.message=clue||"单独试一匣或一刻都对得上。去试算图看看交点。";
        playCue(clue?"tap_shell":"stamp",.787);
    }else if(/^oil-tag-[1-4]$/.test(id)){
        v.oilTag=+id.slice(-1);s.message="";checkpoint();playCue("latch",.654);
    }else if(id==="idea-ledger"){s.message=ideaLedger(s);playCue("letter",.55)}
    else if(id==="test-ledger")stampProof(s);
    else return;
    touchUp();
}
routes.logbook={
    still:true,frame:routes.notebook.frame,html:logEntry,hud:seekLedger,action:editLog,
    enter(s){
        const v=book.voyage;
        s.mark=s.sky?v.thread.slice():bidRow(v).slice(0,2);
        s.message="";s.slot=-1;s.scroll=0;s.mode="field";
    },
    down:gripGraph,move:moveTack,cancel:unpin,
    up(p){if(p.paper){moveTack(p);playCue("peg",.461)}}
};
