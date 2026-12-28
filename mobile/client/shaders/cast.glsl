precision highp float;
attribute vec3 aPos;
attribute vec4 aNormal;
uniform mat4 model;
uniform vec3 light;
uniform vec4 shadowOrigin;
varying vec2 height;
void main(){
    vec3 p=(model*vec4(aPos,1.)).xyz;
    vec2 pos=(p.xz-p.y*light.xz/light.y-shadowOrigin.xy)*shadowOrigin.z;
    height=vec2((p.y+1.)*.0625,step(7.5,aNormal.w));
    gl_Position=vec4(pos*2.,1.-height.x*2.,1.);
}
