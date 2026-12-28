uniform sampler2D sand;
float islandHash(vec2 a){
    vec3 m=fract(a.xyx*vec3(.1031,.103,.0973));
    m+=dot(m,m.yzx+33.33);
    return fract((m.x+m.y)*m.z);
}
void main(){
    vec2 p=worldPoint.xz;
    vec4 a=texture2D(brush,p*.128);
    vec4 b=texture2D(sand,p*.183);
    float wave=.031*cos(p.x*1.73+sin(p.y*2.09)+weather.x*.84)+.016*sin(weather.x*2.49+p.y*4.77);
    float high=worldPoint.y+.412+wave;
    if(high<.0)discard;
    float lane=(pigment.r-.5)*3.25;
    float era=lane+.94*(a.g-.727)+.076*sin(p.x*4.17+p.y*.81);
    float sod=smoothstep(-.41,.182,era);
    vec3 road=mix(b.rgb,vec3(.953,.789,.568),.23);
    // Irregular rounded cobbles fade into sand on either side of the lane.
    vec2 q=p*vec2(1.96,2.877)+a.rg*.085;
    q.x+=mod(floor(q.y),2.)*.5;
    float seed=islandHash(floor(q));
    vec2 cell=abs(fract(q)-.5);
    vec2 fade=max(cell-vec2(.28,.214),vec2(.0));
    float brick=(1.-smoothstep(.182,.289,length(fade)))*(.31+.57*seed);
    float walk=1.-smoothstep(-.942,-.031,era);
    road=mix(road,vec3(.989,.919,.748),brick*walk*.59);
    vec3 grass=a.rgb*vec3(.898,1.018,.906);
    vec3 base=mix(road,grass,sod);
    float grit=smoothstep(.097,.554,pigment.g+.417*(b.r-.848));
    base=mix(base,vec3(.994,.887,.669)*(.217+b.g),grit);
    base*=.81+.186*smoothstep(.084,.282,high);
    base+=.184*(1.-smoothstep(.013,.037,abs(high-.052)));
    base=mix(vec3(.694,.898,.823),base,smoothstep(.041,.137,high));
    float f=shadowRate();
    vec3 lit=base*(.91+.177*dapple(worldPoint))*mix(vec3(1.),vec3(.712,.773,.927),f);
    lit*=.866+.152*smoothstep(.037,.709,dot(normalize(n),light));
    gl_FragColor=vec4(day(lit,base,0.),1.);
}
