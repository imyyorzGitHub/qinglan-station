// A single projection for everything under the same sky. The angle of
// the sun displaces a rooftop's sample relative to the soil below it.
global uniform sampler2D cloud_bank : filter_linear_mipmap, repeat_enable;
global uniform vec4 trade_wind;
float shade_in_breeze(vec3 p, vec3 sun){
    vec2 foot=p.xz-p.y*sun.xz/max(sun.y,.41);
    float density=textureLod(cloud_bank,foot*(1./108.)+trade_wind.xy,0.).r;
    // The small negative margin restores a little warmth in open sun.
    return (density-.084)*trade_wind.z;
}
vec3 change_of_light(float cover){
    return vec3(1.)-vec3(.214,.166,.083)*cover;
}
