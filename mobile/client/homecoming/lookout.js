// Walking is always optional. None of the conversations checks off a
// task. The neighbours can be visited in any order, or never visited.
function voyageLight(){return hasSailed(book.voyage)?1.778:.171}
function wanderPort(resume=false){
    const v=book.voyage;
    if(!v||!["cargo","ribbons"].includes(v.page))return;
    v.inTown=true;resetTour();
    if(resume)landHere(...book.position);
    else if(hasSailed(v))landHere(-.952,1.744,.197);
    else landHere(3.132,11.666,.124);
    village.focusY=village.y;village.pitch=.318;
    shoreWalk();
}
function leavePort(){
    const v=book.voyage;
    if(!v||!v.inTown)return;
    stopWalking();v.inTown=false;remember();setStage(v.page);
}
function neighbourList(){
    if(!book.voyage)return neighbourhood;
    return [["lin","外婆","home"],["pu","阿浦","boat"],["gu","顾先生","flag"],
        ["mill","水磨","wind"],["zhu","阿珠","flower"]];
}
function quayLabel(k){
    if(k==="tender")return hasSailed(book.voyage)?"登上灯鲸":"看货船";
    if(k==="slate")return "换班表";
    if(k==="table")return "昨日的单";
    if(k==="post")return "翻纸船";
    return quayNames[k];
}
const harbourTalk=[{
    lin:"妈妈的船要起锚啦。",tao:"空钩可未必挂得起东西。",pu:"小徒弟的饭袋子都空啦！",
    gu:"整舱戏箱，我们出十四枚。",su:"外岛又在抢杏派。",zhu:"你猜我把旗缝在哪儿了？",
    post:"一只小纸船。",cat:"呼噜……",tender:"灯鲸首航 · 货单",slate:"早晚两班共十八人"
},{
    lin:"一晃，多久没去风车坡了。",tao:"昨晚那盏灯，远远就看得见。",pu:"能替我送封信吗？",gu:"灯绸越长，椅子越多！",
    su:"我在记风停的时辰。",zhu:"你听说过风车开花吗？",post:"还少一张请柬。",tender:"灯鲸起飞处",cat:"喵！",slate:"早晚两班共十八人"
}];
function harbourChalk(c,w,h,pier){
    const night=hasSailed(book.voyage);
    c.fillStyle=night?"#222947":"#16544a";c.fillRect(0,0,w,h);
    c.textAlign="center";c.textBaseline="middle";
    const words=!pier?["港口名册","早班 9 人","晚班 9 人"]:night?["灯鲸邮局","海堤　蓝绸","风车　金绸"]:["首航挂旗","整舱运费","戏班 14 枚"];
    for(let j=0;j<3;j++){
        c.fillStyle=j?"#fff4d9":"#ffdd80";c.font=j?"bold 58px sans-serif":"bold 73px serif";
        c.fillText(words[j],w*.5,72+j*115);
    }
}
function workingQuay(r,t,dt,a){
    const v=book.voyage,night=hasSailed(v);
    if(camera.inView(-4.1,.738,.35,1.48)&&dist2eye(-4,.35)<14.6)
        quaySign(r,-4.13,.35,.189,"rota",false,.942);
    if(camera.inView(3.233,.941,13.071,3.642)){
        dayFlag(r,t,trs(2.15,.049,12.17,Math.PI),1.12);
        quaySign(r,4.022,12.419,3.54,"post",true,.89);
        r.prop("Basket",at(2.491,14.737,2.093,1.236));
        if(night)for(let i=0;i<3;i++)r.prop("FoldedBoat",at(2.44+.23*i,14.364+.12*i,3.012+i*.698,.895));
        else r.prop("TartCrate",at(3.768,14.362,.871,.798));
    }
    if(camera.inView(-6,.942,.12,1.042)&&dist2eye(-6,.12)<10.7){
        r.prop("Pan",trs(-5.974,.914,.057,.304,1.063));
        r.prop("FoldMail",trs(-5.267,.932,.187,-.246,1.19));
        r.prop("FoldedBoat",trs(-5.918,1.016,.087,.344,1.174));
        if(night)r.prop("PortLight",trs(-6.601,.93,.063,.4,.96));
    }
    if(night){
        if(camera.inView(19.061,8.,7.061,6.1))towerGlass(r,t,19.061,heightAt(19.061,7.061),7.061,.888,1,t*.799);
        windLampChain(r,t,v,v.thread,true);
        const h=6.011+.226*sin(.692*t);
        if(camera.inView(4.82,h,17.343,4.227)){
            const m=trs(4.82,h,17.343,1.297+.156*cos(.273*t),.448,.046,.13*sin(.771*t));
            lanternBody(r,t,m,t,47,.947,.026,false,true);
            bannerAt(r,t,product(m,trs(-1.02,2.81,1.014,-.292,1.11)));
        }
    }
}
function secondDayVisit(key){
    const v=book.voyage,night=hasSailed(v);
    if(key==="cat"){patCat();return}
    if(key==="tender"){leavePort();return}
    if(key==="post"||key==="table"||key==="home"){openLogbook("town",0);return}
    if(["chair","mill","tower","tree"].includes(key)){somewhere(key);return}
    if(night&&(key==="pu"||key==="zhu")){takeWish(key==="pu"?0:1,"town");return}
    if(guestKeys.includes(key)){
        const words=night?nightWords(key):dayWords(key);
        const anchor=key==="pu"?[3.194,13.68,3.192]:key==="su"?[10.972,4.112,-.337]:null;
        const place=key==="tao"||key==="pu"?"quay":key==="lin"?"shop":key==="gu"?"garden":"beach";
        dialogue(key,words,shoreWalk,place,"回头见",{night:voyageLight(),anchor});
        return;
    }
    stopWalking();remember();setStage("rota",{place:key});
}
function dayWords(key){
    const c=quoteFreight(book.voyage);
    if(key==="lin")return [
        say("lin","昨晚的点心都卖完了。今天货栈的师傅想借你的摆法，给船上装货。","listen"),
        say("man","可他们的秤，怎么跟我装杏的篮子一个脾气呀？","idle","ask")];
    if(key==="tao")return [
        say("tao","可别看钩子闲着就往上挂。船身吃水，过了六格就要进水了。","hand"),
        say("tao",c.load===0?"看，秤杆都抬到头了。":"我这杆秤还余 "+c.load+" 格。","listen")];
    if(key==="pu")return [
        say("pu","小徒弟的饭袋子？昨晚就空了！现在算的是整匣的运费。","hand","laugh"),
        say("pu","一只杏派匣要我们两个人抬。甜卷匣嘛，我一人一手一只。","wave")];
    if(key==="gu")return [
        say("gu","我们戏班出十四枚包舱。要是两张单子一样多，先来的先挂旗。","hand"),
        say("man","要是我赢了呢？","idle","ask"),
        say("gu","那就由你骑灯鲸，给全港发请柬。连最远的海堤都能看见呢！","wave","laugh")];
    if(key==="zhu")return [say("zhu","我给你缝了麦穗旗。输了就拿来做桌布，赢了让半个港口看见它。","wave","laugh")];
    return [say("su","港里做杏派的人可多了，外岛连棵杏树都没有。你看过那边的收货旗吗？","listen","ask")];
}
function nightWords(key){
    if(key==="lin")return [oldWheel,say("lin","海堤那一头，也有和你一般大的孩子。先问问他们吧。","listen")];
    if(key==="tao")return [
        say("tao","我拿两盏灯试过。给同样一勺油，海风吹得急，烧得快。","hand"),
        say("tao","两截绸子搁在一起，你猜哪截更长？","listen","ask")];
    if(key==="gu")return [
        say("gu","早饭约在正面，戏单印在背面。每铺满一丈灯绸，你就能从戏班借走一把椅子。","wave"),
        say("gu","早班九个人，晚班也有九个。想让他们都坐下，可得铺好长呢。","listen")];
    return [say("su","我守着这只钟。海上走一刻，山坡那边也少一刻。","listen"),
        say("su","六刻一过，两边的风就都停了。剩下的油只能装回瓶子里。","hand")];
}
function quayMemory(place){
    const night=hasSailed(book.voyage);
    if(place==="tower")return ["那盏灯",night?"昨晚轮到妈妈看见它。今晚轮到岸边守夜的人。":"新灯泡好好的。一会儿，妈妈就要带着小满十岁的第一声笑去外岛了。"];
    if(place==="tree")return ["风里有杏香",night?"树叶朝两边打着转，风从海上来，又绕进风车坡。":"一匣杏派，放在哪条街都一样重。可出了海呢？"];
    if(place==="mill")return ["水声",night?"最早推磨的人，天亮前就得离家。什么时候来吃早饭呢？":"阿穗把送去的那一碟杏派，分给了夜里替班的人。"];
    return ["等一阵风",night?"那头是海堤。有人在堤上等着抬头，看一眼灯鲸。":"不着急。这阵风还要吹好一会儿。"];
}
routes.rota={
    still:true,
    html(s){
        const shift=s.place==="slate";
        const copy=shift?"港口早班九人，晚班九人。合计十八人。旁边用红铅笔添了一句，别忘了最后换班的人。":
            "今天歇业，去码头送船。昨日船餐的订条已经收好，点心也卖完了。";
        return dayBox(shift?"门边的换班表":"今日歇业",'<p>'+copy+'</p>',shoreButton("leave","回街上","back","jade"));
    },
    frame(r,t){const a=village;camera.frame(a.x,a.y+1.1,a.z,a.turn,.33,5.31,.94,.5,.5);country(r,t,a,true,voyageLight())},
    action(id){if(id==="leave")shoreWalk()}
};
