// Chapter 3. Two reels on one lamp. The lines are luminous lengths,
// not longitude. Their positions in the sky are also the drag targets.
const addressees=["海堤","风车"];
const wishGuests=["阿浦和小徒弟","花铺阿珠"];
const promiseNames=["没许诺","海堤","风车","海堤和风车"];
const wishInk=["#83edff","#ffcf5d"];
const nearNumber=x=>String(+x.toFixed(2));
function rewindLight(s){
    const v=book.voyage;
    if(!v.casts.length){s.caption="今晚还没动过卷轴。";touchUp();return}
    v.thread=v.casts.pop();v.knot=false;
    playCue("unhook",.719);s.caption="回到上一次牵绳的时候。";checkpoint();touchUp();
}
function setThreads(s,next,caption,old=book.voyage.thread){
    const v=book.voyage;
    if(old.join()!==next.join()){
        v.casts.push(old.slice());if(v.casts.length>20)v.casts.shift();
        v.thread=next.slice();v.knot=v.knot&&litPlan(next).full;
        const p=litPlan(next);
        if(p.full&&!litPlan(old).full){playCue("tidebell",.893);haptic("medium")}
        else playCue("peg",.884,1.05+p.total*.028);
        checkpoint();
    }else if(caption)playCue("jam",.47);
    s.caption=caption;touchUp();
}
function threadHint(q,i,target,tied){
    const a=litPlan(q);
    if(target>q[i]&&a.slack===0)return "六刻到了。再亮一会儿，天就亮了。";
    if(target>q[i]&&a.full&&!tied)return "灯油见底了。";
    if(a.full&&tied)return "借灯油 · 一头收回，另一头就放长。";
    if(a.full)return "两段灯绸用完了同一盏灯的油。";
    if(a.reached)return addressees[a.reached-1]+"那边，已经看得见了。";
    if(target>q[i])return "余下的灯油不够再放这一段。";
    return "";
}
function windClock(s,i,delta){
    const v=book.voyage,target=v.thread[i]+delta;
    const q=tieSilk(v.thread,i,target,v.knot);
    setThreads(s,q,target<0?"这头已经收到手边了。":threadHint(q,i,target,v.knot));
}
function silkPoint(scene,i,u){
    const w=scene.width,h=scene.height,side=i===0?1:-1;
    const lower=scene.top+h-(h<251?42:53);
    const upper=scene.top+(h<251?63:77);
    const a=.15+.271*u+.086*sin(u*Math.PI);
    return {x:scene.x+side*w*a,y:lower-(lower-upper)*u+min(16,h*.042)*sin(u*TAU),depth:1};
}
const maxThread=[90,120];
function silkTrack(d,i){
    const b=d.scene,w=b.width,h=b.height,n=maxThread[i],q=[];
    for(let j=0;j<=n;j++)q.push(silkPoint(b,i,j/n));
    const text=q.map((p,j)=>(j?"L":"M")+(p.x-b.left).toFixed(1)+" "+(p.y-b.top).toFixed(1)).join("");
    const hue=wishInk[i];
    const mark=i===0?90:60,c=q[mark],stop={x:c.x-b.left,y:c.y-b.top};
    let stars="";
    for(let j=10;j<=n;j+=10){
        const p=q[j];
        stars+='<circle cx="'+(p.x-b.left).toFixed(1)+'" cy="'+(p.y-b.top).toFixed(1)+'" r="'+(j%20?2.2:3.24)+'" fill="'+hue+'"/>';
    }
    const old=book.voyage.last;
    if(old.length){
        const g=q[old[i]];
        stars+='<g transform="translate('+(g.x-b.left).toFixed(1)+' '+(g.y-b.top).toFixed(1)+')">'+
            '<path d="M-3 -7H-14V7H-3L3 0Z" transform="translate('+(i?-5:5)+' 0) scale('+(i?1:-1)+' 1)" stroke="#805528" fill="#fff2c5"/>'+
            '<circle r="5" stroke="#fff2c5" stroke-width="2.7"/></g>';
    }
    return '<g class="silk-'+i+'"><path d="'+text+'" stroke="#142946" opacity=".62" stroke-width="8"/>'+
        '<path d="'+text+'" stroke="'+hue+'" opacity=".52" stroke-width="2" stroke-dasharray="3 6"/>'+stars+
        '<circle cx="'+stop.x+'" cy="'+stop.y+'" r="10" stroke="'+hue+'" stroke-width="2.2" fill="#142c45"/>'+
        '<path id="glow-'+i+'" d="" stroke="'+hue+'" stroke-width="11" opacity=".57"/>'+
        '<path id="lit-'+i+'" d="" stroke="'+hue+'" stroke-width="5"/>'+
        '<path id="heart-'+i+'" d="" stroke="#fff9d4" stroke-width="2"/></g>';
}
function silkPins(d){
    const b=d.scene;
    return '<svg class="silk-field" style="'+areaCSS(b.left,b.top,b.width,b.height)+'" viewBox="0 0 '+b.width+' '+b.height+
        '" fill="none" stroke-linecap="round" stroke-linejoin="round">'+silkTrack(d,0)+silkTrack(d,1)+'</svg>'+
        [1,0].map(i=>'<div class="fixed-point knot-tassel t'+i+'" id="silk-end-'+i+'"><i></i></div>').join("");
}
function traceLengths(s,d,q){
    const a=d.scene;
    if(!$("silk-end-0"))return;
    for(let i=0;i<2;i++){
        const p=silkPoint(a,i,q[i]/maxThread[i]);
        positionTag("silk-end-"+i,p);
    }
    const mark=q.join()+"-"+a.width+"-"+a.height;
    if(s.ink===mark&&s.ui===uiVersion)return;
    s.ink=mark;s.ui=uiVersion;
    for(let i=0;i<2;i++){
        let trace="";
        for(let j=0;j<=q[i];j++){
            const p=silkPoint(a,i,j/maxThread[i]);
            trace+=(j?"L":"M")+(p.x-a.left).toFixed(1)+" "+(p.y-a.top).toFixed(1);
        }
        for(const key of ["glow-","lit-","heart-"])$(key+i).setAttribute("d",trace);
    }
    const p=litPlan(q);
    setText("sky-count",nearNumber(p.total));
    setText("chairs-now",p.chairs+" / 18 把");
    const chain=$("oil-clasp");
    if(chain)chain.classList.toggle("lit-clasp",p.full);
    setText("sky-clock",nearNumber(p.time)+" / 6 刻");setText("sky-oil",nearNumber(p.oil)+" / 9 勺");
    for(let i=0;i<2;i++){
        const value=i===0?p.sea:p.mill;
        setText("span-"+i,nearNumber(value)+" 丈");
        $("wish-"+i).classList.toggle("answered",value>=wishLength[i]);
    }
    $("oil-spent").style.width=(p.oil/9*100).toFixed(2)+"%";
    $("time-spent").style.width=(p.time/6*100).toFixed(2)+"%";
}
function gripSilk(p){
    if(p.button)return;
    const d=deckSpace(true),scene=d.scene;
    if(p.y<scene.top+26||p.y>scene.top+scene.height-13)return;
    const i=p.x<scene.x?1:0;
    const choices=Array.from({length:maxThread[i]+1},(_,j)=>silkPoint(scene,i,j/maxThread[i]));
    const cap=clamp(scene.width*.123,32,61);
    const pick=hitProjected(choices,p,cap);
    if(pick<0)return;
    p.reel=i;p.arc=choices;p.stretch=0;
    const v=book.voyage;
    p.before=v.thread.slice();
    p.held=abs(pick-v.thread[i])<7;
    p.offset=p.held?v.thread[i]-pick:0;
    p.handled=true;stage.preview=v.thread.slice();
    if(!p.held)pullSilk(p);
}
function pullSilk(p){
    if(p.reel===undefined)return;
    if(p.held&&p.travel<4)return;
    const i=p.reel,v=book.voyage,s=stage;
    let k=hitProjected(p.arc,p,1e6);
    if(k<0)return;
    k=clamp(k+p.offset,0,maxThread[i]);
    if(p.y<=p.arc[maxThread[i]].y)k=maxThread[i];
    if(p.y>=p.arc[0].y+3)k=0;
    if(k%10<2||k%10>8)k=round(k/10)*10;
    const q=tieSilk(p.before,i,k,v.knot);
    s.caption=threadHint(q,i,k,v.knot);
    const cross=floor(q[i]/10);
    if(p.stretch!==cross&&(!s.tick||s.age-s.tick>.102)){
        s.tick=s.age;p.stretch=cross;
        playCue("cog"+(1+cross%3),.393,1+q[i]/340);haptic();
    }
    s.preview=q;setText("sky-whisper",s.caption||"松手留灯绸，往回拉可以收短。");
    traceLengths(s,deckSpace(true),q);
}
function releaseSilk(p){
    const s=stage;
    if(!s.preview)return;
    const q=s.preview;delete s.preview;
    setThreads(s,q,s.caption,p.before);
}
function cancelSilk(){delete stage.preview;stage.caption="";touchUp()}
function postRow(i){
    const v=book.voyage;
    const label=(v.promise&(1<<i))?"约 "+wishLength[i]+" 丈":(v.wishes&(1<<i))?("要 "+wishLength[i]+" 丈"):"有来信";
    return keyButton("hear-"+i,'<span><b>'+addressees[i]+'</b><small>'+label+'</small></span>',
        (v.wishes&(1<<i))?(i?"flower":"boat"):"mail","address lane-"+i,'id="wish-'+i+'"');
}
function brassRow(i){
    const name=i===0?"海堤":"风车";
    const b=(id,mark)=>keyButton(id+"-"+i,"",mark,"sky-turn",'aria-label="'+name+(id==="wind"?"放长半刻":"收回半刻")+'"');
    return '<div class="brass-row lane-'+i+'">'+b("short","minus")+
        '<span><b>'+name+' <i id="span-'+i+'"></i></b><small>每刻 '+oilRates[i]+' 勺 · '+lightRates[i]+' 丈</small></span>'+
        b("wind","plus")+'</div>';
}
function loomHud(s){
    const v=book.voyage,d=deckSpace(true),b=d.scene;
    const caption=s.caption||
        (v.knot?"一端放长，另一端就收回。":
        v.last.length?"白签是上次的终点 · "+nearNumber(litPlan(v.last).total)+" 丈":"早晚班各九人 · 谁肯来试坐？");
    const showLink=v.knot?"解扣":"借油";
    const dynamic=(id,pic,bar)=>'<div class="sky-gauge">'+icon(pic)+'<div><i id="'+bar+'"></i></div><b id="'+id+'"></b></div>';
    return '<div class="night-loft'+d.skin+'">'+harbourNav(d,true)+silkPins(d)+
        '<div class="mailbox-pair" style="'+areaCSS(b.left+12,b.top+6,b.width-24,49)+'">'+
        postRow(1)+keyButton("pin-sky","存图","pin","save-star")+postRow(0)+'</div>'+
        '<div class="sky-guide" style="'+areaCSS(b.left+6,b.top+b.height-32,b.width-12,31)+'"><span id="sky-whisper">'+caption+'</span></div>'+
        '<section class="port-console sky-deck" style="'+d.body+'">'+
        keyButton("parade",'<span>灯绸 <b id="sky-count"></b> 丈</span><small><i>每丈一把</i><b id="chairs-now"></b></small>',"whale","ribbon-header")+
        '<div class="couple-gauge">'+dynamic("sky-clock","time","time-spent")+dynamic("sky-oil","oil","oil-spent")+'</div>'+
        '<div class="both-reels">'+brassRow(1)+brassRow(0)+'</div>'+
        '<div class="trip-keys">'+shoreIcon("unwind","撤回牵绳","again","light-dot"+(v.casts.length?"":" dim"))+
        shoreButton("tie",showLink,"oil",v.knot?"teal":"light",'id="oil-clasp"')+
        shoreButton("cast","起飞","wind","jade")+'</div></section></div>';
}
function flightTerms(){
    const v=book.voyage,p=litPlan(v.thread,v.promise);
    const promises=v.promise?"已经答应了"+promiseNames[v.promise]+"，"+(p.kept?"灯绸正好能到。":"有约定还没照亮。"):"没人替你决定灯先往哪儿去。";
    return dayBox("灯鲸邮局",'<p>请柬背面印着戏单。每铺满一丈，顾先生就借一把椅子。早班九人，晚班九人。<b>灯绸越长越好。</b>明早试摆长桌，有谁能来替大家试坐呢？</p>'+
        '<p class="minor">夜风只够六刻，两路共用九勺油。蓝绸每刻用两勺油，放四丈。金花每刻用一勺，放两丈。可以只用半刻，或者更短。</p>'+
        '<div class="mail-sheet sea-note"><b>今晚的请柬　'+nearNumber(p.total)+' 丈 · '+p.chairs+' 把椅子</b>'+
        '<p>海堤 '+nearNumber(p.sea)+' 丈　风车 '+nearNumber(p.mill)+' 丈</p></div>'+
        '<p>'+promises+'</p><p class="minor">夜风一停，这张图就定了。天亮后可以留着原图，再飞一次。</p>',
        shoreButton("leave","再想想","","light")+shoreButton("launch","带上请柬","whale","jade",p.total?"":"disabled"),418);
}
function takeWish(i,back){
    const v=book.voyage;
    v.wishes|=1<<i;checkpoint();
    setStage("request",{which:i,back});
}
function answerWish(s){
    const v=book.voyage,i=s.which;
    const accepted=!!(v.promise&(1<<i));
    const words=i?"“外婆说，年轻时她的餐车就停在风车底下。能让那儿再开一次花吗？”":
        "“小徒弟们头一回守夜，最小那个有点怕黑。他们想看灯鲸在堤外翻个身。”";
    const price=i?"金绸铺到第 6 丈，风车才能开花。":"海堤尽头在蓝绸的第 18 丈。";
    return '<div class="wish-wrap"><div class="number-letter">'+
        '<b>'+icon(i?"flower":"boat")+(i?"阿珠的花笺":"阿浦的小纸船")+'</b><p>'+words+'</p><small>'+price+'</small><footer>'+
        shoreButton("leave",accepted?"还记得":"先听听","","light")+
        shoreButton("answer",accepted?"收回约定":(i?"答应她":"答应他"),"heart",accepted?"brick":"jade")+
        '</footer></div></div>';
}
function letterRead(r,t,dt,s){
    const who=s.which?"zhu":"pu",p=residents[who],h=heightAt(p.x,p.z);
    const yaw=s.which?-.151:3.136;
    const {w,h:height,l,t:top}=safeFrame(),wide=view.land;
    const fit=wide?{x:l+w*.235,y:top+height*.482,width:w*.437,height:height*.847}:
        {x:l+w*.5,y:top+(height-min(252,height*.48))*.49,width:w*.81,height:height-min(252,height*.48)};
    frameAt(p.x,h+1.139,p.z,yaw,.031,3.017,min(fit.width/1.438,fit.height/1.73),fit);
    country(r,t,{x:p.x,y:h,z:p.z},true,1.78);
    const a=showActor(r,who,p.x,h,p.z,yaw-.106,dt,
        {action:"hold",close:true,turn:.074,tilt:.071,joy:.228,wonder:.44,eyes:.154,snap:s.age<.11});
    r.prop(s.which?"PaperPosy":"FoldedBoat",product(parcel(a),trs(0,s.which?.048:-.084,.04,-.16,s.which?2.486:1.178)));
}
routes.request={
    enter(s){playCue("letter",.747);if(s.which===1)sayLine("lin",oldWheel.text)},
    frame:letterRead,html:answerWish,
    action(id){
        const v=book.voyage,s=stage;
        if(id==="answer"){v.promise^=1<<s.which;playCue("stamp",.753);haptic();checkpoint()}
        if(id==="leave"||id==="answer"){
            if(s.back==="town")shoreWalk();
            else setStage(s.back);
        }
    },leave:hush
};
function actReel(id){
    const v=book.voyage,s=stage;
    if(id==="wander")wanderPort();
    else if(id==="foldbook")openLogbook("ribbons");
    else if(id==="hear-0"||id==="hear-1")takeWish(+id.slice(-1),"ribbons");
    else if(/^wind-[01]$/.test(id))windClock(s,+id.slice(-1),10);
    else if(/^short-[01]$/.test(id))windClock(s,+id.slice(-1),-10);
    else if(id==="unwind")rewindLight(s);
    else if(id==="pin-sky"){
        const p=litPlan(v.thread);
        if(!p.total)s.caption="这张图还是空的。";
        else{
            keepRoute(v,v.thread);checkpoint();playCue("stamp",.791);
            s.caption="已存进手账 · "+nearNumber(p.total)+" 丈灯绸";
        }
        touchUp();
    }else if(id==="tie"){
        if(!litPlan(v.thread).full){s.caption="灯油用到最后一滴，铜扣才能绷紧。";touchUp();return}
        v.knot=!v.knot;playCue("latch",.92);s.caption="";checkpoint();touchUp();
    }else if(id==="cast"||id==="parade")setStage("lastcheck");
}
routes.ribbons={
    enter(s){cue("nocturne","harbor",.322);if(s.first)playCue("fold",.815)},
    frame:starLoom,html:loomHud,hud(s){traceLengths(s,deckSpace(true),s.preview||book.voyage.thread)},
    action:actReel,down:gripSilk,move:pullSilk,up:releaseSilk,cancel:cancelSilk
};
routes.lastcheck={
    still:true,html:flightTerms,frame:starLoom,
    action(id){
        if(id==="launch")launchPost();
        if(id==="leave")setStage("ribbons");
    }
};
