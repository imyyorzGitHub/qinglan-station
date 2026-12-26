shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/atmosphere.gdshaderinc"
uniform vec3 under_roll=vec3(0.,.0,.0);
uniform vec3 beneath=vec3(.0,.0,.0);
uniform vec3 rack=vec3(.0);
uniform vec3 dish_a=vec3(.0);
uniform vec3 dish_b=vec3(.0);
uniform vec3 fingers_a=vec3(-.18,.0,.0);
uniform vec3 fingers_b=vec3(.18,.0,.0);
varying vec3 tone;
varying vec3 local;
varying vec3 point;
varying vec3 eye;
varying vec3 facing;
float fleck(vec2 p) {
    vec3 x=fract(p.xyx*vec3(.1671,.1319,.1271));
    x+=dot(x,x.yzx+29.93);
    return fract(x.z*(x.x+x.y));
}
float flour(vec2 q) {
    vec2 p=floor(q);
    vec2 t=smoothstep(vec2(.0),vec2(1.),fract(q));
    return mix(mix(fleck(p),fleck(p+vec2(1.,.0)),t.x),mix(fleck(p+vec2(.0,1.)),fleck(p+1.),t.x),t.y);
}
void vertex() {
    tone=to_srgb(COLOR.rgb);
    local=VERTEX;
    point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    eye=CAMERA_POSITION_WORLD-point;
    facing=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
#include "res://shaders/counter.gdshaderinc"
void fragment() {
    if(behind_counter(FRAGCOORD.xy,PROJECTION_MATRIX[3][3])){discard;}
    vec3 n=normalize(facing);
    vec2 t=local.xz;
    float s=smoothstep(-.19,.483,dot(n,sun_v));
    vec2 u=t*vec2(18.,73.);
    float pocket=flour(u*vec2(.49,.251));
    float grain=flour(u*vec2(.9,2.7)+vec2(.0,pocket*2.13));
    float lines=flour(u*vec2(1.71,4.69)+.391*grain);
    vec3 c=tone*(.93+.095*grain-.071*(lines-.49)+.086*(pocket-.5))*(.73+.28*s);
    vec2 center=t+vec2(.0,.037);
    vec2 dust=center*vec2(.77,1.);
    float stroke=length(dust)+.023*(grain-.54)+.047*(pocket-.38);
    float allpurpose=1.-smoothstep(.07,.18,stroke);
    float aa=1.-smoothstep(.0021,.0051,length(fwidth(t)));
    float stipple=flour(t*517.);
    float spray=smoothstep(.66,.856,stipple);
    float ring=1.-smoothstep(.0,.016,abs(stroke-.126));
    vec3 mica=vec3(1.,.912,.759);
    float coating=allpurpose*(.288+.58*(grain-.413)+aa*spray+.47*ring*pocket);
    coating+=.483*aa*spray*smoothstep(.485,.86,lines);
    c=mix(c,mica,clamp(coating,.0,.82));
    float shadow=0.;
    vec3 a=point-beneath;
    float z=1.-smoothstep(.089,.141,length(a.xz));
    shadow+=z*(1.-smoothstep(.046,.145,abs(a.y)))*.472;
    vec3 b=point-under_roll;
    float roller=1.-smoothstep(.0,.071,length(vec3(max(abs(b.x)-.193,.0),abs(b.y)*.245,abs(b.z))));
    shadow+=roller*(1.-smoothstep(.055,.214,abs(b.y)))*.545;
    shadow+=.296*(1.-smoothstep(.015,.137,min(distance(point,fingers_a),distance(point,fingers_b))));
    float rim=min(distance(point,dish_a),distance(point,dish_b));
    shadow+=.638*(1.-smoothstep(.039,.089,rim));
    vec3 slot=abs(point-rack);
    float edge=length(max(slot-vec3(.171,.011,.032),vec3(.0)));
    shadow+=.527*(1.-smoothstep(.0,.044,edge));
    c*=1.-vec3(.741,.892,.872)*min(.742,shadow);
    c*=mix(vec3(1.),vec3(1.061,.881,.752),day_phase.y);
    c=mix(c,c*vec3(.71,.729,.809)+.02,day_phase.z);
    ALBEDO=mix(c,mist_color(),mist(length(eye)));
}
