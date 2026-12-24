shader_type sky;
render_mode use_debanding;
uniform sampler2D mural : source_color,filter_linear_mipmap,repeat_disable;
global uniform vec3 sun_v;
global uniform vec3 day_phase;
float sat(float t){return clamp(t,0.,1.);}
// Tiny stars in two angular strata. The paper cloud painting is still
// visible between the stars, cooled and lit from the horizon.
float speck(vec2 sky_uv, float cells, float limit) {
    vec2 spot=sky_uv*cells;
    vec2 cell=floor(spot);
    vec3 noise=fract(vec3(cell.xyx)*vec3(.1031,.1030,.0973));
    noise+=dot(noise,noise.yzx+33.33);
    vec3 seed=fract((noise.xxy+noise.yxx)*noise.zyx);
    vec2 rel=fract(spot)-.15-.70*seed.xy;
    float r=dot(rel,rel);
    float weight=step(limit,seed.z);
    float glimmer=.75+.24*sin(TIME*(1.13+seed.x*1.72)+seed.y*37.4);
    return weight*glimmer*(1.-smoothstep(.0003,.0093,r))*(.37+.63*seed.x);
}
void sky(){
    vec3 d=normalize(EYEDIR);
    float az=atan(d.z,d.x)/6.28318530718+.5;
    float up=asin(clamp(d.y,-1.,1.));
    float x=fract(az*2.+.148+TIME*.00053)*.889;
    float y=clamp(.994-1.36*up,.001,.998);
    vec3 c=textureLod(mural,vec2(x,y),.26).rgb;
    if(x<.111){
        vec3 other=textureLod(mural,vec2(x+.889,y),.26).rgb;
        c=mix(other,c,smoothstep(.0,.111,x));
    }
    c=mix(c,vec3(.105,.426,.818),smoothstep(.65,1.07,up));
    vec3 sun=normalize(vec3(sun_v.x,mix(.65,.118,day_phase.y),sun_v.z));
    float facing=sat(dot(d,sun));
    float cloud=smoothstep(.276,.982,c.r);
    float low=1.-smoothstep(-.23,.88,up);
    vec3 dusk=mix(vec3(.218,.337,.618),vec3(1.,.669,.388),low*low);
    dusk=mix(dusk,vec3(1.,.828,.637),cloud*.93);
    dusk+=vec3(.25,.138,.025)*pow(facing,10.);
    c=mix(c,dusk,day_phase.y);
    if(day_phase.z>.0001){
        vec3 eve=mix(vec3(.032,.066,.183),vec3(.231,.276,.533),low*low);
        eve+=vec3(.159,.056,.121)*pow(low,5.);
        eve+=vec3(.074,.086,.146)*cloud*(.291+.71*low);
        vec2 uv=vec2(az*6.2831853,up);
        float stars=speck(uv,42.,.88)+.84*speck(uv+.61,63.,.918);
        stars*=smoothstep(.046,.261,up)*(1.-.641*cloud);
        eve+=vec3(.963,.881,.741)*stars;
        vec3 moon=normalize(vec3(-.497,.417,.865));
        float align=sat(dot(moon,d));
        float full=smoothstep(.99916,.99926,align);
        float dark=smoothstep(.99923,.99932,dot(normalize(moon+vec3(.024,.017,.0)),d));
        eve+=vec3(.17,.17,.17)*pow(align,61.)+vec3(.12,.111,.078)*pow(align,531.);
        eve=mix(eve,vec3(.999,.918,.745),full*(1.-.98*dark));
        c=mix(c,eve,day_phase.z);
    }
    c+=vec3(.35,.278,.131)*pow(facing,27.)*(1.-day_phase.z);
    c=mix(c,vec3(1.,.993,.863),smoothstep(.99916,.99934,facing)*(1.-smoothstep(.0,.47,day_phase.z)));
    float horizon=smoothstep(-.016,.031,d.y);
    vec3 haze=mix(mix(vec3(.687,.852,.912),vec3(1.,.759,.624),day_phase.y),vec3(.29,.38,.554),day_phase.z);
    COLOR=mix(haze,c,horizon);
}
