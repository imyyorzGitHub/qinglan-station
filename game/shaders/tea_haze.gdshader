shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_mix;
uniform float lit=.0;
uniform float tick=.0;
uniform int effect=0;
uniform float seed=0.;
void vertex(){
    if(effect!=2){
        mat4 m=MODELVIEW_MATRIX;
        m[0]=vec4(1.,0.,0.,0.);
        m[1]=vec4(0.,1.,0.,0.);
        m[2]=vec4(0.,0.,1.,0.);
        MODELVIEW_MATRIX=m;
    }
}
void fragment(){
    vec2 at=UV*2.-1.;
    float r=dot(at,at);
    if(effect==0){
        float f=1.-smoothstep(.034,.94,r);
        float k=1./(1.+r*20.);
        ALBEDO=mix(vec3(1.,.382,.132),vec3(1.,.874,.517),k);
        ALPHA=f*k*.79*lit;
    }else if(effect==1){
        float z=1.-UV.y;
        float t=tick*3.736+seed;
        float u=at.x-.239*sin(t-z*8.307)*z;
        float q=u-.224*cos(12.*z-.7*t);
        float width=.033+.074*z;
        float w=exp(-u*u/width)*(.567+.389*cos(14.*z-1.779*t));
        w+=.424*exp(-q*q/(width*.656))*(.761-.179*sin(8.*z-t));
        ALBEDO=vec3(1.,.933,.832);
        ALPHA=w*(1.-smoothstep(.077,.971,z))*smoothstep(.008,.163,z)*.477*lit;
    }else{
        ALBEDO=vec3(.108,.038,.023);
        ALPHA=(1.-smoothstep(.061,1.,r))*.477*lit;
    }
}
