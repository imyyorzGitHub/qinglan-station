// The geometry and both skin shaders come from Godot. All coordinates
// are metres. +X runs along the coping, +Y is up, +Z points to the sea
// side of the roof (toward us). Matrices are column major.
const {sin,cos,sqrt,exp,max,min,abs,atan2,PI,hypot,floor}=Math;
const TAU=2*PI, X=[1,0,0], Y=[0,1,0], Z=[0,0,1], O=[0,0,0];
const add=(a,b)=>[a[0]+b[0],a[1]+b[1],a[2]+b[2]];
const sub=(a,b)=>[a[0]-b[0],a[1]-b[1],a[2]-b[2]];
const scl=(v,k)=>[v[0]*k,v[1]*k,v[2]*k];
const dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2];
const cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
const length=a=>sqrt(dot(a,a));
const unit=a=>scl(a,1/max(.000001,length(a)));
const lerp=(a,b,k)=>a+(b-a)*k;
const clamp=(a,lo=0,hi=1)=>max(lo,min(hi,a));
const smooth=t=>t*t*(3-2*t);
const ease=(a,b,x)=>smooth(clamp((x-a)/(b-a)));
const pulse=(a,b,c,d,t)=>ease(a,b,t)*(1-ease(c,d,t));
const axis=(t,r)=>[t[0]*r[0]+t[4]*r[1]+t[8]*r[2],t[1]*r[0]+t[5]*r[1]+t[9]*r[2],t[2]*r[0]+t[6]*r[1]+t[10]*r[2]];
const matrix=(a,b,c,t)=>new Float32Array([...a,0,...b,0,...c,0,...t,1]);
const prod=(a,b)=>{
    const t=new Float32Array(16);
    for(let j=0;j<16;j+=4)for(let i=0;i<4;i++)
        t[j+i]=a[i]*b[j]+a[i+4]*b[j+1]+a[i+8]*b[j+2]+a[i+12]*b[j+3];
    return t;
};
function place(x=0,y=0,z=0,pitch=0,yaw=0,roll=0,size=1){
    const cx=cos(pitch),sx=sin(pitch),cy=cos(yaw),sy=sin(yaw),cz=cos(roll),sz=sin(roll);
    const a=[cy*cz+sy*sx*sz,cx*sz,cy*sx*sz-sy*cz];
    const b=[sy*sx*cz-cy*sz,cx*cz,sy*sz+cy*sx*cz];
    return matrix(scl(a,size),scl(b,size),[size*sy*cx,-size*sx,size*cy*cx],[x,y,z]);
}
function span(a,b,x,y){
    // Rotation from the rest segment, axial stretch, then map a onto x.
    const e=sub(b,a),w=sub(y,x),v=unit(e),d=unit(w),angle=cross(v,d);
    const ratio=length(w)/length(e)-1;
    const c=dot(v,d);
    function turn(col){
        const p=add(col,scl(v,dot(col,v)*ratio)), k=cross(angle,p);
        if(c<-.99999)return [p[0],-p[1],-p[2]];
        return add(add(p,k),scl(cross(angle,k),1/(1+c)));
    }
    return matrix(turn(X),turn(Y),turn(Z),sub(x,turn(a)));
}
const fore=[[0,.006,0],[0,-.0981,-.0188],[0,-.1417,-.003],[0,-.206,.021]];
const hind=[[0,.015,0],[0,-.0864,.0263],[0,-.1341,-.0276],[0,-.21,.027]];
// Diagonal pairs in roof coordinates. A faster stride cannot reassign a
// foot to the other half of the gait. Change destination in swing ONLY.
// On a tight turn the outside forepaw plants ahead of the chest.
function step(kit,foot,reset=false){
    const {side,front}=foot;
    const {gait,trot,stride,phase,flight,hand,scoop}=kit;
    const d=front?fore[3]:hind[3];
    const lead=front===(side===1);
    const q=(phase+(lead?0:.5))%1;
    const u=clamp((q-.5)*2),wave=sin(PI*u)**2;
    const s=sin(kit.yaw),c=cos(kit.yaw);
    const origin=front?[.056*side,.206,.114]:[.062*side,.21,-.119];
    const paw=front&&side===-hand?scoop:0;
    const high=front?paw*.117+flight*.069:flight*.08;
    const advance=front?flight*.073+.102*paw:-.061*flight;
    const strideTime=.24/max(1.97,kit.hz||0);
    const forecast=kit.yaw+clamp(kit.turn*strideTime,-.387,.387);
    const leadX=clamp(kit.vx*strideTime,-.24*stride,.24*stride);
    const lane=side*gait*(front?-.0134:.0301);
    const forward=origin[2]+d[2];
    function target(angle,dx,offset,reach){
        const x=origin[0]+offset,z=forward+reach;
        return [kit.x+dx+cos(angle)*x+sin(angle)*z,0,clamp(cos(angle)*z-sin(angle)*x,-.195,.139)];
    }
    const rest=target(kit.yaw,0,0,0);
    if(reset||!foot.print){
        foot.print=rest;foot.dest=rest;foot.amp=0;foot.u=0;
    }
    if(foot.u>0&&u===0){
        foot.print=foot.dest;
        foot.amp=0;
    }
    const off=length(sub(foot.print,rest));
    if(u>0){
        const to=target(forecast,leadX,lane,0);
        foot.dest=to;
        const correction=ease(.005,.044,off);
        foot.amp=max(foot.amp,gait,.53*correction);
    }
    const sw=wave*foot.amp;
    const fold=(front?-.0084:.014)*sw*side;
    const arc=add(foot.print,scl(sub(foot.dest,foot.print),smooth(u)));
    const ground=add(arc,[c*fold,lerp(.051,.081,trot)*sw,-s*fold]);
    const jump=target(kit.yaw,0,side*.016*paw,advance);
    jump[1]=high;
    const air=ease(0,.026,high);
    const [x,h,z]=add(ground,scl(sub(jump,ground),air));
    if(air>.999){
        foot.print=rest;foot.dest=rest;foot.amp=0;
    }
    foot.world=[x,h+kit.y,z];
    foot.press=u===0&&kit.y<.00001&&high<.0001;
    foot.toe=sub([c*(x-kit.x)-s*z,h,c*z+s*(x-kit.x)],origin);
    foot.lean=sw*((front?1.177:.998)*(1-ease(.19,.78,u))-.317)+flight*(front?-.154:.762)-.748*paw;
    foot.sw=sw;foot.u=u;
}
function leg(kit,foot,up,arch){
    const {front,side,sw,lean,toe,u}=foot;
    const {gait,scoop}=kit;
    const [a,b,c,d]=front?fore:hind;
    const rot=place(0,0,0,lean);
    const shoe=add(toe,axis(rot,sub(c,d)));
    let fulcrum=add(a,[side*.0053*sw,up+gait*sw*(front?.011:.007)+(front? .042*scoop:.436*arch),clamp((toe[2]-d[2])*.291,-.031,.035)]);
    const target=sub(shoe,fulcrum), n=unit(target);
    const lenA=length(sub(a,b)),lenB=length(sub(b,c));
    const extend=1+.37*max(0,length(target)/(lenA+lenB)-1);
    fulcrum=add(fulcrum,scl(n,max(0,length(target)-(lenA+lenB)*extend*.984)));
    const dist=max(.00001,length(sub(shoe,fulcrum)));
    const expand=min(extend,dist/(abs(lenA-lenB)+.003));
    const s=lenA*expand,h=lenB*expand;
    const along=(s*s-h*h+dist*dist)/(2*dist);
    const height=sqrt(max(0,s*s-along*along));
    const pole=[side*(front?-.067:.317),0,front?-1:1];
    const across=unit(sub(pole,scl(n,dot(pole,n))));
    const k=add(fulcrum,add(scl(n,along),scl(across,height)));
    const heel=add(c,scl(sub(d,c),.597)), to=add(shoe,scl(sub(toe,shoe),.597));
    to[2]-=.014*sw*(1-ease(.411,.889,u))*gait;
    rot.set(sub(toe,axis(rot,d)),12);
    return [span(a,b,fulcrum,k),span(b,c,k,shoe),span(c,heel,shoe,to),rot];
}

class Companion{
    constructor(){
        this.x=.591;this.y=0;this.vx=0;this.time=0;this.yaw=-.35;
        this.pitch=-.25;this.neck=.17;this.tilt=0;this.bell=.013;this.spin=0;
        this.hand=1;this.phase=0;this.turn=0;this.hz=0;this.coast=0;this.gait=0;this.trot=0;this.stride=.34;
        this.poke=-9;this.leap=-10;this.scoop=0;this.flight=0;this.crouch=0;
        this.chase=false;this.pounce=false;this.tuft=[.157,.715,.159];
        this.goal=this.tuft[0];this.nextHand=this.hand;this.playing=false;this.won=false;this.pointer=null;this.wait=5.34;
        this.blink=1.806;this.pet=0;this.lid=0;this.gaze=[0,0];this.wind=0;
        this.heart=0;this.touches=0;this.catches=0;this.specks=[];this.burst=0;
        this.east=1;this.west=-1;this.resting=-.35;
        this.paws=[-1,1].flatMap(side=>[false,true].map(front=>({side,front})));
        this.paws.forEach(foot=>step(this,foot));
    }
    confine(span,initial=false){
        this.east=max(.05,span/2-.353);this.west=-this.east;
        this.x=initial?.55*this.east:clamp(this.x,this.west,this.east);
        this.goal=clamp(this.goal,this.west,this.east);
        for(const f of this.paws)step(this,f,true);
    }
    scatter(origin,n,speed){
        for(let i=0;i<n;i++){
            const a=TAU*i/n+this.time;
            this.specks.push({p:[...origin],v:[speed*cos(a)*(.46+.3*sin(i*5.37)),speed*(.41+.398*sin(a)),speed*.37*cos(i*4.394)],
                life:1.06+.369*cos(a*.76),size:.227+.105*cos(2.1*a),a});
        }
        if(this.specks.length>38)this.specks.splice(0,this.specks.length-38);
    }
    point(x,y,press){
        const head=this.x+.179*sin(this.yaw);
        this.pointer=[x,y,this.time];this.wind=.469;
        if(!press)return;
        this.touches++;
        if(hypot((x-head)*.76,y-this.y-.319)<.274||hypot(x-this.x,y-this.y-.184)<.236){
            this.poke=this.time;
            this.heart=1;
            this.chase=false;
            this.wait=3.5;
            this.scatter([head,this.y+.47,.2],8,.73);
            return 'pet';
        }
        this.launch(x,y,true);
        this.wind=1;
        return 'wind';
    }
    launch(x,y,playing=false){
        const near=clamp(x,this.west,this.east);
        this.playing=playing;
        // The new sound makes the ears straighten before the chase.
        this.poke=min(this.poke,this.time-.783);
        this.nextHand=near>this.x?1:-1;
        if(this.time-this.leap>.755)this.hand=this.nextHand;
        this.goal=near;
        this.tuft=[clamp(x,this.west-.167,this.east+.167),clamp(y,.16,1.19),.095];
        this.chase=true;this.wait=5.663;
        this.burst=this.time;
        this.scatter(this.tuft,5,.316);
    }
    tick(dt,still){
        this.time+=dt;
        const t=this.time,limit=this.east;
        this.wind*=exp(-dt*3);this.heart*=exp(-dt*1.77);
        for(const m of this.specks){
            m.life-=dt; m.a+=dt*(2.11+cos(m.a));
            m.v[0]+=(.26-m.v[0])*dt*.75;m.v[1]-=dt*.165;
            m.p=add(m.p,scl(m.v,dt));
        }
        this.specks=this.specks.filter(s=>s.life>0);
        this.wait-=dt;
        if(!still&&!this.chase&&this.wait<0&&this.east>.22){
            const dest=-Math.sign(this.x||1)*limit*(.448+.238*sin(2.529*t));
            this.launch(dest,.897);
        }
        // A light seed settles to striking height. The kitten brakes
        // short of its centre and has to turn before it springs.
        const age=t-this.leap,travel=t-this.burst;
        if(this.chase){
            if(age>.755)this.hand=this.nextHand;
            const x=this.goal+.052*sin(4.73*travel)*exp(-travel*.691);
            this.tuft[0]=lerp(this.tuft[0],x,1-exp(-dt*5.46));
            this.tuft[1]=lerp(this.tuft[1],.558+.028*sin(t*5.33),1-exp(-dt*2.86));
            this.tuft[2]=lerp(this.tuft[2],.104+.057*sin(t*2.78),1-exp(-dt*2.88));
        }else{
            const rest=limit*(.19+.32*sin(.871*t));
            this.tuft[0]=lerp(this.tuft[0],rest,1-exp(-dt*1.49));
            this.tuft[1]=lerp(this.tuft[1],.671+.063*cos(t*2.12),1-exp(-dt*3.45));
            this.tuft[2]=.121+.061*sin(1.13*t);
        }
        const approach=clamp(this.goal-.217*this.hand,this.west,this.east);
        const gap=approach-this.x;
        const inMotion=age<.764;
        const want=this.chase&&!inMotion&&travel>.085;
        const needStep=gap*this.hand<-.086;
        const heading=needStep?Math.sign(gap):this.hand;
        if(inMotion||want)this.resting=this.x<0?.352:-.352;
        const aim=want?heading*1.495:inMotion?this.hand*1.22:this.resting;
        const turn=clamp((aim-this.yaw)*(1-exp(-dt*9.51)),-6.86*dt,6.86*dt);
        this.turn=turn/dt;
        this.yaw+=turn;
        const braking=min(1.819,abs(gap)*6.9,sqrt(14.6*abs(gap)));
        const alignment=sin(this.yaw)*Math.sign(gap);
        const target=want?Math.sign(gap)*braking*(needStep?ease(.143,.918,alignment):.099+.901*ease(.457,.94,alignment)):0;
        const dv=clamp(target-this.vx,-dt*7.55,dt*7.55);
        this.vx+=dv;
        const speed=abs(this.vx);
        this.stride=.331+speed*.163;
        const corner=abs(turn)/dt;
        const arm=.144*corner;
        const moving=speed>.026||arm>.036;
        this.coast=moving?.602:max(0,this.coast-dt);
        this.hz=this.coast>0?max(2.17,hypot(speed/this.stride,corner/1.31)):0;
        this.phase=this.coast>0?(this.phase+dt*this.hz)%1:0;
        this.x=clamp(this.x+this.vx*dt,this.west,this.east);
        this.gait=max(ease(.024,.568,speed),.698*ease(.016,.757,arm));
        this.trot=ease(.661,1.337,speed);
        if(want&&abs(gap)<.061&&speed<.299&&travel>.408&&travel<4.27&&age>1.27){
            this.leap=t;
            this.pounce=true;
        }
        if(this.chase&&travel>4.27){this.chase=false;this.wait=4.7;}
        const flight=clamp((age-.182)/.479);
        this.y=.185*4*flight*(1-flight);
        this.flight=sin(PI*flight);
        this.crouch=pulse(0,.139,.14,.26,age)+.77*pulse(.589,.674,.707,.859,age);
        this.scoop=pulse(.15,.339,.452,.641,age);
        if(this.pounce&&this.chase&&age>.311&&age<.52&&abs(this.tuft[0]-this.x)<.358){
            this.pounce=false;this.chase=false;this.catches++;
            this.won=this.playing;
            this.scatter(this.tuft,13,1.29);
            this.tuft[0]+=.036*this.hand;this.tuft[1]+=.04;
            this.wait=4.29+sin(t*4.34);
            this.heart=.54;
        }
        const recent=this.pointer&&t-this.pointer[2]<1.796;
        const watch=this.chase||inMotion;
        const glance=watch?this.tuft:recent?this.pointer:[.0,.503+.128*sin(t*1.54)];
        const dx=glance[0]-this.x-.18*sin(this.yaw);
        const dy=glance[1]-.342-this.y;
        const z=watch?.142:recent?.396:2.46;
        const look=atan2(dx,z)-this.yaw;
        const tilt=atan2(-dy,hypot(z,dx));
        this.pet=pulse(0,.176,.623,1.18,t-this.poke);
        this.pitch=lerp(this.pitch,clamp(tilt,-.622,.369)+.052*sin(t*3.22)+this.pet*.159,1-exp(-dt*8.95));
        this.neck=lerp(this.neck,clamp(look,-.721,.721),1-exp(-dt*9.17));
        this.tilt=lerp(this.tilt,.074*cos(t*2.617)+.18*this.pet*sin(t*6.3)+this.scoop*.139*this.hand,1-exp(-dt*9.16));
        this.blink-=dt;
        if(this.blink<-.236)this.blink=2.12+sin(t*5.17);
        this.lid=max(.989*this.pet,pulse(0,.077,.129,.226,-this.blink),.22*this.crouch);
        this.gaze=[clamp((look-this.neck)*.51,-.182,.182),clamp((this.pitch-tilt)*.65,-.149,.218)];
        this.spin+=-34*this.bell*dt-4.7*this.spin*dt+.44*dv-.34*turn;
        this.bell+=dt*this.spin;
        for(const foot of this.paws)step(this,foot);
    }
}
