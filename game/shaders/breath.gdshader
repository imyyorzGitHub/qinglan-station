shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
void vertex(){
    float lap=UV.x;
    float turn=lap*12.+UV.y*6.3+TIME*.54;
    float r=1.+cos(lap*8.3)*.16+sin(UV.y*7.+TIME*.91)*.09;
    VERTEX+=vec3(r*sin(turn),lap*5.79,r*cos(turn));
}
void fragment(){
    float phase=fract(UV.x*2.67-TIME*.417+UV.y*2.56);
    float alpha=pow(max(0.,sin(phase*PI)),2.7);
    ALBEDO=vec3(.966,1.,.897);
    ALPHA=.61*alpha*smoothstep(.0,.09,UV.x)*(1.-smoothstep(.59,1.,UV.x));
}
