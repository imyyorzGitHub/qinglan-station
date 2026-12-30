// A folded chart. The painted roads, player and pencil route are projected
// from world data, so the page cannot disagree with the path the child takes.
function stopForPage(){
    stopWalking();
    village.speed=0;
    if(!village.air)remember();
    playCue("notepaper",.86);
}
function chart(){
    stopForPage();
    setStage("chart",{tab:book.home?1:0});
}
const pointName={
    bike:["自行车","bike"],
    home:["晚饭","home"],loft:["阁楼小火车","coin"],table:["烘焙案板","dough"],lin:["外婆","wheat"],
    tao:["陶叔的码头","boat"],bell:["屋檐风铃","bell"],counter:["售卖窗","pie"],oven:["砖炉","flame"],
    post:["小镇信箱","mail"],su:["阿穗的汽水","fruit"],pu:["试吃餐车","roll"],gu:["灯影剧场","star"],
    zhu:["阿珠","shell"],tree:["杏子林","fruit"],lift:["上升风","fly"],shell:["陶贝滩","shell"],
    lan:["妈妈","heart"],mill:["水磨","bag"],sluice:["引水木槽","wind"],yard:["小院","seed"],
    chimes:["航海八音盒","note"]
};
function atMap(x,z){return [200+x*8.74,200+z*8.74]}
function inkPair(x,z){return atMap(x,z).map(round).join(",")}
function mapArt(route,aim){
    const red="#e16d3b",blue="#215965",honey="#ffda86",milk="#fff2c5";
    let ink='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 420" fill="none" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true">';
    const path=(d,fill,stroke="none",width=1,more="")=>ink+='<path d="'+d+'" fill="'+fill+'" stroke="'+stroke+'" stroke-width="'+width+'" '+more+'/>';
    const dot=(x,y,d,fill,edge="none",width=1)=>ink+='<circle cx="'+x+'" cy="'+y+'" r="'+d+'" fill="'+fill+'" stroke="'+edge+'" stroke-width="'+width+'"/>';
    const group=(x,z,s=1,angle=0)=>ink+='<g transform="translate('+inkPair(x,z)+') rotate('+angle+') scale('+s+')">';
    const end=()=>ink+='</g>';
    const scribble=(x,z,label,size=13,c=blue)=>ink+='<text transform="translate('+inkPair(x,z)+')" fill="'+c+'" font-size="'+size+'" font-weight="600" font-family="Bell,serif" text-anchor="middle">'+label+'</text>';
    path("M0 0H400V420H0Z","#67bcbf");
    for(let j=0;j<9;j++)for(let i=0;i<5;i++){
        const x=6+i*84+28*sin(j*3.1+i),y=49*j+17+11*cos(i*4.3);
        path("M"+x+" "+y+"q7 6 14 0q7 6 14 0","none","#86d1ce",2);
    }
    const coastpath="M13 64Q13 25 51 17Q108 4 151 12Q193 17 258 12Q341 -1 365 37Q381 55 373 119Q368 158 380 184Q386 236 372 266Q362 299 320 300Q307 304 263 298T192 303Q170 297 136 303Q91 309 60 300Q26 295 21 254Q25 202 17 177Q31 130 13 64Z";
    path(coastpath,"#92c979","#8fd7cf",32);
    path(coastpath,"#9ccb79","#ecf5cd",19);
    path(coastpath,"#acd175","#fce2a2",14);
    path("M22 103Q44 54 103 77T221 52Q299 28 353 86L349 54Q337 18 291 20L60 22Q10 29 22 103","#789e61");
    path("M43 125Q16 95 11 68L14 55L41 90L74 101L70 145L95 175L91 187L66 169L55 126Z","#67bcbf","#ffeac1",3);
    for(const [x,z,a,b,w] of streets){
        path("M"+inkPair(x,z)+"L"+inkPair(a,b),"none","#fee6ae",w*12.36);
    }
    group(3.2,10.4);
    path("M-10 0H10V76H18V117H-18V76H-10Z","#aa7045","#845536",2);
    for(let i=0;i<15;i++)path("M-10 "+i*8+"h20","none","#e4a064",1.7);
    end();
    for(const [key,x,z,s] of groves.concat(orchard.map(q=>['Apricot',...q]))){
        group(x,z,s);
        dot(2,3,12,"#77ac64");
        path("M0 3v11","none","#915b39",3);
        const dark=key==="Golden"?"#dd953f":"#378461";
        dot(-5,-4,7,dark);dot(4,-4,8,dark);dot(-1,-10,8,key==="Golden"?"#ffd755":"#62ae66");
        if(key==="Apricot"){dot(-2,-12,3,honey);dot(-4,-4,3,honey);dot(4,-7,3,honey)}
        end();
    }
    for(const [key,x,z] of neighbours.concat([["Bread",-4.4,-3.9],["Mill",-16.3,-9.9],["Gu",13.46,2.408]])){
        group(x,z,key==="Bread"?1.43:1);
        const roof=key==="Coral"?"#df7043":key==="Fern"?"#468977":key==="Blue"?"#347695":red;
        path("M-15 -2H14V13H-15Z",milk,"#915f46",1.6);
        path("M-13 -16H13L18 -3H-17Z",roof,"#854f3b",1.9);
        path("M-12 -13H12","none",honey,2);
        path("M-4 13V4A4 4 0 0 1 4 4V13Z",blue);
        dot(-10,4,2.8,blue);dot(9,4,2.8,blue);
        if(key==="Mill"){dot(9,5,10,"#885639",milk);dot(9,5,6,"#b48359","#f3c884",2)}
        end();
    }
    group(6.56,-16.74,1.1,-13);
    path("M-7 2L-11 22H11L7 2Z",milk,"#81583c",2);
    dot(0,3,9,red,"#8e5137",1.5);
    for(let j=0;j<4;j++){
        ink+='<g transform="rotate('+(90*j+45)+')">';
        path("M0 0L1 -23H-5L-3 -6Z",milk,"#84603b",1.5);end();
    }
    dot(0,0,3,blue);end();
    group(18,7);
    path("M-5 0L-3 -21H4L6 0Z",milk,red,2);
    path("M0 -23v6M0 -12v6","none",red,7);dot(0,-24,4,honey,red,2);
    end();
    for(const [x,z] of lifts){
        group(x,z,.88);
        path("M-6 3C-14 -4 1 -12 6 -10C13 -5 9 4 -2 5Q-10 4 -4 -3T5 -6","none",milk,3);
        end();
    }
    group(14.531,18.984,1.19);
    dot(0,0,20,"none",milk);
    path("M0 -25L6 1L.5 22L-5 1Z",milk);
    path("M0 -25L6 1H-5Z",red);
    path("M0 0L-22 1L0 4L22 1Z",blue);
    dot(0,1,3,honey,blue);end();
    scribble(14.53,15.11,"北",14,milk);
    scribble(-11.8,18.01,"晴 岚 港",22,milk);
    path("M51 367q31 11 59 2t31 -3","none",milk,1.6);
    // A dotted line points to the real approach position, not a building centre.
    if(route.length)path('M'+inkPair(village.x,village.z)+route.map(p=>'L'+inkPair(p.x,p.z)).join(''),'none','#803535',4,'stroke-dasharray="2 7"');
    group(village.x,village.z,1,180-village.yaw/RAD);
    path("M0 -16L7 1H-7Z",red,milk,2);
    dot(0,0,9,"#e34b32",milk,3);dot(-1,0,3,milk);
    end();
    return ink+'</svg>';
}
function poi(id,x,z,label,active){
    const [cx,cy]=atMap(x,z);
    return keyButton('where-'+id,label,'','map-place'+(active?' selected':''),'style="left:'+(cx*.25)+'%;top:'+(cy/4.2)+'%"');
}
function chartEntries(s){
    const goal=job()[0];
    let list;
    if(s.tab===0)list=[goal,"lin","table","mill","sluice","oven","counter","tree","tao","bell","shell","zhu"];
    else if(s.tab===1)list=["loft","su","pu","gu","tao","chimes","post","lan","yard","home"];
    else list=["lift","shell","zhu","tao","bell","lin"];
    if(book.home&&book.expeditions.batch&&s.tab!==0)list.unshift("bike");
    return list.filter((v,i)=>list.indexOf(v)===i&&pointName[v]&&
        (v==="yard"||v==="bike"||v==="chimes"||missionSpot(allLocations(),v)));
}
function navigateTo(key){
    const found=missionSpot(allLocations(),key);
    if(village.air){toast("等落地了再出发吧","fly");return}
    if(key==="bike"&&book.home&&book.expeditions.batch){bikeMap();return}
    if(key==="chimes"&&book.home){curios();return}
    if(!found){toast("这一处今天已经逛过了","sun");return}
    if(!book.home&&["loft","su","gu","pu","post","lan","home"].indexOf(key)!==-1){
        toast("等船长回家，就可以串门啦","boat");return;
    }
    toVillage();
    followTo(found);
}
function chartHTML(s){
    const goal=job(),target=missionSpot(allLocations(),goal[0]);
    const path=target&&!village.air?routeTo(village,{x:target.tx,z:target.tz}):[];
    const tabs=keyButton("tab-0","面包房","wheat","folio-tab"+(s.tab===0?" chosen":""))+
        (book.home?keyButton("tab-1","串门","mail","folio-tab"+(s.tab===1?" chosen":"")):"")+
        keyButton("tab-2","散步","wind","folio-tab"+(s.tab===2?" chosen":""));
    const pins=[["mill",-15.75,-6.422,"水磨"],["pu",4.1,-10.91,"风车坡"],["tree",10.78,-.92,"杏林"],
        ["lin",-4.62,-.811,"面包房"],["su",11.61,5.2,"渡口"],["shell",-7.8,9.9,"陶贝滩"],["tao",3.3,17.495,"码头"]];
    const rows=chartEntries(s).map(v=>keyButton("where-"+v,v==="bike"?(onWheels()?"收起单车":"骑自行车"):v==="tao"&&book.home?"木头火车":pointName[v][0],pointName[v][1],"place-link"+(v===goal[0]?" chosen":""))).join('');
    const aim=keyButton("mapgoal",'<span><b>'+goal[1]+'</b><small>'+goal[2]+'</small></span>'+icon("go"),"pin","plot-goal");
    const places=pins.map(([id,x,z,label])=>{
        const handle=id==="mill"&&goal[0]==="sluice"?"sluice":id==="lin"&&["lin","counter","table","home","oven","bell"].indexOf(goal[0])>=0?goal[0]:id;
        const dz=abs(x-village.x)<3.37&&abs(z-village.z)<2.051?(z>village.z?2.28:-2.28):0;
        return poi(handle,x,z+dz,label,handle===goal[0]);
    }).join('');
    return '<div class="book-bg atlas-bg"><div class="page-inset">'+
        '<header class="folio-head">'+homeButton()+'<b>小镇海图</b>'+keyButton("diary","手记","book","small")+'</header>'+
        '<div class="chart-page"><div class="chart-face"><div class="chart-map" id="chart-map">'+mapArt(path)+places+'</div></div>'+
        '<div class="chart-port">'+aim+'<nav class="folio-tabs">'+tabs+'</nav><div data-scroll class="chart-scroll">'+
        rows+'</div></div></div></div></div>';
}
function fitMap(s){
    if(s.rev===uiVersion)return;
    const a=$("chart-map"),b=a.parentElement;
    const zoom=min(1.53,b.clientWidth/400,b.clientHeight/420);
    a.style.width=round(400*zoom)+"px";a.style.height=round(420*zoom)+"px";
    s.rev=uiVersion;
}
function chartTap(p){
    if(p.travel>20||p.button||village.air)return;
    const rect=fieldBox($('chart-map'));
    const x=400*(p.x-rect.left)/rect.width,z=420*(p.y-rect.top)/rect.height;
    if(x<0||z<0||x>400||z>420)return;
    const dest={x:(x-200)/8.74,z:(z-200)/8.74};
    if(coast(dest.x,dest.z)>.741&&!onDeck(dest.x,dest.z)){toast("海上只走船，要不要去码头？","boat");return}
    toVillage();
    targetWalk(dest,null,true);
    toast("带麦粒去这儿看看","pin");
}
routes.chart={
    still:true,frame(){},html:chartHTML,hud:fitMap,up:chartTap,
    action(id){
        if(id==="diary")diary();
        else if(id==="leave")stageExit();
        else if(id==="mapgoal")navigateTo(job()[0]);
        else if(id.startsWith("where-"))navigateTo(id.slice(6));
        else if(id.startsWith("tab-")){stage.tab=Number(id.slice(4));playCue("fold",.62);touchUp()}
    }
};


// The stove only accepts whole pastries. The tracing paper can slide
// between them so a child can see a binding edge, even with no symbols on.
function diary(tab=0){
    const station=stage.key;
    stopForPage();
    const [pie,roll]=split();
    setStage("diary",{tab,pie,roll,day:book.day,station,ink:0,free:false,
        expanded:false,spread:false,replay:false,swatches:null,position:0,scroll:0});
}
function leaveDiary(s){
    if(s.station==="bench")setStage("bench");
    else if(s.station==="chart")chart();
    else stageExit();
}
function tabRow(labels,selected,key="leaf-"){
    return '<nav class="folio-tabs">'+labels.map((label,i)=>keyButton(key+i,label,"","folio-tab"+(i===selected?" chosen":""))).join("")+'</nav>';
}
function pageShell(title,extra,body,nav="",cls=""){
    return '<div class="book-bg '+cls+'"><div class="page-inset">'+
      '<header class="folio-head">'+homeButton("合上")+'<b>'+title+'</b>'+extra+'</header>'+nav+
      '<section class="paper"><div class="spread" data-scroll id="spread">'+body+'</div></section></div></div>';
}
function linkRow(id,label,summary,art,extra=""){
    return keyButton(id,'<span class="link-name"><b>'+label+'</b><small>'+summary+'</small></span>'+icon('go'),art,"link-row "+extra);
}
function changeLeaf(s,tab){
    s.tab=tab;s.scroll=0;s.expanded=false;
    touchUp();playCue("fold",.757);haptic();
}
function redrawPage(s){
    const page=$("spread");
    if(page)s.scroll=page.scrollTop;
    touchUp();
}
function layPage(s){
    if(s.pageRev===uiVersion)return;
    const page=$("spread");
    if(page&&s.scroll)page.scrollTop=s.scroll;
    s.pageRev=uiVersion;
}
function dailyJournal(s){
    const goal=job();
    const here=book.home?"晴岚港的夏天":"等风铃响";
    const carrying=book.story<=2?book.story===2?"海盐包 · 送给陶叔":"外婆在等我":book.story===4?
        (book.hung?"屋檐下的铃响了 "+book.rings+" 次":"捧着新修好的铃舌"):book.phase===4?
        "一炉卖了 "+book.take+" 枚"+(book.home?"":" · 修铃还差 "+max(0,10-book.spare-book.coins)+" 枚"):
        book.phase===2||book.phase===3?"还剩 "+(book.tray.length-count(book.sold))+" 份点心":
        "面团 "+(book.flour?4-reserved():0)+" 份　杏子 "+(count(book.fruit)-reserved())+" 颗";
    const next=book.plan&&book.day===1?dinnerNote():book.home?book.day===1?"明天是野餐日。外婆说，带着甜卷出门的人会多起来。":
        "明天是"+fair(book.day+1)[0]+"。街边的木牌已经换了新价钱。":
        (book.story<3?"家门口的风铃响不起来了。等妈妈的船回来，她听不见怎么办？":
        book.story===4?"杏花往外，纸条往下。风一吹，能一直响到海的那一头吧。":
        "铜料一共十枚。要是卖点心的钱不够，就去海滩找阿珠埋的陶贝。");
    return '<div class="journal-letter"><p class="post-head">第 '+book.day+' 天　·　'+fair()[0]+icon(book.night?"star":"sun")+'</p>'+
        '<h2>'+here+'</h2><p>'+next+'</p><div class="post-sign">小满</div></div>'+
        '<div class="materials"><div>'+icon("bag")+carrying+'</div><div>'+icon("coin")+book.coins+" 枚　"+icon("shell")+book.spare+" 只</div></div>"+
        (s.station==="bench"?"":linkRow("journal-go",goal[1],goal[2],"pin","marked"))+
        linkRow("leaf-1","试一炉","拨一拨杏派和甜卷的数目，看看还剩什么","pie")+
        (book.home?linkRow("inbox","信箱","屋顶风信 "+count(book.letters)+" / 3　·　家书与旧相片","mail"):linkRow("inbox","屋顶的风信","找到白色的上升风，收集三封信　"+count(book.letters)+" / 3","mail"))+
        (book.home?linkRow("music-box","航海八音盒","转动发条，看看小镇又多了什么","note"):"")+
        linkRow("leaf-3","怎么玩","走路、跳伞、收货、存档","compass");
}
function planValues(s){
    const x=s.pie,y=s.roll;
    const [flour,fruit]=ingredients(book,s.day);
    const d=flour-x-y,f=fruit-2*x-y,value=incomeFor(s.day,x,y);
    return {d,f,value,valid:d>=0&&f>=0,whole:x%1===0&&y%1===0};
}
function trialPlan(s,x,y){
    const step=s.free?2:1;
    const a=clamp(round(step*x)/step,0,4),b=clamp(round(step*y)/step,0,6);
    if(a===s.pie&&b===s.roll)return;
    s.pie=a;s.roll=b;
    if(!s.free)haptic();
    playCue("peg",.474,.912+.058*a+.03*b);
    redrawPage(s);
}
function trialAtPointer(s,p){
    const a=p.plot;
    trialPlan(s,((p.x-a.left)/a.width*304-54)/51,(228-(p.y-a.top)/a.height*263)/33);
}
function trialArt(s,small=false){
    const [flour,fruit]=ingredients(book,s.day);
    const edge=fruit-flour;
    const X=x=>54+x*51,Y=y=>228-y*33;
    const p=pricing(0,s.day),q=pricing(1,s.day);
    const {value,valid}=planValues(s);
    const c=valid?"#bd5126":"#b42e29";
    let bg='<svg viewBox="0 0 304 263" class="trial-art" data-plot aria-label="试配方，横轴杏派，纵轴甜卷" stroke-linecap="round" stroke-linejoin="round">';
    const path=(d,color,w,fill="none",attrs="")=>bg+='<path fill="'+fill+'" d="'+d+'" stroke="'+color+'" stroke-width="'+w+'" '+attrs+'/>';
    const mark=(x,y,r,color,edge="none",w=1)=>bg+='<circle cx="'+X(x)+'" cy="'+Y(y)+'" r="'+r+'" fill="'+color+'" stroke="'+edge+'" stroke-width="'+w+'"/>';
    const label=(x,y,text,color="#435549",size=12)=>bg+='<text x="'+x+'" y="'+y+'" fill="'+color+'" text-anchor="middle" font-size="'+size+'" font-weight="600">'+text+'</text>';
    path("M54 228V"+Y(flour)+"L"+X(edge)+" "+Y(flour-edge)+"L"+X(fruit/2)+" 228Z","none",0,"#9ad6b0");
    for(let i=0;i<=6;i++){
        const x=X(i),y=Y(i);
        if(i<=4){
            path('M'+x+' 228V30','#d8c294',.81);
            label(x,247,i);
        }
        path('M54 '+y+'H258','#d8c294',.81);
        label(37,y+4,i);
    }
    label(54,15,"甜卷","#146463",14);
    label(284,234,"派","#146463",14);
    path("M54 27V228H268","#35574a",2);
    path("M54 "+Y(flour)+"L"+X(flour)+" 228","#0d7671",3.5);
    path("M54 "+Y(fruit)+"L"+X(fruit/2)+" 228","#da8730",3.5);
    const dy=Y(flour)-96;
    label(194,119+dy,"面团","#186c67",small?17:13);
    label(126,58+dy,"杏子","#985621",small?17:13);
    path("M165 "+(122+dy)+"l-24 28","#186c67",1.3);
    path("M106 "+(60+dy)+"l-23 8","#a2652e",1.3);
    const lo=max(0,(value-6*q)/p),hi=min(4,value/p);
    if(value>0)path("M"+X(lo)+" "+Y((value-p*lo)/q)+"L"+X(hi)+" "+Y((value-p*hi)/q),c,2,"none",'stroke-dasharray="3 4"');
    for(let x=0;x<=4;x++)for(let y=0;y<=6;y++){
        const ok=x+y<=flour&&2*x+y<=fruit;
        mark(x,y,ok?(small?7:4.4):2.5,ok?"#fffbde":"#c9b58d",ok?"#155447":"none",2);
    }
    mark(s.pie,s.roll,11,"#fff4ce",c,2.9);mark(s.pie,s.roll,small?8:5.4,c);
    return bg+'</svg>';
}
function leafToggle(id,text,active=false){
    return keyButton(id,text,"","leaf-toggle"+(active?" checked":""));
}
function knob(label,art,price,value,key){
    return '<div class="knob"><small>'+icon(art)+label+' · '+price+' 枚</small><div>'+
    roundButton(key+"-","minus","少一个"+label,"penny")+'<b>'+value+'</b>'+
    roundButton(key+"+","plus","多一个"+label,"penny")+'</div></div>';
}
function trialSpread(s){
    const {d,f,value,valid,whole}=planValues(s);
    const worth=valid?(whole?"试卖 ":"纸上 ")+value+" 枚":"原料不够";
    const countOf=(iconName,title,v)=>'<span class="'+(v<0?"debt":"")+'">'+icon(iconName)+title+(v<0?"缺 ":v===0?"用完":"余 ")+(v===0?"":abs(v))+'</span>';
    const forecast=round(mod(s.day-1,5));
    const hint=!valid?"绿色范围里的配方才做得出来。试着挪近一点。":
        !whole?"半只派可以画在纸上，烤炉只收整只。":
        d>0&&f>0?"还能再做一份，试试向上挪一格。":
        d>0?book.plan?"换掉一只派能再烤两只卷。先比比今天的价钱。":"面团还有剩。拿一只杏派，能不能换成两只甜卷？":
        f>0?"杏子还有剩。甜卷加一颗杏，就能改成派。":"两条线在这里相遇。面团和杏子都用完了。";
    const resize=leafToggle("paper",s.free?"半格试算":"整只试算",s.free);
    const lay=s.station==="bench"?leafToggle("use-plan","照着摆",true):"";
    const prev=roundButton("market-prev","back","上个行情","penny");
    const next=roundButton("market-next","go","下个行情","penny");
    return '<div class="trial">'+
      '<div class="trial-left"><div class="trial-head">'+prev+'<span>'+fair(s.day)[0]+'<small> '+(forecast+1)+' / 5</small></span>'+next+
        '<b class="'+(valid?"plus":"debt")+'">'+worth+'</b></div>'+
        trialArt(s)+'<div class="try-legend">'+icon("pin")+' 拖动红点试配方 · 虚线上的收入相同</div></div>'+
      '<div class="trial-right"><div class="bakers">'+knob("杏派","pie",pricing(0,s.day),s.pie,"pie")+knob("甜卷","roll",pricing(1,s.day),s.roll,"roll")+'</div>'+
      '<div class="remainder">'+countOf("dough","面团",d)+countOf("fruit","杏子",f)+'</div>'+
      '<p class="trial-tip">'+hint+'</p><div class="trial-controls">'+resize+leafToggle("read-math",s.expanded?"收起算式":"翻看算式")+lay+'</div>'+
      (s.expanded?explainRecipe(s):"")+'</div></div>';
}
function explainRecipe(s){
    const {d,f,value}=planValues(s);
    const p=pricing(0,s.day),q=pricing(1,s.day);
    const [flour,fruit]=ingredients(book,s.day);
    const done=book.memo.some(m=>samePantry(m[0],s.day));
    const solution=dayHigh(book,s.day);
    const plans=solution.plans;
    let extra=done?'<p>最高 '+solution.value+' 枚。能端出来的整盘有 '+plans.map(([i,j])=>i+' 派 '+j+' 卷').join('、')+'。</p>':"";
    if(done&&plans.length>1)extra+='<p>两端之间的整条边，收入相同。中间有能画出来却端不出来的点。</p>';
    if(done&&p===3&&q===2)extra+='<p>两条上限相加，正好是 3x + 2y ≤ 10。只要有一项原料剩下，就收不到第十枚。</p>';
    return '<div class="formula"><p>杏派 x，甜卷 y。每只点心都用一份面团，派用两颗杏，卷只用一颗。</p>'+
        '<b>面团　x + y = '+(flour-d)+'　上限 '+flour+'<br>杏子　2x + y = '+(fruit-f)+'　上限 '+fruit+'<br>营业额　'+p+'x + '+q+'y = '+value+'</b>'+
        '<p>绿色部分表示满足两条上限、数量非负的所有配方。白点表示整只点心。试着把虚线往外推到最后一个白点。</p>'+extra+'</div>';
}


function samePantry(a,b){
    return mod(a-b,5)===0&&pricing(0,a)===pricing(0,b)&&pricing(1,a)===pricing(1,b)&&reserved(book,a)===reserved(book,b);
}
function tillPage(s){
    const seals=atlas.fairs.map((v,i)=>'<span class="'+((book.stamps>>i)&1?"stamped":"")+'">'+icon("wheat")+'<small>'+(i===1&&book.plan?"早航/野餐":v[0])+'</small></span>').join('');
    const rows=book.memo.map(([day,a,b,take,high,heat],i)=>{
        const today=a*pricing(0)+b*pricing(1);
        const event=fair(day)[0];
        const cost=high-take;
        const same=samePantry(day,book.day);
        const fits=a+b<=4-reserved()&&2*a+b<=6-reserved();
        return linkRow("past-"+i,"第 "+day+" 天　"+event+"　"+take+" 枚",
            a+" 派 "+b+" 卷　"+(same?cost?"少收 "+cost+" 枚":"满印":fits?'今天值 '+today+' 枚':'今日余料不足'),
            cost?"pie":"star");
    }).join('');
    return (book.home?linkRow("blossoms","花蜜和绣花","一天收三勺蜜，给哪些客人？","seed"):"")+
        '<h3>五枚麦穗印</h3><div class="seal-book">'+seals+'</div>'+
        '<p class="note-p">一天只开一炉。把当天卖得最多的一盘烤出来，就能盖上麦穗印。陶贝另算。</p>'+
        '<div class="materials"><div>'+icon("coin")+'卖点心共收 '+book.score+' 枚</div>'+
        '<div>'+icon("star")+'集齐 '+count(book.stamps)+' / 5</div></div>'+
        (book.phase===4?"":'<p class="note-p">今天已收 '+book.take+' 枚　·　卖出 '+count(book.sold)+' 份</p>')+
        (rows?'<h3>外婆的花模</h3><p class="note-p">点一行重看当天的配方。案板边也能照着摆。这里收着最近三十天的小票。</p>'+rows:
            '<p class="note-p">第一张小票，会在最后一份点心卖出去时装进来。</p>');
}
function settingsPage(s){
    const save=storageHelp();
    const sel=(k,all,index)=>'<div class="preference">'+all.map((v,i)=>leafToggle(k+i,v,index===i)).join('')+'</div>';
    const detail=book.detail===1?"省电":book.detail===2?"精细":quality?"自动 · 精细":"自动 · 省电";
    const vib=supported(9500,"vibrateShort");
    return '<div class="storage-hint"><b id="save-state">'+saveLabel()+'</b>'+
      (daypass.home?ticketMark():port.store&&!loafSlot.practice?keyButton("save","记一笔","book","small"):"")+'<p id="save-line">'+escapeText(save)+'</p></div>'+
      '<h3>屏幕方向　<small>本次游玩</small></h3>'+
      '<div class="preference">'+leafToggle("screen-auto","跟随窗口",display.mode==="auto")+
      leafToggle("screen-portrait","竖屏",display.mode==="portrait")+
      leafToggle("screen-landscape","横屏",display.mode==="landscape")+'</div>'+
      (display.turn&&view.land?'<div class="preference">'+leafToggle("screen-left","顶端朝左",display.side===1)+
         leafToggle("screen-right","顶端朝右",display.side===-1)+'</div>':'')+
      '<h3>声音</h3>'+sel("volume-",["静音","轻声","自然"],!book.volume?0:book.volume===1?2:1)+
      '<h3>移动摇杆　<small>'+(townHasPad()?"左下角显示":"已隐藏")+'</small></h3>'+
      sel("stick-",["仅横屏","不显示","一直显示"],book.stickMode)+
      '<p class="note-p">轻点地面走过去，滑动画面看四周。想自己跑，就从左下角的摇杆推起，松手停步。</p>'+
      '<h3>画面　<small>'+detail+'</small></h3>'+sel("detail-",["自动","省电","精细"],book.detail)+
      '<div class="switch-book">'+leafToggle("calm","减弱动效",book.calm)+leafToggle("tips","路标提示",book.guide)+
      (vib?leafToggle("buzz","轻振反馈",book.haptics):"")+'</div>'+
      linkRow("meter","画面自检","查看帧间隔与触控响应","wind")+
      '<h3>带麦粒出门</h3>'+
      '<p class="note-p">点左上角的目标，小满会自己找路，再点一次停下。路上也能滑动看风景，双指捏合或张开调远近。点罗盘，镜头就回到身后。</p>'+
      '<p class="note-p">长按跳跃撑伞，拖动右下角的伞转向，轻点收伞。白色风圈能把你托上屋顶。想逛别处，打开海图点地名。</p>'+
      '<p class="note-p">案板上的点心可以拖动。轻点盘里的点心可以换配方。压花只改变模样，不会涨价。</p>'+
      '<p class="note-p">键盘也能用方向键或 WASD 走路，空格跳跃，E 互动。点下方可回到封面。</p>'+
      keyButton("j-cover","回到封面","bell","small")+
      (book.plan&&book.day>=2&&!loafSlot.practice?keyButton("j-retry","重玩第一炉","again","small")+
        '<p class="note-p">重玩不会改写店长进度。回到封面就能回来。</p>':"")+
      '<h3>关于晴岚港</h3><p class="note-p">风铃面包房 · 第一章。立体模型、角色动作和配音来自这座小镇的原作。手写标题使用马善政毛笔楷体（SIL OFL）。</p>';
}
function journalHTML(s){
    if(s.meter)return pageShell("画面自检",keyButton("meter-exit","设置","book","small"),readingSheet(),"","writing");
    const body=[dailyJournal,trialSpread,tillPage,settingsPage][s.tab](s);
    const more=s.station==="bench"?keyButton("leave","案板","dough","small"):keyButton("chart","海图","map","small");
    return pageShell("店长手记",more,body,tabRow(["今天","配方","小票","设置"],s.tab),"writing");
}
function layTrial(s){
    const {whole,valid}=planValues(s);
    if(!whole||!valid||!(s.pie+s.roll)){
        toast(!valid?"原料还不够":!whole?"烤炉只收整只点心":"先放些点心吧","bag");
        return;
    }
    if(s.station!=="bench"||book.phase!==0||!book.knead||!book.flour||book.fruit!==63)return;
    const former=keepTray();
    const mode=s.day;
    book.tray=Array(s.pie).fill(0).concat(Array(s.roll).fill(1));
    book.trim=book.tray.map(()=>0);
    setStage("bench");
    applyTray(stage,former,book.tray.length-1,"fill");
    toast((mod(mode-book.day,5)===0?"按图摆好":"按今天的标价")+" · 预计 "+balance().amount+" 枚","pie");
}
function changeSettings(id,s){
    if(id==="calm"){
        book.calm=!book.calm;
        document.documentElement.classList.toggle("still",book.calm);
    }else if(/^stick-[012]$/.test(id))book.stickMode=Number(id.slice(-1));
    else if(id==="tips")book.guide=!book.guide;
    else if(id==="buzz"){book.haptics=!book.haptics;haptic()}
    else if(id.startsWith("volume-")){
        setAudioVolume([0,.41,1][Number(id.slice(7))]);
        if(book.volume)playCue("tinkle",.68);
    }else if(id.startsWith("detail-")){
        const n=Number(id.slice(7));
        book.detail=n;
        quality=n===1?0:1;
        if(gfx)gfx.low=!quality;
        sampling.bad=0;sampling.thin=false;resize();
    }else if(id==="save"){remember();syncIcon()}
    else if(id==="j-retry"){anotherLoaf();return}
    else if(id==="j-cover"){
        remember();visitCover();return;
    }else return;
    checkpoint();
    redrawPage(s);
}
function journalAction(id){
    const s=stage;
    if(s.meter){
        if(id==="meter-clear"){clearWindow();haptic()}
        else if(id==="leave"||id==="meter-exit"){s.meter=false;s.scroll=s.bookmark}
        else return;
        playCue("fold",.57);touchUp();return;
    }
    if(id==="meter"&&s.tab===3){
        s.bookmark=$("spread").scrollTop;s.scroll=0;s.meter=true;
        playCue("fold",.72);touchUp();return;
    }
    if(id==="leave"){leaveDiary(s);return}
    if(id==="chart"){chart();return}
    if(id==="journal-go"){navigateTo(job()[0]);return}
    if(id==="inbox"){mailbag();return}
    if(id==="blossoms"){planEmbroidery("diary",s.tab);return}
    if(id==="music-box"){curios();return}
    if(id.startsWith("leaf-")){changeLeaf(s,Number(id.slice(5)));return}
    if(id.startsWith("past-")){
        const row=book.memo[Number(id.slice(5))];
        if(!row)return;
        s.day=row[0];s.pie=row[1];s.roll=row[2];s.free=false;
        changeLeaf(s,1);return;
    }
    if(s.tab===3){changeSettings(id,s);return}
    if(s.tab!==1)return;
    if(id.startsWith("market-")){
        s.day=5*floor((s.day-1)/5)+mod(s.day-1+(id==="market-next"?1:-1),5)+1;
        playCue("pencil",.62);redrawPage(s);return;
    }
    if(id==="use-plan"){layTrial(s);return}
    if(id==="read-math"){
        s.expanded=!s.expanded;
        redrawPage(s);
        if(s.expanded)s.scroll=7777;
        else s.scroll=0;
        return;
    }
    if(id==="paper"){
        s.free=!s.free;
        if(!s.free)trialPlan(s,round(s.pie),round(s.roll));
        redrawPage(s);return;
    }
    const step=(s.free?.5:1)*(id.endsWith("+")?1:-1);
    if(id.startsWith("pie"))trialPlan(s,s.pie+step,s.roll);
    if(id.startsWith("roll"))trialPlan(s,s.pie,s.roll+step);
}
routes.diary={
    html:journalHTML,still:true,frame(){},hud:layPage,action:journalAction,
    down(p){
        const el=document.querySelector(".trial-art");
        if(p.button||!el)return;
        const a=fieldBox(el);
        if(p.x<a.left||p.x>a.right||p.y<a.top||p.y>a.bottom)return;
        p.plot=a;
        trialAtPointer(stage,p);
    },
    move(p){if(p.plot)trialAtPointer(stage,p)}
};


// A letter can be reread. The memory uses the live rig and never rewinds
// a sale, the flower count or tomorrow's market.
const postLetters=[
    ["妈妈","一行很小的字","稿纸背面画着一条虚线，从外海一直通到家门口。","小满，船再大，在海图上也只是一点。可我一眼就能找见我们家。你把纸花折得那么小，正好压在那一点上。"],
    ["外婆","给接班的小老板","我在橱柜底下找到了一件小围裙。","你头一回做面包，把三只派一层层摞起来，说要给麦粒造一座小楼。麦粒住了半天，啃掉了二楼。"],
    ["妈妈","归航的船","信封里粘着几粒细砂。","靠岸那会儿，每次我都把手放在汽笛边上，想第一个叫你。可是还没碰到绳子，就先听见你了。"],
    ["阿浦","杏花邮戳","印得有点歪，像是骑车时盖的。","今天给你送了一封信。是昨天的我写的。我想明天也给你送一封，这样，我每天就都有理由去闻面包香了。"],
    ["小满","借风的伞","字迹看起来有点眼熟。","等我能一口气从风车飞到码头，就把这封信给未来的我看。屋顶一片一片，像刚出炉的酥皮。未来的我，你飞到了吗？"],
    ["阿浦","小满店长","封口处贴了一枚杏花邮戳。","我把你新立的信箱画到投递图上了。从前跑过这里总爱往面包房里望，这回有正经理由停下啦。"],
    ["顾先生","花旁边的长椅","信纸上落了一笔蓝色的颜料。","我在你摆的长椅上坐了一会儿。原先只想画棵树，画着画着，连边上那盆花也舍不得漏掉。速写簿还剩半页，给你留着。"],
    ["妈妈","海边的茶桌","纸边有一个圆圆的茶渍。","有一年我也像你这么高。外婆看我够不着桌子，就在矮凳上缝了蓝垫子。垫子底下还绣着我歪歪扭扭的名字。下回出海前，再来喝茶吧。"]
];
function mailbag(){
    stopForPage();
    setStage("mail",{from:stage.key,read:-1,scroll:0});
}
function postEnabled(i){
    return i<2?book.home:i<5?!!(book.letters&(1<<(i-2))):noted(["postman","painted-bench","shared-tea"][i-5]);
}
function mailHTML(s){
    let body;
    if(s.read>=0){
        const [who,title,flavor,story]=postLetters[s.read];
        body='<div class="journal-letter"><p class="post-head">'+icon("mail")+'晴岚邮便 · 亲启</p>'+
            '<h2>'+title+'</h2><p>'+story+'</p><div class="post-sign">'+who+'</div></div>'+
            '<p class="note-p">'+flavor+'</p>'+leafToggle("again-mail","把信折起来",true);
    }else{
        body=(book.home?linkRow("portrait","第一张合照","翻到团聚那天。也可以点一下大家打招呼。","heart","marked"):"")+
            '<h3>收到的信</h3>'+postLetters.map((l,i)=>postEnabled(i)?linkRow("mail-"+i,l[1],"寄信人　"+l[0],"mail"):"").join("")+
            '<h3>屋顶上的风信　'+count(book.letters)+" / 3</h3>"+
            '<p class="note-p">站进白色风圈，长按跳跃撑伞。两封在面包房顶上，还有一封藏在风车坡。</p>'+
            linkRow("find-wind","去找上升风","落地之后，随时都能再飞。","fly")+
            (book.home?linkRow("to-plot","海边小院","试着放邮筒，在长椅边种花，或请妈妈喝茶。","seed"):"");
    }
    return pageShell("小镇信箱",meter(postLetters.filter((v,i)=>postEnabled(i)).length+" 封","mail"),body,"","writing");
}
routes.mail={
    still:true,frame(){},html:mailHTML,hud:layPage,
    action(id){
        const s=stage;
        if(id.startsWith("mail-")){
            const k=+id.slice(5);
            if(postEnabled(k)){s.read=k;s.scroll=0;playCue("letter",1.);touchUp()}
        }else if(id==="leave"||id==="again-mail"){
            if(s.read!==-1){s.read=-1;touchUp();playCue("fold",.96)}
            else if(s.from==="diary")diary();
            else if(s.from==="yard")setStage("yard",{select:-1});
            else stageExit();
        }else if(id==="find-wind")navigateTo("lift");
        else if(id==="to-plot")navigateTo("yard");
        else if(id==="portrait")setStage("memory");
    }
};
routes.memory={
    frame:familyFrame,enter(s){s.first=true;cue("coda","harbor",.283)},
    html(){return hudTitle("那天傍晚")+promptTray("夏天的第一天 · 晴岚港",action("leave","收好相片","mail"))},
    up(p){routes.supper.up(p)},
    leave(){tintCurtain(0)},
    action(id){if(id==="leave"){homeTune();mailbag()}}
};
function curios(){
    if(!book.home)return;
    stopForPage();
    setStage("musicbox");
}
const sights=["阁楼火车","试吃餐车","汽水铺","灯影剧场"];
const directions=["loft","pu","su","gu"];
function marks(){
    const x=book.expeditions;
    return [count(x.tickets||0),Array.isArray(x.members)?x.members.filter(v=>v>0).length:0,
        Array.isArray(x.cellar)?x.cellar.length:0,x.shows||0];
}
function musicHTML(s){
    const n=s.current,earned=marks(),total=[5,6,7,8];
    return hudTitle("航海八音盒",roundButton("crank",s.play?"note":"again",s.play?"收住发条":"转动发条"))+
        '<div class="toy-sub">'+(s.play?"左右拖动看小镇 · 点模型靠近":"向右拖动发条，或点右上角")+'</div>'+
        '<section class="task-foot"><div class="task-hint">'+["小火车票","乘过车的街坊","船上的汽水","亮起的灯"][n]+"　"+earned[n]+" / "+total[n]+'</div>'+
        '<div class="task-actions">'+roundButton("toy-prev","back","上一站")+
        action("go-there","去"+sights[n],["coin","roll","fruit","star"][n],"gold")+
        roundButton("toy-next","go","下一站")+'</div></section>';
}
function toyFrame(r,t,dt,s){
    const w=book.expeditions,values=marks();
    const good=[values[0]>0,values[1]>0,values[2]===7,values[3]===8];
    const complete=good.every(Boolean);
    const track=mixer.loops[0];
    const playing=s.play&&!mixer.muted;
    if(playing)s.clock+=dt;
    const position=playing&&track&&track.name==="porcelain"&&track.audio&&!track.audio.paused?
        track.audio.currentTime:s.clock;
    const time=mod(position,28.16),turn=time*TAU/28.16;
    const beat=turn*8;
    const slot=centreScreen(107,126,.5,.516);
    s.angle=angleTo(s.angle,s.goal,book.calm?1:follow(7.616,dt));
    s.zoom=lerp(s.zoom,s.want?1:0,book.calm?1:follow(8.5,dt));
    const u=s.zoom,px=min(slot.width/.963,slot.height/.794)*(1+.83*u);
    const basisAngle=s.angle+.058*sin(beat*.107);
    frameAt(.169*sin(s.angle)*u,.212+.016*u,.169*cos(s.angle)*u,basisAngle,.433+.106*u,1.569,px,slot);
    r.start(t,.106,.023);
    r.wind[3]=1;
    r.backdrop();
    r.prop("Loft",trs(-.463,-.951,.218,.336,.906),[.844,.767,.695,0]);
    r.gl.disable(r.gl.CULL_FACE);
    const toy=(name,base,local)=>r.prop("Toy"+name,local?product(base,local):base,STYLE,"lacquer");
    const top=trs(0,.099,0),turns=good[0]?turn:0;
    toy("Foot",trs());toy("Chart",trs());toy("Table",top);toy("Stairs",trs(0,.14755,0));
    const manor=trs(0,.1948,0,-.439);
    toy("Bakery",manor);
    toy("Baker",manor,trs(.03567,.00027,.08773,.87+.49*sin(beat*.727)));
    toy("Captain",manor,trs(.07731,.00023,.06731,-1.38,1,0,.093*sin(beat*.727)));
    toy("Chime",manor,trs(-.0381,.1903,.01126,0,1,0,.447*sin(beat*1.75)));
    const first=book.first||[],a=first[0]||0,b=first[1]||0;
    for(let i=0;i<a+b;i++)toy(i<a?"Loaf0":"Loaf1",manor,trs(.01719+(i-1.5)*.01963,.04346,.05596));
    const arm=.917;
    toy("Key",trs(sin(arm)*.439,.05663,cos(arm)*.439,arm,1,0,turn*4+s.crank));
    if(abs(wrapAngle(s.angle))<1.443){
        toy("Barrel",trs(0,.0949,.3899,0,1,turn));
        if(!r.low){
            const strikes=new Float32Array(18);
            for(const [ms,id] of atlas.pins){
                const age=time-.001*ms;
                if(age<-.112)break;
                if(age<.241)strikes[id]=age<0?.069*ramp(-.111,0,age):.069*Math.exp(-age*17.96)*cos(61*age);
            }
            for(let j=0;j<18;j++)toy("Tine",trs(.01025*(j-8.5),.123,.4598,0,1,strikes[j]));
        }
        for(const i of [-1,1]){
            toy("Cog16",trs(.1459*i,.1037,.3753,turn*4));
            toy("Cog11",trs(.1532*i,.1037,.4112,-turn*64/11));
        }
    }
    for(let j=0;j<4;j++){
        const station=trs(0,.099,0,j*TAU/4);
        const props=product(station,trs(0,.0377,.20277));
        toy(["Station","Trestle","Kiosk","Theatre"][j],props);
        if(good[j])toy("Rosette",station,trs(0,.022,.35481));
        if(j===0){
            for(let i=0;i<5;i++)if(w.tickets&(1<<i))toy("Market",props,trs(-.03932+i*.02133,.01154,.0531));
        }else if(j===1){
            const k=good[1]?turn:0;
            const tram=product(props,trs(-.03912*cos(k*3),.05921,-.00757));
            toy("Tram",tram);
            toy("Petals",tram,trs(0,.0887,.0051,0,1,0,-k*11));
            for(let i=0;i<6;i++)if(w.members&&w.members[i])toy("Rider"+i,tram,trs((i%3-1)*.022,.024,i<3?.0093:-.0091,i<3?0:Math.PI));
        }else if(j===2){
            for(let i=0;i<values[2];i++)toy("Bottle"+i,props,trs((i-3)*.02134-.01724,.03121+.01264*pow(max(0,sin(beat-.94*i)),6),.04766,0,1,0,.071*sin(beat*2-.91*i)));
        }else{
            const k=values[3]?turn:0;
            toy("Whale",props,trs(.016-.0252*sin(k*2),.04973+.02127*sin(k*6-1.232),.0298,0,1,0,-.253*cos(k*6-1.232)));
            for(let i=0;i<min(values[3],8);i++){
                const a=-1.266+2.532*i/7;
                toy("Lamp",props,trs(.09384*sin(a),.01879+.10681*cos(a),-.01391));
            }
        }
    }
    for(let i=0;i<3;i++){
        const a=turns-1.323-.204*i;
        const car=trs(sin(a)*.32594,.13231,cos(a)*.32594,a);
        toy(i?"Carriage":"Engine",car);
        for(const d of [-1,1])toy("Wheels",car,trs((i?.01361:.0192)*d,0,0,0,1,0,-turns*45.55));
    }
    if(complete){
        const a=turn-.123,sea=trs(sin(a)*.3871,.1498,cos(a)*.3871,a);
        toy("Foam",sea);toy("Swallow",sea,trs(0,.001+.00236*sin(turn*19),0,0,1,0,.056*sin(turn*19-.84)));
    }
    if(!r.low&&playing)for(let j=0;j<5;j++){
        const f=mod(time*.39+j/5,1),size=.061+1.364*ramp(0,.184,f)*(1-ramp(.657,1,f));
        toy("Steam",manor,trs(.05497-.067*f*f,.16479+.11*f,-.01465+.014*sin(11*f+turn*4)*f,0,size));
    }
    r.gl.enable(r.gl.CULL_FACE);
}


function nextToy(s,offset){
    s.current=mod(s.current+offset,4);
    s.goal=angleTo(s.angle,s.current*TAU/4,1);
    playCue("cog2",.7);touchUp();
}
function turnKey(s){
    s.play=!s.play;
    const audio=mixer.loops[0];
    cue(s.play?"porcelain":"","harbor",.382);
    if(!s.play&&audio&&audio.name==="porcelain")s.clock=audio.audio.currentTime;
    playCue("cog1",.915);haptic();touchUp();
}
routes.musicbox={
    enter(s){
        Object.assign(s,{current:0,play:true,angle:-.4,goal:0,zoom:0,clock:0,crank:0});
        playCue("cog2",.819);cue("porcelain","harbor",.382);
    },
    frame:toyFrame,html:musicHTML,
    down(p){if(!p.button)p.crank=!stage.play},
    move(p){
        if(p.button)return;
        const s=stage;
        if(p.crank){
            s.crank+=(p.x-p.px)*.062;
            if(p.travel>42&&!s.play)turnKey(s);
        }else{
            s.goal-=(p.x-p.px)*.0097;
            s.angle=s.goal;
        }
    },
    up(p){
        if(p.button)return;
        const s=stage;
        if(p.travel<12){s.want=!s.want;playCue("peep",.29)}
        else if(!p.crank){
            s.current=mod(round(s.goal/(TAU/4)),4);touchUp();
        }
    },
    leave:homeTune,
    action(id){
        if(id==="leave")chart();
        if(id==="crank")turnKey(stage);
        if(id==="toy-prev"||id==="toy-next")nextToy(stage,id==="toy-next"?1:-1);
        if(id==="go-there")navigateTo(directions[stage.current]);
    }
};
