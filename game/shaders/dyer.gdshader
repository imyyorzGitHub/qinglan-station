shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
// 0 = rice paper, 1 = woodblock label, 2 = doorway cloth, 3 = wax paper
uniform int medium=0;
uniform int relief=0;
uniform sampler2D print_image : filter_linear, repeat_disable;
uniform sampler2D icons : filter_linear, repeat_disable;
uniform sampler2D fibre : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 dye = vec3(.072,.386,.342);
uniform float air=1.;
uniform float hand_shade=.0;
uniform float raise=0.;
uniform vec3 shadow=vec3(-2.,-2.,.21);
varying vec3 world;
varying float light;
void vertex(){
    light=1.;
    if(medium==2){
        float t=UV.y;
        float side=UV2.x;
        float fold=VERTEX.x*27.+side*.691;
        float swell=sin(TIME*2.767-4.271*VERTEX.x-5.71*t)+.6*cos(TIME*4.13-8.3*VERTEX.x-2.*t);
        float face=cos(fold);
        float breeze=wind_power*air;
        VERTEX.z+=.012*face+.012*t*t*sin(fold*2.-.197*TIME)+t*t*(.071+.029*breeze*swell+.301*raise);
        VERTEX.x+=side*t*t*(.007+.005*face+.003*breeze*swell+.081*raise);
        VERTEX.x+=t*t*(.012+.021*breeze*sin(TIME*2.398-3.*t));
        VERTEX.y+=t*t*(.011*face+.008*swell*breeze+.136*raise);
        light=.913+.084*sin(fold)+.061*face+.067*min(1.,t)-.223*(1.-smoothstep(.0,.181,t));
    }
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 cream=vec3(1.,.952,.842);
    vec3 gold=vec3(.943,.673,.261);
    vec2 xy=UV;
    if(medium==2)xy=(xy-.5)*vec2(2.327,1.317)+.5;
    float tooth=texture(fibre,xy*.794).r;
    vec2 site=xy-.5;
    float r=length(site);
    float aa=min(.025,max(.002,fwidth(r)*.791));
    vec3 c;
    if(medium==1){
        if(r>.5)discard;
        vec2 q=vec2(float(relief%3),floor(float(relief)/3.));
        float fill=texture(icons,(xy+q)/vec2(3.,4.)).a;
        c=mix(cream,dye,fill);
        c=mix(c,vec3(.781,.437,.159),.487*(1.-smoothstep(.001,.012,abs(r-.461))));
        c*=1.-day_phase.z*.121;
    }else{
        vec3 imprint=texture(print_image,xy).rgb;
        float edge=1.-smoothstep(.448-aa,.448+aa,r);
        c=mix(cream,imprint,edge);
        if(medium==0){
            float rim=1.-smoothstep(.002,.002+aa,abs(r-.46));
            c=mix(c,vec3(.836,.576,.354),.708*rim);
            float stitch=1.-smoothstep(.001,.001+aa,abs(r-.479));
            stitch*=smoothstep(-.07,.074,cos(atan(site.x,site.y)*72.));
            c=mix(c,vec3(.855,.538,.307),stitch);
            float shade=1.-smoothstep(.033,.122+shadow.z*.476,length(UV-shadow.xy-vec2(.012,.024)));
            c*=1.-shade*clamp(.28-shadow.z,.02,.28);
            vec2 axis=UV-shadow.xy;
            axis.x-=axis.y*.254+.04;
            float penumbra=1.-smoothstep(.047,.164+shadow.z*.381,abs(axis.x));
            c*=1.-hand_shade*penumbra*smoothstep(-.12,.09,axis.y)*.19;
            c*=mix(vec3(1.,1.,.987),vec3(.998,.958,.899),day_phase.z);
        }else if(medium==2){
            vec3 blue=dye;
            float warp=min(UV.y,1.-UV.y);
            float bright=(1.-smoothstep(.007,.011,abs(warp-.065)))+(1.-smoothstep(.004,.008,abs(warp-.091)));
            float selvedge=1.-smoothstep(.001,.009,abs(min(UV2.y,1.-UV2.y)-.028));
            float stitch=1.-smoothstep(.001,.004,abs(warp-.028));
            blue=mix(blue,cream,.293*selvedge+.221*stitch);
            blue=mix(blue,gold,.714*bright);
            vec2 trim=vec2((abs(UV.x-.5)-.364)*1.769,UV.y-.5);
            float angle=atan(trim.x,trim.y);
            float bud=length(trim);
            float flower=1.-smoothstep(.052,.062,bud-.016*cos(angle*5.));
            float heart=1.-smoothstep(.012,.017,bud);
            blue=mix(blue,cream,flower*.831);
            blue=mix(blue,gold,heart);
            float hem=1.-smoothstep(.002,.012,abs(r-.493));
            blue=mix(blue,gold,hem);
            c=mix(blue,c,1.-smoothstep(.465-aa,.465+aa,r));
            float dry=texture(fibre,UV*vec2(4.16,2.48)).g;
            c*=light*(1.+.164*(dry-.72))*mix(vec3(.95,.926,.931),vec3(.933,.817,.764),day_phase.z);
            c=mix(c,mist_color(),mist(distance(world,CAMERA_POSITION_WORLD)));
        }else{
            if(r>.5)discard;
            c=mix(c,dye,smoothstep(.466-aa,.466+aa,r));
            c*=mix(vec3(.982,.939,.903),vec3(.882,.799,.781),day_phase.z);
        }
    }
    c*=1.+(tooth-.781)*.148;
    ALBEDO=c;
}
