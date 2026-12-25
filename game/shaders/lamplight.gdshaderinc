// The two light sources travel with the deck. Amber under the fringe
// and the hat, cooler blue skylight in the folds facing away from them.
#include "res://shaders/quay_light.gdshaderinc"
global uniform vec4 paper_port;
global uniform vec4 paper_starboard;
float paper_warmth(vec4 lamp,vec3 from,vec3 normal){
    vec3 d=lamp.xyz-from;
    float fall=1.-smoothstep(.49,2.04,length(d));
    float flood=smoothstep(-.216,.933,dot(normal,normalize(d+vec3(.00001))));
    return lamp.w*fall*(.17+.87*flood);
}
vec3 deck_light(vec3 pos,vec3 no,vec3 eye,vec3 lin,vec3 dye){
    float a=paper_warmth(paper_starboard,pos,no);
    float b=paper_warmth(paper_port,pos,no);
    float face=clamp(dot(no,eye),.0,1.);
    float rib=1.-smoothstep(.08,.474,face);
    float halo=smoothstep(.42,.947,no.y);
    float height=length(pos-(paper_port.xyz+paper_starboard.xyz)*.5);
    float d=1.-smoothstep(1.23,2.29,height);
    vec3 sky=(.126*halo+.413*rib)*vec3(.156,.34,.479);
    vec3 cool=lin*vec3(.736,.804,.931)+sky;
    vec3 light=vec3(.993,.658,.302)*(.403*max(a,b)+.139*min(a,b));
    light*=dye*.792+vec3(.177+.357*rib);
    return mix(lin,cool+light,d);
}

// The late boat's waiting room. The three sources move with the girl's
// hand, then settle into the weighted table trivets.
global uniform vec4 window_light;
global uniform vec4 berry_lamp;
global uniform vec4 honey_lamp;
global uniform vec4 mint_lamp;
float wick_light(vec4 light,vec3 at,vec3 no){
    vec3 v=light.xyz-at;
    float rim=1.-smoothstep(.71,2.18,length(v));
    float cosine=dot(no,normalize(v+vec3(.0001)));
    return light.w*rim*(.141+.713*smoothstep(-.3,.66,cosine)+.136*smoothstep(.69,.94,cosine));
}
vec3 parlour_light(vec3 p,vec3 no,vec3 eye,vec3 old,vec3 dye,float dusk){
    vec3 q=p-window_light.xyz;
    float wall=1.-smoothstep(3.66,4.47,abs(q.x));
    float depth=1.-smoothstep(2.78,3.18,abs(q.z));
    float high=1.-smoothstep(3.47,3.88,q.y);
    float room=wall*depth*high;
    float gold=wick_light(berry_lamp,p,no)+wick_light(honey_lamp,p,no)+wick_light(mint_lamp,p,no);
    float edge=pow(1.-clamp(dot(no,eye),.0,1.),3.);
    vec3 lightdir=normalize(vec3(.06,.49,1.));
    float sun=dot(no,lightdir);
    float light=smoothstep(-.27,.73,sun);
    float back=radians(13.)*smoothstep(-.33,.4,no.y)+.74*smoothstep(-.13,.91,sun);
    vec3 inside=mix(old,dye*vec3(.957,.874,.871),.34);
    inside*=mix(vec3(.959,.933,.963),vec3(.829,.805,.944),dusk);
    float fringe=(.22*light+.67*edge)*back;
    inside+=fringe*mix(vec3(.81,.838,.791),vec3(.969,.549,.224),dusk)*(.551+.323*dye);
    inside+=vec3(.381,.252,.119)*min(gold,1.144)*(dye+vec3(.098+.26*edge));
    return mix(old,inside,room);
}
