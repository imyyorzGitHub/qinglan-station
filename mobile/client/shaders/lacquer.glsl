precision highp float;
varying vec3 worldPoint;
varying vec3 n;
varying vec4 pigment;
varying vec2 extra;
uniform vec3 eye;
uniform vec4 weather;
float shine(float x){return clamp(x,0.,1.);}
void main(){
    vec3 N=normalize(n)*(gl_FrontFacing?1.:-1.);
    vec3 V=normalize(eye-worldPoint);
    vec3 L=normalize(vec3(-.47,.75,.63));
    float f=pigment.a;
    float sky=smoothstep(-.631,.69,N.y);
    float rim=1.-smoothstep(.044,.37,dot(N,V));
    float direct=dot(N,L);
    float sun=.79*smoothstep(-.214,.353,direct)+.21*smoothstep(-.14,1.,direct);
    float ao=clamp(extra.x,.398,1.);
    float glaze=pow(shine(dot(N,normalize(V+L))),53.);
    vec3 reflectV=reflect(-V,N);
    vec3 base=pigment.rgb;
    vec3 ruby=base*mix(vec3(.624,.482,.551),vec3(1.222,1.123,.971),.829*sun+.171*sky);
    ruby+=.12*max(.0,dot(N,normalize(vec3(.71,-.132,-.537))))*vec3(.723,.766,.927);
    if(abs(f-.91)<.04){
        float stripe=smoothstep(.11,.36,reflectV.y)-smoothstep(.44,.71,reflectV.y);
        ruby=mix(ruby,base*vec3(1.,.744,.48)*(.738+.26*sky+.332*sin(reflectV.y*12.3)),.32);
        ruby+=vec3(1.,.811,.465)*(.087+.36*stripe+.245*rim+.747*glaze);
        ruby+=vec3(.43,.774,1.)*.317*pow(shine(dot(reflectV,normalize(vec3(.9,.31,.19)))),34.);
    }else if(abs(f-.61)<.044){
        ruby=mix(ruby,vec3(1.,.821,.416),.545+.087*sin(weather.x*1.431+worldPoint.x*34.));
        ruby+=vec3(.207,.134,.063);
    }else if(f<.167||abs(f-.74)<.042){
        float w=worldPoint.z+sin(23.*worldPoint.x)*.0032;
        float grain=.037*sin(w*184.32+1.34*cos(w*417.))+ .025*sin(w*477.+worldPoint.x*11.);
        ruby*=1.+grain;
        ruby+=vec3(1.,.842,.664)*(.057*rim+.086*glaze);
    }else if(abs(f-.24)<.042){
        float reflection=sin(41.*worldPoint.x+235.*worldPoint.z+weather.x*.944);
        ruby+=vec3(.113,.291,.215)*smoothstep(.74,1.,reflection);
        ruby*=.93+.12*rim;
    }else ruby+=vec3(.896,1.,.979)*(.12*rim+.432*glaze);
    ruby*=vec3(.35,.33,.43)+vec3(.65,.67,.57)*ao;
    float h=worldPoint.y,d=length(worldPoint.xz);
    if(h<.004){
        float contact=(1.-smoothstep(.344,.421,d))+.502*(1.-smoothstep(.23,.535,length(worldPoint.xz-vec2(.052,-.076))));
        ruby*=1.-min(.74,contact)*vec3(.76,.86,.81);
        ruby*=.61+.423*(1.-smoothstep(.47,1.23,d));
    }else if(h<.18)ruby*=mix(.766,1.,smoothstep(.085,.265,d));
    gl_FragColor=vec4(ruby*1.049,1.);
}
