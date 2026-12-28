// A permutation puzzle in the shipwright's tin. A lamp belongs to a
// passenger, not a slot. One exchange can change all four expressions.
const coachParty=["Lin","Gu","Lan","Tao","Man"];
const remembered=["外婆","顾先生","妈妈","陶叔","小满"];
const fourWishes=[
    "伸一伸手，就能摸到车头的小烟囱。",
    "我在外婆和船长正中间，一边画一个。",
    "陶叔挨着我。他那时还没留胡子呢。",
    "我坐在红帘子边上，还帮着修过它呢。"
];
function lampsFor(q){
    const a=q.indexOf(0),b=q.indexOf(1),c=q.indexOf(2),d=q.indexOf(3);
    return [a===0,abs(b-a)===1&&abs(b-c)===1,abs(c-d)===1,d===3];
}
function hundredth(day,picks,total){
    const list=timetable(day).asks;
    for(let i=0;i<6;i++){
        if(picks[i])total+=list[i][picks[i]-1];
        if(total>=100)return [day,i,picks[i]];
    }
    return null;
}
function firstCoach(){
    if(noted("metalbox")){setStage("relic");return}
    dialogue("tao",[
        say("tao","看这个铁盒。那时候，横过海湾的第一班车，只印了四张票。","hand"),
        say("man","妈妈说她坐过，外婆也坐过。大家都挨着谁呀？","listen","ask"),
        say("tao","我只记得那天替人修了红帘子。要不，帮我把四个木头人摆回去？","wave","laugh")
    ],()=>{note("metalbox");checkpoint();setStage("relic")},"quay","打开发条盒");
}
function locateDoll(s,n){
    const j=s.order.indexOf(n);
    return j===-1?4:j;
}
function switchDolls(s,one,two){
    if(one===two||s.solved)return;
    const old=s.order.slice();
    s.order[one]=old[two];s.order[two]=old[one];
    s.swing={old,one,two,start:s.age};
    const before=s.lights.filter(Boolean).length;
    s.lights=lampsFor(s.order);
    const after=s.lights.filter(Boolean).length;
    s.picked=-1;s.say=old[one];s.wind+=3.13;
    s.solved=after===4;
    book.expeditions.seats=s.order.slice();
    if(s.solved){
        note("oldcoach");
        s.opened=s.age+.617;
        playCue("whistle",.676);scatter(view.w*.52,view.h*.486,true);
    }
    playCue(after>before?"tinkle":"peg",.904,1+.126*after);haptic(s.solved?"medium":"light");
    checkpoint();touchUp();
}
function pickDoll(s,j){
    if(j<0||j>=4||s.solved)return;
    if(s.picked<0||s.picked===j){
        s.picked=s.picked===j?-1:j;
        s.say=s.order[j];
        touchUp();playCue("cog2",.878);haptic();
    }else switchDolls(s,s.picked,j);
}
function crankTin(s){
    s.wind+=5.71;
    playCue("tidebell",.751);
    if(s.solved)s.say=(s.say+1)%5;
    else s.say=(s.say+1)%4;
    touchUp();
}
function tinScene(r,t,slot,ppm,cameraHeight){
    const shift=book.calm?0:.044*sin(.612*t);
    frameAt(0,cameraHeight,0,shift,.206,1.427,ppm,slot);
    r.start(t,.27,0);r.wind[3]=1;r.backdrop();
    r.prop("Loft",trs(0,-.741,0,0,.412));
    r.prop("Worktable",trs(0,-.894,0,0,.89));
}
function tinFrame(r,t,dt,s){
    const slot=centreScreen(94,view.land?113:244,.5,.493);
    if(!view.land&&view.h-view.top-view.bottom<540){
        const h=view.h-view.top-view.bottom;
        slot.height=max(82,h-259);slot.y=view.top+62+slot.height*.5;
    }
    const px=min(slot.width/.527,slot.height/.227);
    s.wind=lerp(s.wind,0,follow(1.946,dt));
    s.crank+=s.wind*dt;
    tinScene(r,t,slot,px,.101);
    const cover=book.calm?1:ramp(.0,.931,s.age);
    const root=trs(0,0,.0038,0,1,0,.005*sin(t*4.61)*clamp(s.wind));
    const lid=trs(0,.02391,-.0649,0,1,-.146+.704*(1-cover));
    r.prop("CoachCase",trs());
    for(const v of ["CoachLid","CoachHill","CoachTown","CoachCloud"])r.prop(v,lid);
    r.prop("CoachMill",product(lid,trs(-.20507,.105,.0366,0,1,0,t*.82+s.crank)));
    r.prop("CoachBed",root);r.prop("CoachEngine",root);
    const cab=product(root,trs(.156,.0779,0));
    r.prop("CoachHut",cab);
    const turn=s.crank;
    const opening=s.solved?ramp(.069,.889,s.age-s.opened):0;
    for(let i=0;i<10;i++){
        const h=.00474+.00944*i+.106*opening;
        const a=clamp((h-.0883)/.0067,0,1.571);
        if(h<.0987)r.prop("CoachBlind",product(cab,trs(0,min(h,.0883)+.0067*sin(a),.02946-.0067*(1-cos(a)),0,1,-a)));
    }
    if(opening<.406)r.prop("CoachFlour",product(cab,trs(0,.0465+.109*opening,.03283,0,max(.012,1-ramp(.047,.412,opening)),0,-5.24*opening)));
    r.prop("CoachKey",product(root,trs(.2237,.06169,0,0,1,turn)));
    for(const x of [-.212,-.179,-.151,-.113,-.079,-.041,-.007,.031,.065,.103,.137,.175]){
        r.prop("CoachWheel",product(root,trs(x,.04469,.02399,0,1,0,-turn*2.33)));
    }
    const xAt=n=>n*.072-.132;
    for(let j=0;j<(s.solved&&opening>0?5:4);j++){
        const who=j===4?4:s.order[j],tag=coachParty[who],lit=j===4||s.lights[who];
        const last=s.swing&&j!==4?s.swing.old.indexOf(who):j;
        const k=book.calm||last===j?1:ramp(0,.553,s.age-s.swing.start);
        const bump=sin(k*Math.PI);
        const hover=(s.picked===j||s.pull===j)&&!book.calm?1:0;
        const x=xAt(j),lift=.011*hover+bump*(last>j?.043:.018);
        let along=lerp(xAt(last),x,k);
        if(s.pull===j&&s.drag)along=clamp(xAt(j)+s.drag/px,-.179,.119);
        const w=sin(t*2.38+who);
        const height=lit?.0023*w:.0004*w;
        const doll=product(root,trs(along,.0779+lift+height,.013*bump*(last>j?-1:1)+hover*.013,
          .144*w-(who===3?.056:0),who===4?.868:who===0?.973:1,-hover*.117,.061*bump+.016*w));
        r.prop("Charm"+tag,doll);
        r.prop("Visage"+tag,product(doll,trs(0,.045,0,.141*sin(t+who),1,.073*w,.049*w)));
        for(const side of [-1,1]){
            r.prop("Palm"+tag+(side<0?"L":"R"),product(doll,trs(side*.015,.035,0,0,1,0,side*(lit?.537+.271*w:.115))));
        }
        if(lit){
            r.prop("CoachLamp",product(root,trs(x,.06211,.0351)));
            r.prop("CoachStar",product(root,trs(x,.07914,0)));
        }
        s.hits[j]=projectM(root,x,.13,0);
    }
    if(!book.calm&&s.wind>.157){
        for(let i=0;i<3;i++){
            const k=mod(.766*t+i/3,1);
            r.prop("CoachSteam",product(root,trs(-.219+.043*k,.134+.066*k,0,0,.26+.73*sin(Math.PI*k))));
        }
    }
    if(s.solved&&!s.played&&opening>.88){
        s.played=true;s.say=4;playCue("chime",.729);haptic();scatterAt(s.hits[4]);touchUp();
    }
}
function birthdayWish(s){
    if(s.solved){
        if(!s.played)return "四盏灯全亮了。听，帘子后面有动静……";
        if(noted("reunion"))return "妈妈  “当年我抱着你。这回，你给我们每人发了一张票。”";
        return ["外婆  “才四张票，怎么数出了第五个人？”","顾先生  “我把海往旁边挪了挪，总算画下了。”",
            "妈妈  “你在我怀里睡着，醒来那半边肩膀都麻了。”","陶叔  “长夏节那天，还请我们四个坐趟车吧。”",
            "小满  “那顶小帽子……是我！”"][s.say];
    }
    return remembered[s.say]+"  “"+fourWishes[s.say]+"”";
}
function coachHTML(s){
    const n=s.lights.filter(Boolean).length;
    const row=s.order.map((v,j)=>keyButton("doll"+j,'<b>'+(j+1)+'</b>'+remembered[v],s.lights[v]?"star":"",
        "wood"+(s.picked===j?" lifted":"")+(s.lights[v]?" glowing":""),'id="doll'+j+'"')).join("");
    const log=book.expeditions;
    return hudTitle("头班车",meter(n+" / 4","star"))+
        '<section class="toyshelf"><p>'+birthdayWish(s)+'</p>'+
        (s.solved?'<div class="wood-hint">'+(noted("reunion")?"四人重聚 · ":"长夏节请他们四个上车 · ")+(log.bags||0)+" / 100 袋</div>":
        '<div class="wood-row">'+row+'</div><div class="wood-hint">点两个人或拖动木人交换座位</div>')+
        '<div class="wood-actions">'+roundButton("crank","again","转动发条，听下一位说话")+
        keyButton("plans","百袋之约","note","small")+
        (log.surprise&&noted("breadcat")?keyButton("breadcat","猫铃","cat","small"):
        s.solved?action("passbook","发车票","go","gold"):keyButton("leave","收好","back","small"))+'</div></section>';
}
function dollSlot(s,p){
    if(/^doll[0-3]$/.test(p.button)&&p.travel<8)return Number(p.button.slice(-1));
    for(let j=0;j<4;j++){
        const item=$("doll"+j);
        if(!item)continue;
        const box=item.getBoundingClientRect();
        if(p.x>=box.left&&p.x<=box.right&&p.y>=box.top&&p.y<=box.bottom)return j;
    }
    return hitProjected(s.hits,p,max(29,view.w*.063));
}
function backFromTin(s){
    if(s.fromDining)setStage("dining");else stageExit();
}
routes.relic={
    enter(s){
        const log=book.expeditions;
        const q=log.seats||[2,0,3,1];
        const lights=lampsFor(q);
        const solved=lights.every(Boolean);
        Object.assign(s,{order:q.slice(),lights,solved,picked:-1,pull:-1,say:solved?4:0,hits:[],
            played:solved,opened:-2,wind:2.347,crank:.462,swing:null});
        cue("porcelain","hearth",.384);
    },
    html:coachHTML,frame:tinFrame,
    down(p){if(!stage.solved)p.index=dollSlot(stage,p)},
    move(p){
        const s=stage;
        if(s.solved||p.index===undefined||p.index<0||p.travel<8)return;
        p.handled=true;s.pull=p.index;s.drag=p.x-p.ox;
    },
    up(p){
        const s=stage;
        s.pull=-1;s.drag=0;
        if(s.solved||p.index===undefined||p.index<0)return;
        p.handled=true;
        const j=dollSlot(s,p);
        if(j!==p.index&&j>=0)switchDolls(s,p.index,j);
        else if(p.travel<17)pickDoll(s,p.index);
    },
    cancel(){stage.pull=-1;stage.drag=0},
    action(id){
        const s=stage;
        if(id==="leave")backFromTin(s);
        if(id==="crank")crankTin(s);
        if(id==="plans")setStage("hundred",{fromDining:s.fromDining});
        if(id==="passbook")setStage("dining");
        if(id==="breadcat")setStage("breadcat",{returnTo:"relic"});
        if(/^doll[0-3]$/.test(id))pickDoll(s,Number(id.slice(-1)));
    }
};


function crossTrips(full,pledge){
    const both=[];
    for(const n of [4,5]){
        const line=timetable(n),list=[];
        for(let v=0;v<729;v++){
            const q=emptyInvites();
            let left=v;
            for(let k=0;k<6;k++){q[k]=left%3;left=floor(left/3)}
            const c=inspectList(line,q);
            if(!c.valid)continue;
            if(n===4&&full&&c.seats!==4)continue;
            if(n===5&&pledge&&c.mask!==29)continue;
            list.push({picks:q,bags:c.orders});
        }
        list.sort((a,b)=>b.bags-a.bags);
        both.push(list);
    }
    let passes=0;
    for(const first of both[0])for(const last of both[1])if(first.bags+last.bags+49>=100)passes++;
    const lead=both[0][0],second=both[1][0];
    const total=49+lead.bags+second.bags;
    return {lead,second,total,passes,n:both[0].length*both[1].length};
}
function eveningSheet(s){
    const c=crossTrips(s.full,s.pledge);
    const bills=c.lead.bags+49;
    const log=book.expeditions;
    const caption=log.surprise?"那一捆，贴着"+actorName[atlas.rides.shops[log.surprise[1]]]+"家的门牌。":"小满盼着早点送出第一百袋。";
    const first='<div class="journal-letter"><h2>纸鸢号的老乘客</h2><p>'+caption+
        "长夏节，能不能再请外婆、顾先生、妈妈和陶叔一起坐车？</p></div>"+
        '<p class="note-p">翻开阿浦的旧账，试算从 49 袋出发的两晚。点下面的约定，看哪两件事能够一起办成。不会改动你的订单。</p>';
    const switches='<div class="ledger-toggles">'+leafToggle("full","赶集日坐满",s.full)+leafToggle("pledge","长夏节请回四人",s.pledge)+'</div>';
    const receipt=r=>r.picks.map((k,i)=>k?actorName[atlas.rides.shops[i]]+" "+goods[2-k]:"").filter(Boolean).join("、");
    const proof='<div class="formula"><h3>最多 '+c.total+' 袋　'+(c.total<100?"还差 "+(100-c.total)+" 袋":"赶上了！")+
       '</h3><b>49 ＋ '+c.lead.bags+' ＋ '+c.second.bags+' ＝ '+c.total+'</b>'+
       '<p>可行的两晚搭配有 '+c.n+' 种，其中 '+c.passes+' 种能达到一百袋。</p>'+
       '<p>每满四袋结一次账。从 49 袋开始算，第一笔新进 '+(floor(bills/4)-12)+' 枚，第二笔 '+(floor(c.total/4)-floor(bills/4))+' 枚。</p>'+
       (s.show?'<p>赶集日　'+receipt(c.lead)+'</p><p>长夏节　'+receipt(c.second)+'</p>':"")+
       leafToggle("show",s.show?"盖上名单":"看看一种安排",s.show)+'</div>';
    return pageShell("百袋之约",meter((log.bags||0)+" 袋","bag"),
        first+switches+proof+leafToggle("leave","收起试算纸",true),"","writing");
}
routes.hundred={
    enter(s){s.full=true;s.pledge=true},
    html:eveningSheet,still:true,frame(){},hud:layPage,
    action(id){
        const s=stage;
        if(id==="leave"){setStage("relic",{fromDining:s.fromDining});return}
        if(["full","pledge","show"].indexOf(id)<0)return;
        s[id]=!s[id];redrawPage(s);playCue("pencil",.773);haptic();
    }
};
function loafFrame(r,t,dt,s){
    const slot=centreScreen(86,view.land?87:156,.5,.527);
    const px=min(slot.width/.429,slot.height/.635);
    const e=book.expeditions;
    tinScene(r,t,slot,px,.262);
    const dtap=s.age-s.when,look=s.poke;
    const a=dtap>1?0:sin(dtap*3.14159);
    const pop=book.calm?1:ramp(.0,.776,s.age);
    const swing=.037*sin(t*1.92)+a*sin(dtap*19.523)*.243;
    const bag=trs(0,0,0,-.091+.174*sin(t*.92));
    r.prop("LoafBag"+e.surprise[2],bag);
    darken(r,0,.002,0,.12,.094);
    r.prop("LoafLatch",product(bag,trs(0,.246,.064)));
    const up=pop*(.042+.0041*sin(t*3.743)+a*.026);
    const headLocal=trs(0,.334+up,.073+.079*pop,.077*cos(t*2.133),1,-.133,-swing*.528);
    const tongue=point(headLocal,0,-.047,-.021);
    const dy=tongue[1]-.246,dz=tongue[2]-.064;
    r.prop("LoafPleat",product(bag,trs(0,.246,.064,0,1,atan2(dz,dy),0,hypot(dy,dz)*10,1)));
    const head=product(bag,headLocal);
    r.prop("LoafKit",head);
    s.nose=projectM(head,0,.005,0);s.hits=[];
    for(const j of [-1,1]){
        const move=Number(j===look)*a*.03;
        r.prop(j===-1?"LoafAuricleA":"LoafAuricleB",product(head,trs(j*.0451,.0321,.007,0,1,.027,j*(swing+.047))));
        const shut=mod(t,3.41)<.147||a>.396;
        r.prop(shut?"LoafJoy":"LoafGaze",product(head,trs(j*.0277,.0029,.00316)));
        const paw=product(head,trs(j*.054,-.061+move,.0102,0,1,.083,-swing+j*.193));
        r.prop("LoafPaw",paw);s.hits.push(projectM(paw));
    }
    r.prop("LoafTicket",product(head,trs(0,-.0707,.00831)));
    const chime=product(head,trs(0,-.0266,.01578,0,.781,0,swing*2.91));
    r.prop("LoafChime",chime);
    s.bell=projectM(chime,0,-.014,.01);
}
function pokeKitten(s,n){
    s.poke=n;s.when=s.age;haptic();
    playCue(n===2?"mew":n===0?"tidebell":"purr",.932,n===1?1.19:.974);
    scatterAt(n===2?s.nose:n===0?s.bell:s.hits[n<0?0:1]);
    s.mask|=1<<[0,1,-1,2].indexOf(n);
    touchUp();
}
routes.breadcat={
    enter(s){
        s.poke=0;s.when=-3;s.mask=0;
        note("breadcat");checkpoint();cue("porcelain","hearth",.312);playCue("tinkle",.839);
    },
    frame:loafFrame,
    html(s){
        const name=actorName[atlas.rides.shops[book.expeditions.surprise[1]]];
        const line=s.mask===15?"小满，明天也让麦粒来送早餐吧。":s.mask?"挠挠耳朵下面，再挠挠爪子。":
            "第一百袋装给了"+name+"。碰碰小猫的鼻尖、金铃和爪子吧。";
        return hudTitle("第一百袋",meter(count(s.mask)+" / 4","cat"))+promptTray(line,
            roundButton("pawL","cat","左爪")+roundButton("kit","heart","鼻子")+
            roundButton("ring","bell","铃铛")+roundButton("pawR","cat","右爪")+action("leave","收好","go","gold"),"shortcuts");
    },
    up(p){
        if(p.button||p.travel>21)return;
        const s=stage;
        const j=hitProjected([s.bell,s.nose,...s.hits],p,54);
        if(j!==-1)pokeKitten(s,[0,2,-1,1][j]);
    },
    action(id){
        const s=stage;
        if(id==="leave"){if(s.returnTo)setStage(s.returnTo);else stageExit();return}
        const j=["ring","kit","pawL","pawR"].indexOf(id);
        if(j>=0)pokeKitten(s,[0,2,-1,1][j]);
    }
};
