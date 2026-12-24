shader_type spatial;
render_mode unshaded;
#include "res://shaders/atmosphere.gdshaderinc"
#include "res://shaders/sightline.gdshaderinc"
varying vec3 point;
// Distant walls keep their pigments as well as window illumination.
// The glass coverage is in the fourth channel. Everything is opaque.
uniform sampler2D masonry : source_color,filter_linear_mipmap,repeat_disable;
varying float haze;
varying vec3 illumination;
varying vec3 pigment;
varying float glazed;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    point=p;
    vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    vec3 ambient=fill_color()*(.914+.109*n.y);
    float light=dapple_light(dot(sun_v,n));
    illumination=ambient+max(vec3(.0),sun_color()-ambient)*light*.896;
    illumination*=.896+.111*smoothstep(.01,.935,p.y);
    pigment=to_srgb(COLOR.rgb);
    haze=mist(distance(p,CAMERA_POSITION_WORLD));
    glazed=.79*day_phase.y+day_phase.z;
}
void fragment(){
    if(follow_view>0. && blocks_hero(point,CAMERA_POSITION_WORLD,FRAGCOORD.xy)){discard;}
    vec3 c=pigment;
    float glow=.0;
    if(COLOR.a>.5){
        vec4 ink=texture(masonry,UV,-.28);
        c=ink.rgb;
        glow=ink.a;
    }
    vec3 lit=c*illumination;
    lit=mix(lit,vec3(1.,.771,.386),min(glow*glazed,1.));
    ALBEDO=mix(lit,mist_color(),haze*(1.-glow*glazed*.33));
}
