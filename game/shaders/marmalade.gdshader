shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/atmosphere.gdshaderinc"
// Wheat shares the warm shadow and fine edge light of a face. Tufts
// follow the mesh when the kitten twists. The copper bell has a second
// much narrower highlight, the spec in the eye stays nearly white.
#include "res://shaders/lamplight.gdshaderinc"
global uniform vec3 feet;
uniform float flour_dab=0.;
uniform bool tabby=false;
uniform bool plume=false;
uniform vec2 whisk;
uniform vec2 sweep;
uniform bool spine=false;
uniform vec2 arch;
// Four independent paw poses. The channels are constant over a ring of
// vertices, including the underside of a folded hock. This avoids sliding
// a skin weight up the leg when the haunch changes direction.
uniform int limb = 0;
uniform mat4 upper_leg;
uniform mat4 lower_leg;
uniform mat4 stocking;
uniform mat4 slippers;
varying vec3 p;
varying vec3 face;
varying vec3 ray;
varying vec3 colour;
varying float mask;
float dot_seed(vec2 at){
    vec3 v=fract(at.xyx*vec3(.16171,.15911,.19017));
    v+=dot(v,v.zyx+23.9);
    return fract((v.z+v.y)*v.x);
}
float fuzz(vec2 at){
    vec2 c=floor(at), f=fract(at);
    f=f*f*(3.-2.*f);
    return mix(mix(dot_seed(c),dot_seed(c+vec2(1,0)),f.x),
               mix(dot_seed(c+vec2(0,1)),dot_seed(c+1.),f.x),f.y);
}
void vertex(){
    vec3 normal=NORMAL;
    if(limb!=0){
        float k=1.-UV.y;
        float elbow=limb==1?smoothstep(.5556,.7556,k):smoothstep(.558,.692,k);
        float hock=limb==1?smoothstep(.765,.922,k):smoothstep(.689,.813,k);
        float foot=smoothstep(.891,1.,k);
        mat4 bend=upper_leg*(1.-elbow)+lower_leg*(elbow-hock)+stocking*(hock-foot)+slippers*foot;
        VERTEX=(bend*vec4(VERTEX,1.)).xyz;
        normal=normalize(mat3(bend)*normal);
    }
    if(tabby && abs(COLOR.a-.242)<.009){
        float width=smoothstep(.049,.179,abs(VERTEX.x));
        VERTEX.y+=width*(.0092*whisk.x+.0061*whisk.y);
        VERTEX.z+=width*(.0274*whisk.x-.0041*whisk.y);
    }
    if(spine){
        // Hindquarters follow the push-off. Leave the chest and collar
        // unchanged so the bell and the kitten's nose stay attached.
        float u=clamp((.111-VERTEX.z)/.291,0.,1.);
        float t=u*u*(3.-2.*u);
        float mid=sin(3.141593*u);
        VERTEX.y+=arch.x*mid;
        VERTEX.z+=arch.y*t;
        normal.z+=arch.x*10.796*cos(3.141593*u)*normal.y*step(VERTEX.z,.113);
    }
    if(plume){
        float h=1.-UV.y;
        float u=smoothstep(.111,.932,h);
        float phase=sin(h*3.141593);
        VERTEX.x+=.0574*u*(sweep.x+.741*phase*sweep.y);
        VERTEX.y+=.0261*u*sweep.y;
        VERTEX.z+=.0232*u*phase*sweep.x;
        normal.y-=.251*u*sweep.x*normal.x;
    }
    p=VERTEX;
    face=normalize(MODEL_NORMAL_MATRIX*normal);
    ray=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(p,1.)).xyz;
    colour=to_srgb(COLOR.rgb);
    mask=COLOR.a;
}
void fragment(){
    vec3 n=normalize(face);
    vec3 v=normalize(ray);
    float light=dot(n,sun_v);
    float view=clamp(dot(v,n),0.,1.);
    float edge=1.-smoothstep(.079,.336,view);
    float flash=smoothstep(.5,.949,dot(n,normalize(v+sun_v)));
    float strands=smoothstep(.942,.98,mask);
    float enamel=1.-smoothstep(.389,.432,mask);
    float bell=1.-smoothstep(.164,.211,mask);
    vec2 grain=vec2(p.x-.41*p.y+.76*p.z,p.z*.212+.96*p.y);
    float crisp=1.-smoothstep(.0019,.0057,length(fwidth(grain)));
    float brush=fuzz(53.*grain+.7);
    float curl=fuzz(grain*vec2(186.,551.)+1.37*brush);
    vec2 lock=vec2(abs(p.x)+.16*p.z,p.y+.471*abs(p.x));
    float twist=fuzz(vec2(61.,497.)*lock+vec2(1.47,1.767)*brush);
    float wool=mix(.697*(brush-.49),.191*brush+.486*curl+.571*twist-.631,crisp);
    float softness=.61*smoothstep(-.13,.13,light+.226*wool*strands)+.39*smoothstep(-.69,.87,n.y);
    vec3 glow=mix(vec3(.773,.676,.73),vec3(1.085,1.023,.938),softness);
    vec3 coat=colour;
    if(tabby && strands>.85){
        float h=p.y;
        float h2=h+.0028*twist;
        float x=abs(p.x);
        float w=.0111*smoothstep(.059,.092,h2)*(1.-smoothstep(.108,.141,h2));
        float a=.0019*(wool+.14)+.00112*sin(h*231.);
        float centre=smoothstep(.00046,.0026,w)*(1.-smoothstep(w*.64-.0002,w+.00067,abs(p.x+.002*sin(64.*h)+a)));
        float band=.0097*smoothstep(.072,.098,h2)*(1.-smoothstep(.101,.139,h2));
        float outer=smoothstep(.00056,.0028,band)*(1.-smoothstep(band*.68-.0002,band+.001,abs(x-(.0413+.304*(h-.096)+a))));
        float spot=max(centre,outer)*smoothstep(.058,.069,h)*smoothstep(.036,.071,p.z);
        coat=mix(coat,vec3(.651,.271,.114),spot*.881);
        float bloom=length((vec2(x,h)-vec2(.073,-.001))*vec2(.727,1.));
        float blush=(1.-smoothstep(.004,.022,bloom+.004*wool))*smoothstep(.058,.094,p.z);
        coat=mix(coat,vec3(1.,.53,.401),.361*blush);
        coat*=1.-.143*(1.-smoothstep(.013,.036,length(vec2(x-.0561,(h-.022)*.821))))*smoothstep(.07,.09,p.z);
    }
    vec3 fur=coat*glow+vec3(.032,.019,.034);
    fur+=strands*vec3(.081,.076,.042)*(wool+.39*flash);
    fur+=edge*vec3(1.,.74,.47)*smoothstep(.11,.78,n.y+.34*light)*.159;
    fur-=vec3(.084,.061,.051)*edge*(1.-softness)*.82;
    if(flour_dab>.001 && p.z>.042 && p.y>.036) {
        vec2 q=p.xy-vec2(.036,.079);
        q.y+=.437*q.x;
        float d=length(q*vec2(.625,1.))+wool*.007;
        float mark=1.-smoothstep(.008,.019,d);
        mark=max(mark,1.-smoothstep(.002,.006,length(q-vec2(-.027,.018))));
        mark=max(mark,1.-smoothstep(.003,.008,length(q-vec2(.023,.006))));
        fur=mix(fur,vec3(.998,.962,.834)*glow,mark*flour_dab*strands);
    }
    vec3 dawn=mix(vec3(1.),vec3(1.095,.923,.81),day_phase.y);
    dawn=mix(dawn,vec3(.71,.773,.947),day_phase.z);
    dawn=mix(dawn,vec3(.902,.939,1.025),.64*sunshower.x);
    // The same soft occlusion under a cheek, a paw and a handful of bread.
    vec3 shadow=CAMERA_POSITION_WORLD-ray-feet;
    float close=1.-smoothstep(.165,.486,length(shadow.xz));
    float under=smoothstep(.553,.964,shadow.y)*(1.-smoothstep(1.139,1.576,shadow.y));
    fur*=1.-(.079+.064*max(0.,-n.y))*close*under;
    float glint=flash*(1.-smoothstep(.766,.921,mask));
    vec3 bead=colour*(.756+.209*view+.084*softness);
    bead+=vec3(1.,.907,.692)*(.051*glint+.263*bell*step(.813,flash));
    vec3 c=mix(fur,bead,enamel)*dawn;
    c=mix(c,vec3(1.,.989,.942),enamel*smoothstep(.89,.92,colour.b));
    if(whale_signal.w>.001)c+=two_bells(CAMERA_POSITION_WORLD-ray,n,colour,.091);
    if(paper_port.w>.001)c=deck_light(CAMERA_POSITION_WORLD-ray,n,v,c,colour);
    if(window_light.w>.001)c=parlour_light(CAMERA_POSITION_WORLD-ray,n,v,c,colour,day_phase.y);
    ALBEDO=mix(c,mist_color(),mist(length(ray)));
}
