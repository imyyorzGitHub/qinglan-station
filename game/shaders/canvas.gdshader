shader_type spatial;
render_mode unshaded;
#include "res://shaders/atmosphere.gdshaderinc"
uniform bool burgee = false;
uniform vec4 cloth; // seconds, pressure, oscillation, amount of sail hoisted
uniform float open_sky = 0.;
uniform sampler2D linen : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D swallow : source_color,filter_linear_mipmap,repeat_disable;
varying vec3 pigment;
varying vec2 weave;
varying vec3 point;
varying float curve;
varying float sunlight;
void vertex(){
    vec3 p=VERTEX;
    sunlight=abs(dot(sun_v,normalize(MODEL_NORMAL_MATRIX[0])));
    float t=cloth.x;
    float r=max(.0,-p.z-.069);
    if(burgee){
        p.x+=r*(sin(r*8.7-t*12.3)*.112+.037*cos(r*17.1-t*21.));
        p.y+=r*(.048*cos(r*7.3-t*9.1)-.058);
        curve=cos(r*8.7-t*12.3)*.063;
    }else{
        float z=max(.0,p.y-.054);
        float lengthwise=sat(r/max(.76,2.246-z*.396));
        float camber=sin(lengthwise*3.14159);
        float press=cloth.y;
        float taut=cloth.w;
        float luff=cloth.z*cos(z*8.-t*13.1+r*4.73);
        float up=sat(z/(1.94+.461*r));
        float cord=.037+.963*pow(max(.0,.004+sin(3.14159*up)),.819);
        float swell=cord*sqrt(taut)*press*(1.+.047*sin(t*3.+z));
        p.x+=camber*swell*.427;
        p.x+=cord*(r*.038*luff+sin(z*27.)*.052*(1.-taut));
        p.y*=mix(.041,1.,taut);
        p.y+=.033*cos(t*7.-r*9.)*luff*r;
        p.z+=.067*lengthwise*abs(swell);
        curve=.105*mix(.2,1.,abs(swell))*camber+.037*luff;
    }
    weave=vec2(VERTEX.z,-VERTEX.y);
    VERTEX=p;
    point=(MODEL_MATRIX*vec4(p,1.)).xyz;
    pigment=to_srgb(COLOR.rgb);
}
void fragment(){
    if(open_sky>.002){
        float dust=fract(52.982*(fract(dot(FRAGCOORD.xy,vec2(.06711,.00583)))));
        if(dust<open_sky){discard;}
    }
    float grain=texture(linen,weave*.917).r-.91;
    float sun=sunlight;
    vec3 shade=mix(fill_color(),sun_color(),.611+.283*sun+curve);
    vec3 yarn=pigment;
    if(!burgee){
        vec2 crest=vec2(-weave.x-.079,1.911+weave.y)/1.52;
        vec4 bird=texture(swallow,crest);
        yarn=mix(yarn,to_srgb(bird.rgb),bird.a);
    }
    vec3 c=yarn*(.964+curve+grain*.258)*shade;
    ALBEDO=mix(c,mist_color(),mist(distance(CAMERA_POSITION_WORLD,point)));
}
