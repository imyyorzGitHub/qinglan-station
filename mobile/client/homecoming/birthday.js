// The same birthday table is waiting before the news, at the missed call,
// and after a successful crossing. The real-time clock never decides a sale.
const promiseLine=say("lan","十岁的蜡烛，说好了，咱俩一起吹。");
const letterLine=say("man","今晚妈妈的邮船就到家啦！");
const hailLine=say("su","小满！");
const troubleLine=say("su","坏了，灯塔的灯泡烧了！");
const mistLine=say("su","海雾就要上来了，没灯，邮船可进不了港啊！");
const fitLine=say("tao","十枚，够了！我这就去装灯泡！");
const onwardLine=say("lan","小满，退潮了。妈妈得跟船走了。");
const sorryLine=say("lan","对不起，没赶上你的生日。");
const birthdayLine=say("lan","十岁啦，小满。");
function tellOnce(s,line){
    if(s.line===line)return;
    s.line=line;s.since=s.age;
    sayLine(line.who,line.text);
}
function endShot(){hush();tintCurtain(0)}
function softCut(s,...times){
    const edge=min(...times.map(x=>abs(s.age-x)));
    tintCurtain(book.calm?0:.78*(1-ramp(.0,.31,edge)));
}
function screenLine(s){
    const label=s.line;
    setText("story-line",s.tagline||(label?actorName[label.who]+"　"+label.text:""));
}
function postcard(s){
    return skipButton()+'<div class="subtitles postal-line" id="story-line"></div>';
}
function sunDeck(r,t,night){
    r.start(t,night?.95:.208,night?.785:0);
    r.backdrop();vista(r,t);
    r.prop("BirthdayDeck",trs(0,0,0));
    // Distant fishing boats behind the rail.
    r.prop("YachtLo",trs(-4.87,-.386+.055*sin(t*1.04),-10.76,.318,.77,.033*sin(t)));
    r.prop("SkiffLo",trs(6.62,-.273+.053*cos(.86*t),-8.6,-.38,.63,.022*cos(t)));
    if(night){
        for(let i=-7;i<=7;i++){
            const u=i*.28;
            const h=2.74+.58*u*u/5.76;
            r.prop("FirstStar",trs(u,h,-1.52,0,3.37));
            lampHalo(r,u,h,-1.509,.183,.9);
        }
    }
}
function setPlaces(r,t,showGift){
    r.prop("ThreePlaces",trs(0,0,0));
    for(const side of [-1,1]){
        r.prop(side>0?"CaptainChair":"SideChair",trs(.772*side,0,-.935,-.19*side));
        r.disc(trs(.772*side,.008,-.935,0,.525,0,0,1,.43),[.23,.106,.052,.486]);
    }
    const porcelain=(x,z,a)=>{
        r.disc(trs(x,.802,z,0,.218,0,0,1,.198),[.25,.085,.03,.53]);
        r.prop("PlaceSetting",trs(x,.803,z,a,.934));
    };
    porcelain(-.75,-.113,.235);porcelain(.696,-.128,-.294);
    porcelain(-.582,.287,2.79);
    r.disc(trs(0,.805,0,0,.464,0,0,1,.434),[.231,.102,.053,.6]);
    r.prop("SunCake",trs(0,.807,0));
    if(showGift)r.prop("GoldenSail",trs(0,1.044,-.174,.243,1.152));
}
function wicks(r,t,s,light,whole=1,alone=false){
    const dots=[];
    for(let i=0;i<5;i++){
        const x=(i-2)*.105;
        for(let side=0;side<2;side++){
            const z=side?-.081:.094;
            const h=1.043;
            const tall=side?1.18:.94;
            const y=h+.133*tall;
            r.prop("WishStick",trs(x,h,z,i*2.38,1,0,0,tall,1),side?[.41,1.12,1.62,0]:STYLE);
            if(!light)continue;
            const when=alone?(side?Infinity:7.624+.128*i):
                s.puffs&&s.puffs[i]!==undefined?s.puffs[i]+(side?.352:0):Infinity;
            const since=s.age-when;
            const m=whole*(1-ramp(.0,.213,since));
            const flicker=sin(t*9.+side*3.+i*2.287)*.088;
            if(m>.013){
                const air=since>-.15?ramp(-.15,.15,since):0;
                r.prop("WishFire",trs(x,y,z,.047,1.06*m,-.197-.98*air,flicker-.42*air,(.93+flicker)*m,m));
                lampHalo(r,x,y+.034,z+.004,.13+.038*flicker,.81*m);
            }else if(since<1.46&&since>=0&&!book.calm){
                const drift=ramp(.2,1.46,since);
                r.disc(trs(x+.038*sin(t*5+i)*drift,y+.31*drift,z-.08*drift,camera.yaw,
                    .016+.051*drift,Math.PI*.5-camera.look[4],-.21,1,.093),[.898,.938,1.,.52*(1-drift)]);
            }
            if(!side)dots.push(camera.project(x,y+.012,z));
        }
    }
    s.dots=dots;
}
function tablePeople(r,t,dt,s,mode){
    const full=mode==="both"||mode==="picture";
    const empty=mode==="empty",post=mode==="morning",portrait=mode==="picture";
    const blow=s.breath===undefined?0:1-ramp(.05,.79,s.age-s.breath);
    const speech=s.line||{};
    const face=(id)=>speech.who===id?mouth(s.age-s.since,speech.text):{};
    const x=full?-.349:-.403;
    const turn=empty?ramp(5.66,7.07,s.age)*(1-.78*ramp(7.13,8.03,s.age)):.0;
    const hold=post||mode==="cover";
    const joy=empty?.0:blow?.174:post?.26+.573*ramp(1.16,2.196,s.age):mode==="cover"?.251+.59*ramp(.38,.91,sin(t*.929)):portrait?.89:.293;
    const girl=showActor(r,"man",x,0,-.629,full?.28:empty?.341+.318*turn:.33,dt,Object.assign({
        close:true,action:hold?"copper":empty?"idle":portrait?"cheer":"listen",
        snap:s.age<.09||hold,phase:portrait?ramp(.0,1.68,s.age):hold?mod(.206*t,1):undefined,once:portrait,
        tilt:empty?.197-.163*turn:hold?.195:.138,turn:full?.106:empty?.136+.317*turn:.084,cock:empty?.116:-.06,
        joy,worry:empty?.912:0,hope:post?.51:0,
        eyes:empty?.177+.554*turn:hold?.022:.425,up:empty?-.514+.537*turn:hold?-.613:-.295,
        pitch:.092*blow,purse:blow,mouth:.12+.62*blow
    },face("man")));
    if(hold)r.prop("ShipMail",product(parcel(girl,true),trs(.0,.082,.037,-.043,1.146,.407,.019)));
    else r.prop("ShipMail",trs(.594,.835,.296,.283,.815,-Math.PI*.5));
    if(full){
        const reply=s.breath===undefined?0:ramp(.17,.36,s.age-s.breath)*(1-ramp(.46,1.09,s.age-s.breath));
        showActor(r,"lan",.387,0,-.695,-.452,dt,Object.assign({
            close:true,action:portrait?"wave":"listen",snap:s.age<.09,
            phase:portrait?ramp(0,2.14,s.age):undefined,once:portrait,
            tilt:.152,turn:-.099,cock:.046,joy:portrait?.81:.238+.531*(1-ramp(.821,2.08,s.age))-.194*reply,
            eyes:-.493,up:-.238,lean:.037,pitch:.113*reply,purse:reply,mouth:.055+.584*reply
        },face("lan")));
        if(portrait)showActor(r,"lin",-.97,0,-.684,.393,dt,
            {action:"idle",turn:.17,tilt:.063,joy:.76,close:true,snap:true});
    }
    if(!full)kitten(r,-.966,.8,-.114,1.02,0,.27,.82);
}
// A modest perspective on a real diorama. Portrait keeps the cake
// centred, landscape leaves the entire left third clear for the title.
function birthdayCover(r,t,dt,s){
    const v=safeFrame(),wide=view.land;
    const slot=centreScreen(0,0,wide?.697:.5,wide?.55:.58);
    const scale=wide?min(v.w*.592/2.52,v.h/2.363):min(v.w/2.038,v.h*.488/1.836);
    frameAt(-.09,1.264,-.13,.07+(book.calm?0:.056*sin(t*.296)),.164,4.85,scale,slot);
    sunDeck(r,t,false);setPlaces(r,t,false);
    tablePeople(r,t,dt,s,"cover");
    wicks(r,t,s,false);
}
function introMorning(){
    if(book.story)return;
    setStage("bluesky");
}
routes.intro={
    enter(s){cue("dawn","harbor",.304);playCue("letter",.98);tellOnce(s,letterLine)},
    html:postcard,hud:screenLine,leave:endShot,
    action(id){if(id==="skip")introMorning()},
    frame(r,t,dt,s){
        const a=s.age;
        if(a>9.08){introMorning();return}
        const c=centreScreen(31,72,.5,.48);
        if(a<3.69){
            const u=book.calm?.66:ramp(.0,3.68,a);
            frameAt(-.238,1.202,-.12,.308-u*.28,.334-.242*u,4.11,
                min(c.width/1.99,c.height/1.76)*(1+.224*u),c);
            sunDeck(r,t,false);setPlaces(r,t,false);tablePeople(r,t,dt,s,"morning");wicks(r,t,s,false);
        }else{
            if(s.line!==promiseLine){tellOnce(s,promiseLine);playCue("gull",.69)}
            const u=book.calm?.49:ramp(3.67,8.76,a);
            const k=.22+.09*u;
            const x=lerp(-23.61,3.105,k),z=lerp(33.65,26.24,k);
            frameAt(x+2.149,2.408,z-.452,3.346-.267*u,.074-.11*u,3.212,
                min(c.width/1.257,c.height/1.38)*(.95+.22*u),c);
            r.start(t,.254,0);r.backdrop();vista(r,t);
            const base=sailHome(r,t,k),p=point(base,2.141,1.266,-.491);
            showActor(r,"lan",p[0],p[1],p[2],3.309,dt,Object.assign({action:"wave",phase:clamp((a-3.67)/3.62),
                once:true,turn:.04,close:true,joy:.243+.536*ramp(5.42,6.76,a),snap:true,tilt:.018},mouth(a-s.since,s.line.text)));
            birds(r,t,true);
            if(a>8.11&&!s.alert){s.alert=true;playCue("runner",.84);cue("","harbor",.1)}
        }
        softCut(s,0,3.69,9.08);
    }
};
function firstWhistle(){
    tintCurtain(0);book.story=3;
    landHere(-3.01,2.75,-2.41);
    village.turn=.424;village.focusY=village.y;village.pitch=.341;
    remember();
    dialogue("su",[
        say("su","新灯泡三十枚。港里凑了二十，还差十枚！","hand","worry"),
        say("su","明早邮船得去外岛送信。错过今晚，下次靠港就得等一个月。","listen","worry"),
        say("man","咱家的砖炉还热着呢！","hand","laugh"),
        say("su","四团面，六颗杏。这一炉，能挣够十枚吧？","hand","ask"),
        say("man","柴只够一炉，得卖够十枚换灯泡。妈妈说好要陪我过生日的！","listen")
    ],()=>toVillage(true),"shop","收好信",{anchor:[-1.19,1.34,.158]});
}
function runnerShot(r,t,dt,s){
    const a=s.age;
    // Decelerate over the last half second. The stride is measured on
    // the Godot skeleton, not stepped from a fixed frame counter.
    const u=min(a,2.58),brake=clamp((u-2.04)/.54);
    const length=3.93*(u-.27*brake*brake);
    const left=3.93*2.31-length;
    const x=-.48+.524*left,z=1.828+.852*left;
    const h=heightAt(x,z),yaw=3.693+.524*ramp(2.,2.77,a);
    const c=centreScreen(42,74,.5,.46);
    const near=book.calm?.656:ramp(.6,2.94,a);
    if(a<2.63){
        frameAt(x,h+1.028,z,3.47+.333*near,.12-.09*near,4.11,
            min(c.width/1.96,c.height/2.31)*(.86+.32*near),c);
    }else{
        frameAt(x,h+1.356,z,4.537-.272*ramp(2.63,5.81,a),.021,2.3,
            min(c.width/1.16,c.height/1.23),c);
    }
    country(r,t,{x,y:h,z},true,.353);
    const phase=length/(2.5495*actorSizes.su);
    if(s.lastFoot!==floor(phase*2)&&a<2.45){
        s.lastFoot=floor(phase*2);playCue("walk"+(1+s.lastFoot%4),.952,1.193);
    }
    const moving=a<2.39;
    const messenger=showActor(r,"su",x,h,z,yaw,dt,Object.assign({
        action:moving?"run":"copper",arms:"copper",phase:moving?mod(phase,1):mod(.46+a*.17,1),
        close:true,snap:moving||a>2.63,turn:.046,eyes:.17,tilt:-.011,worry:.924,beat:.35,
        pitch:.104*(1-ramp(2.18,3.58,a)),wonder:.231
    },mouth(a-s.since,s.line.text)));
    r.prop("BlownBulb",product(parcel(messenger),trs(.033,-.051,.031,.049,.655,.59,.728)));
}
routes.bluesky={
    enter(s){cue("","harbor",0);playCue("gust1",.658);tellOnce(s,hailLine)},
    html:postcard,hud:screenLine,leave:endShot,
    action(id){if(id==="skip")firstWhistle()},
    frame(r,t,dt,s){
        const a=s.age;
        if(a>=10.78){firstWhistle();return}
        if(a<5.73){
            if(a>=2.12)tellOnce(s,troubleLine);
            runnerShot(r,t,dt,s);
        }else{
            if(s.line!==mistLine){tellOnce(s,mistLine);playCue("horn",.67,.82)}
            beaconView(r,t,a-5.73,false);
            for(let i=0;i<5;i++){
                const x=19.06+.78*i,z=7.1+(5-i)*.634;
                seaMist(r,t,x,2.11+i*.676,z,10.88,1.52,.44,1.43*i);
            }
        }
        softCut(s,0,2.63,5.73,10.78);
    }
};

// Each finger stroke blows out a real row of wicks. The second row
// answers in the same order, so a single sweep and five taps both work.
function makeAWish(s,i){
    const p=book.dawn;
    if(!book.home||!p.departed||i<0||i>=5||p.wishes&(1<<i))return;
    p.wishes|=1<<i;s.puffs[i]=s.age;
    if(s.breath===undefined||s.age-s.breath>.425){
        playCue("gust1",.314,1.36);haptic("light");
    }
    s.breath=s.age;checkpoint();
}
function blow(p){
    const s=stage,q=s.dots;
    if(!q||q.length!==5||p.button&&!/^wick-[0-4]$/.test(p.button))return;
    const dx=p.x-p.px,dy=p.y-p.py;
    const margin=max(13,abs(q[1].x-q[0].x)*.49);
    for(let j=0;j<5;j++){
        const i=dx<0?4-j:j;
        const dot=q[i],u=dx?clamp((dot.x-p.px)/dx):1;
        const x=p.px+dx*u,y=p.py+dy*u;
        if(abs(dot.x-x)<=margin&&abs(dot.y-y)<max(44,margin*2.064))makeAWish(s,i);
    }
}
function candleFrame(r,t,dt,s){
    const sl=centreScreen(27,58,.5,.51);
    const zoom=min(sl.width/1.27,sl.height/1.327);
    frameAt(.022,1.322,-.11,.0,.192,3.14,zoom,sl);
    sunDeck(r,t,true);setPlaces(r,t,goldenSail(book));tablePeople(r,t,dt,s,"both");
    wicks(r,t,s,true);
    if(book.dawn.wishes!==31)return;
    const end=s.age-s.breath;
    if(end>.864&&!s.spark){s.spark=true;playCue("laugh",.659)}
    tintCurtain(book.calm?0:ramp(1.717,2.16,end));
    if(end>2.16)closeEvening();
}
routes.candles={
    enter(s){
        cue("nocturne","harbor",.264);
        s.puffs=[];
        for(let i=0;i<5;i++)if(book.dawn.wishes&(1<<i))s.puffs[i]=-9;
        if(!s.resumed||!book.dawn.wishes)tellOnce(s,birthdayLine);
    },
    leave:endShot,
    html(){
        let out='<div class="photo-turn">'+rotateButton()+'</div>';
        for(let i=0;i<5;i++)out+=keyButton("wick-"+i,"","","birthday-pair",
            'id="wick-'+i+'" aria-label="吹灭第'+(i+1)+'对蜡烛"');
        return out+'<div class="subtitles postal-line" id="wish-note"></div>';
    },
    hud(s){
        const done=book.dawn.wishes;
        if(s.dots)for(let i=0;i<5;i++){
            const id="wick-"+i,el=$(id);
            if(!el)continue;
            el.style.width=max(12,abs(s.dots[1].x-s.dots[0].x)-1)+"px";
            positionTag(el,s.dots[i],!(done&(1<<i)));
        }
        setText("wish-note",done===31?"妈妈，我的愿望已经实现啦。":
            done?"我吹一根，妈妈吹一根。":s.age<2.62?"妈妈　"+birthdayLine.text:"一起吹蜡烛　·　划过烛火");
    },
    down:blow,move:blow,frame:candleFrame,
    action(id){if(/^wick-[0-4]$/.test(id))makeAWish(stage,Number(id.slice(-1)))}
};
function familyPicture(r,t,dt,s){
    const c=centreScreen(view.land?38:98,view.land?85:150,.5,.476);
    const scale=min(c.width/2.258,c.height/1.596);
    frameAt(-.218,1.339,-.363,.012,.185,4.528,scale,c);
    sunDeck(r,t,true);setPlaces(r,t,goldenSail(book));tablePeople(r,t,dt,s,"picture");
    wicks(r,t,s,false);
    tintCurtain(book.calm?0:1-ramp(0,.714,s.age));
}
