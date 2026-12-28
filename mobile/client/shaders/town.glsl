uniform sampler2D sand;
uniform vec4 subject;
uniform sampler2D cape;
uniform sampler2D copse;
void main(){
    // Keep the player visible when a door frame or branch crosses the lens.
    // The pier has a removable, complete gate. Its posts must stay whole.
    if(subject.w>.5&&style.w!=6.){
        vec3 axis=subject.xyz-eye;
        vec3 here=worldPoint-eye;
        float t=dot(here,axis)/max(.01,dot(axis,axis));
        if(t<.861){
            float limit=.12+1.04*t;
            vec3 dist=here-t*axis;
            if(dot(dist,dist)<limit*limit&&here.y>subject.y-eye.y-.67)discard;
        }
    }
    vec3 normal=normalize(n);
    vec3 v=normalize(eye-worldPoint);
    vec3 base=pigment.rgb*style.rgb;
    if(style.w==5.){
        // Re-dye the scarlet cloth only. Preserve the cream and the wood.
        float dye=smoothstep(.385,.52,pigment.r-pigment.g);
        base=mix(pigment.rgb,style.rgb*pigment.r*1.155,dye);
    }
    float kind=surface.x;
    float occ=1.-pigment.a;
    float sun=dot(light,normal);
    float warm=smoothstep(-.075,.158,sun);
    float gleam=smoothstep(.43,.928,sun);
    float edge=pow(clamp(1.-dot(normal,v),0.,1.),3.4);
    float glow=0.;
    vec3 lit;
    if(style.w < -1.5){
        // Tinted syrup with a moving meniscus and rising soda beads. A
        // shared volume shader also follows the hand pump's fill level.
        float h=-style.w-2.-worldPoint.y;
        float u=normal.x+.31*normal.z;
        vec2 r=vec2(u*4.11,(worldPoint.y-.087*weather.x)*25.+2.41*u);
        float seed=cos(floor(r.x)*19.37+floor(r.y)*7.983);
        vec2 bead=fract(r)-.5;
        float sparkle=(1.-smoothstep(.037,.123,length(bead)))*smoothstep(-.3,.73,seed);
        float shine=smoothstep(.936,.987,cos(u*7.734+.8));
        vec3 juice=style.rgb*(.835+.154*normal.z+.101*u)+.095*normal.y;
        lit=mix(juice,vec3(.795,.909,.89),1.-smoothstep(-.002,.002,h));
        lit+=vec3(.907,.78,.564)*(.44*sparkle+.413*shine+.45*edge);
        lit+=max(0.,1.-abs(h)*154.)*vec3(.48,.47,.34);
        base=lit;glow=.591;
    }else if(abs(kind-9.)<.48){
        vec4 leaves=texture2D(tree,extra);
        if(leaves.a<.402-.19*smoothstep(19.,43.,surface.y))discard;
        base*=leaves.rgb*vec3(1.11,1.17,1.076);
        lit=base*(.932+.119*dapple(worldPoint));
    }else if(abs(kind-15.)<.47){
        vec4 leaves=texture2D(copse,extra);
        vec2 q=abs(fract(extra*2.)-.5);
        if(leaves.a*(1.-smoothstep(.435,.496,max(q.x,q.y)))<.437)discard;
        lit=leaves.rgb*base*vec3(1.21,1.18,1.15);
        lit=mix(lit,vec3(.151,.398,.347),.16)+.084;
        base=lit;
    }else if(kind>17.5){
        vec2 ground=vec2(worldPoint.x+.73*worldPoint.z,worldPoint.y+worldPoint.z*.53);
        vec3 tint=texture2D(cape,ground*.051).rgb;
        vec3 ridge=base*(.608+.664*tint.g);
        ridge=mix(ridge,vec3(.157,.364,.588),.59*smoothstep(1.,13.,worldPoint.y));
        lit=mix(ridge,base*(.826+.23*warm),1.-smoothstep(.48,.826,pigment.a));
        base=lit;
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
    if(weather.w>.5){
        vec2 q=worldPoint.xz;
        // Linen weave and soft shadows from the branches over the bench.
        vec2 o=q+vec2(.11*sin(weather.x*.9),.07*cos(.51*weather.x));
        float leaves=sin(o.x*4.32+o.y*4.03)+.41*cos(o.x*12.53-o.y*9.65);
        float shade=smoothstep(.21,1.43,leaves)*smoothstep(.04,.88,dot(q,q));
        float bounce=clamp(1.-dot(q,q)*.29,.0,1.);
        lit*=vec3(.886,.901,.952)*(.784+.183*bounce-.144*shade);
        if(worldPoint.y<.901){
            vec2 check=sin(q*68.);
            float stripe=step(.0,check.x)+step(.0,check.y);
            lit*=vec3(.987,.911,.933)-stripe*vec3(.017,.058,.033);
        }
        lit+=vec3(.032,.032,.026);
    }
    if(weather.w<-.01){
        vec3 q=worldPoint-vec3(-8.211,1.197,-.086);
        float source=1.-smoothstep(.04,.52,length(q*vec3(.996,1.179,.82)));
        float pulse=.88+.071*sin(11.2*weather.x)+.063*sin(6.67*weather.x);
        float coal=1.-smoothstep(.047,.118,length((q-vec3(.0,.039,.024))*vec3(1.,1.,.514)));
        lit+=vec3(.733,.264,.083)*source*pulse*(.641-.186*weather.w);
        lit+=vec3(1.142,.465,.086)*coal*pulse*abs(weather.w);
    }
    vec3 painted=day(lit,base,glow);
    if(weather.w<.5&&worldPoint.y<-.42&&(style.w==0.||style.w==6.)){
        if(worldPoint.y<-.555)discard;
        vec3 foam=mix(vec3(.498,.874,.902),vec3(.981,.766,.543),weather.y);
        foam=mix(foam,vec3(.182,.245,.399),weather.z);
        painted=mix(painted,foam,.37);
    }
    gl_FragColor=vec4(painted,1.);
}
