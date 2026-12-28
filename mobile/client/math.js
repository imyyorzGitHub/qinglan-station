// The harbour uses metres, Y up, right-handed. The actor's nose points +Z.
const TAU = Math.PI * 2, RAD = Math.PI / 180;
const {abs, cos, sin, sqrt, pow, floor, ceil, min, max, atan2, round, hypot} = Math;
const clamp = (x,lo=0,hi=1) => max(lo,min(hi,x));
const lerp = (a,b,t) => a+(b-a)*t;
const wrapAngle = x => x-TAU*floor(.5+x/TAU);
const angleTo = (a,b,t) => a+wrapAngle(b-a)*t;
const mod = (n,d) => ((n%d)+d)%d;
const follow = (k,dt) => 1-Math.exp(-k*dt);
const ease = x => x*x*(3-2*x);
const ramp = (a,b,x) => ease(clamp((x-a)/(b-a)));
const pair = (o,p) => hypot(o.x-p.x,o.z-p.z);
const color = hex => {
    const rgb = parseInt(hex,16);
    return [(rgb>>16)/255,(rgb>>8&255)/255,(rgb&255)/255];
};
function dice(seed) {
    let t=seed|0;
    return () => {
        t=(1664525*t+1013904223)>>>0;
        return t/4294967296;
    };
}

const matrices = [];
let cursorM = 0;
function nextM(){
    if(cursorM>=matrices.length)matrices.push(new Float32Array(16));
    return matrices[cursorM++];
}
function product(a,b,out=nextM()){
    for(let j=0;j<16;j+=4){
        const x=b[j], y=b[j+1], z=b[j+2], w=b[j+3];
        out[j]=a[0]*x+a[4]*y+a[8]*z+a[12]*w;
        out[j+1]=a[1]*x+a[5]*y+a[9]*z+a[13]*w;
        out[j+2]=a[2]*x+a[6]*y+a[10]*z+a[14]*w;
        out[j+3]=a[3]*x+a[7]*y+a[11]*z+a[15]*w;
    }
    return out;
}
function trs(x=0,y=0,z=0,yaw=0,size=1,pitch=0,roll=0,sy=size,sz=size){
    const a=sin(yaw), b=cos(yaw), c=sin(pitch), d=cos(pitch), e=sin(roll), f=cos(roll);
    const out=nextM();
    out[0]=(b*f+a*c*e)*size; out[1]=d*e*size; out[2]=(b*c*e-a*f)*size;out[3]=0;
    out[4]=(a*c*f-b*e)*sy; out[5]=d*f*sy; out[6]=(b*c*f+a*e)*sy;out[7]=0;
    out[8]=d*a*sz; out[9]=-c*sz; out[10]=b*d*sz;out[11]=0;
    out[12]=x;out[13]=y;out[14]=z;out[15]=1;
    return out;
}
function point(m,x=0,y=0,z=0){
    return [m[0]*x+m[4]*y+m[8]*z+m[12],
            m[1]*x+m[5]*y+m[9]*z+m[13],
            m[2]*x+m[6]*y+m[10]*z+m[14]];
}
function quatToMatrix(m,q,x,y,z){
    const i=q[0],j=q[1],k=q[2],w=q[3];
    const s=2/max(1e-6,i*i+j*j+k*k+w*w);
    m[0]=1-s*(j*j+k*k);m[1]=s*(i*j+w*k);m[2]=s*(i*k-w*j);m[3]=0;
    m[4]=s*(i*j-w*k);m[5]=1-s*(i*i+k*k);m[6]=s*(j*k+w*i);m[7]=0;
    m[8]=s*(i*k+w*j);m[9]=s*(j*k-w*i);m[10]=1-s*(i*i+j*j);m[11]=0;
    m[12]=x;m[13]=y;m[14]=z;m[15]=1;
}
function slerpFast(m,a,b,t){
    const s = a[0]*b[0]+a[1]*b[1]+a[2]*b[2]+a[3]*b[3]<0 ? -t:t;
    for(let i=0;i<4;i++)m[i]=(1-t)*a[i]+s*b[i];
    for(let i=4;i<7;i++)m[i]=lerp(a[i],b[i],t);
    return m;
}
// Camera dimensions are CSS pixels. The physical resolution may change
// independently under load without displacing a single hit target.
const view = {w:1,h:1,top:0,right:0,left:0,bottom:0,dpr:1,land:false};
class Camera {
    constructor(){
        this.vp=new Float32Array(16);
        this.clip=new Float32Array(24);
        this.sky=new Float32Array(9);
        this.eye=new Float32Array(3);
        this.look=[0,1,0,0,.2,5,1,.5,.5];
    }
    frame(x,y,z,yaw,pitch,r,focal=1,cx=.5,cy=.5){
        const w=view.w,h=view.h;
        this.look=[x,y,z,yaw,pitch,r,focal,cx,cy];
        const f=this.focal=focal*min(h*1.28,max(w*1.06,h*.91));
        this.sx=w*cx; this.sy=h*cy;
        this.yaw=yaw;
        const a=sin(yaw),b=cos(yaw),c=sin(pitch),d=cos(pitch);
        const right=[b,0,-a],up=[-a*c,d,-b*c],back=[a*d,c,b*d];
        this.right=right;this.up=up;this.back=back;
        const t=trs(),m=nextM();
        m.fill(0);
        for(let i=0;i<3;i++){
            this.eye[i]=[x,y,z][i]+back[i]*r;
            t[i*4]=right[i];t[i*4+1]=up[i];t[i*4+2]=back[i];
            this.sky[i]=right[i]*w*.5/f;
            this.sky[i+3]=up[i]*h*.5/f;
            this.sky[i+6]=-back[i]+right[i]*(.5-cx)*w/f+up[i]*(cy-.5)*h/f;
        }
        for(let j=0;j<3;j++)t[12+j]=-t[j]*this.eye[0]-t[4+j]*this.eye[1]-t[8+j]*this.eye[2];
        const n=clamp(r*.037,.023,.245),far=155;
        m[0]=2*f/w;m[5]=2*f/h;m[8]=1-2*cx;m[9]=2*cy-1;
        m[10]=-(far+n)/(far-n);m[11]=-1;m[14]=-2*far*n/(far-n);
        const v=product(m,t,this.vp);
        for(let i=0;i<6;i++){
            const j=i>>1,s=i%2?1:-1;
            const a=v[3]+s*v[j],b=v[7]+s*v[4+j],c=v[11]+s*v[8+j];
            const k=1/sqrt(a*a+b*b+c*c),p=this.clip;
            p[i*4]=a*k;p[i*4+1]=b*k;p[i*4+2]=c*k;p[i*4+3]=(v[15]+s*v[12+j])*k;
        }
    }
    // Quantised extents are part of the asset header. Reject whole objects
    // before decoding, without reading their vertex data from the GPU.
    seesBox(meta,m){
        const lo=meta[2],size=meta[3],half=meta[4]&4?8191.5:2047.5;
        const rx=half*size[0],ry=half*size[1],rz=half*size[2];
        const u=lo[0]+rx,v=lo[1]+ry,w=lo[2]+rz;
        const x=m[0]*u+m[4]*v+m[8]*w+m[12],y=m[1]*u+m[5]*v+m[9]*w+m[13],z=m[2]*u+m[6]*v+m[10]*w+m[14];
        const p=this.clip;
        for(let i=0;i<24;i+=4){
            const a=p[i],b=p[i+1],c=p[i+2];
            const d=a*x+b*y+c*z+p[i+3]+.193; // room for wind at the treetops
            if(d>=0)continue;
            if(d+rx*abs(a*m[0]+b*m[1]+c*m[2])+ry*abs(a*m[4]+b*m[5]+c*m[6])+rz*abs(a*m[8]+b*m[9]+c*m[10])<0)
                return false;
        }
        return true;
    }
    project(x,y,z){
        const m=this.vp, depth=m[3]*x+m[7]*y+m[11]*z+m[15];
        return {x:(1+(m[0]*x+m[4]*y+m[8]*z+m[12])/depth)*view.w*.5,
                y:(1-(m[1]*x+m[5]*y+m[9]*z+m[13])/depth)*view.h*.5,
                depth};
    }
    ray(x,y,at=0){
        const u=(x-this.sx)/this.focal,v=(this.sy-y)/this.focal;
        const dx=u*this.right[0]+v*this.up[0]-this.back[0];
        const dy=v*this.up[1]-this.back[1];
        const dz=u*this.right[2]+v*this.up[2]-this.back[2];
        const r=(at-this.eye[1])/dy;
        if(!(r>0&&r<120))return null;
        return {x:this.eye[0]+dx*r,z:this.eye[2]+dz*r};
    }
    inView(x,y,z,r=1){
        const a=this.eye[0]-x,b=this.eye[1]-y,c=this.eye[2]-z;
        const d=a*this.back[0]+b*this.back[1]+c*this.back[2];
        if(d+r<.035)return false;
        const horiz=this.right[0]*a+this.right[2]*c;
        const vert=this.up[0]*a+this.up[1]*b+this.up[2]*c;
        const ex=r*(1+view.w*.35/this.focal),ey=r*(1+view.h*.35/this.focal);
        return horiz-ex<d*this.sx/this.focal&&horiz+ex>d*(this.sx-view.w)/this.focal&&
               vert-ey<d*(view.h-this.sy)/this.focal&&vert+ey>-d*this.sy/this.focal;
    }
}
const camera=new Camera();
