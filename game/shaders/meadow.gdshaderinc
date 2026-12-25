#include "res://shaders/atmosphere.gdshaderinc"
#ifdef SOFTWARE
#include "res://shaders/dayfield.gdshaderinc"
varying vec3 tip_position;
#endif
varying vec3 base;
varying vec3 direct;
varying float haze;
uniform bool parlour=false;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    vec3 q=MODEL_MATRIX[3].xyz;
#ifdef SOFTWARE
    tip_position=p;
#endif
    float w=breeze(q,TIME);
    float tip=COLOR.a;
    vec2 push=p.xz-girl_position.xz;
    float nearby=(1.-smoothstep(.06,.66,length(push)))*step(abs(q.y-girl_position.y),.86);
    float d=length(p-CAMERA_POSITION_WORLD);
    haze=mist(d);
    vec3 disp=vec3(w*wind_power*.152,0.,w*.042);
    disp.xz+=normalize(push+vec2(.001))*nearby*.19;
    disp.y-=nearby*.14;
    disp.y-=smoothstep(19.,29.,d)*.51;
    vec3 add=disp*tip;
    VERTEX+=vec3(dot(MODEL_MATRIX[0].xyz,add),dot(MODEL_MATRIX[1].xyz,add),dot(MODEL_MATRIX[2].xyz,add));
    if(parlour&&abs(q.x+4.292)<4.97&&abs(q.z+5.54)<5.23)VERTEX.y-=4.;
    base=COLOR.rgb*(.976+.071*cos(q.x*5.17+q.z*1.29)+.044*w+.064*tip);
}
void fragment(){
    vec3 ambient=fill_color()*.968;
    direct=sun_color()-ambient;
#ifdef SOFTWARE
    ALBEDO=base*(1.-haze)*(ambient+direct*beneath(tip_position))+mist_color()*haze;
#else
    ALBEDO=base*(1.-haze);
    EMISSION=ALBEDO*ambient+mist_color()*haze;
}
void light(){
    DIFFUSE_LIGHT+=direct*ATTENUATION;
#endif
}
