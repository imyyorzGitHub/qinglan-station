'use strict';
const art={"layout":{"Wheat":[0,68496,25578],"Buckwheat":[119652,133252,5052],"Kitten":[143356,246748,38568],"EarR":[323884,338028,5232],"EarL":[348492,362636,5232],"Stare":[373100,391532,6612],"Paw":[404756,421524,6180],"Hind":[433884,455596,8034],"Plume":[471664,490096,6900],"Ridge_Bisque":[503896,561240,12828],"Primrose_Furnish":[586896,592016,1896],"Primrose_Leaves":[595808,617808,5346],"Holly_Furnish":[628500,633620,1896],"Holly_Leaves":[637412,658132,5226],"Tuft_Glint":[668584,680264,3336]},"coat":["#version 300 es\nprecision highp float;\nprecision highp int;\n\nlayout(location=0) in vec3 point;\nlayout(location=1) in vec3 N;\nlayout(location=2) in float v;\nlayout(location=3) in vec4 COLOR;\nuniform mat4 MODEL_MATRIX, camera;\n#define MODEL_NORMAL_MATRIX mat3(MODEL_MATRIX)\n#define NORMAL N\n#define CAMERA_POSITION_WORLD vec3(0.0,1.2,6.0)\n#define UV vec2(0.,v)\nuniform vec3 feet;\nuniform float flour_dab;\nuniform bool tabby;\nuniform bool plume;\nuniform vec2 whisk;\nuniform vec2 sweep;\nuniform bool spine;\nuniform vec2 arch;\nuniform int limb;\nuniform mat4 upper_leg;\nuniform mat4 lower_leg;\nuniform mat4 stocking;\nuniform mat4 slippers;\nout vec3 p;\nout vec3 face;\nout vec3 ray;\nout vec3 colour;\nout float mask;\nvoid main(){vec3 VERTEX=point;\n\n    vec3 normal=NORMAL;\n    if(limb!=0){\n        float k=1.-UV.y;\n        float elbow=limb==1?smoothstep(.5556,.7556,k):smoothstep(.558,.692,k);\n        float hock=limb==1?smoothstep(.765,.922,k):smoothstep(.689,.813,k);\n        float foot=smoothstep(.891,1.,k);\n        mat4 bend=upper_leg*(1.-elbow)+lower_leg*(elbow-hock)+stocking*(hock-foot)+slippers*foot;\n        VERTEX=(bend*vec4(VERTEX,1.)).xyz;\n        normal=normalize(mat3(bend)*normal);\n    }\n    if(tabby && abs(COLOR.a-.242)<.009){\n        float width=smoothstep(.049,.179,abs(VERTEX.x));\n        VERTEX.y+=width*(.0092*whisk.x+.0061*whisk.y);\n        VERTEX.z+=width*(.0274*whisk.x-.0041*whisk.y);\n    }\n    if(spine){\n        // Hindquarters follow the push-off. Leave the chest and collar\n        // unchanged so the bell and the kitten's nose stay attached.\n        float u=clamp((.111-VERTEX.z)/.291,0.,1.);\n        float t=u*u*(3.-2.*u);\n        float mid=sin(3.141593*u);\n        VERTEX.y+=arch.x*mid;\n        VERTEX.z+=arch.y*t;\n        normal.z+=arch.x*10.796*cos(3.141593*u)*normal.y*step(VERTEX.z,.113);\n    }\n    if(plume){\n        float h=1.-UV.y;\n        float u=smoothstep(.111,.932,h);\n        float phase=sin(h*3.141593);\n        VERTEX.x+=.0574*u*(sweep.x+.741*phase*sweep.y);\n        VERTEX.y+=.0261*u*sweep.y;\n        VERTEX.z+=.0232*u*phase*sweep.x;\n        normal.y-=.251*u*sweep.x*normal.x;\n    }\n    p=VERTEX;\n    face=normalize(MODEL_NORMAL_MATRIX*normal);\n    ray=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(p,1.)).xyz;\n    colour=COLOR.rgb;\n    mask=COLOR.a;\ngl_Position=camera*MODEL_MATRIX*vec4(VERTEX,1.);\n}\n","#version 300 es\nprecision highp float;\nprecision highp int;\n\nout vec4 pixel;\n#define CAMERA_POSITION_WORLD vec3(0.0,1.2,6.0)\nconst vec3 day_phase=vec3(0.,.19,0.);\nconst vec3 sun_v=vec3(-.51,.758,.407);\nconst vec2 sunshower=vec2(0.);\nconst vec3 girl_position=vec3(61.);\nuniform vec3 feet;\nuniform float flour_dab;\nuniform bool tabby;\nuniform bool plume;\nuniform vec2 whisk;\nuniform vec2 sweep;\nuniform bool spine;\nuniform vec2 arch;\nuniform int limb;\nuniform mat4 upper_leg;\nuniform mat4 lower_leg;\nuniform mat4 stocking;\nuniform mat4 slippers;\nin vec3 p;\nin vec3 face;\nin vec3 ray;\nin vec3 colour;\nin float mask;\nfloat dot_seed(vec2 at){\n    vec3 v=fract(at.xyx*vec3(.16171,.15911,.19017));\n    v+=dot(v,v.zyx+23.9);\n    return fract((v.z+v.y)*v.x);\n}\nfloat fuzz(vec2 at){\n    vec2 c=floor(at), f=fract(at);\n    f=f*f*(3.-2.*f);\n    return mix(mix(dot_seed(c),dot_seed(c+vec2(1,0)),f.x),\n               mix(dot_seed(c+vec2(0,1)),dot_seed(c+1.),f.x),f.y);\n}\nvoid main(){\n    vec3 n=normalize(face);\n    vec3 v=normalize(ray);\n    float light=dot(n,sun_v);\n    float view=clamp(dot(v,n),0.,1.);\n    float edge=1.-smoothstep(.079,.336,view);\n    float flash=smoothstep(.5,.949,dot(n,normalize(v+sun_v)));\n    float strands=smoothstep(.942,.98,mask);\n    float enamel=1.-smoothstep(.389,.432,mask);\n    float bell=1.-smoothstep(.164,.211,mask);\n    vec2 grain=vec2(p.x-.41*p.y+.76*p.z,p.z*.212+.96*p.y);\n    float crisp=1.-smoothstep(.0019,.0057,length(fwidth(grain)));\n    float brush=fuzz(53.*grain+.7);\n    float curl=fuzz(grain*vec2(186.,551.)+1.37*brush);\n    vec2 lock=vec2(abs(p.x)+.16*p.z,p.y+.471*abs(p.x));\n    float twist=fuzz(vec2(61.,497.)*lock+vec2(1.47,1.767)*brush);\n    float wool=mix(.697*(brush-.49),.191*brush+.486*curl+.571*twist-.631,crisp);\n    float softness=.61*smoothstep(-.13,.13,light+.226*wool*strands)+.39*smoothstep(-.69,.87,n.y);\n    vec3 glow=mix(vec3(.773,.676,.73),vec3(1.085,1.023,.938),softness);\n    vec3 coat=colour;\n    if(tabby && strands>.85){\n        float h=p.y;\n        float h2=h+.0028*twist;\n        float x=abs(p.x);\n        float w=.0111*smoothstep(.059,.092,h2)*(1.-smoothstep(.108,.141,h2));\n        float a=.0019*(wool+.14)+.00112*sin(h*231.);\n        float centre=smoothstep(.00046,.0026,w)*(1.-smoothstep(w*.64-.0002,w+.00067,abs(p.x+.002*sin(64.*h)+a)));\n        float band=.0097*smoothstep(.072,.098,h2)*(1.-smoothstep(.101,.139,h2));\n        float outer=smoothstep(.00056,.0028,band)*(1.-smoothstep(band*.68-.0002,band+.001,abs(x-(.0413+.304*(h-.096)+a))));\n        float spot=max(centre,outer)*smoothstep(.058,.069,h)*smoothstep(.036,.071,p.z);\n        coat=mix(coat,vec3(.651,.271,.114),spot*.881);\n        float bloom=length((vec2(x,h)-vec2(.073,-.001))*vec2(.727,1.));\n        float blush=(1.-smoothstep(.004,.022,bloom+.004*wool))*smoothstep(.058,.094,p.z);\n        coat=mix(coat,vec3(1.,.53,.401),.361*blush);\n        coat*=1.-.143*(1.-smoothstep(.013,.036,length(vec2(x-.0561,(h-.022)*.821))))*smoothstep(.07,.09,p.z);\n    }\n    vec3 fur=coat*glow+vec3(.032,.019,.034);\n    fur+=strands*vec3(.081,.076,.042)*(wool+.39*flash);\n    fur+=edge*vec3(1.,.74,.47)*smoothstep(.11,.78,n.y+.34*light)*.159;\n    fur-=vec3(.084,.061,.051)*edge*(1.-softness)*.82;\n    if(flour_dab>.001 && p.z>.042 && p.y>.036) {\n        vec2 q=p.xy-vec2(.036,.079);\n        q.y+=.437*q.x;\n        float d=length(q*vec2(.625,1.))+wool*.007;\n        float mark=1.-smoothstep(.008,.019,d);\n        mark=max(mark,1.-smoothstep(.002,.006,length(q-vec2(-.027,.018))));\n        mark=max(mark,1.-smoothstep(.003,.008,length(q-vec2(.023,.006))));\n        fur=mix(fur,vec3(.998,.962,.834)*glow,mark*flour_dab*strands);\n    }\n    vec3 dawn=mix(vec3(1.),vec3(1.095,.923,.81),day_phase.y);\n    dawn=mix(dawn,vec3(.71,.773,.947),day_phase.z);\n    dawn=mix(dawn,vec3(.902,.939,1.025),.64*sunshower.x);\n    // The same soft occlusion under a cheek, a paw and a handful of bread.\n    vec3 shadow=CAMERA_POSITION_WORLD-ray-feet;\n    float close=1.-smoothstep(.165,.486,length(shadow.xz));\n    float under=smoothstep(.553,.964,shadow.y)*(1.-smoothstep(1.139,1.576,shadow.y));\n    fur*=1.-(.079+.064*max(0.,-n.y))*close*under;\n    float glint=flash*(1.-smoothstep(.766,.921,mask));\n    vec3 bead=colour*(.756+.209*view+.084*softness);\n    bead+=vec3(1.,.907,.692)*(.051*glint+.263*bell*step(.813,flash));\n    vec3 c=mix(fur,bead,enamel)*dawn;\n    c=mix(c,vec3(1.,.989,.942),enamel*smoothstep(.89,.92,colour.b));\n    pixel=vec4(c,1.);}\n"],"eyes":["#version 300 es\nprecision highp float;\nprecision highp int;\n\nlayout(location=0) in vec3 point;\nlayout(location=1) in vec3 N;\nlayout(location=2) in float v;\nlayout(location=3) in vec4 COLOR;\nuniform mat4 MODEL_MATRIX, camera;\n#define MODEL_NORMAL_MATRIX mat3(MODEL_MATRIX)\n#define NORMAL N\n#define CAMERA_POSITION_WORLD vec3(0.0,1.2,6.0)\n#define UV vec2(0.,v)\nuniform vec4 expression;\nuniform float pupil;\nuniform bool indoors;\nout vec2 disc;\nout float side;\nout float distance_from_lens;\nout float lid;\nfloat cheek(float x,float h){\n    float top=11.0135+h*(-.7359+h*(.3426+h*(-.0877-.2581*h)));\n    float first=-1.0361+h*(.1523+h*(-.1532-.0056*h));\n    float second=-.252+h*(-.087+.0233*h);\n    float third=-.0057-.0692*h;\n    return top+x*(first+x*(second+x*(third-.0243*x)));\n}\nvoid main(){vec3 VERTEX=point;\n\n    side=sign(VERTEX.x);\n    vec2 q=(VERTEX.xy*100.-vec2(5.74*side,2.863))/vec2(2.482,2.876);\n    disc=q;\n    float outside=q.x*side;\n    float ask=expression.w*side;\n    lid=clamp(expression.z+ask,0.,1.);\n    float smile=smoothstep(.36,1.,lid);\n    float closure=1.-lid;\n    float arch=.908-1.473*q.x*q.x+.23*outside;\n    float y=2.863+(.096+.14*smile)*outside+arch*smile-.477*sin(lid*3.14159);\n    y+=mix(.312,2.877,closure)*q.y;\n    float relief=1.-dot(q,q);\n    float z=cheek(outside,(y-2.863)/2.876)+.114+relief*(.108+.682*closure);\n    z-=.261*(1.-smoothstep(.0,.065,relief));\n    VERTEX.y=y*.01;\n    VERTEX.z=z*.01;\n    distance_from_lens=distance(CAMERA_POSITION_WORLD,(MODEL_MATRIX*vec4(VERTEX,1.)).xyz);\ngl_Position=camera*MODEL_MATRIX*vec4(VERTEX,1.);\n}\n","#version 300 es\nprecision highp float;\nprecision highp int;\n\nout vec4 pixel;\n#define CAMERA_POSITION_WORLD vec3(0.0,1.2,6.0)\nconst vec3 day_phase=vec3(0.,.19,0.);\nconst vec3 sun_v=vec3(-.51,.758,.407);\nconst vec2 sunshower=vec2(0.);\nconst vec3 girl_position=vec3(61.);\nuniform vec4 expression;\nuniform float pupil;\nuniform bool indoors;\nin vec2 disc;\nin float side;\nin float distance_from_lens;\nin float lid;\nfloat spot(vec2 p,vec2 r) {\n    float d=length(p/r);\n    float a=clamp(fwidth(d)*.66,.016,.613);\n    return 1.-smoothstep(1.-a,1.+a,d);\n}\nvoid main() {\n    vec2 q=disc;\n    float outside=q.x*side;\n    float up=1.-lid;\n    vec2 v=q;\n    v.y=v.y*(.12+.88*up)-.28*sin(lid*3.14159)+.336*lid;\n    v-=vec2(-.062*side,.101)+expression.xy;\n    vec3 ink=vec3(.152,.089,.132);\n    vec3 sky=vec3(.109,.319,.274);\n    vec3 honey=vec3(.994,.751,.296);\n    float tone=clamp(.384-.681*v.y-.136*outside,0.,1.);\n    vec3 ring=mix(sky,vec3(.467,.684,.368),smoothstep(.019,.873,tone));\n    ring=mix(ring,honey,smoothstep(.621,1.,tone));\n    ring+=vec3(.128,.123,.093)*spot(v+vec2(.22,.534),vec2(.816,.311));\n    float r=length(v);\n    float threads=sin(atan(v.y,v.x+.00001)*32.+2.1*sin(v.x*12.));\n    ring+=.041*threads*smoothstep(.526,.973,r)*(1.-smoothstep(.01,.11,fwidth(r)));\n    float size=clamp(pupil,.441,.776);\n    float pupil_edge=spot(v,vec2(size,.789));\n    vec3 pool=mix(vec3(.118,.087,.171),vec3(.082,.044,.087),smoothstep(-.71,.17,v.y));\n    vec3 eye=mix(ring,pool,pupil_edge);\n    eye+=vec3(.034,.123,.139)*smoothstep(.074,.65,v.y);\n    // A broken reflection of the sky, then two pinpricks of sunlight.\n    float arc=smoothstep(.036,.124,abs(length((v-vec2(.014,-.206))*vec2(.79,1.))-.769));\n    eye+=vec3(.042,.062,.094)*(1.-arc)*smoothstep(.062,.321,v.y);\n    vec2 sun=v-vec2(-.251,.366);\n    eye=mix(eye,vec3(1.,.989,.874),spot(sun,vec2(.194,.174)));\n    eye=mix(eye,vec3(1.,.934,.706),spot(v-vec2(.304,-.372),vec2(.084,.078)));\n    eye+=vec3(.16,.129,.083)*spot(sun-vec2(.064,.063),vec2(.374,.292));\n    float border=.916-.083*smoothstep(-.531,.927,q.y)-.046*outside-.051*lid;\n    float rim=length(q);\n    float a=clamp(fwidth(rim)*.655,.015,.239);\n    float visible=(1.-smoothstep(border-a,border+a,rim))*smoothstep(.083,.376,up);\n    vec3 frame=mix(ink,vec3(.283,.137,.112),.61*smoothstep(-.154,.811,-q.y));\n    vec3 c=mix(frame,eye,visible);\n    c*=indoors?vec3(.96,.847,.748):mix(vec3(1.),vec3(.82,.794,.9),day_phase.z);\n    pixel=vec4(c,1.);}\n"]};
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

// A second, very small WebGL context. It is owned by this worker and
// released as soon as the first real Godot frame covers the roof.
const basic=[
`#version 300 es
precision highp float;
layout(location=0) in vec3 point;
layout(location=1) in vec3 N;
layout(location=3) in vec4 COLOR;
uniform mat4 MODEL_MATRIX, camera;
uniform float now;
uniform int layer;
out vec3 world, normal, pigment;
void main(){
    vec3 p=point;
    if(layer==2){
        float h=smoothstep(.10,.37,p.y);
        p.x+=.019*h*sin(p.y*7.+now*2.3);
        p.z+=.009*h*sin(p.x*12.+now*3.01);
    }
    vec4 w=MODEL_MATRIX*vec4(p,1.);
    normal=normalize(mat3(MODEL_MATRIX)*N);
    world=w.xyz;
    pigment=COLOR.rgb;
    gl_Position=camera*w;
}`,
`#version 300 es
precision highp float;
precision highp int;
uniform vec3 tabby, pads[4];
uniform float horizon;
uniform int layer;
in vec3 world, normal, pigment;
out vec4 pixel;
float dust(vec2 q){
    vec3 p=fract(q.xyx*vec3(.1031,.1337,.1037));
    p+=dot(p,p.yzx+31.32);return fract((p.x+p.y)*p.z);
}
float grain(vec2 q){
    vec2 f=fract(q),a=floor(q);
    f=f*f*(3.-2.*f);
    return mix(mix(dust(a),dust(a+vec2(1,0)),f.x),mix(dust(a+vec2(0,1)),dust(a+vec2(1.)),f.x),f.y);
}
float penumbra(vec2 p,vec2 size){
    float d=dot(p/size,p/size);
    return 1.-smoothstep(.025,1.,d);
}
void main(){
    if(layer==3){pixel=vec4(min(vec3(1.),pigment*1.18),1.);return;}
    vec3 n=normalize(normal);
    if(!gl_FrontFacing)n=-n;
    vec3 l=normalize(vec3(-.46,.91,.37));
    float light=.77*smoothstep(-.22,.62,dot(n,l))+.23*smoothstep(-.48,.89,n.y);
    vec3 tone=mix(vec3(.642,.596,.657),vec3(1.129,1.042,.914),light);
    vec3 color=pigment*tone;
    if(layer==0){
        vec2 at=world.xz;
        float wood=1.-smoothstep(.167,.196,world.z);
        float streak=grain(vec2(at.x*14.,at.y*127.+sin(at.x*14.)*.28));
        float fleck=grain(at*106.)-.51;
        color+=vec3(.091,.07,.051)*(grain(at*16.)-.49+.64*fleck+wood*.83*(streak-.523));
        float h=tabby.z;
        vec2 c=at-vec2(tabby.x,0);
        vec2 body=vec2(dot(c,vec2(sin(tabby.y),cos(tabby.y))),dot(c,vec2(cos(tabby.y),-sin(tabby.y))));
        float shade=.28*penumbra(c-vec2(.11,-.096)*(1.+h),vec2(.388,.218));
        shade+=.42*penumbra(body-vec2(.028,.0),vec2(.344,.178))*(1.-smoothstep(.0,.22,h));
        // Four small occlusion ellipses follow individual points of support.
        if(abs(c.x)<.41&&abs(at.y)<.3){
            for(int i=0;i<4;i++){
                vec3 paw=pads[i];
                vec2 p=at-paw.xz-vec2(.012,-.009);
                shade+=.583*penumbra(p,vec2(.072,.061))*(1.-smoothstep(0.,.075,paw.y));
            }
        }
        float vase=horizon-abs(at.x);
        shade+=.42*penumbra(vec2(vase-.129,at.y+.08),vec2(.233,.223));
        color*=1.-min(.68,shade)*vec3(.817,.881,.66);
        color+=.036*max(.0,n.y);
    }else{
        color+=vec3(.06,.041,.022)*pow(max(0.,dot(n,normalize(l+vec3(0.,0.,1.)))),11.);
        color*=mix(.744,1.,smoothstep(-.044,.117,world.y));
    }
    pixel=vec4(color,1.);
}`];

let board, gl, bodies, glass, width, height, slow=false, stopped=false;
let awake=0, fence=null;
let t0=0, period=1000/47, camera, opt, kit=new Companion(), frames=0;
const tilt=.204, horizon=.777;
function program(code){
    const pipe=gl.createProgram();
    for (let j=0;j<2;j++){
        const shader=gl.createShader(j?gl.FRAGMENT_SHADER:gl.VERTEX_SHADER);
        gl.shaderSource(shader,code[j]);
        gl.compileShader(shader);
        if(!gl.getShaderParameter(shader,gl.COMPILE_STATUS))throw new Error(gl.getShaderInfoLog(shader));
        gl.attachShader(pipe,shader);
        gl.deleteShader(shader);
    }
    gl.linkProgram(pipe);
    if(!gl.getProgramParameter(pipe,gl.LINK_STATUS))throw new Error(gl.getProgramInfoLog(pipe));
    const uniforms={};
    for(let j=0;j<gl.getProgramParameter(pipe,gl.ACTIVE_UNIFORMS);j++){
        const name=gl.getActiveUniform(pipe,j).name;
        uniforms[name]=gl.getUniformLocation(pipe,name);
    }
    return {pipe,u:uniforms};
}
function mesh(bytes){
    const deck=gl.createBuffer(),dictionary={};
    gl.bindBuffer(gl.ARRAY_BUFFER,deck);
    gl.bufferData(gl.ARRAY_BUFFER,bytes,gl.STATIC_DRAW);
    const triangles=gl.createBuffer();
    gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,triangles);
    gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,bytes,gl.STATIC_DRAW);
    // WebGL requires distinct objects for index and vertex buffers.
    for(const [name,[start,offset,count]] of Object.entries(art.layout)){
        const vao=gl.createVertexArray();
        gl.bindVertexArray(vao);
        gl.bindBuffer(gl.ARRAY_BUFFER,deck);
        gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,triangles);
        for(const [i,n,type,where] of [[0,3,gl.SHORT,0],[1,3,gl.BYTE,6],[2,1,gl.UNSIGNED_BYTE,9],[3,4,gl.UNSIGNED_BYTE,10]]){
            gl.enableVertexAttribArray(i);
            gl.vertexAttribPointer(i,n,type,true,16,start+where);
        }
        dictionary[name]={vao,count,offset};
    }
    gl.bindVertexArray(null);
    return dictionary;
}
function measure(initial=false){
    const ratio=opt.w/opt.h;
    height=min(2.038,max(1.681,2.58/ratio));
    width=height*ratio;
    kit.confine(width,initial);
    const maxH=slow&&!opt.still?492:1170;
    const scale=min(opt.dpr,maxH/opt.h,2150/opt.w);
    board.width=Math.ceil(opt.w*scale);
    board.height=Math.ceil(opt.h*scale);
    gl.viewport(0,0,board.width,board.height);
    const s=sin(tilt),c=cos(tilt);
    camera=matrix([2/width,0,0],[0,2*c/height,-.476*s],[0,-2*s/height,-.476*c],[0,1-2*horizon,0]);
}
function use(effect){
    gl.useProgram(effect.pipe);
    gl.uniformMatrix4fv(effect.u.camera,false,camera);
    return effect.u;
}
function draw(effect,name,model){
    const {vao,count,offset}=bodies[name];
    gl.uniformMatrix4fv(effect.MODEL_MATRIX,false,model);
    gl.bindVertexArray(vao);
    gl.drawElements(gl.TRIANGLES,count,gl.UNSIGNED_SHORT,offset);
}
function ridge(t){
    const u=use(glass.tile);
    gl.disable(gl.CULL_FACE);
    gl.uniform1f(u.now,t);
    gl.uniform1f(u.horizon,width/2);
    gl.uniform3f(u.tabby,kit.x,kit.yaw,kit.y);
    gl.uniform3fv(u['pads[0]'],kit.paws.flatMap(foot=>foot.world));
    gl.uniform1i(u.layer,0);
    const half=Math.ceil((width-.96)/1.92);
    for(let j=-half;j<=half;j++)draw(u,'Ridge_Bisque',place(j*.96));
    for(const side of [1,-1]){
        const origin=place(-side*(width*.5-.099),0,0,0,-.181*side);
        const name=side===1?'Primrose':'Holly';
        gl.uniform1i(u.layer,1);
        draw(u,name+'_Furnish',origin);
        gl.uniform1i(u.layer,2);
        draw(u,name+'_Leaves',origin);
    }
    gl.uniform1i(u.layer,3);
    draw(u,'Tuft_Glint',place(...kit.tuft,.261*sin(t*2.1),.169*t,-.327+.26*sin(t*1.71)-.32*kit.wind,1.29));
    for(const m of kit.specks)draw(u,'Tuft_Glint',place(...m.p,-m.a,m.a+.31,m.a*1.92,m.size*ease(.0,.43,m.life)));
    gl.enable(gl.CULL_FACE);
}
function animal(t){
    const e=use(glass.fur), legBones=['upper_leg','lower_leg','stocking','slippers'];
    const {yaw,x,y,gait,trot,wind,crouch,flight,neck,pitch,tilt,pet,phase,scoop}=kit;
    let stride=TAU*phase;
    const wave=.5-.5*cos(2*stride-2.714);
    const arch=.0054*gait*trot*(1-2*wave);
    const lift=gait*lerp(.002+.007*wave,-.002+.026*wave,trot)+.0033*sin(t*2.97)-.047*crouch+.023*pet;
    const lean=.036*gait*cos(stride+.31)+.101*crouch-.22*scoop-.116*pet;
    const root=place(x,y,0,0,yaw);
    const body=prod(root,place(0,.207+lift,0,lean,.04*gait*sin(stride),.032*gait*sin(stride-1.13)));
    const head=prod(body,place(0,.142,.188,pitch-.47*lean,neck,tilt));
    gl.uniform1i(e.limb,0);
    gl.uniform1i(e.spine,1);
    gl.uniform2f(e.arch,arch,arch*1.34);
    draw(e,'Wheat',body);
    gl.uniform1i(e.spine,0);
    draw(e,'Buckwheat',prod(body,place(0,.065,.234,gait*.111*cos(stride),0,kit.bell+.055*sin(t*3.211))));
    gl.uniform1i(e.plume,1);
    gl.uniform2f(e.sweep,sin(2.296*t+.413)+wind,.62*cos(2.617*t)+.3*pet);
    draw(e,'Plume',prod(body,place(0,.033+arch*.291,-.152+arch*1.3,.2+.14*cos(3.21*t)-.81*gait,.616*sin(t*2.47),.341*cos(t*2.87))));
    gl.uniform1i(e.plume,0);
    gl.uniform1i(e.tabby,1);
    gl.uniform2f(e.whisk,.39*sin(t*2.74)+pet+wind,.63*cos(t*2.56)+wind);
    draw(e,'Kitten',head);
    gl.uniform1i(e.tabby,0);
    for(const s of [-1,1]){
        const flick=.23*max(0,sin(t*4.73+2*s))**12+.27*pet+.187*wind;
        draw(e,s===1?'EarL':'EarR',prod(head,place(.083*s,.091,-.006,.041*pet,.053*s*sin(t*4.17),s*(.039+flick))));
    }
    for(const foot of kit.paws){
        const {front:f,side:s}=foot;
        const poses=leg(kit,foot,lift,arch);
        for(let j=0;j<4;j++)gl.uniformMatrix4fv(e[legBones[j]],false,poses[j]);
        gl.uniform1i(e.limb,f?1:2);
        draw(e,f?'Paw':'Hind',prod(root,f?place(.056*s,.206,.114):place(.062*s,.21,-.119)));
    }
    const eye=use(glass.eye);
    gl.uniform4f(eye.expression,...kit.gaze,kit.lid,0.);
    gl.uniform1f(eye.pupil,.613+.104*ease(.04,.94,kit.heart)+.057*kit.flight);
    draw(eye,'Stare',head);
}
function present(){
    gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
    ridge(kit.time);animal(kit.time);
    gl.bindVertexArray(null);
    if(++frames===1){
        const err=gl.getError();
        if(err)throw new Error('first light '+err);
        awake=performance.now();
        postMessage({event:'ready',software:slow});
    }
}
function frame(now){
    if(stopped)return;
    // Software WebGL shares a CPU with the 3D town. Keep just one
    // pending roof frame, and let the cat idle during a long frame.
    const busy=slow && now-awake>554;
    if(frames===0||now-t0>=(busy?248:period)-1.3){
        if(fence){
            if(gl.clientWaitSync(fence,0,0)===gl.TIMEOUT_EXPIRED){
                self.requestAnimationFrame(frame);
                return;
            }
            gl.deleteSync(fence);
            fence=null;
        }
        const seconds=clamp((now-t0)*.001,.0,busy ? .041 : .077);
        t0=now;
        let left=seconds;
        const before=kit.catches;
        while(left>1e-5){
            const dt=min(.0125,left);
            kit.tick(dt,opt.still);
            left-=dt;
        }
        if(before!==kit.catches)postMessage({event:'caught',playing:kit.won});
        present();
        if(slow&&!opt.still){
            fence=gl.fenceSync(gl.SYNC_GPU_COMMANDS_COMPLETE,0);
            gl.flush();
        }
    }
    if(!opt.still)self.requestAnimationFrame(frame);
}
async function boot(msg){
    board=msg.board;
    opt=msg.options;
    gl=board.getContext('webgl2',{antialias:true,depth:true,alpha:true,premultipliedAlpha:true,preserveDrawingBuffer:false,powerPreference:'low-power'});
    if(!gl)throw new Error('no WebGL2 on the eaves');
    const response=await fetch('sill.bin'+self.location.search);
    if(!response.ok)throw new Error('roof '+response.status);
    const bytes=await response.arrayBuffer();
    if(stopped)return;
    const info=gl.getExtension('WEBGL_debug_renderer_info');
    slow=!!info&&/swiftshader|llvmpipe|softpipe|software rasterizer/i.test(String(gl.getParameter(info.UNMASKED_RENDERER_WEBGL)));
    period=slow?1000/20:1000/60;
    measure(true);
    bodies=mesh(bytes);
    glass={fur:program(art.coat),eye:program(art.eyes),tile:program(basic)};
    gl.clearColor(0,0,0,0);
    gl.enable(gl.DEPTH_TEST);
    gl.enable(gl.CULL_FACE);
    gl.depthFunc(gl.LEQUAL);
    gl.frontFace(gl.CCW);
    t0=performance.now();
    frame(t0);
}
onmessage=({data:m})=>{
    if(m.task==='boot'){
        boot(m).catch(err=>postMessage({event:'fallback',reason:String(err)}));
    }else if(m.task==='leave'){
        stopped=true;
        if(fence)gl.deleteSync(fence);
        if(gl)gl.getExtension('WEBGL_lose_context')?.loseContext();
        self.close();
    }else if(!stopped){
        awake=performance.now();
        if(m.task==='size'){
            opt=m.options;
            if(!glass)return;
            measure(false);
            if(opt.still)present();
        }else if(glass&&m.task==='point'&&!opt.still){
            const response=kit.point((m.x-.5)*width,(horizon-m.y)*height/cos(tilt),m.press);
            if(response)postMessage({event:response});
        }
    }
};
