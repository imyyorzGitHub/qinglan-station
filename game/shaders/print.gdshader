shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2D print_image : filter_linear_mipmap, repeat_disable;
uniform vec2 fit=vec2(1.);
void fragment(){
    vec2 at=(UV-.5)*fit+.5;
    vec2 edge=min(at,1.-at);
    vec3 image=texture(print_image,at).rgb;
    vec3 cream=vec3(.963,.908,.776);
    float bevel=smoothstep(.0,.02,min(edge.x,edge.y));
    float gleam=smoothstep(.546,.719,UV.x-.38*UV.y)*.038;
    vec3 print_col=(.966*image+cream*.034)*vec3(1.,.984,.938);
    ALBEDO=mix(cream,print_col,bevel)+gleam;
}
