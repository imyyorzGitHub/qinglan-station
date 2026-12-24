shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
#include "res://shaders/atmosphere.gdshaderinc"
#include "res://shaders/sightline.gdshaderinc"
// Reflection on the two thin leaves, leaving the crockery visible behind it.
varying vec3 place;
varying vec2 pane;
varying vec3 outside;
void vertex(){
    place=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
    outside=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    pane=VERTEX.xy;
}
void fragment(){
    if(follow_view>.0 && blocks_hero(place,CAMERA_POSITION_WORLD,FRAGCOORD.xy)){discard;}
    vec3 look=normalize(CAMERA_POSITION_WORLD-place);
    vec3 sky=reflect(-look,normalize(outside));
    float strip=fract(2.03*sky.x+sky.y*.98+.13*pane.y+.03*cos(pane.x*6.4));
    float cloud=smoothstep(.816,.864,strip)*(1.-smoothstep(.92,.931,strip));
    float edge=1.-smoothstep(.021,.048,min(-pane.y-.041,pane.y+.66));
    vec3 teal=vec3(.32,.864,.889);
    ALBEDO=mix(teal,vec3(.981,.978,.804),cloud+.06);
    ALPHA=.054+.147*cloud+.084*edge+.126*pow(1.-abs(dot(normalize(outside),look)),3.);
}
