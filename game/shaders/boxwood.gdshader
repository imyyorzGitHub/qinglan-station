shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
// The travel box carries its own light grain. Enamel has a broad
// soft reflection, brass catches a much narrower accent.
varying vec3 paint;
varying vec3 n;
varying vec3 v;
varying float surface;
varying vec3 p;
void vertex() {
    n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    v=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    p=VERTEX;
    paint=to_srgb(COLOR.rgb);
    surface=COLOR.a;
}
void fragment(){
    vec3 view=normalize(v);
    vec3 normal=normalize(n)*(FRONT_FACING?1.:-1.);
    float look=clamp(dot(normal,view),.0,1.);
    float rim=1.-smoothstep(.0,.17,look);
    float sun=smoothstep(-.36,.182,dot(normal,sun_v));
    float sky=normal.y*.5+.5;
    float grain=sin((p.z+1.3*p.y)*1991.+7.4*sin(29.*p.z+23.*p.x)+3.13*cos(46.*p.x+14.*p.z));
    grain*=.036*(1.-smoothstep(.0003,.0058,length(fwidth(p))));
    vec3 coat=paint*mix(vec3(.659,.571,.629),vec3(1.079,1.05,.983),.366*sun+.634*sky);
    coat+=.026*paint.r-rim*.057;
    if(surface<.211){
        coat+=grain+sin(172.*p.z+13.*p.x+3.*sin(77.*p.z))*.0171;
        coat-=.024*abs(sin(412.*p.y));
    }else if(surface>.56){
        float metal=smoothstep(.641,.707,surface);
        vec3 glare=mix(vec3(.964,1.,1.),vec3(1.,.882,.597),metal);
        float spark=dot(normal,normalize(sun_v+view));
        float band=dot(normal,normalize(vec3(-.321,.644,-.726)+view));
        float varnish=smoothstep(.819,.998,spark);
        coat+=glare*(.106*varnish+.282*smoothstep(.965,.978,spark)+.184*smoothstep(.988,.998,band));
        coat+=glare*metal*(.042+.049*rim+.077*sin(normal.y*17.21)+.119*look);
        coat-=metal*vec3(.141,.094,.043)*smoothstep(.0,.18,abs(normal.y-.21))*(1.-look);
    }
    coat*=mix(vec3(1.),vec3(1.08,.893,.747),day_phase.y);
    coat*=mix(vec3(1.),vec3(.557,.61,.749),day_phase.z);
    coat=mix(coat,coat*vec3(.843,.87,.964)+.063,sunshower.x*.633);
    ALBEDO=mix(coat,mist_color(),mist(length(v)));
}
