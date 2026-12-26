shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, skip_vertex_transform, depth_draw_never;
#include "res://shaders/atmosphere.gdshaderinc"
varying vec4 tint;
varying vec2 effect;
void vertex() {
    vec3 origin=MODELVIEW_MATRIX[3].xyz;
    vec2 corner=VERTEX.xy;
    float r=length(MODELVIEW_MATRIX[0].xyz);
    vec2 axis=vec2(cos(INSTANCE_CUSTOM.y),sin(INSTANCE_CUSTOM.y));
    vec2 local=vec2(dot(VERTEX.xy,vec2(axis.x,-axis.y)),dot(VERTEX.xy,axis.yx))*r;
    effect=INSTANCE_CUSTOM.xy;
    tint=vec4(COLOR.rgb,COLOR.a);
    if(effect.x<-.5){
        vec3 foot=vec3(INSTANCE_CUSTOM.z,MODEL_MATRIX[3].y-2.37,INSTANCE_CUSTOM.w);
        tint.a*=lamppost_view(foot,CAMERA_POSITION_WORLD);
    }
    VERTEX=origin+vec3(local,0.);
    if (effect.x>8.5) {
        float end=step(0.,corner.y);
        vec2 axis2=mix(MODELVIEW_MATRIX[0].xy,MODELVIEW_MATRIX[1].xy,end);
        float span=max(length(axis2),.0001);
        vec2 across=vec2(-axis2.y,axis2.x)/span;
        float width=mix(INSTANCE_CUSTOM.y,INSTANCE_CUSTOM.z,end);
        tint.a=mix(tint.a,INSTANCE_CUSTOM.w,end)*smoothstep(.0001,.007,span);
        VERTEX=origin+MODELVIEW_MATRIX[2].xyz*end+vec3(across*width*corner.x,.0);
    } else if (effect.x>6.5 && effect.x<7.5) {
        VERTEX=origin+mat3(MODELVIEW_MATRIX)*vec3(corner,0.);
    } else if (effect.x>4.5 && effect.x<5.5) {
        VERTEX=origin+mat3(VIEW_MATRIX)*vec3(local.x,.0,local.y);
    }
}
void fragment(){
    vec2 u=UV*2.-1.;
    float d=length(u);
    vec2 a=abs(u);
    vec3 c=tint.rgb;
    float mask=1.-smoothstep(.51,1.,d);
    if(effect.x<.5) {
        mask=pow(clamp(1.-d,0.,1.),1.56);
    } else if(effect.x<1.5) {
        float pin=pow(a.x,.62)+pow(a.y,.62);
        mask=1.-smoothstep(.85,.98,pin);
        c=mix(c,vec3(1.),1.-smoothstep(.10,.41,d));
        mask=max(mask,pow(max(0.,1.-d),2.6)*.65);
    } else if(effect.x<2.5) {
        u.x+=.19*sin(u.y*2.84);
        float edge=length(u*vec2(2.31,1.));
        mask=1.-smoothstep(.82,.98,edge);
        c=mix(c,c*vec3(.97,.85,.86),smoothstep(-.03,.03,u.x));
    } else if(effect.x<3.5) {
        mask=(1.-smoothstep(.54,.67,d))*.77+(1.-smoothstep(.47,1.,d))*.22;
    } else if(effect.x<4.5) {
        mask=(1.-smoothstep(.21,.4,d))*.67+(1.-smoothstep(.29,1.,d))*.36;
    } else if(effect.x<5.5) {
        mask=smoothstep(.79,.86,d)*(1.-smoothstep(.87,.97,d));
        mask*=smoothstep(.33,.53,abs(sin(3.29*u.x+effect.y)+.1*cos(9.*u.y)));
    } else if(effect.x<6.5) {
        mask=(1.-smoothstep(.18,.31,d))*.7+pow(max(0.,1.-d),1.51)*.52;
    } else if(effect.x>8.5) {
        float line=1.-smoothstep(.07,.61,a.x);
        mask=.58*line+.42*(1.-smoothstep(.0,1.,a.x));
    } else if(effect.x>7.5) {
        float ring=smoothstep(.657,.893,d)*(1.-smoothstep(.887,.982,d));
        float tip=1.-smoothstep(.072,.203,length(u+vec2(.417,.496)));
        float drop=1.-smoothstep(.063,.163,length(u-vec2(.319,.571)));
        vec3 hue=mix(vec3(.478,.991,1.),vec3(1.,.832,.369),.5+.5*u.y);
        mask=max(tip,max(drop*.876,(.097+ring*.713)*(1.-smoothstep(.913,1.,d))));
        c=mix(hue,tint.rgb,clamp(.199+tip+.62*drop+.413*ring,.0,1.));
    } else {
        mask=(1.-smoothstep(.0,1.,d))*(.59+.41*(1.-smoothstep(.14,.63,d)));
    }
    ALBEDO=c;
    ALPHA=mask*tint.a;
}
