// Ground illumination baked from the actual village. Not sampled when
// hardware shadow cascades are in use.
uniform sampler2D day_field : filter_linear_mipmap, repeat_disable;
global uniform vec3 feet;
float beneath(vec3 p){
    vec3 v=texture(day_field,p.xz*.0125+.5).rgb;
    float light=mix(mix(v.r,v.g,smoothstep(.06,.80,day_phase.x)),v.b,day_phase.y);
    vec2 dir=-sun_v.xz;
    vec2 q=p.xz-feet.xz;
    float len=clamp(dot(q,dir)/max(dot(dir,dir),.001),0.,1.34+.78*day_phase.y);
    float depth=length(q-dir*len);
    float footprint=(1.-smoothstep(.107,.356,depth))*(1.-smoothstep(.38,1.54,abs(p.y-feet.y)));
    return light*(1.-.92*footprint);
}
