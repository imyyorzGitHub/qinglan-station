// The stovetop, the bag and the till all read the same four pieces.
// Points are projected into the rotated game field, never the host axes.
function safeFrame(){
    return {w:view.w-view.left-view.right,h:view.h-view.top-view.bottom,l:view.left,t:view.top};
}
function areaCSS(x,y,w,h){
    return 'left:'+round(x)+'px;top:'+round(y)+'px;width:'+round(w)+'px;height:'+round(h)+'px';
}
function counterLayout(){
    const {w,h,l,t}=safeFrame();
    const little=w>h*1.13&&w>=355&&w<476&&h<=317;
    const wide=w>h*1.13&&(w>=476||little);
    const bar=h<351?45:53;
    const side=little?min(201,round(w*.469)):wide?clamp(round(w*.347),218,323):0;
    const foot=wide?0:clamp(round(h*.263),h<494?148:182,244);
    const scene={x:l+(w-side)/2,y:t+(h-foot+bar)/2,width:w-side,height:h-foot-bar};
    const card=wide?areaCSS(l+w-side,t+7,side-9,h-14):areaCSS(l+(w-min(w,624))/2+9,t+h-foot,min(w,624)-18,foot-8);
    const row=areaCSS(l+8,t+5,w-side-16,bar-5);
    const across=scene.width/scene.height>1.19;
    return {wide,bar,side,foot,scene,card,row,across,
        kind:(wide?"drawside":"drawfoot")+(little?" little-desk":"")+(scene.width<251?" icon-bar":"")+(w<372||h<356?" folded":"")+(h<494&&!wide||wide&&h<335?" shortcard":"")};
}
function openBoard(selected=-1){
    if(book.story!==3||book.phase)return;
    stopWalking();hideToast();
    book.dawn.desk=true;
    if(stage.key==="town")remember();else checkpoint();
    setStage("workbench",{focus:selected});
}
function panName(i,k){
    return "第"+(i+1)+"格　"+(k===-1?"空位":k===0?"面团":k===1?"甜卷":"杏派");
}
function recipePair(){
    const price=(id,name,fruit,coin)=>'<div>'+icon(id)+'<b>'+name+'</b><small>1 面 · '+fruit+' 杏</small><strong>'+coin+icon("coin")+'</strong></div>';
    return '<div class="recipe-pair">'+price("pie","杏派",2,3)+price("roll","甜卷",1,2)+'</div>';
}
function deskNotice(){
    const p=book.dawn;
    return dayBox("窗边的留言",'<article class="mail-sheet"><b>灯泡 · 11 枚</b><p>雾里没有引航灯，船得在外湾过夜。收摊来结账。——陶叔</p></article>'+
        '<article class="mail-sheet sea-note"><b>栈桥来信</b><p>「第一次带徒弟们出海。谁家愿意做船餐呀？我在蓝旗底下。——阿浦」</p></article>'+
        '<p class="minor">守灯公约　按黑板价卖到最高仍差一枚，凭账可从港里支一枚。船餐另计，不能动用公款。</p>',
        shoreButton("leave","折好","mail","light")+(p.heard===2?shoreButton("offer","船餐订条","bag","jade"):shoreButton("look-map","小镇地图","map","jade")),416);
}
function boardHelp(){
    return dayBox("案板上的手势",'<div class="hand-swatch">'+
        '<p>'+icon("dough")+'拖面团到空圆纸，或直接点圆纸。</p>'+
        '<p>'+icon("fruit")+'把杏子放在面上。也能先点选一格，再点杏子。</p>'+
        '<p>'+icon("again")+'再点选中的点心退一颗杏。面团再点一次就收起。拖回原盘也行。</p>'+
        '<p>'+icon("book")+'记下一盘，能在手账里重新试摆。</p></div>'+
        '<p class="minor">点火前都可以改，出门时桌上的东西会留着。</p>',shoreButton("leave","收好","yes","jade"));
}
function dayReceipt(b){
    const loose=b.y-(b.ready?3:0),a=[];
    if(b.ready)a.push('<span>'+icon("bag")+'船餐 8</span>');
    if(b.x)a.push('<span>'+icon("pie")+b.x+' × 3</span>');
    if(loose)a.push('<span>'+icon("roll")+loose+' × 2</span>');
    return '<div class="money-line">'+a.join('<i>＋</i>')+'<strong>＝'+b.total+icon("coin")+'</strong></div>';
}
function lampForecast(b,p){
    if(b.total===lampPrice)return "灯款齐了。今夜，你能上塔引航。";
    if(!p.order&&b.total===lampPrice-1){
        if(p.proved)return "街坊的生意已经做到顶了。凭这本账，港里再出一枚。";
        return "还差一枚。按守灯公约，若能证明散卖再也赚不到更多，港里补这一枚。";
    }
    return "还差 "+(lampPrice-b.total)+" 枚。"+(p.order?"船餐不能用公款。":"")+"灯不亮，今晚的船只能停在外湾。";
}
function lastLog(s,b){
    return dayBox("炉边 · 一捆柴",dayReceipt(b)+
        '<p>'+(b.ready?'阿浦的蓝布包里装三只甜卷。':'点心都在店里散卖。')+(b.dough||b.fruit?'今天还余 '+b.dough+' 团面、'+b.fruit+' 颗杏。':'')+'</p>'+
        '<p class="minor">点火后不能改盘，也接不了新单了。</p>'+dayStatus()+
        '<p class="fate-line">'+lampForecast(b,book.dawn)+'</p>'+previousSlip(book.dawn,b.total),
        shoreButton("leave","再想想","back","light")+shoreButton("burn","点火","flame","brick")+
        (book.dawn.last.length?shoreButton("fast-burn","直接结账","","jade"):""),448,"fire-decision");
}
function kitchenModal(s){
    const b=balanceDay();
    if(s.popup==="tips")return boardHelp();
    if(s.popup==="post")return deskNotice();
    if(s.popup==="ship")return dockOrder(true);
    if(s.popup==="fire")return lastLog(s,b);
    return "";
}
function deskPieces(slots,b){
    const bin=(id,label,art,n)=>keyButton(id,'<span>'+icon(art)+label+' '+n+'</span>',"","bench-bin fixed-point",'id="'+id+'" aria-label="'+label+'，余 '+n+'"');
    let html=bin("dough-bin","面","dough",b.dough)+bin("apricot-bin","杏","fruit",b.fruit);
    html+=slots.map((k,i)=>keyButton("spot-"+i,"","","bench-space fixed-point",'id="spot-'+i+'" aria-label="'+panName(i,k)+'"')).join("");
    html+=keyButton("notes","","","bench-space fixed-point",'id="slide-beads" aria-label="算盘与手账"');
    html+=keyButton("press-tool","","","bench-space fixed-point",'id="press-tool" aria-label="拿起印章留样"');
    return '<div class="pickup-zones">'+html+'</div>';
}
function boardLine(s,b){
    const p=book.dawn;
    if(s.note)return s.note;
    if(p.order&&b.y<3)return '船餐　'+min(b.y,3)+' / 3 甜卷　·　整包 8 枚';
    if(!p.last.length&&!b.raw&&b.total===lampPrice)return '灯钱齐了　·　还能留一颗杏';
    if(p.last.length&&!b.raw){
        const was=quayPrice(...p.last),diff=b.total-was;
        const verdict=b.total===lampPrice?'灯钱齐了':b.total===10&&!p.order?(p.proved?'公约能补齐':'还差 1 枚'):'还差 '+(lampPrice-b.total)+' 枚';
        return (diff?'比上回'+(diff>0?'多 ':'少 ')+abs(diff)+' 枚':'上回 '+was+' 枚')+'　·　'+verdict;
    }
    if(!b.raw&&b.total===10){
        if(p.order)return '还差 1 枚　·　整包以外照常卖';
        return p.proved?'守灯公约可补 1 枚':'还差 1 枚　·　能再多卖一点吗？';
    }
    if(!p.history.length&&b.dough===4)return '点或拖动面团和杏子';
    if(b.raw)return '裸面团 '+b.raw+' 份　·　未计入';
    if(s.focus>=0)return panName(s.focus,p.board[s.focus])+'　再点取回';
    return '炉火未点　·　随时能改';
}
function boardHtml(s){
    if(s.popup)return kitchenModal(s);
    const p=book.dawn,b=balanceDay(),v=counterLayout();
    const note=p.heard===2;
    const stamp=!!(b.x+b.y&&!b.raw);
    return '<div class="board-day '+v.kind+(v.scene.width<366?' thin-bar':'')+'">'+
     '<div class="bench-top" style="'+v.row+'">'+
       shoreButton("street","出门","wind","teal")+
       shoreButton("post",v.scene.width<306?"灯 11":v.scene.width<398?"灯泡 11 枚":"灯泡 11 枚 · 留言",
            "mail","ivory quote",'aria-label="窗边的留言，灯泡十一枚，守灯公约"')+
       '<i></i>'+shoreIcon("tips","手势说明","handhelp")+rotateButton()+'</div>'+
     deskPieces(p.board,b)+
     '<section class="day-card" style="'+v.card+'">'+
       '<div class="bench-sum"><span>'+(p.order&&b.ready?'含船餐':p.order?'散卖价':'预计')+'</span><strong>'+b.total+'<small> 枚</small></strong>'+
       '<div>'+icon("pie")+b.x+'　'+icon("roll")+b.y+'</div>'+
       (note?shoreButton("offer",p.order?"订条":"询单","bag",p.order?"jade":"light"):"")+'</div>'+
       '<div class="desk-caption" id="work-caption">'+boardLine(s,b)+'</div>'+
       recipePair()+
       '<div class="bench-tools">'+shoreIcon("undo","撤回一步","again","light-dot")+
         shoreButton("stamp",p.prints.length?"留样":"记下","note","light"+(stamp?"":" faint"))+
         shoreButton("notes","手账","book","jade")+
         shoreButton("fire","开炉","flame","brick"+(b.canFire?"":" faint"))+
       '</div></section></div>';
}
function trayChange(s,text){
    s.note=text;s.when=s.age;
    setText("work-caption",text);
}
function useOven(s){
    const b=balanceDay();
    if(!b.canFire){
        if(b.raw)trayChange(s,"还有没包馅的面团，不能卖。");
        else if(book.dawn.order&&b.y<3)trayChange(s,"订条上有三只甜卷。这盘交不齐。");
        else trayChange(s,"烤盘里没放点心。");
        playCue("tap_shell",.54);
        return;
    }
    s.popup="fire";playCue("fold",.83);touchUp();
}
function stampPan(s){
    const b=balanceDay();
    if(!b.x&&!b.y||b.raw){trayChange(s,"等这盘有了成形的点心再盖章。");return}
    if(!imprint(b.x,b.y,b.ready))return;
    s.stamp=s.age;s.focus=-1;
    playCue("stamp",1.1);haptic();
    trayChange(s,'手账里记下了 '+b.x+' 派 '+b.y+' 卷　'+(b.ready?"船餐":"散卖")+b.total+' 枚');
    keepToday();
}
function undoPan(s){
    const p=book.dawn;
    if(p.history.length)turnPan(s,p.history.pop(),-1,"fold",false);
    else trayChange(s,"已经是最初的样子了。");
}
function pressBench(id){
    const s=stage;
    if(s.popup){
        if(id==="leave"){s.popup="";touchUp();return}
        if(id==="offer"){s.popup="ship";touchUp();return}
        if(id==="look-map"){setStage("birdview",{fromTable:true});return}
        if(s.popup==="fire"&&(id==="burn"||id==="fast-burn")){
            const zip=id==="fast-burn"&&book.dawn.last.length>0;
            if(zip)replayTrade();else lightOnce();
            return;
        }
        if(s.popup==="ship")changeOrder(id,()=>{s.popup="";s.note="";touchUp()});
        return;
    }
    if(id==="undo"){undoPan(s);return}
    if(id==="stamp"||id==="press-tool"){stampPan(s);return}
    if(id==="notes"){showNotes("prints","workbench");return}
    if(id==="fire"){useOven(s);return}
    if(id==="street"||id==="leave"){restOnSteps();return}
    if(id==="post"||id==="offer"||id==="tips"){
        s.popup=id==="offer"?"ship":id;playCue("notepaper",.77);keepToday();return;
    }
    if(id==="dough-bin"||id==="apricot-bin"||/^spot-[0-3]$/.test(id))useHands(id,id,false);
}
function selectedOrb(s,i){
    s.focus=i;s.note="";playCue("plump",.55);touchUp();
}
function useHands(from,to,drag){
    const s=stage,p=book.dawn,b=balanceDay(),slots=p.board.slice();
    const src=from.indexOf("spot-")===0?Number(from.slice(5)):-1;
    let i=to.indexOf("spot-")===0?Number(to.slice(5)):-1;
    const fail=text=>{trayChange(s,text);playCue("tap_shell",.53,.896)};
    if(from==="dough-bin"){
        if(drag&&i<0)return;
        if(!b.dough){fail("盘里没有剩下的面团了。");return}
        if(i===-1)i=slots.indexOf(-1);
        if(i<0||slots[i]!==-1){fail("这里已经有一团面。");return}
        slots[i]=0;
    }else if(from==="apricot-bin"){
        if(drag&&i<0)return;
        if(!b.fruit){fail("杏盘空了。");return}
        if(i===-1)i=s.focus>=0&&slots[s.focus]>=0?s.focus:slots.indexOf(0);
        if(i<0){fail("杏子要落在面团上。");return}
        if(slots[i]<0){fail("空纸上没有面团。");return}
        if(slots[i]>=2){fail("这一份包不下第三颗杏。");return}
        slots[i]++;
    }else if(src>=0){
        const n=slots[src];
        if(!drag){
            if(n===-1){slots[src]=0;i=src}
            else if(s.focus!==src){selectedOrb(s,src);return}
            else{slots[src]--;i=slots[src]===-1?-1:src}
        }else if(n<0)return;
        else if(to==="dough-bin"){slots[src]=-1;i=-1}
        else if(to==="apricot-bin"&&n>0){slots[src]--;i=src}
        else if(i!==src&&i>=0){
            if(slots[i]===-1){slots[i]=n;slots[src]=-1}
            else if(slots[i]<2&&n>0){slots[i]++;slots[src]--}
            else{fail("这两份放不在一起。");return}
        }else return;
    }else return;
    if(!turnPan(s,slots,i,i<0?"pat":slots[i]===2?"sugarroll":slots[i]===1?"plump":"knead"))return;
    if(i>=0&&slots[i]>0&&s.hits[i])scatterAt(s.hits[i]);
}
function closestDrop(s,p){
    const i=hitProjected(s.hits,p,max(26,s.scale*.237));
    if(i>=0)return "spot-"+i;
    for(let k=0;k<2;k++){
        const center=s.bins[k];
        if(abs(p.x-center.x)<max(41,s.scale*.313)&&abs(p.y-center.y)<max(33,s.scale*.28))
            return k?"apricot-bin":"dough-bin";
    }
    return "";
}
function touchPan(p){
    const s=stage;
    if(s.popup||!s.hits.length||p.button&&!/^(spot-|dough-bin|apricot-bin)/.test(p.button))return;
    const name=p.button||closestDrop(s,p);
    if(!name)return;
    p.grasp=name;p.handled=true;
    const b=balanceDay();
    p.hasThing=name==="dough-bin"?!!b.dough:name==="apricot-bin"?!!b.fruit:book.dawn.board[Number(name.slice(5))]!==-1;
}
function movePan(p){
    if(!p.grasp||!p.hasThing||p.travel<8)return;
    if(!p.lifted){p.lifted=true;haptic();playCue("peep",.39)}
    p.hover=closestDrop(stage,p);
}
function dropPan(p){
    if(!p.grasp)return;
    const held=p.lifted||p.travel>=8;
    useHands(p.grasp,held?closestDrop(stage,p):p.grasp,held);
}
inkPaths.handhelp='<circle cx="16" cy="16" r="12"/><path d="M11.4 12a4.6 4.6 0 1 1 6.7 4.25c-1.5.79-2.1 1.55-2.1 3.4M16 24v.1"/>';
function rimDark(r,x,z,w,d){
    darken(r,x,prepY+.008,z,w,d,.57);
}
function cottageCounter(r,t,x,z,s,price,sc=1){
    rimDark(r,x,z,.6*sc,.123*sc);
    const base=trs(x,prepY+.018,z,.018,sc);
    r.prop("Soroban",base);
    const old=s.oldValue===undefined?price:s.oldValue;
    for(let i=0;i<11;i++){
        const start=i<old,end=i<price;
        const f=book.calm?1:ramp(0,.21,s.age-s.diff-.026*abs(i-min(old,price)));
        const slide=lerp(start?0:1,end?0:1,f);
        const mark=i%5===4;
        const tint=mark?[.52,1.12,1.49,0]:i<5?[1.173,.877,.516,0]:[1.17,.487,.336,0];
        r.prop("CounterBead",product(base,trs(-.416+i*.068+.152*slide,.069,0,0,1.,.611*slide)),tint);
    }
}
function trayView(r,t,dt,s){
    const ui=counterLayout(),scene=ui.scene,A=ui.across;
    const scale=A?min(scene.width/2.095,scene.height/1.425):min(scene.width/1.523,scene.height/1.958);
    // The rack is below the tin and the ingredient boards, on the same cloth.
    const tilt=1.229;
    clothScene(r,t,0,A?.022:-.031,4.091,tilt,-.019,scale,scene,.135);
    const high=prepY+.068,flat=prepY+.064;
    const tx=A?.289:0,tz=A?-.104:.115;
    const centres=A?[[-.642,-.336],[-.642,.315]]:[[-.311,-.586],[.311,-.586]];
    const move=!s.popup&&input&&input.lifted?input:null;
    const b=balanceDay(),p=book.dawn;
    const bx=A?.213:-.128,bz=A?.476:.736;
    s.scale=scale;s.hits=[];s.bins=[];s.badges=[];
    // Different table sides retain hints of daily life without obscuring
    // the central working area on either a phone or a wide monitor.
    r.prop("Rolling",trs(A?1.123:-.856,prepY+.062,-.16,-1.471,.914));
    if(!r.low){
        r.prop("Daisies",trs(A?-1.397:-.98,.254,-.911,.37,.837,.275));
        r.prop("SilkSample",trs(A?1.354:1.006,prepY+.017,.57,.337,1.247));
        r.prop("PaperPosy",trs(A?1.263:.874,prepY+.096,-.733,.289,1.907,1.223,-.177));
    }
    const stamp=book.calm?0:ramp(0,.311,s.age-s.stamp);
    const hop=sin(stamp*Math.PI);
    const px=A?.839:.503,pz=A?.437:.764;
    s.seal=camera.project(px,high+.061,pz);
    darken(r,px,prepY+.008,pz,.127,.089);
    r.prop("Letterpress",trs(px,prepY+.023+.117*hop,pz,-.5+.738*hop,1.39,.094*hop));
    for(let k=0;k<2;k++){
        const [x,z]=centres[k];
        const which=k?"apricot-bin":"dough-bin",n=k?b.fruit:b.dough;
        const over=move&&move.hover===which;
        rimDark(r,x,z,.327,.257);
        r.prop("Board",trs(x,prepY+.011,z,k?.057:-.068,1.039,0,0,1,.84),over?[1.22,1.08,.72,0]:STYLE);
        s.bins.push(camera.project(x,high+.031,z));
        s.badges.push(camera.project(x,high+.066,z-.286));
        for(let j=0;j<(k?6:4);j++){
            const u=x+(k?(j%3-1)*.151:(j%2-.5)*.209),v=z+(floor(j/(k?3:2))-.5)*.172;
            const taken=move&&move.grasp===which&&j===n-1;
            darken(r,u,high,v,k?.083:.109,k?.078:.092,j>=n||taken?.156:.518);
            if(j>=n||taken)continue;
            if(k)r.prop("Apricotgold",trs(u,high+.052,v,.587*j,.961,-.24,.119));
            else r.prop("Dough",trs(u,high+.002,v,j*.871,1.104));
        }
    }
    rimDark(r,tx,tz,.709,.543);
    r.prop("Pan",trs(tx,prepY+.014,tz,.009,1.104,0,0,1.255,1.589));
    let reservedRolls=p.order?3:0;
    for(let j=0;j<4;j++){
        const x=tx+(j%2-.5)*.471,z=tz+(floor(j*.5)-.5)*.398;
        const k=p.board[j],hold=k===1&&reservedRolls>0;
        if(hold)reservedRolls--;
        const focus=(s.focus===j&&!move)||(move&&move.hover==="spot-"+j);
        const lift=move&&move.grasp==="spot-"+j;
        s.hits.push(camera.project(x,flat+.073,z));
        darken(r,x,flat,z,.196,.197,.507);
        if(focus||hold)r.prop("PaperRim",trs(x,flat+.009,z,0,1.015),focus?[1.223,.47,.05,0]:[.065,.595,1.27,0]);
        r.prop("FlutedPaper",trs(x,flat+.004,z,.191*j,.982),hold?[.419,.927,1.344,0]:STYLE);
        if(k===-1||lift&&(!move.hover||move.hover.indexOf("spot-")!==0))continue;
        const giving=lift&&move.hover&&move.hover!==move.grasp&&move.hover.indexOf("spot-")===0&&p.board[Number(move.hover.slice(5))]>=0&&k>0;
        if(lift&&!giving)continue;
        const n=giving?k-1:k;
        const bounce=s.last===j&&!book.calm?sin(clamp((s.age-s.bounce)/.343)*Math.PI):0;
        const amp=n===0?1.477:n===1?1.455:1.32;
        const pos=trs(x,flat+.015+.052*bounce+(focus?.017:0),z,.337*j-.072*bounce,
            amp*(1+.124*bounce),.126*bounce,0,amp*(1-.26*bounce));
        darken(r,x,flat+.018,z,.171,.159,.431);
        if(n===0)r.prop("Dough",pos);
        else treat(r,2-n,pos,0,true);
    }
    cottageCounter(r,t,bx,bz,s,b.total,A?.957:.941);
    s.rod=camera.project(bx,flat,bz);
    if(move){
        const h=flat+.189,where=camera.ray(move.x,move.y-18,h);
        if(where){
            const x=where.x,z=where.z;
            const k=move.grasp==="dough-bin"?0:move.grasp==="apricot-bin"?-1:p.board[Number(move.grasp.slice(5))];
            const one=k<0||k>0&&(move.hover==="apricot-bin"||move.hover&&move.hover.indexOf("spot-")===0&&move.hover!==move.grasp&&p.board[Number(move.hover.slice(5))]>=0);
            darken(r,x,flat+.071,z,.146,.131,.406);
            if(one)r.prop("Apricotgold",trs(x,h+.05,z,-.421,1.235,.231));
            else if(k>0)treat(r,2-k,trs(x,h,z,-.151,1.422,.147),0,true);
            else r.prop("Dough",trs(x,h,z,.443,1.343,.147));
        }
    }
    if(s.note&&s.age-s.when>3.63){s.note="";setText("work-caption",boardLine(s,b))}
}
function placePanUI(s){
    if(s.popup||s.version===uiVersion)return;
    s.version=uiVersion;
    const pos=(id,q,w,h,dy)=>{
        const node=$(id);if(!node)return;
        node.style.width=round(w)+"px";node.style.height=round(h)+"px";
        if(dy!==undefined)node.firstChild.style.top=round(dy+h*.5-11)+"px";
        positionTag(node,q);
    };
    for(let i=0;i<2;i++)pos(i?"apricot-bin":"dough-bin",s.bins[i],max(42,s.scale*.53),max(36,s.scale*.533),s.badges[i].y-s.bins[i].y);
    for(let i=0;i<4;i++)pos("spot-"+i,s.hits[i],max(33,s.scale*.387),max(33,s.scale*.338));
    pos("slide-beads",s.rod,s.scale*.893,max(24,s.scale*.17));
    pos("press-tool",s.seal,max(32,s.scale*.208),max(30,s.scale*.197));
}
routes.workbench={
    enter(s){
        kitchen();
        Object.assign(s,{hits:[],bins:[],note:"",popup:"",last:-1,bounce:-2,stamp:-1,diff:-2});
    },
    html:boardHtml,hud:placePanUI,frame:trayView,
    down:touchPan,move:movePan,up:dropPan,action:pressBench
};
