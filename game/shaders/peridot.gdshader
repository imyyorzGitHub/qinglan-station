shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/atmosphere.gdshaderinc"
// Convex paired corneas. A half blink lowers the upper lid first. Only
// the last part of the motion lifts the lower lid into a crooked smile.
uniform vec4 expression=vec4(0.);
uniform float pupil=.61;
uniform bool indoors=false;
varying vec2 disc;
varying float side;
varying float distance_from_lens;
varying float lid;
// Quartic fit to the actual cheek surface, in the same centimetres
// as the Blender sweep. Re-evaluate under the lid at every pose so the
// far eye follows the silhouette, even in a grazing view.
float cheek(float x,float h){
    float top=11.0135+h*(-.7359+h*(.3426+h*(-.0877-.2581*h)));
    float first=-1.0361+h*(.1523+h*(-.1532-.0056*h));
    float second=-.252+h*(-.087+.0233*h);
    float third=-.0057-.0692*h;
    return top+x*(first+x*(second+x*(third-.0243*x)));
}
void vertex() {
    side=sign(VERTEX.x);
    vec2 q=(VERTEX.xy*100.-vec2(5.74*side,2.863))/vec2(2.482,2.876);
    disc=q;
    float outside=q.x*side;
    float ask=expression.w*side;
    lid=clamp(expression.z+ask,0.,1.);
    float smile=smoothstep(.36,1.,lid);
    float closure=1.-lid;
    float arch=.908-1.473*q.x*q.x+.23*outside;
    float y=2.863+(.096+.14*smile)*outside+arch*smile-.477*sin(lid*3.14159);
    y+=mix(.312,2.877,closure)*q.y;
    float relief=1.-dot(q,q);
    float z=cheek(outside,(y-2.863)/2.876)+.114+relief*(.108+.682*closure);
    z-=.261*(1.-smoothstep(.0,.065,relief));
    VERTEX.y=y*.01;
    VERTEX.z=z*.01;
    distance_from_lens=distance(CAMERA_POSITION_WORLD,(MODEL_MATRIX*vec4(VERTEX,1.)).xyz);
}
float spot(vec2 p,vec2 r) {
    float d=length(p/r);
    float a=clamp(fwidth(d)*.66,.016,.613);
    return 1.-smoothstep(1.-a,1.+a,d);
}
void fragment() {
    vec2 q=disc;
    float outside=q.x*side;
    float up=1.-lid;
    vec2 v=q;
    v.y=v.y*(.12+.88*up)-.28*sin(lid*3.14159)+.336*lid;
    v-=vec2(-.062*side,.101)+expression.xy;
    vec3 ink=vec3(.152,.089,.132);
    vec3 sky=vec3(.109,.319,.274);
    vec3 honey=vec3(.994,.751,.296);
    float tone=clamp(.384-.681*v.y-.136*outside,0.,1.);
    vec3 ring=mix(sky,vec3(.467,.684,.368),smoothstep(.019,.873,tone));
    ring=mix(ring,honey,smoothstep(.621,1.,tone));
    ring+=vec3(.128,.123,.093)*spot(v+vec2(.22,.534),vec2(.816,.311));
    float r=length(v);
    float threads=sin(atan(v.y,v.x+.00001)*32.+2.1*sin(v.x*12.));
    ring+=.041*threads*smoothstep(.526,.973,r)*(1.-smoothstep(.01,.11,fwidth(r)));
    float size=clamp(pupil,.441,.776);
    float pupil_edge=spot(v,vec2(size,.789));
    vec3 pool=mix(vec3(.118,.087,.171),vec3(.082,.044,.087),smoothstep(-.71,.17,v.y));
    vec3 eye=mix(ring,pool,pupil_edge);
    eye+=vec3(.034,.123,.139)*smoothstep(.074,.65,v.y);
    // A broken reflection of the sky, then two pinpricks of sunlight.
    float arc=smoothstep(.036,.124,abs(length((v-vec2(.014,-.206))*vec2(.79,1.))-.769));
    eye+=vec3(.042,.062,.094)*(1.-arc)*smoothstep(.062,.321,v.y);
    vec2 sun=v-vec2(-.251,.366);
    eye=mix(eye,vec3(1.,.989,.874),spot(sun,vec2(.194,.174)));
    eye=mix(eye,vec3(1.,.934,.706),spot(v-vec2(.304,-.372),vec2(.084,.078)));
    eye+=vec3(.16,.129,.083)*spot(sun-vec2(.064,.063),vec2(.374,.292));
    float border=.916-.083*smoothstep(-.531,.927,q.y)-.046*outside-.051*lid;
    float rim=length(q);
    float a=clamp(fwidth(rim)*.655,.015,.239);
    float visible=(1.-smoothstep(border-a,border+a,rim))*smoothstep(.083,.376,up);
    vec3 frame=mix(ink,vec3(.283,.137,.112),.61*smoothstep(-.154,.811,-q.y));
    vec3 c=mix(frame,eye,visible);
    c*=indoors?vec3(.96,.847,.748):mix(vec3(1.),vec3(.82,.794,.9),day_phase.z);
    ALBEDO=mix(c,mist_color(),mist(distance_from_lens));
}
