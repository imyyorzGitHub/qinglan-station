shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
// Geometry, not a dissolve: two creases close before a tapered spiral
// winds around the short axis. A light sheet is .119 mm thick.
#include "res://shaders/atmosphere.gdshaderinc"
uniform float roll;
uniform float elapsed;
uniform vec2 size=vec2(.165,.0882);
uniform vec2 fold;
uniform vec2 contact=vec2(-1.);
uniform float pressure=.0;
const float K=.000113637;
const float R=.00179;
varying vec3 n;
varying vec3 look;
varying vec3 initial;
varying float paid;
varying float clock;
void vertex(){
    vec3 p=VERTEX;
    initial=p;
    vec3 norm=vec3(.0,.0,1.);
    float w=size.y/6.;
    if(abs(p.y)>w+.0000005){
        float side=sign(p.y);
        float v=side>.0?fold.x:fold.y;
        float h=(side>.0?.000141:.000296);
        float rise=abs(p.y)-w;
        float angle=3.14159265*v;
        float up=sin(angle);
        float co=cos(angle);
        float th=p.z;
        p.y=side*(w+rise*co-th*up);
        p.z=up*rise+co*th+h*(1.-co)*.5;
        norm=vec3(.0,-side*up,co);
    }
    float sx=p.x+size.x*.5;
    float length1=size.x*roll;
    if(sx<length1){
        float end_radius=sqrt(R*R+K*length1);
        float radius=sqrt(R*R+K*sx);
        float t=2.*(end_radius-radius)/K;
        p.x=length1-size.x*.5-(radius-p.z)*sin(t);
        p.z=end_radius-(radius-p.z)*cos(t);
        norm=vec3(sin(t),0.,cos(t))*norm.z;
    }
    n=normalize(MODEL_NORMAL_MATRIX*norm);
    look=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(p,1.)).xyz;
    VERTEX=p;
    clock=UV2.x;
    paid=UV2.y;
}
float mark(float d){
    float k=max(.000039,.53*fwidth(d));
    return 1.-smoothstep(-k,k,d);
}
float randomgrain(vec2 xy){
    vec3 h=fract(xy.xyx*.1031);
    h+=dot(h,h.yzx+19.19);
    return fract((h.x+h.y)*h.z)-.5;
}
void fragment(){
    if(paid>.5 && clock>elapsed){discard;}
    vec3 pale=vec3(1.,.977,.864);
    float facing=dot(n,normalize(look));
    vec2 xy=initial.xy;
    float grain=randomgrain(floor(xy*7821.));
    float hi=max(abs(xy.x)-.0735,abs(xy.y)-.039233);
    float crease=abs(abs(xy.y)-.0147);
    float border=max(abs(xy.x)-.0781,abs(xy.y)-.04104);
    float keyed=mark(abs(border)-.00023);
    vec3 color=mix(pale,vec3(.435,.687,.647),keyed*.778);
    if(facing>.0){
        float q=abs(mod(xy.y+.01175,.015)-.0075);
        float dash=mark(max(q-.000175,hi));
        color=mix(color,vec3(.383,.723,.734),dash*.623);
        float letter=mark(abs(xy.x+.0676)-.000133)*mark(abs(xy.y)-.0408);
        color=mix(color,vec3(.912,.48,.333),letter*.586);
    }else{
        color*=vec3(.994,.949,.879);
        float d=mod((xy.x+.078)*67.+.062*sin(202.*xy.y),1.);
        vec3 slip=vec3(.191,.478,.536);
        if(d>.61){slip=vec3(.91,.333,.19);}
        float band=mark(abs(abs(xy.y)-.0033)-.000581);
        color=mix(color,slip,.861*band);
    }
    if(paid>.5){
        if(facing<.0){discard;}
        vec3 ink=mix(vec3(.077,.139,.228),vec3(.783,.173,.081),step(1.47,paid));
        float fresh=1.-smoothstep(.0,.18,elapsed-clock);
        color=ink+fresh*.173+grain*.071;
    }
    color+=grain*.034;
    color*=1.-.106*mark(crease-.00031)-.138*smoothstep(-.00074,.0,border);
    float pen=length((xy-contact)*vec2(.726,1.));
    color*=1.-pressure*(1.-smoothstep(.0,.009,pen))*.29;
    float diffuse=.944+.049*dot(n,sun_v);
    float arch=clamp(abs(n.y),0.,1.);
    color*=diffuse*(.93+.073*arch)*(.827+.173*abs(facing));
    color*=mix(vec3(1.),sun_color(),.207);
    ALBEDO=color;
}
