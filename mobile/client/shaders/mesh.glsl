precision highp float;
attribute vec3 aPos;
attribute vec4 aNormal;
attribute vec4 aColor;
attribute vec2 aUV;
#ifdef GROUP
attribute vec3 aJoint;
uniform mat4 parts[PARTS];
#else
uniform mat4 model;
#endif
uniform mat4 vp;
uniform vec3 eye;
uniform vec4 weather;
uniform vec4 style;
uniform vec4 shadowOrigin;
varying vec3 worldPoint;
varying vec3 n;
varying vec4 pigment;
varying vec2 extra;
varying vec3 surface;
#ifdef SKIN
attribute vec3 aJoint;
uniform vec4 skin[NROWS];
vec3 skin3(vec3 v, int i, float w){
    vec4 p=vec4(v,w);
    return vec3(dot(p,skin[i]),dot(p,skin[i+1]),dot(p,skin[i+2]));
}
#endif
void main(){
#ifdef GROUP
    mat4 model=parts[int(aJoint.x)];
#endif
    vec3 v=aPos;
    vec3 axis=aNormal.xyz/127.;
    float mat=aNormal.w;
    extra=aUV;
#ifdef SKIN
    int a=int(aJoint.x)*3;
    int b=int(aJoint.y)*3;
    v=mix(skin3(v,a,1.),skin3(v,b,1.),aJoint.z/255.);
    axis=mix(skin3(axis,a,0.),skin3(axis,b,0.),aJoint.z/255.);
    extra.y=mat>9.5?extra.y:v.y;
    extra.x=mat>9.5?extra.x:v.x;
#else
    if(style.w==4.0){
        vec2 q=(v.xy-vec2(.0574*sign(v.x),.02863))/vec2(.02482,.02876);
        extra=q;
        mat=17.;
    }
#endif
    vec3 p=(model*vec4(v,1.)).xyz;
    n=normalize(mat3(model)*axis);
    pigment=aColor;
    float edge=0.;
#ifndef SKIN
    if(abs(mat-9.)<1.25 || abs(mat-4.)<.5 || abs(mat-14.)<.5){
        float wind=sin(weather.x*1.77+p.z*1.2+p.y*.72)+.36*cos(3.28*weather.x+p.x*1.66);
        float k=mat==4.?.018:clamp(v.y*.031,.009,.127);
        p+=k*vec3(wind,.37*wind,.33*sin(p.z*1.3+weather.x*2.1));
        pigment.rgb*=1.+.04*wind;
    }
#endif
    worldPoint=p;
    float d=distance(eye,p);
    surface=vec3(mat,d,edge);
    vec4 clip=vp*vec4(p,1.);
#ifdef LINE
    vec3 o=n-normalize(eye-p)*min(dot(n,normalize(eye-p)),.0);
    vec2 dir=(vp*vec4(o,0.)).xy;
    clip.xy+=normalize(dir+vec2(.00001))*style.xy*clip.w;
    clip.z+=.00024*clip.w;
#endif
    gl_Position=clip;
}
