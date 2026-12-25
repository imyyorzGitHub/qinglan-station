shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
// 0 rice paper, 1 brass outlines, 2 stars, 3 eyelid, 4 numbered panes,
// 5,6 pectoral, 7,8 tail flukes, 9,10 open carriage and its lamps.
uniform int layer=0;
uniform vec4 riders=vec4(4.,.0,4.,.0);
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
float oval(vec2 p,vec2 limit){
    vec2 q=p/limit;
    return 1.-smoothstep(.154,1.,dot(q,q));
}
float velvet(vec2 q,float light){
    // Flat-felled seams and tiny honey-coloured saddle stitches.
    vec2 margin=abs(q)-vec2(.303,.188);
    float rim=length(max(margin,vec2(.0)))+min(max(margin.x,margin.y),.0);
    float tuck=1.-smoothstep(.0,.006,abs(rim-.014));
    float edging=1.-smoothstep(.0,.0037,abs(rim+.001));
    float stitch=.5+.5*cos((q.x+q.y)*313.);
    return .11*light*tuck-.166*tuck+.182*edging*smoothstep(.14,.81,stitch);
}
vec3 carriage(vec3 p,vec3 N,vec3 c){
    vec3 offset=vec3(abs(p.x),p.yz);
    vec3 lamp=vec3(.91,3.05,2.86)-offset;
    float dist=length(lamp);
    float beam=dot(normalize(lamp+vec3(.00001)),vec3(N.x*sign(p.x),N.yz));
    float beam1=(.27+.73*smoothstep(-.37,1.,beam))*(1.-smoothstep(.17,1.676,dist));
    float textile=smoothstep(.27,.43,dye.r-dye.b)*(1.-smoothstep(2.599,2.632,p.y));
    vec2 painted=vec2(p.x+.27*p.y,p.z-.641*p.y);
    float g=texture(brush,painted*1.93).b;
    float soft=1.-smoothstep(.002,.007,length(fwidth(painted)));
    float thread=soft*sin(744.*p.z+83.*p.y)*cos(873.*p.x+.796*g);
    float grain=.149*(g-.42)+.039*thread;
    c*=vec3(.896,.851,.895)+grain*textile;
    c+=beam1*dye*vec3(.622,.347,.153)*show.y;
    c+=beam1*vec3(.077,.042,.016);
    float shade=1.;
    if(p.y>2.49 && p.y<2.586 && p.z<2.288 && p.z>1.698 && abs(p.x)<.79){
        float u=smoothstep(2.491,2.558,p.y);
        float edge=velvet(offset.xz-vec2(.4,2.),beam);
        float fade=1.-smoothstep(.001,.021,length(fwidth(painted)));
        c+=vec3(.96,.724,.519)*(edge*u*fade);
        shade*=.76+.24*smoothstep(1.742,2.02,p.z);
        float seat=oval(p.xz-riders.xy-vec2(.018,.054),vec2(.293,.401));
        vec2 cat=spin(p.xz-vec2(riders.z,1.95),riders.w);
        float toes=oval(abs(cat)-vec2(.056,.119),vec2(.06,.071));
        float body=oval(cat,vec2(.21,.325));
        shade*=1.-.529*seat-.288*body-.346*toes;
    }else if(p.y<2.261){
        float heel=oval(p.xz-vec2(riders.x,2.337),vec2(.331,.235));
        float seat=oval(p.xz-vec2(.0,1.85),vec2(1.2,.569));
        shade*=1.-.44*heel-.32*seat;
    }
    return c*mix(vec3(.17,.21,.272),vec3(1.),shade);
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
    if(layer==9)col=carriage(surface,N,col);
    ALBEDO=min(col,vec3(1.));
}
