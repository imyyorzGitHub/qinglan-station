shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, fog_disabled;
uniform float power;
void fragment(){
    vec2 q=(UV-.5)*2.;
    float light=1.-smoothstep(.11,1.,dot(q,q));
    ALBEDO=vec3(.074,.041,.083);
    ALPHA=power*light*light;
}
