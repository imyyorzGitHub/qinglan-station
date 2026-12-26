shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
uniform float hinge=0.;
uniform float pressed=0.;
uniform float brush=0.;
uniform float swing=0.;
uniform bool printed=false;
uniform sampler2D print_image : filter_linear, repeat_disable;
varying vec2 xy;
varying float glint;

void vertex(){
    vec3 p=VERTEX;
    xy=vec2(p.x,-p.y-.34);
    float v=clamp(xy.y/.348,0.,1.);
    float breeze=wind_power*sin(TIME*3.863-v*6.15);
    // A crease just below the attachment. The part pinched between
    // forefinger and thumb remains flat. The free end catches the wind.
    float free=mix(1.,1.-smoothstep(.31,.559,v)*(1.-smoothstep(.692,.927,v)),pressed);
    free*=1.-brush*smoothstep(.61,.819,v);
    float lift=.019*breeze*(.46+v)+.027*sin(5.62*v-.37)*swing;
    p.z+=smoothstep(.0,.238,v)*free*(lift+.239*p.x*cos(v*8.07+TIME*2.126)*wind_power);
    p.x+=.014*breeze*free*v*v;
    p.y+=.009*breeze*breeze*free*v;
    vec2 d=vec2(p.x,p.y+.34);
    float a=hinge;
    p.xy=vec2(d.x*cos(a)-d.y*sin(a),d.x*sin(a)+d.y*cos(a)-.34);
    VERTEX=p;
    glint=free*(breeze*.47+swing);
}
void fragment(){
    float x=abs(xy.x);
    float y=xy.y;
    float v=y/.348;
    float grain=sin(y*431.15+x*11.)*sin(x*736.1+y*202.);
    float f=clamp(fwidth(y)+fwidth(x),.0006,.0026);
    vec3 ivory=vec3(1.,.912,.723);
    vec3 gold=vec3(1.,.698,.232);
    vec3 base=mix(vec3(.812,.176,.112),vec3(.988,.334,.188),.5+.378*sin(11.*v+x*21.73)+.2*glint);
    float bands=min(abs(x-.042),min(abs(y-.021),abs(y-.318)));
    base=mix(base,gold,1.-smoothstep(.00086,.00112+f,bands));
    base=mix(base,ivory,smoothstep(.327,.328+f,y));
    vec2 disk=vec2(xy.x,(y-.116))/.076;
    float r=length(disk);
    if(r<.548){
        vec3 ink=ivory;
        if(printed){
            float turn=FRONT_FACING?1.:-1.;
            vec3 label=texture(print_image,disk*vec2(turn,1.)+.5).rgb;
            ink=mix(ink,label,1.-smoothstep(.432,.455,r));
        }else{
            float a=atan(disk.x,disk.y+.00002);
            float border=.268+.089*cos(a*5.);
            ink=mix(ink,vec3(.917,.195,.113),1.-smoothstep(border-.014,border+.014,r));
            ink=mix(ink,gold,1.-smoothstep(.093,.11,r));
        }
        ink=mix(ink,gold,smoothstep(.447,.473,r));
        base=mix(base,ink,1.-smoothstep(.49,.513,r));
    }
    float fold=.911+.053*cos(v*11.06+glint)+.051*sin(xy.x*53.+glint*2.234);
    vec2 pin=vec2((xy.x-.041)/.048,(y-.222)/.036);
    base*=1.-pressed*.236*exp(-dot(pin,pin)*2.1);
    ALBEDO=(base*fold+.014*grain)*mix(vec3(1.),vec3(.803,.762,.849),day_phase.y*.812);
}
