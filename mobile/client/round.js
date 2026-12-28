// Bread rounds are optional. The pastry accounts are settled overnight.
// The six colours can only be earned by personally answering a resident.
const pathBell={sound:1,dist:0,spin:0,lean:0,rise:0,turn:0,initial:true,active:null};
function onWheels(){return book.home&&!!book.expeditions.riding}
function deliveries(){
    const e=book.expeditions;
    if(!e.batch)return null;
    const [night,row,sent,answered,paid]=e.batch;
    const ids=atlas.rides.shops;
    const open=row.findIndex((k,i)=>k&&!(answered&(1<<i)));
    const total=row.filter(Boolean).length;
    return {night,row,sent,answered,paid,ids,open,total};
}
function breakfastJob(){
    if(!onWheels())return null;
    const d=deliveries(),e=book.expeditions;
    if(e.surprise&&!noted("breadcat")&&(!d||d.night!==e.surprise[0]||d.answered&(1<<e.surprise[1]))){
        return [atlas.rides.shops[e.surprise[1]],"再响一声车铃","听，第一百袋里有动静！"];
    }
    if(d&&d.open>=0){
        // Prefer a reply to the girl standing in front of a house.
        let i=d.row.findIndex((k,n)=>k&&(d.sent&~d.answered&(1<<n)));
        if(i===-1)i=d.open;
        const key=d.ids[i],name=actorName[key],answered=count(d.answered);
        return [key,(d.sent&(1<<i))?"向"+name+"问早":"送早餐给"+name,"车篮 "+answered+" / "+d.total+" 家 · 纸叶 "+count(e.leaves||0)+" / 6"];
    }
    if(e.leaves===63&&!noted("echo"))return ["bell","骑回屋檐下","朝着风铃按一声车铃"];
    return null;
}
function mountWheel(ride=true){
    const e=book.expeditions;
    if(!book.home||village.air||village.gesture||ride===onWheels())return;
    if(ride&&(book.phase===1||book.phase===2)){
        toast("端着烤盘，可腾不出手来扶车把。","flame");return;
    }
    stopWalking();village.speed=0;
    Object.assign(pathBell,{rise:0,turn:0,initial:true,lean:0,spin:0,active:null});
    e.riding=ride;
    checkpoint();touchUp();
    if(ride){playCue("tidebell",.864);haptic()}
    else playCue("stand",.655);
}
function bikeMap(){
    if(village.air)return;
    toVillage();
    mountWheel(!onWheels());
    if(onWheels())toast(breakfastJob()?"点左上角带路，也可以自己骑。":"沿着海边骑一圈吧！","wind",2.721);
}
function cycleAdvance(distance,rate,steer,dt){
    const k=pathBell;
    k.dist+=distance;
    k.lean=lerp(k.lean,clamp(steer,-1,1)*clamp(rate*.254)*.138,follow(6.344,dt));
    k.turn=lerp(k.turn,clamp(steer,-1,1)*.081,follow(7.915,dt));
    if(rate>.16&&distance>.0001){
        k.rise=min(1,k.rise+dt*4.71);
        k.spin=mod(k.spin+distance/3.974*k.rise,1);
        if(!book.calm&&k.dist>=k.sound){
            playCue("cog"+(1+floor(k.dist)%3),.167,.773+rate*.093);k.sound=k.dist+1.698;
        }
    }else{
        const nearest=k.spin>.5?1:0;
        k.spin=lerp(k.spin,nearest,follow(11.72,dt));
        if(abs(nearest-k.spin)<.091)k.rise=max(0,k.rise-dt*3.69);
    }
}
function roadModel(a){
    const k=pathBell;
    const front=heightAt(a.x+.55*sin(a.yaw),a.z+.55*cos(a.yaw));
    const rear=heightAt(a.x-.41*sin(a.yaw),a.z-.41*cos(a.yaw));
    const ground=clamp(lerp(rear,front,.427),a.y-.076,a.y+.088)+.012;
    const pitch=-clamp(atan2(front-rear,.96),-.286,.286);
    return {ground,pitch,m:trs(a.x,ground,a.z,a.yaw,1,pitch,-k.lean)};
}
function wheelDraw(r,t,dt,a){
    const k=pathBell;
    const {ground,pitch,m}=roadModel(a);
    const angle=k.spin*TAU;
    const tier=r.low||a.zoom>.922?"Lo":"";
    r.prop("RoadFrame"+tier,m);
    const front=product(m,trs(0,.6737,.4378,k.turn));
    r.prop("RoadFork"+tier,front);
    r.prop("RoadFront"+tier,product(front,trs(0,-.4187,.1122,0,1,k.dist/.255)));
    r.prop("RoadRear"+tier,product(m,trs(0,.295,-.41,0,1,k.dist/.295)));
    const hub=product(m,trs(0,.259,.02,0,1,angle));
    r.prop("RoadCrank"+tier,hub);
    for(const side of [-1,1]){
        const tilt=.061+.144*sin(angle+(side<0?Math.PI:0)-.76);
        r.prop("RoadPedal"+tier,product(hub,trs(.136*side,.126*side,0,0,1,tilt-angle)));
        const p=point(m,0,0,side<0?-.41:.55);
        r.disc(trs(p[0],p[1]+.011,p[2],a.yaw,.127,0,0,1,.289),[.195,.111,.07,.548]);
    }
    r.disc(trs(a.x,ground+.009,a.z,a.yaw,.383,0,0,1,.791),[.122,.105,.163,.392]);
    const cycling=k.rise>=.999;
    showActor(r,"man",a.x,ground,a.z,a.yaw,dt,{
        pitch,lean:-k.lean,action:cycling?"pedal":"roll_in",phase:cycling?k.spin:k.rise,once:!cycling,
        close:!r.low&&a.zoom<.93,joy:k.active?.863:.426,turn:k.turn*2+.104*sin(t*1.413),
        tilt:-.028+.031*sin(t*2.14),noShadow:true,snap:cycling||k.initial,motion:31
    });
    k.initial=false;
    const e=book.expeditions,d=deliveries(),parcel=k.active;
    const start=parcel?clamp((gameTime-a.since)/a.length):0;
    if(d){
        let n=0;
        for(let i=0;i<6;i++){
            if(!d.row[i]||d.sent&(1<<i))continue;
            const side=(n%2?1:-1)*.089;
            const sway=.004*clamp(a.speed/6)*sin(t*10.737+i);
            let pack=product(m,trs(side,.6+sway,.813-floor(n/2)*.145,-side*.714,1,0,-side*.581));
            if(parcel&&i===parcel.i&&!parcel.wave){
                const p=point(pack),to=parcel.dest;
                const u=ramp(.131,.898,start);
                pack=trs(lerp(p[0],to[0],u),lerp(p[1],to[1],u)+.474*sin(Math.PI*u),lerp(p[2],to[2],u),a.yaw,1+.345*u,0,.416*sin(TAU*u));
            }
            // Resolve the seal and pleats as the parcel changes hands.
            const bag=parcel&&i===parcel.i?"":"Tiny";
            r.prop("LoafBag"+d.row[i]+bag,pack);
            r.prop("BushelSeal"+bag,product(pack,trs(0,.1743,.0609)));n++;
        }
    }
    if(parcel&&parcel.wave&&parcel.i>=0){
        const p=parcel.dest,q=point(m,.141,.788,.605);
        const u=ramp(.161,1,start);
        r.prop("PaperFold",trs(lerp(p[0],q[0],u),lerp(p[1],q[1],u)+.697*sin(Math.PI*u),lerp(p[2],q[2],u),TAU*u,.837,-.762+.653*sin(u*TAU),u*TAU));
    }
    const mask=e.leaves||0;
    if(mask){
        const post=product(m,trs(.126,.888,.609,a.yaw*.037,.446));
        r.prop("WindPostTiny",post);
        for(let i=0;i<6;i++){
            if(mask&(1<<i))r.prop("PaperFoldTiny",product(post,trs(0,.48,.02,0,.666,0,i*TAU/6-k.dist)));
        }
    }
}
function wheelVisit(p){
    const e=book.expeditions;
    if(!onWheels())return false;
    if(e.surprise&&!noted("breadcat")&&p.key===atlas.rides.shops[e.surprise[1]]){
        const current=deliveries();
        if(!current||current.night!==e.surprise[0]||current.answered&(1<<e.surprise[1])){
            setStage("breadcat");return true;
        }
    }
    if(p.key==="bell"&&e.leaves===63&&note("echo")){
        e.riding=false;playCue("tidebell",1.09);
        remember();
        dialogue("lan",[
            say("man","叮铃！整条街的颜色，我都带回来啦！","cheer","laugh"),
            say("lan","嘘，听听看。","listen"),
            say("man","是汽笛！妈妈，船上的人也听见了！","wave","laugh")
        ],()=>{playCue("horn",.946);toast("六色纸风车 · 回家的汽笛","wind",3.531)},"porch","向远处挥手");
        return true;
    }
    const d=deliveries();
    const i=d?d.ids.indexOf(p.key):-1;
    if(i<0||!d.row[i]||(d.answered&(1<<i))){mountWheel(false);return false}
    const wave=!!(d.sent&(1<<i)),a=village;
    a.y=heightAt(a.x,a.z);
    const id=d.ids[i],name=actorName[id];
    const dir=atan2(a.x-p.x,a.z-p.z);
    const dest=[p.x+.263*sin(dir),heightAt(p.x,p.z)+actorSizes[id]*.975,p.z+.263*cos(dir)];
    pathBell.active={i,wave,dest};
    playCue(wave?"tidebell":"stand",.89);
    actPose("pedal",()=>{
        pathBell.active=null;
        if(wave){
            const earned=!(e.leaves&(1<<i));
            e.batch[3]|=1<<i;e.leaves=(e.leaves||0)|(1<<i);
            playCue("tinkle",.946,.93+count(e.leaves)*.039);
            const finish=!breakfastJob();
            const words=["吃饱再出门呀！","给你的车篮别朵花吧。","今天的云，像一块杏派。","早安呀，我的小店长！","一路顺风，小满。","下次送信，我也来帮忙！"];
            toast(name+" “"+words[i]+"”"+(earned?" · 纸叶 "+count(e.leaves)+"/6":""),"seed",2.67);
            scatter(view.w*.5,view.h*.43,earned);
            if(finish)playCue("chime",.948);
        }else{
            playCue("flaky",.87);
            e.batch[2]|=1<<i;
            toast(name+"收到了早餐。按一下问早吧。","bell",2.24);
        }
        remember();haptic();
    },wave?1.012:.854);
    return true;
}
