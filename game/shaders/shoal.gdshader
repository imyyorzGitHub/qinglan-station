shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform sampler2D brush: filter_linear, repeat_enable;
void fragment(){
    vec2 uv=UV;
    float t=uv.x;
    float stroke=uv.y*2.-1.;
    float edge=abs(stroke);
    float ft=texture(brush,vec2(t*1.18-TIME*.331,uv.y*.217)).g;
    float drift=.053*sin(t*19.-TIME*3.32)+.057*(ft-.5);
    float ink=abs(stroke+drift);
    float a=1.-smoothstep(.0,1.,ink);
    float rim=1.-smoothstep(.024,.178,ink);
    float strand=1.-smoothstep(.0,.057,abs(stroke-.415+drift*4.16));
    ALBEDO=mix(vec3(.173,.825,.947),vec3(.894,.542,.219),COLOR.r);
    ALPHA=COLOR.a*(.39*a+.537*rim+.271*strand)*(1.-smoothstep(.73,1.,edge))*(.71+.241*ft);
}
