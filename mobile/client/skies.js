// Night flight over the same town.

const nightRoute=[
    [9,5.1,10],[-2,6.4,16.1],[-13.3,7.2,9.2],[-17.3,9.133,-.32],[-11.4,9.76,-10.28],
    [1.581,8.411,-13.47],[13.73,6.449,-9.77],[17.71,5.837,.392]
];
function flightPath(f){
    const i=floor(f),u=f-i;
    const read=k=>nightRoute[mod(i+k,nightRoute.length)];
    return read(0).map((x,j)=>{
        const a=read(-1)[j],b=read(1)[j],c=read(2)[j];
        return x+.5*u*((b-a)+u*((2*a-5*x+4*b-c)+u*(3*x-3*b+c-a)));
    });
}
function flightDir(f){
    const a=flightPath(f-.01),b=flightPath(f+.01);
    return atan2(b[0]-a[0],b[2]-a[2]);
}
routes.whaleride={
    enter(s){
        Object.assign(s,{distance:0,swim:0,boost:0,lean:0,offset:0,turn:0,reach:0,ring:-5,miss:-7,
            next:0,score:0,final:false,view:.0,pitch:.0,goal:0,goalPitch:0});
        cue("coda","harbor",.406);
    },
    frame(r,t,dt,s){flyHarbour(r,t,dt,s)},html:skyHud,hud:starsHud,down:skyDown,move:skyMove,up:skyUp,action:skyOption,
    cancel(){stage.goal=0;stage.goalPitch=0}
};
function skyDown(p){p.start=stage.view;p.angle=stage.pitch}
function skyMove(p){
    if(p.button||p.travel<8)return;
    p.handled=true;
    stage.goal=clamp(p.start+(p.ox-p.x)*.00787,-1.091,1.091);
    stage.goalPitch=clamp(p.angle+(p.oy-p.y)*.0026,-.33,.357);
}
function skyUp(p){
    if(!p.button&&!p.handled&&p.travel<=12)answerLantern(stage);
    stage.goal=0;stage.goalPitch=0;
}
function skyOption(id){
    if(id==="leave"){
        if(stage.final){
            landHere(1.348,-.323,-2.674);
            village.turn=.556;
            remember();
            setStage("lamplight");
        }else stageExit();
        return;
    }
    if(id==="ring")answerLantern(stage);
    if(id==="again")setStage("whaleride");
    if(id==="theatre")setStage("stage",{replay:true});
}
function skyHud(s){
    return hudTitle("灯鲸夜游",meter("回铃 "+s.score+" / 5","bell"))+
      '<div id="signal" class="fixed-point"></div>'+
      promptTray(s.final?"海上回了五声铃。带一盏小灯回去，给屋檐下的风铃作伴。":"看到金色的回声圈，点亮它。拖动看看四周。",s.final?
       keyButton("again","再飞一圈","again","small")+action("leave","回家","home","gold"):
       action("ring","摇铃","bell","gold"));
}
function starsHud(s){
    if(s.close&&s.place){
        s.place.y=view.top+max(91,(view.h-view.top-view.bottom)*.308);
        s.place.x=view.left+(.5+(s.next%2?-.174:.176))*(view.w-view.left-view.right);
    }
    positionTag("signal",s.place||{x:0,y:0,depth:-1},!s.final&&s.close);
    if(s.final)return;
    if(s.age-s.miss>1.621)setText("hint",s.close?bellsInSky[s.next]+"的灯亮了。摇铃回应吧！":"沿着海湾飞 · 拖动看看四周");
    setText("signal",bellsInSky[s.next]);
}

const bellsInSky=["面包房","磨坊","花铺","钟楼","码头"];
function answerLantern(s){
    if(s.final||s.age-s.ring<.326)return;
    s.ring=s.age;
    if(!s.close){
        playCue("bell",.437);
        s.miss=s.age;
        setText("hint","等金圈展开，镇上的灯就能听见了。");
        return;
    }
    const heard=s.next;
    s.answered|=1<<heard;
    s.score=count(s.answered);
    s.close=false;
    playCue("tidebell",.818,.938+.078*heard);haptic("medium");
    scatterAt(s.place,true);
    if(s.score>=5){
        s.final=true;book.expeditions.shows=8;
        note("nighttrip");checkpoint();touchUp();playCue("horn",.765);
    }else{
        toast(bellsInSky[heard]+"回应了！","bell",1.663);
        touchUp();
    }
}
function skyPrompt(s,f){
    if(s.final)return;
    // Five light cues per circuit. A missed lantern stays in the sky and
    // circles back. The player may linger at a call and look around.
    const slot=mod((f-.614)/1.6,5);
    let j=0,d=6,offset=0;
    for(let k=0;k<5;k++){
        if(s.answered&(1<<k))continue;
        const x=mod(k-slot+2.5,5)-2.5;
        const distance=x<-.334?x+5:x;
        if(distance<d){j=k;d=distance;offset=x}
    }
    s.close=offset<.284&&offset>=-.334;
    s.next=j;s.distanceTo=d;
    if(s.close&&!s.place)s.place={x:0,y:0,depth:1};
}
function flyHarbour(r,t,dt,s){
    const quiet=book.calm?1:0;
    if(s.answered===undefined)s.answered=0;
    if(s.distance===0)skyPrompt(s,0);
    // If a bell hasn't been heard, slow down as we approach and hold at
    // the point of closest approach. No time limit is applied to a call.
    if(s.close&&s.distanceTo<.026&&s.cue!==s.next){
        s.cue=s.next;playCue("bell",.322,1.329+.055*s.next);haptic();
    }
    const linger=!s.final&&s.close&&s.distanceTo<.026;
    const target=linger?0:(quiet?.177:.253)*(!s.final&&s.close?.637:1);
    s.boost=lerp(s.boost,target,follow(3.86,dt));
    s.distance+=dt*s.boost;
    skyPrompt(s,s.distance);
    s.swim+=dt*(.996+4.832*s.boost);
    const f=s.distance,p=flightPath(f),a=flightDir(f);
    const lean=wrapAngle(flightDir(f+.2)-flightDir(f-.2));
    s.lean=lerp(s.lean,clamp(lean,-.54,.54),follow(3.74,dt));
    s.view=lerp(s.view,s.goal,follow(4.556,dt));
    s.pitch=lerp(s.pitch,s.goalPitch,follow(5.114,dt));
    const intro=quiet?1:ramp(.1,4.387,s.age);
    const yaw=a+2.113+s.view+.197*sin(.287*t)*(1-quiet);
    const radius=view.land?10.45:11.868;
    const pitch=clamp(.213+s.pitch+.131*intro+.033*sin(.671*s.swim),.056,.83);
    const wp=centreScreen(88,127,.5,.556);
    const ppm=min(wp.width/9.693,wp.height/5.716);
    const bob=.133*sin(.99*s.swim)+2.689*s.pitch;
    frameAt(p[0],p[1]+1.132+bob,p[2],yaw,pitch,radius,ppm*(1.13-.117*intro),wp);
    country(r,t,{x:p[0],y:p[1],z:p[2]},true,1.761);
    const roll=quiet?0:-s.lean*.237;
    const m=trs(p[0],p[1]+bob,p[2],a,.533,-.016+.022*sin(s.swim),roll);
    lanternBody(r,t,m,s.swim,100,1,s.lean,false);
    const seat=point(m,-.401,2.579,2.),foot=point(m,.431,2.579,2.);
    const calling=s.age-s.ring;
    showActor(r,"man",seat[0],seat[1]-.405,seat[2],a-.348,dt,
      {action:"seated",size:.847,lean:roll,noShadow:true,joy:.516+.439*(1-ramp(.2,1,calling)),
       turn:.211*sin(t*.91)+.249,tilt:.084+.071*sin(.671*t),eyes:.216,mouth:calling<.751?.513:0});
    kitten(r,foot[0],foot[1],foot[2],a+.447,0,0,.836);
    if(calling<1.117&&!book.calm){
        const phase=ramp(0,1.117,calling);
        r.disc(trs(seat[0],seat[1]-.28,seat[2],0,1.327+phase*3.849),[1,.799,.29,-max(.001,1-phase)]);
    }
}


// A souvenir tied to the actual awning. It stays on the shop in later days.
function hangingLamp(r,t,u){
    const bracket=trs(shopX+4.4,2.599,shopZ+3.24,.381,1.504);
    r.prop("HookLo",bracket);
    const [x,y,z]=point(bracket,.544,.089,.71);
    const pivot=trs(x,y,z,.121*sin(.714*t),1,.089*cos(t*1.34),.101*sin(t*1.422));
    const length=.432+.57*(1-u);
    r.prop("Sashcord",product(pivot,trs(0,0,0,0,.78,0,0,length,.78)));
    const whale=product(pivot,trs(0,-length-.108,0,-1.365+.395*sin(t*1.109),.0571,.086*sin(t*2.839),-.05));
    lanternBody(r,t,whale,1.836*t,100,.631+.369*u,0,true,true);
    return projectM(whale);
}
routes.lamplight={
    enter(s){cue("nocturne","harbor",.309);s.flash=false},
    frame(r,t,dt,s){
        const u=book.calm?1:ramp(.152,1.625,s.age);
        const area=centreScreen(63,view.land?65:153);
        const ppm=min(area.width/1.598,area.height/1.346);
        frameAt(chimeX+.31,chimeY-.42,chimeZ,.261+.167*u,-.253,2.351,ppm,area);
        r.start(t,1,.907);
        r.canvasShadow(0,-1,12,()=>bakery(r,t,0,0,true,true));
        r.backdrop();vista(r,t);
        const pulse=Math.exp(-max(0,s.age-1.319)*1.971)*ramp(1.352,1.587,s.age);
        bakery(r,t,.862,(.037+.182*pulse)*sin(t*2.269),true);
        s.lamp=hangingLamp(r,t,u);
        if(!s.flash&&u>=.984){
            s.flash=true;haptic();playCue("tidebell",.768,1.178);scatterAt(s.lamp);
        }
    },
    html(){return hudTitle("风铃的邻居")+
        promptTray("从今往后，妈妈远远看见这盏灯，就知道我们在等她。",action("leave","回到店前","home","gold"))},
    up(p){if(!p.button&&p.travel<9&&stage.lamp){playCue("bell",.808);scatterAt(stage.lamp)}},
    action(id){if(id==="leave")stageExit()}
};
