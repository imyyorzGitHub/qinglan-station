// Views along the walk. They answer "could I get more here?" and remember
// what was actually on the counter. No station is a prerequisite for another.
function onRequest(){
    const b=balanceDay(),p=book.dawn;
    let look,question;
    if(!b.x&&!b.y){
        return [say("lin","今天的生意交给你。柴只够一炉，点火前，爱怎么试都行。","hand"),
            say("lin","价钱是街坊们说好的，面和杏也只有这些。案板上哪两个数，由你说了算？","listen","ask")];
    }else if(p.order&&b.y<3){
        look="蓝布包一扎紧，里面的东西就不能再单卖啦。";
        question="把答应阿浦的那一份先搁在一边。剩下的，还能做什么？";
    }else if(b.ready&&b.x===0&&b.y===4){
        look="蓝布包里三只点心，盘里还有一只。";
        question="要是只换掉盘里这一只，船上的约定会变吗？";
    }else if(b.dough&&!b.fruit){
        look="你看，杏篮见底了。可这儿还有没用的面团。";
        question="要是从一只派里拿回一颗杏，这盘生意会变成什么样？";
    }else if(!b.dough&&b.fruit&&!p.order){
        look="面用完了，杏篮里却还有 "+b.fruit+" 颗。";
        question="一团面不变，换个馅儿，钱匣里会有什么不同？";
    }else if(b.ready){
        look="三只卷是一起算钱的。要是把它们拆开来卖呢？";
        question="两种买卖，算出来的上限也会一样吗？";
    }else if(!b.dough&&!b.fruit&&!b.raw){
        look="面团和杏子一点都没剩。那就一定赚得最多吗？";
        question="想象每份材料都贴着价签。你拿走的这些签，够不够付一只点心的钱？";
    }else{
        look="我小时候，总爱把试过的摆法拓在纸上。两张纸摊开，就能看见差别。";
        question="只换一只点心，会先用完面，还是先用完杏？";
    }
    return [say("lin",look,"listen"),say("lin",question,"hand","ask")];
}
function backChat(key,lines){
    const p=book.dawn,b=balanceDay();
    if(key==="tao"){
        if(!b.x&&!b.y)return lines;
        const msg=p.order?"船餐只能卖一包。除了那一包，橱窗里能摆什么？":"最高能赚多少，得让我看得懂。你把试过的几盘拓下来，或者给面团和杏子贴贴价签。";
        return [say("tao",msg,"hand")];
    }
    if(key==="su")return [say("su",p.order?"正好，我的汽水也能和你的蓝包一块儿上船。":"卖得贵的那瓶，我得用两颗柠檬呢。有时候先卖光的是小瓶的。","wave","laugh")];
    if(key==="zhu")return [say("zhu",p.order?"那张船餐单子是你接的呀！三个小家伙说，晚上还得留一口给海鸥。":"我把手里的活儿收一收，等你那边飘出香味就过去。","hand")];
    if(key==="gu")return [say("gu","两盏浮灯拴在横缆上。灯绳能挪，礁石可不会让路。","listen")];
    return lines;
}
function somewhere(place){
    stopWalking();remember();
    setStage("lookout",{place});
}
function windThrough(s){
    if(book.voyage)return quayMemory(s.place);
    const b=balanceDay(),p=book.dawn;
    if(s.place==="tower")return s.bay?
        ["外湾","两盏浮灯拴在两道横缆上。今晚的潮水，只够船走二十里。"]:
        ["灯塔下",b.total>=lampPrice&&b.canFire?
         "只要卖掉案板上这一炉，陶叔就能把新灯泡装上去。妈妈，等我！":
         "阿穗交给我的灯泡，连里面都烧黑了。还差十枚。妈妈，再等我一会儿。"];
    if(s.place==="tree")return ["杏树下",b.fruit?"枝头的还是青的。熟透的六颗，今早全摘进了竹篮。":"枝头没有熟杏了。我的六颗，全包进点心里了。"];
    if(s.place==="mill")return ["水磨旁",b.dough?"水轮歇了。今天的面粉只揉出了四团面。":"水轮歇了，四团面都在烤盘里。"];
    return ["海风吹来的地方",p.order?"阿浦还在往三个饭兜上绣名字呢。":"蓝旗底下，阿浦摊开一块蓝布，朝街上望了又望。"];
}
function earlyFruit(r,t,dt,s,c,slide){
    const x=6.6,z=-1.9;
    const y=heightAt(x,z);
    frameAt(x-.253,y+1.921,z+.437,-.421+slide,.127,5.214,min(c.width/3.49,c.height/4.332),c);
    const a={x:x-.53,z:z+1.046,y:heightAt(x-.53,z+1.046)};
    country(r,t,a,false,book.voyage?voyageLight():.071);
    showActor(r,"man",a.x,a.y,a.z,2.579-.119*sin(t*.691),dt,
        {action:"reach",phase:.592+.184*sin(t*1.763),up:.416,eyes:.388,joy:.224,tilt:-.203,close:true});
    kitten(r,5.489,heightAt(5.489,-.702),-.702,2.56,.054,.243,1.);
    for(let j=0;j<2;j++){
        const speed=book.calm?.211:1;
        const u=(t*(1.274+j*.512)+j)*speed;
        const flutter=sin(13.63*t*speed+1.98*j);
        const moth=trs(x-.271+.647*cos(u),y+1.979+j*.388+.216*sin(u*2.159),z+1.061+.361*sin(u),-u,1.277,.143);
        for(const sign of [-1,1])r.prop(sign>0?"ButterL":"ButterR",product(moth,trs(0,0,0,0,1,0,sign*(.32+flutter*.966))));
    }
}
function restingWheel(r,t,dt,s,c,slide){
    const x=-13.365,z=-8.27;
    frameAt(x,2.177,z,.649+slide*.699,.111,9.616,min(c.width/6.52,c.height/5.282),c);
    const a={x:-13.153,z:-6.276,y:heightAt(-13.153,-6.276)};
    country(r,t,a,false,book.voyage?voyageLight():.104);
    showActor(r,"man",a.x,a.y,a.z,2.731,dt,{action:"idle",up:.544,turn:.305*sin(t*.74),tilt:-.19,joy:.117,close:true});
    kitten(r,a.x+.548,a.y+.006,a.z+.151,2.76,0,.235,1.);
    r.prop("Sack",at(a.x-1.096,a.z-.152,.56,1.413));
    r.prop("Basket",at(a.x-1.763,a.z-.095,-.524,1.38));
}
function seawardBench(r,t,dt,s,c,slide){
    const x=7.932,z=6.662,y=heightAt(x,z),yaw=-.216;
    const m=trs(x,y,z,yaw,.96);
    frameAt(x-.128,y+.821,z+.131,yaw+3.31+slide,.228,3.25,min(c.width/2.687,c.height/1.94),c);
    country(r,t,{x,y,z},false,book.voyage?voyageLight():.117);
    dayFlag(r,t,trs(2.15,.049,12.17,Math.PI),1.12);
    const p=point(m,-.251,-.018,.059),q=point(m,.423,.497,.056);
    showActor(r,"man",...p,yaw,dt,{action:"seated",joy:.494,turn:.247+.146*sin(.811*t),tilt:.143,close:true});
    kitten(r,...q,yaw-.517,0,.551+.367*cos(t),1.);
}
function towerSteps(r,t,dt,s,c,slide){
    if(book.voyage){beaconView(r,t,s.age,hasSailed(book.voyage));return}
    // This optional stop changes no inventory or mooring. From the headland
    // the two cables already lie between the same rocks used at dusk.
    if(s.bay){
        const scale=min(c.width/13.65,c.height/11.97);
        const k=s.spin;
        frameAt(0,.26,.012,3.14+k,.527,18.75,scale,c);
        r.start(t,.158,0);r.backdrop();vista(r,t);seaRocks(r,t);
        for(let i=0;i<2;i++){
            const z=2.5-5*i;
            lampBand(r,[-5.2,-.094,z],[5.2,-.094,z],.222,[.029,.233,.274],2,.771);
            lampBand(r,[-5.2,-.082,z],[5.2,-.082,z],.147,[.99,.917,.696],4,.976);
            tideLantern(r,t,i,0,z,0,0,false);
            for(const k of [-1,1])r.prop("NightReef",trs(k*6.12,-.437,z,2.179*i,1.48));
        }
        return;
    }
    const x=16.38,z=7.92,y=heightAt(x,z);
    const yaw=-1.182;
    frameAt(x,y+1.232,z,yaw+.54+slide*.59,.165,2.741,min(c.width/1.294,c.height/1.384),c);
    country(r,t,{x,y,z},false,.168);
    const girl=showActor(r,"man",x,y,z,yaw+.114,dt,
        // The cut lands on the bulb in her hands. Blending from the
        // running pose would leave it suspended between swinging arms.
        {action:"copper",phase:mod(t*.183,1),snap:true,joy:.022,tilt:-.195,eyes:.061,turn:.032,close:true});
    r.prop("BlownBulb",product(parcel(girl),trs(0,-.015,0,2.328*slide-.157,.717,.444,-.14)));
}
routes.lookout={
    html(s){
        const line=windThrough(s);
        return '<div class="slow-look"><div class="map-heading">'+shoreIcon("leave","回到小镇","back")+
            '<b>'+line[0]+'</b>'+rotateButton()+'</div>'+
            '<div class="look-caption">'+line[1]+(s.place==="tower"&&!book.voyage?
              '<div>'+shoreButton('coast-view',s.bay?"看看灯泡":"眺望外湾",s.bay?"lamp":"boat","jade")+'</div>':"")+'</div></div>';
    },
    enter(s){
        s.turn=0;s.spin=.007;
        cue("","harbor",0);
        playCue(s.place==="tree"?"runner":s.place==="mill"?"cog3":"gull",.67);
    },
    frame(r,t,dt,s){
        const c=centreScreen(50,s.place==="tower"?137:69,.492,.477);
        s.spin=lerp(s.spin,s.turn,follow(11,dt));
        const frameShot=s.place==="tree"?earlyFruit:s.place==="mill"?restingWheel:s.place==="tower"?towerSteps:seawardBench;
        frameShot(r,t,dt,s,c,s.spin+(book.calm?0:.059*sin(s.age*.413)));
    },
    move(p){
        if(p.button)return;
        const s=stage;
        s.turn=clamp(s.turn-(p.x-p.px)*.004,-.512,.512);
    },
    action(id){
        if(id==="leave")shoreWalk();
        if(id==="coast-view"&&stage.place==="tower"){
            stage.bay=!stage.bay;stage.spin=stage.turn=0;
            playCue(stage.bay?"gull":"latch",.57);touchUp();
        }
    }
};
