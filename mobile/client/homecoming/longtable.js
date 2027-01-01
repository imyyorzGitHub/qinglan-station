// One chair for each complete 丈. The signed promises refer to roofs,
// not to chairs. The photograph, replies and the next attempt use the
// same piece of silk. No perfect ending can honour both on one night.
function breakfastReady(p){
    // The contract covers chairs. A person has to come to the rehearsal
    // for anyone to discover the shifts do not fit around the same table.
    return p.full&&!!p.reached;
}
function promised(v,p){
    if(p.broken)return promiseNames[p.broken]+"还在等";
    if(p.honoured)return promiseNames[p.honoured]+"的约定兑现了";
    if(p.reached)return addressees[p.reached-1]+"收到了请柬";
    return "两封请柬都没送到";
}
function morningMail(v){
    const p=litPlan(v.thread,v.promise);
    if(p.reached===1)return "“小个子非要坐靠海那头，说还想看它翻一次！”";
    if(p.reached===2)return "“花开的时候，外婆在风车底下转了一圈，又一圈。”";
    if(p.broken)return "麦粒在门槛上等了一宿。小满没能把答应的信送到。";
    if(p.full)return "十八把椅子都到了。小满跑去开门，门外却没人。";
    return "“要不，再往海那边伸一点点？” 小满蹲在空椅子边。";
}
function tableRoom(){
    const {w,h,l,t}=safeFrame(),wide=w>h*1.21&&w>=497;
    const bar=h<355?44:54,short=h<426||w<350;
    const foot=wide?0:min(h*.69,short?164:194);
    const side=wide?clamp(w*.381,232,333):0;
    const room={width:w-side,height:h-foot-bar,x:l+(w-side)*.5,y:t+bar+(h-foot-bar)*.469};
    const panel=wide?areaCSS(l+w-side+2,t+9,side-12,h-19):
        areaCSS(l+(w-min(526,w))/2+8,t+h-foot,min(w,526)-16,foot-12);
    const head=areaCSS(l+10,t+8,w-side-20,bar-6);
    return {room,panel,head,side,wide,skin:(wide?" across":"")+(short||wide&&side<279?" short":"")};
}
// A photograph is a view of one of two actual flights. It has no save
// slot of its own. Pencil experiments never turn into guests here.
function tablePlan(v,s){
    return s.photo===1&&v.last.length?litPlan(v.last,v.last[2]):litPlan(v.thread,v.promise);
}
function photoPair(s,v,d){
    const a=litPlan(v.last,v.last[2]),b=litPlan(v.thread,v.promise);
    const different=v.last[0]!==v.thread[0]||v.last[1]!==v.thread[1];
    const best=different&&a.full&&b.full;
    const x=nearNumber(abs(a.total-b.total));
    const title=best?"多重最优":a.total===b.total?"一样长的灯绸":"相差 "+x+" 丈";
    const note=best?(a.reached===b.reached?"两次都到顶了，最远能把信送到哪儿？":"一样长的灯绸，换了来吃早饭的人。"):
        a.total===b.total?"灯绸一样长，许下的心愿一样吗？":"长出来的那一截，用掉了几勺油？";
    const button=(i,tag,p)=>{
        const name=["空座","阿浦","阿珠"][p.reached];
        const chosen=s.photo===i;
        return keyButton("photo-"+i,'<b>'+tag+"·"+name+" "+p.chairs+'把</b><small>蓝'+nearNumber(p.sea)+
            '　金'+nearNumber(p.mill)+'丈</small>',"","sky-photo"+(chosen?" lit":""),
            'aria-pressed="'+chosen+'"');
    };
    return '<section class="post-replies album" style="'+d.panel+'"><header><b>'+title+'</b>'+
        shoreButton("distance",s.wide?"看客人":"看全桌","","teal")+'</header><p>'+note+
        '</p><div class="photo-slots">'+button(1,"上回",a)+button(2,"这回",b)+'</div></section>';
}
function tablePhoto(s){
    const v=book.voyage,p=litPlan(v.thread,v.promise),d=tableRoom();
    if(s.unfold)return postcard();
    const title=p.reached?"第一位客人":"门外的风";
    const stamp=breakfastReady(p)?(p.broken?"欠一句抱歉":"长桌摆好了"):p.full?"满桌空椅子":"还缺 "+(18-p.chairs)+" 把";
    const middle=v.last.length?shoreButton("album",s.photo?"收起相册":"两张合影","",s.photo?"amber":"teal"):
        shoreButton("distance",s.wide?"看客人":"看全桌","","teal");
    const nav='<div class="porch-post'+d.skin+'"><div class="trip-strip" style="'+d.head+'">'+
        shoreButton("title","封面","home","teal")+middle+rotateButton()+'</div>';
    if(s.photo&&v.last.length)return nav+photoPair(s,v,d)+'</div>';
    return nav+'<section class="post-replies" style="'+d.panel+'"><header><b>'+title+'</b><span>'+stamp+'</span></header>'+
        '<p>'+morningMail(v)+'</p><div class="small-print">'+
        p.chairs+' / 18 把　·　'+promised(v,p)+'</div><div class="row-post">'+
        shoreButton("try-sky","重飞","","light")+shoreButton("foldbook","运筹手账","","teal")+
        shoreButton("replies",p.reached?"拆回信":"看门外","mail","amber")+'</div></section></div>';
}
function twoFlights(v,p){
    if(!v.last.length)return "";
    const last=litPlan(v.last,v.last[2]),same=last.total===p.total,different=v.thread.join()!==v.last.slice(0,2).join();
    const line=(t,a)=>'<div><b>'+t+'</b><span>蓝 '+nearNumber(a.sea)+' ＋ 金 '+nearNumber(a.mill)+
        ' ＝ '+nearNumber(a.total)+' 丈</span><strong>'+(a.reached?addressees[a.reached-1]:"无人")+'</strong></div>';
    let text;
    if(same&&different&&p.full)text="运筹学 · 多重最优。每勺至多亮两丈。两次都用完九勺，长度都到顶了。收信人呢？";
    else if(same&&different)text="两张图一样长。还能把灯绸再放远一点吗？";
    else if(same)text="灯没换地方。要是把一点油从一头借给另一头呢？";
    else text="两次相差 "+nearNumber(abs(p.total-last.total))+" 丈。多出来的灯绸是用哪几勺油换来的？";
    return '<div class="two-flights">'+line("上回",last)+line("这回",p)+'<p>'+text+'</p></div>';
}
function theTwoReplies(){
    const v=book.voyage,p=litPlan(v.thread,v.promise);
    const line=(i,from,yes,no,wait)=>{
        const length=i?p.mill:p.sea,met=length>=wishLength[i];
        const pledged=v.promise&(1<<i),reply=met?yes:pledged?wait:no;
        return '<div class="came-by '+(met?"present":"")+'"><b>'+icon(i?"flower":"boat")+from+'</b><small>'+
            addressees[i]+" "+nearNumber(length)+" / "+wishLength[i]+' 丈　·　'+
            (pledged?(met?"守约":"失约"):met?"意外之喜":"没到")+'</small><p>'+reply+'</p></div>';
    };
    const empty=18-p.chairs;
    const word=empty?"早晚班还缺 "+empty+" 把椅子。"+(p.reached?"客人愿意来试坐。可余下的同伴坐在哪儿？":"请柬还能往哪里伸？"):
        p.reached?"早班才上工，晚班就下工了。桌子摆好，才发现他们根本坐不到一起。":
        "十八把全借到了，没人来试坐。能不能照样借到这么多，又让一个人看见信？";
    const secret=!breakfastReady(p)?"":p.reached===1?
        "阿浦摸了摸桌腿。“这桌子要有轮子就好了。上回在风车坡，我见着一截旧车轨。”":
        "阿珠把花下的东西交给小满。铜钥匙上刻着一只车轮。外婆悄悄朝风车坡一指。";
    const aside=twoFlights(v,p)+(secret?'<p class="minor">'+secret+'</p>':"");
    return dayBox(p.reached?"第一封回信":"台阶上的东西",
      line(0,"守夜的阿浦","“小个子把他的椅子擦了三遍。他问，师傅也能一起来吗？”",
        "一只没拆开的纸船。守夜的孩子们换班了。","“最小的那个坚持等到天亮。下回别先答应他呀。”")+
      line(1,"花铺的阿珠","“我跟着金花走回家，在花盆底下找到了外婆藏的东西！”",
        "一把干掉的雏菊。风车上的花没有开。","“我特地叫外婆去了坡上。我们等到灯灭了才回家。”")+
      '<p>'+icon("flag")+" 顾先生借了 <b>"+p.chairs+" 把</b>。"+word+'</p>'+aside+
      (breakfastReady(p)&&!v.last.length?'<p class="minor">小满把这张合影收好。十八把一把也不少，换一条航线，谁会坐在我身边呢？</p>':""),
      shoreButton("leave","回长桌","back","light")+(breakfastReady(p)?
        shoreButton("cart","去风车坡","flower","jade"):shoreButton("try-sky","重画一张","again","jade")),446);
}
function brassCompass(r,t,m){
    r.prop("QuayCompass",m);
    r.prop("PolePointer",product(m,trs(0,.14,.024,0,1,0,-.431+(book.calm?0:.093*sin(t*1.713)))));
}
function breakfastSeats(r,t,n,age,close){
    const extent=clamp(ceil(n/6),1,3);
    for(let k=0;k<extent;k++){
        const x=(k-(extent-1)*.5)*2.67;
        r.prop("ThreePlaces",trs(x,0,0));
        if(!close||abs(x)<1.78){
            r.prop(close?(r.low?"PieLo":"Pie"):"PieTiny",trs(x+.134,.809,.028,t*.041,.755));
            r.prop("FoldMail",trs(x-.288,.817,.076,-.29,1.16));
        }
    }
    for(let j=0;j<n;j++){
        const z=j%2?.906:-.898;
        const x=(floor(j/2)-(ceil(n/2)-1)/2)*.864;
        if(!camera.inView(x,.627,z,.967))continue;
        const m=age>3?1:ramp(j*.093,j*.093+.35,age);
        if(m===0)continue;
        const a=(j%2?Math.PI:0)+.058*sin(j*1.57);
        r.prop(!close||r.low?"SideChairLo":"SideChair",trs(x,.233*sin(m*Math.PI),z,a,.924*m));
        r.disc(trs(x,.011,z,a,.397*m,0,0,1,.351),[.23,.13,.047,.497]);
        if(!r.low||abs(x)<1.23)r.prop(!close||r.low?"PlaceSettingLo":"PlaceSetting",trs(x,.807,z*.338,a,.847*m));
    }
    // This one belongs to the family. It is never deducted from the loan.
    r.prop("CaptainChair",trs(1.335*extent+.326,0,-.276,-1.297));
    if(goldenSail(book))r.prop("GoldenSail",trs(.465,.808,.145,-.31,1.16));
    if(bidCertified(book.voyage))brassCompass(r,t,trs(-.293,.818,.218,.152,1.148));
    if(skyCertified(book.voyage))r.prop("TwoSuns",trs(.869,.817,.141,-.178,1.186));
}
function letterBreakfast(r,t,dt,s){
    const v=book.voyage,p=tablePlan(v,s);
    const raised=s.unfold&&s.age<2.584,guest=p.reached,hand=s.unfold?s.age-2.58:9;
    if(s.unfold&&s.age>6.47){s.unfold=false;hush();touchUp()}
    const u=book.calm?1:ramp(.04,1.673,hand),from=lerp(2.344,.89,u);
    if(s.unfold){
        if(raised)s.tagline=p.chairs?"顾先生借来的椅子，一共 "+p.chairs+" 把。":"院子里，只剩给妈妈留的那一把椅子。";
        else if(guest){s.tagline="";tellOnce(s,oneGuest)}
        else s.tagline=p.broken?"小满　明明说好了的……":"外婆　没事。先让麦粒坐坐。";
    }
    const wp=s.unfold?centreScreen(54,91):tableRoom().room;
    const far=raised||s.wide?1:0;
    s.reach=s.unfold||book.calm||s.reach===undefined?far:lerp(s.reach,far,follow(5.36,dt));
    const h=s.reach,near=h<.317;
    const span=lerp(2.873,p.chairs>12?9.744:p.chairs>6?6.887:4.789,h);
    frameAt(.024*(1-h),lerp(1.238,.837,h),-.86*(1-h),
        lerp(.024+.037*(1-u),.263-.184*ramp(0,2.72,s.age),h),lerp(.073,.446,h),lerp(4.98,12.83,h),
        min(wp.width/span,wp.height/lerp(2.032,3.531,h)),wp);
    sunDeck(r,t,false);
    beginPaint(r);
    breakfastSeats(r,t,p.chairs,!s.unfold||book.calm?9:s.age,near);
    const clan={close:near,snap:s.age<.138||abs(hand)<.132||s.changed===true};
    s.changed=false;
    showActor(r,"lin",-.921,0,-1.283,.267,dt,Object.assign({action:"listen",
        turn:.244,tilt:.158,hope:.656,joy:guest?.699:.125},clan,
        s.line===oneGuest&&s.unfold?mouth(s.age-s.since,s.line.text):{}));
    showActor(r,"man",-.143,0,-1.152,guest?.49:.266,dt,Object.assign({
        action:guest?"wave":"listen",phase:mod(t*.348,1),joy:guest?.884:.081,tilt:guest?-.133:.196,
        eyes:.185,worry:p.broken?.487:.045,turn:.142},clan));
    if(guest){
        const walking=u<.996;
        const a=showActor(r,guest===1?"pu":"zhu",from,0,-1.212,-1.353+.954*u,dt,
            Object.assign({action:walking?"walk":"hold",arms:"hold",joy:.897,hope:.513,
                turn:-.12,tilt:.154,phase:mod((t+.57)*.811,1)},clan));
        const prop=guest===1?"FoldedBoat":"PaperPosy";
        r.prop(prop,product(parcel(a),trs(0,.03,.013,.136,guest===1?1.111:1.648)));
    }else r.prop("FoldedBoat",trs(.692,.821,-.043,-.128,1.359));
    kitten(r,guest?-.684:.413,.804,-.022,.287,0,.159,.858);
    finishPaint(r);
    if(s.unfold)softCut(s,0,2.58);
    else tintCurtain(0);
}
function closeVolume(id){
    if(id==="title")homeToTitle();
    else if(id==="try-sky")refly();
    else if(id==="foldbook")openLogbook("longtable");
    else if(id==="replies")setStage("replies");
    else if(id==="skip"){stage.unfold=false;stage.reach=0;hush();touchUp()}
    else if(id==="distance"){stage.wide=!stage.wide;playCue("peg",.427);touchUp()}
    else if(book.voyage.last.length&&(id==="album"||id==="photo-1"||id==="photo-2")){
        stage.photo=id==="album"?(stage.photo?0:1):Number(id.slice(-1));
        stage.changed=true;playCue("notepaper",.641);touchUp();
    }
}
routes.longtable={
    enter(s){
        cue("dawn","harbor",.285);
        if(s.unfold)playCue("gull",.68);
    },
    frame:letterBreakfast,html:tablePhoto,hud:screenLine,action:closeVolume,leave:endShot,
    up(p){
        if(p.button||stage.unfold||abs(p.x-p.ox)<48||abs(p.x-p.ox)<abs(p.y-p.oy))return;
        closeVolume(p.x>p.ox?"photo-1":"photo-2");
    }
};
routes.replies={
    still:true,html:theTwoReplies,frame:letterBreakfast,
    action(id){
        if(id==="cart"&&breakfastReady(litPlan(book.voyage.thread)))setStage("oldcart");
        if(id==="leave")setStage("longtable");
        if(id==="try-sky")refly();
    }
};
function cartAtRest(r,t,dt,s){
    const c=centreScreen(52,112,.5,.501);
    const u=book.calm?1:ramp(.341,5.14,s.age);
    const x=4.805,z=-10.342,h=heightAt(x,z)+.237;
    frameAt(x+.236,h+1.604,z+.15,-.259+.329*u,.126+.024*u,7.93,
        min(c.width/(8.513-u*2.02),c.height/4.537),c);
    country(r,t,{x,y:h,z},true,.165);
    beginPaint(r);
    const root=trs(x,h,z,-.149,1.083);
    r.prop("MillSiding",root);
    r.prop("DiningCar",root);
    r.prop("DiningAwning",root);
    r.prop("DinnerFlag",product(root,trs(-1.741,2.658,0,.198*sin(2.647*t))));
    r.prop("DiningStop",product(root,trs(-2.058,1.24,-.829)));
    r.prop("DiningSignal",product(root,trs(-2.058,1.461,-.857,0,1,0,.043)));
    for(const d of [-1.465,1.465]){
        const m=product(root,trs(d,.23,0));r.prop("Bogie",m);
        for(const k of [-1,1])r.prop("Mailwheel",product(m,trs(0,0,.56*k)));
    }
    for(let j=0;j<5;j++)r.prop("DiningSeat"+j%2,product(root,trs(1.84-.92*j,.5262,.105)));
    if(book.voyage.guest===1)r.prop("FoldedBoat",product(root,trs(.611,1.246,-.653,-.19,1.336)));
    else r.prop("PaperPosy",product(root,trs(-.316,1.247,-.711,.366,2.044)));
    showActor(r,"lin",x-1.77,heightAt(x-1.77,z+1.722),z+1.722,.568,dt,Object.assign({
        action:"hand",close:!r.low,hope:.858,joy:.725,turn:.166
    },s.age<5.45?mouth(s.age,clothUnder.text):{}));
    showActor(r,"man",x-.885,heightAt(x-.885,z+1.746),z+1.746,-1.337,dt,{
        action:"listen",close:!r.low,turn:-.1,tilt:.09,wonder:.974,joy:.743,eyes:.213});
    kitten(r,x-.223,heightAt(x-.223,z+1.83),z+1.83,.492,0,.516,.928);
    finishPaint(r);
    if(s.age>5.558)s.tagline="小满　那就让早饭，自己长出轮子来。";
    softCut(s,0);
}
routes.oldcart={
    enter(s){cue("coda","harbor",.323);tellOnce(s,clothUnder)},
    frame:cartAtRest,hud:screenLine,leave:endShot,
    html:()=>'<div class="cart-call"><small>第一卷　·　尾声</small><b>风车坡下</b></div>'+
        '<div class="cart-next">'+shoreButton("leave","回长桌","back","teal")+'</div>'+
        '<div class="subtitles postal-line" id="story-line"></div>',
    action(id){if(id==="leave")setStage("longtable")}
};
