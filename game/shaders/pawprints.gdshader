shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
varying float strength;
void vertex(){
    strength=INSTANCE_CUSTOM.r;
}
void fragment(){
    ALBEDO=mix(vec3(.392,.212,.104),vec3(.999,.892,.597),smoothstep(.43,.86,strength));
    ALPHA=strength*.839;
}
