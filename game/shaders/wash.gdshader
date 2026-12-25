shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
#include "res://shaders/atmosphere.gdshaderinc"
// X crosses the hull, Y is the distance travelled when this wave left it.
// The two diverging ridges drift outwards and break apart with age.
varying vec2 position;
void vertex(){
    position=VERTEX.xz;
}
float ink(vec2 u) {
    vec3 p=fract(u.xyx*vec3(.1711,.3177,.12937));
    p+=dot(p,p.zyx+21.9);
    return fract((p.x+p.y)*p.z);
}
float paint(vec2 u) {
    vec2 a=floor(u),r=fract(u);
    r*=r*(3.-2.*r);
    return mix(mix(ink(a),ink(a+vec2(1.,0.)),r.x),mix(ink(a+vec2(0.,1.)),ink(a+vec2(1.)),r.x),r.y);
}
void fragment(){
    float age=UV2.x;
    float force=UV2.y;
    float x=abs(UV.x);
    float t=UV.y+age*.7;
    vec2 sample_at=vec2(UV.x*24.,t*3.1);
    float dab=paint(sample_at);
    float chop=paint(position*vec2(2.33,3.9)+vec2(age*.307,age*.963));
    float line=x-.792+.044*sin(3.97*t+UV.x*1.73)+.129*(chop-.5)+.088*(dab-.5);
    float ridge=1.-smoothstep(.012,.068,abs(line));
    float crest=1.-smoothstep(.003,.043,abs(line-.121));
    float brush=sin(9.07*t+7.5*x+3.4*chop);
    float folded=1.-smoothstep(.0,.104,abs(line+.217+.079*brush));
    float trail=1.-smoothstep(.0,.311,abs(UV.x+.143*(chop-.5)));
    float white=max(max(ridge,.731*crest),max(folded*.69,trail*.786));
    white*=smoothstep(.123,.566,dab+.271*chop-.163*age+.068*brush);
    float wet=(1.-smoothstep(.0,.137,line))*(.41+.24*chop+.14*brush);
    vec3 cold=mix(vec3(.17,.72,.85),vec3(.566,.868,.834),dab);
    vec3 color=mix(cold,vec3(.946,1.,1.),sat(white*1.234));
    color=mix(color,color*vec3(1.,.89,.73),day_phase.y);
    color=mix(color,color*vec3(.463,.717,.977),day_phase.z);
    float a=.337*wet+.873*white;
    a*=(1.-smoothstep(.93,1.,x))*smoothstep(.0,.27,age)*(1.-smoothstep(.93,3.83,age));
    ALBEDO=color;
    ALPHA=sat(a*force);
}
