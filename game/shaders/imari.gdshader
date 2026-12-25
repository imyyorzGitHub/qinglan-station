shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
// A few hard chips of light on glazed enamel. The tiny white hairs use
// the same geometry when held in a clock and when flying over the grass.
uniform bool fruit=false;
uniform vec3 motion;
varying vec3 ink;
varying vec3 v;
varying vec3 n;
varying float kind;
varying vec3 pos;
void vertex(){
    vec3 p=VERTEX;
    pos=p;
    ink=to_srgb(COLOR.rgb);
    kind=COLOR.a;
    if(fruit){
        float silk=smoothstep(.0241,.0334,p.y);
        float wet=clamp(sunshower.x*.93+sunshower.y*.31,0.,1.);
        vec2 width=p.xz;
        p.xz*=1.-silk*.749*wet;
        p.y+=silk*length(width)*.674*wet;
    }else{
        if(kind<.2){
            float hem=1.-smoothstep(-.25,-.132,p.y);
            p.z+=hem*(.028*motion.x+.016*motion.z);
            p.x+=hem*.018*motion.y;
        }
        if(abs(kind-.516)<.011){
            float crown=smoothstep(-.18,.062,p.y);
            p.x+=crown*(.023*motion.y+.005*sin(p.x*38.+motion.x));
            p.z+=crown*(.021*motion.x+.011*sin(p.z*31.+motion.z));
            p.y+=.008*crown*motion.z;
        }
    }
    v=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(p,1.)).xyz;
    n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    VERTEX=p;
}
void fragment(){
    vec3 eye=normalize(v);
    vec3 normal=normalize(n);
    if(!FRONT_FACING)normal=-normal;
    float lit=dot(normal,sun_v);
    float view=max(.0,dot(normal,eye));
    float glaze=smoothstep(.674,.709,kind)*(1.-smoothstep(.791,.85,kind));
    float flick=smoothstep(.904,.979,dot(normal,normalize(sun_v+eye)));
    float warm=smoothstep(-.11,.089,lit)*.66+smoothstep(-.56,.76,normal.y)*.34;
    vec3 coat=ink*mix(vec3(.699,.69,.8),vec3(1.108,1.066,1.003),warm)+vec3(.034,.017,.028);
    float rim=1.-smoothstep(.0,.282,view);
    coat+=rim*mix(vec3(-.069,-.081,-.076),vec3(.102,.104,.097),warm);
    if(glaze>.5){
        float rough=sin(172.*pos.x+136.*pos.z)*sin(142.*pos.y-289.*pos.z);
        float flash=smoothstep(.96,.994,abs(dot(normal.xz,normalize(vec2(.552,.765))))+.012*rough);
        coat+=vec3(1.,.95,.788)*(.052*flash+.159*flick+.146*pow(1.-view,4.))+rough*.013;
        coat-=vec3(.063,.049,.041)*smoothstep(-.431,-.395,-pos.y-.813);
    }
    if(fruit){
        coat=mix(coat,ink*vec3(1.062,1.051,1.017)+.041*rim,smoothstep(.907,.958,kind));
    }
    vec3 light=mix(vec3(1.),vec3(1.123,.894,.778),day_phase.y);
    light=mix(light,vec3(.623,.734,.884),day_phase.z);
    light=mix(light,vec3(.861,.912,.993),.641*sunshower.x);
    ALBEDO=mix(coat*light,mist_color(),mist(length(v)));
}
