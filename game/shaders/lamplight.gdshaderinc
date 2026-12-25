// The two light sources travel with the deck. Amber under the fringe
// and the hat, cooler blue skylight in the folds facing away from them.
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
