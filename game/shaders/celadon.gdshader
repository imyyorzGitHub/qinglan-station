shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
uniform vec3 plum=vec3(0.);
varying vec3 pigment;
varying vec3 position;
varying vec3 face;
varying vec3 local;
void vertex(){
    pigment=to_srgb(COLOR.rgb);
    position=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    local=VERTEX;
    face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
    vec3 view=normalize(CAMERA_POSITION_WORLD-position);
    vec3 n=normalize(face);
    if(!FRONT_FACING)n=-n;
    float sky=smoothstep(-.18,.86,n.y);
    float sun=smoothstep(-.23,.67,dot(n,sun_v));
    float hollow=1.-smoothstep(.085,.137,length(local.xz));
    vec3 c=mix(pigment*vec3(.712,.534,.46)+.061,pigment,.21+.39*sky+.37*sun);
    c*=mix(vec3(1.),vec3(.961,.993,.995),hollow);
    float v=dot(n,normalize(view+sun_v));
    float edge=smoothstep(.612,.893,v);
    float glaze=.067*edge+.21*smoothstep(.986,.997,v);
    c+=glaze*vec3(.94,.791,.644);
    vec3 d=position-plum;
    d.y*=.74;
    float core=1.-smoothstep(.032,.073,length(d));
    float drop=1.-smoothstep(.027,.061,length(d.xz+sun_v.xz*.026));
    c*=1.-vec3(.512,.681,.666)*min(.964,.712*core+.428*drop*(1.-smoothstep(.041,.095,abs(d.y))));
    c*=mix(vec3(1.),vec3(1.091,.907,.794),day_phase.y);
    c=mix(c,c*vec3(.641,.698,.912)+.026,day_phase.z);
    ALBEDO=c;
}
