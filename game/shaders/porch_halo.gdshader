shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform vec3 pastel=vec3(1.,.481,.137);
uniform float amount=.0;
uniform float twist=.0;
uniform float star=.0;
varying float coverage;
void vertex(){
    vec3 from=MODEL_MATRIX[3].xyz;
    vec3 d=CAMERA_POSITION_WORLD-from;
    float scale=length(MODEL_MATRIX[0].xyz);
    coverage=smoothstep(.246,.928,length(d));
    vec3 forward=normalize(d);
    vec3 a=normalize(cross(vec3(.0,1.,.001),forward));
    mat4 frame=mat4(vec4(a,.0),vec4(cross(forward,a),.0),vec4(forward,.0),vec4(from,1.));
    VERTEX*=scale;
    MODELVIEW_MATRIX=VIEW_MATRIX*frame;
}
void fragment(){
    vec2 p=(UV-.5)*2.;
    float d=dot(p,p);
    if(d>1.)discard;
    float shine=.017*(1.-smoothstep(.12,1.,d))+.046*exp(-7.*d)+.166*exp(-39.*d);
    vec2 ray=mat2(vec2(cos(twist),sin(twist)),vec2(-sin(twist),cos(twist)))*p;
    float x=abs(ray.x*ray.y);
    shine+=star*(.194*exp(-415.*x)+.033*exp(-150.*x))*(1.-smoothstep(.0,.394,d));
    ALBEDO=pastel;
    ALPHA=coverage*amount*shine;
}
