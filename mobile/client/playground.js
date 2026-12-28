// Gestures in this file control world-space objects. All hits are projected
// from the very matrices used to draw them, including after a host rotation.
function stageExit(){
    remember();
    toVillage();
}
function resumeJob(){
    stageExit();
    findJob();
}
function workshopButton(id){
    if(id==="leave"){stageExit();return true}
    if(id==="again-go"){resumeJob();return true}
    return false;
}
function meter(text,art=''){
    return '<span class="wallet">'+(art?icon(art):'')+text+'</span>';
}
function promptTray(text,controls="",extra=""){
    return '<div class="task-fade"></div><section class="task-foot '+extra+'">'+
        (text?'<div class="task-hint" id="hint">'+text+'</div>':'')+
        (controls?'<div class="task-actions">'+controls+'</div>':'')+'</section>';
}
function nextJob(label=''){
    return action("again-go",label||job()[1],"compass","gold");
}
function centreScreen(top=74,foot=113,u=.5,v=.5){
    const w=view.w-view.left-view.right,h=view.h-view.top-view.bottom;
    const a=min(top,.238*h),b=min(foot,.325*h);
    return {width:w,height:h-a-b,x:view.left+w*u,y:view.top+a+(h-a-b)*v};
}
function frameAt(x,y,z,heading,pitch,distance,scale,slot){
    const f=min(view.h*1.28,max(view.w*1.06,view.h*.91));
    camera.frame(x,y,z,heading,pitch,distance,scale*distance/f,slot.x/view.w,slot.y/view.h);
}
function projectM(m,x=0,y=0,z=0){
    const v=point(m,x,y,z);
    return camera.project(v[0],v[1],v[2]);
}
function distancePx(a,b){return hypot(a.x-b.x,a.y-b.y)}
function hitProjected(points,p,radius,allow=null){
    let near=-1,cost=radius;
    for(let i=0;i<points.length;i++){
        const q=points[i];
        if(!q||q.depth<0||(allow&&!allow(i)))continue;
        const d=distancePx(p,q);
        if(d<cost){cost=d;near=i}
    }
    return near;
}
function tapPoint(id,label,mark='',extra='',aria=''){
    return keyButton(id,label,mark,"bubble fixed-point "+extra,'id="'+id+'" aria-label="'+(aria||label)+'"');
}
const inletX=-12.621,inletZ=-4.612,inletScale=.871;
const raceSizes=[1.77,1.3083185,1.3083185,1.48];
const sockets=[[0,0],[1.48,0],[1.48,1.48]];
// The mouth is 74 cm from the axle. The two bends and straight section
// have to meet at both ends. A reversed straight section also works.
function routeWater(turns){
    const full=[0,2,0],entry=[0,3,0],wet=[],reverse=[];
    let done=0;
    for(let i=0;i<3;i++){
        const a=turns[i],b=(a+(i<2?1:2))%4;
        const linked=(a===entry[i]||b===entry[i])&&done===i;
        wet.push(linked);reverse.push(linked&&b===entry[i]);
        if(linked&&(a===full[i]||i===2))done++;
    }
    return {done,wet,reverse};
}
function channelPoint(i,u,v=0){
    if(i<0)return [v,.306-u*.019,-2.51+1.77*u];
    if(i===2)return [v,.287,-.74+1.48*u];
    if(i===3)return [v*(1-.25*u),.287-.849*u*u,.455*u];
    const s=1.3083185*u;
    if(s<=.34)return [v,.287,s-.74];
    if(s>=.9683185)return [s-.5683185,.287,-v];
    const a=(s-.34)*2.5;
    return [.4-(.4-v)*cos(a),.287,-.4+(.4-v)*sin(a)];
}
function waterMesh(r,key,i){
    const n=i<0||i===2?5:24;
    const data=new ArrayBuffer(24*(n+1)*2);
    const b=new Uint8Array(data),f=new Float32Array(data),w=new Uint16Array(data);
    const idx=new Uint16Array(n*6);
    for(let j=0;j<=n;j++){
        for(let side=0;side<2;side++){
            const id=j*2+side;
            f.set(channelPoint(i,j/n,(side*2-1)*.232),id*6);
            b[id*24+13]=127;
            b.fill(255,id*24+16,id*24+20);
            w[id*12+10]=round(j*65535/n);
            w[id*12+11]=side*65535;
        }
        const a=j*2;
        if(j<n)idx.set([a,a+2,a+1,a+1,a+2,a+3],j*6);
    }
    r.uploadModel(key,{data,idx,body:idx.length,hasUV:true,stride:24});
}
function flow(r,id,m,k,direction=0,offset=0){
    if(k<=0)return;
    const key="channel"+(id===1?0:id);
    if(!r.cache[key])waterMesh(r,key,id);
    r.prop(key,m,[min(1,k),direction?1:0,raceSizes[id+1]||.41,offset],"spring");
}
function drawChannels(r,base,s){
    const turns=book.turns,filled=routeWater(turns);
    const near=!!s;
    const t=r.wind[0];
    if(near)s.targets=[];
    const rush=near?s.water:8;
    flow(r,-1,base,1);
    let before=0;
    let edge=product(base,trs(0,0,-.74));
    for(let i=0;i<3;i++){
        const q=sockets[i],a=near?s.angle[i]:turns[i],moving=near&&abs(a-s.final[i])>.08;
        const m=product(base,trs(q[0],near?.014+.076*sin(Math.PI*clamp(abs(a-s.final[i]))):0,q[1],-a*TAU*.25));
        r.prop((i===2?'Chute':'Elbow')+(near?'':'Lo'),m);
        if(near)s.targets.push(projectM(m,0,.281,0));
        if(filled.wet[i]&&!moving){
            const length=raceSizes[i+1],reverse=filled.reverse[i];
            flow(r,i,m,(rush-before)/length,reverse,before);
            const same=(reverse&&i===2)?Math.PI:0;
            const x=i<2?(reverse?0:.74):0,z=i<2?(reverse?-.74:0):reverse?-.74:.74;
            edge=product(m,trs(x,0,z,i<2?(reverse?Math.PI:Math.PI*.5):same));
            if(near){
                const u=mod(t*.59+3.89,2.42);
                if(u<1&&rush>before+u*length){
                    const p=channelPoint(i,reverse?1-u:u,.061*sin(t*.98));
                    r.prop("Sorrel",product(m,trs(p[0],p[1]+.014,p[2],t*1.46,1.094,-.24)));
                }
            }
            before+=length;
        }
    }
    if(near||filled.done===3)flow(r,3,edge,(rush-before)/.39,0,before);
    if(filled.done===3)r.prop(near?"Mossbank":"MossbankLo",base);
}


function rotateSocket(i,step=1){
    const s=stage;
    if(i<0||i>2||book.water===3)return;
    s.final[i]+=step;
    book.turns[i]=mod(s.final[i],4);
    s.water=min(s.water,[0,1.3083185,2.616637][i]);
    s.touched=true;s.last=s.age;s.moved++;
    const result=routeWater(book.turns);
    haptic();
    playCue("cog"+(i+1),1.01,.967+.017*(s.moved%7));
    if(result.done>s.connected)playCue("splash"+(i+1),1.09);
    s.connected=result.done;
    checkpoint();touchUp();
}
function sluiceHud(s){
    const k=routeWater(book.turns).done,wet=book.water===3;
    let message=wet?"水车转起来了，杏林也喝到了水":k===3?"跟着叶子走，水要流下来了":
        !s.touched?"点一下木槽，帮小叶子漂到出口":k===2?"最后一段，把水引向下方":k===1?"接上了！下一段要往下流":"让左边的弯槽把水送向右边";
    const instructions=wet?nextJob("去磨面粉"):buttons([["reverse","往回转","again"]]);
    const nodes=sockets.map((v,i)=>tapPoint("gate"+i,"","again",i===k?"point-start":"point-other","转动第"+(i+1)+"节水槽")).join('');
    return hudTitle("杏溪水槽",meter(k+" / 3","seed"))+
        (wet?'':nodes)+'<div class="fixed-point flow-to" id="target-to">'+icon("wheat")+' 去磨坊</div>'+
        promptTray(message,instructions);
}
function sluiceFrame(r,t,dt,s){
    const slot=centreScreen(view.land?52:62,view.land?70:108,.49,view.land?.48:.51);
    const scale=min(slot.width/3.73,(slot.height+(view.land?16:34))/(view.land?4.15:3.754));
    const h=heightAt(inletX,inletZ);
    frameAt(inletX+.72*inletScale,h+.243,inletZ-.055,.089,1.166,5.98,scale,slot);
    country(r,t,null,true);
    const m=at(inletX,inletZ,0,inletScale);
    s.water+=dt*3.41;
    for(let i=0;i<3;i++)s.angle[i]=lerp(s.angle[i],s.final[i],book.calm?1:follow(16.4,dt));
    drawChannels(r,m,s);
    s.scale=scale;s.exit=projectM(m,1.48,-.078,2.61);
    if(!s.won&&s.connected===3&&s.water>4.51){
        s.won=true;
        if(book.water!==3){
            book.water=3;
            playCue("chime",1.27);playCue('splash3',1.);
            scatterAt(s.targets[2],true);haptic("medium");remember();touchUp();
        }
    }
}
routes.sluice={
    enter(s){
        Object.assign(s,{angle:book.turns.slice(),final:book.turns.slice(),connected:routeWater(book.turns).done,
            water:book.water?6:0,targets:[],touched:false,last:0,moved:0,previous:0});
        cue("dawn","mill",.354);
    },
    frame:sluiceFrame,html:sluiceHud,
    hud(s){
        if(!s.exit)return;
        for(let i=0;i<s.targets.length;i++){
            const a=s.targets[i];
            positionTag("gate"+i,{x:a.x+(i?1:-1)*s.scale*.375,y:a.y-s.scale*.343+(view.compact&&i===2?8:0),depth:a.depth},s.connected!==3);
        }
        positionTag("target-to",s.exit,!view.land&&s.exit.y<view.h-view.bottom-121);
    },
    down(p){
        if(!p.button)p.hit=hitProjected(stage.targets,p,max(44,stage.scale*.725));
        else if(p.button.indexOf("gate")===0)p.hit=Number(p.button.slice(4));
    },
    up(p){
        if(p.hit===undefined||p.hit<0)return;
        p.handled=true;
        const a=stage.targets[p.hit],spin=(p.ox-a.x)*(p.y-p.oy)-(p.oy-a.y)*(p.x-p.ox);
        stage.previous=p.hit;
        rotateSocket(p.hit,p.travel<14||spin>=0?1:-1);
    },
    action(id){
        if(workshopButton(id))return;
        if(id==="reverse")rotateSocket(stage.previous,-1);
        else if(id.indexOf("gate")===0)rotateSocket(Number(id.slice(4)));
    }
};


// A low-sided lathed shape for cords, candles and wooden pegs. Coordinates
// are metres and axes follow the same convention as the Blender exports.
function cylinder(r){
    if(r.cache.spool)return;
    const n=12,stride=20,rows=2*n+2;
    const data=new ArrayBuffer(rows*stride),b=new Uint8Array(data),p=new Float32Array(data),faces=[];
    const add=(i,x,y,z,nx,ny,nz)=>{
        p.set([x,y,z],i*5);b.set([127*nx,127*ny,127*nz,0,255,255,255,255],i*stride+12);
    };
    add(2*n,0,-.5,0,0,-1,0);add(2*n+1,0,.5,0,0,1,0);
    for(let i=0;i<n;i++){
        const a=i*TAU/n,x=sin(a),z=cos(a),k=2*i,j=(k+2)%(n*2);
        add(k,x,-.5,z,x,0,z);add(k+1,x,.5,z,x,0,z);
        faces.push(k,j,k+1,k+1,j,j+1,k,2*n,j,k+1,j+1,2*n+1);
    }
    r.uploadModel('spool',{data,idx:new Uint16Array(faces),body:faces.length,stride});
}
function rod(r,x,y,z,dx,dy,dz,radius,shade){
    cylinder(r);
    const len=max(.0001,hypot(dx,dy,dz));
    r.prop("spool",trs(x+dx*.5,y+dy*.5,z+dz*.5,atan2(dx,dz),radius,
                       Math.acos(clamp(dy/len,-1,1)),0,len),shade);
}
function spindle(r,x,y,z,radius,h,shade){
    cylinder(r);r.prop("spool",trs(x,y,z,0,radius,0,0,h),shade);
}
function progressStrip(value,id="advance"){
    return '<span class="gauge"><i id="'+id+'" style="transform:scaleX('+clamp(value)+')"></i></span>';
}
function strip(value,id="advance"){
    const node=$(id);if(node)node.style.transform='scaleX('+clamp(value)+')';
}
function downSack(progress){
    const s=stage;
    if(book.flour||progress<=s.pull)return;
    s.pull=clamp(progress);
    const tick=floor(s.pull*5);
    if(tick!==s.tick){s.tick=tick;playCue("pulley",.69,.94+tick*.029);haptic()}
    if(s.pull>=.999){
        s.finish=s.age;book.flour=1;
        playCue('thump',1.2);haptic("medium");scatterAt(s.hook,true);
        remember();touchUp();
    }
}
function millFrame(r,t,dt,s){
    const slot=centreScreen(62,view.land?64:122,.5,.52);
    const q=clamp(s.lag=lerp(s.lag,s.pull,follow(12.25,dt)));
    const x=-16.05,y=heightAt(-16,-10.361),z=-6.391;
    const rope=1.362*q;
    const motion=.046*cos(t*3.)+.216*(s.pull-q);
    const near=s.finish>=0?ramp(.16,1.056,s.age-s.finish):0;
    frameAt(x-.215*near,y+1.674-.544*near,z,.289-.147*near,.113+.009*sin(.55*t),5.23-.457*near,
         min(slot.width/2.814,(slot.height+44)/3.584)*(1+near*.303),slot);
    country(r,t,null,false);
    const end=y+3.009-rope;
    const movedX=x+motion-.036*near;
    rod(r,x,y+3.063,z,movedX-x,end-y-3.063,0,.0168,[.96,.751,.411,0]);
    const sack=trs(movedX,end-.682,z, .519+.047*sin(t*.65),1.112,0,motion*-.38);
    s.hook=projectM(sack,0,.335,.264);
    s.length=clamp((slot.height+44)*.4,68,185);
    const ax=x-.726,az=z+.456;
    const warm=s.finish<0?q:1-ramp(.342,.789,s.age-s.finish);
    let girl;
    if(camera.inView(ax,y+1,az,1.36)){
        girl=showActor(r,"man",ax,heightAt(ax,az),az,1.997-.619*near,dt,
            {action:near>.23?"hold":q>.021?"hand":"idle",
                phase:near>.23?near*.095:warm*.42+.028,once:q>.016,
                close:!r.low,tilt:-.441*(1-q)+.115*q,eyes:-.09,up:.62*(1-q),joy:near*.744,flour:near});
    }
    let bag=sack;
    if(girl&&near>.075){
        const carried=product(parcel(girl),trs(0,-.044,.084,0,.683,-.08));
        const pickup=ramp(.075,.58,near);
        bag=trs(lerp(sack[12],carried[12],pickup),lerp(sack[13],carried[13],pickup)+.081*sin(pickup*Math.PI),
              lerp(sack[14],carried[14],pickup),.37+.23*pickup,lerp(1.112,.677,pickup),-.067*pickup);
    }
    r.prop("Sack",bag);
    kitten(r,x+.506,heightAt(x+.506,z+.536),z+.536,-2.088,0,near,.984);
    if(s.finish>=0){
        const k=clamp((s.age-s.finish)/.93);
        if(k<1&&!book.calm)for(let i=0;i<8;i++){
            const f=2.114*i;
            r.prop("Petal",trs(x+.59*k*sin(f),y+.876+.48*k*(1.544-k)+k*.149*(i%4),
                z+.317*cos(f),f,.65*(1-k),k*3.67,1.256*i));
        }
    }
}
routes.mill={
    enter(s){Object.assign(s,{pull:0,lag:0,tick:0,finish:-1});cue("dawn","mill",.31)},
    frame:millFrame,
    html(s){
        return hudTitle("杏溪磨坊",meter((book.flour?"4":"0")+" 份","dough"))+
          (book.flour?"":tapPoint("rope","↓","",'point-start',"拉下面粉袋"))+
          promptTray(book.flour?"这袋新面粉，正好能揉四个面团":"拉下面粉袋，也可以按住绳结"+progressStrip(s.pull),
            book.flour?nextJob():keyButton("haul","按住放绳","bag","small"));
    },
    hud(s){
        if(!s.hook)return;
        positionTag('rope',{x:s.hook.x+48,y:s.hook.y,depth:s.hook.depth},!book.flour);
        strip(s.pull);
        if(input&&input.rope&&gameTime-input.at>.218&&input.travel<19){
            downSack(input.base+(gameTime-input.at-.159)*.93);
        }
    },
    down(p){
        if(book.flour||p.button==="leave")return;
        if(!p.button||p.button==="rope"||p.button==="haul"){p.rope=true;p.base=stage.pull}
    },
    move(p){if(p.rope)downSack(p.base+(p.y-p.oy)/stage.length)},
    up(p){
        if(!p.rope)return;
        p.handled=true;
        if(p.travel<16)downSack(p.base+.354);
    },
    action(id){
        if(workshopButton(id))return;
        if(id==="rope"||id==="haul")downSack(stage.pull+.354);
    }
};

// Apricots fall under gravity, bounce on the grass and remain pickable.
// A fast catch is a keepsake. Missing one never reduces the day's supply.
function orchardFirst(i){
    const v=orchard[i];
    setStage("orchard",{which:i,x:v[0],z:v[1],scale:v[2]});
}
function orchardSide(s,index){
    return !!(book.fruit&(1<<(s.which*2+index)));
}
function gathered(s){return orchardSide(s,0)&&orchardSide(s,1)}
function treeShake(sign=1){
    const s=stage;
    if(s.fell||gathered(s))return;
    s.bend=.154*sign;
    s.fell=true;
    s.start=s.age;
    book.fallen|=1<<s.which;
    playCue("flutter",1.09);playCue("shaker",.761);haptic("medium");
    remember();touchUp();
}
function basketTo(p){
    const s=stage;
    if(!s.basketPos)return;
    s.seek=clamp((p.x-s.basketPos.x)/s.ppm,-1.21,1.21);
}
function pluck(s,k,air){
    if(orchardSide(s,k)||!s.fell)return;
    book.fruit|=1<<(s.which*2+k);
    if(air){book.smile++;note("apricot")}
    s.bounce=.126;
    playCue(air?"catch":"plump",1.167,.93+.074*k);
    scatterAt(s.marks[k],air);haptic();
    if(gathered(s)){
        s.ready=s.age;
        playCue("tinkle",.887,1.132);
        village.cat.joy=1.;
    }
    remember();touchUp();
}
function appleMotion(s,k,elapsed){
    const side=k?1:-1;
    const h=k?2.086:2.207,q=max(0,elapsed);
    const height=h*s.scale;
    const flight=sqrt((height-.14)/3.56);
    const t=q-flight;
    let y=height-3.56*q*q;
    if(t>=0){
        const bounce=t<.527?t:t<.786?t-.527:0;
        y=.14+bounce*((t<.527?1.875:.92)-3.56*bounce);
    }
    return {x:side*(.738+.129*clamp(q)+.073*ramp(0,.91,t)),y,z:1.847-.545*clamp(q*1.338)};
}
function gardenFall(r,t,dt,s){
    const y=heightAt(s.x,s.z);
    const area=centreScreen(58,view.land?61:111,.501,.493);
    const size=min(area.width/3.436,(area.height+28)/3.195);
    frameAt(s.x,y+1.335,s.z+.876,0,.193,6.08,size,area);
    country(r,t,{x:s.x,y,z:s.z},false);
    const elapsed=s.fell?s.age-s.start:0;
    const done=gathered(s),force=book.calm?.28:1;
    const rot=s.fell?s.bend*force*sin(elapsed*17.17)*Math.exp(-2.845*elapsed):.009*sin(t*2.35);
    const tree=product(trs(s.x,y,s.z,0,1,0,rot),trs(0,0,0,s.which*.556,s.scale));
    r.gl.disable(r.gl.CULL_FACE);
    r.prop('Apricot',tree);
    r.gl.enable(r.gl.CULL_FACE);
    const prev=s.marks;
    s.marks=[];s.rested=0;
    s.trunk=camera.project(s.x,y+1.377,s.z+.524);
    s.cursor=lerp(s.cursor,s.seek,follow(18,dt));
    const bx=s.x+s.cursor,bz=s.z+1.381,by=heightAt(bx,bz)+.048;
    s.basketPos=camera.project(s.x,by+.196,bz);
    s.ppm=camera.project(s.x+1,by+.196,bz).x-s.basketPos.x;
    s.bounce=lerp(s.bounce,0,follow(9.61,dt));
    const dip=.129*min(1,s.bounce/.126),lug=trs(bx,by+dip,bz,-.076,1.624,0,(s.cursor-s.seek)*.118);
    s.basket=projectM(lug,0,.171,0);
    r.disc(trs(bx,by-.03,bz,0,.608),[.109,.161,.08,.648]);
    r.prop("Basket",lug);
    const gazeX=.668;
    const girlX=s.x-gazeX,girlZ=s.z+.392;
    const phase=s.fell?clamp((elapsed+.241)/1.362):0;
    showActor(r,"man",girlX,heightAt(girlX,girlZ),girlZ,1.953-1.746*ramp(.12,.697,elapsed),dt,{
        action:done?"cheer":!s.fell?"idle":phase<1?"shake":"listen",joy:done?.71:.086,
        phase:done?clamp((s.age-s.ready)/1.33):phase<1?phase:.582+.051*sin(t*2),once:true,
        tilt:s.fell?lerp(-.228,.39,ramp(.23,.961,elapsed)):-.287,
        eyes:.8,up:s.fell?-.46:.61
    });
    kitten(r,s.x+.846,heightAt(s.x+.846,s.z+.259),s.z+.259,-.923,0,done?.744:0,.959);
    for(let k=0;k<2;k++){
        const age=elapsed-.277-k*.929;
        if(orchardSide(s,k)){
            r.prop("Apricotgold",product(lug,trs(k?.09:-.066,.148,.06-.1*k,k*2.671,1.1)));
            continue;
        }
        const fruit=appleMotion(s,k,age);
        const floating=age<0;
        const x=s.x+fruit.x-(floating?fruit.y*sin(rot):0),z=s.z+fruit.z;
        const ground=heightAt(x,z),h=ground+fruit.y;
        s.marks[k]=camera.project(x,h,z);
        const close=abs(x-bx)<.423;
        if(age>=0&&fruit.y<.414&&close&&s.fell){
            const clean=age<.786&&s.start>=0;
            pluck(s,k,clean);continue;
        }
        if(age>1.482&&s.fell)s.rested++;
        r.disc(trs(x,ground+.016,z,0,.307),[.13,.081,.037,.548-.121*fruit.y]);
        r.prop("Apricotgold",trs(x,h,z,floating?.17*(k-.8):.213+2.89*min(age,1.4),1.752,floating?-.128:.376*sin(7.21*min(1.483,age)),.414*k));
        if(s.fell&&age>.71&&age<.818&&prev[k]&&!s.boing[k]){
            s.boing[k]=true;playCue("drop",.476);
        }
    }
    if(s.rested&&!s.dropped&&!done){s.dropped=true;touchUp()}
    if(!book.calm&&s.fell&&elapsed<1.652&&s.start>=0){
        for(let i=0;i<(r.low?4:9);i++){
            const w=i*3.38;
            const h=y+2.404+.082*i-1.392*elapsed;
            r.prop("Sorrel",trs(s.x+(1.165+.263*elapsed)*sin(w+.378*elapsed),
                h,s.z+.779+.495*cos(w+.421*elapsed),w+2.81*elapsed,.816+.098*i,.383*sin(w+t*5)));
        }
    }
}


routes.orchard={
    enter(s){
        const fallen=!!(book.fallen&(1<<s.which));
        Object.assign(s,{cursor:0,bounce:0,marks:[],fell:fallen,seek:0,bend:0,ready:0,start:fallen?-6.:0,dropped:fallen,boing:[]});
        cue("dawn","harbor",.383);
    },
    frame:gardenFall,
    html(s){
        const done=gathered(s),enough=book.fruit===63;
        let tip=done?(enough?"六颗杏子齐了，麦粒也闻到香了":"收好这两颗，再去下一棵树"):"左右摇树，接住树上的金杏";
        if(s.fell&&!done)tip=s.dropped?"点草地上的杏子，也能收进篮子":"拖着篮子去接，落地也不要紧";
        let controls=done?nextJob(!enough?"去下一棵树":""):!s.fell?action("shake","摇一摇","fruit"):
             s.dropped?keyButton("scoop","拾起落果","bag","small"):'';
        return hudTitle("向阳杏林",meter(count(book.fruit)+" / 6","fruit"))+
             (!s.fell?tapPoint("trunk","摇","","point-start","摇树"):"")+
             promptTray(tip,controls);
    },
    hud(s){if(s.trunk)positionTag("trunk",s.trunk,!s.fell)},
    down(p){
        if(p.button&&p.button!=="trunk")return;
        p.ready=stage.fell;
        p.touchTree=true;
    },
    move(p){
        if(!p.touchTree)return;
        if(!stage.fell&&abs(p.x-p.ox)>24)treeShake(p.x>p.ox?-1:1);
        else if(stage.fell&&p.travel>8)basketTo(p);
    },
    up(p){
        if(!p.touchTree)return;
        p.handled=true;
        const s=stage;
        if(!s.fell)treeShake();
        else if(p.travel<20&&p.ready){
            basketTo(p);
            const k=hitProjected(s.marks,p,max(37,s.ppm*.421));
            if(k>=0&&s.age-s.start>.863+k*.929)pluck(s,k,false);
        }
    },
    action(id){
        if(workshopButton(id))return;
        if(id==="trunk"||id==="shake")treeShake();
        else if(id==="scoop")for(let i=0;i<2;i++){
            if(!orchardSide(stage,i)&&stage.age-stage.start>=.875+i*.929){pluck(stage,i,false);break}
        }
    }
};
