// A clearing beside the fishing beach. Physical furniture is kept inside
// the plot: the public street and the entire shoreline stay connected.
const plot={x:-10.51,z:7.59,wide:2.718,deep:2.147};
const yardItems=[
    ["海蓝长椅","Seat",3,.835,.291,.892,"heart","坐下来看海。旁边种上花，会有客人来画画。"],
    ["白雏菊","Daisies",1,.283,.267,1.04,"seed","香气会引来蜜蜂。"],
    ["虞美人","Poppies",1,.275,.265,1.02,"seed","鲜红的花，在海上也看得见。"],
    ["紫穗花","Lavender",1,.269,.264,.98,"seed","花开的时候，蝴蝶也来做客。"],
    ["红邮筒","Postbox",3,.351,.394,1.398,"mail","一立起来，阿浦就会把回信塞进来。"],
    ["条纹阳伞","Camp",5,.435,.435,2.54,"sun","腾出一片阴凉。"],
    ["折叠茶桌","Teatable",0,.899,.465,1.026,"home","外婆送的。摆好后，记得邀妈妈喝茶。"],
    ["蜜蜂小屋","Apiary",0,.418,.452,1.154,"fruit","种好三种花，每种每天可收一勺蜜。"]
];
const decorScale=[1,.86,.86,.86,.943,1,1,1];
const plotDefault=[6,1,0,7,2,3,4,5];
function plotDims(k,yaw){
    const spec=yardItems[k];
    return abs(sin(yaw))>.62?[spec[4],spec[3]]:[spec[3],spec[4]];
}
function owns(k){return book.garden.some(s=>s[0]===k)}
function savePlot(){
    NAV.ok=null;
    remember();
}
function plotBlocked(x,z,pad,h){
    if(abs(x-plot.x)>plot.wide+.6||abs(z-plot.z)>plot.deep+.6)return false;
    for(const pc of book.garden){
        const k=pc[0],b=plotDims(k,pc[3]);
        if(abs(x-pc[1])<b[0]+pad&&abs(z-pc[2])<b[1]+pad&&h<yardItems[k][5]-.079)return true;
    }
    return false;
}
function gardenLocations(list){
    list.push(location("yard",plot.x,5.313,plot.x,4.678,1.041,0,1.32));
    for(let j=0;j<book.garden.length;j++){
        const [key,x,z,w]=book.garden[j];
        const action=({0:"chair",4:"post",6:"coffee",7:"bees"})[key];
        if(!action)continue;
        let tx=x,tz=z;
        for(const angle of [w,w+Math.PI,w+TAU*.25,w-TAU*.25]){
            tx=x+sin(angle)*1.266;tz=z+cos(angle)*1.266;
            if(validFoot(tx,tz,.263))break;
        }
        list.push(location(action,x,z,tx,tz,yardItems[key][5],j,1.81));
    }
}
function gardenItem(r,k,x,z,w,dy=0,scale=1){
    const base=at(x,z,w,decorScale[k]*scale,dy);
    const tiny=stage.key==="town"&&(r.low||dist2eye(x,z)>7.35);
    const suffix=tiny?"Tiny":"";
    r.prop(yardItems[k][1]+suffix,base);
    if(k===6&&stage.key!=="tea"){
        r.prop("Apricottea"+suffix,product(base,trs(.149,.782,.201,-2.83)));
        r.prop("Willowplate"+suffix,product(base,trs(0,.768,.024)));
        r.prop(tiny?"RollTiny":"RollLo",product(base,trs(0,.802,.024,.786,.846)));
    }
    const shade=k===5?1.82:k===6?1.586:k===0?1.528:.751;
    if(dy<.11&&(!tiny||dist2eye(x,z)<9.22))r.disc(product(base,trs(0,.019,0,0,shade,0,0,1,k===0?.57:k===6?1.036:shade)),[.136,.068,.178,k===5?.27:.41]);
}
function renderPlot(r,t,behind){
    const arranging=stage.key==="yard";
    const near=dist2eye(plot.x,plot.z)<14.8;
    if(arranging){
        // Four painted stakes mark the boundary without blocking a finger.
        for(const i of [-1,1])for(const j of [-1,1]){
            const x=plot.x+i*plot.wide,z=plot.z+j*plot.deep;
            r.disc(at(x,z,0,.488,.049),[1,.826,.286,-.993]);
        }
    }
    const box=book.garden;
    for(let i=0;i<box.length;i++){
        const [k,x,z,w]=box[i];
        if(arranging&&i===stage.edit)continue;
        if(!arranging&&!camera.inView(x,.763,z,1.7))continue;
        const guest=(stage.key==="rest"||stage.key==="tea");
        if(guest&&i!==stage.which&&hypot(x-stage.piece[1],z-stage.piece[2])<1.346)continue;
        if(!arranging&&!(guest&&i===stage.which)&&behind(x,z,k===5?1.323:.72,yardItems[k][5]))continue;
        let dy=0;
        if(arranging&&stage.popped===i&&!book.calm)dy=.131*sin(Math.PI*clamp((stage.age-stage.landed)*2.736));
        gardenItem(r,k,x,z,w,dy);
        if(!near||r.low)continue;
        if(k===7&&box.some(row=>row[0]>=1&&row[0]<=3)){
            const flowers=box.filter(row=>row[0]>=1&&row[0]<=3);
            const step=t*.39;
            const bloom=flowers[mod(floor(step),flowers.length)],v=sin(mod(step,1)*Math.PI);
            const flight=trs(lerp(x,bloom[1],v)+.148*cos(t*4),1.296+.134*sin(t*4.281),lerp(z,bloom[2],v)+.164*sin(t*4),t*1.63,2.049);
            r.prop("Bumble",flight);
            for(const sign of [-1,1])r.prop("Beefoil",product(flight,trs(.009*sign,.012,0,0,sign,0,sign*(.34+.79*cos(t*36)),1,1)));
        }
        if(k>0&&k<4&&i<7){
            const angle=t*1.49+i*2,flutter=sin(13.63*t);
            const wing=trs(x+.415*cos(angle),1.194+.173*sin(t*3.639+i),z+.414*sin(angle),-angle,1.027,.15);
            for(const sign of [-1,1])r.prop(sign===1?"ButterL":"ButterR",product(wing,trs(0,0,0,0,1,0,sign*(.24+flutter*.94))));
        }
    }
}
function walletValue(){return book.coins+book.spare}
function debit(amount){
    if(!(amount>=0&&Number.isSafeInteger(amount))||amount>walletValue())return false;
    const fromShore=min(book.spare,amount);
    book.spare-=fromShore;
    book.coins-=amount-fromShore;
    return true;
}
function yard(){
    if(!book.home)return;
    landHere(plot.x,4.738,0);
    remember();
    const select=!owns(6)?6:!owns(7)?7:1;
    setStage("yard",{select});
}
function placementError(s){
    const {x,z,yaw,edit,select:k}=s;
    if(k<0)return "";
    const [w,h]=plotDims(k,yaw);
    if(abs(x-plot.x)+w>plot.wide||abs(z-plot.z)+h>plot.deep)return "挪到四枚金钉之间";
    if(edit===-1){
        if(owns(k)&&k>=6)return "这件只有一份，点它可以移动";
        if(book.garden.length>=16)return "院子满了，先收回一件吧";
        if(walletValue()<yardItems[k][2])return "贝币不够，去潮水边找陶贝";
    }
    for(let i=0;i<book.garden.length;i++){
        if(i===edit)continue;
        const [j,a,b,angle]=book.garden[i];
        const [ww,hh]=plotDims(j,angle);
        if(abs(x-a)<w+ww+.109&&abs(z-b)<h+hh+.109)return "两样东西靠得太近啦";
        if(j===5&&k===5&&hypot(x-a,z-b)<2.98)return "伞边碰在一起啦";
    }
    return "";
}
function chooseDecor(s,k,index=-1){
    s.edit=index;s.select=k;s.yaw=0;
    if(k<0){touchUp();return}
    if(index>=0){
        const pc=book.garden[index];
        s.x=pc[1];s.z=pc[2];s.yaw=pc[3];
    }else{
        if(k>=6&&owns(k)){chooseDecor(s,k,book.garden.findIndex(r=>r[0]===k));return}
        s.x=plot.x;s.z=plot.z;
        const presets=[[0,0],[-1.58,-.98],[1.68,1.16],[-1.554,1.158],[1.483,-1.171],[0,1.16],[0,-1.17],[1.836,0],[-1.792,0]];
        for(const [x,z] of presets){
            s.x=plot.x+x;s.z=plot.z+z;
            if(!placementError(s))break;
        }
    }
    s.reason=placementError(s);
    touchUp();
}
function commitPlacement(s){
    const k=s.select;
    if(k<0)return;
    const warning=placementError(s);
    if(warning){toast(warning,"seed");return}
    let i=s.edit,spent;
    if(i<0){
        const cost=yardItems[k][2];
        spent=min(cost,book.spare);
        if(!debit(cost))return;
        i=book.garden.length;
    }else spent=book.garden[i][4]||0;
    book.garden[i]=[k,+s.x.toFixed(3),+s.z.toFixed(3),s.yaw,spent];
    if(k===4)note("postman");
    if(k>=1&&k<=3&&owns(0)||k===0&&[1,2,3].some(owns))note("painted-bench");
    s.popped=i;s.landed=s.age;
    savePlot();
    scatterAt(camera.project(s.x,.726,s.z),true);
    playCue("plump",1.18);haptic("medium");
    chooseDecor(s,-1);
}
function takeDecor(s){
    if(s.edit===-1)return;
    const pc=book.garden.splice(s.edit,1)[0],shells=pc[4]||0;
    book.spare+=shells;book.coins+=yardItems[pc[0]][2]-shells;
    savePlot();chooseDecor(s,-1);playCue("unhook",.671);
    toast(yardItems[pc[0]][2]?"收回原来的贝币和陶贝":"收进外婆的橱柜","bag");
}


function yardFrame(r,t,dt,s){
    const slot=centreScreen(78,view.land?104:226,.5,.552);
    const ppm=min(slot.width/7.23,slot.height/6.062);
    frameAt(plot.x,.411,plot.z,-.071,.844,13.411,ppm,slot);
    country(r,t,null,true,book.night?1.39:book.phase===4?.697:.168);
    showActor(r,"man",plot.x,0,4.738,.132,dt,{action:s.age-s.landed<.873?"cheer":"idle",
        phase:s.age-s.landed<.873?(s.age-s.landed)/.873:undefined,joy:.261});
    kitten(r,plot.x+.886,.014,4.881,-.561,0,.165);
    s.hits=book.garden.map(([k,x,z])=>camera.project(x,yardItems[k][5]*(k===5?.828:.559),z));
    if(s.select<0)return;
    const {select:k,x,z,yaw}=s;
    const pos=at(x,z,yaw);
    const span=yardItems[k];
    r.disc(product(pos,trs(0,.031,0,0,span[3]*2.68+.36,0,0,1,span[4]*2.86+.372)),
        s.reason?[1,.231,.113,-.931]:[.989,1,.603,-.971]);
    gardenItem(r,k,x,z,yaw,book.calm?.13:.223+.04*sin(t*4.4));
    s.pin=camera.project(x,.853+span[5],z);
}
function yardHtml(s){
    const k=s.select,properties=yardItems[k],has=k>=0;
    const head=hudTitle("海边小院",currency());
    let bottom="";
    if(has){
        const cost=properties[2];
        const hint=s.reason||"点空地或拖动摆放";
        bottom='<header><strong>'+properties[0]+'</strong><small id="plot-advice">'+hint+'</small></header>'+
          '<p>'+(s.edit<0?cost?cost+" 枚 · ":"赠品 · ":"")+properties[7]+'</p>'+
          '<div class="yard-actions">'+roundButton("cancel-piece","close","放回去")+
          roundButton("rotate","again","转九十度")+
          (s.edit===-1?"":keyButton("take","收回","","small"))+
          action("place",s.edit===-1?"放这里":"摆好了","yes","gold")+'</div>';
    }else{
        bottom='<header><strong>外婆的橱柜</strong><small>点院里的物件，能移动或使用</small></header>';
    }
    const start=s.page*4;
    const list=plotDefault.slice(start,start+4).map(n=>{
        const item=yardItems[n];
        return keyButton('decor'+n,'<span>'+item[0]+'</span>'+(!has?'<small>'+(n>=6?owns(n)?"院子里":"赠品":item[2]+" 枚")+'</small>':""),
             item[6],"decoration"+(n===k?" active":""));
    }).join("");
    return head+
        (s.edit!==-1&&[0,4,6,7].indexOf(k)>=0?tapPoint("use-decor",({0:"坐一坐",4:"拆信",6:"喝茶",7:"收蜜"})[k],properties[6],"gold-spot"):"")+
        '<div class="task-fade"></div><div class="yard-panel">'+bottom+
        '<div class="yard-row">'+list+roundButton("more-plants",s.page?"back":"go","换一页","penny")+'</div></div>';
}
function placeAt(p){
    const s=stage,world=groundRay(p.x,p.y);
    if(s.select<0||!world)return;
    const [w,h]=plotDims(s.select,s.yaw);
    s.x=plot.x+clamp(round((world.x-plot.x)*12)/12,-plot.wide+w+.015,plot.wide-w-.015);
    s.z=plot.z+clamp(round((world.z-plot.z)*12)/12,-plot.deep+h+.015,plot.deep-h-.015);
    s.reason=placementError(s);
    setText("plot-advice",s.reason||"点空地或拖动摆放");
}
routes.yard={
    html:yardHtml,frame:yardFrame,
    enter(s){
        s.page=0;s.landed=-10;
        chooseDecor(s,s.select);
        playCue("drawer",.69);
    },
    hud(s){if(s.pin&&s.edit!==-1)positionTag("use-decor",s.pin,true,true)},
    down(p){
        if(p.button)return;
        const s=stage;
        const i=hitProjected(s.hits||[],p,35);
        if(i>=0&&s.edit===-1&&s.select<0){
            chooseDecor(s,book.garden[i][0],i);
            playCue("pop",.66);p.noSlide=true;
        }
        if(s.select<0){toast("从橱柜里选一件吧","home");return}
        p.place=true;
    },
    move(p){if(p.place&&p.travel>8){p.noSlide=false;placeAt(p)}},
    up(p){if(p.place&&!p.noSlide){placeAt(p);playCue("drop",.584)}},
    action(id){
        const s=stage;
        if(id==="leave"){
            stageExit();village.turn=3.273;return;
        }
        if(id==="more-plants"){s.page=1-s.page;touchUp();playCue("slide",.782);return}
        if(id.startsWith("decor")){chooseDecor(s,Number(id.slice(5)));playCue("pop",.693);return}
        if(id==="rotate"){
            s.yaw=mod(s.yaw+Math.PI/2,TAU);playCue("cog1",1.14);
            s.reason=placementError(s);touchUp();return;
        }
        if(id==="take")takeDecor(s);
        if(id==="place")commitPlacement(s);
        if(id==="cancel-piece")chooseDecor(s,-1);
        if(id==="use-decor"&&s.edit>=0)useGarden(s.edit);
    }
};


// A short dynamic stream is shared by the family teapot and the soda taps.
// Position, thickness and the contact point follow the two moving props.
function pourStream(r,name,p0,p1,width,hue,dip=.65,first=0,last=1){
    if(width<=.0001||first>=last)return;
    const gl=r.gl;
    const segments=12,sides=8;
    let stream=r.cache[name];
    if(!stream){
        const data=new ArrayBuffer((segments+1)*sides*20);
        const idx=new Uint16Array(6*sides*segments);
        for(let k=0;k<segments;k++)for(let j=0;j<sides;j++){
            const n=sides*k+j,u=sides*k+(j+1)%sides;
            idx.set([n,u,n+sides,u,u+sides,n+sides],6*n);
        }
        stream=r.uploadModel(name,{data,idx,body:idx.length,stride:20});
        stream.positions=new Float32Array(data);stream.ink=new Uint8Array(data);
    }
    const raw=stream.positions,b=stream.ink;
    const dx=p1[0]-p0[0],dz=p1[2]-p0[2],dy=p1[1]-p0[1];
    const flat=max(.0001,hypot(dx,dz)),ax=dx/flat,az=dz/flat;
    for(let k=0;k<=segments;k++){
        const u=lerp(first,last,k/segments),slope=dy*(1-(1-2*u)*dip),f=hypot(slope,flat);
        const x=p0[0]+dx*u,y=p0[1]+dy*u*(1-(1-u)*dip),z=p0[2]+dz*u+.00288*sin(11.53*u-gameTime*24.71)*u;
        const size=width*(1.-.357*u+.149*sin(16.41*u-gameTime*31.73)*u);
        for(let j=0;j<sides;j++){
            const a=j*TAU/sides,c=sin(a),d=cos(a),i=k*sides+j;
            const nx=d*az+c*ax*slope/f,nz=-d*ax+c*az*slope/f,ny=-c*flat/f;
            raw[5*i]=x+size*nx;
            raw[5*i+1]=y+size*ny;
            raw[5*i+2]=z+size*nz;
            b[20*i+12]=round(127*nx);b[20*i+13]=round(127*ny);b[20*i+14]=round(127*nz);
            b[20*i+16]=min(255,hue[0]+(j===1?63:0));b[20*i+17]=min(255,hue[1]+(j===1?82:0));
            b[20*i+18]=min(255,hue[2]+(j===1?91:0));b[20*i+19]=0;
        }
    }
    gl.bindBuffer(gl.ARRAY_BUFFER,stream.verts);
    gl.bufferSubData(gl.ARRAY_BUFFER,0,b);
    gl.disable(gl.CULL_FACE);
    r.prop(name,trs());
    gl.enable(gl.CULL_FACE);
}
function useGarden(which){
    const piece=book.garden[which];
    if(!piece)return;
    const k=piece[0],from=stage.key;
    if(k===4){mailbag();return}
    if(k===7){
        if(!book.home){toast("等妈妈回家，就可以收蜜了","seed");return}
        if(book.phase===3){toast("先招呼完今天的客人吧","bell");return}
        const next=book.phase===4,jar=next?"nightHoney":"bloom";
        let n=0;
        for(let f=1;f<=3;f++)if(owns(f)&&!(book[jar]&(1<<f))){
            book[jar]|=1<<f;n++;
        }
        if(n){
            if(!next)book.honey=count(book.bloom);
            checkpoint();playCue("tinkle",.96);
            toast("收到 "+n+" 勺花蜜，"+(next?"给明早的点心留着":"开店时淋在点心上吧"),"seed");
        }else toast(book[jar]?"每种花一天一勺，明天再来吧":"在蜂箱旁摆一盆花试试","seed");
        return;
    }
    if(k===6||k===0)setStage(k===6?"tea":"rest",{piece,which,from});
}
function afterGarden(s){
    if(s.from==="yard")setStage("yard",{select:-1});
    else toVillage(true);
}
function teaParts(s){
    const idx=min(3,s.step),row=atlas.tea[idx],n=row.length;
    const timing=clamp(s.time/clips["tea"+idx].duration);
    const u=timing*(n-1),a=floor(u),b=min(a+1,n-1),k=u-a;
    const tr=row[a],to=row[b];
    const m=trs(s.piece[1],heightAt(s.piece[1],s.piece[2]),s.piece[2],s.piece[3]);
    const props=[];
    for(let j=0;j<40;j+=8){
        const q=[];
        slerpFast(q,tr.slice(j,j+7),to.slice(j,j+7),k);
        const scale=lerp(tr[j+7],to[j+7],k)/8192;
        const matrix=nextM();
        quatToMatrix(matrix,q,q[4]/8192,q[5]/8192,q[6]/8192);
        props.push(product(m,product(matrix,trs(0,0,0,0,scale))));
    }
    return {props,m,timing,flow:lerp(tr[40],to[40],k)/4096,
        level:[lerp(tr[41],to[41],k)/8192,lerp(tr[42],to[42],k)/8192]};
}
function teaPerform(r,t,dt,s){
    const {props,m,timing,flow,level}=teaParts(s);
    const sec=s.time,n=min(3,s.step);
    const [key,x,z,yaw]=s.piece,y=heightAt(x,z);
    const slot=centreScreen(66,126,.5,.525);
    const angle=n===0?-.059:n===1?.142:.035;
    const detail=book.calm?0:(n<2?.823*ramp(.1,.911,sec)*(1-ramp(2.84,3.971,sec)):
        n===3?.453*ramp(.133,.823,sec)*(1-ramp(1.446,2.036,sec)):0);
    const scale=min(slot.width/2.343,slot.height/1.981)*(1.+detail);
    frameAt(x,y+.906-.063*detail,z,yaw+angle,.221+.286*detail,3.211-.332*detail,scale,slot);
    country(r,t,{x,y,z},true,book.night?1.44:book.phase===4?.743:.293);
    for(let i=0;i<2;i++){
        const pos=point(m,i?.662:-.641,i?-.052:.011,-.0636);
        const smile=n===2?ramp(.846,1.25,sec)*(1.-ramp(1.549,2.262,sec))*.844+ramp(2.386,2.877,sec)*(1-ramp(3.491,4.073,sec))*.716:
                    n===3?ramp(2.416,2.875,sec)*.76:.12;
        showActor(r,i?"lan":"man",pos[0],pos[1],pos[2],yaw+(i?-1.343:1.341),dt,{
            action:"tea"+n,phase:timing,once:true,snap:true,close:!r.low||!i,
            joy:smile,eyes:(i?-.261:.261),up:-.114,
            mouth:n===3?.632*ramp(1.76+i*.1,2.27+i*.1,sec)*(1-ramp(2.69,3.,sec)):0
        });
        const cup=props[1+i],loaf=props[3+i],d=i?1:-1;
        r.prop("Nestplate",product(m,trs(.237*d,.77947,-.151)));
        r.prop(i?"Seabird":"Bramble",cup);
        if(level[i]>.017){
            const u=point(cup,0,level[i],0);
            r.prop("Steeped",trs(...u,0,.823));
        }
        const which=goodsMesh[s.pastry]+(i?"B":"A");
        if(n<3||sec<2.981+.133*i){
            r.prop("Serving"+which,loaf);
            if(n===3&&sec>1.08)r.prop("Filling"+which,loaf);
        }
    }
    r.prop("Willowplate",product(m,trs(0,.77947,-.019)));
    r.prop("Apricottea",props[0]);
    if(n<=1&&flow>.008){
        const bottom=point(props[2-n],0,level[1-n],0),top=point(props[0],.189,.1395,0);
        pourStream(r,"blackTea",top,bottom,.00973*sqrt(flow),[249,147,61],.663,ramp(2.797,3.083,sec),ramp(1.013,1.211,sec));
    }
    s.touch=projectM(props[n<2?0:1],0,.08,0);
}


const teaLines=["小满，把壶嘴对着我。慢一点儿。","轮到船长给店长倒一杯。",
    "叮——听，像不像第三声风铃？","最大的一半给妈妈。","“我以后每年都会回来吃的。”"];
function serveTea(s,byHand=false){
    if(s.step>=4){afterGarden(s);return}
    if(s.run)return;
    s.run=true;s.manual=byHand;s.last=s.time;
    haptic();playCue(s.step===3?"flaky":"china",.86);touchUp();
}
function teaTime(s,dt){
    if(!s.run)return;
    const was=s.time,step=s.step;
    const limit=clips["tea"+step].duration;
    if(!s.manual)s.time+=dt;
    else s.time=lerp(s.time,max(s.time,s.scrub||0),follow(16,dt));
    const event=[1.099,1.099,1.127,1.266][step];
    if(was<event&&s.time>=event){
        haptic("medium");playCue(step<2?"splash1":step===2?"china":"fluted",step<2?.53:1.2,step<2?1.194:.983);
        if(step===2)playCue("tidebell",.73,1.13);
    }
    if(s.time<limit)return;
    s.step++;s.run=false;s.manual=false;s.scrub=0;
    if(s.step<4)s.time=0;
    else{note("shared-tea");playCue("purr",.735);checkpoint()}
    touchUp();
}
routes.tea={
    enter(s){
        Object.assign(s,{step:0,time:0,run:false,manual:false,scrub:0,
            pastry:book.tray.length?book.tray[book.tray.length-1]:1});
        cue("evening","harbor",.274);
    },
    frame(r,t,dt,s){teaTime(s,dt);teaPerform(r,t,dt,s)},
    html(s){
        const prompt=["拖动茶壶","捧起茶杯","碰一碰","掰开"+goods[s.pastry],"收好茶杯"][s.step];
        return hudTitle("妈妈的下午茶")+
            promptTray(teaLines[s.step],s.run?"":action("serve",prompt,s.step===4?"yes":"heart","gold"));
    },
    move(p){
        if(p.button||stage.step>=4)return;
        if(p.travel>9&&!stage.run){
            p.tea=true;serveTea(stage,true);
        }
        if(p.tea)stage.scrub=clamp(p.travel/(min(view.w,view.h)*.495))*[2.84,2.84,1.45,2.366][stage.step];
    },
    up(p){
        if(p.tea){stage.manual=false;return}
        if(!p.button&&p.travel<16)serveTea(stage);
    },
    cancel(){stage.manual=false},
    action(id){if(id==="serve")serveTea(stage);if(id==="leave")afterGarden(stage)}
};
routes.rest={
    enter(s){s.spin=.314;cue("evening","harbor",.225)},
    frame(r,t,dt,s){
        const [k,x,z,yaw]=s.piece,y=heightAt(x,z),m=trs(x,y,z,yaw);
        const slot=centreScreen(61,91);
        frameAt(x,.697+y,z,yaw+s.spin,.156,3.736,min(slot.width/2.72,slot.height/1.89),slot);
        country(r,t,{x,y,z},true,book.night?1.611:book.phase===4?.961:.183);
        const p=point(m,-.251,-.018,.059),q=point(m,.423,.497,.056);
        showActor(r,"man",...p,yaw,dt,{action:"seated",joy:.388+.394*sin(.833*t),turn:.28,tilt:.143,close:true});
        kitten(r,...q,yaw-.506,0,.549+.377*cos(t),1.);
    },
    move(p){if(!p.button)stage.spin-=(p.x-p.px)*.009},
    html(){return hudTitle("海蓝长椅")+promptTray("左右滑动看看海风吹过的地方",action("leave","起来走走","wind"))},
    action(id){if(id==="leave")afterGarden(stage)}
};
