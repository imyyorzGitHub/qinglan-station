shader_type spatial;
render_mode unshaded,cull_back;
#include "res://shaders/atmosphere.gdshaderinc"
#include "res://shaders/trade_wind.gdshaderinc"
global uniform vec4 whale_signal;
uniform sampler2D studies : source_color, filter_linear_mipmap, repeat_disable;
varying float haze;
varying vec2 tile;
varying vec3 tone;
void vertex(){
    tile=vec2(UV2.x,INSTANCE_CUSTOM.r);
    vec3 base=MODEL_MATRIX[3].xyz;
    float r=max(.13,length(MODEL_MATRIX[0].xyz));
    float w=sin(base.x*.612+base.z*.94-TIME*1.81);
    float edge=smoothstep(-.24,.34,VERTEX.y);
    VERTEX.x+=edge*.019*w*wind_power;
    vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    float incidence=dot(n,normalize(CAMERA_POSITION_WORLD-base));
    VERTEX*=INSTANCE_CUSTOM.g*step(.19,incidence);
    haze=mist(distance(CAMERA_POSITION_WORLD,base)-.19*r);
    tone=mix(vec3(1.),vec3(1.117,.887,.734),day_phase.y);
    tone=mix(tone,vec3(.56,.645,.965),day_phase.z);
    tone*=change_of_light(.791*shade_in_breeze(base,sun_v));
    if(whale_signal.w>.0)tone*=vec3(.598,.662,.882);
}
void fragment(){
    vec2 atlas=(UV+tile)/vec2(5.,7.);
    vec4 ink=texture(studies,atlas,-.53);
    ALPHA=ink.a;
    ALPHA_SCISSOR_THRESHOLD=.399;
    ALBEDO=mix(ink.rgb*tone,mist_color(),haze);
}
