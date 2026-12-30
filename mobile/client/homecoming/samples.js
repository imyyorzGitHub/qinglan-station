// Another proof, using only real impressions from the player's own tray.
// Deleting a pastry can only lower revenue while the terms stay fixed.
// The three rolls in the parcel cannot be deleted individually.
function trayCover(p,bag){
    const records=p.prints.filter(row=>!!row[2]===bag);
    let possible=0,covered=0;
    const points=[];
    for(let y=0;y<=4;y++)for(let x=0;x<=4;x++){
        const valid=x+y>0&&x+y<=4&&2*x+y<=6&&(!bag||y>=3);
        const witness=valid?records.find(row=>row[0]>=x&&row[1]>=y):null;
        const own=valid&&records.some(row=>row[0]===x&&row[1]===y);
        if(valid)possible++;
        if(witness)covered++;
        points.push({x,y,valid,own,covered:!!witness});
    }
    return {records,points,possible,covered,complete:covered===possible};
}
function peelTicket(row,removed){
    const [x,y,bag]=row,rank=[];
    let left=x,right=y;
    for(let i=0;i<x+y;i++){
        const pie=i<x,wrapped=!pie&&bag&&i-x<3;
        const gone=!wrapped&&!!(removed&(1<<i));
        const name=pie?"杏派":"甜卷";
        if(gone){if(pie)left--;else right--}
        rank.push({pie,wrapped,gone,name});
    }
    const amount=quayPrice(left,right,bag);
    return {rank,left,right,amount,lost:quayPrice(x,y,bag)-amount};
}
function paperCuts(s,p){
    const row=p.prints[s.selected],bag=!!row[2];
    const proof=trayCover(p,bag),cut=peelTicket(row,s.removed||0);
    const samples=proof.records;
    const morsels=cut.rank.map((piece,i)=>{
        const ghost=piece.gone,locked=piece.wrapped;
        const description=locked?"船餐里的甜卷":(ghost?"放回":"拿走")+piece.name;
        const style="cut-out"+(ghost?" removed":"")+(locked?" knotted":"");
        const props='aria-label="'+description+'" aria-pressed="'+ghost+'"'+(locked?" disabled":"");
        return pencilButton("cut-"+i,counterPastry(piece.pie?0:1,i+42)+(locked?icon("bag"):""),"",style,props);
    }).join("");
    const memo=bag?"蓝布包里的三只按约定一起卖，能拿掉的只有散卖的部分。":"在这张纸上随意拿掉几只，再点就放回。真的烤盘不会变。";
    const top='<h3>'+blankTag(bag)+' · '+quayPrice(...row)+' 枚'+
        (samples.length>1?pencilButton("other-print","换一盘","again","tiny"):"")+'</h3>';
    let left=top+'<div class="pastry-cuts">'+morsels+'</div>'+
        '<div class="cut-math"><span>'+cut.left+' 派 '+cut.right+' 卷</span><b>'+cut.amount+' 枚</b>'+
        (cut.lost?'<em>少收 '+cut.lost+' 枚</em>':'')+'</div>'+inkNote(memo)+
        pencilButton("cuts-back","收起这张纸","back","plain");
    if(!cut.rank.some(m=>!m.wrapped))left+=inkNote("这一盘全是船餐。拆开它，就换了一种生意。","sepia");
    const result=proof.complete;
    const marks=proof.points.map(u=>{
        const target=u.x===cut.left&&u.y===cut.right;
        const kind=u.own?" tried":u.covered?" lesser":"";
        const char=u.own?"●":u.covered?"○":u.valid||!(result||p.tested)?"":"×";
        return '<i class="cut-mark'+kind+(target?" marked":"")+'">'+char+'</i>';
    });
    // Five columns and five rows exhaust what can fit on four circles.
    // Before a model or complete cover exists, hide all untried points.
    let chart='<div class="cut-map" aria-hidden="true">';
    for(let y=4;y>=0;y--){
        chart+='<div><span>'+y+'</span>';
        for(let x=0;x<=4;x++)chart+=marks[y*5+x];
        chart+='</div>';
    }
    chart+='<div class="map-keys"><span>派</span><b>0</b><b>1</b><b>2</b><b>3</b><b>4</b></div></div>';
    const ratio=(result||p.tested)?" / "+proof.possible:"";
    let right='<h3>还有遗漏吗 <small>已比较 '+proof.covered+ratio+' 种</small></h3>'+
        '<div class="cut-axis">往上数甜卷　·　往右数杏派</div>'+chart+
        '<div class="cut-axis">● 留样　○ 从留样拿掉几只'+(result||p.tested?"　× 不能开炉":"")+'</div>';
    if(result){
        const best=salesRecord(p,bag);
        right+=inkNote("每种能烤的摆法，都能从这 "+samples.length+" 张留样里找到，或拿掉几只得到。拿掉只会少收。"+
            "所以「"+ticketCaption(best.winner)+"」的 "+best.value+" 枚就是"+blankTag(bag)+"的最高收入。","note-tape")+
            '<div class="stamp-ink">已证最优</div>';
    }else{
        right+=inkNote("这里只算"+blankTag(bag)+"。少卖一只，收入只会更低。还有摆法没被这些留样包括进去。","sepia");
    }
    if(s.whyCuts)right+=inkNote("炉里只有四个位置，派和卷各自都只可能有 0 到 4 只。在这 25 格里，去掉空盘和不够材料的格子，"+
      (bag?"再去掉交不齐船餐的格子，":"")+"剩下的就是能开炉的全部摆法。");
    right+=pencilButton("cuts-why",s.whyCuts?"折回去":"这小方格是怎么算的","book","rub");
    return spread(left,right);
}
function openCutSheet(s,p){
    const row=p.prints[s.selected];
    if(!row)return;
    s.cutting=true;s.whyCuts=false;s.removed=0;s.scroll=0;
    const kind=!!row[2],field=kind?"packedProof":"proved";
    if(trayCover(p,kind).complete&&!p[field]){
        p[field]=true;playCue("stamp",1.1);haptic("medium");
    }else playCue("fold",.803);
}
function changeCutSheet(id,s,p){
    if(id==="cuts-back"){s.cutting=false;s.scroll=0;playCue("fold",.66)}
    else if(id==="cuts-why")s.whyCuts=!s.whyCuts;
    else if(id==="other-print"){
        const a=p.prints;
        for(let i=1;i<a.length;i++){
            const k=(s.selected+i)%a.length;
            if(a[s.selected][2]===a[k][2]){s.selected=k;s.removed=0;break}
        }
        s.scroll=0;playCue("notepaper",.65);
    }else if(/^cut-[0-3]$/.test(id)){
        const i=Number(id.slice(-1)),piece=peelTicket(p.prints[s.selected],s.removed).rank[i];
        if(!piece||piece.wrapped)return;
        s.removed^=1<<i;
        playCue(piece.gone?"plump":"peep",.57);
    }else return;
    touchUp();
}

// If a WebView cannot start WebGL, the ordinary paper counter is an
// explicitly separate dry run of this morning only. Keep any real,
// potentially half-sold diary out of reach of these native buttons.
function paperOven(){
    const el=document.createElement("div");
    el.id="paper-bakery";
    const loose=rawBoard();
    let sold=false;
    function draw(){
        const b=countPan(loose,false);
        const trays=loose.map((piece,i)=>piece<0?"<i></i>":
            keyButton("take"+i,counterPastry(2-piece,i),"","sweet",
              (sold?"disabled ":"")+'aria-label="收起'+(i+1)+'号点心"')).join("");
        const goodsLine=boothMenu.map((recipe,i)=>keyButton("mix"+i,counterPastry(i,6+i)+
            '<div>'+goods[i]+' '+recipe[2]+' 枚<small>面团 1 · 杏 '+recipe[1]+'</small></div>',"","",
            !b.dough||b.fruit<recipe[1]||sold?"disabled":"")).join("");
        const result=b.total===lampPrice?"这盘筹够了十枚。散卖还能更多吗？":"灯款还差 "+(lampPrice-b.total)+" 枚。";
        const note=sold?result:"一捆柴，要筹十枚。散卖能到多少？";
        el.innerHTML='<section><div class="paper-crown"><b>'+icon("wheat")+'生日这天 · 试炉</b>'+
            '<button id="back-to-harbour" data-id="retry">重试小镇</button></div>'+
            '<div class="paper-stats"><b>'+icon("dough")+'面团 '+b.dough+'</b><b>'+icon("fruit")+'杏 '+b.fruit+
            '</b><b>'+icon("coin")+b.total+' 枚</b></div><div class="paper-rack">'+trays+'</div>'+
            '<div class="paper-hint" aria-live="polite">'+note+'</div><div class="paper-prices">'+goodsLine+
            '</div><div class="paper-nav">'+keyButton("again","重新摆","again")+
            keyButton("wrap",sold?"收摊了":"开炉","flame","",sold||!b.canFire?"disabled":"")+
            '</div><div class="paper-small">纸上试做散卖，不影响三维小镇的进度。</div></section>';
    }
    el.addEventListener("click",e=>{
        const btn=e.target.closest('button');if(!btn||btn.disabled)return;
        const id=btn.dataset.id;
        if(id==="retry"){repair(true);return}
        if(id==="again"){sold=false;loose.fill(-1)}
        else if(sold)return;
        else if(id==="wrap")sold=countPan(loose,false).canFire;
        else if(/^take[0-3]$/.test(id))loose[Number(id.slice(4))]=-1;
        else if(/^mix[01]$/.test(id)){
            const v=2-Number(id.slice(3)),k=loose.indexOf(-1);
            if(k!==-1&&v<=countPan(loose,false).fruit)loose[k]=v;
        }
        draw();
    });
    play.appendChild(el);draw();
}
