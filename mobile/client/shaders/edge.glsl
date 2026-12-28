precision highp float;
varying vec4 pigment;
varying vec3 surface;
void main(){
    gl_FragColor=vec4(max(vec3(.086,.042,.048),pigment.rgb*vec3(.536,.405,.395)),1.);
}
