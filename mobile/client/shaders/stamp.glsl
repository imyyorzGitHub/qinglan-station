precision highp float;
varying vec2 uv;
#ifdef POST_WASH
varying vec4 style;
#else
uniform vec4 style;
#endif
uniform vec4 weather;
void main(){
    if(style.w>=6.){
        // Cabin light on moving water. Wide glints break up toward the viewer.
        float t=weather.x;
        float v=uv.y;
        float wave=sin(21.3*v+t*1.9)+.52*sin(37.6*v-t*2.3);
        float x=abs(uv.x+.116*wave);
        float f=.5+.5*v;
        float band=sin(v*62.+t*2.6+wave+.72*uv.x)+.64*cos(v*137.-t*2.15);
        float crest=smoothstep(-.49,1.06,band);
        float reflection=1.-smoothstep(.01,.153+f*.28+crest*.45,x);
        float falloff=(1.-smoothstep(.36,1.,f))*smoothstep(.0,.073,f);
        gl_FragColor=vec4(style.rgb,fract(style.w)*(.234+.741*crest)*reflection*falloff);
        return;
    }
    // Signals use the same depth-tested plane as the contact shadows.
    // Rounded light strip, directional lighthouse beam, and dotted cable.
    if(style.w>=5.){
        // Rain-cooled mist with soft edges and curling bands at the waterline.
        float x=uv.x;
        float y=uv.y+.14*sin(x*6.)+.19*sin(x*3.4-1.);
        float edge=1.-smoothstep(.16,1.,abs(x));
        float ribbon=1.-smoothstep(.01,.82,abs(y-.1*sin(11.*x)));
        float cloud=1.-smoothstep(.0,1.,abs(y+.19*sin(x*13.)));
        gl_FragColor=vec4(style.rgb,fract(style.w)*edge*(ribbon*.58+cloud*.42));
        return;
    }
    if(style.w>=2.){
        float u=abs(uv.x);
        float a=fract(style.w);
        float f=.5+.5*uv.y;
        float spread=1.;
        if(style.w>=3.&&style.w<4.){
            spread=.116+f*.883;
            a*=1.-smoothstep(.12,1.,f);
        }
        float mask=1.-smoothstep(.0,spread,u);
        if(style.w<3.)mask=mask*.53+.52*(1.-smoothstep(.04,.183,u));
        if(style.w>=4.)mask*=1.-smoothstep(.105,.288,abs(fract(f*18.)-.5));
        gl_FragColor=vec4(style.rgb,a*mask);
        return;
    }
    float r=length(uv);
    float ink=1.-smoothstep(.065,.993,r);
    if(style.w<0.)ink=smoothstep(.41,.556,r)*(1.-smoothstep(.61,.73,r));
    gl_FragColor=vec4(style.rgb,abs(style.w)*ink);
}
