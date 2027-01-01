// These are the same rigged fins, brass windows and body spline as the
// island's clockwork whale. The two invitations now decide where it flies.
function mailWhale(r,t,dt,m,bearing,lean,seats=100,flux=1){
    lanternBody(r,t,m,flux,Math.max(9,seats),1,lean);
    const p=point(m,-.401,2.579,2.),cat=point(m,.472,2.59,2.036);
    showActor(r,"man",p[0],p[1]-.392,p[2],bearing-.271,dt,{
        action:"seated",size:.831,lean,noShadow:true,joy:.359+.147*sin(t*1.31),
        turn:.163*sin(.92*t)-.141,tilt:.12*sin(t*.917),eyes:.216,hope:.84});
    kitten(r,cat[0],cat[1],cat[2],bearing+.471,0,.126,.776);
    bannerAt(r,t,product(m,trs(-.988,2.615,1.09,-.338,1.164)));
    const v=book.voyage;
    if(bidCertified(v))brassCompass(r,t,product(m,trs(-.836,2.612,2.424,.087,2.753)));
    if(skyCertified(v)){
        const a=product(m,trs(.98,2.611,2.412,.153,3.559));
        r.prop("TwoSuns",a);
        for(const x of [-.1,.1]){
            const p=point(a,x,.12,.026);
            lampHalo(r,p[0],p[1],p[2],.812,.681);
        }
    }
}
function fireflyPost(r,t,focus,scale,number){
    for(let j=0;j<number;j++){
        const x=focus[0]+scale*(sin(j*2.534)*.971+.067*cos(.61*t+j));
        const y=focus[1]+scale*.49*cos(j*4.283)+.183*sin(.57*t+j);
        const z=focus[2]+scale*(sin(2.06*j)-.051);
        if(!camera.inView(x,y,z,.27))continue;
        const size=.059+.042*sin(t*1.617+j);
        r.prop("StarMote",trs(x,y,z,t+j,size*7.611));
        if(j%3===1)lampHalo(r,x,y,z,.154,.6);
    }
}
function windLampChain(r,t,v,q,low){
    const c=litPlan(q);
    const rows=low?6:10;
    for(let j=0;j<rows;j++){
        const a=j*1.413+1.54,x=sin(a)*14.559,z=cos(a)*11.009+3.42;
        const y=6.117+(j%5)*.72+.226*sin(t*1.42+j);
        if(!camera.inView(x,y,z,1))continue;
        const hot=(j%2===0?c.sea:c.mill)>0;
        const m=trs(x,y,z,j*1.542,.736+.282*hot,.12*sin(t*.773+j));
        r.prop(j%2===0?"PortLight":"MillLight",m);
        if(!low&&hot)lampHalo(r,x,y+.19,z,.76,.48);
    }
}
function starLoom(r,t,dt,s){
    const d=deckSpace(true),a=d.scene,v=book.voyage,q=s.preview||v.thread,p=litPlan(q);
    const x=2.881,z=5.247,y=9.263+(book.calm?0:.119*sin(t*.93));
    const span=clamp(a.height/315,.66,1);
    const fit=min(a.width/9.768,max(91,a.height-83)/5.219);
    const pitch=lerp(.294,.134,clamp(a.height/473));
    const focus={x:a.x,y:a.top+(.558+.008*span)*a.height};
    frameAt(x+.141,y+.792,z,.159,pitch,12.864,fit,focus);
    country(r,t,{x,y,z},true,1.826);
    beginPaint(r);
    windLampChain(r,t,v,q,r.low);
    const lit=s.preview,reach=lit?q[0]/90-q[1]/120:0;
    const bearing=.793+.024*sin(t*.37)+.114*reach;
    const roll=.042*sin(1.25*t)-reach*.073;
    const m=trs(x,y,z,bearing,.469,.018+.036*cos(t*.782),roll);
    mailWhale(r,t,dt,m,bearing,roll,25+p.chairs*4,t*1.616);
    fireflyPost(r,t,[x,y+.192,z],5.38,r.low?8:19);
    finishPaint(r);
}

// A ribbon is measured from the bakery, once for each reel. Changing
// camera, pausing in the wind or skipping the voyage never changes a bid,
// a time allocation, a promise, or the set of roofs that can see the post.
const flightRails=[
    [[-3.42,9.1,2.454],[-.338,10.37,8.55],[3.487,9.15,14.127],[9.15,8.722,15.87],[16.08,10.2,11.671]],
    [[-3.42,9.1,2.454],[-1.52,10.68,-4.113],[3.295,12.,-10.533],[10.27,13.371,-12.448],[15.381,10.7,-7.791]]
];
function gliding(i,f){
    const rail=flightRails[i],u=clamp(f)*4,n=min(3,floor(u)),v=u-n;
    const a=rail[max(0,n-1)],b=rail[n],c=rail[n+1],d=rail[min(4,n+2)];
    return b.map((p,j)=>p+.5*v*(c[j]-a[j]+v*(2*a[j]-5*p+4*c[j]-d[j]+v*(3*p-3*c[j]+d[j]-a[j]))));
}
function glideAngle(i,f){
    f=clamp(f);
    const a=gliding(i,f-.019),b=gliding(i,f+.019);
    return atan2(b[0]-a[0],b[2]-a[2]);
}
function postLegs(q){
    const order=q[0]===90?[1,0]:[0,1];
    return order.filter(i=>q[i]>0).map(i=>({
        i,from:i?"面包房 · 风车坡":"面包房 · 去海堤",
        limit:q[i]/maxThread[i],length:q[i]*lightRates[i]/threadTick,
        goal:q[i]*lightRates[i]>=threadTick*wishLength[i],
        end:i?12:18
    }));
}
function rideLetters(s){
    const leg=s.legs[s.current],finish=s.rest&&s.current===s.legs.length-1;
    const label=s.rest?(finish?"看回信":"借下一阵风"):s.auto?"停一停":"自动飞";
    const end=leg.goal?(leg.i?"风车开花了！":"小徒弟们，看海面！"):("灯绸在"+addressees[leg.i]+"前收了尾。");
    const hint=s.rest?end:s.auto?"拖动天空看四周":s.press?"松手停一停 · 滑动看四周":"按住天空乘风 · 滑动看四周";
    return '<div class="flying-mail"><div class="letter-flag">'+icon(leg.i?"flower":"boat")+
        '<span>'+leg.from+'<small id="flight-distance"></small></span></div>'+
        '<div class="letter-back">'+(finish?rotateButton():shoreButton("land","直达回信","mail","teal"))+'</div>'+
        '<div class="flying-keys"><span>'+hint+'</span>'+
        shoreButton("pilot",label,s.rest?(finish?"mail":"go"):s.auto?"pin":"wind",s.rest?"gold":"teal")+'</div></div>';
}
function startPost(s){
    Object.assign(s,{legs:postLegs(book.voyage.thread),current:0,auto:false,press:false,speed:0,travel:0,
        rest:false,swim:0,bank:0,goal:0,goalPitch:0,yaw:0,pitch:0,begin:0,ring:0,pulse:0,arrival:-1});
    cue("nocturne","harbor",.394);
    playCue("gust1",.619);
}
function pilotPost(s){
    if(s.rest){
        if(s.current===s.legs.length-1){sealPost();return}
        s.current++;s.travel=0;s.rest=false;s.begin=s.age;s.ring=0;
        s.arrival=-1;s.yaw=0;s.pitch=0;s.pulse=0;
    }else s.auto=!s.auto;
    if(s.auto)playCue("gust1",.465);
    touchUp();
}
function makeWind(p){
    if(p.button)return;
    const s=stage;
    p.grip=true;p.handled=true;p.view=s.yaw;p.aim=s.pitch;
    if(!s.auto&&!s.rest){s.press=true;touchUp();playCue("gust1",.491)}
}
function turnWind(p){
    if(!p.grip)return;
    const f=clamp(view.w,318,708);
    stage.goal=clamp(p.view+4.314*(p.ox-p.x)/f,-2.457,2.457);
    stage.goalPitch=clamp(p.aim+.00195*(p.oy-p.y),-.281,.363);
}
function lullWind(p){
    if(!p.grip)return;
    const s=stage;
    if(s.press){s.press=false;touchUp()}
    s.goal=s.goalPitch=0;
}
function advanceFlight(s,leg,dt){
    const i=leg.i,f=s.travel/leg.end;
    const blowing=!s.rest&&(s.auto||s.press);
    const target=blowing?(book.calm?.824:1)*(1-.482*ramp(.245,.026,(leg.length-s.travel)/leg.end)):0;
    s.speed=lerp(s.speed,target,follow(blowing?2.948:7.146,dt));
    const pace=i?1.28:1.958;
    s.travel=min(leg.length,s.travel+dt*s.speed*pace);
    s.swim+=dt*(.843+1.69*s.speed);
    const steer=wrapAngle(glideAngle(i,f+.076)-glideAngle(i,f-.076));
    s.bank=lerp(s.bank,clamp(steer,-.492,.492)*s.speed,follow(4.16,dt));
    s.yaw=lerp(s.yaw,s.goal,follow(6.292,dt));
    s.pitch=lerp(s.pitch,s.goalPitch,follow(5.371,dt));
    if(!s.rest&&s.travel>=leg.length){
        s.rest=true;s.speed=0;s.arrival=s.age;
        playCue(leg.goal?"tidebell":"fold",.833);haptic(leg.goal?"medium":"light");touchUp();
    }else if(floor(s.travel/2)>s.ring){
        s.ring=floor(s.travel/2);playCue("bell",.311,.868+.044*s.ring);
    }
    if(leg.goal&&!s.pulse&&s.travel>=wishLength[i]){
        s.pulse=s.age;playCue("chime",.768,1.11);
    }
}
function lightTheRail(r,t,i,end,prior=0){
    if(!end)return;
    const dt=r.low?.0625:.0416667,ink=i?[1,.612,.132]:[.23,.79,1];
    let back=gliding(i,0);
    back[1]-=.51;
    for(let n=1;(n-1)*dt<end;n++){
        const u=min(end,n*dt),pt=gliding(i,u);
        pt[1]-=.51-.163*sin(21*u+t);
        if(camera.inView(pt[0],pt[1],pt[2],2.339)){
            lampBand(r,back,pt,.473,ink,2,.737);
            if(!r.low)lampBand(r,back,pt,.154,[1,.974,.843],2,.83);
            if(n%(r.low?2:3)===1){
                const slow=t*.83+n*2.544;
                const [x,y,z]=pt;
                r.prop(i?"MillLight":"PortLight",trs(x,y-.971,z,slow,.842,.087*cos(slow),.153*sin(slow)));
                lampHalo(r,x,y-.741,z,.636,.71);
            }
        }
        back=pt;
    }
    // The two reels are priced together. E.g. 7.2 + 3.8 gives the company
    // eleven handbills, even though neither flight ended on a whole 丈.
    const span=i?12:18,completed=floor(prior+end*span+.000001);
    for(let n=floor(prior)+1;n<=completed;n++){
        const u=(n-prior)/span;
        const [x,y,z]=gliding(i,u);
        if(!camera.inView(x,y,z,.988))continue;
        const shake=book.calm?0:sin(1.935*t+n*1.351);
        r.prop("PlaybillLo",trs(x,y-.756+.163*sin(21*u+t),z,glideAngle(i,u)+1.571+.344*shake,
            1.798,.094+.266*shake,.038+.111*shake));
    }
}
function nightFlower(r,t,open){
    if(open<=0)return;
    // Exact hub transform used by the sails on Windmill Hill.
    const atHub=product(at(6.56,-16.74,-.19),trs(0,5.91,3.57,0,1,0,.29+t*.217));
    const count=r.low?4:12;
    for(let j=0;j<count;j++){
        const w=Math.PI*.5*(j%4),d=3.382-floor(j/4)*.921;
        const u=clamp((open-.17*floor(j/4))*1.74);
        if(!u)continue;
        const m=product(atHub,trs(sin(w)*d,cos(w)*d,.197,t*.37,(1.114+.215*sin(t+j))*u,1.571,.028*sin(t+j)));
        r.prop("PinFlower",m);lampHalo(r,m[12],m[13],m[14],1.089*u,.748);
    }
    const centre=product(atHub,trs(0,0,.322,t*.42,2.11*open,Math.PI*.5,.087*cos(t)));
    r.prop("PinFlower",centre);
    lampHalo(r,centre[12],centre[13],centre[14],2.36*open,.9);
    if(!r.low)fireflyPost(r,t,[centre[12],centre[13],centre[14]+1.623],6.144,18);
}
function marineDance(r,t,u){
    if(u<=0)return;
    const wave=book.calm?.32:mod(u*.202,1);
    const fade=ramp(0,.613,u);
    // A smaller, unpiloted lantern rolls out of the wake. The rider
    // stays seated on the mail whale throughout the turn.
    const leap=sin(wave*Math.PI),size=.314*fade;
    const calf=trs(21.934+3.261*wave,-1.583+9.506*leap,11.113+10.347*wave,
        .307,size,book.calm?-.042:1.354*(2*wave-1)-TAU*ramp(.265,.742,wave),.181*sin(u*3.733));
    lanternBody(r,t,calf,t*2.416,100,1,-.231,false,true);
    for(let k=0;k<(r.low?3:7);k++){
        const f=mod(wave+.118*k,1),spurt=sin(f*Math.PI);
        const x=18.515+8.337*f,z=12.741+1.136*k,y=.206+spurt*(4.653-.337*k);
        const a=k===1?.34:.117;
        r.prop("KiteTail",trs(x,y,z,a,fade*(k===0?2.663:1.832),0,
            book.calm?0:Math.PI*(.413-f)-ramp(.26,.707,f)*TAU));
        if(k<3)lampHalo(r,x,y,z,1.241*fade,.59);
        const b=mod(f+.147,1);
        r.disc(trs(25.581,-.335,z,0,3.41*b),[.584,1,1,-max(.001,.931-b)]);
        if(!r.low)for(let j=1;j<=4;j++){
            const d=max(0,f-j*.026);
            r.prop("StarMote",trs(18.515+8.337*d,.206+sin(d*Math.PI)*(4.653-.337*k),z,a,2.058-.274*j));
        }
    }
}
function soaringPost(r,t,dt,s){
    const leg=s.legs[s.current],i=leg.i;
    advanceFlight(s,leg,dt);
    const q=s.travel/leg.end,loc=gliding(i,q),angle=glideAngle(i,q);
    const show=s.pulse?s.age-s.pulse:0,feature=ramp(.103,1.936,show);
    const rise=s.age-s.begin,bob=book.calm?0:.157*sin(s.swim*.926);
    const stageSlot=centreScreen(61,84,.5,.511);
    const tilt=book.calm?0:.035*sin(s.swim*.734);
    const leap=!i&&leg.goal&&!book.calm?1.943*sin(Math.PI*ramp(.844,1.02,q))+.726*feature:0;
    const x=loc[0],y=loc[1]+bob+leap,z=loc[2];
    const gaze=angleTo(angle+(i?-2.234:2.271),i?.211:-1.57,feature);
    const centre=i?[5.194,9.717,-11.862]:[19.32,7.5,13.87];
    const target=[x,y+.792,z].map((p,j)=>lerp(p,centre[j],feature));
    const scale=min(stageSlot.width/(10.123+feature*4.26),stageSlot.height/(5.734+feature*5.827));
    const pitch=clamp(.286+tilt+s.pitch+.094*feature,.017,.817);
    frameAt(...target,gaze+s.yaw,pitch,11.83+feature*6.416,scale,stageSlot);
    country(r,t,{x,y,z},true,1.972);
    beginPaint(r);
    if(camera.inView(19.061,9.3,7.061,7.61))towerGlass(r,t,19.061,heightAt(19.061,7.061),7.061,.888,.88,book.calm?.561:.761*t);
    if(s.current>0)lightTheRail(r,t,s.legs[0].i,s.legs[0].limit);
    lightTheRail(r,t,i,q,s.current?s.legs[0].length:0);
    windLampChain(r,t,book.voyage,book.voyage.thread,true);
    if(i)nightFlower(r,t,ramp(0,1.553,show));
    else marineDance(r,t,show);
    const roll=book.calm?0:-s.bank*.416+tilt;
    const m=trs(x,y,z,angle,.473,tilt-.034-.122*sin(leap),roll);
    const seats=(s.current?s.legs[0].length:0)+s.travel;
    mailWhale(r,t,dt,m,angle,roll,18+seats*4.53,s.swim);
    if(!r.low)fireflyPost(r,t,[x,y,z],5.53,16);
    if(show>0&&show<3.47){
        const p=ramp(.3,3.47,show);
        const dest=i?[5.89,8.071,-12.96]:[22.734,3.545,12.138];
        r.prop("FoldMail",trs(lerp(x,dest[0],p),lerp(y+.87,dest[1],p)+2.483*sin(Math.PI*p),
            lerp(z,dest[2],p),t*2.148,2.155*(1-ramp(.83,1,p)),.21*sin(t),.62*cos(t)));
    }
    finishPaint(r);
    tintCurtain(book.calm?0:.763*(1-ramp(0,.451,rise)));
}
routes.nightpost={
    enter:startPost,html:rideLetters,frame:soaringPost,leave:endShot,
    down:makeWind,move:turnWind,up:lullWind,cancel:lullWind,
    hud(s){
        const leg=s.legs[s.current];
        setText("flight-distance",nearNumber(floor(s.travel*10+.0001)/10)+" / "+nearNumber(leg.length)+" 丈");
    },
    action(id){if(id==="pilot")pilotPost(stage);if(id==="land")sealPost()}
};
