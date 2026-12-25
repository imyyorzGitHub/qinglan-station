shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
uniform sampler2D paper : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D washes : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D field : filter_linear, repeat_disable;
uniform bool baked=false;
uniform int kind=0;
uniform vec3 hearth;
uniform vec3 boots=vec3(99.);
uniform vec4 west;
uniform vec4 east;
uniform vec4 mast;
uniform float awake=0.;
uniform float tick=0.;
uniform float breeze_amount=.9;
uniform vec3 dye=vec3(1.);
uniform int motif=0;
uniform vec3 swatch=vec3(1.);
varying vec3 point;
varying vec3 pigment;
varying vec3 no;
varying vec3 grain;
void vertex(){
    grain=VERTEX;
    pigment=to_srgb(COLOR.rgb)*dye;
    if(kind==14){
        // The petal tips uncurl first, then arch above the saucer.
        float a=smoothstep(.047,.917,awake);
        float r=smoothstep(.066,.173,length(VERTEX.xz));
        VERTEX.xz*=mix(.587,1.04,a);
        VERTEX.y=.002+VERTEX.y*a+(.004+.034*r)*sin(a*2.473);
        VERTEX.y+=.003*r*a*sin(5.22*tick+VERTEX.x*11.);
    }
    if(kind==3||kind==4) {
        float f=breeze(VERTEX,tick)*(1.-COLOR.a)*breeze_amount;
        VERTEX.x+=.16*f;
        VERTEX.z+=f*(kind==3?.34:.13);
        VERTEX.y+=.06*abs(f);
    }
    no=normalize(MODEL_NORMAL_MATRIX*NORMAL)*vec3(-1.,1.,-1.);
    point=((MODEL_MATRIX*vec4(VERTEX,1.)).xyz-hearth)*vec3(-1.,1.,-1.);
}
float pool(vec3 q){
    return 1./(1.+dot(q,q));
}
float glow(vec4 p, vec3 v, vec3 n){
    vec3 ray=p.xyz-v;
    float radius=length(ray);
    float lit=.43+.57*dapple_light(dot(n,normalize(ray+vec3(.0001))));
    float beam=1.-smoothstep(1.37,1.731,radius);
    float shade=1.-smoothstep(.15,.83,ray.y);
    return p.w*beam*lit*shade*(.37+.83*pool(ray*2.1));
}
vec4 read_slice(float k, vec2 uv){
    vec2 offset=vec2(mod(k,10.)*160.,floor(k*.1)*112.);
    return texture(field,(uv+offset)/vec2(1600.,896.));
}
vec4 daylight(vec3 pos){
    if(!baked)return vec4(.84,.72,0.,0.);
    vec3 at=(pos+vec3(5.,0.,3.5))*16.;
    vec2 layer=clamp(at.xz,vec2(.56),vec2(159.44,111.44));
    float h=clamp(at.y-.5,0.,78.999);
    return mix(read_slice(floor(h),layer),read_slice(floor(h)+1.,layer),fract(h));
}
vec3 opal(vec3 pos,vec3 dir){
    vec2 at=pos.xy+dir.xy*(pos.z+3.192);
    bool big=abs(at.x)<1.556;
    float h=big?2.15:2.05;
    float x=big?at.x:abs(at.x)-2.57;
    vec2 uv=vec2(x,at.y-h)/(big?1.28:.78);
    float r=length(uv);
    float t=atan(max(.001,uv.y),uv.x)*.3183099;
    float panes=smoothstep(.18,.83,sin(t*37.6991));
    float halo=smoothstep(.333,.386,r);
    vec3 fan=mix(vec3(.99,.262,.084),mix(big?vec3(1.,.741,.26):vec3(.369,.62,.732),vec3(1.,.928,.643),panes),halo);
    fan=mix(fan,vec3(.282,.853,.91),smoothstep(.832,.874,r));
    return mix(vec3(1.),fan,smoothstep(-.037,.041,uv.y));
}
vec3 beam(vec3 n,vec3 pos,vec3 dir,float visibility){
    float entrance=dapple_light(dot(n,normalize(dir)));
    return visibility*(.128+.916*entrance)*opal(pos,dir);
}
void fragment(){
    vec3 n=normalize(no);
    if(!FRONT_FACING)n=-n;
    vec3 eye=normalize((CAMERA_POSITION_WORLD-hearth)*vec3(-1.,1.,-1.)-point);
    vec2 pattern=vec2(grain.x+.348*grain.z,grain.y-.713*grain.z);
    float brush=texture(washes,pattern*.52).b-.726;
    float flecks=texture(paper,pattern*1.52).r-.796;
    vec3 c=pigment*(1.+brush*.231+flecks*.173);
    if(motif!=0){
        if(kind==3&&pigment.g>.69&&pigment.b>.524){
            float wash=smoothstep(.61,.992,pigment.r);
            c=mix(c,swatch*(.803+.18*wash+brush*.49),.942);
        }
        if(kind==8&&pigment.g>pigment.r+.068)c=swatch*(.431+1.26*pigment.g+.21*brush);
        if((kind==7||kind==16)&&pigment.r>pigment.g+.147&&pigment.g<.467){
            c=swatch*(.211+1.17*pigment.r+.44*brush);
        }
        if(kind==8||kind==3||kind==16){
            vec2 sq=vec2(grain.x,kind==3?grain.y:grain.z);
            vec2 at=sq*51.;
            vec2 check1=smoothstep(vec2(.134),vec2(.211),sin(at));
            if(motif==1){
                float petals=smoothstep(.667,.813,cos(at.x)*cos(at.y));
                c+=vec3(.137,.138,.102)*petals;
            }else if(motif==2)c*=.821+.129*(check1.x+check1.y);
            else c*=.93+.093*smoothstep(.347,.459,cos((at.x+at.y)*1.18));
        }
    }
    if(kind==1||kind==5){
        float lines=grain.x+grain.y+.479*grain.z;
        float board=abs(n.y)>.79?grain.z:grain.y;
        if(kind==5&&abs(grain.x)>1.778&&grain.z>-.72)board=grain.x;
        float knot=41.33*board+.39*sin(lines*8.27+board)+.24*sin(lines*13.);
        c*=.979+.018*sin(7.91*knot)+.023*cos(knot*1.907+sin(1.03*knot));
    }
    float dusk=day_phase.y;
    float edge=pow(1.-max(dot(n,eye),0.),3.);
    float shade=clamp(.71+n.y*.112+n.z*.089,.47,.93);
    vec4 sun=daylight(point+n*.044);
    float ao=.421+.579*smoothstep(.237,.841,sun.x);
    vec3 light=mix(vec3(.883,.907,.991),vec3(.657,.616,.765),dusk)*shade;
    vec3 noon=beam(n,point,vec3(.394,.508,-1.),sun.b);
    vec3 sunset=beam(n,point,vec3(-.301,.28,-1.),sun.a);
    float late=smoothstep(.322,.938,dusk);
    vec3 direct=mix(noon*vec3(.579,.51,.344),sunset*vec3(.771,.4,.153),late);
    direct*=1.-.918*max(day_phase.z,sunshower.x);
    light+=direct;
    light+=mix(vec3(.161,.182,.238),vec3(.221,.138,.079),dusk)*sun.g;
    light+=vec3(.038,.047,.083)*(1.-smoothstep(-3.36,-1.02,point.z));
    light+=vec3(.128,.148,.177)*clamp(.4-n.z,.0,1.)*sun.y;
    vec3 lamp=vec3(1.,.57,.239);
    vec3 ledge=vec3(abs(point.x)-3.423,point.y-2.02,point.z+1.936);
    light+=lamp*(.163+.21*dusk)*pool(ledge*.696);
    light+=lamp*(.226+.076*dusk)*pool(vec3(point.x,point.y-1.64,point.z+2.631)*.741);
    float lights=glow(west,point,n)+glow(mast,point,n)+glow(east,point,n);
    light+=min(lights,1.27)*vec3(.731,.494,.25);
    float foot=(1.-smoothstep(.048,.438,length(boots.xz-point.xz)))*(1.-smoothstep(.11,.44,point.y));
    if(point.y<.079) {
        vec2 reach=max(vec2(.0),abs(point.xz+vec2(0.,1.143))-vec2(2.646,.397));
        vec2 crossbar=max(vec2(.0),vec2(abs(abs(point.x)-2.236)-.38,abs(point.z-.55)-1.195));
        ao*=.716+.284*smoothstep(.0,.473,min(length(reach),length(crossbar)));
    }
    if(kind==7||kind==8){
        float blanket=sin(185.*grain.x)*sin(219.*grain.z);
        c*=.995+.037*blanket;
    }
    vec3 shaded=light*c*ao*(1.-foot*.436);
    shaded+=vec3(.128,.068,.022)*min(lights,1.39);
    shaded+=direct*(.233+.173*edge);
    if(kind==1||kind==6||kind==9)shaded+=edge*vec3(.052,.043,.033)*sun.g;
    if(kind==2||kind==6||kind==9||kind==13||kind==15){
        vec3 halfv=normalize(eye+vec3(.27,.696,-.615));
        float spark=pow(max(.0,dot(n,halfv)),22.);
        shaded+=spark*vec3(.237,.192,.102)+edge*vec3(.117,.079,.053);
    }
    if(kind==3)shaded+=vec3(.159,.113,.062)*(1.-smoothstep(-2.5,-1.61,point.z));
    if(kind==10)shaded=mix(c*vec3(.836,.941,1.)+vec3(.24,.154,.033),c*1.053+vec3(.083,.137,.166),day_phase.z);
    if(kind==11)shaded=mix(shaded,c*1.18+vec3(.21,.103,.027),awake);
    if(kind==12){
        float face=max(.0,dot(n,eye));
        float hot=1.-smoothstep(.0,.068,abs(grain.y-.153));
        vec3 glass=mix(shaded,vec3(.286,.396,.41),.617)+edge*vec3(.134,.183,.184);
        vec3 wick=pigment*vec3(1.179,1.008,.767)+vec3(.741,.332,.112)*hot*face;
        shaded=mix(glass,wick+vec3(.185,.109,.048),awake);
    }
    if(kind==14)shaded=mix(shaded,vec3(1.,.683,.321)+pigment*vec3(.196,.307,.357),.858*awake);
    ALBEDO=shaded;
}
