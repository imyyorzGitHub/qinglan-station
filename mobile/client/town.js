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
function bakery(r,time,open=0,touch=0,repaired=false,far=false,playable=false,noCloth=false){
    const shop=trs(shopX,0,shopZ);
    const outfit=stage.key==="weave"?stage.candidate:book.outfit;
    const name=far?'BakeryLo':playable||r.low?'BakeryMid':'Bakery';
    const lane=far&&!r.casting&&streetView()?atlas.lane:null;
    if(lane)r.prop(name,shop,STYLE,"prop",lane.Bakery);
    else if(name==="BakeryMid"&&stage.key==="shop"&&book.phase===2)
        r.prop(name,shop,STYLE,"prop",atlas.stall.count);
    else r.prop(name,shop);
    const d=dist2eye(chimeX,chimeZ);
    const tiny=far&&d>(stage.key==="town"&&view.land?(r.low?6.74:11.58):(r.low?9.212:14.03));
    if(!noCloth)r.prop(tiny?'AwningLo':'Awning',product(shop,trs(2.59,2.81,3.69,0,1,0,0,.396+.604*open,.145+.855*open)),paintCanvas[outfit[0]]);
    const simple=far||r.low||playable;
    if(!far||!r.casting&&camera.eye[2]>shopZ+2.44)
        r.prop(simple?'CupboardLo':'Cupboard',product(shop,trs(2.59,0,.06)),STYLE,"prop",lane?lane.Cupboard:0);
    if(!book.dawn)r.prop(tiny?'HookTiny':simple?'HookLo':'Hook',product(shop,trs(4.4,2.68,3.24)));
    if(r.casting)return null;
    const sway=touch;
    const bell=trs(chimeX,chimeY,chimeZ,0,1,0,sway);
    if(!book.dawn)r.prop(tiny?'BellTiny':simple?'BellLo':'Bell',bell,paintCharm[outfit[2]]);
    if(!tiny&&book.plan&&book.plan.ribbon)redBow(r,bell,time);
    if(!book.dawn&&repaired)r.prop(tiny?'ClapperTiny':simple?'ClapperLo':'Clapper',product(bell,trs(0,-.304,0,0,1,-.02,.123*sin(2.38*time-.56)+1.67*touch)));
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
const pierStyle=[1,1,1,6];
const grainSack=[-14.63,-6.87];
const seasideNames=["晴","岚","港"];
function jettyLabel(c,w,h){
    c.font='111px Bell, serif';
    c.fillStyle='#ffe3a7';c.textBaseline='middle';c.textAlign='center';
    seasideNames.forEach((g,i)=>c.fillText(g,w/2+143*(i-1),h*.516));
}
function dist2eye(x,z){return hypot(camera.eye[0]-x,camera.eye[2]-z)}
function inWay(x,z,r,h,subject,margin=.07){
    if(!subject)return false;
    const dx=camera.eye[0]-subject.x,dz=camera.eye[2]-subject.z;
    const ax=x-subject.x,az=z-subject.z;
    const t=clamp((ax*dx+az*dz)/max(.03,dx*dx+dz*dz),0,1);
    return t>margin&&hypot(ax-dx*t,az-dz*t)<r&&lerp(subject.y+1.23,camera.eye[1],t)<h+.762;
}
// Test the segment to the girl's head against the same footprints as
// walking and gliding. A wide roof can cover her even when the centre
// of the house is well off to the side of the camera.
function roofAcross(index,a){
    if(!a)return false;
    const v=awnings[index],eye=camera.eye;
    const dx=eye[0]-a.x||.000001,dz=eye[2]-a.z||.000001;
    const ox=v[0]-a.x,oz=v[1]-a.z;
    const rx=v[2]+.468,rz=v[3]+.464;
    const x0=(ox-rx)/dx,x1=(ox+rx)/dx,z0=(oz-rz)/dz,z1=(oz+rz)/dz;
    const near=max(.644/hypot(dx,dz),max(min(x0,x1),min(z0,z1)));
    const far=min(1,min(max(x0,x1),max(z0,z1)));
    return near<far&&lerp(a.y+.893,eye[1],near)<groundHeight(v[0],v[1])+v[4]+v[5];
}
// The painted blades sweep a five metre radius in front of the mill. When
// the sightline crosses the swept disc, suppress the rotor as one unit.
function sailsAcross(m,a){
    if(!a)return false;
    const p=point(m,0,5.91,3.57),eye=camera.eye;
    const da=(a.x-p[0])*m[8]+(a.z-p[2])*m[10];
    const db=(eye[0]-p[0])*m[8]+(eye[2]-p[2])*m[10];
    if(min(da,db)>.712||max(da,db)<-.389)return false;
    const u=clamp(da/(da-db||.0001));
    return hypot(lerp(a.x,eye[0],u)-p[0],lerp(a.y+1.29,eye[1],u)-p[1],
                 lerp(a.z,eye[2],u)-p[2])<5.632;
}
// Test just the projecting cloth, separately from the plaster wall.
function clothAcross(a){
    if(!a)return false;
    const eye=camera.eye,dx=eye[0]-a.x||.00001,dz=eye[2]-a.z||.00001;
    const x0=(shopX+.52-a.x)/dx,x1=(shopX+4.642-a.x)/dx;
    const z0=(shopZ+3.67-a.z)/dz,z1=(shopZ+(book.phase>=2?5.302:4.018)-a.z)/dz;
    const near=max(.04,max(min(x0,x1),min(z0,z1)));
    const far=min(1,min(max(x0,x1),max(z0,z1)));
    return near<far&&lerp(a.y+.766,eye[1],near)<2.93&&lerp(a.y+1.847,eye[1],far)>2.063;
}
function gateAcross(a){
    if(!a)return false;
    const cx=pier.x,s=pier.scale,eye=camera.eye;
    const arch=pier.z-7.86*s;
    if(inWay(cx-1.49*s,arch,.452,3.65,a,.018)||
       inWay(cx+1.49*s,arch,.452,3.65,a,.018))return true;
    const dz=eye[2]-a.z;
    for(const distance of [7.86,6.48]){
        const u=(pier.z-distance*s-a.z)/(dz||.00001);
        if(u<=0||u>=1.038||abs(lerp(a.x,eye[0],u)-cx)>1.917)continue;
        const y=lerp(a.y+1.21,eye[1],u);
        if(y>2.123&&y<4.196)return true;
    }
    return false;
}
function crownAcross(x,z,r,a){
    if(!a||camera.back[1]<.261)return false;
    const dx=camera.eye[0]-a.x,dz=camera.eye[2]-a.z;
    const t=clamp(.853/max(.1,camera.eye[1]-a.y-1.52),.07,1.);
    return hypot(x-a.x-t*dx,z-a.z-t*dz)<r;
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
        if(camera.inView(x,y+4,z,reach*scale)){
            // Outer islands only need their silhouettes from the small
            // viewport. Keep their three-dimensional parallax on every tier.
            r.prop(r.low&&stage.key==="town"?"Haze"+key:key,trs(x,y,z,a,scale));
        }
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
        const detail=stage.key==="town"&&(r.low||dist2eye(x,z)>8.18)?"Tiny":"";
        r.prop("Gull"+detail,p);
        const w=.064+.45*sin(flap)*ramp(-.4,.61,cos(flap*.212));
        r.prop("SailL"+detail,product(p,trs(0,0,0,0,1,0,w)));
        r.prop("SailR"+detail,product(p,trs(0,0,0,0,1,0,-w)));
    }
}
function hillside(r,t,subject=null,small=false){
    const casting=!!r.casting,low=r.low||casting||small,shadow=r.atlas;
    // These three close-ups face the shop. The facade blocks the northern
    // ridge and the camera cannot reach beyond the foreground cottages.
    const nearOnly=r.low&&!casting&&frontPorch();
    const visible=(x,y,z,rad)=>casting?hypot(x-shadow.x,z-shadow.y)<shadow.span*.718+rad:
        camera.inView(x,y,z,rad)&&(nearOnly?z>-7&&abs(x-shopX)<13:dist2eye(x,z)<(low?23:32)+rad);
    const behind=(x,z,rad,h,margin)=>!casting&&inWay(x,z,rad,h,subject,margin);
    const lowReach=r.low?(stage.key==="town"&&view.land?17.62:19.74):low?23.32:34.23;
    // In town the viewpoint can look all the way across the island.
    // Fine tools on the far side of the bay occupy a couple of pixels.
    const street=!casting&&stage.key==="town";
    const wide=street&&view.land;
    if(visible(shopX,3,shopZ,7.23)&&(casting||!behind(-3.962,-5.31,4.696,7.28)&&!roofAcross(0,subject)&&!roofAcross(1,subject))&&
       ((stage.key!=='shop'&&stage.key!=='weave'&&stage.key!=='smith')||casting)){
        const far=low||dist2eye(-2.37,-2.73)>13.61||
            street&&camera.eye[2]<.5&&dist2eye(chimeX,chimeZ)>11.91;
        bakery(r,t,book.phase>=2?1:0,(.028+.072*book.rings)*sin(t*2.87),book.hung||(!book.dawn&&book.home),far,true,street&&clothAcross(subject));
    }
    if(visible(-6.7,1,-.47,2.8)){
        if(!behind(-8.29,-1.18,.89,2.17)&&stage.key!=="oven"){
            const oven=at(-8.29,-1.18,.09,.99);
            const far=low||street&&dist2eye(-8.29,-1.18)>10.95;
            r.prop(far?"OvenLo":"Oven",oven);
            r.prop(far?"DoorLo":"Door",product(oven,trs(0,.795,.904,0,1,book.phase===1?.31:0)));
        }
        const table=at(-5.94,.138);
        r.prop(low||street&&dist2eye(-5.94,.138)>11.63?"WorktableLo":"Worktable",table);
        if(!casting&&dist2eye(-6,0)<(low?8.23:12)){
            r.prop("Board",product(table,trs(.099,.887,.024,.03)));
            r.prop("Rolling",product(table,trs(-.662,.936,.031,-.16)));
            if(book.flour&&book.phase===0)r.prop("Dough",product(table,trs(.093,.947,.024,.03)));
        }
    }
    if(visible(-15.62,3.37,-10.361,6.9)){
        const far=low||dist2eye(-13.97,-8.9)>14.;
        const mill=at(-16,-10.361);
        const hideWheel=behind(-10.63,-10.361,1.762,mill[13]+3.719);
        const hideMill=behind(-16,-10.361,3.57,7.124)||!casting&&roofAcross(2,subject)||
            hideWheel&&dist2eye(-13.2,-10.361)<3.41;
        if(!hideMill){
            const name=far?"MillLo":"Mill";
            r.prop(name,mill,undefined,"prop",hideWheel?atlas.gate[name]:0);
        }
        if(!casting){
            // The wheel is a separate moving object. Keep the lens out of
            // the spokes when the child walks between the mill and houses.
            if(!hideWheel)
                r.prop(far?"WheelLo":"Wheel",product(mill,trs(5.37,1.74,0,0,1,book.water&1?t*.844:.33)));
            if(!far&&!hideMill){
                r.prop("Sack",product(mill,trs(1.814,1.048,3.197,.23,.796)));
                if(!book.flour&&stage.key!=="mill")r.prop("Sack",product(mill,trs(-.05,2.33,3.97,.161,1.068)));
            }
        }
    }
    if(visible(-11.78,.47,-4.47,2.65)&&!behind(-11.812,-4.566,1.1,1.53)){
        const inlet=at(-12.621,-4.612,0,.871);
        r.prop(low||dist2eye(-11.99,-4.45)>(wide?5.928:10.43)?"SluiceLo":"Sluice",inlet);
        if(!casting&&stage.key!=='sluice'&&dist2eye(-11.99,-4.45)<(low?8.6:11.9))drawChannels(r,inlet,null);
    }
    const wx=6.56,wz=-16.74;
    if(visible(wx,7,wz,6.441)&&!behind(wx,wz,2.633,11.436)&&(casting||!roofAcross(3,subject))){
        const m=at(wx,wz,-.19);
        r.prop(low||dist2eye(wx,wz)>16.41?'WindmillLo':'Windmill',m);
        if(!casting&&!sailsAcross(m,subject))r.prop("Sails",product(m,trs(0,5.91,3.57,0,1,0,.29+t*.217)));
    }
    if(visible(19.061,4.9,7.061,6.)&&!behind(19.061,7.061,1.98,10.04)){
        const towerShot=book.dawn&&!casting&&(stage.key==="bluesky"||stage.key==="lamp");
        r.prop(!towerShot&&(low||dist2eye(19,7)>16.432)?"BeaconLo":"Beacon",at(19.061,7.061,-.623,.888));
    }
    for(let i=0;i<neighbours.length;i++){
        const [key,x,z,yaw,scale]=neighbours[i];
        if(!visible(x,2.91,z,4.646)||behind(x,z,3.286,6.311)||!casting&&roofAcross(i+4,subject)||(!casting&&dist2eye(x,z)>lowReach+3.25))continue;
        r.prop(low||dist2eye(x,z)>(wide?10.17:14.)?key+"Lo":key,at(x,z,yaw,scale));
    }
    if(visible(pier.x,.519,pier.z,8.61)){
        const dock=trs(pier.x,-.006,pier.z,0,pier.scale);
        const d=dist2eye(pier.x,pier.z),name=d>(low?10.6:16.83)?"JettyLo":"Jetty";
        const hide=!casting&&gateAcross(subject);
        r.prop(name,dock,street?pierStyle:undefined,"prop",hide?atlas.gate[name]:0);
        if(!casting&&!hide&&d<(low?12.63:17.71)){
            ink(r,'dock-front',product(dock,trs(0,3.608,-7.61,0,.796,0,0,.196)),512,128,jettyLabel);
            ink(r,'dock-front',product(dock,trs(0,3.608,-7.916,Math.PI,.796,0,0,.196)),512,128,jettyLabel);
        }
    }
    if(visible(12.623,1.034,2.394,1.672))r.prop("SmallTheatre",at(12.623,2.394,-.718));
    if(!casting)r.gl.disable(r.gl.CULL_FACE);
    for(const [key,x,z,s] of groves){
        if(!casting&&stage.key==="mill"&&x<-17&&z<0)continue;
        const d=dist2eye(x,z);
        if((!casting&&d>lowReach+2.*s)||!visible(x,2.9,z,3.93*s)||behind(x,z,s*3.45+.232,8.422*s+heightAt(x,z))||(!casting&&d<s*3.83+.555&&camera.eye[1]<heightAt(x,z)+s*8.342+.233))continue;
        if(behind(x,z,.837,4.952,.015))continue;
        if(!casting&&crownAcross(x,z,(key==="Italian"||key==="Fir"?1.65:3.269)*s,subject))continue;
        const name=(d>11||low)&&atlas.meshes[key+'Lo']?key+'Lo':key;
        r.prop(name,at(x,z,.114*x+.646*z,s));
    }
    for(let i=0;i<orchard.length;i++){
        const [x,z,s]=orchard[i];
        if((!casting&&dist2eye(x,z)>lowReach+2.)||!visible(x,2.14,z,2.847)||behind(x,z,2.381,4.94)||(!casting&&dist2eye(x,z)<2.64&&camera.eye[1]<5.258))continue;
        if(!casting&&crownAcross(x,z,2.148*s,subject))continue;
        if(behind(x,z,.395,3.836,.02))continue;
        if(!casting&&stage.key==="orchard"&&i===stage.which)continue;
        const tree=at(x,z,i*.557,s);
        const far=low||dist2eye(x,z)>13.179;
        r.prop(far?"ApricotLo":"Apricot",tree);
        if(!casting&&!(book.fallen&(1<<i)))r.prop(far?"FruitLo":"Fruit",tree,book.dawn?[.497,1.427,.676,0]:STYLE);
    }
    if(!casting)r.gl.enable(r.gl.CULL_FACE);
    for(const [key,x,z,yaw,s] of clutter){
        if(stage.key==="shop"&&key==="Postbox")continue;
        if(stage.key==="oldcart"&&key==="Streetlight"&&dist2eye(x,z)<7.11)continue;
        if(!visible(x,1,z,1.311)||(!casting&&dist2eye(x,z)>(low?11.3:16.16))||behind(x,z,key==='Streetlight'?.674:.557,key==='Streetlight'?3.819:2.659,.017))continue;
        const far=street&&dist2eye(x,z)>(r.low?5.92:9.86)&&atlas.meshes[key+"Tiny"];
        r.prop(far?key+"Tiny":key,at(x,z,yaw,s));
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
    if(book.home&&stage.key!=="returning"&&stage.key!=="farewell"&&
       !(daybreak&&book.voyage&&hasSailed(book.voyage)))sailHome(r,t);
    drawGround(r,!simple);
    hillside(r,t,hero,simple);
    // Clip foreground buildings only. Keep hands and parcels intact.
    r.finishBlock();
    r.subject=null;
    if(r.active&&r.active.subject)r.gl.uniform4fv(r.active.subject,STYLE);
    if(stage.key==="town")r.batching=true;
    birds(r,t,(hero?hero.z:camera.look[2])>7.);
}

// Silk tied around the crown of the bell. The folds, gold hems and cut
// tails are geometry, so the prize can be seen from both sides of the lane.
function stitchBow(r){
    if(r.cache.RibbonKnot)return;
    const fabric=[-1,-.94,-.83,-.77,-.48,0,.48,.77,.83,.94,1];
    const hem=(u,v)=>abs(v)>.8&&abs(v)<.96?[255,190,75]:
        [242-36*cos(6*v)*cos(u*8),41+18*cos(v*5),30+13*sin(8*u-3*v)];
    function piece(name,layers){
        const vertices=[],faces=[];
        for(const [count,surface,paint] of layers){
            const width=fabric.length;
            for(const side of [-1,1]){
                for(let i=0;i<=count;i++)for(let j=0;j<width;j++){
                    const u=i/count,v=fabric[j],q=surface(u,v);
                    const A=surface(u-.001,v),B=surface(u+.001,v);
                    const C=surface(u,v-.001),D=surface(u,v+.001);
                    const [a,b,c]=B.map((val,k)=>val-A[k]),[d,e,f]=D.map((val,k)=>val-C[k]);
                    const x=b*f-c*e,y=c*d-a*f,z=a*e-b*d,L=127*side/max(1e-15,hypot(x,y,z));
                    const k=vertices.length;
                    vertices.push([q,[round(x*L),round(y*L),round(z*L)],paint(u,v)]);
                    if(i&&j){
                        const h=k-width;
                        if(side>0)faces.push(h-1,k-1,k,k,h,h-1);
                        else faces.push(k,k-1,h-1,h-1,h,k);
                    }
                }
            }
        }
        const stride=20,data=new ArrayBuffer(vertices.length*stride);
        const positions=new Float32Array(data),bytes=new Uint8Array(data);
        vertices.forEach(([q,n,c],i)=>{
            positions.set(q,i*5);
            bytes.set(n,i*stride+12);
            bytes.set(c.map(v=>clamp(round(v),0,255)),i*stride+16);
            bytes[i*stride+19]=255;
        });
        r.uploadModel(name,{data,idx:new Uint16Array(faces),body:faces.length,stride});
    }
    const loops=[-1,1].map(sign=>[19,(u,v)=>{
        const m=sin(Math.PI*u),a=sin(TAU*u),wide=.021+.052*m*m;
        return [sign*(m*.201-.017*v*m),m*(.068+.007*sign)+wide*v-.016*a,
            .062*a+.017*m-.015*v*v+.011*cos(6*v)*(1-m)];
    },hem]);
    loops.push([20,(u,v)=>[.039*v,.045*cos(TAU*u)*(1-.157*v*v),
      .044*sin(TAU*u)*(1-.112*cos(7*v))+.025],hem]);
    piece("RibbonKnot",loops);
    piece("RibbonEnd",[[18,(u,v)=>{
        const t=u-(1-abs(v))*.108*pow(max(0,u),6);
        const curl=.37+1.22*t+.27*sin(t*7),w=v*(.028+.016*t);
        return [.233*t+.034*sin(4.14*t)+w*cos(curl),
            -.315*t+.019*sin(7*t)+.017*v,.24*t-.024*sin(9*t)+w*sin(curl)+.012*cos(5*v)*t];
    },hem]]);
}
function redBow(r,bell,t,size=1){
    stitchBow(r);
    const pos=product(bell,trs(.078,-.081,.081,.762,size,.091,.048));
    r.prop("RibbonKnot",pos);
    for(const sign of [-1,1]){
        const wind=book.calm?0:.049*sin(2.67*t+sign)+.027*sin(4.55*t);
        r.prop("RibbonEnd",product(pos,trs(.014*sign,0,-.022,.034*sign,sign,wind,
            .024*sign+wind,sign===1?.923:1.024,1)));
    }
}
