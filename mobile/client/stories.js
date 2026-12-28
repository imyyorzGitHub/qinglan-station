// All spoken scenes are performed at their location on the island. No
// pre-rendered portraits or separate talking heads.
const chime={angle:0,speed:0,grip:0,pressed:false,point:null,display:0};
function coverHtml(){
    const resumed=book.story>0;
    const headline=[...'风铃面包房'].map((v,i)=>'<i class="glyph g'+i+'">'+v+'</i>').join('');
    return '<div class="title-wash"></div><div class="title-safe">'+
        '<div class="brand"><div class="edition"><i></i>晴 岚 港<span></span>第 一 章<i></i></div>'+
        '<h1 aria-label="风铃面包房">'+headline+'</h1>'+
        '<div class="see-breeze">'+icon('wheat')+' 等 风 铃 响 '+icon('wheat')+'</div></div>'+
        '<div class="begin">'+(port.error?'<span class="storage-alert">'+escapeText(port.error)+'</span>':'')+
        (port.ready?action('begin',resumed?'回到第 '+book.day+' 天':'摇响风铃',resumed?'home':'bell','begin-btn'):
                        '<div class="read-diary">收拾手记…</div>')+
        '<span class="pull-hint">'+(!resumed?'也可以用手指拨动金铃':escapeText(job()[1]))+'</span>'+
        (port.store&&!port.error?'':'<span class="unavailable">'+(port.ready?saveLabel():'')+'</span>')+
        '</div>'+soundButton()+'</div>'+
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
    r.canvasShadow(0,-1,12,()=>bakery(r,t,0,0,false,true));
    r.backdrop();
    if(!close||landscape||wide>.45)vista(r,t);
    drawGround(r,!close);
    const parts=when>=2.776;
    if(parts)hillside(r,t,null,false);
    else{
        r.prop('Golden',trs(-7.67,0,.31,.06,1.066));
        r.prop('Lime',trs(-10.052,0,1.849,.551,.611));
        if(landscape)r.prop('Streetlight',trs(-4.285,0,-.876,0,.879));
        const sway=chime.angle+(1-chime.grip)*.023*sin(2.38*t);
        bakery(r,t,0,sway);
    }
    r.prop("Stepladder",trs(.165,0,-1.196,-.108));
    chime.point=camera.project(chimeX,2.493,chimeZ);
    if(close||parts){
        const grip=chime.grip;
        let pose={action:'reach',phase:.45+.157*sin(t*1.612),once:true,close:true,
                   eyes:.317,up:.129,hope:.65,joy:.051};
        if(grip>.023){
            const reaching=grip<.92;
            pose.phase=reaching?lerp(.485,1.,grip/.92):clamp((chime.angle+.23)/.495);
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
    if(!port.ready)return;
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
        if(!chime.point||p.button||!port.ready||book.story)return;
        const point=chime.point;
        if(hypot(point.x-p.x,point.y-p.y)<max(74,view.h*.134)){
            p.bell=true;
            chime.pressed=true;
            haptic();
        }
    },
    move(p){if(p.bell)chime.angle=clamp((p.x-p.ox)/max(214,view.w*.647),-.17,.194)},
    up(p){if(p.bell){chime.pressed=false;beginTrip()}},
    cancel(){chime.pressed=false},
    action(id){if(id==='begin')beginTrip()}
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
    const high=player?1.296:actorSizes[s.npc]*1.296;
    const cy=duo?.363:.397;
    const heading=yaw-k*(duo?.112:.641);
    camera.frame(ax,y+high,az,heading,-.021,
        (duo?2.091:1.771)+.051*cos(time*.572),1,.5,cy);
    const light=s.options.night===undefined?(book.phase===4?.76:.04):s.options.night;
    country(r,time,{x,y,z},true,light);
    if(s.place==='quay'&&s.npc==='lan'&&!book.home)sailHome(r,time);
    const handover=s.options.bread;
    const his=handover&&(s.npc==='tao'||s.index<2);
    const receiving=handover&&!his;
    const pose=(id,side,carries)=>{
        const mood=faceOf(id,s,side);
        if(carries)Object.assign(mood,{action:"hold",once:false,phase:mod(time*.302,1),motion:38});
        if(s.age<.1)mood.snap=true;
        return mood;
    };
    const girl=player||duo?showActor(r,'man',x1,heightAt(x1,z1),z1,yaw+1.208,dt,pose("man",1,receiving)):null;
    const friend=!player||duo?showActor(r,s.npc,x2,heightAt(x2,z2),z2,yaw-1.216,dt,pose(s.npc,-1,his)):null;
    if(s.options.bread){
        const car=his?friend:girl;
        if(car)r.prop('Saltbread',product(parcel(car),trs(0,0,0,0,.947)));
    }
    if(friend&&s.options.copper)r.prop("Copper",product(friend.bone("HandR"),trs(0,-.046,.017,0,1.084,.83)));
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
