shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
global uniform vec3 girl_position;
uniform vec3 playmate;
varying vec3 thread;

// Shortest distance from this viewing ray to an upright segment,
// measured at the person. The cut follows the face and the load even
// on a high downward view. A line hanging behind them stays intact.
float unbroken(vec3 ray, float at, vec3 target, float half_h, float radius) {
    vec3 normal=target-ray*dot(ray,target);
    vec3 axis=vec3(.0,1.,.0)-ray*ray.y;
    float t=clamp(-dot(normal,axis)/max(.0001,dot(axis,axis)),-half_h,half_h);
    float distance_to_centre=length(normal+axis*t);
    float behind=smoothstep(-.034,.204,at-dot(ray,target)-ray.y*t);
    float visible=smoothstep(.66*radius,1.65*radius,distance_to_centre);
    return mix(visible,1.,behind);
}

void vertex(){
    thread=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 arm=thread-CAMERA_POSITION_WORLD;
    float at=length(arm);
    vec3 ray=arm/max(.001,at);
    float older=unbroken(ray,at,girl_position-CAMERA_POSITION_WORLD+vec3(.0,1.093,.0),.347,.414);
    float younger=unbroken(ray,at,playmate-CAMERA_POSITION_WORLD+vec3(.0,.917,.0),.291,.298);
    // Preserve the short, strongly lit tail at the reel. X is the
    // distance paid out from the guide. Y marks the player's own line.
    float free=mix(smoothstep(.083,.389,UV.x),smoothstep(.239,.655,UV.x),UV.y);
    float over=min(older,younger);
    float softness=mix(.035,.319,UV.y);
    ALBEDO=COLOR.rgb;
    ALPHA=mix(1.,mix(softness,1.,over),free)*smoothstep(.111,.613,-VERTEX.z);
}
