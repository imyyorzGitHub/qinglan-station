shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/atmosphere.gdshaderinc"
// Wheat shares the warm shadow and fine edge light of a face. Tufts
// follow the mesh when the kitten twists. The copper bell has a second
// much narrower highlight, the spec in the eye stays nearly white.
#include "res://shaders/lamplight.gdshaderinc"
uniform float flour_dab=0.;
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
    p=VERTEX;
    face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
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
    float brush=fuzz(67.*grain+.7);
    float curl=fuzz(grain*vec2(184.,422.)+1.33*brush);
    float wool=mix(brush-.49,.3*brush+.7*curl-.51,crisp);
    float softness=.61*smoothstep(-.13,.13,light+.226*wool*strands)+.39*smoothstep(-.69,.87,n.y);
    vec3 glow=mix(vec3(.773,.676,.73),vec3(1.085,1.023,.938),softness);
    vec3 fur=colour*glow+vec3(.032,.019,.034);
    fur+=strands*vec3(.101,.087,.054)*(wool+.42*flash);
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
    vec3 shadow=CAMERA_POSITION_WORLD-ray-girl_position;
    float close=1.-smoothstep(.165,.486,length(shadow.xz));
    float under=smoothstep(.553,.964,shadow.y)*(1.-smoothstep(1.139,1.576,shadow.y));
    fur*=1.-(.079+.064*max(0.,-n.y))*close*under;
    float glint=flash*(1.-smoothstep(.766,.921,mask));
    vec3 bead=colour*(.756+.209*view+.084*softness);
    bead+=vec3(1.,.907,.692)*(.051*glint+.263*bell*step(.813,flash));
    vec3 c=mix(fur,bead,enamel)*dawn;
    c=mix(c,vec3(1.,.989,.942),enamel*smoothstep(.89,.92,colour.b));
    if(paper_port.w>.001)c=deck_light(CAMERA_POSITION_WORLD-ray,n,v,c,colour);
    ALBEDO=mix(c,mist_color(),mist(length(ray)));
}
