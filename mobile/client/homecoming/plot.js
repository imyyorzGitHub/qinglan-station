// The paper is an independent work surface. Drawing an impossible point
// is useful, so only the final act of moving it to the world is guarded.
// x runs to 5 on both charts, y to 5 hooks or 6 beats. Only the *finger*
// has detents on the lamp chart. Its polygon and value line are continuous.
const mapLeft=25,mapRight=244,mapBase=172,mapRoof=22;
const xyInk=(x,y,sky)=>[mapLeft+x*(mapRight-mapLeft)/5,mapBase-y*(mapBase-mapRoof)/(sky?6:5)];
function graphOK(v,sky){
    return sky?v.brass.join()==="2,4,1,2":v.terms.join()==="1,2,1,1";
}
function dayExperiment(s){
    const v=book.voyage,q=s.mark;
    if(s.sky){
        const p=litPlan(q,v.promise),x=q[0]/threadTick,y=q[1]/threadTick;
        return {x,y,worth:p.total,rate:4,possible:p.possible,
            source:nearNumber(p.time)+" / 6 刻　"+nearNumber(p.oil)+" / 9 勺油",
            impact:p.slack<0?"风停后还得飞 "+nearNumber(-p.slack)+" 刻。":
                p.spare<0?"还少 "+nearNumber(-p.spare)+" 勺油。":
                "海堤 "+nearNumber(p.sea)+" 丈　风车 "+nearNumber(p.mill)+" 丈"};
    }
    const [x,y]=q,c=manifest(x,y,v.port);
    return {x,y,rate:v.trial,worth:v.trial*x+2*y,possible:c.possible,
        source:(4-c.hooks)+" / 4 只钩　"+(6-c.load)+" / 6 格重",
        impact:c.hooks<0?"得多搭 "+(-c.hooks)+" 只钩。":c.load<0?"超过吃水线 "+(-c.load)+" 格。":
            "照"+portsOfCall[v.port]+"的真价，这票 "+c.freight+" 枚"};
}
function plotFace(s){
    const v=book.voyage,sky=s.sky,ready=graphOK(v,sky);
    const page=sky?v.routes:v.comparisons,unit=sky?threadTick:1;
    const dots=sky?[[0,0],[4.5,0],[3,3],[0,6]]:[[0,0],[3,0],[2,2],[0,4]];
    const top=sky?6:5,xy=(x,y)=>xyInk(x,y,sky).join(",");
    const stem=(a,b,ink,weight=1,extra="")=>'<path d="M'+a+' L'+b+'" stroke="'+ink+'" stroke-width="'+weight+'" '+extra+'/>';
    const number=(x,y,tag)=>'<text x="'+x+'" y="'+y+'" text-anchor="middle">'+tag+'</text>';
    const circ=(x,y,r,tint,line,width=1)=>{
        const at=xyInk(x,y,sky);
        return '<circle cx="'+at[0]+'" cy="'+at[1]+'" r="'+r+'" fill="'+tint+'" stroke="'+line+'" stroke-width="'+width+'"/>';
    };
    let grid=number(17,187,"0");
    for(let j=1;j<=5;j++){
        grid+=stem(xy(j,0),xy(j,top),"#d3c69d",.7);
        grid+=number(xyInk(j,0,sky)[0],187,j);
    }
    for(let j=1;j<=top;j++){
        grid+=stem(xy(0,j),xy(5,j),"#d3c69d",.7);
        grid+=number(15,xyInk(0,j,sky)[1]+4,j);
    }
    if(ready){
        grid+='<polygon fill="#77c4a8" fill-opacity=".25" points="'+dots.map(d=>xy(d[0],d[1])).join(" ")+'"/>';
        grid+=stem(xy(0,sky?6:4),xy(sky?5:4,sky?1:0),"#0d8377",2.1);
        grid+=stem(xy(sky?1.5:.5,top),xy(sky?4.5:3,0),"#177593",2.2);
        if(!sky){
            for(let x=0;x<=4;x++)for(let y=0;y<=4;y++)if(manifest(x,y).possible)
                grid+=circ(x,y,3.11,"#459480","#fff5cc");
        }else for(const q of dots)grid+=circ(q[0],q[1],3.38,"#fff5cd","#176359",1.76);
    }
    // An earned seal exposes the entire optimal face, not just the two
    // examples the player pinned. Whole freight boxes stay on the lattice.
    if(sky&&skyCertified(v)){
        grid+=stem(xy(3,3),xy(4.5,0),"#e59c2b",6.8,'stroke-opacity=".71" stroke-linecap="round"');
    }
    if(sky&&v.wishes){
        if(v.wishes&1)grid+=stem(xy(4.5,0),xy(4.5,top),"#3369a1",1.5,'stroke-dasharray="2 3"');
        if(v.wishes&2)grid+=stem(xy(0,3),xy(5,3),"#bf7122",1.5,'stroke-dasharray="2 3"');
    }
    for(const q of page)grid+=circ(q[0]/unit,q[1]/unit,4.65,"#edbd53","#985927",1.36);
    grid+=stem(xy(0,0),xy(5.05,0),"#325755",1.4)+stem(xy(0,0),xy(0,top+.11),"#325755",1.4);
    const xLabel=sky?"x 海堤 · 刻":"x 派匣",yLabel=sky?"y 风车 · 刻":"y 卷匣";
    return '<svg id="sight" class="chart-work" data-plot viewBox="0 0 270 208" role="img" aria-label="'+
        (sky?"海堤和风车时间":"派匣和卷匣")+'坐标图，拖动试算">'+grid+
        number(64,13,yLabel)+number(219,203,xLabel)+
        '<path id="price-ray" stroke="#cb5627" stroke-width="2.1" stroke-dasharray="5 3"/>'+
        '<g id="tack"><circle r="11" opacity=".2"/><circle r="6.4" stroke="#fff" stroke-width="2"/></g></svg>';
}
function plotDistance(s){
    if(!$("sight"))return;
    const v=book.voyage,d=dayExperiment(s),high=s.sky?6:5;
    const p=xyInk(d.x,d.y,s.sky);
    $("tack").setAttribute("transform","translate("+p.join(" ")+")");
    $("tack").setAttribute("fill",d.possible?"#b64b2d":"#ad2632");
    const a=max(0,(d.worth-2*high)/d.rate),b=min(5,d.worth/d.rate);
    const iso=x=>xyInk(x,(d.worth-x*d.rate)/2,s.sky).join(",");
    $("price-ray").setAttribute("d","M"+iso(a)+" L"+iso(b));
    setText("q-axis","("+nearNumber(d.x)+", "+nearNumber(d.y)+")");
    setText("q-total",nearNumber(d.worth)+(s.sky?" 丈":" 枚"));
    setText("q-stock",d.source);setText("q-impact",d.impact);
    $("tack-bill").classList.toggle("inadmissible",!d.possible);
    for(const id of ["mount-plan","press-plan"]){
        const b=panel.querySelector('[data-id="'+id+'"]');
        if(b)b.disabled=!d.possible||id==="press-plan"&&!d.worth;
    }
    if(s.sky||!$("quote-dial"))return;
    setText("quote-dial",v.trial+" 枚");
}
function mapPin(s,x,y){
    if(!s.sky)return [clamp(round(x),0,5),clamp(round(y),0,5)];
    const snap=q=>abs(q/10-round(q/10))<.139?round(q/10)*10:q;
    let a=clamp(snap(round(x*threadTick)),0,100),b=clamp(snap(round(y*threadTick)),0,120);
    if(abs(a+b-120)<=1)b=120-a;
    if(abs(2*a+b-180)<=2&&a<=90)b=180-2*a;
    return [a,b];
}
function gripGraph(p){
    if(p.button||!$("sight"))return;
    const a=fieldBox($("sight"));
    if(p.x<a.left||p.x>a.right||p.y<a.top||p.y>a.bottom)return;
    p.paper=a;p.orig=stage.mark.slice();p.handled=true;
    moveTack(p);
}
function moveTack(p){
    if(!p.paper)return;
    const a=p.paper,s=stage;
    const x=((p.x-a.left)/a.width*270-mapLeft)*5/(mapRight-mapLeft);
    const y=(mapBase-(p.y-a.top)/a.height*208)*(s.sky?6:5)/(mapBase-mapRoof);
    s.mark=mapPin(s,x,y);
    s.message="";setText("ink-response","");
    plotDistance(s);
}
function unpin(p){
    if(!p.paper)return;
    stage.mark=p.orig;plotDistance(stage);
}
function wholeTicket(v,k){
    return v.comparisons.some(a=>a[0]===k&&a[1]===6-2*k);
}
function archiveInk(s){
    const v=book.voyage,d=dayExperiment(s);
    if(!d.possible||!d.worth)return;
    if(s.sky)keepRoute(v,s.mark);
    else pinDistinct(v.comparisons,[d.x,d.y,v.port],24);
    s.message=s.sky?"金点留在图上。":"这张货单已留在图上。";
    playCue("stamp",.782);haptic();checkpoint();touchUp();
}
function moveToWorld(s){
    const v=book.voyage,d=dayExperiment(s);
    if(!d.possible||s.from==="town"||v.inTown)return;
    if(s.sky&&v.page==="ribbons"){
        setStage("ribbons");
        setThreads(stage,s.mark,"拿出了手账里的航图。");return;
    }
    if(!s.sky&&v.page==="cargo"){
        const crates=doughList(d.x,d.y).map(x=>max(0,x));
        if(crates.join()!==v.boxes.join()){
            v.undo.push(v.boxes.slice());if(v.undo.length>20)v.undo.shift();
            v.boxes=crates;
        }
        checkpoint();playCue("land",.687);
        setStage("cargo",{note:"只换货。"+portsOfCall[v.port]+"还按真价收。"});
    }
}
