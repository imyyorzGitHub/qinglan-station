precision highp float;
#ifdef POST_WASH
attribute vec3 aPos;
attribute vec2 aNormal;
attribute vec4 aColor;
uniform mat4 vp;
varying vec2 uv;
varying vec4 style;
void main(){
    uv=aNormal;
    style=aColor;
    gl_Position=vp*vec4(aPos,1.);
}
#else
attribute vec2 aPos;
uniform mat4 model;
uniform mat4 vp;
varying vec2 uv;
void main(){
    uv=aPos;
    gl_Position=vp*model*vec4(aPos.x,0.,aPos.y,1.);
}
#endif
