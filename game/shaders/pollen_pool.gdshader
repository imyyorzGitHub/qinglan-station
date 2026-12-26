shader_type spatial;
render_mode unshaded,depth_draw_never,cull_disabled;
uniform float clock=.0;
void fragment(){
    vec2 p=UV*2.-1.;
    p.x+=.028*sin(36.*p.y+7.48*clock);
    float d=dot(p,p);
    if(d>1.)discard;
    float glow=exp(-5.2*d);
    float shadow=(1.-smoothstep(.112,.264,d))*.79;
    ALBEDO=mix(vec3(1.,.773,.287),vec3(.123,.343,.357),shadow);
    ALPHA=min(.74,glow*.537+shadow*.68);
}
