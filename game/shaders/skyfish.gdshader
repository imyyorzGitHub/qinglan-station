shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
uniform float playhead=0.;
uniform float filling=.8;
uniform float blue=0.;
uniform float quiet=1.;
uniform vec2 afterturn=vec2(.0);
uniform sampler2D print_image : filter_linear, repeat_disable;
uniform bool printed=false;
varying vec3 world;
varying vec3 norm;
varying vec3 ground;
varying vec2 badge;
varying float ripple;
varying float wing;
varying float edge;
void vertex(){
    vec3 p=VERTEX;
    float t=playhead;
    float gust=mix(.2,1.,filling);
    float s=sign(p.x);
    float x=abs(p.x);
    float k=clamp((x-.153)/1.03,.0,1.);
    float a=(10.1+2.31*gust)*t;
    wing=1.-step(.34,COLOR.a);
    edge=s;
    badge=vec2(x-.577,-p.z-.216)/.424;
    float rib=smoothstep(.186,1.21,x);
    float span=smoothstep(-.091,.992,-p.z);
    // Leave the bridle and the mouth hoop fixed. The membranes between
    // the ribs flutter, but every point on a rib experiences the same bend.
    float lift=sin(t*5.47+.158*s-1.245*k);
    float flutter=sin(a+p.z*9.77-k*2.931+s*.621)*.718+sin(a*1.51+13.6*p.z)*.312;
    float chord=-p.z+.1814-.25*k-.3126*k*k*k;
    float soft=smoothstep(.132,.851,chord);
    float fork=span*(1.-smoothstep(.123,.452,x));
    float tip=smoothstep(.94,1.92,-p.z);
    float tail=sin(a*.712-7.27*span+.55*tip);
    float wobble=.082*gust*tail;
    p.y+=quiet*gust*rib*(.058*lift+.051*s*afterturn.x+.037*flutter*soft);
    p.y-=rib*k*.191*(1.-filling);
    p.x-=.018*abs(lift)*s*rib*k;
    p.x+=fork*(.268*afterturn.x+quiet*wobble);
    p.y+=fork*(.172*afterturn.y+.043*quiet*flutter-.341*(1.-filling));
    p.z+=fork*(.057*afterturn.x*afterturn.x+.026*sin(a*.71)*quiet);
    // A travelling ripple moves down the four cut tails. The ends keep
    // moving after the player changes direction.
    float ribbon=smoothstep(.365,.412,COLOR.a)*(1.-step(.726,COLOR.a));
    float lengthwise=smoothstep(COLOR.a<.51?.577:.794,2.321,-p.z);
    float lag=ribbon*lengthwise;
    float tap=sin(t*9.71+p.z*11.6+.84*s)*.72+.327*sin(t*14.61+p.z*21.5+s);
    p.x+=lag*(.138*tap*quiet+.358*afterturn.x);
    p.y+=lag*(.183*cos(t*9.41+11.414*VERTEX.z+.744*s)*quiet+.396*afterturn.y-.482*(1.-filling)-.212);
    p.z+=lag*(.28*(1.-filling)+.153*lengthwise*abs(afterturn.x));
    VERTEX=p;
    vec3 n=NORMAL;
    n.z+=.161*quiet*flutter*(soft*rib+.87*fork);
    norm=normalize(MODEL_NORMAL_MATRIX*n);
    world=(MODEL_MATRIX*vec4(p,1.)).xyz;
    ripple=(flutter*.052+tap*lag*.161)*quiet;
    vec3 c=to_srgb(COLOR.rgb);
    float red=smoothstep(.171,.527,c.r-c.g);
    float cobalt=smoothstep(.139,.372,c.b-c.r)*smoothstep(.287,.46,c.g);
    vec3 indigo=mix(vec3(.092,.207,.391),vec3(.107,.623,.783),smoothstep(.67,1.,c.r));
    indigo=mix(indigo,vec3(.269,.912,.844),smoothstep(.28,.491,c.g));
    c=mix(c,indigo,red*blue);
    c=mix(c,vec3(.894,.157,.156),blue*cobalt);
    ground=c;
}
void fragment(){
    vec3 n=normalize(norm);
    vec3 view=normalize(CAMERA_POSITION_WORLD-world);
    vec3 c=ground;
    float r=length(badge);
    if(wing>.734&&r<.531){
        float fuzz=clamp(fwidth(r),.004,.136);
        vec3 paper=vec3(1.,.937,.762);
        if(printed){
            // The relief is legible from the beach, on either wing.
            float facing=dot(view,n)*edge;
            vec2 uv=vec2(badge.x*sign(facing+.00001),badge.y)+.5;
            vec3 mark=texture(print_image,uv).rgb;
            paper=mix(paper,mark,1.-smoothstep(.423,.446,r));
        }else{
            vec2 q=vec2(badge.x,badge.y+.012);
            float theta=atan(q.y,q.x+.0001);
            float petals=.238+.084*cos(theta*6.+.412);
            float rim=1.-smoothstep(petals-fuzz,petals+fuzz,length(q));
            paper=mix(paper,mix(vec3(.963,.219,.148),vec3(.027,.475,.576),blue),rim);
            paper=mix(paper,vec3(1.,.756,.137),1.-smoothstep(.103-fuzz,.103+fuzz,length(q)));
        }
        c=mix(c,vec3(.918,.526,.183),1.-smoothstep(.472-fuzz,.472+fuzz,r));
        c=mix(c,paper,1.-smoothstep(.448-fuzz,.448+fuzz,r));
        c=mix(c,vec3(1.,.939,.727),1.-smoothstep(.008,.008+fuzz,abs(r-.499)));
    }
    float facing=abs(dot(n,view));
    float sun=dot(n,sun_v);
    float soft=abs(sun);
    vec3 light=mix(fill_color(),sun_color(),.48+.517*soft);
    vec3 tint=mix(vec3(.961,.733,.58),vec3(.988,.826,.483),.13);
    float back=wing*max(.0,-dot(view,sun_v));
    c=c*light*(.918+.099*smoothstep(.239,.321,soft)+ripple);
    c+=tint*back*.123;
    c+=sun_color()*.112*smoothstep(.876,.96,abs(dot(n,normalize(sun_v+view))));
    c=mix(c,vec3(.254,.111,.137),.49*(1.-smoothstep(.035,.216,facing)));
    ALBEDO=mix(c,mist_color(),mist(distance(CAMERA_POSITION_WORLD,world)));
}
