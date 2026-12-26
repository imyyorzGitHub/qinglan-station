shader_type spatial;
render_mode unshaded;
#include "res://shaders/atmosphere.gdshaderinc"
varying vec3 pigment;
varying vec3 face;
varying vec3 location;
void vertex(){
    location=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    pigment=to_srgb(COLOR.rgb);
}
void fragment(){
    vec3 n=normalize(face);
    vec3 v=normalize(CAMERA_POSITION_WORLD-location);
    float l=dot(n,normalize(vec3(.529,.726,.689)));
    float line=clamp(dot(v,n),0.,1.);
    float softness=smoothstep(-.292,.113,l);
    float warm=day_phase.x;
    vec3 tone=pigment*mix(vec3(.858,.718,.763),vec3(1.047,.982,.94),softness);
    tone*=.961+.053*max(l,0.);
    float blouse=smoothstep(.742,.92,pigment.b);
    tone=mix(tone,pigment*mix(vec3(.708,.596,.683),vec3(1.016,1.012,.981),softness),blouse*.647);
    tone*=mix(vec3(1.),vec3(1.012,.966,.911),warm*(1.-.623*blouse));
    tone+=vec3(.098,.062,.037)*smoothstep(.69,1.,l)*(1.-smoothstep(.166,.726,line));
    tone+=vec3(.063,.041,.036)*(1.-smoothstep(-.87,-.012,n.y));
    tone=mix(tone,tone*vec3(.736,.539,.493),1.-smoothstep(.0,.218,line));
    ALBEDO=clamp(tone,vec3(.0),vec3(1.));
}
