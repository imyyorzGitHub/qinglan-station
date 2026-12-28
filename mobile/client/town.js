const shopX=-4.26,shopZ=-5.54;
const chimeX=shopX+4.944,chimeY=2.754,chimeZ=shopZ+3.95;
function plateGeometry(r,upright){
    const buf=new ArrayBuffer(24*4),bytes=new Uint8Array(buf),uv=new Uint16Array(buf),p=new Float32Array(buf);
    for(let i=0;i<4;i++){
        p[i*6]=(i&1)?1:-1;
        if(upright)p[i*6+1]=(i&2)?1:-1;
        else p[i*6+2]=(i&2)?-1:1;
        bytes[i*24+(upright?14:13)]=127;
        bytes.fill(255,i*24+16,i*24+20);
        uv[i*12+10]=(i&1)?65535:0;
        uv[i*12+11]=(i&2)?0:65535;
    }
    r.uploadModel(upright?'card':'floor',{data:buf,idx:new Uint16Array([0,1,2,1,3,2]),body:6,hasUV:true,stride:24});
}
function ink(r,id,where,width,height,paint,tint=[1,1,1,1]){
    const gl=r.gl;
    if(!r.cache.card)plateGeometry(r,true);
    gl.activeTexture(gl.TEXTURE5);
    if(!r.labelImages[id]){
        const tex=gl.createTexture();
        const page=document.createElement('canvas');
        page.width=width;page.height=height;
        paint(page.getContext("2d"),width,height);
        r.upload(tex,page);
        r.labelImages[id]=tex;
        page.width=page.height=1;
    }
    gl.bindTexture(gl.TEXTURE_2D,r.labelImages[id]);
    gl.enable(gl.BLEND);
    r.prop('card',where,tint,'paper');
    gl.disable(gl.BLEND);
}
function shopSign(c,w,h){
    c.font='106px Bell, serif';
    c.fillStyle='#ffe2a1';c.textBaseline='middle';c.textAlign='center';
    c.shadowColor='#562f1b';c.shadowBlur=4;c.shadowOffsetY=4;
    [...'风铃面包房'].forEach((ch,i)=>c.fillText(ch,w/2+(i-2)*161,h*.5));
}
function streetView(){
    const low=atlas.lane.bounds[0],high=atlas.lane.bounds[1];
    const x=camera.eye[0]-shopX,y=camera.eye[1],z=camera.eye[2]-shopZ;
    return x>=low[0]&&x<=high[0]&&y>=low[1]&&y<=high[1]&&z>=low[2]&&z<=high[2];
}
function bakery(r,time,open=0,touch=0,repaired=false,far=false,playable=false){
    const shop=trs(shopX,0,shopZ);
    const outfit=stage.key==="weave"?stage.candidate:book.outfit;
    const name=far?'BakeryLo':playable||r.low?'BakeryMid':'Bakery';
    const lane=far&&!r.casting&&streetView()?atlas.lane:null;
    if(lane)r.prop(name,shop,STYLE,"prop",lane.Bakery);
    else if(name==="BakeryMid"&&stage.key==="shop"&&book.phase===2)
        r.prop(name,shop,STYLE,"prop",atlas.stall.count);
    else r.prop(name,shop);
    const tiny=far&&(r.low||dist2eye(chimeX,chimeZ)>14.03)&&dist2eye(chimeX,chimeZ)>9.212;
    r.prop(tiny?'AwningLo':'Awning',product(shop,trs(2.59,2.81,3.69,0,1,0,0,.396+.604*open,.145+.855*open)),paintCanvas[outfit[0]]);
    const simple=far||r.low||playable;
    if(!far||!r.casting&&camera.eye[2]>shopZ+2.44)
        r.prop(simple?'CupboardLo':'Cupboard',product(shop,trs(2.59,0,.06)),STYLE,"prop",lane?lane.Cupboard:0);
    r.prop(tiny?'HookTiny':simple?'HookLo':'Hook',product(shop,trs(4.4,2.68,3.24)));
    if(r.casting)return null;
    const sway=touch;
    const bell=trs(chimeX,chimeY,chimeZ,0,1,0,sway);
    r.prop(tiny?'BellTiny':simple?'BellLo':'Bell',bell,paintCharm[outfit[2]]);
    if(repaired)r.prop(tiny?'ClapperTiny':simple?'ClapperLo':'Clapper',product(bell,trs(0,-.304,0,0,1,-.02,.123*sin(2.38*time-.56)+1.67*touch)));
    ink(r,'house',product(shop,trs(2.59,3.152,3.786,0,1.504,0,0,.218)),1024,128,shopSign,paintLetters[outfit[1]]);
    if(!far&&!playable&&!r.low){
        const ledge=product(shop,trs(2.59,0,3.75));
        r.prop('Sashtrack',product(ledge,trs(0,2.446,-.312)));
        for(const side of [-1,1]){
            const x=1.601*side;
            r.prop('Sashturn',product(ledge,trs(x,2.432,.336,0,1,open*6.28*side)));
            r.prop('Sashcord',product(ledge,trs(x,2.432,.406,0,1,0,.026*side,.85-.5*open)));
            r.prop('Sashpull',product(ledge,trs(x+.018*side,1.426+.5*open,.406)));
        }
    }
    if((!far||r.low&&playable)&&noted("nighttrip")&&stage.key!=="cover"&&stage.key!=="lamplight"&&dist2eye(chimeX,chimeZ)<10.6)
        hangingLamp(r,time,1);
    return bell;
}
// Through the studio window, the same tide is visible from the pier,
// the apple path and the windmill. Movement continues during dialogue.
const farIslands=[
    ['RidgeMini',-4,-9.78,-87,.06,.641],['CliffMini',-5,-1.56,-47,.17,.634],
    ['PigeonMini',23,-.86,-28,-.45,.648],['RidgeMini',78,-10.732,-6,-1.54,.666],
    ['LidoMini',46,-.72,1.18,-1.6,.826],['CapeMini',-46,-2.317,3.81,1.751,.812],
    ['RidgeMini',-83,-12.1,4.26,1.581,.691],['DockyardMini',-27,-1.05,32.,2.33,.612],
    ['PigeonMini',37,-.74,38.,-2.27,.58],['ReefMini',-5,-1.,57,3.079,.731],
    ['RidgeMini',-6,-9.966,92,3.14,.607]
];
const neighbours=[
    ["Coral",7.81,-12.204,-.066,.814],["Fern",13.947,-11.68,-.37,.793],
    ["Blue",-1.935,-15.129,.17,.89],["Rose",-8.131,-15.802,-.226,.84],
    ["Fern",16.343,-3.336,-1.18,.744]
];
const boats=[
    ["Skiff",-.547,16.02,.934,.91],["Skiff",7.486,14.126,-.6,.89],
    ["Yacht",12.75,16.47,-.17,1.136],["Yacht",-11.79,19.531,-.97,.92],
    ["Yacht",24.153,-1.32,-1.5,.935],["Yacht",-23.65,-6.117,.83,1.365],
    ["Yacht",-19.775,13.28,-.332,.738]
];
const grainSack=[-14.63,-6.87];
const seasideNames=["晴","岚","港"];
function jettyLabel(c,w,h){
    c.font='111px Bell, serif';
    c.fillStyle='#ffe3a7';c.textBaseline='middle';c.textAlign='center';
    seasideNames.forEach((g,i)=>c.fillText(g,w/2+143*(i-1),h*.516));
}
function dist2eye(x,z){return hypot(camera.eye[0]-x,camera.eye[2]-z)}
function inWay(x,z,r,h,subject){
    if(!subject)return false;
    const dx=camera.eye[0]-subject.x,dz=camera.eye[2]-subject.z;
    const ax=x-subject.x,az=z-subject.z;
    const t=clamp((ax*dx+az*dz)/max(.03,dx*dx+dz*dz),0,1);
    return t>.07&&hypot(ax-dx*t,az-dz*t)<r&&lerp(subject.y+1.23,camera.eye[1],t)<h+.762;
}
function at(x,z,yaw=0,s=1,off=0){return trs(x,heightAt(x,z)+off,z,yaw,s)}
function frontPorch(){
    return stage.key==="supper"||stage.key==="weave"||stage.key==="shop"&&book.phase===2;
}
function vista(r,t){
    if(r.low&&frontPorch())return;
    if(camera.back[1]>.702&&!view.land)return;
    const gl=r.gl;
    gl.disable(gl.CULL_FACE);
    for(const item of farIslands){
        const [key,x,y,z,a,scale]=item;
        const reach=key==='RidgeMini'?84:key==='CapeMini'||key==='CliffMini'?34:18;
        const dirX=x-camera.eye[0],dirZ=z-camera.eye[2],range=hypot(dirX,dirZ);
        if(range>44&&camera.back[1]>(view.land?.537:.666))continue;
        if(dirX*camera.back[0]+dirZ*camera.back[2]>-range*.261)continue;
        if(camera.inView(x,y+4,z,reach*scale))r.prop(key,trs(x,y,z,a,scale));
    }
    gl.enable(gl.CULL_FACE);
    for(let i=0;i<boats.length;i++){
        const [key,x,z,a,s]=boats[i];
        if(!camera.inView(x,1.65,z,3.7))continue;
        const drift=t*1.073+i*2.09;
        r.prop(r.low||dist2eye(x,z)>17.6?key+"Lo":key,trs(x,-.385+.08*sin(drift),z,a+.061*cos(.4*drift),s,.039*sin(.91*drift),.027*cos(drift)));
    }
}
function sailHome(r,t,move=1){
    const wav=t*1.091,x=lerp(-23.61,3.105,move),z=lerp(33.65,26.24,move);
    const m=trs(x,-.376+.084*sin(wav),z,.08,1.063,.014*cos(wav),.021*sin(wav));
    if(camera.inView(x,1.47,z,5.39))r.prop(stage.key==="returning"||dist2eye(x,z)<(r.low?11.3:16.6)?'Ferry':'FerryLo',m);
    return m;
}
function birds(r,t,near=false){
    for(let j=0;j<(r.low?2:near?3:5);j++){
        const f=t*.236+j*1.815,flap=t*4.05+3.15*j;
        const x=(near?2:-1)+(near?5.3:14.7)*cos(f),z=(near?14.43:5.3)+(near?3.2:11.3)*sin(f);
        const y=(near?3.063:5.58)+.344*j+1.08*sin(.562*t+j*.77);
        if(!camera.inView(x,y,z,1.04))continue;
        const p=trs(x,y,z,-f,.711+.063*j,.123*cos(t+j),-.197);
        r.prop("Gull",p);
        const w=.064+.45*sin(flap)*ramp(-.4,.61,cos(flap*.212));
        r.prop("SailL",product(p,trs(0,0,0,0,1,0,w)));
        r.prop("SailR",product(p,trs(0,0,0,0,1,0,-w)));
    }
}
function hillside(r,t,subject=null,small=false){
    const casting=!!r.casting,low=r.low||casting||small,shadow=r.atlas;
    // These three close-ups face the shop. The facade blocks the northern
    // ridge and the camera cannot reach beyond the foreground cottages.
    const nearOnly=r.low&&!casting&&frontPorch();
    const visible=(x,y,z,rad)=>casting?hypot(x-shadow.x,z-shadow.y)<shadow.span*.718+rad:
        camera.inView(x,y,z,rad)&&(nearOnly?z>-7&&abs(x-shopX)<13:dist2eye(x,z)<(low?23:32)+rad);
    const behind=(x,z,rad,h)=>!casting&&inWay(x,z,rad,h,subject);
    const lowReach=r.low?19.74:low?23.32:34.23;
    if(visible(shopX,3,shopZ,7.23)&&(!behind(-3.962,-5.31,4.696,7.28)||casting)&&
       ((stage.key!=='shop'&&stage.key!=='weave')||casting)){
        const far=low||dist2eye(-2.37,-2.73)>13.61;
        bakery(r,t,book.phase>=2?1:0,(.028+.072*book.rings)*sin(t*2.87),book.hung||book.home,far,true);
    }
    if(visible(-6.7,1,-.47,2.8)){
        if(!behind(-8.29,-1.18,.89,2.17)&&stage.key!=="oven"){
            const oven=at(-8.29,-1.18,.09,.99);
            r.prop(low?"OvenLo":"Oven",oven);
            r.prop(low?"DoorLo":"Door",product(oven,trs(0,.795,.904,0,1,book.phase===1?.31:0)));
        }
        const table=at(-5.94,.138);
        r.prop(low?"WorktableLo":"Worktable",table);
        if(!casting&&dist2eye(-6,0)<(low?8.23:12)){
            r.prop("Board",product(table,trs(.099,.887,.024,.03)));
            r.prop("Rolling",product(table,trs(-.662,.936,.031,-.16)));
            if(book.flour&&book.phase===0)r.prop("Dough",product(table,trs(.093,.947,.024,.03)));
        }
    }
    if(visible(-15.62,3.37,-10.361,6.9)){
        const far=low||dist2eye(-13.97,-8.9)>14.;
        const mill=at(-16,-10.361);
        if(!behind(-16,-10.361,3.57,7.124))r.prop(far?'MillLo':'Mill',mill);
        if(!casting){
            r.prop(far?"WheelLo":"Wheel",product(mill,trs(5.37,1.74,0,0,1,book.water&1?t*.844:.33)));
            if(!far){
                r.prop("Sack",product(mill,trs(1.814,1.048,3.197,.23,.796)));
                if(!book.flour&&stage.key!=="mill")r.prop("Sack",product(mill,trs(-.05,2.33,3.97,.161,1.068)));
            }
        }
    }
    if(visible(-11.78,.47,-4.47,2.65)&&!behind(-11.812,-4.566,1.1,1.53)){
        const inlet=at(-12.621,-4.612,0,.871);
        r.prop(low||dist2eye(-11.99,-4.45)>10.43?"SluiceLo":"Sluice",inlet);
        if(!casting&&stage.key!=='sluice'&&dist2eye(-11.99,-4.45)<(low?8.6:11.9))drawChannels(r,inlet,null);
    }
    const wx=6.56,wz=-16.74;
    if(visible(wx,7,wz,6.441)&&!behind(wx,wz,2.633,11.436)){
        const m=at(wx,wz,-.19);
        r.prop(low||dist2eye(wx,wz)>16.41?'WindmillLo':'Windmill',m);
        if(!casting)r.prop("Sails",product(m,trs(0,5.91,3.57,0,1,0,.29+t*.217)));
    }
    if(visible(19.061,4.9,7.061,6.)&&!behind(19.061,7.061,1.98,10.04)){
        r.prop(low||dist2eye(19,7)>16.432?"BeaconLo":"Beacon",at(19.061,7.061,-.623,.888));
    }
    for(const [key,x,z,yaw,scale] of neighbours){
        if(!visible(x,2.91,z,4.646)||behind(x,z,3.286,6.311)||(!casting&&dist2eye(x,z)>lowReach+3.25))continue;
        r.prop(low||dist2eye(x,z)>14.?key+"Lo":key,at(x,z,yaw,scale));
    }
    if(visible(pier.x,.519,pier.z,8.61)){
        const dock=trs(pier.x,-.006,pier.z,0,pier.scale);
        r.prop(dist2eye(pier.x,pier.z)>(low?10.6:16.83)?"JettyLo":"Jetty",dock);
        if(!casting&&dist2eye(pier.x,pier.z)<(low?12.63:17.71)){
            ink(r,'dock-front',product(dock,trs(0,3.608,-7.61,0,.796,0,0,.196)),512,128,jettyLabel);
            ink(r,'dock-front',product(dock,trs(0,3.608,-7.916,Math.PI,.796,0,0,.196)),512,128,jettyLabel);
        }
    }
    if(visible(12.623,1.034,2.394,1.672))r.prop("SmallTheatre",at(12.623,2.394,-.718));
    if(!casting)r.gl.disable(r.gl.CULL_FACE);
    for(const [key,x,z,s] of groves){
        if(!casting&&stage.key==="mill"&&x<-17&&z<0)continue;
        const d=dist2eye(x,z);
        if((!casting&&d>lowReach+2.*s)||!visible(x,2.9,z,3.93*s)||behind(x,z,s*3.45+.232,6.616)||(!casting&&d<s*3.83+.555&&camera.eye[1]<6.47))continue;
        const name=(d>11||low)&&atlas.meshes[key+'Lo']?key+'Lo':key;
        r.prop(name,at(x,z,.114*x+.646*z,s));
    }
    for(let i=0;i<orchard.length;i++){
        const [x,z,s]=orchard[i];
        if((!casting&&dist2eye(x,z)>lowReach+2.)||!visible(x,2.14,z,2.847)||behind(x,z,2.381,4.94)||(!casting&&dist2eye(x,z)<2.64&&camera.eye[1]<5.258))continue;
        if(!casting&&stage.key==="orchard"&&i===stage.which)continue;
        const tree=at(x,z,i*.557,s);
        const far=low||dist2eye(x,z)>13.179;
        r.prop(far?"ApricotLo":"Apricot",tree);
        if(!casting&&!(book.fallen&(1<<i)))r.prop(far?"FruitLo":"Fruit",tree);
    }
    if(!casting)r.gl.enable(r.gl.CULL_FACE);
    for(const [key,x,z,yaw,s] of clutter){
        if(stage.key==="shop"&&key==="Postbox")continue;
        if(!visible(x,1,z,1.311)||(!casting&&dist2eye(x,z)>(low?11.3:16.16))||behind(x,z,.514,2.366))continue;
        r.prop(key,at(x,z,yaw,s));
    }
    if(casting)return;
    if(book.home&&visible(plot.x,1,plot.z,6.11))renderPlot(r,t,behind);
}
function country(r,t,hero=null,simple=false,timeOfDay=-1){
    const dusk=timeOfDay<0?(book.phase>=4?.889:book.phase>=2?.322:.016):timeOfDay;
    r.start(t,clamp(dusk),ramp(1.,2.,dusk));
    if(hero)r.subject=[hero.x,hero.y+.94,hero.z,1];
    r.sunlight("island");
    r.backdrop();
    r.batching=true;
    vista(r,t);
    if(book.home&&stage.key!=="returning")sailHome(r,t);
    drawGround(r,!simple);
    hillside(r,t,hero,simple);
    // Clip foreground buildings only. Keep hands and parcels intact.
    r.finishBlock();
    r.subject=null;
    if(r.active&&r.active.subject)r.gl.uniform4fv(r.active.subject,STYLE);
    if(stage.key==="town")r.batching=true;
    birds(r,t,(hero?hero.z:camera.look[2])>7.);
}
