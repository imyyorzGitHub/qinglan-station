shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
uniform float width=0.78;
uniform vec3 color = vec3(.235,.125,.128);
void vertex(){
    vec3 n=normalize(MODELVIEW_NORMAL_MATRIX*NORMAL);
    vec4 point=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
    float w=width*min(1.0,2.8/max(.05,point.w));
    point.xy+=normalize(n.xy+vec2(.00001))*w*(2./VIEWPORT_SIZE)*point.w;
    point.z-=.000025*point.w;
    POSITION=point;
}
void fragment(){
    ALBEDO=color;
}
