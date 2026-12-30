// All spoken scenes are performed at their location on the island. No
// pre-rendered portraits or separate talking heads.
const chime={angle:0,speed:0,grip:0,pressed:false,point:null,display:0};
function coverHtml(){
    const resumed=book.story>0,other=loafSlot.story;
    const headline=[...'风铃面包房'].map((v,i)=>'<i class="glyph g'+i+'">'+v+'</i>').join('');
    return '<div class="title-wash"></div><div class="title-safe">'+
        '<div class="brand"><div class="edition"><i></i>晴 岚 港<span></span>第 一 章<i></i></div>'+
        '<h1 aria-label="风铃面包房">'+headline+'</h1>'+
        '<div class="see-breeze">'+icon('wheat')+' 等 风 铃 响 '+icon('wheat')+'</div></div>'+
        '<div class="begin">'+(port.error?'<span class="storage-alert">'+escapeText(port.error)+'</span>':'')+
        (port.ready?loafSlot.loading?'<div class="read-diary">翻开小满的手账…</div>':
            action("loaf",other?"店长 · 第 "+other.day+" 天":"第一炉 · 当店长","wheat","begin-btn gold")+
            keyButton("begin",resumed?"原旅程 · 第 "+book.day+" 天":"自由漫游 · 摇响风铃",resumed?"home":"bell","legacy-start"):
                        '<div class="read-diary">收拾手记…</div>')+

        (port.store&&!port.error?'':'<span class="unavailable">'+(port.ready?saveLabel():'')+'</span>')+
        '</div>'+soundButton()+rotateButton()+(port.ready&&!loafSlot.loading?keyButton("tickets","一日票","ticket","tour-cover"):"")+'</div>'+
        (!resumed?'<div id="chime-hit" class="fixed-point"><i class="twinkle"></i><i class="twinkle"></i></div>':'');
}
function stageBell(r,t,dt,s){
    const intro=s.key==="intro";
    const when=intro?s.age:0;
    const mild=book.calm;
    const landscape=view.land;
    const wide=clamp((view.w/view.h-.48)/.49);
    const ringTime=when<.52;
    const close=when<1.38;
    const reduction=mild?0:1;
    if(!intro){
        chime.grip=lerp(chime.grip,chime.pressed?1:0,follow(18,dt));
        if(!chime.pressed)chime.angle=lerp(chime.angle,0,follow(7,dt));
    }else{
        chime.grip=1-ramp(.476,.733,when);
        chime.angle=lerp(s.start||0,.117,clamp(when*5.7));
        if(when>.182)chime.angle=(.153+s.start*.29)*cos((when-.182)*10.16)*Math.exp(-1.807*(when-.182));
    }
    const steady=sin(.413*t)*.024*reduction;
    const extra=clamp((view.top-.078*view.h)/view.h);
    if(close||!intro){
        const k=mild?0:ramp(.015,.663,when);
        const mid=lerp(.561+extra*.5,.546,wide);
        const dist=lerp(2.842,1.592,wide);
        camera.frame(.31+.088*k,2.099+.132*k,-1.356-.039*k,
            lerp(1.289,1.031,wide)+steady-.16*k,-.123-.071*k,
            dist*(1-.143*k),1,.504+.033*wide+(landscape?.112:0),mid+(landscape?.038:0));
    }else if(when<2.776){
        camera.frame(.959,.358,-.716,-1.032,.187,1.217,1.065,.487,.497);
    } else{
        const z=ramp(2.827,4.66,when);
        camera.frame(.021-.474*z,1.637-.517*z,-1.108+.533*z,.789-.603*z,-.034+.212*z,
                     lerp(3.77,2.681,wide)+3.237*z,.96,.489,.525);
    }
    r.start(t,.042,0);
    r.sunlight("porch");
    r.backdrop();
    if(!close||landscape||wide>.45)vista(r,t);
    drawGround(r,!close,close);
    const parts=when>=2.776;
    if(parts)hillside(r,t,null,false);
    else{
        r.prop(r.low?'GoldenLo':'Golden',trs(-7.67,0,.31,.06,1.066));
        r.prop(r.low?'LimeLo':'Lime',trs(-10.052,0,1.849,.551,.611));
        if(landscape)r.prop('Streetlight',trs(-4.285,0,-.876,0,.879));
        const sway=chime.angle+(1-chime.grip)*.023*sin(2.38*t);
        bakery(r,t,0,sway);
    }
    r.prop("Stepladder",trs(.165,0,-1.196,-.108));
    chime.point=camera.project(chimeX,2.493,chimeZ);
    if(close||parts){
        const grip=chime.grip;
        const rise=mild?.69:.5+.5*sin(t*1.39+.157);
        const reach=.534+.339*rise;
        // Follow the rim with the eyes. Lift the chin just a little later,
        // then let the hopeful grin go as the silent bell swings back.
        const grin=(intro?1-ramp(.16,.601,when):1)*(.583+.417*rise);
        let pose={action:'reach',phase:reach,once:true,close:true,
                  eyes:.494+.476*chime.angle,up:.311+.057*rise,
                  tilt:.108+.055*(1-rise),turn:-.124+.047*chime.angle,
                  mouth:.486*grin,hope:.543,joy:.191*grin};
        if(grip>.023){
            const reaching=grip<.92;
            pose.phase=reaching?lerp(reach,1.,grip/.92):clamp((chime.angle+.23)/.495);
            pose.action=reaching?'reach':'ring';
            pose.motion=41;
        }
        if(intro&&when>.531)pose={action:'release',phase:clamp((when-.531)/1.26),once:true,
            close:true,wonder:.617,mouth:.28*ramp(.611,.866,when),eyes:.313,up:-.129};
        const jump=clamp((when-3.232)/.781);
        if(parts)pose={action:jump===1?'idle':'leap',phase:jump,once:jump<1,
            joy:.236,close:jump<.76,tilt:jump===1?.162:0};
        const j=ease(jump);
        const h=.827*(1-j)+.86*jump*(1-j)*3.38;
        const yaw=parts?lerp(1.44,.016,ramp(2.84,3.68,when)):1.572;
        showActor(r,'man',.165-j*.596,h,-1.196+j*1.89,yaw,dt,pose);
    }
    if(!close){
        const wag=ramp(1.382,1.952,when)*(1.-ramp(2.44,2.979,when));
        kitten(r,1.014,.006,-.716,-1.615+.533*wag,0,0,1.127);
    }
    if(intro){
        if(!s.flap&&when>.241){s.flap=true;playCue("flutter",1.1)}
        if(!s.ding&&when>1.375){s.ding=true;playCue('tidebell',1.019)}
        if(!s.meow&&when>1.92){s.meow=true;playCue('mew',1.46)}
        if(!s.landed&&when>4.012){s.landed=true;playCue('land',1.33);haptic()}
        const shade=min(abs(when-1.38),abs(when-2.776));
        tintCurtain(book.calm?0:.49*(1.-ramp(0,.147,shade)));
        if(when>=4.511)introDone();
    }
}
function beginTrip(){
    if(!port.ready||loafSlot.loading)return;
    haptic('light');
    if(book.story){
        landHere(book.position[0],book.position[1],book.position[2]);
        toVillage(true);
        const advice=port.warning||"沿着风走吧";
        toast(advice,'wind',1.873);
        return;
    }
    setStage('intro',{start:chime.angle});
    cue("dawn","harbor",.219);
}
routes.cover={
    frame:stageBell,html:coverHtml,
    hud(){
        const m=chime.point;
        if(m&&$('chime-hit'))positionTag('chime-hit',{x:m.x,y:m.y-12,depth:m.depth},!chime.pressed);
    },
    down(p){
        if(!chime.point||p.button||!port.ready||loafSlot.loading)return;
        const point=chime.point;
        if(hypot(point.x-p.x,point.y-p.y)<max(74,view.h*.134)){
            p.bell=true;
            chime.pressed=true;
            haptic();
        }
    },
    move(p){if(p.bell)chime.angle=clamp((p.x-p.ox)/max(214,view.w*.647),-.17,.194)},
    up(p){if(p.bell){chime.pressed=false;startLoaf()}},
    cancel(){chime.pressed=false},
    action(id){if(loafSlot.loading)return;if(id==='loaf')startLoaf();else if(id==='begin')beginTrip();else if(id==='tickets')openBooth()}
};
routes.intro={
    html(){return skipButton()+'<div class="subtitles" id="line"></div>'},
    frame:stageBell,
    action(id){if(id==='skip')introDone()},
    hud(s){
        const line=s.age<.7?'':s.age<1.38?'……':s.age<2.776?'叮当！':'响的是麦粒脖子上的铃铛。';
        setText('line',line);
    }
};
function introDone(){
    if(daybreak){daybreak.intro();return}
    if(loafSlot.classic){beginLoaf();return}
    tintCurtain(0);
    book.story=1;
    landHere(-.49,.826,-1.112);
    remember();
    firstParcel();
}
function say(who,text,action="idle",mood="gentle"){return {who,text,action,mood}}
function dialogue(npc,lines,done,place="shop",finish="出发",options={}){
    setStage("chat",{npc,lines,index:0,done,place,finish,options});
}
function talkStage(s){
    const row=s.lines[s.index];
    s.age=0;
    sayLine(row.who,row.text);
    touchUp();
}
function talkNext(s){
    if(gameTime===s.last)return;
    s.last=gameTime;
    playCue("advance",.61);
    if(s.index+1===s.lines.length){
        const done=s.done;
        if(done)done();else toVillage();
    }else{s.index++;talkStage(s)}
}
function talkHtml(s){
    const row=s.lines[s.index],name=actorName[row.who]||'晴岚港';
    const end=s.index===s.lines.length-1;
    return '<div class="veil"></div>'+skipButton("快进")+
      '<button type="button" data-id="next" class="dialogue">'+
        '<span class="speaker">'+(row.who==='man'?icon('wheat'):row.who==='tao'||row.who==='lan'?icon('boat'):icon('seed'))+name+'</span>'+
        '<span class="speech">'+escapeText(row.text)+'</span><span class="more">'+
        (end?escapeText(s.finish):'')+icon('go')+'</span></button>';
}
function faceOf(who,s,dir){
    const row=s.lines[s.index],active=who===row.who;
    const joy=active&&row.mood==='laugh'?.84:active?.161:.069;
    const afraid=row.mood==='worry'&&active;
    const lift=active?1:0;
    const opt={close:active||!view.land,action:active?row.action:"idle",turn:dir*(active?.086:.211),
        tilt:.011+.047*sin(s.age*3.77)*lift+(who==="man"?-.123:.062),
        cock:dir*.043*cos(s.age*2),eyes:dir*.476,hope:!afraid?.58:0,worry:afraid?.94:0,
        joy:afraid?0:joy,wonder:active&&row.mood==='ask'?.782:0};
    if(active)Object.assign(opt,mouth(s.age,row.text));
    if(row.action!=="idle"&&active){opt.phase=clamp(s.age/1.763);opt.once=true}
    return opt;
}
const conversations={
    shop:[-1.738,.216,.146],quay:[3.279,18.118,3.156],
    garden:[8.479,1.842,-.371],mill:[-14.116,-4.619,-.152],
    porch:[-4.708,1.517,.184],beach:[9.679,9.359,3.476]
};
function conversationsFrame(r,time,dt,s){
    const a=s.options.anchor||conversations[s.place]||conversations.shop;
    const row=s.lines[s.index];
    const x=a[0],z=a[1],yaw=a[2],y=heightAt(x,z);
    const who=row.who,player=who==='man';
    const duo=view.land||view.w/view.h>.763;
    const gap=.639;
    const k=player?-1:1;
    const subject=duo?.096*k:.406*k;
    const x1=x-gap*cos(yaw),z1=z+gap*sin(yaw);
    const x2=x+gap*cos(yaw),z2=z-gap*sin(yaw);
    const ax=x+cos(yaw)*subject,az=z-sin(yaw)*subject;
    const present=s.options.gift;
    const high=(player?1:actorSizes[s.npc])*(present?1.209:1.296);
    const cy=duo?.363:.397;
    const heading=yaw-k*(duo?.112:.641);
    camera.frame(ax,y+high,az,heading,-.021,
        (duo?2.091:1.771)+.051*cos(time*.572),1,.5,cy);
    const light=s.options.night===undefined?(book.night?1.681:book.phase===4?.76:.04):s.options.night;
    country(r,time,{x,y,z},true,light);
    if(s.place==='quay'&&s.npc==='lan'&&!book.home){
        const ship=sailHome(r,time);
        if(s.options.deckLights)s.options.deckLights(r,time,ship);
    }
    const disk=s.npc==="tao"&&s.options.bread&&s.index===2;
    const handover=s.options.bread||s.options.copper||s.options.flower||present;
    const his=handover&&(present||s.options.copper?s.index===0:s.options.flower?s.index>=1:s.index<2);
    const receiving=handover&&!his&&(!s.options.bread||s.npc!=="tao");
    const pose=(id,side,carries)=>{
        const mood=faceOf(id,s,side);
        if(carries)Object.assign(mood,{action:s.options.copper?"copper":s.options.flower||present&&id==="lan"?"petals":"hold",once:false,phase:mod(time*.302,1),motion:38});
        if(s.age<.1)mood.snap=true;
        return mood;
    };
    const girl=player||duo?showActor(r,'man',x1,heightAt(x1,z1),z1,yaw+1.208,dt,pose("man",1,receiving)):null;
    const offer=pose(s.npc,-1,his);
    if(disk)Object.assign(offer,{action:"copper",phase:mod(time*.302,1),motion:35});
    const friend=!player||duo?showActor(r,s.npc,x2,heightAt(x2,z2),z2,yaw-1.216,dt,offer):null;
    if(friend&&disk)r.prop("Blossom",product(parcel(friend),trs(0,.039,0,0,1.1)));
    if(s.options.bread&&(his||receiving)){
        const car=his?friend:girl;
        if(car)r.prop('Saltbread',product(parcel(car),trs(0,0,0,0,.947)));
    }
    const gift=his?friend:girl;
    if(gift){
        if(present){
            const direction=his?1:-1;
            const tilt=book.calm?0:.036*cos(s.age*3);
            const tray=product(parcel(gift),trs(0,his?-.022:-.046,his?.012:-.023,direction*.69,1.16,-.082,tilt));
            r.prop(present,tray);
        }
        if(s.options.copper)r.prop("Copper",product(parcel(gift),trs(0,.021,0,-.052,1.029)));
        if(s.options.flower)r.prop("PaperPosy",product(parcel(gift),trs(0,.004,-.062,0,2.616,-.168)));
    }
}
routes.chat={
    enter:talkStage,html:talkHtml,frame:conversationsFrame,leave:hush,
    up(p){if(!p.button&&p.travel<13)talkNext(stage)},
    action(id){
        const s=stage;
        if(id==='next')talkNext(s);
        if(id==='skip'){
            if(s.index<s.lines.length-1){s.index=s.lines.length-1;talkStage(s)}
            else if(s.done)s.done();else toVillage();
        }
    }
};
function firstParcel(){
    dialogue('lin',[
        say('man','风铃没了舌头。妈妈的船进港时，怎么知道咱们在等她？','listen','worry'),
        say('lin','先给码头的陶叔捎个海盐包。趁热！上回那只铃，就是他修好的。','pass'),
        say('man','麦粒，你看好我的帽子。面包可不许咬！','cheer','laugh')
    ],()=>{
        book.story=2;
        landHere(-.493,.713,.331);
        remember();toVillage(true);toast("收到外婆的海盐包","bag");
    },"shop","去送面包",{bread:true});
}
function takeDelivery(){
    dialogue("tao",[
        say("tao","你们俩都来啦！嘿，海盐包还是热的。","wave","laugh"),
        say("man","陶叔，能给我家的风铃配个新舌头吗？妈妈今天回来。","hand","ask"),
        say("tao","你瞧，铜片上这朵杏花，是你妈妈小时候刻的。","listen"),
        say("tao","磨成一枚新铃舌，还得添十枚贝币的铜料。","hand"),
        say("man","那我来当一天店长！烤一炉点心，赶在她回来前挣到这笔钱。","cheer"),
        say("tao","借你个背篓。山上的木槽歪了，去把水引回磨坊和果园吧。","pass")
    ],()=>{
        book.story=3;
        remember();toVillage(true);
        toast("陶叔借给你一个背篓","bag");
    },"quay","去接水槽",{bread:true});
}

// Neighbours respond to what is in the basket. Starting a station by
// walking up to it and following the highlighted errand share this entry.
function visit(p){
    const key=p.key;
    if(book.story<=2){
        if(key==="lin"){
            if(book.story===1)firstParcel();
            else dialogue("lin",[say("lin","码头在南边。跟着海鸥走，见到戴船长帽子的，就是陶叔。","wave")],null);
        }else if(key==="tao")toast("外婆在等你，先去面包房吧","home");
        else toast(book.story===1?"风铃不响了，去问问外婆":"面包还热，先送到码头吧","wheat");
        return;
    }
    if(key==="sluice"){
        if(book.water===3){toast("木槽里，小叶子顺着水漂向磨坊","seed");return}
        setStage("sluice");return;
    }
    if(key==="tree"||key==="mill"){
        if(book.water!==3){toast("水停了。先把山上的木槽接好","seed");return}
        if(key==="tree")orchardFirst(p.i);
        else if(book.flour)toast("背篓里已经有面粉啦","bag");
        else setStage("mill");
        return;
    }
    if(key==="lin"){
        const advice=collecting()?"你那背篓，只装得下一袋面粉和六颗杏。摘够就回来吧。":
           book.phase===0?"烤炉今天只烧一回。派卖得贵，做派也费杏子。先试几种摆法。":
           book.phase===1?"想换个花样，就去案板重新揉。烤熟了可就改不了啦。":
           book.phase!==4?"闻见香味儿，大伙儿都来啦。去支起遮阳棚吧！":
           !book.home?book.story===4?"快去把铜片挂在风铃上，别让你妈妈错过了。":"等这笔账结清了，就带着铃舌回来吧。":
            "忙了一天，天一黑就回来吃饭。妈妈在家呢！";
        dialogue("lin",[say("lin",advice,"listen")],null,"shop","知道啦");
        return;
    }
    if(key==="table"){
        if(collecting()){toast("先装满一袋面粉和六颗杏","bag");return}
        if(book.phase>1){toast("等到明天再开一炉吧","flame");return}
        startWorktop();return;
    }
    if(key==="oven"){
        if(book.phase===1)setStage("oven");
        else toast(book.phase===0?"在案板上把点心摆好吧":"今天这炉已经烤好了","flame");
        return;
    }
    if(key==="counter"){
        if(book.phase===2||book.phase===3)setStage("shop");
        else toast(book.phase<2?"先烤好一盘点心":"今天的点心都卖光了","wheat");
        return;
    }
    if(key==="tao"){
        if(book.home){firstCoach();return}
        if(book.plan&&book.story===3&&book.phase===4){openLoaf("bill");return}
        if(book.story===3&&book.phase===4&&coinGap()<=book.spare){forgeBell();return}
        const hint=book.story===4?"拿稳喽。刻着杏花的那一面，朝着海。":
            book.spare?"好眼力！我孙女每天藏九枚，回来一枚，就给她的铃串上一枚。":
            book.home?"这只铃舌的声音呀，能传到外海好几里哩！":
            book.phase===4?"阿珠在海边藏了九只陶贝。找回来，我就用贝币跟你换。":
            collecting()?"这背篓给你！装一袋面粉、六颗杏，正好一炉。":"好家伙，材料都备齐了。那我等着你的好消息！";
        dialogue("tao",[say("tao",hint,"hand")],null,"quay","再见");
        return;
    }
    if(key==="bell"){
        if(book.story===4)mountChime();
        else if(book.home)playChime();
        else toast("风铃里少了一枚刻着杏花的铃舌","bell");
        return;
    }
    if(key==="zhu"){
        dialogue("zhu",[say("zhu",book.spare===0?"我今天在海边埋了九只陶贝。看，浪一退它们就亮了。":"爷爷说，等找齐九只，他就给我做一串贝壳铃。","wave","laugh")],null,"beach","去海边");
        return;
    }
    if(!book.home){toast("等妈妈回来再说吧","bell");return}
    afterLanding(p);
}

function forgeBell(){
    if(book.story!==3||book.phase!==4||coinGap()>book.spare)return;
    const short=coinGap();
    const price=short?book.coins+" 枚贝币，"+short+" 只陶贝，一共十枚！":"十枚贝币，一枚也不少！";
    dialogue("tao",[
        say("man",price,"hand","laugh"),
        say("tao","我就知道你会来。你听，磨圆的铜片，也有自己的声音。","listen"),
        say("tao","我拿锤，你来指挥。把这颗小铆钉敲平，杏花就不会掉了。","hand")
    ],()=>setStage("smith"),"quay","去敲铜片");
}
function payCopper(){
    if(book.story!==3||book.phase!==4||coinGap()>book.spare)return false;
    const shells=coinGap();
    book.coins-=10-shells;book.spare-=shells;
    if(shells)note("shell-bell");
    book.story=4;
    playCue("paid",1.214);remember();
    return true;
}
function pickCopper(){
    if(!payCopper()){toVillage(true);return}
    dialogue("tao",[
        say("tao","拿稳喽。刻着杏花的那一面，朝着海。","pass"),
        say("man","妈妈小时候的杏花……和今天的，开得一模一样。","listen")
    ],()=>{toVillage(true);toast("收到杏花铃舌","bell")},"quay","回面包房",{copper:true});
}
function raiseHammer(){
    const s=stage;
    if(s.blows>=3||s.swing)return;
    s.swing=true;s.go=s.age;
    s.launch=s.power;
}
function hammerStep(s,t,dt){
    if(s.swing){
        const v=s.age-s.go;
        if(v<.18)s.power=lerp(s.launch,1,ramp(0,.18,v));
        else if(v<.317)s.power=1-ramp(.18,.317,v);
        else{
            s.power=0;s.blows++;s.swing=false;s.gleam=s.age;
            playCue(s.blows===2?"peen4":"peen2",1.194,.913+.053*s.blows);
            haptic("medium");touchUp();
            if(s.blows===3)playCue("tinkle",.946);
        }
    }else{
        const move=input&&input.mallet;
        const amount=move?min(1,.31+max(0,(input.oy-input.y)/s.dragLength)+.783*(gameTime-input.at)):0;
        s.power=lerp(s.power,amount,follow(17,dt));
    }
}
function smithFrame(r,t,dt,s){
    hammerStep(s,t,dt);
    const ready=s.blows===3?ramp(.082,.997,s.age-s.gleam):0;
    const aim=centreScreen(72,view.land?69:125,.519,.551);
    const scale=min(aim.width/.998,(aim.height+(view.land?33:0))/.897);
    const x=3.13,y=.052,z=18.282,axis=2.983;
    const m=trs(x,y,z,axis);
    const target=point(m,-.047,1.024+ready*.18,.537);
    frameAt(...target,axis+.362-.144*ready,.849-.449*ready,1.626,scale*(1+.244*ready),aim);
    country(r,t,null,true,.72);
    r.prop("Tinbench",m);
    const formed=s.blows/3,steel=[1.039,.921,.876,0];
    r.prop("Handbell",product(m,trs(-.26,1.735,.76,0,1,0,.055*sin(4.81*t))));
    const v=s.power;
    const peenHead=[-.179-.037*v,1.032+.0158*(1-.59*formed)+.138*v,.526-.021*v];
    const head=trs(0,0,0,.192*v,1,-.792*v,.066*v);
    const grip=[0,.0727,-.224],where=point(head,...grip);
    for(let j=0;j<3;j++)head[j+12]=peenHead[j]+grip[j]-where[j];
    const peen=product(m,head);
    r.prop("Peen",peen);
    r.prop("Flatjaw",product(m,trs(-.016,1.001,.526)));
    const p=product(m,trs(-.105,1.001,.526));
    if(ready<=.01){
        r.prop("Blossom",product(p,trs(0,0,-.03,0,1,-Math.PI/2)));
        r.prop("Bail",p);
        r.prop("Keeper",product(p,trs(-.074,.031,0,0,1+.55*formed,0,0,1-.59*formed)),steel);
    }
    s.shine=projectM(p,-.074,.075,0);
    s.dragLength=max(58,.211*scale);
    showActor(r,"tao",x,y,z,axis,dt,{action:"forge",rivet:.0158*.59*formed,phase:v,once:true,snap:true,close:true,tilt:.327-.209*ready,turn:-.056,eyes:-.231,up:-.572});
    if(ready>.001){
        const k=sin(ready*Math.PI);
        r.prop("Clapper",product(m,trs(-.044,1.03+.521*ready,.555+.213*ready,0,.829,Math.PI*-.5*(1-ready),.073*k)));
    }
    for(let j=0;j<10;j++){
        const k=ramp(-.13+.044*j,.164+.044*j,s.age);
        if(k<.01)continue;
        const shell=j>=10-coinGap();
        r.prop(shell?"Shell":"Coin",product(m,trs(.264+(j%5-2)*.0626,.8471+.213*(1-k),
                 .6793+(j<5?-.0317:.0317),.368*sin(j),shell?.228:.255,shell?0:-Math.PI/2)));
    }
    const flash=s.age-s.gleam;
    if(flash>=0&&flash<.217){
        const k=clamp(flash/.217);
        r.prop("PinSpark",product(p,trs(-.074,.076+.057*k,.036,.362,1.56*(1-k),-.669,2.82*k)));
    }
}
routes.smith={
    enter(s){
        Object.assign(s,{blows:0,gleam:-8,go:-1,power:0,launch:0,swing:false});
        cue("evening","harbor",.302);
    },
    frame:smithFrame,
    html(s){
        return hudTitle("陶叔的铜匠铺",meter(s.blows+" / 3","wrench"))+
        promptTray(s.blows<3?"向上提锤，松手落下。轻敲三次":"杏花已经铆好，铜片成了铃舌",
            s.blows<3?action("hammer","敲一下","wrench"):action("take-copper","付十枚 · 收下铃舌","coin","gold"));
    },
    down(p){if(!p.button||p.button==="hammer")p.mallet=true},
    up(p){if(p.mallet){p.handled=true;raiseHammer()}},
    action(id){
        if(workshopButton(id))return;
        if(id==="hammer")raiseHammer();
        if(id==="take-copper"&&stage.blows===3)pickCopper();
    }
};


function mountChime(){
    if(book.rings>=3){returning();return}
    setStage("chime");
}
function playChime(){setStage("chime",{free:true})}
function tieRibbon(){
    const s=stage;
    if(s.tied||s.lifting)return;
    s.from=s.slide;s.lifting=true;s.place=s.age;
    playCue("lanyard",.96);haptic();
}
function clash(side){
    const s=stage;
    if(s.answer||s.cool>0)return;
    s.count++;
    s.cool=.579;s.wobble+=side*1.373;
    s.angle=side*.59568;s.velocity=-side*2.594;
    s.finger=false;s.flash=s.age;
    s.side=-side;
    if(!s.free){book.rings=s.count;checkpoint()}
    playCue("strike",.84+.127*min(3,s.count),.976+.017*(s.count%3));
    haptic(s.count===3?"medium":"light");
    if(s.tongue)scatterAt(s.tongue,s.count===3);
    if(!s.free&&s.count===3)s.answer=true;
    touchUp();
}
function leadChime(){
    const s=stage;
    if(!s.tied)return tieRibbon();
    if(s.cool>0||s.answer)return;
    s.velocity=s.side*6.015;
    s.finger=false;
}
function swingBell(s,dt){
    if(!s.tied){
        if(s.lifting){
            const u=ramp(0,.486,s.age-s.place);
            s.slide=lerp(s.from,1,u);
            if(u>.999){
                s.tied=true;s.lifting=false;
                book.hung=true;remember();
                playCue("latch",1.);
                haptic();touchUp();
            }
        }else if(!input)s.slide=lerp(s.slide,0,follow(13,dt));
        return;
    }
    const steps=max(1,ceil(dt*103)),delta=dt/steps;
    for(let i=0;i<steps;i++){
        s.cool=max(0,s.cool-delta);
        const drive=s.finger&&!s.answer&&s.cool<=0;
        s.velocity+=delta*(drive?(s.desired-s.angle)*128-14*s.velocity:
            -31*sin(s.angle)-3.15*s.velocity);
        s.angle+=delta*s.velocity;
        if(abs(s.angle)>=.59568){
            const side=s.angle<0?-1:1;
            if(s.cool<=0&&!s.answer)clash(side);
            else{s.angle=side*.5956;s.velocity*=-.153}
        }
        s.wobble+=delta*(-38*sin(s.sway)-4.66*s.wobble);
        s.sway+=s.wobble*delta;
    }
}
function chimeFrame(r,t,dt,s){
    swingBell(s,dt);
    const area=centreScreen(59,view.land?62:127,.493,.497);
    const k=s.tied?1:s.slide;
    const swing=s.tied?s.sway:.016*sin(t*2.213);
    const x=chimeX-.117*(1-k),y=chimeY-.563-.128*(1-k);
    const zoom=min(area.width/1.163,(area.height+39)/(s.tied?1.165:1.49));
    frameAt(x,y,chimeZ,.928-.118*k,-.441,1.798,zoom,area);
    r.start(t,.88,0);
    r.sunlight("porch");
    r.backdrop();vista(r,t);
    r.prop("Golden",trs(-7.67,0,.31,.06,1.066));
    const bell=bakery(r,t,.913,swing,false);
    const lag=1-k;
    const pos=product(bell,trs(-.273*lag,-.304-.388*lag,.203*lag,0,1,-.02,
                    s.tied?s.angle:-.088+.032*sin(3.77*t)));
    r.prop("Clapper",pos);
    s.tongue=projectM(pos,0,-.246,0);
    s.strip=projectM(pos,0,-.526,0);
    s.hook=projectM(bell,0,-.423,0);
    s.distance=max(64,zoom*.377);
    if(s.answer&&s.age-s.flash>1.565)returning();
}


routes.chime={
    enter(s){
        const tied=!!(book.hung||s.free);
        Object.assign(s,{count:s.free?0:book.rings,tied,slide:tied?1:0,finger:false,desired:0,angle:0,
                         velocity:0,sway:0,wobble:0,side:1,cool:0,answer:false});
        cue("evening","harbor",.171);
    },
    frame:chimeFrame,
    html(s){
        const next=s.count+1;
        const label=s.tied?s.free?"再摇一次":"第"+["","一","二","三"][next]+"声":"挂上铃舌";
        const help=s.count===0?"拨动红纸条，让铃舌碰到铃壁":
            s.count===1?"第一声，传到码头":s.count===2?"第二声，越过防波堤":"听，海那边有回音。";
        return hudTitle("屋檐下的风铃",meter(s.count+(s.free?" 声":" / 3"),"bell"))+
            promptTray(s.tied?help:"把杏花铃舌向上推，挂回风铃",
              s.answer?"":action("ring",label,"bell","gold"));
    },
    down(p){
        if(p.button||stage.answer)return;
        p.lift=!stage.tied;p.owned=true;
    },
    move(p){
        if(!p.owned||stage.answer)return;
        const s=stage;
        if(p.lift){
            if(!s.lifting&&!s.tied){
                s.slide=clamp((p.oy-p.y)/s.distance);
                if(s.slide>.66)tieRibbon();
            }
        }else if(p.travel>8&&s.cool<=0){
            s.finger=true;
            s.desired=clamp((p.x-p.ox)/s.distance*1.244,-.801,.801);
        }
    },
    up(p){
        if(!p.owned)return;
        const s=stage;
        if(p.lift){if(p.travel<=18||s.slide>.36)tieRibbon();return}
        s.finger=false;
        if(s.cool>0)return;
        if(p.travel<12)leadChime();
        else if(abs(p.x-p.ox)>s.distance*.244)s.velocity=p.x<p.ox?-5.346:5.346;
    },
    cancel(){stage.finger=false},
    action(id){if(id==="leave"){if(book.plan&&!book.home)visitCover();else stageExit()}if(id==="ring")leadChime()}
};


function returning(){
    setStage("returning");
}
function dockWelcome(){
    if(daybreak){daybreak.welcome();return}
    tintCurtain(0);
    landHere(3.059,19.694,-2.834);
    dialogue("lan",[
        say("man","妈妈，你在船上听见了吗？","listen","ask"),
        say("lan","第一声很轻。第二声，船上的人都把头探出了窗。","wave"),
        say("man","那第三声呢？","listen","ask"),
        say("lan","第三声，我在甲板上喊了你的名字。","cheer","laugh"),
        say("man","欢迎回家，船长。","salute","laugh")
    ],book.plan?dayOneDone:flowerWelcome,"quay",book.plan?"一起回家":"递给她一朵纸花",{night:.952,anchor:[3.26,21.56,3.169]});
}
function flowerWelcome(){
    dialogue("lan",[
        say("man","我照着铃舌上的杏花，折了一朵。像不像你小时候刻的？","hand"),
        say("lan","去年你送我的那一朵，还在我的海图里呢。","listen"),
        say("lan","我把它夹在回家这条航线上。翻到这页，我就知道快到了。","listen"),
        say("man","那今天这朵呢？","listen","ask"),
        say("lan","今天这朵，陪我在这儿过夏天。","hand"),
        say("man","那……明天早上，船长想吃什么？","cheer","laugh"),
        say("lan","店长做什么，我就吃什么。","listen","laugh")
    ],dayOneDone,"quay","一起回家",{flower:true,night:1.043,anchor:[3.143,21.7,3.151]});
}


function crossing(r,t,dt,s){
    const a=s.age,h=clamp(a/7.96);
    const motion=book.calm?.14:1;
    const ship=lerp(.511,.999,ease(h));
    const x=lerp(-23.61,3.105,ship),z=lerp(33.65,26.24,ship);
    const portrait=view.w/view.h<.88;
    if(a<3.69){
        const k=ramp(0,3.74,a)*motion;
        const at=centreScreen(49,62,.52,.559);
        const fit=min((view.w+21)/10.61,(view.h+58)/7.436);
        frameAt(x-.41+2.01*k,1.814,z,3.096+.476*k,.075+.091*k,17.674-k*3.43,fit*(.887+.234*k),at);
    }else if(a<6.276){
        const k=ramp(3.69,6.355,a)*motion;
        camera.frame(x+2.143,2.308-.114*k,z-.361,Math.PI+.536-.338*k,.006,portrait?2.781-.621*k:2.342,1,.533,.494);
    }else{
        const k=ramp(6.27,8.41,a)*motion;
        if(portrait&&s.quayPortrait)s.quayPortrait(k);
        else camera.frame(3.312+.521*k,1.287+.067*k,21.199,2.893+.138*k,.032,.821*(portrait?5.118:5.067)-.73*k,
            .818,.506,.557);
    }
    r.start(t,.981,s.twilight||.019);
    r.backdrop();
    vista(r,t);
    if(a>=6.276){
        r.prop("Jetty",trs(pier.x,-.006,pier.z,0,pier.scale));
        showActor(r,"man",3.109,.052,20.861,.343,dt,{action:"wave",phase:mod(a*.421,1),close:true,joy:.763,tilt:-.186});
        kitten(r,2.376,.064,21.184,.389,0,.831,1.081);
    }
    const base=sailHome(r,t,ship);
    const p=point(base,2.141,1.266,-.491);
    showActor(r,"lan",p[0],p[1],p[2],3.309,dt,{action:a>2.119?"wave":"idle",phase:mod((a-2.119)*.479,1),
        close:a>=3.69&&a<6.276,joy:.627,mouth:a>4.677&&a<5.516?.52+.268*sin(a*11.76):.051});
    if(s.arrivalLights)s.arrivalLights(r,t,a,base);
    else birds(r,t,true);
    if(!s.horn&&a>.432){s.horn=true;playCue("horn",1.461)}
    if(!s.wav&&a>3.561){s.wav=true;playCue("gull",.922)}
    if(!s.hello&&a>6.271){s.hello=true;playCue("mew",1.22)}
    const d=min(abs(a-3.69),abs(a-6.276),a);
    tintCurtain(book.calm?0:.657*(1.-ramp(.0,.336,d)));
    if(a>=8.583)dockWelcome();
}
routes.returning={
    enter(){cue("coda","harbor",.351)},
    html(){return skipButton()+'<div id="line" class="subtitles"></div>'},
    frame:crossing,
    hud(s){setText("line",s.age<.941?"":s.age<3.686?"远处有一声汽笛。":s.age<4.6?"":s.age<6.276?"小满——！":"妈妈！")},
    action(id){if(id==="skip")dockWelcome()},
    leave(){tintCurtain(0)}
};


// The first night is an unlocked memory. Later dinners use the same yard,
// with a new market and a line from the family to bring the next day in.
function dayOneDone(){
    if(book.story===4){
        book.story=5;book.home=true;
        landHere(-2.761,2.297,.171);
        note("together");
    }
    supper(true);
}
const lullabies=[
    "“听，风铃。明天又有一班船要靠岸了。”",
    "“明天去野餐，甜卷可以放进我的水手兜。”",
    "“杏花开了。外婆，你的花模借我用一下。”",
    "“赶集要早起。小满，今天换我来叫你。”",
    "“明天是长夏节。海上能看见整条街的灯。”"
];
function supper(first=false){
    if(!book.home||book.phase!==4){toast("卖完今天的点心，一起吃晚饭","home");return}
    book.night=true;
    remember();
    setStage("supper",{first});
}
function awake(){
    if(book.phase!==4||!book.home)return;
    tomorrow();
    landHere(...book.position);
    remember();
    toVillage(true);
    playCue("gull",.914);
    if(book.plan){advanceSchool();return}
    const mail=deliveries();
    if(mail&&mail.open>=0){
        mountWheel();
        toast(mail.night===book.day-1?"早餐装好了！收到 "+mail.paid+" 枚贝币。":"车篮里还有早餐。","bike",3.483);
        return;
    }
    toast(fair()[0]+" · 杏派 "+pricing(0)+" 枚，甜卷 "+pricing(1)+" 枚","sun",3.64);
}
function supperHtml(s){
    const first=s.first,end=book.plan&&book.day===3;
    return '<div class="portrait-card">'+
        '<div class="family-title"><small>'+icon("wheat")+(end?" 店长篇 · 完 ":first?(book.plan?" 第一夜 ":" 第一章 · 完 "):" 第 "+book.day+" 天 ")+icon("wheat")+'</small>'+
        '<h2>'+(end?'风铃又响了':first?'等风铃响':'晚饭时间')+'</h2></div>'+
        '<div class="family-bottom">'+
        '<p>'+(book.plan&&dinnerNote()||(first?'“明天的第一炉，留给我好吗？”':lullabies[book.day%5]))+'</p>'+
        (end?'<small>三天共收 '+book.memo.slice(0,3).reduce((n,a)=>n+a[3],0)+' 枚 · '+(book.plan.seal?'盖上了第一枚最优印':'手账还留着第一炉的草稿')+'</small>':first?'<small>一家人，在晴岚港的第一个夏夜</small>':'<small>今天收了 '+book.take+' 枚贝币 · 明天是'+fair(book.day+1)[0]+'</small>')+
        '<div class="family-actions">'+(end?keyButton("lo-report","三张收据","book","small"):keyButton("wander",first?"再逛一逛":"回到镇上","wind","small"))+
        action("morning",end?(loafSlot.practice?"结束重玩":"明天 · 自由逛"):book.plan&&book.day===1?"次日 · 首班船":book.plan&&book.day===2?"明天 · 杏花会":"睡到明早","sun","gold")+'</div></div></div>';
}
function familyFrame(r,t,dt,s){
    const slot=centreScreen(view.land?44:107,view.land?99:158,.5,.503);
    const k=book.calm?1:ramp(0,3.634,s.age);
    const scale=min(slot.width/2.806,slot.height/2.306)*(1.023-.056*k);
    const x=-1.62,z=1.985;
    frameAt(x,1.044,z,.013,.057-.044*k,4.887,scale,slot);
    country(r,t,{x,y:0,z},true,1.111+.441*k);
    const start=s.photo===undefined?s.age:s.age-s.photo;
    const pose=clamp(start/2.072);
    const moment=pose===1?.244:.815;
    const opt={close:false,joy:moment,hope:.333};
    showActor(r,"lin",x-.747,heightAt(x-.747,z),z,.364,dt,Object.assign({},opt,
        {close:true,action:"idle",tilt:.142,turn:.266,lean:-.031}));
    showActor(r,"lan",x+.786,heightAt(x+.786,z),z,-.396,dt,Object.assign({},opt,
        {close:!r.low,action:pose===1?"idle":"salute",phase:pose===1?undefined:pose,tilt:.055,lean:.048}));
    showActor(r,"man",x,heightAt(x,z+.424),z+.424,.04,dt,Object.assign({},opt,
        {close:!r.low,action:pose===1?"idle":"cheer",phase:pose===1?undefined:pose,joy:.92,flour:.644,cock:.088}));
    kitten(r,x-.558,.021+heightAt(x-.558,z+.576),z+.576,.63,.0,.914,1.111);
    if(s.photo!==undefined&&start>.68&&!s.taken){
        s.taken=true;
        haptic("medium");playCue("shutter",.734);
        scatter(slot.x,slot.y-slot.height*.236,true);
    }
    const fade=s.photo===undefined?.97*(1.-ramp(0,.684,s.age)):
        .673*ramp(.56,.67,start)*(1-ramp(.67,1.04,start));
    tintCurtain(book.calm?0:fade);
}
routes.supper={
    enter(s){cue(s.first?"coda":"nocturne","harbor",.213);playCue("tidebell",.934)},
    frame:familyFrame,html:supperHtml,
    action(id){
        if(id==="lo-report"){readThreeDays();return}
        if(id==="morning"&&loafSlot.practice&&book.day===3){visitCover();return}
        if(id==="morning")awake();
        else if(id==="wander"||id==="leave"){
            toVillage();
            if(book.day===1)toast("地图上有街坊的新邀约啦","map",3.17);
        }
    },
    up(p){
        if(p.button||p.travel>19||stage.age-(stage.photo||-3)<1.399)return;
        stage.photo=stage.age;stage.taken=false;
        playCue("mew",.672);
    },
    leave(){tintCurtain(0)}
};


function afterLanding(p){
    const key=p.key;
    if(key==="home"){
        if(book.phase===4){supper();return}
        dialogue("lin",[
            say("lin","炖菜还要焖一会儿，收了摊再回来吧。我给你留一碗。","listen")],null,"porch","再去转转");
        return;
    }
    if(key==="lan"){
        const lines=[
            "第三声风铃响的时候，我差一点儿把望远镜掉进了海里。可别告诉我的水手。",
            "有一天你也会出海的。到时候，就换我在这里摇铃。",
            "阁楼里的小火车还跑得动吗？我小时候，外婆让我用它往城里运杏子。",
            "在海上，每到夜里，我就看北边那颗最亮的星。知道家在哪儿，就不会慌。",
            "今天让麦粒当大副吧。可得有人守着鱼干，连船长也不许偷吃！"
        ];
        dialogue("lan",[say("lan",lines[(book.day-1)%5],"listen","laugh"),
            say("man","等我收了摊，一起去海边散步吧！","cheer","laugh")],
            null,"porch","说定了",{anchor:[-5.078,4.336,.313],night:book.night?1.668:book.phase===4?.881:.077});
        return;
    }
    if(key==="yard"){yard();return}
    if(key==="chair"||key==="bees"||key==="coffee"){useGarden(p.i);return}
    if(key==="post"){mailbag();return}
    if(key==="su"){visitSoda();return}
    if(key==="gu"){visitTheatre();return}
    if(key==="loft"){visitRail();return}
    if(key==="pu"){visitDining();return}
    toast("沿着海岸散散步吧","wind");
}
