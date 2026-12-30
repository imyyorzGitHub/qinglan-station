precision highp float;
varying vec2 uv;
uniform vec4 style;
void main(){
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
