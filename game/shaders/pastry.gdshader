shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/atmosphere.gdshaderinc"
// The models keep the decorative lattice and slivers of fruit throughout baking.
uniform float browning : hint_range(0.,1.)=0.;
uniform float hearth : hint_range(0.,1.)=0.;
varying vec3 crust;
varying vec3 facing;
varying vec3 point;
void vertex() {
    crust=to_srgb(COLOR.rgb);
    facing=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    point=VERTEX;
}
void fragment(){
    vec3 n=normalize(facing);
    float sun=smoothstep(-.05,.26,dot(n,sun_v));
    float toast=smoothstep(.14,.87,browning+.08*sin(point.z*113.)+.03*cos(point.x*87.));
    float small=smoothstep(.48,.67,crust.g);
    vec3 flour=mix(vec3(.98,.558,.219),vec3(1.,.909,.659),small)*(.879+.13*crust.r);
    vec3 toasted=crust*vec3(.971,.823,.731);
    float wash=pow(max(0.,dot(n,normalize(vec3(.09,.86,1.)))),9.);
    vec3 c=mix(flour,toasted,toast)*(.83+sun*.13+.086*n.y);
    float flicker=.74+.091*sin(TIME*8.)+.07*cos(TIME*16.);
    c+=hearth*flicker*vec3(.238,.062,.0)*(.4+.46*n.y);
    c+=vec3(.118,.085,.041)*wash*(.44+.56*toast);
    c*=mix(vec3(1.),vec3(1.04,.87,.79),day_phase.y);
    ALBEDO=c;
}
