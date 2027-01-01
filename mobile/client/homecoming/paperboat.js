// The ink on the back. A short beat, then control on the jetty. The folded
// boat and the competing flag remain accessible from the dock after skipping.
const letterAtSea=say("lan","咦？这小船里，还写着字呢。");
const nextCall=say("lan","那，等我下次靠岸，咱们上哪儿吃早饭呀？");
const promiseTable=say("man","咱们把桌子摆到海边。纸上的人，我一个都要请！");
const theatreMail=say("gu","你也想骑灯鲸送信？可我的戏单都印好了！");
const offerFlag=say("gu","来，比比谁给码头挣的运费多。赢的，今晚飞！");
const weighAnchor=say("tao","起锚喽！");
const lastCall=say("lan","小满！");
const lastSeat=say("lan","妈妈是最后一个下船的，记得给我留把椅子啊！");
const shoutBack=say("man","给你留着呢！就挨着我这把！");
const chairDeal=say("gu","帮我捎上戏单吧！灯绸铺一丈，我借你一把椅子。");
const blueNotice=say("lin","昨晚呀，家家户户都点了灯。");
const apprenticeNotice=say("lin","可码头上守夜的孩子，哪儿看得见呢。");
const oldWheel=say("lin","我呀，好久没见过风车开花了。");
const clothUnder=say("lin","那底下，藏着我年轻时候的第一辆餐车。");
const oneGuest=say("lin","你看，第一位客人来啦。");

inkPaths.whale='<path d="M6 13C7 4 23 4 24 16Q28 10 31 14L28 18L30 22Q26 23 23 20C18 28 2 26 2 17Q2 13 6 13Z"/><path d="M2 17Q10 22 16 17Q15 22 19 22M13 5Q11 1 8 3M14 5Q16 1 20 3"/><circle cx="8" cy="14" r="1.3" fill="currentColor"/>';
inkPaths.flag='<path d="M7 29V4M7 6L27 3L24 11L27 17L7 20Z" class="fill"/><path d="M2 29H14"/>';
inkPaths.hook='<path d="M15 2V8M8 8H22V15L15 20L8 15Z" class="fill"/><path d="M15 20C15 22 10 22 10 26C10 32 22 31 22 24"/>';
inkPaths.oil='<path d="M16 3C11 11 6 15 6 20A10 10 0 0 0 26 20C26 15 21 10 16 3Z"/><path d="M11 20Q11 24 15 25"/>';
inkPaths.flower='<path d="M16 8C5-4-4 15 8 16C-4 27 15 36 16 24C27 36 36 17 24 16C36 5 17-4 16 8Z"/><circle cx="16" cy="16" r="4" class="fill"/>';
function chapterSheet(){
    const area=safeFrame(),rail=area.w>=342&&area.h<424,compact=area.h<379;
    const titles=["十岁的约定","清晨的送别","两个心愿"];
    const lines=["昨夜归航 · 风铃面包房","今日早市 · 栈桥上的纸船","今晚首航 · 灯鲸邮局"];
    return dayBox("分章试玩",'<div class="play-leaves">'+titles.map((title,i)=>
        keyButton("chapter-"+(i+1),'<span><b><i>第'+["一","二","三"][i]+'章</i>'+title+'</b><small>'+lines[i]+'</small></span>'+icon("go"),
        ["lamp","boat","whale"][i],"play-leaf")).join("")+
        '</div><p class="minor">分章使用示例进度，不覆盖主线。'+(compact?"":"回封面就能接着原来的故事。")+'</p>',
        compact?"":shoreButton("leave","回封面","back","jade"),rail?663:417,rail?"rail-menu":"");
}
routes.contents={
    still:true,frame:birthdayCover,html:chapterSheet,
    action(id){
        if(id==="leave")setStage("cover");
        else if(/^chapter-[123]$/.test(id))tryChapter(Number(id.slice(-1)));
    }
};
function pictureTop(chapter,name){
    return '<div class="chapter-top"><small>'+icon("wheat")+' 第'+chapter+'章 '+icon("wheat")+'</small><b>'+name+'</b></div>';
}
function shipLedger(){
    return '<div class="scribble"><div class="book-date">昨夜　·　港口共募</div>'+
        '<div class="guest-list">'+[["陶叔","6"],["阿穗","5"],["阿浦和三个徒弟","4"],["花铺阿珠","3"],["顾先生","2"]].map(a=>
        '<span>'+a[0]+'</span><i></i><strong>'+a[1]+' 枚</strong>').join("")+
        '</div><div class="quay-total">合计　20 枚</div><p>“别跟小寿星说。赶得上吹蜡烛就好。”</p></div>';
}
function seaDuo(r,t,dt,s,zoom){
    const panel=centreScreen(55,76,.5,.483),a=s.age;
    if(s.part===3){
        // Keep the hand-drawn card above their hats or alongside them.
        const {w,h,l,t}=safeFrame(),card=invitationsAt();
        if(card.along){panel.x=l+w*.733;panel.width=w*.514}
        else{
            const rest=t+h-83-(card.top+card.height+7);
            panel.height=max(86,rest);
            panel.y=card.top+card.height+panel.height*.459;
        }
    }
    const motion=book.calm?0:ramp(0,4.23,a);
    const z=21.072;
    frameAt(3.174,1.211,z,3.014+.119*motion,.126-.089*motion,4.19,
        min(panel.width/2.23,panel.height/2.21)*zoom,panel);
    country(r,t,{x:3.2,y:.052,z},true,.186);
    const speaking=who=>s.line&&s.line.who===who?mouth(a-s.since,s.line.text):{};
    const girl=showActor(r,"man",3.661,.052,z,4.033,dt,Object.assign({
        action:"hold",close:true,tilt:.186,joy:.389,eyes:.28,wonder:.535,turn:.23,
        phase:mod(t*.232,1),snap:a<.2
    },speaking("man")));
    showActor(r,"lan",2.646,.052,z+.165,2.165,dt,Object.assign({
        action:s.part>1?"listen":"idle",close:true,joy:.495,eyes:-.45,
        turn:-.222,tilt:.184,lean:.147,hope:.655,snap:a<.2
    },speaking("lan")));
    const paper=s.part>0?"FoldMail":"FoldedBoat";
    r.prop(paper,product(parcel(girl),trs(0,.06,.046,.204,paper==="FoldMail"?1.292:1.318,.137,.082)));
    kitten(r,4.266,.058,z-.213,3.731,0,.61,.851);
}
function openPaper(s){
    if(s.part)return;
    s.part=1;s.start=s.age;hush();playCue("notepaper",.978);touchUp();
}
function turnLetter(s){
    if(s.part!==1)return;
    s.part=2;s.start=s.age;playCue("fold",.82);tellOnce(s,nextCall);touchUp();
}
// The back of the pledge sheet. Nine pairs of chairs drawn before the
// audience sees a single reel of silk. The same little sketch is kept in the log.
function firstInvitation(){
    let places="";
    for(let j=0;j<9;j++){
        const x=38+26.7*j;
        for(let k=0;k<2;k++){
            const y=(k?100:52)+2.2*sin(j*1.97+k);
            places+='<g transform="translate('+x.toFixed(1)+' '+y.toFixed(1)+') rotate('+round(8*sin(j*3.58+k))+')">'+
                '<path d="M-7 9L-8-5Q0-9 8-6L7 9M-7 3H7" fill="'+(k?"#f7bf58":"#80c4ba")+'"/></g>';
        }
    }
    return '<svg class="invitation" viewBox="0 0 320 169" width="320" height="169" role="img" aria-label="长夏节来吃早饭，早班晚班各九个人。桌边另留一把船锚椅。">'+
        '<path fill="#fff3ce" stroke="#cb874b" d="M3 2L317 5L319 166L5 168Z"/>'+
        '<g fill="#c58447" opacity=".13"><path d="M3 2L174 83L319 166L182 95Z M157 2L164 166L154 166Z M0 75L317 82L317 89Z"/></g>'+
        '<g stroke-linejoin="round" stroke-linecap="round" stroke-width="1.9" stroke="#925530" fill="none">'+
        places+'<path d="M21 65L270 62L271 89L24 91Z" fill="#fffcf1"/>'+
        '<path d="M283 60Q285 54 306 58L304 85H283L280 88L304 89" fill="#94c7b5"/>'+
        '<path d="M294 63V78M287 71Q294 84 301 70M290 66H298" stroke="#184b4e"/>'+
        '<path stroke="#c6553a" stroke-width="3" stroke-dasharray="3 7" d="M23 69L269 67M25 87L268 85"/>'+
        '<path stroke="#449491" d="M13 117Q24 126 35 117Q44 125 54 119M270 108Q281 117 292 108Q300 115 310 110"/>'+
        '<g stroke="#de7226" fill="#ffce55"><circle cx="41" cy="26" r="10"/>'+
        '<path d="M24 27H17M42 12V8M54 15L58 10M28 17L22 13M55 26H65"/></g>'+
        '<path d="M245 27Q257 11 264 25Q270 16 282 21M268 36Q274 27 280 34Q286 26 294 28" stroke="#307979"/>'+
        '<g fill="#d58946"><path d="M44 80Q45 69 57 73Q64 73 65 80Z M136 80Q140 68 154 73L158 79Z M231 80Q231 72 241 72Q251 73 251 80Z"/></g>'+
        '<path d="M97 74L98 82H111L112 74Z M187 73L188 82H201L202 74Z" fill="#86c5b6"/>'+
        '<path d="M19 151L27 158L44 158L53 149Z M33 149V129L23 147Z M37 149V135L48 148Z" fill="#e87a52"/></g>'+
        '<text x="154" y="34" text-anchor="middle" font-family="Bell,serif" font-size="22" fill="#953921">长夏节来吃早饭</text>'+
        '<text x="157" y="136" text-anchor="middle" font-weight="bold" font-size="17" fill="#23554a">早班九个　晚班九个</text>'+
        '<text x="298" y="157" text-anchor="end" font-size="13" fill="#974831">邮船靠岸的清早　·　小满</text></svg>';
}
function invitationsAt(){
    const {w,h,t,l}=safeFrame(),along=w>h*1.17||h<379;
    const width=along?min(w*.467,412,h*1.31):min(w*.891,417,h*.613);
    const height=width*.528;
    const top=t+(along?(h-height)*.313:56);
    return {along,left:l+(along?w*.029:(w-width)*.5),top,width,height};
}
function inviteBack(){
    const c=invitationsAt();
    return '<div class="breakfast-invite'+(book.calm?' quiet':'')+'" style="'+
        areaCSS(c.left,c.top,c.width,c.height)+'">'+firstInvitation()+'</div>';
}
function theatreChallenge(r,t,dt,s,u){
    const c=centreScreen(49,79,.5,.48),k=book.calm?.62:ramp(0,7.71,u);
    const close=u>=3.996;
    const angle=close?3.451:3.198;
    if(close)frameAt(3.687,1.438,21.511,angle,.082,4.551,min(c.width/2.03,c.height/2.18),c);
    else frameAt(3.235,1.945,21.836,angle,.051,8.94,min(c.width/(5.637-.85*k),c.height/5.58),c);
    country(r,t,{x:3.2,y:.056,z:21.28},true,.25);
    const m=trs(3.154+.577*cos(t*.509),3.14+.148*sin(t),23.884,1.817,.385,.045,-.103);
    lanternBody(r,t,m,t,41,1,0);
    const action=close?"hand":"hold";
    const gu=showActor(r,"gu",3.028,.056,21.648,2.273,dt,Object.assign({
        close,action,joy:.677,turn:.247,tilt:.094,phase:mod(t*.437,1),snap:u<.12
    },mouth(s.age-s.since,s.line.text)));
    if(!close)r.prop("Playbill",product(parcel(gu),trs(0,-.022,.023,.007,1.079,-.232+.059*sin(2.122*t))));
    const girl=showActor(r,"man",4.076,.056,21.538,4.199,dt,{
        close,action:"hold",hope:.733,wonder:.853,tilt:-.134,turn:.247,snap:u<.1});
    r.prop("FoldMail",product(parcel(girl),trs(0,.051,.035,.193,1.223)));
    kitten(r,4.633,.061,21.215,3.841,0,.477);
    tintCurtain(book.calm?0:.733*(1-ramp(0,.341,min(u,abs(u-3.996),8.087-u))));
}
function paperStory(s){
    if(s.part===1){
        return dayBox("纸船里的客人",shipLedger(),
            shoreButton("turn","翻到背面","mail","jade"),368,"paper-scrap");
    }
    return skipButton()+(!s.part?pictureTop("二","清晨的送别"):"")+
        '<div class="subtitles postal-line" id="story-line"></div>'+
        (s.part===3?inviteBack():"");
}
routes.paperboat={
    enter(s){s.part=0;cue("dawn","harbor",.248);playCue("gull",.516);tellOnce(s,letterAtSea)},
    html:paperStory,hud:screenLine,leave:endShot,
    frame(r,t,dt,s){
        const u=s.age-(s.start||0);
        if(!s.part&&u>4.64)openPaper(s);
        else if(s.part===2&&u>4.755){s.part=3;tellOnce(s,promiseTable);playCue("notepaper",.67);touchUp()}
        else if(s.part===3&&u>9.49){
            s.part=4;tellOnce(s,theatreMail);
            playCue("tidebell",.453);touchUp();
        }
        if(s.part===4){
            const y=u-9.49;
            if(y>=8.087){voyageTurn("cargo",{whistle:true});return}
            if(y>=3.996)tellOnce(s,offerFlag);
            theatreChallenge(r,t,dt,s,y);return;
        }
        seaDuo(r,t,dt,s,s.part===3?1.038:1);
        if(!s.part)softCut(s,0);
        else if(s.part===3)tintCurtain(book.calm?0:ramp(9.16,9.48,u));
    },
    action(id){
        const s=stage;
        if(id==="skip")voyageTurn("cargo",{whistle:true});
        if(id==="turn"||id==="leave")turnLetter(s);
    },
    up(p){if(!stage.part&&!p.button)openPaper(stage)}
};
function bannerAt(r,t,m,flying=true){
    const a=book.calm?0:flying?.106*sin(t*2.944):0;
    r.prop("EarBanner",product(m,trs(0,0,0,a,1,.017,.038*cos(t*3))));
}
function leavingShip(r,t,s,dt,k){
    const wave=t*1.1;
    const base=trs(2.994+12.143*k,-.361+.057*sin(wave),26.317+3.354*k,
        .088-.412*k,1.021,.016*cos(wave),.014*sin(wave));
    r.prop("Ferry",base);
    const p=point(base,2.075,1.267,-.346);
    const a=atan2(3.34-p[0],22.2-p[2]);
    const moving=s.line===lastSeat||s.line===lastCall;
    showActor(r,"lan",p[0],p[1],p[2],a,dt,Object.assign({action:"wave",phase:mod(t*.52,1),
        close:s.age<10,joy:.921,snap:s.age<.23,turn:.05,tilt:.061,noShadow:true},
        moving?mouth(s.age-s.since,s.line.text):{}));
    const supplies=book.voyage.boxes.filter(Boolean);
    for(let i=0;i<supplies.length;i++)r.prop("TartCrate",product(base,trs(-2.698,1.273,(i-1)*.576,0,.639)));
    bannerAt(r,t,product(base,trs(2.84,1.274,-.212,Math.PI,1.086)));
    if(!book.calm)for(let i=0;i<5;i++){
        const u=mod(t*.637+i*.2,1);
        const pt=point(base,-2.85-(1.85+3.1*k)*u,-.035,-1.08-.837*u);
        r.disc(trs(pt[0],-.32,pt[2],.017,1.296*u),[1,1,.873,.344*(1-u)]);
    }
    return p;
}
function sendOff(r,t,dt,s){
    const a=s.age;
    if(a>=15.8){voyageTurn("moonrise");return}
    const k=ramp(4.39,18.64,a),u=book.calm?0:ramp(1.4,9.02,a);
    const panel=centreScreen(39,64,.5,.50);
    if(a>2.47&&a<4.32)tellOnce(s,lastCall);
    if(a>4.32&&a<10.42)tellOnce(s,lastSeat);
    if(a>10.42)tellOnce(s,shoutBack);
    if(a>12.31&&!s.horn){playCue("horn",.932);s.horn=true}
    if(a<2.48){
        frameAt(3.53,1.661,26.1,3.061,.091,10.82,min(panel.width/7.64,panel.height/5.26),panel);
    }else if(a<10.39){
        frameAt(5.114+12.114*k,2.165,25.626+3.96*k,3.646-.359*u,.019,5.142,
            min(panel.width/2.423,panel.height/2.71),panel);
    }else if(a<12.67){
        frameAt(3.29,1.065,22.41,.738,.116,3.522,min(panel.width/1.756,panel.height/1.838),panel);
    }else{
        const c=ramp(12.67,15.8,a);
        frameAt(5.67+3.132*c,1.571,23.402+c*2.31,2.034+.114*c,.214,15.11,
            min(panel.width/(11.3+5.104*c),panel.height/(7.71+1.767*c)),panel);
    }
    country(r,t,null,true,.161);
    const p=leavingShip(r,t,s,dt,k);
    const side=atan2(p[0]-3.29,p[2]-22.41);
    const man=showActor(r,"man",3.29,.052,22.41,side,dt,Object.assign({action:"wave",phase:mod(t*.751,1),
        close:a>10.43,joy:.92,hope:.853,turn:-.1,tilt:-.081},
        s.line===shoutBack?mouth(s.age-s.since,s.line.text):{}));
    if(book.coins||goldenSail(book)){
        r.prop(goldenSail(book)?"GoldenSail":"Coin",product(man.bone("HandR"),trs(0,-.034,0,0,.925)));
    }
    kitten(r,3.883,.052,22.47,side,0,.37);
    softCut(s,0,2.47,10.39,12.67,15.81);
}
routes.farewell={
    enter(s){cue("coda","harbor",.338);tellOnce(s,weighAnchor);playCue("gust1",.37)},
    html:postcard,hud:screenLine,frame:sendOff,leave:endShot,
    action(id){if(id==="skip")voyageTurn("moonrise")}
};
// A first look at the two people who want a little of tonight's light.
// Neither of the two letters is marked as a quest, or required to fly.
function borrowSeats(r,t,dt,s){
    const k=s.age-9.65,d=centreScreen(78,92,.5,.492);
    const f=book.calm?.61:ramp(.123,4.753,k);
    frameAt(3.387,1.153,21.532,3.302+.127*f,.138,5.32,
        min(d.width/(3.381-.569*f),d.height/(2.91-.33*f)),d);
    country(r,t,{x:3.4,y:.05,z:21.51},true,1.527);
    beginPaint(r);
    if(s.line!==chairDeal){tellOnce(s,chairDeal);playCue("fold",.771)}
    const gu=showActor(r,"gu",2.947,.056,21.681,2.564,dt,Object.assign({
        close:true,action:"hold",joy:.815,turn:.244,tilt:.163,phase:mod(t*.32,1),snap:k<.161
    },mouth(k,chairDeal.text)));
    r.prop("Playbill",product(parcel(gu),trs(0,-.022,.023,.007,1.079,-.232+.059*sin(2.122*t))));
    showActor(r,"man",4.127,.056,21.537,4.227,dt,{
        action:"listen",close:true,joy:.716,hope:.748,wonder:.623,
        tilt:-.178+.051*cos(6*k),turn:.219,snap:k<.187});
    for(let j=0;j<4;j++){
        const x=3.315-j*.787,z=20.952+.166*j,a=2.926+.226*j;
        r.prop(j?"SideChairLo":"SideChair",trs(x,.056,z,a,.898));
        r.disc(trs(x,.064,z,a,.406,0,0,1,.342),[.112,.097,.132,.451]);
        if(j===1)r.prop("MillLight",trs(x,.496,z,a,.821));
    }
    kitten(r,3.363,.493,20.986,3.751,0,.414,.81);
    finishPaint(r);
    softCut(s,9.65,14.784);
}
function eveningRide(r,t,dt,s){
    if(s.age>=14.784){voyageTurn("ribbons",{first:true});return}
    if(s.age>=9.65){borrowSeats(r,t,dt,s);return}
    if(s.age>4.37)tellOnce(s,apprenticeNotice);
    const wide=centreScreen(58,69,.5,.514),night=1.20+.479*ramp(0,9.63,s.age);
    const f=book.calm?.4:ramp(0,9.64,s.age),close=s.age<4.4;
    if(close)frameAt(-1.92,1.245,.562,.436-.12*f,.019,3.862,
        min(wide.width/2.216,wide.height/1.86),wide);
    else frameAt(3.37,2.514,18.46,3.532-.46*f,.282,17.521,
        min(wide.width/11.19,wide.height/7.77),wide);
    country(r,t,close?{x:-1.92,y:0,z:.562}:null,true,night);
    if(close){
        const lin=showActor(r,"lin",-2.361,heightAt(-2.361,.56),.56,.971,dt,
            Object.assign({action:"listen",joy:.144,close:true,turn:.039,tilt:.036},mouth(s.age-s.since,s.line.text)));
        showActor(r,"man",-1.432,heightAt(-1.432,.755),.755,-1.033,dt,
            {action:"hold",joy:.338,close:true,turn:-.187,tilt:.117,snap:s.age<.17});
        r.prop("MillLight",product(lin.bone("HandR"),trs(0,-.51,.07,0,.736)));
    }else{
        const p=trs(3.38,2.471+.19*sin(t),19.932,-1.808,.56,.023,.102);
        lanternBody(r,t,p,t*.958,70,.871,.13);
        for(let j=0;j<3;j++)r.prop("FoldedBoat",trs(2.32+j*.58,.068,21.814,.67*j,1.112));
        if(!s.called){playCue("tidebell",.713);s.called=true}
    }
    softCut(s,0,4.39,9.65);
}
routes.moonrise={
    enter(s){cue("nocturne","harbor",.264);tellOnce(s,blueNotice)},
    frame:eveningRide,hud:screenLine,leave:endShot,
    html:()=>postcard()+pictureTop("三","两个心愿"),
    action(id){if(id==="skip")voyageTurn("ribbons",{first:true})}
};
