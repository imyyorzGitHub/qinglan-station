// A neighbourhood, not an objective queue. All doors are open before the
// first piece of dough is lifted. The only clock that matters is the oven.
residents.pu=location("pu",2.58,13.97,3.24,12.869,1.36,0,1.84);
guestYaws[3]=2.622;
const stallMark=location("table",-5.935,.128,-5.936,1.307,.99,0,1.932);
const pieStalls=[
    stallMark,residents.pu,residents.lin,residents.tao,residents.gu,residents.zhu,residents.su,
    location("oven",-8.27,-.587,-8.273,.649,1.587,0,1.749),
    location("counter",-1.64,-1.417,-1.441,-.302,1.818,0,1.652),
    location("bell",chimeX,chimeZ,.719,-.18,2.718,0,1.683),
    location("slate",-4.13,.35,-4.146,1.27,.942),
    location("post",-.216,-.699,-.254,.67,1.085),
    location("tender",4.022,12.419,3.21,11.782,.84,0,1.48),
    location("tower",19.05,7.07,16.38,7.92,5.44,0,3.47),
    location("chair",7.924,6.671,7.568,7.6,.84),
    location("tree",6.6,-1.9,6.063,-.857,1.824,0,2.12),
    location("mill",-14.612,-6.835,-14.631,-5.827,1.31,0,1.95),
    location("home",-5.371,-1.612,-4.438,-.844,1.65)
];
const quayNames={
    lin:"外婆",pu:"阿浦",su:"阿穗",tao:"陶叔",gu:"顾先生",zhu:"阿珠",
    slate:"价目牌",tender:"船班留言",table:"案板",bell:"风铃",post:"读信",
    oven:"砖炉",counter:"售卖窗",home:"面包房",chair:"望海",tree:"杏树",cat:"摸摸麦粒",mill:"水磨",tower:"灯塔"
};
function dockStops(withCat=true){
    const a=village;
    return withCat?pieStalls.concat([location("cat",a.cat.x,a.cat.z,a.cat.x+.312,a.cat.z+.212,.731)]):pieStalls.slice();
}
function handChalk(c,w,h,harbor){
    c.fillStyle="#124b47";
    c.fillRect(0,0,w,h);
    c.textAlign="center";c.textBaseline="middle";
    c.font="76px Bell,serif";c.fillStyle="#ffde81";
    c.fillText(harbor?"守灯日":"风铃面包房",w/2,74);
    c.font="bold 57px sans-serif";c.fillStyle="#fff3ce";
    c.fillText(harbor?"船　餐":"杏派　３",w/2,192);
    c.fillText(harbor?"阿浦 留":"甜卷　２",w/2,293);
    c.fillStyle="#ffd66b";c.fillRect(28,128,w-56,4);
}
function dayFlag(r,t,m,scale){
    r.prop("FirstLight",product(m,trs(0,0,0,0,scale)));
    r.prop("BluePennant",product(m,trs(0,2.32*scale,0,.18+.266*sin(t*2.59),1.26*scale,.129*cos(t*2.9),.061*sin(t*3.81))));
}
function quaySign(r,x,z,angle,key,portside,scale){
    const p=at(x,z,angle,scale);
    r.prop("Mooring",p);
    if(dist2eye(x,z)<9.2)ink(r,key,product(p,trs(0,.79,.123,0,.336,0,0,.262)),512,384,(c,w,h)=>handChalk(c,w,h,portside));
}
function seaLane(r,t,dt,a){
    if(camera.inView(-4.1,.738,.35,1.48)&&dist2eye(-4,.35)<14.6)
        quaySign(r,-4.13,.35,.189,"pastry",false,.942);
    if(camera.inView(3.233,.941,13.071,3.642)){
        dayFlag(r,t,trs(2.15,.049,12.17,Math.PI),1.12);
        quaySign(r,4.022,12.419,3.54,"lunch",true,.89);
        r.prop("Basket",at(2.491,14.737,2.093,1.236));
        for(let i=0;i<3;i++)r.prop("FoldedBoat",at(2.44+.23*i,14.364+.12*i,3.012+i*.698,.68));
    }
    if(camera.inView(-6.,.94,.12,1.042)&&dist2eye(-6.,.12)<10.7){
        const base=at(-5.95,.118,0);
        const p=book.dawn.board,b=balanceDay();
        r.prop("Pan",product(base,trs(-.046,.914,-.061,0,1.063)));
        for(let j=0;j<4;j++){
            const at=product(base,trs(-.217+(j%2)*.345,.965,-.176+floor(j/2)*.222,.431*j,.774));
            if(p[j]===0)r.prop("Dough",at);
            else if(p[j]>0)treat(r,2-p[j],at,0,true,true);
        }
        if(b.dough)r.prop("Dough",product(base,trs(-.813,.933,.122,.172,1.36)));
        if(b.fruit)r.prop("Apricotgold",product(base,trs(.633,1.018,.096,.119,1.2)));
        r.prop("Letterpress",product(base,trs(.849,.926,.103,.105,1.28)));
    }
}
function introMorning(){
    if(book.story)return;
    tintCurtain(0);setStage("bluesky");
}
function firstWhistle(){
    tintCurtain(0);
    book.story=3;
    landHere(-3.01,2.75,-2.41);
    village.turn=.424;village.focusY=village.y;village.pitch=.341;
    remember();
    dialogue("lin",[
        say("man","妈妈带了新铃舌，今晚就到。咦，那边的灯塔怎么也没亮？","listen","ask"),
        say("lin","昨晚那场雷雨，把灯塔的灯泡也烧坏了。","hand","worry"),
        say("lin","灯要是没亮，妈妈的船就得在外湾等到天明。","listen","worry"),
        say("man","今年轮到咱家守灯。新灯泡要十一枚……我想让她今晚就吃上热面包。","hand"),
        say("lin","今天的生意交给你。柴只够一炉，点火前，爱怎么试都行。","pass","laugh")
    ],()=>toVillage(true),"shop","嗯",{});
}
routes.bluesky={
    enter(){playCue("gull",.672)},
    html(){return skipButton()+'<div class="subtitles" id="fog-hint">蓝旗升起来了，妈妈的船傍晚到！</div>'},
    hud(s){setText("fog-hint",s.age<2.02?"蓝旗升起来了，妈妈的船傍晚到！":"汽笛响了，灯塔怎么没有回信？")},
    frame(r,t,dt,s){
        if(!s.hailed&&s.age>1.14){s.hailed=true;playCue("horn",.86,1.08)}
        if(s.age>=2.02){
            beaconView(r,t,s.age-2.02,false);
            tintCurtain(book.calm?0:.744*(1-ramp(0,.311,min(s.age-2.02,5.75-s.age))));
            if(s.age>5.75)firstWhistle();
            return;
        }
        const a=book.calm?1:ramp(0,2.26,s.age),u=2.15,z=12.17;
        camera.frame(u-.28+a*.412,2.62-a*.84,z,3.825+.362*a,-.051+.215*a,2.05+4.24*a,1,.506,.447);
        country(r,t,null,true,.061);
        dayFlag(r,t,trs(u,.049,z,Math.PI),1.12);
        tintCurtain(book.calm?0:.74*(1-ramp(0,.32,min(s.age,2.02-s.age))));
    },
    action(id){if(id==="skip")firstWhistle()},leave(){tintCurtain(0)}
};
function shoreWalk(){
    book.dawn.desk=false;
    stopWalking();hideToast();remember();toVillage(true);
}
function restOnSteps(){
    book.dawn.desk=false;landHere(-5.334,1.72,-2.725);
    village.turn=.026;village.focusY=village.y;village.pitch=.38;
    shoreWalk();
}
function townSpotArt(k){
    return ({post:"mail",table:"wheat",oven:"flame",pu:"boat",cat:"cat",bell:"bell",tao:"wrench",tender:"note",slate:"coin",tower:"lamp",tree:"fruit"})[k]||"go";
}
function dayTownHud(){
    const a=village,p=book.dawn,near=a.nearest,pad=townHasPad();
    const context=near&&!a.gesture&&!a.walking?
        action("interact",quayNames[near.key],townSpotArt(near.key),"context"):"";
    const button=(id,title,mark)=>keyButton(id,'<small>'+title+'</small>',mark,"round town-day");
    const stop=a.walking?shoreButton("halt","停步","close","walk-stop"):"";
    return '<div class="map-wash"></div><div class="shore-nav">'+
        button("day-chart","地图","map")+button("day-desk","案板","wheat")+button("day-log","手账","book")+
        (p.heard===2?button("offer",p.order?"已接":"询单","bag"):"")+
        '<i></i>'+button("settings","菜单","wind")+rotateButton()+'</div>'+
        '<div class="side-whisper" id="whisper"></div>'+
        '<div id="cursor" class="fixed-point"><span></span></div>'+
        '<div class="board-bottom">'+(pad?'<div id="walk-pad" role="img" aria-label="移动摇杆，拖动行走，松开停步"><i></i><i></i><i></i><i></i><span></span></div>':
            shoreIcon("focus","镜头回到身后","compass","recenter"))+
        '<div class="center-hud">'+(stop||context)+(a.walking||a.gesture?"":!near&&book.steps<3.52?'<small class="trick">点地面走动 · 滑动看四周</small>':"")+'</div>'+
        keyButton("fly",'<span>'+(a.air?a.fly?"收伞":"撑伞":"跳跃")+'</span>',a.air?"fly":"wind","jump")+'</div>';
}
const sideTalk={
    pu:"三个徒弟，三双沾了油的手……",lin:"新出炉的面包，会有夏天的香气。",tao:"叮，叮。铜片得慢慢敲。",zhu:"听，蓝旗在唱歌。",
    gu:"海雾爬上来啦。",su:"叮当。汽水瓶回来了！",post:"信封上画着一只船。",tender:"船餐 · 今早贴的留言",
    cat:"喵……",slate:"杏派 3 枚　甜卷 2 枚",table:"桌上有四团面、六颗杏。"
};
function dayTownPins(){
    townPins();
    const a=village;
    let key="",dist=Infinity;
    for(const obj of a.anchors){
        const d=pair(a,obj);
        if(!sideTalk[obj.key]||d>4.486||d>=dist||obj.key==="cat"&&d>.55)continue;
        const at=spotProjection(obj);
        if(at.depth<1.112||at.x<view.left+90||at.x>view.w-view.right-90||
            at.y<view.top+117||at.y>view.h-view.bottom-80)continue;
        key=obj;dist=d;
    }
    const time=mod(gameTime,8.6);
    if(!key||a.walking||a.gesture||a.speed>2.6||time>5.87){
        if($("whisper"))$("whisper").style.visibility="hidden";return;
    }
    const at=spotProjection(key);at.y-=44;
    const text=key.key==="pu"&&book.dawn.order?"三块蓝布，三个名字。":sideTalk[key.key];
    setText("whisper",text);positionTag("whisper",at);
}
function callOn(x){
    const loc=dockStops().find(q=>q.key===x);
    if(!loc)return;
    if(stage.key!=="town")shoreWalk();
    followTo(loc,true);
}
function dayTownTap(id){
    if(village.gesture)return;
    if(id==="day-chart")setStage("birdview");
    else if(id==="day-desk")callOn("table");
    else if(id==="day-log")showNotes("prints","town");
    else if(id==="settings")townPage("settings");
    else if(id==="offer")townPage("slip");
    else if(id==="halt"){stopWalking();touchUp()}
    else townAction(id);
}
Object.assign(routes.town,{html:dayTownHud,hud:dayTownPins,action:dayTownTap});
// The same group can be found before or after trial bakes. There is no
// earnings trigger, level requirement or alternate contract for struggling players.
function stopBy(p){
    const key=p.key,d=book.dawn;
    const who=guestKeys.indexOf(key);
    const seen=who>=0&&!!(d.spoke&(1<<who));
    if(who>=0&&!seen){d.spoke|=1<<who;keepToday()}
    if(key==="tree"||key==="mill"||key==="chair"||key==="bell"||key==="tower"){somewhere(key);return}
    if(key==="cat"){patCat();return}
    if(key==="table"||key==="home"){openBoard();return}
    if(key==="lin"){townPage("grandma");return}
    if(key==="tender"||key==="pu"){
        const old=d.heard===2;
        d.heard=2;keepToday();
        if(old){townPage("slip");return}
        dialogue("pu",[
            say("pu","你听，三只小船在打架。一个要大块，一个要脆边，还有一个不肯跟人分。","listen","laugh"),
            say("man","船也会吵架呀？","listen","ask"),
            say("pu","我那三个小徒弟呀！想买三只甜卷，装成一包，出海好揣在怀里。","hand")
        ],()=>townPage("slip"),"quay","听他开价",{anchor:[3.195,13.68,3.192]});
        return;
    }
    if(key==="post"){d.post=true;keepToday();townPage("letter");return}
    if(key==="oven"||key==="slate"||key==="counter"){
        townPage(key);return;
    }
    let lines;
    if(key==="tao")lines=[
        say("tao","新灯泡十一枚，仓里还剩最后一只。我给你留着，收摊时送到店里。","hand"),
        say("tao","按黑板上的价钱，要是再也多卖不出一枚呢？","listen","ask"),
        say("tao","咱们有守灯公约。街坊的生意做到顶了还差一枚，有账为证，就从港里的公款出。","hand")];
    else if(key==="gu")lines=[say("gu","起雾时，船长只看得清两盏浮灯。靠塔上的绞盘，把它们挪到安全的水面上。","hand")];
    else if(key==="zhu")lines=[say("zhu","听说阿浦这一趟要带三个小徒弟出海。刚才还看见他在栈桥上缝饭兜呢。","wave")];
    else lines=[say("su","阿浦刚买走三瓶汽水。说呀，船上有三个饿肚子的小家伙。","hand","laugh")];
    encounter(key,seen||d.order&&key!=="tao"?backChat(key,lines):lines);
}
function encounter(key,lines){
    dialogue(key,lines,shoreWalk,key==="tao"?"quay":key==="lin"?"shop":key==="gu"?"garden":"beach","回头见");
}
// Conversations can be watched hands-free. One tap advances, holding the
// transcript open lets a reader set their own pace.
routes.chat.frame=function(r,t,dt,s){
    conversationsFrame(r,t,dt,s);
    const words=s.lines[s.index].text;
    const take=mixer.speech;
    const ends=take&&take[take.length-1][1];
    const audioEnd=ends?ends[ends.length-1]*.001+.51:0;
    const secs=max(audioEnd,clamp(words.length*.143+1.33,3.55,8.4));
    if(!s.paused&&s.age>secs&&(!mixer.voice||s.age>secs+.853))talkNext(s);
};
const moveTalk=routes.chat.action;
routes.chat.html=s=>talkHtml(s)+keyButton("pause-chat",s.paused?"继续说":"停一下","","skip shore-pause")+
    (mixer.speech&&book.volume?shoreIcon("listen","再听一遍","sound","hear-this"):"");
routes.chat.action=function(id){
    if(id==="pause-chat"){stage.paused=!stage.paused;touchUp();return}
    if(id==="listen"){talkStage(stage);return}
    moveTalk(id);
};
function townPage(leaf){
    stopWalking();remember();
    setStage("doorstep",{leaf});
}
function dockOrder(fromDesk=false){
    const p=book.dawn;
    const words=p.order?"这张订条已经夹在你的烤盘旁。点火前还能把它还给阿浦。":"「我们三个可没人肯分半只。甜卷装一包，手里的活儿就不用停了。」";
    return dayBox("阿浦的船餐",'<div class="job-bag">'+icon("boat")+'<b>三只甜卷</b>'+icon("roll")+icon("roll")+icon("roll")+'</div>'+
        '<div class="job-payment">只收一包 <strong>'+icon("coin")+'8 枚</strong></div>'+
        '<p>'+words+'</p><p class="minor">包里的三只一起结账。其余的点心在店里照常散卖。</p>',
        shoreButton("leave",p.order?"留着订条":"再想想","","light")+
        shoreButton(p.order?"release-order":"take-order",p.order?"退还订条":"接下这单","bag",p.order?"brick":"jade"),398,"order-page");
}
function changeOrder(id,back){
    if(id!=="release-order"&&id!=="take-order")return false;
    const yes=id==="take-order";
    bindShip(yes);
    back();
    toast(yes?"收好订条了。三只甜卷，装一包。":"已把订条还给阿浦。","bag",2.64);
    return true;
}
function doorstepHtml(s){
    const d=book.dawn;
    if(s.leaf==="slip")return dockOrder();
    if(s.leaf==="settings"){
        const item=(id,k,v)=>shoreButton(id,'<b>'+k+'</b><span>'+v+'</span>',"","preference");
        return dayBox("晴岚港",'<div class="choice-list">'+item("sound","声音",book.volume?"开":"关")+
            item("quiet","减弱动效",book.calm?"开":"关")+item("stick","摇杆",["横屏显示","关闭","始终显示"][book.stickMode])+
            item("side","手机顶部",display.side===1?"横放朝左":"横放朝右")+
            item("fidelity","画面",["自动","省电","精细"][book.detail])+
            '</div><p class="minor" id="save-line">'+storageHelp()+'</p><p class="minor">轻点地面走动，点人或物靠近。滑动环顾，捏合调远近。长按跳跃撑伞。</p>',
            shoreButton("title","回封面","home","light")+(port.store?shoreButton("retry","记一笔","book"):"")+shoreButton("leave","继续","go","jade"),407);
    }
    if(s.leaf==="grandma"){
        return dayBox("外婆",'<p>「我把账本搁在窗台上了。小满，今天你来做主。」</p><div class="choice-list">'+
            shoreButton("memory","妈妈怎么认得出咱们家？","heart","preference")+
            shoreButton("price","这回为什么是咱家守灯？","bell","preference")+
            shoreButton("idea","能陪我想一想吗？","book","preference")+'</div>',"");
    }
    if(s.leaf==="letter")return dayBox("海上来信",'<div class="letter-line">我的小店长，</div><p>你画在信纸上的杏花，铜匠已经刻到小铃舌上了。放在我左边口袋里，一走路就叮当响。</p><p>等我回家，一起把它挂上吧。晚饭给我留个座，靠窗那个。</p><div class="hand-sign">想你的船长 · 妈妈</div>',shoreButton("leave","折好信","mail","jade"));
    if(s.leaf==="slate"||s.leaf==="counter"){
        return dayBox("窗边的小黑板",recipePair()+
            '<p>杏派和甜卷都有人要，做多少，收多少。卖掉的贝币留在小满的钱匣里。</p>'+
            '<p class="minor">摊位留言　「阿浦又来借蓝布包了。这回要带三个徒弟！」</p>',
            shoreButton("leave","回街上","wind","light")+shoreButton("bench","案板","wheat","jade"));
    }
    return dayBox("砖炉",'<p>柴火正好够烧一炉。没点火之前，面团都能重新分。</p>'+
        '<p class="minor">火一起来，街坊们就到售卖窗等着了。</p>',
        shoreButton("leave","再逛逛","wind","light")+shoreButton("bench","案板","wheat","jade"));
}
routes.doorstep={
    still:true,html:doorstepHtml,
    frame(r,t,dt,s){
        const a=village;
        const close=s.leaf==="grandma"||s.leaf==="slip";
        if(close){
            const pu=s.leaf==="slip";
            const who=pu?"pu":"lin",b=residents[who];
            camera.frame(b.x,1.3*actorSizes[who],b.z,pu?3.129:.157,.049,2.98,1,view.land?.263:.49,.42);
            country(r,t,{x:b.x,y:0,z:b.z},true,.087);
            const f=showActor(r,who,b.x,heightAt(b.x,b.z),b.z,pu?3.08:.19,dt,
              {action:pu?"hold":"idle",joy:.466,tilt:.09,close:true,snap:true});
            if(pu)r.prop("FoldedBoat",product(parcel(f),trs(0,.006,0,1.06,1.23)));
        }else{
            camera.frame(a.x,a.y+1.08,a.z,a.turn,.356,6.93,.941,.5,.5);
            country(r,t,a,true,.051);pedestrian(r,t,0,a);
        }
    },
    action(id){
        if(id==="leave"){shoreWalk();return}
        if(changeOrder(id,shoreWalk))return;
        if(id==="bench"){callOn("table");return}
        if(id==="title"){homeToTitle();return}
        if(id==="memory")encounter("lin",[say("lin","你妈妈头一回当船长，离岸前，把辫子上的红绸解下来系在了风铃上。","listen"),
            say("lin","她说，从那么远看回来，满岸都是红瓦，只有咱们家的红会动。","hand","laugh")]);
        if(id==="price")encounter("lin",[say("lin","湾里每家铺子轮流守灯。上回轮到咱家，是你妈妈带我去的。","listen"),
            say("lin","灯泡十一枚。街坊这边的收入要是再也上不去了，港里能补一枚。接船上的买卖，就得自己付清。","hand")]);
        if(id==="idea"){
            encounter("lin",onRequest());return;
        }
        if(id==="stick")book.stickMode=(book.stickMode+1)%3;
        if(id==="quiet")book.calm=!book.calm;
        if(id==="side"){
            display.side*=-1;
            if(view.land)screenAction(display.side===1?"screen-left":"screen-right");
        }
        if(id==="fidelity")book.detail=(book.detail+1)%3;
        if(["stick","side","quiet","fidelity","retry"].includes(id)){
            applyComfort();keepToday();
        }
    }
};
// A real bird's-eye view. Avoid assigning destinations to the player.
// They can choose a street and interrupt the walk at any time.
const neighbourhood=[
    ["table","面包房","wheat"],["pu","栈桥","boat"],["tree","杏树林","fruit"],["mill","水磨","wind"],["tower","灯塔","lamp"]
];
routes.birdview={
    enter(){stopWalking();playCue("fold",.821)},
    html(){
        return '<div class="sea-map"></div><div class="map-heading">'+
            shoreIcon("leave","回小镇","back")+'<b>晴岚港</b>'+rotateButton()+'</div>'+
            neighbourhood.map(q=>keyButton("walk-"+q[0],q[1],q[2],"shore-btn fixed-point map-pin",'id="pin-'+q[0]+'"')).join("")+
            '<div id="my-dot" class="fixed-point">'+icon("heart")+'</div>'+
            '<div class="map-key">'+icon("heart")+'小满　·　点地名走过去</div>';
    },
    frame(r,t,dt,s){
        const zone=centreScreen(51,32,.5,.498);
        const zoom=min((zone.width-18)/44.18,(zone.height-12)/28);
        frameAt(.098,.18,3.68,-.001,1.14,38.15,zoom,zone);
        country(r,t,null,true,.058);
        const a=village;
        s.pins=neighbourhood.map(q=>spotProjection(pieStalls.find(b=>b.key===q[0])));
        s.here=camera.project(a.x,a.y+1.112,a.z);
    },
    hud(s){
        const w=view.w-view.left-view.right,h=view.h-view.top-view.bottom;
        const a=clamp(w*.15,41,55);
        for(let i=0;i<s.pins.length;i++){
            const p=s.pins[i];
            p.x=clamp(p.x,view.left+a,view.w-view.right-a);
            p.y=clamp(p.y,view.top+75,view.h-view.bottom-53);
            if(i===0&&h<259)p.x=clamp(p.x,view.left+151,view.w-view.right-151);
            if(i===3)p.x=min(p.x,s.pins[0].x-(w<352?82:103));
            if(i===2)p.x=max(p.x,s.pins[0].x+(w<352?82:103));
            if(i===1)p.y=max(p.y,s.pins[0].y+55);
            if(i===4){
                p.x=max(p.x,s.pins[1].x+(w<352?80:101));
                p.y=min(view.top+h-52,max(p.y+12,s.pins[2].y+54));
            }
            if(h<296&&i===0)p.y=min(p.y,view.top+h*.445);
            p.x=clamp(p.x,view.left+41,view.w-view.right-41);
            positionTag("pin-"+neighbourhood[i][0],p);
        }
        positionTag("my-dot",s.here);
    },
    action(id){
        if(id==="leave"){if(stage.fromTable)openBoard();else shoreWalk();return}
        if(id.indexOf("walk-")===0)callOn(id.slice(5));
    }
};
