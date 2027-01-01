const village={
    x:-.473,y:0,z:.721,yaw:.18,speed:0,vy:0,air:0,fly:false,step:0,foot:0,
    turn:0,zoom:1,pitch:.392,dx:0,dz:0,look:false,
    trail:[],dest:null,walking:false,caller:null,pending:null,hold:0,hand:0,
    walkTick:0,nextWalk:0,gesture:"",since:0,nearest:null,active:null,
    cat:{x:.984,y:0,z:-.719,yaw:-1.81,speed:0,joy:0},
    anchors:[],markers:[],targetPoint:null
};
const spotNames={
    lin:"找外婆",tao:"找陶叔",sluice:"转水槽",mill:"磨面粉",table:"案板",oven:"砖炉",
    counter:"售卖窗",bell:"风铃",home:"回家",tree:"摇杏树",shell:"拾陶贝",cat:"摸摸麦粒",
    lift:"乘上升风",letter:"取风信",su:"阿穗的汽水",gu:"顾先生的灯影戏",pu:"试吃餐车",
    loft:"阁楼火车",lan:"找妈妈",post:"小镇信箱",zhu:"找阿珠",paint:"布置院子",yard:"海边小院",chair:"坐一会儿",bees:"收蜜",coffee:"请妈妈喝茶"
};
function landHere(x,z,yaw=0){
    const a=village;
    if(!validFoot(x,z)){
        meshRoads();
        const q=NAV.points[gridNearest({x,z})];
        x=q.x;z=q.z;
    }
    Object.assign(a,{x,y:heightAt(x,z),z,yaw,turn:abs(x-pier.x)<2.831&&z>10?3.116:.096,
               dx:x,dz:z,speed:0,vy:0,air:0,fly:false,gesture:'',step:0,hold:0});
    // The hand-off shot keeps Grandma to the left and the mailbox
    // clear of Man's face, including when resuming here after a pause.
    if(book.story===2&&abs(x+.493)<.04&&abs(z-.713)<.04){
        a.turn=.556;a.pitch=.292;
    }
    const pet=a.cat;
    const left=validFoot(x+.786,z)?1:-1;
    Object.assign(pet,{x:x+.786*left,z,y:heightAt(x+.786*left,z),speed:0,yaw:yaw-.7});
    stopWalking();
}
function stopWalking(keepThumb=false){
    village.trail=[];village.dest=null;village.pending=null;
    village.walking=false;
    if(!keepThumb)village.held=null;
}
function remember(){
    const a=village;
    if(!a.air&&validFoot(a.x,a.z,.146))
        book.position=[+a.x.toFixed(3),+a.z.toFixed(3),+wrapAngle(a.yaw).toFixed(3)];
    checkpoint();
}
function toVillage(reset=false){
    stopWalking();
    if(reset){
        village.dx=village.x;village.dz=village.z;
    }
    setStage('town');
}
function actPose(which,done,length=1.079){
    stopWalking();
    village.gesture=which;village.since=gameTime;village.length=length;village.end=done;
    village.speed=0;touchUp();
}
function location(key,x,z,tx,tz,h=1.08,ix=0,range=1.45){
    return {key,id:key+ix,x,z,tx,tz,h,i:ix,range};
}
const residents={
    lin:location("lin",-2.406,.028,-1.571,.794,1.5),
    tao:location("tao",3.604,18.568,3.187,17.22,1.89,0,1.672),
    su:location("su",11.672,4.077,10.615,4.233,1.706),
    gu:location("gu",11.54,1.843,10.821,2.178,1.868),
    pu:location("pu",3.614,-7.412,3.327,-6.436,1.501),
    zhu:location("zhu",9.91,8.426,9.049,8.131,1.532),
    lan:location("lan",-5.242,4.326,-4.426,4.616,1.852)
};
const guestKeys=["lin","tao","zhu","pu","su","gu","lan"];
const guestYaws=[.39,-2.93,2.813,.587,-1.77,-.88,1.726];
function occupied(x,z,pad,height){
    // The same marks drive camera, contact, route finding and wave targets.
    for(const who of guestKeys){
        if(who==="lan"&&(!book.home||daybreak))continue;
        const p=residents[who],dx=x-p.x,dz=z-p.z;
        const width=pad+(who==="tao"?.467:.358);
        if(dx*dx+dz*dz<width*width&&height<heightAt(p.x,p.z)+1.84)return true;
    }
    return false;
}
function allLocations(includeDecor=true){
    if(daybreak)return daybreak.stops(includeDecor);
    const a=village;
    const list=[
        residents.lin,
        residents.tao,
        location("sluice",-11.99,-3.756,-11.64,-2.488,1.163,0,1.75),
        location("mill",-14.624,-6.872,-14.631,-5.827,1.3),
        location("table",-5.935,.128,-5.924,1.238,1.134,0,1.627),
        location("oven",-8.27,-.587,-8.273,.649,1.587,0,1.72),
        location("counter",-1.64,-1.417,-1.499,-.388,1.876,0,1.69),
        location("bell",chimeX,chimeZ,.782,-.29,2.829,0,1.564),
        location("home",-5.371,-1.612,-4.438,-.844,1.65),
        location("loft",-7.446,-.73,-7.216,.854,2.707),
        location("post",-.22,-.556,-.236,.502,1.291),
        residents.su,
        residents.gu,
        residents.pu,
        residents.zhu
    ];
    if(book.home){
        list.push(residents.lan);
        gardenLocations(list);
    }
    for(let i=0;i<orchard.length;i++){
        const [x,z]=orchard[i];
        if((book.fruit&(3<<i*2))===(3<<i*2))continue;
        list.push(location("tree",x,z,x-.651,z+1.019,2.031,i,1.87));
    }
    for(let i=0;i<beach.length;i++)if(!(book.shells&(1<<i))){
        const [x,z]=beach[i];
        list.push(location("shell",x,z,x,z-.357,.417,i,1.083));
    }
    if(includeDecor){
        list.push(location("cat",a.cat.x,a.cat.z,a.cat.x+.32,a.cat.z+.211,.741));
        for(let i=0;i<lifts.length;i++){
            const [x,z]=lifts[i];
            list.push(location("lift",x,z,x,z,1.759,i,1.37));
        }
        for(let i=0;i<envelopes.length;i++)if(!(book.letters&(1<<i))){
            const [x,z,y]=envelopes[i];
            list.push(location("letter",x,z,x,z,y+.58,i,1.213));
        }
    }
    return list;
}
function missionSpot(list,key=job()[0]){
    let chosen=null,dist=Infinity;
    for(const obj of list){
        const d=pair(village,obj);
        if(obj.key===key&&d<dist){chosen=obj;dist=d}
    }
    return chosen;
}
function possible(b){
    if(daybreak)return true;
    switch(b.key){
        case "letter": return village.air>0||village.y>3.7;
        case "mill": return !book.flour;
        case "shell":return book.story>=2;
        case "sluice":return book.water!==3;
        case "loft": case "post": case "pu":case "gu":case "su":return book.home;
        case "oven":return book.phase===1;
        case "counter":return book.phase===2||book.phase===3;
        case "table":return book.phase<=1;
        case "tree":return book.story>=3;
        default:return true;
    }
}
function nearSpot(list,primary){
    let bestValue=Infinity,closest=null;
    for(const obj of list){
        const dist=pair(village,obj);
        if(dist>obj.range||!possible(obj))continue;
        const score=dist+(obj===primary?-5.:obj.key==="cat"?1.732:obj.key==="shell"?-1.91:obj.key==="lift"?.45:0);
        if(score<bestValue){closest=obj;bestValue=score}
    }
    return closest;
}
function targetWalk(dest,spot=null,auto=false){
    const a=village;
    if(!dest||a.gesture)return;
    if(spot&&pair(a,spot)<spot.range&&!a.air){atSpot(spot);return}
    stopWalking();
    a.trail=a.air?[dest]:routeTo(a,dest);
    a.pending=spot;
    a.dest=a.trail[a.trail.length-1];
    a.walking=auto;
    a.look=false;
    a.stuck=0;
    if(!a.dest){toast("从旁边绕过去试试","compass");return}
    if(!spot&&pair(a,a.dest)<.143)stopWalking();
    else{playCue('peep',.31,1.22);touchUp()}
}
function followTo(obj,auto=true){
    if(!obj||village.gesture)return;
    if(obj.key==='letter'&&!village.air){
        toast("站在白色风圈里，撑伞上屋顶","fly");return;
    }
    targetWalk({x:obj.tx,z:obj.tz},obj,auto);
}
function findJob(){followTo(missionSpot(allLocations()))}
function soar(){
    const a=village;
    if(onWheels()){mountWheel(false);return}
    if(a.gesture)return;
    if(a.air){
        a.fly=!a.fly;
        if(a.fly){a.vy=max(-1.15,a.vy+.616);playCue('parasol',1.09)}
    }else{
        stopWalking(true);
        a.air=.001;a.vy=5.17;
        playCue('runner',.764);
        haptic();
    }
    touchUp();
}
function swell(){
    let lift=-1;
    for(let i=0;i<lifts.length;i++){
        const v=lifts[i];
        if(hypot(village.x-v[0],village.z-v[1])<1.32){lift=i;break}
    }
    return lift;
}
function takeWind(){
    const a=village;
    if(a.gesture)return;
    if(onWheels())mountWheel(false);
    if(!a.air)soar();
    a.fly=true;a.vy=6.83;
    a.launch=gameTime;
    playCue('parasol',1.125);
    toast("拖动右下角的伞转向，轻点收伞","wind",2.25);
    touchUp();
}
function goFree(dx,dz,amount,relative=false){
    const reroute=village.walking;
    stopWalking();
    village.held={dx,dz,amount,relative};
    if(reroute)touchUp();
}
function stepTo(x,z){
    const a=village;
    if(a.air){
        if((coast(x,z)>.061&&!onDeck(x,z))||abs(x)>20.58||z<-21.2)return false;
        const roof=terrace(x,z);
        if(roof>a.y+.29&&insideBuilding(x,z,.16)&&!insideBuilding(a.x,a.z,.16))return false;
        if(!validFoot(x,z,.19,a.y)&&!insideBuilding(x,z,.16)&&roof<a.y-.77&&a.y<2.96)return false;
    }else if(!validFoot(x,z,.207))return false;
    a.x=x;a.z=z;
    return true;
}
function updateFeet(dt){
    const a=village;
    if(a.gesture){
        if(onWheels())cycleAdvance(0,0,0,dt);
        if(gameTime-a.since>=a.length){
            const done=a.end;
            a.gesture="";a.end=null;
            if(done)done();
            touchUp();
        }
        return;
    }
    let vx=0,vz=0,intent=0;
    const held=a.held;
    let next=a.trail[0];
    if(held){
        vx=held.dx;vz=held.dz;intent=held.amount;
        if(held.relative){
            const c=cos(a.turn),s=sin(a.turn);
            vx=held.dx*c+held.dz*s;vz=held.dz*c-held.dx*s;
        }
    }else if(next){
        const d=pair(a,next);
        vx=(next.x-a.x)/max(.00001,d);vz=(next.z-a.z)/max(.00001,d);
        intent=clamp((a.trail.length===1?d:3)*1.29,.37,1.);
        if(a.walking&&!book.calm&&!a.look&&!townFinger("view")){
            const turn=atan2(-vx,-vz);
            a.turn=angleTo(a.turn,turn,follow(2.771,dt));
        }
    }
    // Keep a little of the takeoff speed when the running thumb lifts.
    // Vertical jumps still come down in place.
    const coastAir=a.air&&!next&&!held&&a.speed>.119;
    if(coastAir){vx=sin(a.yaw);vz=cos(a.yaw);intent=.001}
    const cycling=onWheels(),oldYaw=a.yaw;
    const maxSpeed=cycling?(a.walking?6.595:6.21):a.fly?4.312:(a.walking?4.906:4.14);
    a.speed=lerp(a.speed,intent*maxSpeed,follow(coastAir?(a.fly?2.754:1.949):cycling?(intent?6.471:16.89):intent?13.194:26.327,dt));
    if(a.speed<.028&&!intent)a.speed=0;
    let travel=0;
    if(intent>0){
        a.yaw=angleTo(a.yaw,atan2(vx,vz),follow(cycling?11.816:17.751,dt));
        const turn=max(.256,1.-abs(wrapAngle(a.yaw-atan2(vx,vz)))*.194);
        const dist=min(next?pair(a,next):3,a.speed*dt*turn);
        const sections=max(1,ceil(dist/.094));
        const dx=dist*vx/sections,dz=dist*vz/sections;
        const oldX=a.x,oldZ=a.z;
        for(let i=0;i<sections;i++){
            if(stepTo(a.x+dx,a.z+dz))continue;
            if(!stepTo(a.x+dx,a.z))stepTo(a.x,a.z+dz);
        }
        travel=hypot(a.x-oldX,a.z-oldZ);
        a.stuck=travel<dist*.063?(a.stuck||0)+dt:0;
        if(a.stuck>.466&&!a.air&&a.trail.length){
            stopWalking();toast("前面有东西挡住了，换条路吧","compass");
        }
        if(next&&pair(a,next)<=.088){
            a.trail.shift();
            if(!a.trail.length){
                const target=a.pending;
                stopWalking();touchUp();
                remember();
                if(target&&!a.air){
                    if(pair(a,target)<=target.range+.217){atSpot(target);return}
                    toast("再走近一点","pin");
                }
            }
        }
        if(travel>.001){
            book.steps+=travel;
            const stride=lerp(1.19,2.547,ramp(1.48,4.14,a.speed));
            a.step+=travel/stride;
            if(!cycling&&!a.air&&a.step*2>a.foot+1){
                a.foot=floor(a.step*2);
                playCue("walk"+(1+a.foot%4),.63,.968+.036*sin(a.foot));
            }
        }
        if(!a.air&&!a.walking&&travel<dist*.031)a.speed=0;
    }
    if(cycling)cycleAdvance(travel,a.speed,wrapAngle(a.yaw-oldYaw)/max(.002,dt*5.4),dt);
    if(a.air){
        a.air+=dt;
        const lift=townFinger("canopy");
        if(lift&&!a.fly&&(gameTime-lift.at>.264||performance.now()-lift.downTime>277)){
            a.fly=true;playCue("parasol",1.);touchUp();
        }
        const wind=swell();
        if(wind>=0&&a.fly&&a.y<lifts[wind][2]+1.7)a.vy=lerp(a.vy,6.61,follow(4.79,dt));
        else a.vy=max(a.fly?-1.029:-8.874,a.vy-dt*(a.fly?5.316:13.68));
        const nextY=min(11.081,a.y+a.vy*dt);
        const ground=terrace(a.x,a.z);
        if(nextY<=ground&&a.vy<0){
            a.y=ground;a.air=0;a.vy=0;a.fly=false;
            playCue("land",.88);touchUp();
            if(!validFoot(a.x,a.z)&&ground>heightAt(a.x,a.z)+1.45){
                a.air=.081;a.fly=true;a.vy=.969;
            }
        }else a.y=nextY;
        if(!daybreak)for(let i=0;i<envelopes.length;i++){
            if(book.letters&(1<<i))continue;
            const e=envelopes[i];
            if(hypot(a.x-e[0],a.z-e[1])<1.48&&abs(a.y+.926-e[2]-heightAt(e[0],e[1]))<2.73)letterPrize(i);
        }
    }else a.y=heightAt(a.x,a.z);
    if(a.hold>0)a.hold-=dt;
    a.dx=lerp(a.dx,a.x,follow(11.739,dt));
    a.dz=lerp(a.dz,a.z,follow(11.739,dt));
    const pace=follow(9.2,dt);
    a.focusY=lerp(a.focusY===undefined?a.y:a.focusY,a.y,pace);
    const pet=a.cat;
    const distance=pair(pet,a);
    if(pet.joy>0)pet.joy=max(0,pet.joy-dt);
    if(distance>5.44&&!a.air){
        const tx=a.x-.751*sin(a.yaw)+.454*cos(a.yaw);
        const tz=a.z-.751*cos(a.yaw)-.454*sin(a.yaw);
        const flat=validFoot(tx,tz,.097);
        pet.x=flat?tx:a.x;
        pet.z=flat?tz:a.z;
        pet.speed=0;
    }else{
        const dir=atan2(a.x-pet.x,a.z-pet.z);
        pet.yaw=angleTo(pet.yaw,dir,follow(distance>1?8.931:3.539,dt));
        const following=distance>1.536||distance>.879&&pet.speed>.681;
        pet.speed=lerp(pet.speed,following?min(distance*2.541,5.183):0,pace);
        const x=pet.x+sin(pet.yaw)*pet.speed*dt,z=pet.z+cos(pet.yaw)*pet.speed*dt;
        if(validFoot(x,z,.098)){pet.x=x;pet.z=z}
        else pet.speed=0;
    }
    pet.y=heightAt(pet.x,pet.z);
}

// The basket is a real attachment. The loaf, plank and pan ride the mean
// of the same two hand sockets that our Blender performers use on desktop.
function parcel(actor,sheet=false){
    const pad=sheet?.02755:.022;
    const l=point(actor.bone("HandL"),-pad,-.046,.009),r=point(actor.bone("HandR"),pad,-.046,.009);
    const scale=actor.size,span=hypot(l[0]-r[0],l[2]-r[2]);
    const m=trs((l[0]+r[0])*.5,(l[1]+r[1])*.5,(l[2]+r[2])*.5,
        atan2(r[2]-l[2],l[0]-r[0]),scale,-.066,atan2(l[1]-r[1],max(span,.108)));
    return product(m,trs(0,sheet?.0036:.027,sheet?.046:.011));
}
function carried(r,girl,type){
    const m=parcel(girl,type==="pan");
    if(type==="copper"){
        r.prop(r.low?"CopperTiny":"Copper",product(m,trs(0,.014,0,0,1.022)));
        return;
    }
    if(type==="loaf"){
        r.prop('SaltbreadLo',product(m,trs(0,0,0,0,.947)));
        return;
    }
    r.prop(r.low?"PanTiny":"Pan",product(m,trs(0,0,0,0,.886)));
    for(let i=0;i<book.tray.length;i++){
        if(book.sold&(1<<i))continue;
        const loaf=product(m,trs((i%2-.5)*.341,.026,-.103+floor(i*.5)*.203,0,.802));
        treat(r,book.tray[i],loaf,book.trim[i],book.phase===1,true);
    }
}
function villageActors(r,t,dt,list){
    const a=village;
    const lift=swell();
    for(let i=0;i<guestKeys.length;i++){
        const who=guestKeys[i],p=list.find(x=>x.key===who);
        if(!p||!camera.inView(p.x,1,p.z,1.31)||dist2eye(p.x,p.z)>(r.low?9.79:15.71))continue;
        const d=pair(p,a);
        const dir=angleTo(guestYaws[i],atan2(a.x-p.x,a.z-p.z),ramp(4.721,1.498,d));
        const yaw=dir+.033*sin(.43*t+i);
        const reply=onWheels()&&pathBell.active&&pathBell.active.wave&&atlas.rides.shops[pathBell.active.i]===who;
        const waving=reply?(t-a.since)*1.131:mod(t+i*1.76,12.86);
        if(!inWay(p.x,p.z,.618,heightAt(p.x,p.z)+2.16,a,.019)){
            showActor(r,who,p.x,heightAt(p.x,p.z),p.z,yaw,dt,
                {action:(waving<1.745&&d<4.2)?"wave":"idle",joy:.082,phase:waving<1.745&&d<4.2?waving/1.784:undefined,close:!r.low&&d<2.686,turn:.114*sin(t*.876+i)});
        }
    }
    if(camera.inView(a.cat.x,a.cat.y+.2,a.cat.z,.73)&&!inWay(a.cat.x,a.cat.z,.194,.466,a))
        kitten(r,a.cat.x,a.cat.y+.008,a.cat.z,a.cat.yaw,a.cat.speed,a.cat.joy,1.032);
    if(onWheels())wheelDraw(r,t,dt,a);
    else pedestrian(r,t,dt,a);
    walkingTrail(r,t,a,lift);
}
function pedestrian(r,t,dt,a){
    const kind=book.story===2?"loaf":book.story===4&&!book.hung?"copper":book.phase===1||book.phase===2?"pan":"";
    const running=a.speed>2.538,moving=a.speed>.186;
    const action=a.gesture||(a.air?(a.fly?"float":"leap"):(kind?(moving?(running?"trot":"carry"):"hold"):
        moving?(running?"run":"walk"):"idle"));
    const opts={action:kind==="copper"&&action==="hold"?"copper":kind==="pan"&&!a.gesture&&!a.air?"pan_"+action:action,phase:a.gesture?clamp((t-a.since)/a.length):a.air?(a.fly?mod(t/2.35,1):clamp(a.air/.821)):moving?mod(a.step,1):undefined,
        once:!!a.gesture||(a.air&&!a.fly),close:!r.low&&a.zoom<.858,
        flour:book.knead?.855:0,joy:a.gesture==="pat"?.827:a.fly?.175:.026,tilt:a.gesture==="pat"?.427:.021,
        turn:!moving&&a.nearest?.096*sin(t):0,noShadow:a.air>0};
    const girl=showActor(r,"man",a.x,a.y,a.z,a.yaw,dt,opts);
    if(a.air){
        const h=heightAt(a.x,a.z),s=clamp(1.-(a.y-h)*.079,.456,1);
        r.disc(trs(a.x,h+.016,a.z,0,.516*s),[.123,.089,.19,.334*s]);
    }
    if(a.fly){
        const grip=point(girl.bone("HandL"),0,-.042,.022);
        r.prop(r.low?"ParasolTiny":"ParasolLo",trs(grip[0],grip[1]-.068,grip[2],a.yaw,1.123,-.171+.066*sin(t),.146));
    }else if(kind&&!a.gesture)carried(r,girl,kind);
    if(book.story>=3&&book.story<5&&!a.air)
        r.prop(r.low?'BasketTiny':'Basket',product(girl.bone('Chest'),trs(-.015,-.105,-.236,0,.688,-.125)));
}
function walkingTrail(r,t,a,lift){
    if(a.dest&&pair(a,a.dest)>.326&&dist2eye(a.dest.x,a.dest.z)>1.2){
        const turn=ramp(.62,0,mod(t,1.27));
        r.disc(trs(a.dest.x,heightAt(a.dest.x,a.dest.z)+.041,a.dest.z,t,.466+.116*turn),[1,.861,.523,-.976]);
        if(a.trail.length&&book.guide){
            const end=a.trail[0],d=pair(a,end);
            for(let j=1;j<=3;j++){
                const k=(j+.4*mod(t*1.67,1))*.735;
                if(k>d)break;
                const x=lerp(a.x,end.x,k/d),z=lerp(a.z,end.z,k/d);
                r.disc(trs(x,heightAt(x,z)+.023,z,0,.159),[1,.847,.364,.958]);
            }
        }
    }
    if(lift>=0&&!a.fly&&a.nearest&&a.nearest.key==='lift')a.active=a.nearest;
}
function collectables(r,t){
    if(book.story>=2){
        for(let i=0;i<beach.length;i++){
            if(book.shells&(1<<i))continue;
            const [x,z]=beach[i],y=heightAt(x,z);
            if(camera.inView(x,y+.254,z,.541)){
                r.prop(dist2eye(x,z)>(r.low?8.56:13.82)?"ShellTiny":"ShellLo",trs(x,y+.062+.046*sin(2.638*t+i),z,t*.758,1.65,-.328));
            }
        }
    }
    for(let i=0;i<envelopes.length;i++){
        if(book.letters&(1<<i))continue;
        const [x,z,h]=envelopes[i],y=heightAt(x,z)+h;
        if(!camera.inView(x,y,z,.856))continue;
        const envelope=trs(x,y+.358+.17*sin(2.571*t),z,.76*t,1.119,.146*sin(t));
        r.prop(["Scarletmail","Indigomail","Dandelionmail"][i],envelope);
        if(dist2eye(x,z)<16.243){
            const angle=.14+.664*cos(t*7.051);
            for(const sign of [-1,1])r.prop(sign===-1?"MailR":"MailL",product(envelope,trs(.303*sign,.066,0,0,1,0,sign*angle)));
        }
    }
    for(const [x,z] of lifts){
        const base=heightAt(x,z);
        if(!camera.inView(x,base+1.73,z,2.126))continue;
        r.disc(trs(x,base+.023,z,0,1.5),[.937,1,.834,-.771]);
        for(let i=0;i<(r.low?2:4);i++){
            const u=t*.634+i*.246,v=mod(u,1);
            const angle=u*7.31;
            r.prop("Breeze",trs(x+.722*sin(angle),base+v*2.362,z+.722*cos(angle),angle,1.33,-.33,.2));
        }
    }
    for(let j=0;j<orchard.length;j++)if(book.fallen&(1<<j)){
        for(let k=0;k<2;k++){
            if(book.fruit&(1<<(j*2+k)))continue;
            const x=orchard[j][0]+(k?-.711:.711),z=orchard[j][1]+.855;
            if(camera.inView(x,.486,z,.356))r.prop('Apricotgold',at(x,z,k*1.721,1.67,.106));
        }
    }
}
function pickShell(i){
    if(book.shells&(1<<i))return;
    book.shells|=1<<i;
    book.spare++;playCue("tap_shell",.893);haptic();
    remember();touchUp();
    toast("捡到一只陶贝，可以换一枚贝币","shell");
}
function letterPrize(i){
    if(book.letters&(1<<i))return;
    book.letters|=1<<i;
    playCue('letter',1.18);haptic("medium");
    toast("风里有封信　"+count(book.letters)+" / 3","mail");
    checkpoint();touchUp();
}
function patCat(){
    village.cat.joy=1;
    playCue("purr",1.676);haptic();
    actPose("pat",()=>{
        book.pet++;
        if(!daybreak&&book.home&&book.petDay!==book.day){book.petDay=book.day;book.spare++;toast("麦粒给你衔来一只陶贝","cat")}
        else toast(book.pet===1?"麦粒把头靠在了你手上":"呼噜噜……","cat");
        touchUp();remember();
    },1.026);
}
function atSpot(p){
    const a=village;
    if(!p||a.gesture)return;
    stopWalking();a.speed=0;
    a.yaw=atan2(p.x-a.x,p.z-a.z);
    remember();touchUp();
    haptic();
    if(daybreak){daybreak.visit(p);return}
    if(wheelVisit(p))return;
    if(p.key==="cat"){patCat();return}
    if(p.key==="lift"){takeWind();return}
    if(p.key==="shell"){
        actPose("pick",()=>pickShell(p.i),.647);
        return;
    }
    if(p.key==="letter"&&a.air){letterPrize(p.i);return}
    if(p.key==="tao"&&book.story===2){takeDelivery();return}
    if(p.key==="lin"&&book.story===1){firstParcel();return}
    visit(p);
}
// On the road below the north ridge, a low orbit can put a crest
// between the camera and the child. Keep the lens above the ground
// without changing the player's chosen pitch on flat paths.
function clearRidge(a,yaw,range,pitch){
    if(pitch>.562||a.air||a.dz>3.12)return pitch;
    const x=sin(yaw)*cos(pitch),z=cos(yaw)*cos(pitch);
    let rise=sin(pitch);
    for(let i=1;i<=6;i++){
        const k=i/6,dist=k*range;
        const h=groundHeight(a.dx+dist*x,a.dz+dist*z);
        rise=max(rise,(h-a.focusY-.124-.832*k)/dist);
    }
    return Math.asin(min(rise,.534));
}
function villageFrame(r,t,dt,s){
    updateFeet(dt);
    if(stage!==s)return;
    const a=village,sky=view.land?1.177:1;
    const strength=book.calm?0:clamp(a.speed/4.15);
    const angle=a.turn,range=lerp(6.333,7.813,strength*.616)*a.zoom*sky;
    const pitch=clamp(a.pitch+(a.air?.138:0)+.061*strength,.141,1.113);
    camera.frame(a.dx,a.focusY+1.173,a.dz,angle,clearRidge(a,angle,range,pitch),range,.968,.499,view.land?.558:.543);
    country(r,t,a,false,daybreak&&book.voyage?voyageLight():book.night?1.784:-1);
    const list=allLocations();
    a.anchors=list;
    a.active=daybreak?null:missionSpot(list);
    const old=a.nearest;
    if(!a.gesture){
        a.nearest=a.air?null:nearSpot(list,a.active);
        if((a.nearest&&a.nearest.id)!==(old&&old.id))touchUp();
    }
    if(daybreak)daybreak.street(r,t,dt,a);
    else collectables(r,t);
    villageActors(r,t,dt,list);
    if(t>mixer.nextBird){
        mixer.nextBird=t+10.566+8.472*Math.random();playCue('gull',.48,.88+Math.random()*.23);
    }
    if(!a.walking&&!a.held&&s.age>1.43&&t-a.walkTick>7.81){
        a.walkTick=t;
        if(pair(a,{x:book.position[0],z:book.position[1]})>.63)remember();
    }
    if(!r.land&&a.speed>.473&&a.walking&&s.age>.41)a.hold=.28;
}
function spotProjection(p){
    return camera.project(p.x,heightAt(p.x,p.z)+p.h,p.z);
}
function closestTap(x,y,list){
    let best=Infinity,pick=null;
    for(const p of list){
        const m=spotProjection(p);
        if(m.depth<.34||m.depth>25.)continue;
        if(!possible(p)&&p!==village.active)continue;
        if(p.key==='shell'&&book.story<2)continue;
        const radius=clamp(camera.focal*.536/m.depth,24,69);
        const dy=y-m.y;
        const off=dy>0?max(0,dy-.439*(p.h/.536)*radius):dy;
        let cost=hypot(x-m.x,off)/radius;
        if(village.active===p)cost*=.714;
        if(cost<1.133&&cost<best){
            best=cost;pick=p;
        }
    }
    return pick;
}
// A held jump can also steer when it is the only direction input. A
// second thumb can take the wheel without releasing the jump button.
function townFinger(key){
    return input&&input[key]?input:partner&&partner[key]?partner:null;
}
// 0 follows the viewport, 1 is point-to-walk, 2 keeps a visible stick.
// Tapping the ground and dragging the world work identically in all three.
function townHasPad(){
    return book.stickMode===2||(!book.stickMode&&view.land);
}
function pairThumbs(p,next,pad){
    if(p.pinch||village.gesture||p.pad&&pad)return false;
    const available=id=>!id||id==="beacon"||id==="fly"&&!onWheels();
    return available(p.button)&&available(next)&&!(p.button==="fly"&&next==="fly");
}
function townDown(p){
    const other=p===input?partner:input;
    if(other){
        p.paired=other.paired=true;
        // The floating place marker still accepts a single tap, but
        // lifting either thumb after a two-finger gesture cannot call it.
        if(p.button==="beacon")p.handled=true;
        if(other.button==="beacon")other.handled=true;
    }
    if(p.button==="fly"){
        p.handled=true;
        if(onWheels()){mountWheel(false);return}
        // A wind lift can open the parasol before the player has touched
        // anything. Let them steer from its button without folding it.
        if(village.fly){p.fold=true;return}
        p.canopy=!village.air;
        if(!village.air&&swell()>=0)takeWind();else soar();
        return;
    }
    if(p.pad){p.handled=true;return}
    if(p.button&&p.button!=="beacon")return;
    p.view=true;
    if(other&&other.view){
        // Two world contacts pinch, including after a pan. A pad contact
        // and a world contact always stay independent, in either order.
        const span=hypot(p.x-other.x,p.y-other.y);
        p.pinch=other.pinch={span:max(24,span),zoom:village.zoom};
        p.handled=other.handled=true;
        if(village.walking)village.look=true;
    }
}
function townDrag(p){
    const a=village;
    if(village.gesture)return;
    if(p.pinch){
        if(input&&partner&&input.pinch===partner.pinch){
            const d=hypot(input.x-partner.x,input.y-partner.y);
            a.zoom=clamp(p.pinch.zoom*p.pinch.span/max(d,24),.74,1.298);
        }
        return;
    }
    if(p.view){
        if(p.travel<8)return;
        // Consume the tap slop once. Use deltas thereafter so reversing
        // at the pitch limit works without dragging through a dead band.
        let dx=p.x-p.px,dy=p.y-p.py;
        if(!p.orbit){
            const k=1-8/p.travel;
            dx=(p.x-p.ox)*k;dy=(p.y-p.oy)*k;
            p.handled=p.orbit=true;
        }
        a.turn=wrapAngle(a.turn-dx*.00671);
        a.pitch=clamp(a.pitch+dy*.003,.147,.946);
        // Respect a player's framing for the rest of this guided walk.
        // A new destination or a tap on the compass restores following.
        if(a.walking)a.look=true;
        return;
    }
    if(!p.pad&&p.button!=="fly"||p.travel<(p.pad?5:9))return;
    if(p.button&&!a.air&&!p.steer)return;
    const other=p===input?partner:input;
    if(other&&other.steer){
        if(!p.pad)return;
        other.steer=false;
    }
    if(!p.steer){p.padX=p.ox;p.padY=p.oy;p.steer=true}
    const dx=p.x-p.padX,dy=p.y-p.padY,d=max(.001,hypot(dx,dy));
    // Let the base follow a long swipe. Reversing direction only takes
    // one small movement even if the thumb has travelled across the screen.
    const reach=p.pad?38:56;
    if(d>reach){
        p.padX=p.x-dx*reach/d;p.padY=p.y-dy*reach/d;
    }
    if(d<5){a.held=null;return}
    goFree(dx/d,dy/d,clamp((d-4)/(reach-4),.12,1),true);
}
function townEnd(p){
    if(p.steer)village.held=null;
    if(p.pinch&&input&&input.pinch===p.pinch){
        input.pinch=null;
        input.ox=input.x;input.oy=input.y;
        input.orbit=false;input.travel=0;
    }
}
function townTap(p){
    townEnd(p);
    const a=village;
    if(p.fold&&p.travel<9&&a.fly&&!a.gesture)soar();
    if(p.button||p.handled||p.paired||a.gesture||p.travel>=8)return;
    const obj=closestTap(p.x,p.y,a.anchors);
    if(obj){followTo(obj);return}
    const point=groundRay(p.x,p.y);
    if(point){
        if(pair(point,a)<.34){
            stopWalking();if(a.nearest)atSpot(a.nearest);else if(a.air)soar();
        }else targetWalk(point);
    }else if(p.view)toast("点地面走路，滑动画面看四周","wind");
}
function townAction(id){
    if(village.gesture)return;
    switch(id){
        case "goal":case "beacon":
            if(village.walking){stopWalking();toast("停下来逛一逛","seed");touchUp()}
            else findJob();
            break;
        case "interact":atSpot(village.nearest||village.active);break;
        case "fly":soar();break;
        case "focus":village.turn=angleTo(village.turn,village.yaw-Math.PI,1);village.pitch=.392;village.zoom=1;village.look=false;break;
        case "sound":soundToggle();break;
        case "chart":chart();break;
        case "diary":diary();break;
        case "yard":navigateTo("yard");break;
    }
}
function homeTune(){
    if(daybreak&&book.voyage)cue(hasSailed(book.voyage)?"nocturne":"bunting","harbor",.318);
    else if(book.night)cue("nocturne","harbor",.344);
    else if(book.phase===4)cue("evening","harbor",.396);
    else if(book.day%2===0)cue("bunting","harbor",.333);
    else cue("dawn","harbor",.377);
}
routes.town={
    enter(){homeTune();village.walkTick=gameTime;village.nearest=null;village.active=null},
    html:()=>townHud(),frame:villageFrame,hud:()=>townPins(),
    down:townDown,move:townDrag,up:townTap,action:townAction,
    cancel:townEnd,leave(){village.held=null}
};
