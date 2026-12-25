shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
varying vec3 point;
varying vec3 pigment;
varying float fan;
varying float glint;
varying vec3 norm;
void vertex(){
    vec3 p=VERTEX;
    vec3 n=NORMAL;
    float open=INSTANCE_CUSTOM.x;
    float tail=INSTANCE_CUSTOM.y;
    float reach=INSTANCE_CUSTOM.z;
    float t=INSTANCE_CUSTOM.w;
    float side=sign(p.x);
    fan=1.-step(.67,COLOR.a);
    // Both membranes lie against the flank until the back clears the sea.
    if(fan>.5){
        bool pelvic=COLOR.a>.36;
        vec3 root=pelvic?vec3(.0286*side,-.02141,-.07327):vec3(.0453*side,.0023,.07729);
        vec3 arm=p-root;
        float a=atan(side*arm.x,-arm.z);
        float extend=smoothstep(.0,1.,open);
        if(pelvic)extend=smoothstep(.21,.97,open);
        float angle=mix(.024+.037*a,a,extend);
        float len=length(arm.xz);
        arm.x=side*len*sin(angle);
        arm.z=-len*cos(angle);
        arm.y*=.46+.54*extend;
        arm.y+=extend*len*len*(.19+.046*sin(t*13.+len*11.));
        p=root+arm;
    }
    // The longer lower tail lobe flicks the surface on launching.
    float amount=smoothstep(.0,.273,-p.z);
    float yaw=sin(tail-amount*1.72)*amount*reach;
    p.x+=.121*yaw;
    p.z+=.041*yaw*yaw;
    p.y+=.011*reach*sin(tail+.471)*amount;
    VERTEX=p;
    point=(MODEL_MATRIX*vec4(p,1.)).xyz;
    pigment=to_srgb(COLOR.rgb);
    norm=normalize(mat3(MODEL_MATRIX)*n);
    glint=smoothstep(.0,1.,.489+.47*sin(t*3.11+5.*p.x-17.6*p.z));
}
void fragment(){
    vec3 n=normalize(norm)*(FRONT_FACING?1.:-1.);
    vec3 look=normalize(CAMERA_POSITION_WORLD-point);
    float fresnel=pow(1.-abs(dot(n,look)),2.);
    float sun=max(.0,dot(sun_v,n));
    float light=dot(n,normalize(look+sun_v));
    vec3 c=pigment*mix(fill_color(),sun_color(),.43+.52*sun);
    c*=.926+.147*smoothstep(.181,.24,sun)+.096*glint;
    float blue=smoothstep(.23,.61,pigment.b);
    c+=vec3(.042,.176,.198)*blue*glint;
    c=mix(c,mix(vec3(.83,1.,.996),vec3(1.,.89,.67),day_phase.y),.47*fresnel*blue+.13*fan);
    c+=sun_color()*(.541*pow(max(.0,light),39.)+.136*glint*fan);
    c=mix(c,vec3(.173,.648,.811),.33*(1.-smoothstep(.061,.183,point.y)));
    ALBEDO=mix(c,mist_color(),mist(distance(CAMERA_POSITION_WORLD,point)));
}
