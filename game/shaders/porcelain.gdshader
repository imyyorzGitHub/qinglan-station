shader_type spatial;
render_mode cull_disabled, fog_disabled, ambient_light_disabled, specular_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
// Copper edge catching a narrow light, hand-oiled wood, hard sugar
// glaze. The pinions, wheels, pennants and wind-up key are rigid.
uniform float evening=0.;
uniform float wind=0.;
uniform float flash=0.;
uniform float intro=0.;
uniform float clock=0.;
uniform float base=138.;
uniform float lens=0.;
uniform vec3 selected=vec3(1.);
varying vec3 pigment;
varying vec3 where;
varying vec3 norm;
varying vec3 eye;
varying vec3 detail;
varying float finish;
varying float varnish;
void vertex(){
    vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    where=w-vec3(0.,base,0.);
    eye=CAMERA_POSITION_WORLD-w;
    norm=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    pigment=to_srgb(COLOR.rgb);
    varnish=UV.x;
    finish=COLOR.a;
    detail=VERTEX;
}
float hash2(vec2 p){
    vec3 h=fract(p.xyx*vec3(.1291,.1567,.1371));
    h+=dot(h,h.yzx+31.74);
    return fract((h.x+h.y)*h.z);
}
float soft(vec2 p){
    vec2 f=fract(p),a=floor(p);
    f=f*f*(3.-2.*f);
    return mix(mix(hash2(a),hash2(a+vec2(1.,0.)),f.x),
               mix(hash2(a+vec2(0.,1.)),hash2(a+vec2(1.)),f.x),f.y);
}
float disk(vec2 q,vec2 r){
    return 1.-smoothstep(.0,1.,dot(q/r,q/r));
}
vec3 reflected(vec3 n,vec3 v,vec3 l,float gloss){
    float a=sat(dot(n,normalize(l+v)));
    float s=pow(a,gloss*1.38)+.4*smoothstep(.98,.995,a);
    float light=sat(dot(reflect(-v,n),normalize(vec3(.9,.31,.19))));
    return vec3(1.,.903,.591)*s+vec3(.65,.914,1.)*.433*pow(light,37.);
}
void fragment(){
    vec3 p=where;
    vec3 n=normalize(norm);
    if(!FRONT_FACING)n=-n;
    vec3 v=normalize(eye);
    vec3 l=normalize(vec3(-.47,.75,.63));
    vec3 d=detail;
    float nl=dot(n,l);
    float ndv=sat(dot(n,v));
    bool gold=abs(finish-.91)<.034;
    bool wood=abs(finish-.74)<.042;
    bool glass=abs(finish-.51)<.041;
    bool lite=abs(finish-.61)<.038;
    bool sea=abs(finish-.24)<.045;
    bool cloth=abs(finish-.36)<.043;
    bool desk=finish<.178;
    float key=smoothstep(-.21,.351,nl)*.7+.3*smoothstep(-.11,1.,nl);
    float sky=smoothstep(-.63,.63,n.y);
    float r=length(p.xz);
    float rim=1.-smoothstep(.013,.347,ndv);
    float bounce=sat(dot(n,normalize(vec3(.71,-.132,-.537))));
    vec3 warm=mix(vec3(.602,.475,.56),vec3(1.199,1.101,.956),key*.839+sky*.161);
    vec3 col=pigment;
    float t=mix(.0,.75,evening);
    if(wood||desk){
        float g=wood?d.y+.5*length(d.xz):p.z;
        float seed=soft(vec2(d.x*26.,g*33.));
        float streak=soft(vec2(d.x*52.,g*839.+d.x*15.434+seed*3.4));
        float broad=soft(vec2(d.x*6.6,g*144.+seed*.691));
        col*=1.+.11*(seed-.49)+.138*(streak-.52)+.107*(broad-.479);
        col+=vec3(.054,.048,.037)*smoothstep(.763,.934,streak);
    }
    if(cloth){
        vec2 threads=d.xz*vec2(1667.,1271.);
        col*=1.+.085*sin(threads.x)*sin(threads.y);
    }
    if(sea){
        vec2 water=d.xz*43.;
        float drift=soft(water+vec2(clock*.17,-clock*.241));
        col=mix(col,vec3(.289,.834,.836),.49*drift);
        col+=.317*smoothstep(.943,.988,cos(30.*drift+wind*3.71))*smoothstep(.63,.96,drift);
    }
    vec3 lit=mix(warm,warm*vec3(.43,.521,.816),t);
    vec3 c=col*lit;
    c+=.112*bounce*vec3(.61,.724,.913);
    float ao=clamp(varnish,.417,1.);
    if(gold){
        vec3 e=reflect(-v,n);
        float stripe=smoothstep(.11,.36,e.y)-smoothstep(.44,.71,e.y);
        c=mix(c,col*vec3(1.,.739,.477)*(.726+.26*sky+.321*sin(e.y*12.3)),.32);
        c+=vec3(1.,.791,.45)*(.108+.29*stripe+.28*rim);
        c+=.576*reflected(n,v,l,57.);
        c-=.113*smoothstep(-.848,-.573,e.y)*(1.-smoothstep(-.426,-.184,e.y));
    }else if(lite){
        vec3 amber=vec3(1.,.68,.256);
        float flicker=.021*sin(clock*1.46+p.x*28.)+.041*flash;
        c=mix(c,mix(pigment,amber,.421+flicker),.22+.734*evening);
        c+=vec3(1.,.812,.36)*(.051+evening*(.267+flicker));
    }else{
        c+=rim*(glass?.137:.062)*vec3(.89,1.,.94);
        c+=(glass?.249:.063)*reflected(n,v,l,glass?49.:72.);
    }
    c*=vec3(.384,.388,.479)+vec3(.616,.612,.521)*ao;
    if(p.y<.0057){
        vec2 q=p.xz;
        float cover=(1.-smoothstep(.347,.398,length(q)))+.673*(1.-smoothstep(.293,.528,length(q-vec2(.094,-.068))));
        cover+=.691*disk(q-vec2(0.,.408),vec2(.244,.099));
        c*=1.-min(.667,cover)*vec3(.78,.886,.799);
        c*=.677+.348*disk(q,vec2(1.09,.78));
        float window=soft(q*3.48-vec2(.0,.017*clock));
        c+=vec3(.109,.071,.036)*smoothstep(.49,.849,window)*(1.-evening);
    }else if(p.y<.163){
        vec2 q=p.xz;
        vec2 square=abs(q);
        float edge=max(square.x,square.y);
        float other=min(square.x,square.y);
        float bush=disk(vec2(edge-.211,other),vec2(.087,.131));
        float cover=max(.746*bush,1.-smoothstep(.071,.178,r));
        float inside=smoothstep(.104,.122,p.y)*(1.-smoothstep(.152,.171,p.y));
        c*=1.-cover*inside*.312;
    }
    float halo=disk(p.xz-selected.xz,vec2(.091,.079));
    c+=vec3(.141,.091,.021)*halo*selected.y;
    if(evening>.001){
        float lantern=1.-smoothstep(.031,.322,distance(p,vec3(.0,.234,.0)));
        c+=vec3(.227,.082,.027)*lantern*evening;
    }
    // A very small dab of dry brush. Keep coloured edges intact.
    c+=(hash2(floor(FRAGCOORD.xy*.86))-.51)*.0131;
    c=clamp(c,vec3(.016),vec3(1.0));
    float cast_part=(lite?.07:desk?.443:cloth?.399:gold?.296:.359)*(1.-.47*evening);
    ALBEDO=c*cast_part;
    EMISSION=c*(1.-cast_part);
}
void light(){
    if(!LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT+=vec3(clamp(ATTENUATION*1.29,.0,1.25));

}
