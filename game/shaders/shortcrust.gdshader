shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/atmosphere.gdshaderinc"
const float browning=0.;
const float hearth=0.;
#include "res://shaders/flour.gdshaderinc"
uniform int method=0;
uniform vec2 roller=vec2(0.,.134);
uniform float force=0.;
uniform float slide=0.;
uniform float stage=0.;
uniform vec4 bands_a=vec4(0.);
uniform vec4 bands_b=vec4(0.);

// The broad form of this flattened mound follows the work done so far.
// The local indentation follows the actual barrel rather than the pointer.
void flatten(inout vec3 p,inout vec3 n) {
    float d=clamp(.5+5.83*p.z,.0,1.)*6.;
    vec4 w=d<3.?bands_a:bands_b;
    float u=d<3.?d:d-3.;
    float spot=mix(mix(w.x,w.y,clamp(u,.0,1.)),mix(w.z,w.w,clamp(u-2.,.0,1.)),clamp(u-1.,.0,1.));
    float local=mix(spot,stage,.34+.66*smoothstep(.63,1.,stage));
    vec3 scale=vec3(1.+.256*local,1.-.636*local,1.+.34*stage);
    p*=scale;
    n=normalize(n/scale);
    float dz=p.z-roller.x;
    const float rr=.035;
    float saddle=sqrt(max(.000012,rr*rr-dz*dz));
    float deflect=max(0.,p.y-roller.y+saddle);
    float bend=(1.-smoothstep(.027,.036,abs(dz)))*force;
    n=normalize(mix(n,normalize(vec3(.03*n.x,saddle,-dz)),smoothstep(0.,.0033,deflect)*bend));
    p.y-=deflect*bend;
    p.x+=p.x*.126*smoothstep(.024,.055,abs(dz))*(1.-smoothstep(.055,.087,abs(dz)))*force;
    p.z+=slide*smoothstep(.0,.024,p.y)*.0054;
}

// Use the integral of the radius for length. Each loose piece of fruit
// and its strand of jam stays on the same side of the developing spiral.
void curl(inout vec3 p,inout vec3 n,float u,float mat) {
    const float arc=8.31;
    float filling=smoothstep(.103+.116*u,.273+.116*u,stage);
    float widen=smoothstep(.0,.162,stage);
    if(mat<.71) {
        p.y=mix(.009,p.y,filling);
        p.x*=mix(.11,1.,filling);
        p.y+=sin(3.141593*filling)*.029;
        p.z*=mix(.17,1.,filling);
    }
    p.x*=mix(.91,1.,widen);
    p.y+=.006*(1.-widen);
    float roll=smoothstep(.384,.936,stage);
    float a=arc*max(.0,roll-u);
    float co=cos(a);
    float si=sin(a);
    float dist=.013+.03*u;
    float lift=.013+.03*roll;
    float edge=arc*roll*(.013+.015*roll)-.1163;
    float h=p.y-.0106-dist;
    if (u<roll) {
        p.y=.0106+lift+h*co;
        p.z=edge+h*si;
        n.yz=mat2(vec2(co,si),vec2(-si,co))*n.yz;
    }
}

// Bands are peeled down in order, then a second set threads through them.
// At full extension the coordinates and normals match the shop model.
void lattice(inout vec3 p,inout vec3 n,float layer) {
    float k=fract(layer);
    float kind=floor(layer);
    if (kind<.5) {
        float d=smoothstep(.0,.19,stage);
        p.y*=.3+.7*d;
        p.xz*=1.-.11*(1.-d);
    } else if (kind<1.5) {
        float d=smoothstep(.12,.286,stage);
        p*=mix(vec3(.046,.019,.046),vec3(1.),d);
    } else if (kind<2.5) {
        float d=smoothstep(.178+.163*k,.34+.163*k,stage);
        p*=mix(vec3(.047,.04,.047),vec3(1.),d);
        p.y+=sin(3.141593*d)*.061;
    } else if (kind<4.5) {
        float delay=.43+.193*(kind-3.)+.18*k;
        float d=smoothstep(delay,delay+.144,stage);
        float s=sin(3.141593*d);
        p*=mix(vec3(.109,.073,.109),vec3(1.),d);
        p.y+=s*.034;
        n=normalize(n+vec3(.0,.056,.17)*s);
    } else {
        float d=smoothstep(.864,1.,stage);
        p.xz*=.882+.118*d;
        p.y*=.611+.389*d;
    }
}

void vertex() {
    crust=to_srgb(COLOR.rgb);
    point=VERTEX;
    mask=COLOR.a;
    if(method==0) flatten(VERTEX,NORMAL);
    if(method==1) lattice(VERTEX,NORMAL,UV.x+.0001);
    if(method==2) curl(VERTEX,NORMAL,UV.x,mask);
    if(method==3) {
        float t=clamp(stage*1.26-.261*UV.x,.0,1.);
        float r=fract(37.621*UV.x);
        float u=fract(17.891*UV.x);
        VERTEX.x*=1.+1.39*t;
        VERTEX.z+=.028*t*slide;
        VERTEX.y+=4.*t*(1.-t)*(.016+.104*r*r);
        VERTEX.x+=.032*t*sin(u*6.28);
        VERTEX.y-=.08*smoothstep(.866,1.,t);
        crust=vec3(.993,.912,.732);
        mask=.421;
    }
    facing=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    eye=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
