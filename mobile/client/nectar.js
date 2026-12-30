// Bell Harbor's second currency is embroidery. Four indivisible requests
// share one daily jar. A spoon is spent only when its pastry actually sells.
const nectarOrders=(day=book.day)=>atlas.nectar.orders[mod(day-1,atlas.nectar.orders.length)];
function embroidery(day,chosen){
    const list=nectarOrders(day);
    let cost=0,value=0;
    for(let i=0;i<4;i++)if(chosen&(1<<i)){
        cost+=list[i][0];value+=list[i][1];
    }
    return {chosen,cost,value};
}
function flowerPlan(day,n,limit,served=0,poured=0){
    let answer={chosen:0,cost:0,value:-1};
    for(let i=0;i<1<<n;i++){
        if((i&((1<<served)-1))!==poured)continue;
        const p=embroidery(day,i);
        if(p.cost<=limit&&(p.value>answer.value||p.value===answer.value&&p.cost<answer.cost))answer=p;
    }
    return answer;
}
function canGlaze(order){
    return book.home&&book.day>1&&book.phase===3&&order===count(book.sold)&&order<book.tray.length&&
        !(book.poured&(1<<order))&&embroidery(book.day,book.poured|(1<<order)).cost<=book.honey;
}
function validEmbroidery(d,integer){
    if(!integer(d.nightHoney,0,14)||(d.nightHoney&&d.phase!==4)||(d.nightHoney&1)||(d.bloom&1))return false;
    if(!integer(d.honey,0,3)||!integer(d.rosettes,0,10000000)||!integer(d.poured,0,(1<<count(d.sold))-1))return false;
    // Skill rewards can be earned before the first flower order.
    const flowers=d.rosettes-(d.plan?d.plan.golden+(d.plan.twins===3?1:0)+(d.plan.matched?1:0):0);
    if(!d.home&&(d.nightHoney||flowers||d.honey||d.bloom))return false;
    if(d.honey!==count(d.bloom)||d.day===1&&(d.honey||flowers))return false;
    const drawn=embroidery(d.day,d.poured);
    if(drawn.cost>d.honey||drawn.value>flowers||flowers>max(0,d.day-2)*6+drawn.value)return false;
    return d.outfit.length===3&&d.outfit.every(k=>integer(k,0,4)&&atlas.nectar.cost[k]<=d.rosettes);
}
function planEmbroidery(from,diaryTab=2){
    const next=book.phase===4&&(book.day===1||!book.honey);
    const day=book.day+(next?1:0);
    const stock=next?count(book.nightHoney):book.honey;
    const n=next||!book.phase?4:book.tray.length;
    const done=next?0:count(book.sold),actual=next?0:book.poured;
    setStage("blossoms",{from,diaryTab,day,n,done,actual,stock,next,chosen:actual,station:stage.station});
}
function counterCustomer(day,i){return actorName[guests[mod(day-1+i,guests.length)]]}
function embroiderPanel(s){
    const {n,day,done,chosen,stock,actual}=s;
    const closed=done===n;
    const pic=embroidery(day,chosen),trial=flowerPlan(day,n,stock);
    const cards=nectarOrders(day).slice(0,n).map(([cost,value],i)=>{
        const taker=counterCustomer(day,i),picked=chosen&(1<<i);
        const settled=i<done&&!closed;
        return keyButton("flower-"+i,'<span>'+taker+'</span><b>'+cost+' 勺</b>'+icon("go")+
             '<b>'+value+' 朵</b><span>'+(picked?settled?"已送":"留蜜":settled?"已过":"不送")+'</span>',"",
             "embroidery-row"+(picked?" picked":""),settled?"disabled":"");
    }).join("");
    const stats='<div class="materials"><div>'+icon("fruit")+'花蜜 '+pic.cost+' / '+stock+' 勺</div>'+
        '<div>'+icon("seed")+'可换 '+pic.value+' 朵</div></div>';
    const outcome=closed?"实际收到 "+embroidery(day,actual).value+" 朵。今天最多能收到 "+trial.value+" 朵。":
        done?"已送出的花蜜会留在单子上。其余都可以试摆。":"点选要留蜜的人，把勺数加起来。";
    const trialText=pic.cost>stock?"还缺 "+(pic.cost-stock)+" 勺蜜。换几个人试试？":
        stock&&pic.value===trial.value?"这份单子把绣花拿满了！":stock?"每人只收一份，不能把两勺的约定拆开。":"小院里的雏菊、虞美人和紫穗花每天各引来一勺蜜。";
    const line=s.solve?'<div class="formula"><h3>哪几份可以一起送？</h3><p>'+
        (trial.chosen?nectarOrders(day).map((a,i)=>trial.chosen&(1<<i)?counterCustomer(day,i):"").filter(Boolean).join("、")+
        "，用 "+trial.cost+" 勺换 "+trial.value+" 朵。":"先去小院收蜜吧。")+'</p>'+
        '<p>这就是 0-1 背包问题。每人选送或不送，每一勺留给谁都会改变剩下的选择。这里共 '+(1<<n)+' 种送法。先划掉超出存量的，剩下的挑绣花最多的。</p></div>':"";
    return pageShell("花样单",meter(book.rosettes+" 朵","seed"),
        '<h3>'+fair(day)[0]+(s.next?" · 明早":"")+'　'+n+' 位客人</h3><p class="note-p">'+outcome+'</p>'+stats+cards+
        '<p class="note-p">'+trialText+' 这里只是试摆，开店时亲手淋蜜才算送出。</p>'+
        linkRow("solve",s.solve?"收起推算":"外婆怎么挑？","一份花蜜不能送给两人","book")+line+
        (book.home?linkRow("outfit","给店铺换装","每一朵绣花都能一直留着","home"):"")+
        '<p class="note-p">只烤三只派，第四位客人就不来了。售罄后收的蜜留给明早，今天剩下的蜜由外婆带去煮茶。</p>');
}
function blossomsReturn(s){
    if(s.from==="shop")setStage("shop",{ended:book.phase===4});
    else{diary(s.diaryTab);stage.station=s.station||"town"}
}
routes.blossoms={
    html:embroiderPanel,still:true,frame(){},hud:layPage,
    action(id){
        const s=stage;
        if(id==="leave"){blossomsReturn(s);return}
        if(id==="outfit"){setStage("weave",{list:s});return}
        if(id==="solve")s.solve=!s.solve;
        else if(id.startsWith("flower-")){
            const n=Number(id.slice(7));
            if(n>=s.n||n<s.done&&s.done!==s.n)return;
            s.chosen^=1<<n;
        }else return;
        playCue("pencil",.59);redrawPage(s);
    }
};
function honeyBoard(s){
    if(!book.honey||s.tx>=0)return "";
    const [n,v]=nectarOrders()[s.sale];
    const available=book.honey-embroidery(book.day,book.poured).cost;
    return keyButton("list","余 "+available+" 勺","book","small")+
        (canGlaze(s.sale)?action("glaze","淋 "+n+" 勺换 "+v+" 朵","seed","gold"):"");
}


// Rasterise the actual top surface of the two pastries once. A raised
// strand then follows the baked lattice and the curve of the sweet roll.
// The same 3D strand travels from the worktop into the visitor's hands.
const crustFields=[];
const mouldRadius=k=>k?.074:.096;
function crustField(k){
    const mesh=decodeModel(goodsMesh[k],62),p=new Float32Array(mesh.data);
    const n=48,radius=mouldRadius(k)*1.12,field=new Float32Array((n+1)*(n+1));
    const idx=mesh.idx;
    const pixel=x=>(x/radius+1)*n*.5;
    field.fill(k?.065:.057);
    for(let i=0;i<idx.length;i+=3){
        const a=idx[i]*(mesh.stride/4),b=idx[i+1]*(mesh.stride/4),c=idx[i+2]*(mesh.stride/4);
        const x0=pixel(p[a]),z0=pixel(p[a+2]),x1=pixel(p[b]),z1=pixel(p[b+2]);
        const x2=pixel(p[c]),z2=pixel(p[c+2]);
        const det=(x1-x0)*(z2-z0)-(x2-x0)*(z1-z0);
        if(abs(det)<.00001)continue;
        const lo=max(0,ceil(min(x0,x1,x2))),hi=min(n,floor(max(x0,x1,x2)));
        const top=max(0,ceil(min(z0,z1,z2))),bottom=min(n,floor(max(z0,z1,z2)));
        for(let z=top;z<=bottom;z++)for(let x=lo;x<=hi;x++){
            const u=((x-x0)*(z2-z0)-(x2-x0)*(z-z0))/det;
            const v=((x1-x0)*(z-z0)-(x-x0)*(z1-z0))/det;
            if(min(u,v,1-u-v)<-.00001)continue;
            const j=z*(n+1)+x;
            field[j]=max(field[j],p[a+1]*(1-u-v)+u*p[b+1]+v*p[c+1]);
        }
    }
    const smooth=field.slice();
    for(let z=1;z<n;z++)for(let x=1;x<n;x++){
        const j=z*(n+1)+x;
        let peak=0,sum=0;
        for(let dz=-1;dz<=1;dz++)for(let dx=-1;dx<=1;dx++){
            const h=field[j+dz*(n+1)+dx];peak=max(peak,h);sum+=h;
        }
        smooth[j]=lerp(sum/9,peak,.574);
    }
    return function(x,z){
        const u=clamp(pixel(x),0,n-.001),v=clamp(pixel(z),0,n-.001);
        const i=floor(u),j=floor(v),a=i+j*(n+1),b=a+n+1;
        return lerp(lerp(smooth[a],smooth[a+1],u-i),lerp(smooth[b],smooth[b+1],u-i),v-j)+.00342;
    };
}
function pastryHeight(k,x,z){
    if(!crustFields[k])crustFields[k]=crustField(k);
    return crustFields[k](x,z);
}
function shine(r,line,m,j){
    if(line.length<2)return;
    const name="drizzle"+j,sides=7,gl=r.gl;
    let model=r.cache[name];
    if(!model){
        const data=new ArrayBuffer(160*sides*20);
        const idx=new Uint16Array(6*sides*159);
        for(let a=0;a<159;a++)for(let b=0;b<sides;b++){
            const k=a*sides+b,d=a*sides+(b+1)%sides;
            idx.set([k,d,k+sides,k+sides,d,d+sides],k*6);
        }
        model=r.uploadModel(name,{data,idx,body:idx.length,stride:20});
        model.words=new Float32Array(data);model.bytes=new Uint8Array(data);
    }
    if(model.source!==line||model.size!==line.length){
        const bytes=model.bytes,raw=model.words;
        for(let i=0;i<line.length;i++){
            const q=line[i],a=line[max(0,i-1)],b=line[min(line.length-1,i+1)];
            const dx=b[0]-a[0],dz=b[2]-a[2],len=max(.000001,hypot(dx,dz));
            const width=(i===0||i===line.length-1?.00136:.00408)*(1+.087*sin(i*.426));
            for(let v=0;v<sides;v++){
                const side=cos(v*TAU/sides),nx=side*dz/len,ny=sin(v*TAU/sides),nz=-side*dx/len;
                const f=5*(i*sides+v),l=f*4;
                raw[f]=q[0]+nx*width;raw[f+1]=q[1]+ny*width;raw[f+2]=q[2]+nz*width;
                bytes[l+12]=round(127*nx);bytes[l+13]=round(127*ny);bytes[l+14]=round(127*nz);
                bytes[l+16]=255;bytes[l+17]=v===2?238:139;bytes[l+18]=v===2?127:16;
            }
        }
        gl.bindBuffer(gl.ARRAY_BUFFER,model.verts);
        gl.bufferSubData(gl.ARRAY_BUFFER,0,bytes.subarray(0,line.length*sides*20));
        model.source=line;model.size=line.length;model.count=6*sides*(line.length-1);
    }
    gl.disable(gl.CULL_FACE);r.prop(name,m);gl.enable(gl.CULL_FACE);
}
function gild(r,traces,m,k,finished){
    for(let j=0;j<traces.length;j++)shine(r,traces[j],m,j);
    if(finished)r.prop("Gilded",product(m,trs(.031,pastryHeight(k,.032,.003)+.009,0,.162,.514)));
}
function addDrop(s,x,z){
    const row=s.trace,r=mouldRadius(s.k),scale=r/max(1,hypot(x,z));
    x*=scale;z*=scale;
    const a=row[row.length-1];
    const length=a?hypot(x-a[0],z-a[2]):0;
    if(a&&length<.0026)return;
    const n=max(1,ceil(length/.0059));
    s.length+=length;
    for(let j=1;j<=n&&row.length<159;j++){
        const u=a?lerp(a[0],x,j/n):x,v=a?lerp(a[2],z,j/n):z;
        row.push([u,pastryHeight(s.k,u,v)+s.traces.length*.0013,v]);
    }
    if(row.length>=159)finishTrace(s);
}
function finishTrace(s){
    if(!s.trace)return;
    s.traces.push(s.trace);s.trace=null;s.drawAt=0;s.completed=s.age;
    haptic();playCue("tinkle",.681,1.07+.09*s.traces.length);touchUp();
}
function startTrace(s,auto){
    if(s.trace||s.traces.length>=s.need)return;
    s.length=0;s.auto=auto;s.drawAt=s.age;s.sample=0;s.trace=[];
    playCue("drop",.8,1.047);touchUp();
}
function traceShape(s){
    const n=min(102,floor((s.age-s.drawAt)*(book.calm?583:93)));
    const j=s.traces.length;
    while(s.trace&&s.sample<=n){
        const q=s.sample++/102,a=TAU*q;
        const scale=1.-j*.272;
        if(s.pattern===0){
            const c=sin(a),h=.8125*cos(a)-.3125*cos(2*a)-.125*cos(3*a)-.0625*cos(4*a);
            addDrop(s,c*c*c*.886*scale,-(h+.124)*.86*scale);
        }else{
            const r=s.pattern===1?(.612+.275*cos(5.*a))*scale:.091+.819*q;
            const theta=s.pattern===1?a:a*(1.787-.293*(s.need-1))+TAU*j/s.need;
            addDrop(s,sin(theta)*r,-cos(theta)*r);
        }
    }
    if(n===102)finishTrace(s);
}
const cookieBase=prepY+.038;
function mapFinger(s,p){
    const r=mouldRadius(s.k);
    let y=cookieBase+(s.k?.126:.101),q;
    for(let i=0;i<3;i++){
        q=camera.ray(p.x,p.y,y);
        if(!q)return null;
        y=cookieBase+pastryHeight(s.k,q.x,q.z);
    }
    return [q.x/r,q.z/r];
}
function drawGlaze(r,t,dt,s){
    const k=s.k,done=s.traces.length===s.need;
    const c=centreScreen(88,view.land?65:157,.5,.463);
    if(view.land){
        c.width*=.6;c.x=view.left+c.width*.554;c.y=lerp(view.top,view.h-view.bottom,.594);
        c.height=(view.h-view.top-view.bottom)*.781;
    }
    const scale=min(c.width/.422,c.height/.324);
    clothScene(r,t,0,0,1.034,1.126,.0,scale,c,.214);
    darken(r,0,prepY,0,.151);
    r.prop("Plate",trs(0,prepY+.005,0,.121,1.087));
    const tray=trs(0,cookieBase,0);
    treat(r,k,tray,book.trim[s.slot]);
    if(s.trace&&s.auto)traceShape(s);
    const jar=trs(-.169,prepY+.004,-.151,.317,.922);
    darken(r,-.169,prepY,-.151,.064);
    r.prop("Honeyjar",jar);
    const remaining=(s.need-s.traces.length)/s.need;
    r.prop("RawHoney",product(jar,trs(0,.014+.093*remaining,0)));
    const tip=s.trace&&s.trace[s.trace.length-1];
    const spent=clamp((s.age-s.completed)*1.83);
    const atRest=[-.139,prepY+.146+.009*sin(t*2.011),-.125];
    if(tip){
        s.origin=[tip[0],cookieBase+tip[1]+.123,tip[2]];
    }else{
        s.origin=s.origin?s.origin.map((v,i)=>lerp(v,atRest[i],follow(9.61,dt))):atRest;
    }
    const wrist=trs(...s.origin,-1.143,.962,.425,.061+.214*sin(t*3.712));
    const hand=product(wrist,trs(0,.012,-.137));
    if(tip)pourStream(r,"gold",point(hand,0,-.026,.143),point(tray,...tip),.00374,[255,148,17],.2);
    r.prop("Dipper",hand);
    if(!done&&!tip)r.prop("Glazedrop",product(hand,trs(.001,-.035,.145,0,.665,0,0,.737+.36*sin(4.118*t))));
    gild(r,s.traces,tray,k,done&&spent>.174);
    if(s.trace)shine(r,s.trace,tray,s.traces.length);
    s.centre=projectM(tray,0,pastryHeight(s.k,0,0),0);
    s.radius=scale*mouldRadius(k);
}
function giveHoney(s){
    if(s.traces.length!==s.need||!canGlaze(count(book.sold)))return;
    setStage("shop",{delivery:{slot:s.slot,traces:s.traces}});
}
function glazePanel(s){
    const complete=s.traces.length===s.need;
    const status=complete?"淋好啦！递到手里才扣蜜":s.trace?"顺着杏子的香气，画个花样":
          s.traces.length?"还差 "+(s.need-s.traces.length)+" 勺，再画一笔或点「淋一勺」":"手指在"+goods[s.k]+"上画，或点「淋一勺」";
    const tool=complete?action("pass","送给"+actorName[s.who],"heart","gold"):
        keyButton("pour-gold","淋一勺","fruit","primary gold",s.trace?"disabled":"");
    return hudTitle("蜜糖小画",meter("已淋 "+s.traces.length+" / "+s.need+" 勺","fruit"))+
        '<div class="honey-tools">'+(!complete?tabRow(["爱心","杏花","漩涡"],s.pattern,"pattern-"):"")+
        promptTray(status,roundButton("clean","again","从头画")+tool)+'</div>';
}
routes.glaze={
    enter(s){
        Object.assign(s,{pattern:0,trace:null,traces:[],completed:-9,k:book.tray[s.slot],need:nectarOrders()[count(book.sold)][0]});
    },
    html:glazePanel,frame:drawGlaze,
    down(p){
        const s=stage;
        if(p.button||s.trace||s.traces.length===s.need)return;
        const a=mapFinger(s,p);
        if(!a||hypot(...a)>1.525)return;
        p.drawing=true;startTrace(s,false);addDrop(s,...a);
    },
    move(p){
        const s=stage;
        if(!p.drawing||!s.trace||s.auto)return;
        const q=mapFinger(s,p);
        if(q)addDrop(s,...q);
    },
    up(p){
        const s=stage;
        if(!p.drawing||!s.trace||s.auto)return;
        if(s.length>.062)finishTrace(s);
        else{s.trace=null;startTrace(s,true)}
    },
    cancel(p){if(p.drawing){stage.trace=null;touchUp()}},
    action(id){
        const s=stage;
        if(id==="leave"){setStage("shop");return}
        if(id==="clean"){s.traces=[];s.trace=null;touchUp();return}
        if(id==="pass"){giveHoney(s);return}
        if(id==="pour-gold"){startTrace(s,true);return}
        if(id.startsWith("pattern-")&&!s.trace){s.pattern=Number(id.slice(8));touchUp()}
    }
};


const paintChips=["df5138","fb9ea6","4cabc8","f6bf38","444772"];
const paintCanvas=paintChips.map((v,j)=>j===0?STYLE:color(v).concat(5));
const paintLetters=[[1,1,1,1],[1.08,.773,1.09,1],[.741,1.12,1.57,1],[1.14,.979,.457,1],[.893,.909,1.68,1]];
const paintCharm=[STYLE,[1.073,.816,1.147,0],[.556,1.03,1.629,0],[1.081,1.063,.507,0],[.659,.749,1.501,0]];
function weavePanel(s){
    const sel=s.candidate[s.part],price=atlas.nectar.cost[s.highlight],ok=book.rosettes>=price;
    const name=atlas.nectar.fabric[s.highlight],missing=price-book.rosettes;
    const info=ok?name+" · 可反复换色":name+" · 还要 "+missing+" 朵";
    const cells=paintChips.map((v,i)=>keyButton("paint-"+i,'<i style="background:#'+v+'"></i>'+
        (atlas.nectar.cost[i]<=book.rosettes?"":'<b>'+atlas.nectar.cost[i]+'</b>'),"",
        "chip"+(sel===i?" selected":""),'aria-label="'+atlas.nectar.fabric[i]+'"')).join("");
    return hudTitle("风铃裁缝铺",meter(book.rosettes+" 朵","seed"))+
        '<div class="honey-tools tailoring">'+tabRow(["条纹篷","招牌字","金风铃"],s.part,"thread-")+
        '<div class="swatches">'+cells+'</div>'+
        promptTray(info,action("finish","挂上去","yes","gold"))+'</div>';
}
function returnToList(s){
    const target=s.list;
    setStage("blossoms",target);
    stage.seq=s.seq+1;
}
routes.weave={
    enter(s){
        s.candidate=book.outfit.slice();s.part=0;s.highlight=s.candidate[0];s.yaw=.207;
        s.angle=0;s.close=0;
    },
    html:weavePanel,
    frame(r,t,dt,s){
        const slot=centreScreen(71,view.land?45:229,.5,.415);
        if(view.land){slot.width*=.584;slot.x=view.left+slot.width*.544;slot.height*=1.391}
        const q=s.close=lerp(s.close,s.part===2?1:0,book.calm?1:follow(5.391,dt));
        const scale=lerp(min(slot.width/6.034,slot.height/4.821),min(slot.width/1.961,slot.height/1.796),q);
        frameAt(lerp(windowX,chimeX,q),lerp(2.117,2.393,q),lerp(windowZ+.747,chimeZ,q),
            .159+.586*q+s.angle,.089-.211*q,lerp(9.137,3.741,q),scale,slot);
        country(r,t,null,true,.145);
        bakery(r,t,1,.154*sin(t*2.149),true,false,true);
        shopShutters(r,1,0);
        if(q<.78){
            showActor(r,"man",windowX-.506,0,windowZ+1.962,.692,dt,{action:"cheer",joy:.835,tilt:-.319});
            kitten(r,windowX+.247,.018,windowZ+1.85,-.49,.833);
        }
    },
    down(p){if(!p.button)p.turn=stage.angle},
    move(p){if(p.turn!==undefined)stage.angle=clamp(p.turn-(p.x-p.ox)/view.w*1.448,-.579,.504)},
    action(id){
        const s=stage;
        if(id==="leave"){returnToList(s);return}
        if(id==="finish"){
            book.outfit=s.candidate.slice();checkpoint();
            returnToList(s);playCue("tinkle",1.22);toast("外婆把新花样挂上了","wheat");return;
        }
        if(id.startsWith("thread-")){
            s.part=Number(id.slice(7));s.highlight=s.candidate[s.part];s.angle=0;touchUp();
        }
        if(id.startsWith("paint-")){
            const j=s.highlight=Number(id.slice(6));
            if(atlas.nectar.cost[j]<=book.rosettes){s.candidate[s.part]=j;playCue("pencil",.83);haptic()}
            else playCue("tap_shell",.52);
            touchUp();
        }
    }
};
