shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
#include "res://shaders/trade_wind.gdshaderinc"
varying vec3 paint;
void vertex(){
    vec3 plant=MODEL_MATRIX[3].xyz;
    vec3 normal=normalize(MODEL_MATRIX[1].xyz);
    float sun=clamp(.551+.469*abs(dot(normal,sun_v))-.397*shade_in_breeze(plant,sun_v),.0,1.);
    vec3 light=mix(fill_color(),sun_color(),sun);
    paint=INSTANCE_CUSTOM.rgb*COLOR.rgb*light;
    // A thin, cupped edge picks up more of the sky.
    float edge=1.-abs(dot(normal,normalize(CAMERA_POSITION_WORLD-plant)));
    paint=mix(paint,vec3(1.,.969,.82),.146*edge*edge);
}
void fragment(){
    ALBEDO=paint;
}
