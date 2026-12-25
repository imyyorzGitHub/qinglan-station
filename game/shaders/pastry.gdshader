shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/atmosphere.gdshaderinc"
// Same coating from the worktop to the neighbour's hand. Grain grows
// with the pastry. The icing and fruit glint even on raw dough.
uniform float browning : hint_range(0.,1.)=1.;
uniform float hearth : hint_range(0.,1.)=0.;
#include "res://shaders/flour.gdshaderinc"
void vertex(){
    crust=to_srgb(COLOR.rgb);
    facing=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    eye=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    point=VERTEX;
    mask=COLOR.a;
}
