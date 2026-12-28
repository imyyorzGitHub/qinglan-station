precision highp float;
attribute vec2 aPos;
varying vec3 direction;
uniform mat3 horizon;
void main(){
    direction=horizon*vec3(aPos,1.);
    gl_Position=vec4(aPos,.999998,1.);
}
