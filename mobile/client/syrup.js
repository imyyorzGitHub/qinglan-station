// The vessel ticks are decilitres. Each line on the tariff card is
// tenths of a coin per litre. Bills therefore use integer cents. Shadow
// prices use cents per scoop and differences use thousandths of a coin.
const cruises=["水手的欢迎会","酸溜溜的信","花船巡游","新到的蜜桶","露天画展","磨坊的午休","最后一班船"];
const menus=[
    "水手们要办欢迎会。把两罐浓汁分到三种汽水里吧。",
    "船长又寄来一张单子。双柠蜜开价六枚半，换吗？",
    "花船愿意出七枚半。拿一升柠檬蜜和一升清柠，能换一升双柠蜜。",
    "阿穗多带来一勺蜜。就这么调成蜜露，还是拆开双柠蜜？",
    "画展的客人爱甜。蜜露一升卖三枚，用纯蜜反而香？",
    "磨坊大叔想喝蜜露，愿意加两角。要换配方吗？",
    "清柠和蜜露一起涨价了。昨天的账还能照搬吗？"
];
const measures=[[1,1],[1,0],[0,1],[2,1],[1,0],[0,1]];
const recipeLabel=["柠 1 · 蜜 1","柠 1","蜜 1","柠 2 · 蜜 1"];
const bubbles=["ffae18","4dc291","ec771d","ed4141","fcab19","d27217"];
const displayDecimal=v=>String(round(v*10000)/10000);
const volumeTag=n=>displayDecimal(n/10);
const billTag=n=>displayDecimal(n/100);
const pennyTag=n=>displayDecimal(n/1000);
function costOf(q){return [q[0]+q[1]+2*q[3],q[0]+q[2]+q[3]]}
function priceOf(ship,q){
    const rates=atlas.syrup.prices[ship];
    return q.reduce((sum,v,j)=>sum+rates[j]*v,0);
}
function receipts(rows){return rows.reduce((sum,q,i)=>sum+priceOf(i,q),0)}
function ordersFor(ship){
    return {ship,limit:ship?4:3,qty:atlas.syrup.stock[ship].map(x=>x*10),rates:atlas.syrup.prices[ship].map(x=>x*10).concat([0,0])};
}
function recipeOK(ship,q){
    const card=ordersFor(ship);
    return Array.isArray(q)&&q.length===4&&q.every((x,k)=>Number.isInteger(x)&&x>=0&&(k<card.limit||!x))&&
        costOf(q).every((x,k)=>x<=card.qty[k]);
}
function freeMarks(card,q,k){
    if(k>=card.limit)return 0;
    const spend=costOf(q);
    let left=80;
    for(let j=0;j<2;j++){
        const amount=measures[k][j];
        if(amount>0)left=min(left,floor((card.qty[j]-spend[j])/amount));
    }
    return q[k]+left;
}
function pairDot(a,b){return a[0]*b[0]+a[1]*b[1]}
function sodaProof(card){
    // Include the two unused stock levels as zero-priced columns. Enumerate
    // independent pairs, then require primal AND dual feasibility. No search
    // over sampled recipes and no hidden target lookup table.
    const {limit,qty,rates}=card,columns=limit===3?[0,1,2,4,5]:[0,1,2,3,4,5];
    for(const i of columns)for(const j of columns){
        if(i>=j)continue;
        const u=measures[i],v=measures[j],det=u[0]*v[1]-u[1]*v[0];
        if(!det)continue;
        const inv=[[v[1]/det,-v[0]/det],[-u[1]/det,u[0]/det]];
        const a=pairDot(inv[0],qty),b=pairDot(inv[1],qty);
        if(min(a,b)<0)continue;
        const prices=[0,1].map(k=>inv[0][k]*rates[i]+inv[1][k]*rates[j]);
        const reduced=measures.map((m,k)=>rates[k]-pairDot(m,prices));
        if(columns.some(k=>reduced[k]>0))continue;
        const z=pairDot(qty,prices);
        if(z!==a*rates[i]+b*rates[j])continue;
        const amounts=[0,0,0,0,0,0];amounts[i]=a;amounts[j]=b;
        return {base:[i,j],inv,columns,amounts,choice:amounts.slice(0,4),prices,reduced,z};
    }
    throw Error("这艘船的配方没有配平");
}
function sodaRange(card,proof,k){
    const price=k<4;
    const value=price?card.rates[k]:card.qty[k-4];
    let lo=-Infinity,hi=Infinity;
    const keep=(margin,delta)=>{
        if(delta>0)lo=max(lo,value-margin/delta);
        if(delta<0)hi=min(hi,value-margin/delta);
    };
    if(price){
        const slot=proof.base.indexOf(k);
        const direction=slot<0?[0,0]:proof.inv[slot];
        for(const j of proof.columns)keep(-proof.reduced[j],pairDot(direction,measures[j])-(j===k?1:0));
    }else for(let h=0;h<2;h++)keep(proof.amounts[proof.base[h]],proof.inv[h][k-4]);
    return {lo,hi};
}
function sodaLoss(card,proof,q){
    const left=costOf(q).map((v,i)=>card.qty[i]-v);
    const idle=pairDot(left,proof.prices);
    const mix=q.map((v,k)=>-v*proof.reduced[k]);
    return {left,idle,mix,total:mix.reduce((n,v)=>n+v,idle)};
}
function signCargo(s){
    const x=book.expeditions;
    if(s.mode!=="cap"||!recipeOK(s.ship,s.q)||priceOf(s.ship,s.q)<=0)return false;
    const c=x.cellar=x.cellar||[],old=receipts(c);
    s.earn=0;
    if(!s.practice&&s.ship===c.length){
        c.push(s.q.slice());
        s.earn=floor(receipts(c)/1000)-floor(old/1000);
        book.coins+=s.earn;
        delete x.vials;
        if(s.proof.z===10*priceOf(s.ship,s.q))x.perfect=(x.perfect||0)|(1<<s.ship);
        checkpoint();
    }
    s.mode="embark";s.press=1;s.done=s.age;
    playCue("pop",.976);haptic("medium");scatterAt(s.capHit,true);touchUp();
    return true;
}
function sodaEdit(s,q,n,save=true){
    if(!recipeOK(s.ship,q)||s.mode!=="rack")return;
    const changed=s.q.join()!==q.join();
    if(s.pick===n&&!changed)return;
    if(changed&&save){s.history.push(s.q);if(s.history.length>64)s.history.shift()}
    const reached=priceOf(s.ship,s.q)*10===s.proof.z;
    const positive=q[n]>s.q[n];
    s.pick=n;s.q=q;
    if(changed){
        if(!s.practice)book.expeditions.vials=q.slice();
        if(!reached&&priceOf(s.ship,q)*10===s.proof.z){playCue("chime",.83);haptic("medium")}
        else if(s.age-s.click>.094){playCue(positive?"shaker":"drop",.592,.883+.073*n);haptic();s.click=s.age}
    }
    touchUp();
}
function adjustMixture(s,n,amount,save=true){
    if(n>=s.card.limit||n<0)return;
    const next=s.q.slice();
    const high=freeMarks(s.card,s.q,n);
    next[n]=clamp(amount,0,high);
    if(next[n]===s.q[n]&&amount>high){
        if(s.age-s.low>.923){
            const left=costOf(next).map((v,i)=>s.card.qty[i]-v);
            const k=left[0]<measures[n][0]?"柠檬汁":"花蜜";
            toast(k+"用到头了，先把别的口味调低。","fruit",1.64);
            s.low=s.age;playCue("thud",.623);
        }
    }
    sodaEdit(s,next,n,save);
    if(save)checkpoint();
}
function tradeSoda(s,sign=1){
    const n=s.q.slice();
    const gradient=sign===1?[-10,-10,0,10]:sign===-1?[10,10,0,-10]:[20,0,0,-10];
    const next=n.map((v,i)=>v+gradient[i]);
    if(!recipeOK(s.ship,next)){
        toast(sign===1?"要留一升柠檬蜜、一升清柠。":sign===-1?"要留一升双柠蜜。":"需要一升双柠蜜，外加一勺花蜜。","fruit");return;
    }
    const difference=priceOf(s.ship,next)-priceOf(s.ship,n);
    sodaEdit(s,next,sign===1?3:0);
    checkpoint();
    toast("换好一壶，"+(difference>0?"多收 ":difference<0?"少收 ":"收成一样")+(difference!==0?billTag(abs(difference))+" 枚":""),"coin");
}
