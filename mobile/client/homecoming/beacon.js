// The two light tenders run on cross-channel moorings. Every quantity here
// is in the same chart coordinates as the boat, hit tests and the sea.
const tideLimit=20;
const pilotRocks=[[-.52,3.95,1.11],[.57,-4,1.13],[3.8,-.35,1.18],[-3.63,.4,1.02]];
const fairway=.46;
function pilotCourse(marks){
    const stops=[[0,7.5],[marks[0],2.5],[marks[1],-2.5],[0,-7.5]];
    const legs=[];
    let range=0,first=null;
    for(let i=0;i<3;i++){
        const a=stops[i],b=stops[i+1];
        const dx=b[0]-a[0],dz=b[1]-a[1],length=hypot(dx,dz);
        const leg={a,b,dx,dz,length,heading:atan2(-dz,dx),start:range,end:range+length,rock:-1};
        let entry=1;
        for(let j=0;j<pilotRocks.length;j++){
            const rock=pilotRocks[j],x=rock[0]-a[0],z=rock[1]-a[1];
            // Intersect the full line, then clip the intersection interval.
            // A buoy can be inside a shoal whose centre lies beyond the turn.
            const along=(dx*x+dz*z)/length;
            const across=abs(dx*z-dz*x)/length;
            const R=rock[2]+fairway;
            if(across>=R)continue;
            const half=sqrt(R*R-across*across);
            if(along+half<=0||along-half>=length)continue;
            const collision=max(0,(along-half)/length);
            if(collision<entry){entry=collision;leg.rock=j}
        }
        if(!first&&leg.rock>=0)first={leg:i,rock:leg.rock,at:range+length*entry};
        legs.push(leg);range+=length;
    }
    return {stops,legs,length:range,first,late:range>tideLimit,clear:!first&&range<=tideLimit};
}
// Only used in the reunion, to describe an actual crossing. It never
// moves a buoy or exposes the shortest route while the player is plotting.
let fastestPass=Infinity;
function shortestCrossing(path){
    if(fastestPass===Infinity)for(let a=-5;a<=5;a++)for(let b=-5;b<=5;b++){
        const c=pilotCourse([a,b]);
        if(c.clear)fastestPass=min(fastestPass,c.length);
    }
    return path.clear&&abs(path.length-fastestPass)<1e-7;
}
function coursePoint(path,at){
    const legs=path.legs;
    const k=at<legs[1].start?0:at<legs[2].start?1:2;
    const a=legs[k],u=clamp((at-a.start)/a.length);
    // Align the bow through a turn without cutting the corner of a safe leg.
    let yaw=a.heading;
    if(k>0&&at<a.start+.66)yaw=angleTo(legs[k-1].heading,yaw,ramp(-.66,.66,at-a.start));
    if(k<2&&at>a.end-.66)yaw=angleTo(yaw,legs[k+1].heading,ramp(-.66,.66,at-a.end));
    return {x:a.a[0]+a.dx*u,z:a.a[1]+a.dz*u,yaw,k};
}
// World-space glows. Transparent paint is depth-tested and does not
// occlude the boat. No extra render loop or permanent drawing canvas.
function lampHalo(r,x,y,z,size,power=1){
    if(power<.014)return;
    const pitch=Math.PI*.5-camera.look[4];
    r.disc(trs(x,y,z,camera.yaw,size,pitch),[1.,.613,.197,.44*power]);
    r.disc(trs(x,y,z,camera.yaw,size*.416,pitch),[1.,.923,.539,.88*power]);
}
function lampBand(r,a,b,width,rgb,kind=2,alpha=.83){
    const x=b[0]-a[0],y=b[1]-a[1],z=b[2]-a[2],d=hypot(x,z);
    if(d<.001)return;
    r.disc(trs((b[0]+a[0])*.5,(b[1]+a[1])*.5,(b[2]+a[2])*.5,atan2(x,z),width,-atan2(y,d),0,1,hypot(d,y)*.5),
        [rgb[0],rgb[1],rgb[2],kind+alpha]);
}
function towerGlass(r,t,x,y,z,size,level,turn){
    if(level<.015)return;
    const mid=y+size*9.32;
    r.prop("Fresnel",trs(x,mid-.67*size*level,z,turn,size,0,0,size*level));
    const reach=13*size,dx=cos(turn),dz=sin(turn),spot=[x,mid,z];
    for(const s of [-1,1]){
        lampBand(r,spot,[x+dx*s*reach,mid-.67*size,z+dz*s*reach],size*3.92,[1,.878,.412],3,.54*level);
    }
    lampHalo(r,x,mid,z,size*(3.63+.08*sin(4.2*t)),level);
}
// A real view of the town's existing red-and-white lighthouse in the two
// bookend shots. In the morning the glass does not light.
function beaconView(r,t,age,lit){
    const x=19.061,z=7.061,y=heightAt(x,z);
    const s=centreScreen(40,97,.50,.503);
    const k=book.calm?.53:ramp(0,lit?3.98:3.63,age);
    const scale=min(s.width/7.18,s.height/11.6);
    frameAt(x,y+5.2+1.04*k,z,.928-.38*k,-.034+.147*k,15.34-1.17*k,scale*(.948+.112*k),s);
    country(r,t,null,true,lit?1.562:.419);
    const on=lit?ramp(.61,1.035,age):0;
    towerGlass(r,t,x,y,z,.888,on,1.474+(age-1.271)*(book.calm?.056:1.307));
}
routes.lamp={
    enter(s){cue("evening","harbor",.244);tellOnce(s,fitLine)},
    html(){return skipButton()+'<div class="subtitles" id="lamplight"></div>'},
    frame(r,t,dt,s){
        beaconView(r,t,max(0,s.age-2.637),true);
        if(s.age>3.4&&!s.lit){s.lit=true;playCue("latch",.82);playCue("spark",.724);haptic("medium")}
        if(s.age>4.529&&!s.call){s.call=true;playCue("horn",1.163)}
        tintCurtain(book.calm?0:.62*(1-ramp(0,.3,min(s.age,7.21-s.age))));
        if(s.age>7.222)setStage("pilot");
    },
    hud(s){setText("lamplight",s.age<3.78?"陶叔　"+fitLine.text:s.age<5.?"灯亮了！":"塔上能挪动两盏浮灯。妈妈会沿灯光进港。")},
    action(id){if(id==="skip")setStage("pilot")},leave:endShot
};
function seaMist(r,t,x,y,z,width,height,opacity,phase){
    const d=sin(phase+t*.128);
    r.disc(trs(x+1.372*d,y+.068*cos(phase+t*.363),z,camera.yaw,
        width,Math.PI*.5-camera.look[4],.04*d,1,height),[.634,.779,.883,5+opacity]);
}
function ferryLights(r,t,base){
    for(const side of [-1,1]){
        const v=point(base,side*1.27,2.32,-1.194);
        r.prop("FirstStar",trs(v[0],v[1],v[2],0,9.83));
        lampHalo(r,v[0],v[1],v[2],1.12+.104*sin(t));
        lampBand(r,[v[0],-.32,v[2]],[v[0]-.51,-.371,v[2]-6.716],.803,[1,.736,.34],6,.73);
    }
}
// Outbound mail is still carried to the islands. The two cabin lights
// disappear into the bank of fog and the unused place at the table remains.
function missedCall(r,t,dt,s){
    const a=s.age;
    if(a<5.13){
        const slot=centreScreen(37,69,.5,.457),u=ramp(.17,5.22,a);
        const fit=min(slot.width/12.26,slot.height/9.682);
        frameAt(.7,.957,0,3.081-.14*u,.124-.086*u,16.33+3.89*u,fit,slot);
        r.start(t,1,.869);r.backdrop();vista(r,t);
        const base=trs(-1.36+13.65*u,-.431+.085*sin(t),5.531*u,-.341+.59*u,.983,.019*cos(t),.018*sin(t*.873));
        r.prop("Ferry",base);
        ferryLights(r,t,base);
        for(let i=0;i<6;i++){
            const x=4.62*sin(t*.126+i*2.91);
            seaMist(r,t,x,.397+i*.537,-1.927-.53*i,9.8+2.26*sin(1.79*i),.84+.14*i,.326+.112*u,i*2.66);
        }
        if(!s.horn&&a>3.63){s.horn=true;playCue("horn",.82,.87)}
    }else{
        if(!s.up&&s.line!==sorryLine)tellOnce(s,sorryLine);
        const half=view.land;
        const c=centreScreen(half?46:94,half?108:214,.5,.477);
        const u=book.calm?1:ramp(5.21,9.478,a);
        frameAt(.231,1.265,-.101,.181-.168*u,.173,4.11,
            min(c.width/2.016,c.height/1.524)*(1.14-.14*u),c);
        sunDeck(r,t,true);setPlaces(r,t,false);tablePeople(r,t,dt,s,"empty");
        if(a>7.58&&s.breath===undefined){
            s.breath=a;if(!s.up)playCue("gust1",.281,1.162);
        }
        wicks(r,t,s,true,1,true);
        if(a>8.294)s.tagline="小满　妈妈，这五根我给你留着。";
        if(!s.up&&a>10.78){s.up=true;touchUp()}
    }
    softCut(s,0,5.13);
}
function missedBirthday(s){
    if(!s.up)return '<div class="subtitles postal-line" id="story-line"></div>';
    const p=book.dawn,b=balanceDay(),gap=lampPrice-book.take;
    const message=p.order?"三只甜卷都上了船。湿布底下还压着一团面。":
        b.dough&&!b.fruit?"杏用光了。湿布底下，还压着一团面。":
        !b.dough&&b.fruit?"面团用光了。篮子里剩的 "+b.fruit+" 颗杏，能让哪只面包多卖一点？":
        "外婆把剩下的 "+b.dough+" 团面、"+b.fruit+" 颗杏收了起来。";
    return '<div class="bay-safe"><div class="bay-title"><small>小满十岁这天</small><b>妈妈没赶上生日</b></div>'+rotateButton()+'</div>'+
        '<div class="bay-foot"><div class="bay-letter"><b>邮船开去外岛了。<span>再过一个月，妈妈才能回来。</span></b>'+
        '<div class="bay-gap">实收 '+book.take+' 枚 <i></i> 要筹 '+lampPrice+' 枚 <i></i><em>还差 '+gap+' 枚</em></div>'+
        '<p>'+message+'</p><div class="bay-buttons">'+
        shoreButton("receipt","看这炉的账","book","light")+
        shoreButton("rewind","回到点火前","again","amber")+'</div></div></div>';
}
routes.anchorage={
    enter(s){
        s.up=!!s.revisit;cue("nocturne","harbor",.223);
        if(s.up){s.age=11;s.breath=7.58}else tellOnce(s,onwardLine);
    },
    html:missedBirthday,frame:missedCall,hud:screenLine,leave:endShot,
    action(id){
        if(!stage.up)return;
        if(id==="receipt")showNotes("bill","anchorage");
        if(id==="rewind")rewindMorning();
    }
};

// Camera orientation follows the long axis of the screen. The lighthouses,
// ropes, hull and hit tests are always in chart space, including when the
// host is still portrait and the whole logical field has been rotated.
function soundings(){
    const v=safeFrame(),wide=v.w>v.h*1.12;
    const short=v.h<409,slim=v.w<374;
    // Leave a full fingertip of clearance even at both cable ends on
    // 295px-tall WebViews, where the host can reserve 60px for chrome.
    const low=wide&&v.h<304;
    const top=low?35:short?40:57,foot=wide?(low?67:short?52:66):v.h<539?91:112;
    const height=max(108,v.h-top-foot);
    const slot={x:v.l+v.w*.5,y:v.t+top+height*.5,width:v.w,height};
    const scale=wide?min(v.w/22.2,height/(low?11.3:10.76)):min(v.w/13.55,height/19.72);
    return {slot,scale,wide,short,slim,style:(wide?"sea-wide":"sea-tall")+(short?" sea-short":"")+(slim?" sea-small":"")};
}
function pilotCamera(s){
    const u=soundings();
    frameAt(0,0,-.96,u.wide?Math.PI/2:0,u.wide?.923:1.024,45,u.scale,u.slot);
    s.gauge=u;
    s.rails=[];
    for(let i=0;i<2;i++){
        const z=2.5-5*i,points=[];
        for(let k=-5;k<=5;k++)points.push(camera.project(k,.389,z));
        s.rails.push(points);
    }
}
function coilPoint(rail,p){
    const v=rail[10],w=rail[0],dx=v.x-w.x,dy=v.y-w.y;
    const u=clamp(((p.x-w.x)*dx+(p.y-w.y)*dy)/max(1,dx*dx+dy*dy));
    return {u,dist:hypot(p.x-(w.x+dx*u),p.y-(w.y+dy*u))};
}
function nearestNotch(rail,p){
    let best=0,dist=Infinity;
    for(let i=0;i<11;i++){
        const d=hypot(rail[i].x-p.x,rail[i].y-p.y);
        if(d<dist){best=i;dist=d}
    }
    return best-5;
}
function windLamp(s,i,value,commit=false){
    if(s.help||book.dawn.sent||book.dawn.spend<=0||i<0||i>1)return;
    const marks=book.dawn.marks,v=clamp(round(value),-5,5);
    if(marks[i]!==v){
        marks[i]=v;s.course=pilotCourse(marks);
        s.test=-1;s.blocked=false;s.done=false;
        if(s.age>s.lastClick+.087){
            playCue("cog1",.53,1.056+.045*v);s.lastClick=s.age;
        }
        if(s.course.clear&&!s.chime){s.chime=true;haptic();playCue("ding",.67)}
        if(!s.course.clear)s.chime=false;
        touchUp();
    }
    if(commit)checkpoint();
}
function grabBuoy(p){
    const s=stage;
    if(!s.rails||s.help||book.dawn.sent)return;
    if(p.button&&p.button!=="buoy0"&&p.button!=="buoy1")return;
    const i=p.button?Number(p.button.slice(-1)):
        coilPoint(s.rails[0],p).dist<=coilPoint(s.rails[1],p).dist?0:1;
    const rail=s.rails[i],a=coilPoint(rail,p);
    if(!p.button&&a.dist>max(28,min(55,s.gauge.scale*1.7)))return;
    p.tender=i;p.handled=true;s.hold=i;s.test=-1;s.blocked=false;
    const at=rail[5+book.dawn.marks[i]];
    // Don't let a thumb offset by half a buoy jump to the next mooring.
    const direct=!!p.button||hypot(at.x-p.x,at.y-p.y)<min(23,s.gauge.scale*.66);
    p.off=direct?[at.x-p.x,at.y-p.y]:[0,0];
    if(!direct)windLamp(s,i,nearestNotch(rail,p));
    haptic();touchUp();
}
function dragBuoy(p){
    if(p.tender===undefined||!stage.rails)return;
    const rail=stage.rails[p.tender];
    windLamp(stage,p.tender,nearestNotch(rail,{x:p.x+p.off[0],y:p.y+p.off[1]}));
}
function letGoBuoy(p){
    if(p.tender===undefined)return;
    dragBuoy(p);stage.hold=-1;checkpoint();touchUp();
}
function plotClue(s){
    const c=s.course;
    if(s.blocked)return c.first?"灯光被第"+["一","二","三"][c.first.leg]+"段礁石挡住了。船仍在外湾。":"绕得太远，潮水只够航行 20 里。";
    if(s.test>=0)return "试灯中　·　船停在外湾等信号";
    if(c.clear)return "水路畅通　·　余潮 "+(tideLimit-c.length).toFixed(1)+" 里";
    if(c.late&&!c.first)return "避开礁石了，但赶不上退潮";
    return "拖动两盏浮灯，让航线绕开礁石";
}
function pilotHelp(){
    return dayBox("雾里的引航灯",'<p>站在塔顶，能看清海里的礁石。船上的妈妈只能看见两盏浮灯和塔灯。</p>'+
        '<p>拖动金色浮灯，或点它所在的虚线。小船从外湾出发，沿三段灯光驶进塔下的港口。</p>'+
        '<p class="minor">船身也占地方。灯线擦到白浪圈就不安全。退潮前只够走 20 里。慢慢试，摆灯时潮水不会走。</p>',
        shoreButton("reset-lights","收回浮灯","again","light")+shoreButton("leave","回到塔顶","lamp","jade"),442);
}
function pilotPage(s){
    if(s.help)return pilotHelp();
    const g=soundings(),p=book.dawn,c=s.course;
    const title='<div class="pilot-top"><div class="route-title">'+icon("lamp")+
        (p.sent?"进港中":"灯塔引航")+'</div><i></i>'+
        (p.sent?"":shoreIcon("pilot-help","引航说明","handhelp","jade"))+rotateButton()+'</div>';
    if(p.sent)return '<div class="nautical '+g.style+'">'+title+
        '<div class="below-fog" id="captain-light">灯号已发，船起锚了。</div></div>';
    const handle=(i)=>keyButton("buoy"+i,'<i></i>',"","fixed-point buoy-handle"+(s.hold===i?" lifting":""),
        'id="buoy-'+i+'" aria-label="第'+(i+1)+'盏浮灯，位置 '+(p.marks[i]+6)+'，拖动调整"');
    const label=c.length.toFixed(1);
    return '<div class="nautical '+g.style+'">'+title+
        handle(0)+handle(1)+'<div class="pilot-lower"><div class="pilot-sense">'+
        '<div class="pilot-depth">'+icon("course")+'<span>航程</span><strong'+(c.late?' class="late"':'')+'>'+label+'</strong>'+
        '<small> / '+tideLimit+' 里</small><b>'+(c.first?"遇礁":c.late?"路太长":"可通航")+'</b></div>'+
        '<p aria-live="polite" id="pilot-tip">'+plotClue(s)+'</p></div>'+
        '<div class="pilot-controls">'+shoreIcon("reset-lights","重置浮灯","again","light-dot")+
        shoreButton("signal",c.clear?"发出灯号":"试灯",c.clear?"boat":"lamp",c.clear?"amber":"light")+'</div></div></div>';
}
function signalShip(s){
    const p=book.dawn;
    if(book.story!==4||p.spend<=0||p.sent||s.help||s.test>=0)return;
    const c=s.course=pilotCourse(p.marks);
    if(!c.clear){
        s.test=s.age;s.blocked=false;
        playCue("latch",.566);touchUp();
        return;
    }
    p.sent=true;s.sailing=s.age;
    checkpoint();haptic("medium");playCue("horn",1.23);touchUp();
}
function breezePageAction(id){
    const s=stage,p=book.dawn;
    if(p.sent)return;
    if(id==="reset-lights"){
        s.help=false;
        for(let i=0;i<2;i++)windLamp(s,i,0);
        checkpoint();touchUp();return;
    }
    if(id==="pilot-help"){s.help=true;touchUp();return}
    if(s.help){if(id==="leave"){s.help=false;touchUp()}return}
    if(id==="signal")signalShip(s);
    // Semantic activation for keyboards and assistive controls. The normal
    // touch operation uses the physical cross-cable positions above.
    if(id==="buoy0"||id==="buoy1"){
        const i=Number(id.slice(-1));
        windLamp(s,i,p.marks[i]===5?-5:p.marks[i]+1,true);
    }
}
function seaRocks(r,t){
    for(let i=0;i<pilotRocks.length;i++){
        const [x,z,size]=pilotRocks[i];
        const wash=size+fairway;
        r.disc(trs(x,-.361,z,0,1.72*wash),[.039,.125,.184,.89]);
        r.disc(trs(x,-.324,z,0,1.68*wash),[.768,.949,.845,-.317-.117*sin(t*1.894+i)]);
        r.prop("NightReef",trs(x,-.381+.03*sin(t+i),z,2.353*i,size));
    }
}
function tideLantern(r,t,i,x,z,open,lift,lit=true){
    const h=sin(2.671*t+i*1.76);
    const y=-.361+.089*h+.157*lift;
    const side=x<0?-1:1;
    const u=x+side*open*1.05;
    if(lit)r.disc(trs(u,-.366,z,0,1.233),[1,.713,.26,.556]);
    r.prop("TideBell",trs(u,y,z,.553+i*1.072,1.016+.137*lift,.076*sin(2.745*t),.069*h));
    if(!lit)return;
    const star=y+.75;
    lampHalo(r,u,star,z,1.183+.042*h,.826);
    if(!open)r.disc(trs(x,-.245,z,0,1.573+.107*sin(t*2.51+i)),[1.,.855,.416,-.899]);
}
function seaTowers(r,t,powered){
    const x=0,z=-9.63,y=.144;
    r.prop("LightIsle",trs(x,-.426,z,0,.436));
    r.prop("Beacon",trs(x,y,z,.162,.339));
    towerGlass(r,t,x,y,z,.339,1,1.651+.4*sin(t*.673));
    if(powered)lampBand(r,[x,y+3.16,z],powered,1.26,[1,.888,.573],3,.33);
    // Grassy rocks on the horizon, outside the playable route.
    for(let i=0;i<8;i++){
        const side=i%2===0?1:-1,j=i>>1;
        const v=7.845+1.428*sin(j*4.621+side);
        const a=side*(7.393+j*1.329);
        const q=j<2?-9.38+1.41*i:10.984-1.57*(j-2);
        r.prop("NightReef",trs(a,-.45,q,.361*i,j<2?1.926:.851));
        if(j===1)r.prop("NightReef",trs(side*(v+4),-.58,-7.62,2.641,3.631));
    }
}
function tideWaves(r,t,s){
    const c=s.course,now=book.dawn.sent;
    for(let i=0;i<3;i++){
        const leg=c.legs[i],a=leg.a,b=leg.b;
        const from=[a[0],-.238,a[1]],to=[b[0],-.238,b[1]];
        const ink=leg.rock>=0?[1,.336,.193]:c.late?[1,.787,.388]:[.333,1.,.895];
        lampBand(r,from,to,.553,ink,2,.543);
        lampBand(r,from,to,.206,ink,2,.941);
        const u=mod(t*.403+i*.173,1);
        if(!book.calm)lampBand(r,[a[0]+leg.dx*u,-.185,a[1]+leg.dz*u],
            [a[0]+leg.dx*min(u+.126,1),-.185,a[1]+leg.dz*min(u+.126,1)],.168,[1,1,.874],2,.92);
        if(leg.rock>=0){
            const [x,z,radius]=pilotRocks[leg.rock];
            r.disc(trs(x,-.19,z,0,1.676*(radius+fairway)),[1,.297,.082,-.626-.18*sin(t*2.38)]);
        }
    }
    if(!now)for(let i=0;i<2;i++){
        const z=2.5-i*5;
        lampBand(r,[-5,-.079,z],[5,-.079,z],.071,[1,.934,.698],4,.84);
        for(const x of [-5,5]){
            r.prop("FirstStar",trs(x,-.06,z,0,10));
            r.disc(trs(x,-.12,z,0,.56),[1,.835,.547,-.626]);
        }
    }
}
function giveLight(r,t,dt,s){
    pilotCamera(s);
    const p=book.dawn,path=s.course,moving=p.sent;
    const raw=clamp((s.age-s.sailing)/8.38);
    const routeTime=moving?lerp(raw,ease(raw),.639)*path.length:0;
    const run=coursePoint(path,routeTime);
    r.start(book.calm?3.62:t,1,.613);
    r.backdrop();
    const seaTime=book.calm?0:t;
    seaRocks(r,seaTime);
    // Leave the central fairway unobstructed, even at the edge notches.
    for(const side of [-1,1]){
        const wide=s.gauge.wide;
        seaMist(r,seaTime,wide?-6.816:side*8.61,.17,wide?side*8.62:-6.41,8.68,1.771,.318,3.3*side);
        seaMist(r,seaTime,wide?6.572:side*7.41,.22,wide?side*6.329:5.812,7.89,1.924,.366,2.37*side);
    }
    tideWaves(r,seaTime,s);
    for(let i=0;i<2;i++){
        const z=2.5-i*5;
        const pass=1-ramp(.07,2.942,abs(path.legs[i].end-routeTime));
        // Winches draw the lamps alongside the hull on the way past.
        tideLantern(r,seaTime,i,p.marks[i],z,pass,s.hold===i?1:0);
    }
    seaTowers(r,seaTime,moving?[run.x,.32,run.z]:null);
    const yaw=moving?angleTo(.223,run.yaw,ramp(0,.9,s.age-s.sailing)):.223;
    const ship=trs(run.x,-.335+.038*sin(seaTime*2.27),run.z,yaw,.254,.039*cos(seaTime*1.3),.03*sin(seaTime*1.8));
    const pointAt=(a,b,c)=>point(ship,a,b,c);
    r.disc(trs(run.x,-.325,run.z,yaw,1.93,0,0,1,.911),[.035,.088,.163,.85]);
    if(moving){
        for(const k of [-1,1]){
            lampBand(r,pointAt(1.187,.18,.863*k),pointAt(-6.278,.18,3.1*k),.176,[.772,.962,1],2,.637);
        }
    }
    r.prop("Ferry",ship);
    const pos=pointAt(.162,4.51,.552);
    lampHalo(r,pos[0],pos[1],pos[2],.739,.72);
    if(s.test>=0){
        const threshold=path.first?path.first.at:tideLimit;
        const d=min(threshold,(s.age-s.test)*8.62);
        const q=coursePoint(path,d);
        r.prop("FirstStar",trs(q.x,.134,q.z,0,14.47));
        lampHalo(r,q.x,.1,q.z,1.152);
        if(d>=threshold){
            haptic();playCue("thump",.566);s.test=-1;s.blocked=true;s.splash=s.age;
            touchUp();
        }
    }
    if(s.blocked&&s.age-s.splash<1.413){
        const q=coursePoint(path,path.first?path.first.at:tideLimit);
        const k=clamp((s.age-s.splash)/1.42);
        r.disc(trs(q.x,.372,q.z,0,.4+3.24*k),[1,.561,.223,-.83*(1-k)]);
    }
    if(moving){
        const step=run.k;
        if(step!==s.phrase){
            s.phrase=step;
            if(step>0){
                playCue("tidebell",.758,.9+step*.087);
                haptic();
            }
        }
        if(raw===1)boardFerry();
    }
}
routes.pilot={
    enter(s){
        Object.assign(s,{course:pilotCourse(book.dawn.marks),hold:-1,sailing:0,test:-1,lastClick:-4,blocked:false,phrase:0,help:false});
        cue("evening","harbor",.321);
    },
    html:pilotPage,frame:giveLight,action:breezePageAction,
    down:grabBuoy,move:dragBuoy,up:letGoBuoy,
    cancel(p){if(p.tender!==undefined){stage.hold=-1;checkpoint();touchUp()}},
    hud(s){
        if(s.help)return;
        if(book.dawn.sent){
            setText("captain-light",["灯号已发，船起锚了。","过了第一盏灯。","第二盏也过了，靠岸！"][s.phrase]);
            return;
        }
        if(s.rails)for(let i=0;i<2;i++)positionTag("buoy-"+i,s.rails[i][5+book.dawn.marks[i]]);
    }
};
