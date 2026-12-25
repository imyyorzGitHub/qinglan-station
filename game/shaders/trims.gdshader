shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/atmosphere.gdshaderinc"
// Only the close-up at the copper cutters. Soft contacts follow the
// travelling sugar, the thumb pads and the bread above the enamel.
const float browning=.0;
const float hearth=.0;
#define OFFCUTS
uniform int piece=0;
uniform vec3 sugar_at=vec3(.0);
uniform vec4 bun_at=vec4(.0);
uniform vec3 pad_a=vec3(.0);
uniform vec3 pad_b=vec3(.0);
#include "res://shaders/flour.gdshaderinc"
void vertex(){
    crust=to_srgb(COLOR.rgb);
    facing=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    eye=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    point=VERTEX;
    mask=piece<2 ? COLOR.a : .23;
}
