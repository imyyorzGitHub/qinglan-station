shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
// The same four plates are printed on the cards, the miniature tucked
// against the pastry, and the proofs which hang outside the post office.
#include "res://shaders/atmosphere.gdshaderinc"
uniform sampler2D impressions:source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform vec2 plate;
uniform vec3 border:source_color;
uniform float turn=.0;
uniform float tipped=.0;
varying vec3 north;
varying vec3 source;
void vertex(){
    float k=clamp((UV.x-.15)*1.19,.0,1.);
    VERTEX.z+=k*k*turn+.027*tipped*sin(3.14159*UV.x);
    VERTEX.x-=.63*k*k*k*turn*turn;
    VERTEX.z+=.0041*sin(18.6*UV.y)*UV.y*tipped;
    vec3 n=vec3(-2.*turn*1.19*k-.0848*tipped*cos(3.142*UV.x),-.039*UV.y*tipped*cos(UV.y*18.6),1.);
    north=normalize(MODEL_NORMAL_MATRIX*n);
    source=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float mask(float d){
    float w=max(.001,.6*fwidth(d));
    return 1.-smoothstep(-w,w,d);
}
float margin(vec2 p,vec2 size){
    vec2 q=abs(p)-size;
    return max(q.x,q.y);
}
void fragment(){
    vec2 p=UV;
    vec2 a=vec2(p.x,(p.y-.5)*1.13+.5);
    vec2 dy=a-vec2(.5,.435);
    float rim=margin(dy,vec2(.412));
    vec2 uv=.5*(plate+dy*1.192+vec2(.5));
    vec3 paint=texture(impressions,uv).rgb;
    vec3 n=normalize(north);
    vec3 eye=normalize(CAMERA_POSITION_WORLD-source);
    float glint=pow(clamp(dot(n,normalize(sun_v+eye)),0.,1.),33.);
    vec3 gold=mix(vec3(.97,.695,.268),vec3(1.4,1.333,.872),glint);
    float sharp=1.-smoothstep(.012,.1,fwidth(p.x));
    vec3 cotton=vec3(1.,.968,.862);
    vec3 ink=mix(border,vec3(.172,.152,.148),.17);
    vec3 coat=cotton;
    if(dot(n,eye)>.0){
        coat=mix(coat,ink,mask(margin(a-.5,vec2(.446,.506))));
        coat=mix(coat,gold,mask(rim-.0161));
        coat=mix(coat,paint,mask(rim));
        float rule=abs(abs(a.x-.5)-.264)-.0023;
        float plum=length((a-vec2(.5,.93))*vec2(1.,.74))-.016;
        float dash=length(vec2(abs(a.x-.5)-.302,a.y-.93))-.014;
        float little=abs(a.y-.93)-.005;
        float title=min(max(max(little,abs(a.x-.5)-.404),.293-abs(a.x-.5)),dash);
        coat=mix(coat,gold,sharp*mask(title));
        coat=mix(coat,gold,sharp*mask(max(abs(rim-.037)-.003,.853-a.y)));
    }else{
        coat=mix(coat,vec3(.96,.909,.72),.46);
    }
    float top=abs(dot(n,sun_v));
    float warm=.79+.21*(.5+.5*n.z);
    vec3 light=mix(vec3(.947,.958,1.),sun_color(),.408*top);
    vec3 color=coat*light*(warm+.087*top)+.014*glint;
    ALBEDO=mix(color,mist_color(),mist(distance(source,CAMERA_POSITION_WORLD)));
}
