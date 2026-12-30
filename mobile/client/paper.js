// An independent five-fair counter for browsers without WebGL. Native
// buttons, no RAF or GL needed. Never modify the story or replay a sale.
const paper={day:1,slots:[],closed:false,stamps:0};
function counterPastry(k,id){
    const pattern='<defs><linearGradient y2="100%" x2="10%" id="bake'+id+'"><stop stop-color="#ffea86"/>'+
        '<stop offset="1" stop-color="#ee8a37"/></linearGradient></defs>';
    const crust='fill="url(#bake'+id+')"';
    const jam=k?'<path d="M10 35C10 3 65 1 69 32Q76 72 37 70C22 69 6 65 10 35Z" fill="#b4502a"/>'+
        '<path d="M11 33Q5 67 43 62C73 57 73 21 54 15C24 4 3 32 19 47C28 56 54 59 58 39Q59 22 39 24C25 25 24 48 38 45C49 45 51 36 42 34Q36 33 36 38" fill="none" stroke="#672d1d" stroke-width="10"/>'+
        '<path d="M11 33Q5 67 43 62C73 57 73 21 54 15C24 4 3 32 19 47C28 56 54 59 58 39Q59 22 39 24C25 25 24 48 38 45C49 45 51 36 42 34Q36 33 36 38" fill="none" stroke="#f5ae5b" stroke-width="7"/>'+
        '<path d="M14 35C10 63 50 68 63 40M23 46C50 62 66 27 42 22M35 38Q38 29 44 33" stroke="#fff5cd" stroke-width="3" fill="none"/>'+
        '<circle cx="40" cy="38" r="9" '+crust+'/><path d="M35 34l3-2" fill="none" stroke="white" stroke-width="3"/>'+
        '<path d="M42 28q4-15 16-11-1 13-16 11Z" fill="#80b557" stroke="#42633c"/>':
        '<path d="M6 30Q34 1 74 32L67 60Q41 81 13 60Z" fill="#c05e2a"/>'+
        '<path d="M15 52l4 10m5-6 2 9m10-6 1 9m10-10v9m11-14-2 10" stroke="#ffa94c" stroke-width="5"/>'+
        '<ellipse cx="40" cy="35" rx="34" ry="26" '+crust+'/>'+
        '<ellipse cx="40" cy="35" rx="29" ry="21" fill="#bf4b20"/>'+
        [0,1].map(j=>'<g transform="'+(j?'translate(80 0) scale(-1 1)':'translate(0 -1)')+'">'+
            ['#8f421d','#ffca5f','#ffe995'].map((c,i)=>'<path d="M11 39L38 14M19 50L55 16M35 56L66 26M56 53L70 39" fill="none" stroke="'+c+'" stroke-width="'+[8,6,1.4][i]+'"/>').join('')+'</g>').join('')+
        '<ellipse cx="40" cy="35" rx="32" ry="24" fill="none" stroke="#ffdc76" stroke-width="6" stroke-dasharray="4 4"/>';
    return '<svg aria-hidden="true" viewBox="0 0 80 80" stroke-linecap="round" stroke-linejoin="round" stroke="#823918" stroke-width="2">'+pattern+jam+'</svg>';
}
function counterRedraw(){
    const {slots,day,closed,stamps}=paper;
    const [a,b]=split(slots),lost=2*a+b;
    const left=4-a-b,fruit=6-lost,[title,p,q]=fair(day);
    const value=a*p+b*q,high=best(day).value,exact=value===high,goal=left===0||fruit===0;
    const next=day===atlas.fairs.length?"再一轮":"下一场";
    const special=closed?(exact?"盖章收摊，正好 "+high+" 枚！":"差 "+(high-value)+" 枚就满收了。"):
        (slots.length?goal?"点盘里的点心能收回材料":"再烤一份，能卖几枚呢？":"点配方摆满一炉，争取攒齐五枚印章。");
    const hint=closed?(exact?"另摆一盘，找找还有几种做法。":
        (p>2*q?"杏派比两只甜卷卖得贵。":left?"多一份面团，能把一张派换成两只卷吗？":"把剩下的杏子放进甜卷，改做杏派。")):
        "纸上试炉 · 独立练习，不计入小镇手记";
    let tray="";
    for(let i=0;i<4;i++){
        tray+=i<slots.length?keyButton("take"+i,counterPastry(slots[i],i),"","sweet",
            (closed?"disabled ":"")+'aria-label="收回第'+(i+1)+'份'+goods[slots[i]]+'"'):'<i></i>';
    }
    const prices=[0,1].map(k=>keyButton("mix"+k,counterPastry(k,k+4)+'<div>'+goods[k]+' '+(k?q:p)+' 枚<small>面团 1 · 杏 '+(2-k)+'</small></div>',"","",
        (left===0||fruit<2-k||closed)?"disabled":"")).join("");
    $("paper-bakery").innerHTML='<section><div class="paper-crown"><b>'+icon("wheat")+title+'</b>'+
        '<strong>'+icon("star")+count(stamps)+' / 5</strong><button id="back-to-harbour" data-id="retry">重试小镇</button></div>'+
        '<div class="paper-stats"><b>'+icon("dough")+"面团 "+left+'</b><b>'+icon("fruit")+'杏 '+fruit+'</b><b>'+icon("coin")+value+' 枚</b></div>'+
        '<div class="paper-rack">'+tray+'</div><div class="paper-hint" aria-live="polite">'+special+'</div>'+
        '<div class="paper-prices">'+prices+'</div><div class="paper-nav">'+
        keyButton("again","重新摆","again")+
        keyButton(closed?"next":"wrap",closed?next:"开张",closed?"sun":"bell","",!closed&&!goal?"disabled":"")+
        '</div><div class="paper-small">'+hint+'</div></section>';
}
function paperMode(){
    if($("paper-bakery"))return;
    if(daybreak){daybreak.paper();return}
    const el=document.createElement("div");
    el.id="paper-bakery";
    el.addEventListener("click",event=>{
        const button=event.target.closest('button');
        if(!button||button.disabled)return;
        const id=button.dataset.id,t=paper.slots;
        if(id==='retry'){repair(true);return}
        if(id==='again'){t.length=0;paper.closed=false}
        else if(paper.closed){
            if(id!=='next')return;
            t.length=0;paper.closed=false;
            if(++paper.day>atlas.fairs.length){paper.day=1;paper.stamps=0}
        }else if(id.indexOf("mix")===0){
            const k=Number(id.slice(-1));
            if(t.length>=4||t.reduce((total,j)=>total+2-j,2-k)>6)return;
            t.push(k);
        }else if(id.indexOf("take")===0)t.splice(Number(id.slice(-1)),1);
        else if(id==='wrap'){
            const [a,b]=split(t);
            if(a+b<4&&2*a+b<6)return;
            if(a*pricing(0,paper.day)+b*pricing(1,paper.day)===best(paper.day).value)paper.stamps|=(1<<(paper.day-1));
            paper.closed=true;
        }
        haptic();
        counterRedraw();
    });
    play.appendChild(el);
    counterRedraw();
}
