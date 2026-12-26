shader_type sky;
render_mode use_debanding;
uniform sampler2D mural : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D river : source_color,filter_linear_mipmap,repeat_disable;
uniform float flight=.0;
global uniform vec3 sun_v;
global uniform vec3 day_phase;
global uniform vec4 sunshower;
global uniform vec4 trade_wind;
// A 42-degree bow on the antisolar side of the clearing, lighter sky
// inside, a second faint reversed band to the outside.
vec3 bow(float k){
    vec3 hue=vec3(1.,.626,.529);
    hue=mix(hue,vec3(1.,.892,.391),smoothstep(.018,.235,k));
    hue=mix(hue,vec3(.619,1.,.612),smoothstep(.285,.48,k));
    hue=mix(hue,vec3(.524,.869,1.),smoothstep(.493,.668,k));
    return mix(hue,vec3(.738,.519,.978),smoothstep(.674,.946,k));
}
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
    float x=fract(az*2.+.148+trade_wind.w)*.889;
    // Ease into the zenith before the top row of the painting.
    float arc=min(up,.525)+.207*(1.-exp(-max(.0,up-.525)/.207));
    float y=clamp(.977-1.32*arc,.001,.998);
    vec3 c=textureLod(mural,vec2(x,y),.26).rgb;
    if(x<.111){
        vec3 other=textureLod(mural,vec2(x+.889,y),.26).rgb;
        c=mix(other,c,smoothstep(.0,.111,x));
    }
    c=mix(c,vec3(.105,.426,.818),smoothstep(.553,.966,up));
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
        // A star river stays anchored to the meridian as clouds drift.
        // Ease the zenith and blend where the two ends of the painting meet.
        float nx=fract(2.*az+.267)*.878;
        float ny=clamp(1.-up*.978,.0,.997);
        vec3 indigo=textureLod(river,vec2(nx,ny),.1).rgb;
        if(nx<.122){
            vec3 fold=textureLod(river,vec2(nx+.878,ny),.1).rgb;
            indigo=mix(fold,indigo,smoothstep(.0,.122,nx));
        }
        indigo=mix(indigo,vec3(.04,.109,.221),smoothstep(.787,1.43,up));
        indigo+=vec3(.0,.032,.014)*flight;
        eve=mix(eve,indigo,.67+.318*flight);
        vec2 uv=vec2(az*6.2831853,up);
        float stars=speck(uv,42.,.88)+.84*speck(uv+.61,63.,.918);
        stars*=smoothstep(.046,.261,up)*(1.-.641*cloud);
        eve+=vec3(.963,.881,.741)*stars*(.861+.19*flight);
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
    float horizon=smoothstep(.0008,.105,d.y);
    vec3 haze=mix(mix(vec3(.687,.852,.912),vec3(1.,.759,.624),day_phase.y),vec3(.29,.38,.554),day_phase.z);
    if(sunshower.x>.001){
        float pale=smoothstep(.41,.94,cloud);
        float peak=smoothstep(.0,.85,up);
        vec3 veil=mix(vec3(.637,.754,.813),vec3(.269,.412,.601),peak);
        veil=mix(veil,vec3(.767,.851,.906),pale*(.85-.21*peak));
        vec3 light=vec3(.45,.31,.116)*pow(facing,6.);
        c=mix(c,veil+light,sunshower.x*.713);
        haze=mix(haze,vec3(.782,.864,.894),sunshower.x*.72);
    }
    if(sunshower.z>.001){
        vec3 opposite=normalize(vec3(.779,-.176,-.613));
        float radiance=dot(d,opposite);
        float k=(radiance-.7218)*23.1;
        float other=(.6579-radiance)*23.13;
        float under=smoothstep(.74,.893,radiance);
        float fade=sunshower.z*smoothstep(.016,.269,up)*(.974-.339*cloud);
        c*=1.+.11*under*fade;
        float a=smoothstep(-.19,.154,k)*(1.-smoothstep(.856,1.24,k));
        c=mix(c,.759*bow(k)+c*.423+vec3(.043,.031,.027),a*fade*.928);
        float b=smoothstep(-.1,.24,other)*(1.-smoothstep(.841,1.23,other));
        c=mix(c,.39*bow(other)+c*.73,b*fade*.348);
    }
    float thin_air=(1.-smoothstep(.018,.109,d.y))*(1.-day_phase.z);
    vec3 silver=mix(vec3(.91,.955,.912),vec3(1.,.835,.643),day_phase.y);
    c=mix(c,silver,.28*thin_air);
    COLOR=mix(haze,c,horizon);
}
