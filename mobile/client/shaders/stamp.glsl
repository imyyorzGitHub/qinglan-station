precision highp float;
varying vec2 uv;
uniform vec4 style;
void main(){
    float r=length(uv);
    float ink=1.-smoothstep(.065,.993,r);
    if(style.w<0.)ink=smoothstep(.41,.556,r)*(1.-smoothstep(.61,.73,r));
    gl_FragColor=vec4(style.rgb,abs(style.w)*ink);
}
