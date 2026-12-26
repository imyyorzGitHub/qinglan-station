// Day phase: x = afternoon, y = dusk, z = cool night.
global uniform vec3 sun_v;
global uniform vec3 day_phase;
global uniform float wind_power;
// Falling rain, wet ground, clearing sky, local simulation time.
global uniform vec4 sunshower;
global uniform vec3 girl_position;
float sat(float v){return clamp(v,0.,1.);}
vec3 to_srgb(vec3 c){return max(1.055*pow(max(c,vec3(.000001)),vec3(.416666667))-.055,vec3(.0));}
vec3 mist_color(){
    vec3 sky=vec3(.687,.852,.912);
    sky=mix(sky,vec3(1.,.759,.624),day_phase.y);
    sky=mix(sky,vec3(.782,.864,.894),sunshower.x*.72);
    return mix(sky,vec3(.29,.38,.554),day_phase.z);
}
float mist(float d){return clamp((1.-exp(-max(0.,d-10.)*(.008+.014*sunshower.x)))*.94,0.,.94);}
vec3 fill_color(){
    vec3 c=mix(vec3(.665,.741,.816),vec3(.702,.652,.727),day_phase.y);
    c=mix(c,vec3(.536,.637,.731),sunshower.x);
    return mix(c,vec3(.446,.489,.681),day_phase.z);
}
vec3 sun_color(){
    vec3 c=mix(vec3(1.045,1.023,.97),vec3(1.18,.888,.684),day_phase.y);
    c=mix(c,vec3(.812,.889,.952),sunshower.x*.966);
    return mix(c,vec3(.711,.759,.991),day_phase.z);
}
float dapple_light(float light){
    return max(0.,.56*sat(light*1.71+.085)+.37*smoothstep(.01,.21,light)+.07*smoothstep(.6,.81,light));
}
float breeze(vec3 p,float t){
    return sin(p.x*.73+p.z*.29-t*1.72)*.55+cos(p.z*.84-p.x*.24-t*1.33)*.31+sin(p.x*1.72+p.y*1.25-t*3.16)*.26;
}
global uniform vec4 clear_stage;
global uniform vec4 golden_pair_a;
global uniform vec4 golden_pair_b;
// Make a small opening in the leaves just in front of each ripe fruit.
float twig_window(vec3 p,vec3 camera,vec4 fruit){
    vec3 axis=fruit.xyz-camera;
    vec3 ray=p-camera;
    float depth=dot(ray,axis)/max(.001,dot(axis,axis));
    vec3 delta=ray-axis*clamp(depth,0.,1.);
    float radius=clamp(depth,.432,1.)*fruit.w;
    float edge=1.-smoothstep(.321*radius,.671*radius,length(delta));
    return edge*(1.-smoothstep(1.,1.083,depth));
}
float open_view(vec3 p,vec3 camera){
    bool playing=clear_stage.w>.01;
    vec3 axis=(playing?clear_stage.xyz:girl_position+vec3(0.,1.,0.))-camera;
    float t=dot(p-camera,axis)/max(dot(axis,axis),.0001);
    vec3 dir=p-camera-axis*clamp(t,0.,1.);
    float extent=clear_stage.w*clamp(t+.085,.29,1.);
    // The camera can look away from the player. Behind the lens end of
    // the sight line only the local clearance around the eye applies.
    // Extrapolating the taper there would erase entire distant crowns.
    float taper=.68+.74*max(.0,t);
    float fade=playing?smoothstep(extent,extent+.52,length(dir)):smoothstep(1.12,1.56,length(dir)*taper);
    fade*=smoothstep(1.29,1.766,length(p-camera));
    fade=mix(fade,1.,smoothstep(.86,1.039,t));
    if(golden_pair_a.w>.019){
        float removed=max(twig_window(p,camera,golden_pair_a),twig_window(p,camera,golden_pair_b));
        fade=min(fade,1.-removed);
    }
    return fade;
}
// Choose a point on the post nearest the viewer's sightline in plan.
// Evaluate the whole lamp there, including its glass and evening halo.
// A clipped pole should never leave a lantern floating against a roof.
float lamppost_view(vec3 foot,vec3 eye){
    vec3 axis=(clear_stage.w>.01?clear_stage.xyz:girl_position+vec3(0.,1.,0.))-eye;
    float t=clamp(dot(foot.xz-eye.xz,axis.xz)/max(.0001,dot(axis.xz,axis.xz)),0.,1.);
    vec3 near_side=foot;
    near_side.y=clamp(eye.y+axis.y*t,foot.y,foot.y+3.33);
    return open_view(near_side,eye);
}
float screen_dither(vec2 p){
    return fract(52.982*.999*fract(dot(p,vec2(.06711056,.00583715))));
}
