shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
// 0 rice paper, 1 brass outlines, 2 stars, 3 eyelid, 4 numbered panes,
// 5,6 pectoral, 7,8 tail flukes, 9,10 open carriage and its lamps.
uniform int layer=0;
uniform sampler2D brush : filter_linear_mipmap,repeat_enable;
uniform vec4 tide=vec4(.0,.0,.0,.0);       // Tail phase, amplitude, bank, expression.
uniform vec4 show=vec4(100.,1.,1.,.0);      // Occupancy, gas pressure, moonlight, cabinet.
uniform float clock=.0;
varying vec3 surface;
varying vec3 n;
varying vec3 look;
varying vec3 dye;
varying vec3 glow;
varying float metal;
varying float size;
varying float lit;
vec2 spin(vec2 p,float a){return vec2(cos(a)*p.x-sin(a)*p.y,sin(a)*p.x+cos(a)*p.y);}
#include "res://shaders/spine.gdshaderinc"
void vertex(){
    vec3 p=VERTEX;
    vec3 normal=NORMAL;
    float side=sign(p.x);
    float energy=tide.y;
    float phi=tide.x;
    bool f=layer==5 || layer==6;
    if(f){
        // Roll and cup at the shoulder. The last few centimetres of the
        // paper keep travelling down once the shoulder is rising again.
        vec3 shoulder=vec3(1.842*side,-.481,1.538);
        float scalar=clamp((abs(p.x)-1.76)*.244,.0,1.);
        vec3 wing=p-shoulder;
        float roll=-.091+.126*sin(phi*.51+.37*side)-.141*cos(phi-.87*scalar)*energy;
        roll-=.225*scalar*energy*sin(.477*phi-.33*scalar);
        roll+=.187*side*tide.z;
        float tilt=.031+scalar*(sin(phi*.518-.39)*.145-tide.z*.176*side);
        wing.yz=spin(wing.yz,tilt);
        wing.xy=spin(wing.xy,roll*side);
        normal.yz=spin(normal.yz,tilt);
        normal.xy=spin(normal.xy,roll*side);
        p=shoulder+wing;
    }else if(layer<9 && p.z<-.68){
        // A whale's tail beats in the dorsal/ventral plane. Preserve the
        // cross-section as a travelling wave propagates along the spine.
        float pitch=flex(p,tide);
        normal.yz=spin(normal.yz,pitch);
        if(layer>=7){
            float wing=smoothstep(.03,3.66,abs(p.x));
            p.y+=wing*energy*(.465*sin(phi-3.281))-.22*wing*tide.z*side;
        }
    }
    if(layer==3){
        p.y=mix(p.y,.395-1.92*pow(abs(p.z-4.588),2.),.993*tide.w);
        p.x-=tide.w*.24*side;
    }
    surface=VERTEX;
    vec3 world=(MODEL_MATRIX*vec4(p,1.)).xyz;
    n=normalize(MODEL_NORMAL_MATRIX*normal);
    look=CAMERA_POSITION_WORLD-world;
    vec3 paper=to_srgb(COLOR.rgb);
    metal=0.;
    glow=vec3(.0);
    dye=paper;
    size=length(MODEL_MATRIX[0].xyz);
    lit=.0;
    if(layer==2 || layer==10){
        float flutter=.81+.19*sin(3.21*VERTEX.z+clock*2.057+VERTEX.x*1.28);
        glow=paper*(layer==10?1.12:.77*flutter);
        lit=1.;
    }
    if(layer==1 || layer==6 || layer==8 || layer==9)metal=1.;
    if(layer==4){
        float id=floor(UV.x);
        // A window has a coloured reveal at its rim and two concentric
        // rings of glass. UV.y was flipped once on export to glTF.
        float k=smoothstep(-.0,.746,show.x-id);
        float lens=1.-step(.37,UV.y);
        float glitter=.964+.036*sin(id*2.34+clock*2.362);
        metal=1.-lens;
        dye=mix(paper,mix(vec3(.054,.157,.222),vec3(1.,.753,.27),k),lens);
        vec3 astral=id>98.1?vec3(.94,.462,.188):vec3(.91,.666,.228);
        glow=k*astral*lens*glitter;
        lit=lens*k;
    }
    VERTEX=p;
}
void fragment(){
    vec3 N=normalize(n);
    vec3 eye=normalize(look);
    if(dot(N,eye)<.0)N=-N;
    float moon=show.z;
    vec3 L=normalize(vec3(-.424,.813,.388));
    float d=dot(N,L);
    float diff=.61+.167*smoothstep(-.352,-.197,d)+.22*smoothstep(-.227,.948,d);
    float edge=1.-abs(dot(N,eye));
    vec3 base=dye;
    float high=smoothstep(-1.81,1.377,surface.y);
    vec3 tone=mix(vec3(1.,.69,.57),vec3(.683,.848,1.074),high);
    vec3 tint=mix(vec3(.954,.953,.938),tone,moon*.82);
    float grain=.0;
    if(layer==0 || layer==5 || layer==7){
        vec2 uv=vec2(surface.z-.37*surface.y,.61*surface.y+surface.x*.511);
        vec3 ink=texture(brush,uv*.346).rgb;
        float fleck=texture(brush,uv*1.153+vec2(.34,.184)).b;
        grain=clamp(.232*(ink.r-.5)+.12*(fleck-.46),-.139,.103);
    }
    // Vellum transmits light in both directions. Warm belly and blue wash
    // blend into the cool sky even when all the riding lights are out.
    float warm=smoothstep(.0,.61,base.r-base.b);
    vec3 col=base*diff*tint;
    if(layer==0 || layer==5 || layer==7){
        col=mix(col,base,.182);
        col+=show.y*(.06+.17*warm)*base*vec3(1.07,.921,.831);
        col+=vec3(.033,.056,.094)*pow(max(.0,edge),2.)*high;
        col+=vec3(.043,.083,.094)*warm*high;
        col*=1.02+grain;
    }
    float shimmer=dot(normalize(eye+L),N);
    col+=metal*smoothstep(.938,.997,shimmer)*vec3(.561,.354,.181)*(.31+.635*warm);
    if(layer==3)col=mix(col,base,.714);
    if(layer==4 || layer==2 || layer==10)col+=glow*show.y;
    col+=pow(max(.0,edge),3.73)*vec3(.131,.176,.208)*(.32+.49*moon);
    ALBEDO=min(col,vec3(1.));
}
