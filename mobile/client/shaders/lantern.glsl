precision highp float;
attribute vec3 aPos;
attribute vec4 aNormal;
attribute vec4 aColor;
attribute vec2 aUV;
uniform mat4 model;
uniform mat4 vp;
uniform vec4 weather;
uniform vec4 style;
uniform vec4 tide;
varying vec3 inkPos;
varying vec3 normal;
varying vec3 world;
varying vec3 paper;
varying vec4 enamel;
vec2 spin(vec2 p,float a){
    return vec2(cos(a)*p.x-sin(a)*p.y,sin(a)*p.x+cos(a)*p.y);
}
#include spinal
void main(){
    vec3 p=aPos;
    vec3 n=aNormal.xyz/127.;
    float l=aNormal.w;
    float s=sign(p.x);
    float phi=tide.x;
    if(l==5.||l==6.){
        vec3 joint=vec3(1.842*s,-.481,1.538);
        float d=clamp((abs(p.x)-1.76)*.244,0.,1.);
        float roll=-.091+.126*sin(phi*.51+.37*s)-.141*cos(phi-.87*d)*tide.y;
        roll-=.225*d*tide.y*sin(.477*phi-.33*d);
        roll=(roll+.187*s*tide.z)*s;
        float tilt=.031+d*(sin(phi*.518-.39)*.145-tide.z*.176*s);
        p-=joint;p.yz=spin(p.yz,tilt);p.xy=spin(p.xy,roll);p+=joint;
        n.yz=spin(n.yz,tilt);n.xy=spin(n.xy,roll);
    }else if(l<9.&&p.z<-.68){
        float pitch=flex(p,tide);
        n.yz=spin(n.yz,pitch);
        if(l>=7.)p.y+=smoothstep(.03,3.66,abs(p.x))*(.465*tide.y*sin(phi-3.281)-.22*tide.z*s);
    }
    if(l==3.){
        float d=p.z-4.588;
        p.y=mix(p.y,.395-1.92*d*d,.993*tide.w);
        p.x-=tide.w*.24*s;
    }
    world=(model*vec4(p,1.)).xyz;
    normal=normalize(mat3(model)*n);
    paper=aColor.rgb;
    inkPos=aPos;
    float metal=(l==1.||l==6.||l==8.||l==9.)?1.:0.;
    float glow=0.;
    if(l==4.){
        float id=floor(aUV.x*100.);
        float lamp=smoothstep(0.,.746,style.x-id);
        float glass=1.-step(.37,aUV.y);
        metal=1.-glass;
        paper=mix(paper,mix(vec3(.054,.157,.222),vec3(1.,.753,.27),lamp),glass);
        glow=glass*lamp*(.965+.035*sin(id*2.34+weather.x*2.362));
    }
    if(l==10.||l==2.)glow=l==10.?1.12:.79*(.81+.19*sin(aPos.z*3.21+weather.x*2.057+1.28*aPos.x));
    enamel=vec4(l,metal,glow,(l==0.||l==5.||l==7.)?1.:0.);
    gl_Position=vp*vec4(world,1.);
}
