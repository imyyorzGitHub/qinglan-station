precision highp float;
attribute vec2 aPos;
uniform mat4 model;
uniform mat4 vp;
varying vec2 uv;
void main(){
    uv=aPos;
    gl_Position=vp*model*vec4(aPos.x,0.,aPos.y,1.);
}
