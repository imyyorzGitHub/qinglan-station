shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
varying vec3 glint;
varying vec3 wind;
void vertex(){
    glint=COLOR.rgb;
    wind=MODELVIEW_NORMAL_MATRIX*NORMAL;
}
void fragment(){
    vec3 n=normalize(wind);
    float fresnel=1.-min(1.,abs(dot(n,VIEW)));
    vec3 pearl=.43*vec3(.731,.983,1.)+.56*sqrt(glint)+.31*fresnel;
    ALBEDO=pearl;
    ALPHA=.43+.43*fresnel;
}
