shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/atmosphere.gdshaderinc"

varying vec3 pigment;
varying vec3 peel;
varying vec3 facing;
varying vec3 ray;
varying float ripe;

float stipple(vec2 c) {
    vec3 z=fract(c.xyx*vec3(.1031,.1097,.0913));
    z+=dot(z,z.zxy+31.79);
    return fract((z.x+z.y)*z.z);
}
float cheek(vec2 x) {
    vec2 c=floor(x);
    vec2 t=smoothstep(vec2(.0),vec2(1.),fract(x));
    return mix(mix(stipple(c),stipple(c+vec2(1.,.0)),t.x),
               mix(stipple(c+vec2(.0,1.)),stipple(c+1.),t.x),t.y);
}
void vertex() {
    pigment=to_srgb(COLOR.rgb);
    peel=VERTEX*9.81;
    facing=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    ray=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    ripe=smoothstep(.52,.82,COLOR.a);
}
#include "res://shaders/counter.gdshaderinc"
void fragment() {
    if(behind_counter(FRAGCOORD.xy,PROJECTION_MATRIX[3][3])){discard;}
    vec3 n=normalize(facing);
    vec3 eye=normalize(ray);
    float lit=smoothstep(-.37,.38,dot(n,sun_v));
    float facing_up=smoothstep(-.55,.72,n.y);
    float gleam=dot(n,normalize(eye+vec3(-.377,.717,.864)));
    vec2 x=peel.xy+peel.z*vec2(.32,.85);
    float lag=cheek(x*9.422);
    float brush=cheek(x*vec2(21.,42.)+lag*.39);
    float edge=1.-sat(dot(eye,n));
    float aa=1.-smoothstep(.017,.037,length(fwidth(x)));
    float fuzz=cheek(x*174.3+lag*.722);
    vec3 c=pigment*mix(vec3(.731,.545,.568),vec3(1.094,1.063,1.046),.68*facing_up+.363*lit);
    c*=1.+ripe*(.071*(lag-.55)+.074*(brush-.416)+.052*(fuzz-.5)*aa);
    c-=vec3(.035,.167,.069)*ripe*smoothstep(.763,.943,brush)*aa;
    c+=vec3(.38,.206,.09)*edge*edge*ripe;
    float wet=gleam+.018*(brush-.578)+.014*(lag-.411);
    c+=ripe*vec3(1.,.884,.533)*(.13*smoothstep(.94,.99,wet)+.534*smoothstep(.989,.993,wet));
    c*=mix(vec3(1.),vec3(1.067,.843,.66),day_phase.y);
    c=mix(c,c*vec3(.596,.578,.756)+.018,day_phase.z);
    c=mix(c,c*vec3(.858,.886,.997)+.025,sunshower.x*.72);
    ALBEDO=mix(c,mist_color(),mist(length(ray)));
}
