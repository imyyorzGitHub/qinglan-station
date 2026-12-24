shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 core : source_color = vec3(1.,.51,.02);
uniform vec3 umber : source_color = vec3(.533,.132,.01);
uniform vec3 shine : source_color = vec3(1.,.989,.748);
void fragment(){
    float a=clamp(dot(VIEW,NORMAL),0.,1.);
    float light=dot(NORMAL, normalize(vec3(-.361,.518,.775)));
    vec3 amber=mix(umber,core,smoothstep(.34,.94,a));
    float sheen=smoothstep(.916,.984,light);
    ALBEDO=mix(amber,shine,.87*sheen+.119*smoothstep(.982,.997,a));
}
