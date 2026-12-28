uniform sampler2D sand;
void main(){
    vec3 normal=normalize(n);
    vec3 v=normalize(eye-worldPoint);
    vec3 base=pigment.rgb*style.rgb;
    float kind=surface.x;
    float occ=1.-pigment.a;
    float sun=dot(light,normal);
    float warm=smoothstep(-.075,.158,sun);
    float gleam=smoothstep(.43,.928,sun);
    float edge=pow(clamp(1.-dot(normal,v),0.,1.),3.4);
    float glow=0.;
    vec3 lit;
    if(abs(kind-9.)<.48){
        vec4 leaves=texture2D(tree,extra);
        if(leaves.a<.402-.19*smoothstep(19.,43.,surface.y))discard;
        base*=leaves.rgb*vec3(1.11,1.17,1.076);
        lit=base*(.932+.119*dapple(worldPoint));
    }else if(abs(kind-17.)<.48){
        vec2 disc=extra;
        float r=dot(disc,disc);
        lit=mix(vec3(.508,.739,.269),vec3(.113,.37,.276),smoothstep(-.71,.47,disc.y));
        lit=mix(lit,vec3(.075,.048,.073),smoothstep(.61,.78,r));
        float pupil=length((disc+vec2(.0,.01))*vec2(1.815,1.222));
        lit=mix(vec3(.079,.041,.042),lit,smoothstep(.944,1.02,pupil));
        lit+=1.-smoothstep(.122,.212,length(disc-vec2(-.291,.308)));
        lit+=.66*(1.-smoothstep(.045,.112,length(disc-vec2(.271,-.248))));
        base=lit;
    }else{
        vec3 shade=vec3(.724,.754,.837)+normal.y*.113;
        vec3 key=vec3(.988,.966,.896)+.135*gleam;
        lit=base*mix(shade,key,warm)+vec3(.033,.023,.019)*(.5+.5*normal.y);
        float spec=clamp(dot(normal,normalize(v+light)),.0,1.);
        lit+=vec3(.127,.113,.057)*edge*warm;
        float grain=texture2D(brush,vec2(worldPoint.x+worldPoint.z,worldPoint.y+worldPoint.z*.37)*.706).g-.737;
        lit+=grain*base*.331+.121*(texture2D(sand,vec2(worldPoint.x+worldPoint.z,worldPoint.y)*1.36).g-.811);
        if(kind<.55){
            lit+=.035*pow(spec,12.);
        }else if(kind<1.5){
            lit=mix(lit,vec3(.33,.67,.772),.258+.43*edge+.095*normal.y);
            lit+=vec3(.272,.253,.212)*pow(spec,11.);
            glow=.778;
        }else if(kind<2.5){
            lit=base*mix(vec3(.777,.703,.614),vec3(1.223,1.182,1.068),smoothstep(-.386,.433,sun));
            lit+=vec3(.597,.515,.434)*pow(spec,32.)+edge*vec3(.359,.278,.174);
            lit+=vec3(.159,.109,.047)+.259*base*smoothstep(.861,.978,cos(normal.y*17.+2.3*normal.x))*(.25+.75*warm);
        }else if(kind<3.5){
            lit=.261+base*vec3(.906,.877,.753);
            glow=1.33;
        }else if(abs(kind-8.)<.5||abs(kind-4.)<.5||abs(kind-15.)<.5){
            lit=base*mix(vec3(.719,.813,.859),vec3(1.176,1.107,.868),smoothstep(-.535,.429,sun));
            lit*=.965+.076*dapple(worldPoint);
        }
        lit*=1.-vec3(.265,.285,.299)*occ;
        float shadeAt=shadowRate();
        lit=mix(lit,lit*vec3(.745,.798,.925)+vec3(.008,.015,.022),shadeAt*(1.-min(.9,glow)));
    }
    gl_FragColor=vec4(day(lit,base,glow),1.);
}
