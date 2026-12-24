// 64 horizontal slices. Material planes are sampled a little way into the
// hemisphere that can see the sky, keeping a wall from shading itself.
uniform sampler2D horizon : hint_default_black,filter_linear,repeat_disable;
vec2 slice_coord(vec2 plane,float h){
    vec2 cell=vec2(mod(h,8.),floor(h*.125));
    return (plane+cell)*.125;
}
float corner_shade(vec3 at_world,vec3 normal){
    vec3 p=at_world+normal*.218;
    vec2 uv=clamp(p.xz*(1./72.)+.5,vec2(.002),vec2(.998));
    float h=clamp(p.y*4.+1.5,0.,62.995);
    vec2 a=slice_coord(uv,floor(h));
    vec2 b=slice_coord(uv,floor(h)+1.);
    return mix(texture(horizon,a).r,texture(horizon,b).r,fract(h));
}
