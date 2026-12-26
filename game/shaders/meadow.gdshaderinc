#include "res://shaders/atmosphere.gdshaderinc"
#include "res://shaders/trade_wind.gdshaderinc"
#include "res://shaders/quay_light.gdshaderinc"
#ifdef SOFTWARE
#include "res://shaders/dayfield.gdshaderinc"
#endif
varying vec3 tip_position;
varying vec3 base;
varying vec3 direct;
varying float haze;
uniform bool parlour=false;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    vec3 q=MODEL_MATRIX[3].xyz;
    tip_position=p;
    float w=breeze(q,TIME);
    float tip=COLOR.a;
    vec2 push=p.xz-girl_position.xz;
    float nearby=(1.-smoothstep(.06,.66,length(push)))*step(abs(q.y-girl_position.y),.86);
    if(captain_steps.w>.0){
        vec2 other=p.xz-captain_steps.xz;
        float back=(1.-smoothstep(.02,.54,length(other)))*step(abs(q.y-captain_steps.y),.84);
        nearby+=back;
        push+=other*back;
    }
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
    if(whale_signal.w>.0){
        vec3 n=vec3(.0,1.,.0);
        float pool=lamp_pool(q);
        base=indigo(q,n,base,pool)*(vec3(.621,.696,.902)+pool*vec3(.641,.521,.17));
        base+=two_bells(p,n,base,.05)*1.26;
    }
}
void fragment(){
    vec3 ambient=fill_color()*.968;
    direct=(sun_color()-ambient)*(1.-.536*shade_in_breeze(tip_position,sun_v));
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
