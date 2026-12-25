shader_type spatial;
render_mode unshaded, cull_back, skip_vertex_transform;
// The artist's second UV map describes the undeformed front of each face.
// Keep original expression coordinates through head turns and skinning.
// glances: x and y in cm, blink closure, joy
// expression: jaw, lip compression, surprise, concentration
// character: eye height, lash tint, brow thickness, inner brow
#define PORTRAIT
uniform vec4 glances=vec4(0.);
uniform vec4 expression=vec4(0.);
uniform float wink=0.;
uniform float flour_dab=0.;
uniform vec4 inflection=vec4(0.);
uniform vec4 character=vec4(1.,1.,1.,0.);
uniform vec3 chestnut=vec3(.46,.253,.16);
uniform vec3 brows=vec3(.206,.113,.098);
varying vec2 face_point;
#include "res://shaders/strokes.gdshaderinc"
#include "res://shaders/daylight_figure.gdshaderinc"
