shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
#include "res://shaders/trade_wind.gdshaderinc"
uniform sampler2D trees : source_color, filter_linear_mipmap, repeat_disable;
varying vec3 dye;
varying vec3 object_position;
varying float veil;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    dye=to_srgb(COLOR.rgb);
    veil=mist(length(CAMERA_POSITION_WORLD-p));
    object_position=p;
}
void fragment(){
    vec4 stain=texture(trees,UV,-.582);
    vec2 q=abs(fract(UV*2.)-.5);
    // feather the quadrants at the mip boundary
    float edge=smoothstep(.431,.496,max(q.x,q.y));
    ALPHA=stain.a*(1.-edge);
    ALPHA_SCISSOR_THRESHOLD= .439;
    vec3 hills=vec3(.151,.379,.297)+vec3(.071,.054,.029)*sin(object_position.y*.63+.21*object_position.z);
    float lit=smoothstep(.08,.92,dye.g*.88+stain.g*.46-.343);
    vec3 base=stain.rgb*dye*mix(vec3(1.21,1.18,1.15),vec3(1.234,1.06,.978),day_phase.y);
    base=mix(base,hills,.117);
    base+=sun_color()*.131*lit;
    base=mix(base,base*vec3(.441,.592,.8),day_phase.z);
    float haze=clamp(veil*.677+.034,.199,.806);
    base*=change_of_light(.682*shade_in_breeze(object_position,sun_v));
    ALBEDO=mix(base,mist_color(),haze);
}

