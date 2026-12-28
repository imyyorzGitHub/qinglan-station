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
function bakery(r,time,open=0,touch=0,repaired=false,far=false){
    const shop=trs(shopX,0,shopZ);
    r.prop(far?'BakeryLo':'Bakery',shop);
    r.prop('Awning',product(shop,trs(2.59,2.81,3.69,0,1,0,0,.11+.89*open,.012+.988*open)));
    const simple=far||r.low;
    if(!far)r.prop('Cupboard',product(shop,trs(2.59,0,.06)));
    r.prop(simple?'HookLo':'Hook',product(shop,trs(4.4,2.68,3.24)));
    if(r.casting)return null;
    const sway=touch;
    const bell=trs(chimeX,chimeY,chimeZ,0,1,0,sway);
    r.prop(simple?'BellLo':'Bell',bell);
    if(repaired)r.prop(simple?'ClapperLo':'Clapper',product(bell,trs(0,-.304,0,0,1,-.02,.123*sin(2.38*time-.56)+1.67*touch)));
    ink(r,'house',product(shop,trs(2.59,3.152,3.786,0,1.504,0,0,.218)),1024,128,shopSign);
    if(!far){
        const ledge=product(shop,trs(2.59,0,3.75));
        r.prop('Sashtrack',product(ledge,trs(0,2.446,-.312)));
        for(const side of [-1,1]){
            const x=1.601*side;
            r.prop('Sashturn',product(ledge,trs(x,2.432,.336,0,1,open*6.28*side)));
            r.prop('Sashcord',product(ledge,trs(x,2.432,.406,0,1,0,.026*side,.85-.5*open)));
            r.prop('Sashpull',product(ledge,trs(x+.018*side,1.426+.5*open,.406)));
        }
    }
    return bell;
}
function panorama(r){
    const time=r.wind[0];
    if(!r.cache.floor)plateGeometry(r,false);
    r.prop('floor',trs(-2,0,-4,0,18,0,0,1,17),STYLE,'soil');
    for(const [key,x,z,yaw,scale] of [
        ['Windmill',10,-12,-.4,1.13],['RoseLo',6.1,-7.2,-.561,.9],
        ['Lime',3.65,-2.83,1.3,.89],['Golden',-8,.82,-.1,.82],
        ['FernLo',11,-5,-.6,.84],['CapeMini',33,-29,1,1],['LidoMini',35,-12,1,1]]){
        if(camera.inView(x,2.2,z,6.4))r.prop(key,trs(x,0,z,yaw,scale));
    }
    const wind=trs(10,0,-12,-.4,1.13);
    r.prop("Sails",product(wind,trs(0,5.91,3.57,0,1,0,.64+time*.276)));
}
function opening(r,time,dt){
    const t=time;
    if(view.land)camera.frame(.33,2.204,-1.335,1.074+.026*sin(.45*t),-.086,1.542,1,.537,.576);
    else camera.frame(.302,2.124,-1.353,1.295+.027*sin(.45*t),-.129,2.827,1,.511,.581);
    r.start(t,0,0);
    r.canvasShadow(0,-1,12,()=>bakery(r,t,0));
    r.backdrop();
    if(view.land)panorama(r);
    else {
        if(!r.cache.floor)plateGeometry(r,false);
        r.prop('floor',trs(-2,0,-4,0,18,0,0,1,17),STYLE,'soil');
        r.prop('Golden',trs(-7.67,.0,.31,.06,1.066));
    }
    bakery(r,t,0);
    r.prop('Stepladder',trs(.165,0,-1.196,-.108,1));
    showActor(r,'man',.165,.827,-1.196,1.572,dt,
        {close:true,action:'reach',once:true,phase:.36+.31*sin(time*1.67),eyes:.31,up:.14,joy:.043,hope:.65});
    if(camera.inView(1.014,.336,-.716,.534))kitten(r,1.014,.003,-.716,-1.912,0,0,1.1);
}
