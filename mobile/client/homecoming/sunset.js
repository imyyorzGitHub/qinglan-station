// The ferry can only cross once the player has physically laid a clear route.
// The bell tongue comes home in the captain's pocket, never as a cash prize.
function boardFerry(){
    const p=book.dawn;
    if(book.story!==4||p.spend<=0||!p.sent||!pilotCourse(p.marks).clear)return;
    p.departed=true;
    checkpoint();returning();
}
routes.returning.enter=function(){
    cue("coda","harbor",.335);
};
routes.returning.hud=function(s){
    setText("line",s.age<.969?"":s.age<3.68?"汽笛声从港里传来了。":
        s.age<4.374?"":s.age<6.276?"小满——！":"妈妈！");
};
function arrivalScene(){
    if(!book.dawn.departed)return;
    tintCurtain(0);
    const path=pilotCourse(book.dawn.marks);
    dialogue("lan",[
        say("man","船长！看见我给你挪的两盏灯了吗？","salute","laugh"),
        say("lan",shortestCrossing(path)?"看见啦。你绕的路可真短。刚拐过第二道弯……":"看见啦。过了最后一块礁石，我还看见……","listen","laugh"),
        say("lan","我看见防波堤上有顶草帽，跑得比船还快。","wave","laugh"),
        say("man","那是我在追你呀！","cheer","laugh"),
        say("lan","一整个夏天，我一直在等那顶草帽来接我。","listen","laugh"),
        say("lan","把手伸出来。答应你的杏花铃舌，还在我口袋里呢。","hand","laugh")
    ],()=>setStage("handinhand"),"quay","牵手回家",{night:.973,anchor:[3.218,21.328,3.142]});
}
// A free, skippable coda. The wind does the work if the player listens.
// The old game's paid clapper and three mandatory strikes are unreachable.
const codaBell=routes.chime.enter;
Object.assign(routes.chime,{
    enter(s){s.free=true;codaBell(s);s.next=.55;playCue("lanyard",.69)},
    frame(r,t,dt,s){
        chimeFrame(r,t,dt,s);
        if(!s.finger&&!input&&s.age>s.next&&s.count<3&&s.cool<=0){
            s.next=s.age+1.55;leadChime();
        }
        if(s.count>=3&&s.age-s.flash>1.69)closeEvening();
    },
    html(s){
        const words=["妈妈把新铃舌挂回屋檐下。","第一声，给外婆。","第二声，给妈妈。","第三声，给今天的守灯人。"];
        return skipButton("回家")+'<div class="subtitles">'+words[min(s.count,3)]+'</div>';
    },
    action(id){if(id==="skip"||id==="leave")closeEvening()},
    leave(){tintCurtain(0)}
});
function ringTogether(){
    if(!book.dawn.departed)return;
    if(!book.home){
        book.story=5;book.hung=true;book.home=true;
        book.rings=3;book.dawn.desk=false;checkpoint();
    }
    tintCurtain(0);playChime();
}
// Rotate a whole limb at one joint in skeleton space. Untouched animation
// keeps the shoulder, cloth, face and footfalls on the original walk cycle.
function diff3(a,b){return [a[0]-b[0],a[1]-b[1],a[2]-b[2]]}
function dot3(a,b){return a[0]*b[0]+a[1]*b[1]+a[2]*b[2]}
function unit3(a){
    const n=max(.000001,hypot(...a));return a.map(v=>v/n);
}
function pivotTo(actor,joint,source,target){
    const root=actor.joints[joint],base=point(actor.global[root]);
    const a=unit3(diff3(source,base)),b=unit3(diff3(target,base)),cosine=dot3(a,b);
    const q=[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0],1+cosine];
    const spin=nextM();
    quatToMatrix(spin,cosine<-.99999?[0,0,1,0]:q,0,0,0);
    const center=point(spin,...base);
    for(let j=0;j<3;j++)spin[12+j]=base[j]-center[j];
    for(let i=root;i<actor.rig.length;i++){
        let n=i;
        while(n>root)n=actor.rig[n][1];
        if(n===root)product(spin,actor.global[i],actor.global[i]);
    }
}
function catchHand(actor,left,x,y,z){
    const side=left?"L":"R",forward=left?1:-1;
    const pt=kind=>point(actor.global[actor.joints[kind+side]]);
    const shoulder=pt("Arm"),elbow=pt("Fore"),wrist=pt("Hand");
    const world=actor.world;
    // Invert the uniform-scale pose without changing either arm length.
    const offset=diff3([x,y,z],point(world));
    const aim=[0,4,8].map(i=>(world[i]*offset[0]+world[i+1]*offset[1]+world[i+2]*offset[2])/(actor.size*actor.size));
    aim[0]-=.026*forward;aim[1]+=.021;
    const reach=diff3(aim,shoulder);
    const u=unit3(reach),d=hypot(...reach);
    const A=hypot(...diff3(elbow,shoulder)),B=hypot(...diff3(wrist,elbow));
    const depth=clamp(d,abs(A-B)+.001,A+B-.003);
    const projection=(A*A-B*B+depth*depth)/(2*depth);
    const radius=sqrt(max(0,A*A-projection*projection));
    const pole=[forward*.491,-.891,-.827];
    const v=unit3(pole.map((e,i)=>e-u[i]*dot3(pole,u)));
    const dest=shoulder.map((e,i)=>e+u[i]*projection+v[i]*radius);
    pivotTo(actor,"Arm"+side,elbow,dest);
    pivotTo(actor,"Fore"+side,pt("Hand"),aim);
    const m=actor.global[actor.joints["Hand"+side]],h=point(m);
    pivotTo(actor,"Hand"+side,point(m,0,-.071,.013),[h[0]+forward*.035,h[1]-.077,h[2]+.012]);
}
function withCaptain(r,id,x,z,dt,stride,touch,swivel){
    const girl=id==="man",actor=person(id);
    const pose=trs(x,.058,z,Math.PI,actor.size);
    actor.animate(pose,r.wind[0],dt,{action:"walk",phase:mod(stride,1),turn:swivel*(girl?.281:-.261),
        eyes:(girl?.38:-.29)*swivel,tilt:swivel*(girl?-.233:.159),joy:.67,snap:true,flour:girl?.483:0});
    catchHand(actor,girl,...touch);
    r.disc(trs(x,.072,z,0,.451,0,0,1,.341),[.124,.062,.15,.428]);
    r.actor(actor,pose,true);
}
routes.handinhand={
    html(){return skipButton()+'<div class="subtitles" id="line"></div>'},
    frame(r,t,dt,s){
        const k=clamp(s.age/6.92),walk=k*7.9,z=22.053-walk;
        const joy=ramp(.83,2.32,s.age)*(1-ramp(4.6,6.61,s.age));
        const u=3.173+.079*cos(k*5);
        const tune=cos(walk*4.792);
        const h=ramp(.19,5.86,s.age)*(book.calm?0:1),slot=centreScreen(41,51,.51,.489);
        frameAt(u,1.15-.11*h,z,3.015+.157*h,.032+.021*h,5.136,
            min(slot.width/2.472,slot.height/2.595)*(.905+.167*h),slot);
        country(r,t,{x:u,y:.066,z},true,1.016+.061*k);
        const touch=[u,.955+.043*tune,z-.159+.044*sin(walk*4.792)];
        withCaptain(r,"man",u+.354,z+.018,dt,walk/1.303,touch,joy);
        withCaptain(r,"lan",u-.354,z-.011,dt,walk/1.499+.1,touch,joy);
        kitten(r,u+.843,.066,z-.31,3.294,2.39,.61,.867);
        if(floor(walk*1.5)!==s.foot){
            s.foot=floor(walk*1.5);playCue("walk"+(1+s.foot%4),.462);
        }
        tintCurtain(book.calm?0:.966*(1-ramp(0,.465,min(s.age,6.92-s.age))));
        if(k>=1)ringTogether();
    },
    hud(s){setText("line",s.age<1.35?"":s.age<4.08?"小满，今天长高了。":"是踮着脚呢。")},
    action(id){if(id==="skip")ringTogether()},leave(){tintCurtain(0)}
};
function closeEvening(){
    if(book.home&&book.dawn.departed)setStage("homeward");
}
function closingCard(s){
    if(s.ask){
        return dayBox("如果，再来一炉……",'<p>回到点火前，案板和订条照旧。上回的小票、算式和留样都夹在手账里。</p>'+
            '<p class="minor">钱匣清空，塔灯会熄灭，妈妈的船回到外湾。若想连手账也清空，可以从清晨重来。</p>',
            shoreButton("newday","从清晨重来","sun","light")+shoreButton("rewind","回到点火前","again","jade"),440);
    }
    const p=book.dawn,course=pilotCourse(p.marks);
    const title=p.spend===10?"全港的一盏灯":"蓝布包里的灯";
    const caption=p.spend===10?"小满的十枚，街坊的一枚。窗边的座位坐满了。":"灯钱一枚不差。剩下的那颗杏，留给了妈妈。";
    return '<div class="portrait-card"><div class="family-title"><small>'+icon("wheat")+' 晴岚港 · 今夜靠岸 '+icon("wheat")+'</small>'+
       '<h2>'+title+'</h2></div><div class="family-bottom"><p>'+caption+'</p>'+
       '<small>引航 '+course.length.toFixed(1)+' 里　·　'+(shortestCrossing(course)?"最短安全航线":"余潮 "+(tideLimit-course.length).toFixed(1)+" 里")+'</small>'+
       '<div class="family-actions">'+shoreButton("replay","再试一次","again","teal")+
       shoreButton("receipt","这一炉的运筹学","book","amber")+'</div></div></div>'+
       '<div class="photo-turn">'+rotateButton()+'</div>';
}
routes.homeward={
    enter(){cue("nocturne","harbor",.26)},
    html:closingCard,frame:porchPortrait,
    action(id){
        if(id==="receipt")showNotes("bill","homeward");
        if(id==="leave"){stage.ask=false;touchUp()}
        if(id==="replay"){stage.ask=true;touchUp()}
        if(id==="newday"&&stage.ask)newSunrise();
        if(id==="rewind")rewindMorning();
    },
    leave(){tintCurtain(0)}
};

function porchPortrait(r,t,dt,s){
    const v=safeFrame();
    const land=view.land;
    const top=land?14:76,foot=land?83:147;
    const width=v.w,height=max(v.h-foot-top,98);
    const zone={width,height,x:v.l+width*(land?.568:.488),y:v.t+top+height*.521};
    const rest=book.calm?1:ramp(0,4.23,s.age);
    const x=-.329,z=.615;
    const zoom=min(width/2.94,height/2.86)*(1.04-.047*rest);
    frameAt(x,1.318,z,.267-.071*rest,.044-.031*rest,5.494,zoom,zone);
    country(r,t,{x,y:0,z},true,1.093+.311*rest);
    const wave=clamp(s.age/2.408),still=wave===1;
    const family={joy:still?.517:.946,hope:.367,close:true};
    showActor(r,"lin",x-.756,heightAt(x-.756,z),z,.598,dt,Object.assign({},family,
        {action:"idle",tilt:.142,turn:.252,lean:-.031}));
    showActor(r,"lan",x+.773,heightAt(x+.773,z),z,-.246,dt,Object.assign({},family,
        {action:still?"idle":"salute",phase:still?undefined:wave,tilt:.055,lean:.048}));
    showActor(r,"man",x,heightAt(x,z+.418),z+.418,.197,dt,Object.assign({},family,
        {action:still?"idle":"cheer",phase:still?undefined:wave,joy:.85,flour:.643,cock:.084}));
    kitten(r,x-.58,heightAt(x-.58,z+.72),z+.72,1.112,0,.468,1.);
}
