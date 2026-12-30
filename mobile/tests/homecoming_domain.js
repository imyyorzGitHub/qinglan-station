// Independent finite-domain oracle. Run in the test bundle, not included in the game.
() => {
    const check=(ok,context)=>{if(!ok)throw Error(JSON.stringify(context))};
    const copy=v=>JSON.parse(JSON.stringify(v));
    const fresh=P.dayDiary();
    const before=JSON.stringify(P.book);
    const summary={courses:0,harbour:0,landfalls:0,stock:0,legal:0,orders:0,states:0,ceilings:0,invalid:0,subsets:0,cuts:0};
    const funded=summary.funded={};
    const recipes=[1,2,3,1,1,2];
    const plans=[[],[]];
    const bad=d=>{
        let rejected=false;
        try{P.readMorning(copy(d))}catch(e){rejected=true}
        check(rejected,["accepted malformed ledger",d]);
        summary.invalid++;
    };
    const good=d=>{
        let restore=P.readMorning(copy(d));
        for(const k of ["story","day","phase","sold","coins","take","home","hung","rings","tray","dawn"])
            check(JSON.stringify(restore[k])===JSON.stringify(d[k]),["lost after resume",k,d[k],restore[k]]);
        summary.states++;
    };
    good(fresh);
    bad(P.newDiary());bad(Object.assign(copy(fresh),{day:2}));
    for(const wrong of [{wishes:1},{wishes:-1},{wishes:32},{wishes:1.5},{version:1},{board:[2,2,2,1]},{history:[[2,2,2,2]]},{board:[-1,-1,-1,8]},
        {spend:0},{marks:[1,0]},{marks:[-6,1]},{marks:[1.2,1]},{marks:[0]},{sent:true},{tags:[1,1]},{proved:true},{packedProof:true},{departed:true},{order:true},{paperBag:true},
        {prints:[[1,2,1]]},{prints:[[3,1,0]]},{tested:true},{last:[2,2,0,10]},{last:[1,3,1,12]},{weights:[9,9]},{matrix:[1,2,3,1]}]){
        const d=copy(fresh);Object.assign(d.dawn,wrong);bad(d);
    }
    for(let i=0;i<6;i++){
        const m=recipes.slice();m[i]++;
        const clue=P.matchRecipe({matrix:m});
        check(clue&&!clue.includes("undefined"),["missing feedback",m,clue]);
    }
    check(P.matchRecipe({matrix:recipes})==="","exact recipe rejected");
    for(let x=0;x<=6;x++)for(let y=0;y<=6;y++)for(let mode=0;mode<2;mode++){
        const f=P.trialSum(recipes,x,y,!!mode);
        const can=x+y<=4&&2*x+y<=6&&(!mode||y>=3);
        const income=3*x+(mode&&y>=3?8+(y-3)*2:y*2);
        check(f.flour===x+y&&f.fruit===2*x+y&&f.possible===can&&f.money===income,["forecast",x,y,mode,f]);
        if(can&&x+y)plans[mode].push([x,y,income]);
    }
    for(let mode=0;mode<2;mode++){
        const all=plans[mode],max=Math.max(...all.map(a=>a[2]));
        const want=mode?[1,3,11]:[2,2,10];
        check(all.filter(a=>a[2]===max).map(a=>a.join()).join()===want.join(),["optimum",mode,all]);
        // Compare the paper overlay against literal deletion of individual
        // pastry indices, for every possible stack of samples. The other
        // market's entire record must not help this argument.
        const sets=all.map(([x,y,orderPrice])=>{
            const sub=new Set();
            for(let mask=0;mask<(1<<(x+y));mask++){
                let pies=x,rolls=y;
                for(let j=0;j<x+y;j++)if((mask>>j)&1){
                    if(j<x)pies--;
                    else if(!mode||j>=x+3)rolls--;
                }
                const income=pies*3+rolls*2+mode*2;
                const c=P.peelTicket([x,y,mode],mask);
                check(c.left===pies&&c.right===rolls&&c.amount===income&&c.lost===orderPrice-income,["take away",mode,x,y,mask]);
                if(pies+rolls>0)sub.add(pies+","+rolls);
                summary.cuts++;
            }
            return sub;
        });
        const other=plans[1-mode].map(([x,y])=>[x,y,1-mode]);
        for(let mask=0;mask<(1<<all.length);mask++){
            const expected=new Set(),prints=other.slice();
            let top=0;
            for(let i=0;i<all.length;i++)if((mask>>i)&1){
                const [x,y,v]=all[i];
                prints.push([x,y,mode]);
                top=Math.max(top,v);
                sets[i].forEach(k=>expected.add(k));
            }
            const c=P.trayCover({prints},!!mode);
            check(c.possible===all.length&&c.covered===expected.size&&c.complete===(expected.size===all.length)&&(!c.complete||top===max),["coverage",mode,mask]);
            check(c.points.every(q=>q.covered===expected.has(q.x+","+q.y)),["partial coverage",mode,mask]);
            summary.subsets++;
        }
        const minimal=[];
        for(let a=0;a<=5;a++)for(let b=0;b<=5;b++){
            const bag=!!mode,weights=[a,b],p={paperBag:bag,weights,prints:[]};
            const bound=P.tagTrial(p);
            check(!bound.equal,["no phantom receipts",bound]);
            if(bound.u.covers){
                const minimum=mode?8+a+3*b:4*a+6*b;
                check(bound.ceiling===minimum&&minimum>=max,["false proof",mode,a,b,bound]);
                if(minimum===max)minimal.push([a,b]);
            }
            for(const [x,y,income] of all){
                p.prints=[[x,y,mode]];
                const t=P.tagTrial(p);
                const ok=a+b>=2&&a+2*b>=3;
                check(t.u.covers===ok&&t.equal===(ok&&t.ceiling===income)&&(!t.equal||income===max),
                    ["proof",x,y,a,b,mode,t]);
                const gap=P.boundGap(t);
                if(ok)check(gap.left>=0&&gap.extra>=0&&gap.left+gap.extra===t.ceiling-income,["gap",mode,a,b,x,y]);
                else check(!gap,["invalid decomposition",gap]);
                summary.ceilings++;
            }
        }
        check(minimal.length===1&&minimal[0].join()===(mode?"3,0":"1,1"),["tight bound",mode,minimal]);
    }
    // Compare the plotted route with a separate point-to-segment test.
    // Sample the boat along every leg, including the exact two moorings.
    const safe=[];
    for(let a=-5;a<=5;a++)for(let b=-5;b<=5;b++){
        const c=P.pilotCourse([a,b]);
        const points=[[0,7.5],[a,2.5],[b,-2.5],[0,-7.5]];
        let length=0,blocked=false;
        for(let i=0;i<3;i++){
            const [x,z]=points[i], [u,v]=points[i+1];
            const m=u-x,n=v-z,d=Math.hypot(m,n);
            for(const [rx,rz,size] of P.pilotRocks){
                const distToLine=Math.abs(m*(rz-z)-n*(rx-x))/d;
                const interior=(rx-x)*m+(rz-z)*n>=0&&(rx-u)*m+(rz-v)*n<=0;
                const distance=interior?distToLine:Math.min(Math.hypot(x-rx,z-rz),Math.hypot(u-rx,v-rz));
                if(distance<size+P.fairway)blocked=true;
            }
            for(let j=0;j<=25;j++){
                const q=P.coursePoint(c,length+j*d/25);
                check(Number.isFinite(q.yaw)&&Math.hypot(q.x-x-j*m/25,q.z-z-j*n/25)<1e-7,["drift",i,j,c,q]);
            }
            length+=d;
        }
        check(Math.abs(c.length-length)<1e-6&&c.late===(length>20)&&!!c.first===blocked&&c.clear===(!blocked&&length<=20),
            ["route",a,b,c]);
        if(c.first){
            const hit=P.coursePoint(c,c.first.at),[x,z,r]=P.pilotRocks[c.first.rock];
            check(Math.abs(Math.hypot(hit.x-x,hit.z-z)-r-P.fairway)<1e-6,["flash missed the reef",c]);
        }
        check(P.shortestCrossing(c)===(a===2&&b===-2),["shortest",a,b,c]);
        if(c.clear)safe.push([a,b,length]);
        summary.courses++;
    }
    safe.sort((a,b)=>a[2]-b[2]);
    check(safe.length===6&&safe[0][0]===2&&safe[0][1]===-2&&safe[0][2].toFixed(1)==="17.2",["clear",safe]);
    summary.harbour=safe.length;
    // Every arrangement of four slots, including raw dough, gaps and duplicates.
    for(let bits=0;bits<256;bits++){
        const board=[0,1,2,3].map(j=>((bits>>(2*j))&3)-1);
        const x=board.filter(k=>k===2).length,y=board.filter(k=>k===1).length;
        const inUse=board.filter(k=>k!==-1).length;
        const fits=2*x+y<=6,edible=fits&&inUse>0&&inUse===x+y;
        for(const bag of [false,true]){
            const b=P.countPan(board,bag);
            const allowed=edible&&(!bag||y>=3);
            check(b.stock===fits&&b.canFire===allowed&&b.dough===4-inUse&&b.fruit===6-2*x-y,["inventory",board,bag,b]);
            const d=copy(fresh);
            d.story=3;d.dawn.heard=2;d.dawn.order=bag;d.dawn.board=board;
            if(!fits){bad(d);continue}
            summary.stock++;good(d);
            if(!allowed)continue;
            summary.legal++;
            d.tray=P.ovenList(board,bag);
            check(d.tray.length===x+y&&d.tray.filter(v=>v===0).length===x,["tray",board,d.tray]);
            if(bag){check(d.tray.slice(0,3).join()==="1,1,1",["not together",board]);summary.orders++}
            d.phase=1;bad(d);d.dawn.prints=[[x,y,+bag]];good(d);
            d.phase=2;d.heat=2;good(d);
            d.phase=3;good(d);
            if(bag){const invalid=copy(d);invalid.sold=1;invalid.coins=invalid.take=8;bad(invalid)}
            for(const i of d.tray.map((_,j)=>j).reverse()){
                const before=d.sold;
                const paid=P.receiveTide(d,i);
                const receipt=before&(1<<i)?0:bag&&i<3?8:d.tray[i]===0?3:2;
                check(paid===receipt&&P.receiveTide(d,i)===0,["charge",board,bag,i,paid,receipt]);
                good(d);
            }
            check(d.phase===4&&d.coins===b.total&&d.coins===3*x+(bag?8+2*(y-3):2*y),["cash",d]);
            const bonus=copy(d);bonus.take++;bonus.coins++;bad(bonus);
            for(const price of [0,10,11]){
                const e=copy(d);
                e.coins-=price;e.dawn.spend=price;e.story=4;
                if(e.coins<0){bad(e);continue}
                if(!price){
                    if(d.take>=10){bad(e);continue}
                    good(e);
                    const late=copy(e);late.dawn.departed=true;bad(late);
                    late.dawn.marks=[2,-2];late.dawn.sent=true;bad(late);
                    late.story=5;late.home=late.hung=true;late.rings=3;bad(late);
                    continue;
                }
                if(price!==10){bad(e);continue}
                // Every tray with enough cash, including four rolls in a
                // ship order, can pay. An optional argument is never money.
                check(!P.goldenSail(e)&&P.lampAccount(e).cost===10&&e.coins===d.take-10,["funding",e]);
                const kind=[bag?"ship":"street",x,y,d.take].join("/");
                funded[kind]=(funded[kind]||0)+1;
                const oneMore=copy(e);oneMore.coins++;bad(oneMore);
                const merit=copy(e);
                if(bag){
                    merit.dawn.prints.push([2,2,0]);
                    merit.dawn.proved=true;merit.dawn.tags=[1,1];good(merit);
                    check(!P.goldenSail(merit),["mixed markets",merit]);
                    if(x===1){
                        merit.dawn.packedProof=true;merit.dawn.packTags=[3,0];good(merit);
                        check(P.goldenSail(merit),["missing trophy",merit]);
                    }
                }else{
                    merit.dawn.proved=true;bad(merit);
                    merit.dawn.tags=[0,1];bad(merit);
                    merit.dawn.tags=[1,1];good(merit);
                    check(P.goldenSail(merit),["missing trophy",merit]);
                }
                good(e);
                e.hung=true;bad(e);e.hung=false;
                e.dawn.sent=true;bad(e); // straight line
                e.dawn.marks=[4,-4];bad(e); // misses the tide
                e.dawn.departed=true;e.dawn.sent=false;bad(e);
                for(const [a,b] of safe){
                    const home=copy(e);
                    home.dawn.marks=[a,b];home.dawn.departed=false;good(home);
                    home.dawn.sent=true;good(home);
                    home.dawn.departed=true;good(home);
                    home.dawn.wishes=4;bad(home);
                    home.story=5;home.home=true;
                    for(let i=0;i<32;i++){home.dawn.wishes=i;good(home)}
                    home.hung=true;bad(home);home.hung=false;
                    home.rings=3;bad(home);home.rings=0;
                    home.dawn.sent=false;bad(home);
                    summary.landfalls++;
                }
            }
        }
    }
    // Count recipes separately from permutations of the four physical slots.
    // The ordinary street must always have a way home on its own.
    check(Object.keys(funded).length===3&&funded["street/2/2/10"]===6&&
        funded["ship/0/4/10"]===1&&funded["ship/1/3/11"]===4,["routes to funding",funded]);
    check(safe.length===6&&summary.landfalls===66,["reachable birthdays",summary]);
    check(JSON.stringify(P.book)===before,"oracle changed the game");
    return summary;
}
