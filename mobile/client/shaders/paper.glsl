precision highp float;
varying vec2 extra;
uniform sampler2D page;
uniform vec4 style;
void main(){
    vec4 ink=texture2D(page,extra);
    if(ink.a<.20)discard;
    gl_FragColor=vec4(ink.rgb*style.rgb,ink.a*style.w);
}
