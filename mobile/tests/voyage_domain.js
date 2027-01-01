// Independent integer-grid oracle, never part of the shipping ZIP.
() => {
    const check=(ok,...why)=>{if(!ok)throw Error(JSON.stringify(why))};
    const clone=a=>JSON.parse(JSON.stringify(a));
    const start=JSON.stringify(P.book);
    const counts={ship:0,port:[0,0],leg:0,feasible:0,full:0,guests:[0,0,0],
        promises:0,fields:0,exchanges:0,saves:0,rejected:0};
    const ok=d=>{
        const copy=P.readMorning(clone(d));
        check(JSON.stringify(copy.voyage)===JSON.stringify(d.voyage),"album round trip",copy.voyage,d.voyage);
        counts.saves++;
    };
    const bad=(book,edit)=>{
        let caught=false;
        const s=clone(book);
        Object.assign(s.voyage,edit);
        try{P.readMorning(s)}catch(e){caught=true}
        check(caught,"accepted corruption",edit);
        counts.rejected++;
    };
    const two=P.journeyCopy(2),three=P.journeyCopy(3);
    ok(two);ok(three);
    const original=clone(two);
    delete original.voyage;
    ok(original);
    const s=two.voyage;
    for(const edit of [{page:"test"},{version:5},{inTown:true},{flags:2},{flags:3},{boxes:[1,2,2,1]},
        {port:1},{undo:[[0,0,0,0]]},{trial:8},{stamp:4},{wishes:1},{promise:1},{previous:[1]},
        {comparisons:[[2,1,0]]},{terms:[1,2,null,0]},{thread:[1,0]},{guest:1},{seal:2},{inTown:0},
        {brass:[1,1,1,1]},{routes:[[0,0]]},{casts:[[1,1]]},{last:[1,1,1]}])bad(two,edit);
    s.page="cargo";s.flags=3;
    for(let r=0;r<81;r++){
        const b=Array.from({length:4},(_,j)=>Math.floor(r/3**j)%3);
        const x=b.filter(x=>x===2).length,y=b.filter(x=>x===1).length;
        const used=b.reduce((p,n)=>p+n,0);
        if(used<=6){
            s.boxes=b;ok(two);
        }else bad(two,{boxes:b});
        for(let w=0;w<2;w++){
            const m=P.cargoTotals(b,w),rev=x*(w?5:3)+y*2;
            check(m.hooks===4-x-y&&m.load===6-used&&m.freight===rev,"cargo",m,b);
            check(m.possible===(used<=6)&&m.wins===(used<=6&&rev>14),"trial",m,b);
            if(m.wins)counts.port[w]++;
            if(used<=6&&x+y){s.port=w;P.keepBid(s)}
            counts.ship++;
        }
    }
    check(counts.port.join()==="0,4"&&s.comparisons.length===24,"competitive frontier",counts,s.comparisons);
    for(let cost=1;cost<=7;cost++){
        let best=-1,options=[];
        for(let x=0;x<=3;x++)for(let y=0;y<=4;y++){
            if(x+y>4||2*x+y>6)continue;
            const v=x*cost+2*y;
            if(v>best){best=v;options=[]}
            if(v===best)options.push([x,y]);
            // The two supporting bounds used in the book.
            check(3*x+2*y<=10&&5*x+2*y<=15,"false upper bound",x,y);
        }
        if(cost>=3)check(JSON.stringify(options)===JSON.stringify(cost>4?[[3,0]]:cost===4?[[2,2],[3,0]]:[[2,2]]),
            "wrong tied optimum",cost,options);
    }
    Object.assign(s,{trial:4,terms:[1,2,1,1]});
    P.certifyBid(s);ok(two);
    check(P.bidCertified(s),"no price certificate");
    s.trial=1;
    P.keepBid(s);ok(two);
    bad(two,{terms:[0,0,1,1]});
    bad(two,{comparisons:s.comparisons.filter(a=>a[0]!==3)});
    bad(two,{page:"lostbid",previous:[]});
    bad(two,{page:"lostbid",previous:[3,0,1]});
    bad(two,{page:"lostbid",previous:[1,2,1],boxes:[0,2,2,1]});
    bad(two,{page:"moonrise",boxes:[0,2,2,1]});
    s.boxes=[2,1,1,2];s.port=1;s.previous=[2,2,1];s.page="lostbid";ok(two);
    check(!P.quoteFreight(s).wins,"tie cannot win");
    const v=three.voyage;
    v.page="ribbons";v.wishes=3;
    const green=(x,y)=>Number.isInteger(x)&&Number.isInteger(y)&&x>=0&&y>=0&&x+y<=120&&x*2+y<=180;
    const line=[];
    for(let x=0;x<=100;x++)for(let y=0;y<=120;y++){
        const q=[x,y],valid=green(x,y),p=P.litPlan(q);
        check(p.possible===valid,"lamp feasibility",q,p);
        check(p.chairs===Math.floor((2*x+y)/10)&&p.total===(2*x+y)/10&&p.time===(x+y)/20&&p.oil===(2*x+y)/20,"quantity",q,p);
        counts.fields++;
        if(!valid)continue;
        counts.feasible++;
        const reach=(x>=90?1:0)+(y>=60?2:0);
        check(reach!==3&&p.reached===reach&&p.total<=18,"incompatible wishes",p);
        if(x+y){
            const legs=P.postLegs(q);
            check(legs.length===Number(x>0)+Number(y>0),"empty leg",q);
            check(Math.abs(legs.reduce((a,l)=>a+l.length,0)-p.total)<.0001,"wrong route",q,legs);
            check(legs.filter(l=>l.goal).length===+!!reach,"wrong landmark",q,legs);
            for(const l of legs){
                check(l.limit>=0&&l.limit<=1,"off rail",q,l);
                check(P.gliding(l.i,l.limit).every(Number.isFinite)&&Number.isFinite(P.glideAngle(l.i,l.limit)),"non-finite",l);
                counts.leg++;
            }
        }
        check(P.breakfastReady(p)===(x===90&&y===0||x===60&&y===60),"seating rule",q);
        if(p.full){
            check(p.total===18&&x>=60&&x<=90&&y===180-2*x,"not on optimal edge",q);
            line.push(q);counts.full++;counts.guests[reach]++;
        }
        for(let i=0;i<2;i++)for(const k of [-1,0,1,59,60,76,90,98,120,125]){
            const u=P.tieSilk(q,i,k,false);
            check(green(...u)&&u[1-i]===q[1-i],"untied release",q,u);
            if(k>u[i])check(!green(u[0]+Number(!i),u[1]+i),"premature stop",q,u,i);
            counts.exchanges++;
        }
        for(let pr=0;pr<=3;pr++){
            const a=P.litPlan(q,pr);
            check(a.honoured===(pr&reach)&&a.broken===(pr&~reach)&&a.kept===(!!pr&&pr===reach),"promises",q,pr);
            counts.promises++;
        }
        // All actual legal finger positions survive saving.
        v.promise=(x+y)%4;v.thread=q;
        ok(three);
    }
    check(line.length===31&&counts.guests.join()==="29,1,1","endpoints or interior",counts);
    for(const q of line)for(let i=0;i<2;i++)for(let k=-10;k<=130;k++){
        const u=P.tieSilk(q,i,k,true);
        check(green(...u)&&2*u[0]+u[1]===180,"broken knot",q,u);
        counts.exchanges++;
    }
    Object.assign(v,{thread:[60,60],promise:3,brass:[2,4,1,2],oilTag:2});
    P.keepRoute(v,v.thread);ok(three);
    bad(three,{seal:2});
    P.keepRoute(v,[90,0]);v.seal=2;v.page="nightpost";ok(three);
    v.guest=2;v.page="longtable";ok(three);
    for(let x=0;x<80;x++){
        P.keepRoute(v,[x,5]);
        check(P.skyCertified(v)&&v.routes.some(q=>q.join()==="60,60"),"evidence removed");
        ok(three);
    }
    for(const edit of [{page:"moonrise"},{thread:[0,0]},{thread:[91,0]},{thread:[40,82]},
        {routes:[[20,40],[20,40]]},{routes:[[60,60]]},{guest:0},{guest:1},{guest:3},{promise:4},
        {wishes:2},{last:[1,2,5]},{inTown:true},{knot:1},{oilTag:5},{brass:[1,4,1,2]},
        {boxes:[1,1,1,1]},{flags:1},{port:0}])bad(three,edit);
    check(start===JSON.stringify(P.book),"mutated live diary");
    return counts;
}
