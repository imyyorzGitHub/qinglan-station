shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float strength = 1.0;
uniform float night = 0.;
varying vec3 n;
varying vec3 base;
varying vec3 side;
varying vec3 here;
void vertex(){
    here=VERTEX;
    n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    base=max(1.055*pow(max(COLOR.rgb,vec3(.0001)),vec3(.41666667))-.055,vec3(.0));
    side=normalize(CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz);
}
void fragment(){
    float front=abs(dot(normalize(n),normalize(side)));
    float fibre=fract(52.292*fract(dot(here.xy,vec2(72.655,162.79))));
    float flame=.88+.061*sin(TIME*3.+here.y*3.)+.027*cos(TIME*6.74);
    vec3 silk=base*(.922+.027*fibre);
    vec3 cold=silk*mix(vec3(.866,.835,.772),vec3(.477,.475,.663),night)*(.863+.123*n.y);
    vec3 lit=silk*(.977+.214*flame+.217*front)+vec3(.214,.142,.056)*front*flame;
    lit*=mix(vec3(1.),vec3(1.,.94,.839),night);
    ALBEDO=mix(cold,lit,strength);
}

