shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, skip_vertex_transform;
#include "res://shaders/spine.gdshaderinc"
// Tiny billboards share anchors with the bulbs on the flexible spine.
// A piece of the intervening roof or a person cuts off the glow.
uniform vec4 tide;
uniform vec4 show;
uniform float clock;
varying vec3 spectral;
void vertex(){
    vec3 point=VERTEX;
    if(point.z<-.68)flex(point,tide);
    float slot=round(COLOR.a*255.)-1.;
    float size=length(MODEL_MATRIX[0].xyz);
    float star=step(102.,slot);
    float lantern=step(100.,slot)-star;
    float brightness=smoothstep(-.0,.752,show.x-slot);
    brightness=mix(brightness,1.,lantern);
    brightness=mix(brightness,.527+.21*sin(point.z*2.143+clock*3.014),star);
    float r=.442+.321*lantern-.145*star+.04*show.w;
    float shiver=1.+.046*sin(point.x*4.77+clock*3.711);
    float pull=.411+.068*lantern;
    float axis=sign(point.x);
    vec3 normal=normalize(vec3(axis,max(.0,point.y)*.813,-.062*point.z+.05));
    vec3 view=(MODELVIEW_MATRIX*vec4(point,1.)).xyz;
    float facing=dot(normalize(MODELVIEW_NORMAL_MATRIX*normal),-normalize(view));
    float blend=mix(smoothstep(.114,.837,facing),1.,lantern);
    float extra=(.82+.24*show.z)*(1.+.395*lantern);
    spectral=mix(vec3(1.,.533,.122),vec3(.488,.956,.989),star);
    if(abs(slot-99.)<.41)spectral=vec3(1.,.392,.123);
    spectral*=.437*shiver*brightness*show.y*extra*blend;
    float lift=clamp(1.-pull*size/max(.068,-view.z),.28,1.);
    VERTEX=(view+vec3((UV*2.-1.)*r,.0)*size)*lift;
}
void fragment(){
    vec2 pos=UV*2.-1.;
    float k=dot(pos,pos);
    float aura=.669*exp(-k*5.37)+.8*exp(-k*28.2);
    ALBEDO=spectral*aura;
    ALPHA=1.-smoothstep(.647,1.,k);
}
