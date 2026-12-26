shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform float fade=1.;
void fragment(){
    ALBEDO=vec3(.778,.974,.978);
    ALPHA=.621*fade;
}
