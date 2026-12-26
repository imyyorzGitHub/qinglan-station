shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
#include "res://shaders/trade_wind.gdshaderinc"
global uniform vec4 whale_signal;
uniform sampler2D leaves : source_color, filter_linear_mipmap, repeat_disable;
uniform float dry=0.;
varying vec3 dye;
varying float haze;
varying float fade;
varying vec3 position;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    position=p;
    float dist=distance(CAMERA_POSITION_WORLD,p);
    float w=breeze(p,TIME);
    float k=clamp(VERTEX.y*.43,.23,1.);
    VERTEX.x+=w*k*.18*wind_power;
    VERTEX.z+=cos(p.z*1.13+TIME*2.3)*k*.045*wind_power;
    VERTEX.y+=w*.074*k*wind_power;
    dye=to_srgb(COLOR.rgb)*(1.04+.044*w);
    dye*=mix(vec3(1.),sun_color(),.85);
    if(whale_signal.w>.0)dye*=vec3(.504,.614,.847);
    haze=mist(dist);
    fade=smoothstep(21.,53.,dist);
}
void fragment(){
    if (PROJECTION_MATRIX[3][3]<.5 && open_view(position,CAMERA_POSITION_WORLD)<screen_dither(FRAGCOORD.xy)){discard;}
    vec4 g=texture(leaves,UV);
    ALPHA=g.a;
    ALPHA_SCISSOR_THRESHOLD=.39-.22*fade;
    vec3 c=g.rgb*dye*vec3(1.12,1.17,1.06);
    c=mix(c,vec3(.93,.663,.286)*(.17+g.g*.92),dry);
    c*=change_of_light(shade_in_breeze(position,sun_v));
    ALBEDO=mix(c,mist_color(),haze);
}
