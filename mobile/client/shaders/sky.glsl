precision highp float;
varying vec3 direction;
uniform vec4 weather;
uniform vec3 light;
uniform sampler2D mural;
uniform sampler2D brush;
uniform vec3 eye;
float speck(vec2 v){
    vec2 cell=floor(v);
    float seed=fract(sin(dot(cell,vec2(12.9898,78.233)))*435.1232);
    return step(.935,seed)*(1.-smoothstep(.01,.138,length(fract(v)-.5)));
}
void main(){
    vec3 d=normalize(direction);
    float az=atan(d.z,d.x)/6.2831853+.5;
    float up=asin(clamp(d.y,-1.,1.));
    float x=fract(az*2.+.148+weather.x*.00112)*.889;
    float arc=min(up,.525)+.207*(1.-exp(-max(.0,up-.525)/.207));
    float y=clamp(.977-1.32*arc,.001,.998);
    vec3 c=texture2D(mural,vec2(x,y)).rgb;
    if(x<.111)c=mix(texture2D(mural,vec2(x+.889,y)).rgb,c,smoothstep(.0,.111,x));
    c=mix(c,vec3(.105,.426,.818),smoothstep(.553,.966,up));
    float sky=1.-smoothstep(-.08,.88,up);
    float cloud=smoothstep(.276,.982,c.r);
    vec3 dusk=mix(vec3(.218,.337,.618),vec3(1.,.669,.388),sky*sky);
    dusk=mix(dusk,vec3(1.,.828,.637),cloud*.93);
    dusk+=vec3(.25,.138,.025)*pow(clamp(dot(d,light),.0,1.),10.);
    vec3 sun=normalize(vec3(.142,.127,.981));
    float solar=clamp(dot(sun,d),0.,1.);
    float firelight=pow(solar,31.);
    dusk+=vec3(.267,.123,.029)*firelight;
    dusk=mix(dusk,vec3(1.,.994,.838),smoothstep(.9984,.99874,solar)*(1.-.437*cloud));
    c=mix(c,dusk,weather.y);
    vec3 eve=mix(vec3(.033,.066,.18),vec3(.352,.366,.566),sky*sky)+cloud*.063;
    c=mix(c,eve+.85*speck(vec2(az*321.,up*53.)),weather.z);
    if(d.y<-.0001&&eye.y>-.41){
        float far=(-.42-eye.y)/d.y;
        vec2 p=eye.xz+far*d.xz;
        float tide=sin(p.y*2.9+.24*sin(p.x*1.176+.343*weather.x)+weather.x);
        vec2 uv=p*vec2(.093,.171)+vec2(.032*tide,.025*weather.x);
        vec2 spray=uv*.618+vec2(sin(1.116*p.y+weather.x)*.078,cos(.35*p.x+.56*weather.x)*.093);
        float pat=texture2D(brush,spray).r;
        spray*=mat2(.906,-.423,.423,.906);
        float streak=texture2D(brush,spray.yx*1.87).r+.14*pat+.046*tide;
        streak=mix(streak,.537+.088*tide,smoothstep(27.,72.,far));
        vec3 sea=mix(vec3(.073,.574,.706),vec3(.231,.809,.781),smoothstep(.427,.772,streak));
        sea=mix(sea,vec3(.021,.409,.675),smoothstep(12.,58.,far));
        sea+=vec3(.769,.719,.518)*smoothstep(.781,.899,streak);
        sea+=vec3(.169,.134,.098)*smoothstep(.659,.714,streak);
        sea=mix(sea,sea*vec3(.97,.702,.814)+vec3(.231,.102,.056),weather.y);
        float track=dot(normalize(d.xz+vec2(.00001)),normalize(sun.xz));
        float shimmer=pow(max(0.,track),115.)*smoothstep(-.611,-.048,d.y);
        vec3 gold=mix(vec3(.863,.345,.144),vec3(1.,.893,.469),smoothstep(.514,.671,streak));
        sea=mix(sea,gold,weather.y*shimmer*(.519+.432*smoothstep(.454,.691,streak)));
        sea=mix(sea,vec3(.039,.15,.289)+.161*sea,weather.z);
        c=mix(sea,c,smoothstep(44.,151.,far));
    }
    gl_FragColor=vec4(c,1.);
}
