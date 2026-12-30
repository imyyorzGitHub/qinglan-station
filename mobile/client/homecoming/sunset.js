// No automatic top-up. The action that calls the ship is a choice the
// player has paid for. The boat and the family always come home.
function runToSea(){
    setStage("breakwater");
}
function boardFerry(){
    book.dawn.departed=true;
    checkpoint();
    returning();
}
routes.breakwater={
    enter(){cue("evening","harbor",.38);playCue("gull",.76)},
    html(){return skipButton()+'<div class="subtitles" id="shore-words"></div>'},
    frame(r,t,dt,s){
        const a=s.age,h=ramp(0,3.48,a),moving=a<3.43;
        const x=3.386+.145*sin(4.12*h),z=13.68+7.54*h;
        const k=book.calm?.5:h;
        const focus=centreScreen(52,66,.498,.489);
        if(a<3.29){
            frameAt(3.28,1.04,z,.277-.421*k,.251-.116*k,4.114,min(focus.width/2.92,focus.height/2.466),focus);
        }else{
            const y=ramp(3.29,5.61,a);
            frameAt(3.129,1.209,z-.138,.475-.326*y,-.032,2.712,min(focus.width/1.91,focus.height/1.626),focus);
        }
        country(r,t,{x,y:.052,z},true,.958);
        showActor(r,"man",x,.054,z,.036,dt,{action:moving?"run":"wave",
            phase:moving?mod((z-13.68)/2.233,1):clamp((a-3.43)/2.22),once:!moving,
            close:true,joy:.728,mouth:moving?.053:.436+.194*sin(t*9.6),up:.224,tilt:-.185});
        kitten(r,x+.423,.065,z-.389,-.167,moving?3.61:0,.72,1.03);
        if(moving){
            const foot=floor((z-13.68)*1.18);
            if(foot!==s.foot){playCue("walk"+(foot%4+1),.91);s.foot=foot}
        }else if(!s.shout){playCue("hello",1.24);haptic();s.shout=true}
        const cut=min(a,abs(a-3.29),5.882-a);
        tintCurtain(book.calm?0:.81*(1-ramp(0,.213,cut)));
        if(a>=5.882)boardFerry();
    },
    hud(s){setText("shore-words",s.age<3.29?"跑到防波堤尽头，风把帽檐掀了起来。":"妈妈——！这里！")},
    action(id){if(id==="skip")boardFerry()},leave(){tintCurtain(0)}
};
// After the first stroke the wind can finish the call. A player can make
// the second and third strokes by hand, but needn't tap through three cues.
const curtainChime=routes.chime.enter;
Object.assign(routes.chime,{
    enter(s){
        curtainChime(s);s.onWind=!!book.rings;
        if(book.dawn.spend===11)playCue("lanyard",.872);
    },
    frame(r,t,dt,s){
        chimeFrame(r,t,dt,s);
        if(stage!==s)return;
        if(s.count)s.onWind=true;
        if(!s.answer&&s.onWind&&!s.finger&&s.cool<=0&&!input&&s.age-(s.flash||0)>1.135&&s.age-(s.breath||0)>.601){
            s.breath=s.age;leadChime();
        }
        if(!s.answer&&s.finger&&s.cool<=0)s.breath=s.age;
    },
    html(s){
        return marketTag("屋檐下",book.dawn.spend===11?"杏花铃和红绸":"杏花铃","bell")+
          '<div class="bell-line">'+(s.count?
              '<span>'+["","第一声，过了杏树。","第二声，越过防波堤。","第三声，海上传来了回音。"][s.count]+'</span>':
              shoreButton("ring",s.tied?"拨一拨":"挂上铃舌","bell","ivory"))+'</div>';
    },
    action(id){if(id==="ring"&&!stage.count)leadChime()}
});
routes.returning.enter=function(){
    if(!book.dawn.departed){book.dawn.departed=true;checkpoint()}
    cue("coda","harbor",.335);
};
routes.returning.hud=function(s){
    const f=book.dawn.spend;
    setText("line",s.age<.969?"":s.age<3.68?f===11?"红绸迎风扬了起来。":f?"汽笛把第三声送了回来。":"汽笛响了，像在答她。":
        s.age<4.374?"":s.age<6.276?"小满——！":"妈妈！");
};
function arrivalScene(){
    tintCurtain(0);
    const pay=book.dawn.spend;
    const words=pay===11?[
        say("man","那么多红屋顶，认得出咱们家吗？","listen","ask"),
        say("lan","一眼就认出来了。只有咱们家的红会动呀。","wave","laugh"),
        say("man","我还敲了三声。一声给你，一声给船……","hand","laugh"),
        say("lan","第三声，我在甲板上喊了你的名字。","cheer","laugh"),
        say("man","听见了！第三声就是留给你的。","salute","laugh")
    ]:pay===10?[
        say("man","妈妈，你在船上听见了吗？","listen","ask"),
        say("lan","第一声很轻。第二声，船上的人都把头探出了窗。","wave"),
        say("man","那第三声呢？","listen","ask"),
        say("lan","第三声，我在甲板上喊了你的名字。","cheer","laugh"),
        say("man","欢迎回家，船长。","salute","laugh")
    ]:[
        book.take>=10?say("man","我把贝币留在钱匣里啦。妈妈，我想自己跑来接你！","hand","laugh"):
            say("man","你找到我了！可是风铃……今天没响。","listen","worry"),
        say("lan","我看见防波堤上有顶草帽，跑得比船还快。","wave","laugh"),
        say("man","我都踮到脚尖了。","hand","laugh"),
        say("lan","一整个夏天，我一直在等那顶草帽来接我。","listen","laugh")
    ];
    dialogue("lan",words,()=>setStage("handinhand"),"quay","牵手回家",{night:.943,anchor:[3.218,21.328,3.142]});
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
        if(k>=1)closeEvening();
    },
    hud(s){setText("line",s.age<1.35?"":s.age<4.08?"小满，今天长高了。":"是踮着脚呢。")},
    action(id){if(id==="skip")closeEvening()},leave(){tintCurtain(0)}
};
const shoreTitles=["岸边的草帽","第三声风铃","会动的红绸"];
function closeEvening(){
    if(!book.home){
        book.story=5;book.home=true;
        book.dawn.desk=false;checkpoint();
    }
    setStage("homeward");
}
function closingCard(s){
    if(s.ask){
        return dayBox("如果，再来一炉……",'<p>回到点火前，案板和订条照旧。上回的小票、算式和留样都夹在手账里。</p>'+
            '<p class="minor">钱匣会清空，风铃会回到坏掉的时候。若想连手账也清空，可以从清晨重来。</p>',
            shoreButton("newday","从清晨重来","sun","light")+shoreButton("rewind","回到点火前","again","jade"),440);
    }
    const p=book.dawn;
    const n=p.spend===11?2:p.spend?1:0;
    const words=["风铃没响，海那边的汽笛却答应了我。","后来，每当风来，妈妈就喊一遍我的名字。","天都黑了，妈妈还在看那一小截红绸。"];
    return '<div class="portrait-card"><div class="family-title"><small>'+icon("wheat")+' 晴岚港 · 归航日 '+icon("wheat")+'</small>'+
       '<h2>'+shoreTitles[n]+'</h2></div><div class="family-bottom"><p>'+words[n]+'</p>'+
       '<small>今日收了 '+book.take+' 枚　·　钱匣里还留着 '+book.coins+' 枚</small>'+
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
