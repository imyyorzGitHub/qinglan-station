shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
uniform sampler2D washes : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D paper : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 room;
uniform sampler2D illumination : filter_linear, repeat_disable;
uniform int type_of=0;
uniform float shelf_light=0.;
uniform float inspecting=0.;
uniform vec3 boots=vec3(20.);
uniform vec3 shadow=vec3(20.);
varying vec3 world;
varying vec3 local;
varying vec3 paint;
varying vec3 normal;
varying vec2 uv;
void vertex(){
    local=VERTEX;
    paint=to_srgb(COLOR.rgb);
    normal=normalize(MODEL_NORMAL_MATRIX*NORMAL)*vec3(-1.,1.,-1.);
    if(type_of==2||type_of==3){
        float power=1.-COLOR.a;
        float air=power*breeze(VERTEX,TIME);
        if(type_of==2) {
            VERTEX.z+=air*.256+.13*power;
            VERTEX.x-=air*.071;
            VERTEX.y+=abs(air)*.081;
        } else {
            VERTEX.z-=air*.071;
            VERTEX.x+=air*.063;
        }
    }
    world=((MODEL_MATRIX*vec4(VERTEX,1.)).xyz-room)*vec3(-1.,1.,-1.);
    uv=vec2(VERTEX.x+VERTEX.z*.71,VERTEX.y-VERTEX.z*.67);
}
float atten(vec3 p,float r){
    return 1./(1.+dot(p,p)*(1./(r*r)));
}
float box_shade(vec2 p,vec2 a,vec2 r){
    return 1.-smoothstep(-.16,.29,length(max(abs(p-a)-r,vec2(0.))));
}
vec4 reading(float tile,vec2 p){
    vec2 a=vec2(mod(tile,10.),floor(tile*.1))*vec2(160.,96.);
    return texture(illumination,(a+p)/vec2(1600.,768.));
}
vec4 volume(vec3 q){
    vec3 p=(q+vec3(5.,0.,3.))*16.;
    vec2 xz=clamp(p.xz,vec2(.51),vec2(159.49,95.49));
    float layer=clamp(p.y-.5,0.,78.999);
    float i=floor(layer);
    return mix(reading(i,xz),reading(i+1.,xz),fract(layer));
}
void fragment(){
    vec3 n=normalize(normal);
    if(!FRONT_FACING) n=-n;
    vec3 v=normalize((CAMERA_POSITION_WORLD-room)*vec3(-1.,1.,-1.)-world);
    vec2 plane=vec2(world.x+.57*world.z,world.y+.25*world.z);
    float patches=texture(washes,uv*.413).g-.719;
    float dotty=texture(paper,plane*1.79).g-.77;
    vec3 c=paint*(1.+.25*patches+.318*dotty);
    float up=clamp(n.y,.0,1.);
    float ambient=.77+.133*n.y+.043*n.z;
    float sky=atten((world-vec3(-.13,1.84,-2.44))*vec3(.73,1.,1.),2.37);
    float light=atten(world-vec3(-1.82,1.03,-2.23),.91);
    light+=.89*atten(world-vec3(-2.08,3.09,-.43),1.23);
    light+=.82*atten(world-vec3(2.43,2.93,-.74),1.44);
    light+=.72*atten(world-vec3(4.35,1.66,.73),1.03);
    vec4 vis=volume(world+n*.087);
    float occlusion=.36+.64*smoothstep(.245,.831,vis.r);
    light=mix(light,vis.g*1.51,.74);
    vec3 lamplight=vec3(1.,.59,.286)*light;
    float lambert=dapple_light(dot(n,normalize(vec3(-.51,.76,.45))));
    vec3 baked=vec3(1.,.91,.872)*ambient+vec3(.112,.126,.144)*lambert;
    baked+=.156*vec3(.91,1.,1.078)*sky;
    baked*=occlusion;
    baked=mix(baked,baked*vec3(.719,.657,.723),day_phase.y);
    baked+=lamplight*(.194+.416*day_phase.y);
    // Project the curved fanlight and its mullions along the rake of the sun.
    float z=world.z+2.89;
    vec2 beam=world.xy+vec2(.19,.563-.26*day_phase.y)*z-vec2(-.19,2.13);
    float aperture=length(vec2(beam.x,max(0.,beam.y)));
    float penumbra=.063+.071*z;
    float clear=(1.-smoothstep(1.32-penumbra,1.32+penumbra,aperture))*smoothstep(-1.23,-1.09,beam.y);
    clear*=.56+.44*smoothstep(.0,penumbra*.71,min(abs(beam.x),abs(beam.y)));
    clear*=.81+.19*smoothstep(.0,penumbra*.5,abs(abs(beam.x)-.79));
    clear=mix(clear,mix(vis.b,vis.a,day_phase.y),.821)*smoothstep(.23,.54,z);
    if(world.y<.857&&world.y>.82&&type_of!=8) {
        vec2 table=world.xz-vec2(2.69,-1.76);
        vec2 folded=vec2(abs(table.x)-.661,table.y);
        float shadow_l=atten(vec3(folded.x,0.,(folded.y+.12)*1.29),.286);
        shadow_l+=box_shade(folded,vec2(.0,.448),vec2(.314,.09));
        shadow_l+=box_shade(table,vec2(.0,-.51),vec2(1.31,.024));
        baked*=1.-.51*sat(shadow_l);
    }
    if(world.y<.069){
        float boards=.75*sin(world.z*196.+.88*sin(world.x*3.88)+patches*6.)+.25*cos(world.z*93.1+dotty*5.);
        c*=1.+.061*boards;
        float stripe=box_shade(world.xz,vec2(-3.12,-1.19),vec2(.929,1.32));
        stripe+=box_shade(world.xz,vec2(2.69,-1.76),vec2(1.44,.66));
        stripe+=box_shade(world.xz,vec2(-.271,-2.03),vec2(.89,.37));
        stripe+=box_shade(world.xz,vec2(-3.32,1.22),vec2(.49,.297));
        stripe+=box_shade(world.xz,vec2(2.18,.99),vec2(.386,.28));
        baked*=1.-.29*sat(stripe);
        clear*=1.-sat(stripe*1.4);
        float contact=atten((world-boots)*vec3(1.,1.,1.62),.239);
        contact+=atten((world-shadow)*vec3(1.,1.,1.57),.267);
        float side=atten((world-boots+vec3(.159,.0,-.427))*vec3(1.,1.,.63),.28);
        side+=atten((world-shadow+vec3(.143,.0,-.47))*vec3(1.,1.,.63),.284);
        baked*=1.-.596*sat(contact)-.192*sat(side);
        clear*=1.-sat(2.5*contact+1.4*side);
    }
    if(type_of==6) {
        float shine=smoothstep(.812,.967,dot(normalize(v+vec3(.53,.8,.74)),n));
        c+=vec3(.282,.206,.147)*shine;
    }
    baked+=clear*(.386+.39*day_phase.y)*vec3(1.,.728,.389)*(.18+.82*up);
    if(type_of==2) baked+=sky*.162;
    if(type_of==4) {
        c=paint;
        baked=vec3(1.32,1.188,1.03);
    }
    if(type_of==8) baked=mix(baked,vec3(.787,.75,.743)+lambert*.29,.64);
    vec3 colour=c*baked;
    colour+=vec3(1.,.615,.297)*(.089+.058*day_phase.y)*clear;
    colour+=vec3(1.,.74,.31)*pow(light,.0+2.)*.033;
    if(type_of==10){
        float ray=dot(n,normalize(vec3(-.58,1.,-.714)));
        float flesh=.654+.187*smoothstep(-.32,.671,ray)+.121*smoothstep(.124,.247,ray);
        colour=c*flesh*vec3(.995,.946,.918)+vec3(.043,.028,.016);
        colour=mix(colour,vec3(.878,.461,.308)*c,.236*(1.-up));
        float rim=pow(1.-clamp(dot(n,v),.0,1.),3.);
        colour*=1.-.286*rim;
        colour+=.074*vec3(1.,.786,.416)*smoothstep(.78,.92,ray);
        colour*=.89+.11*smoothstep(.778,.919,world.y);
    }
    if(type_of==9){
        // Copper edges reflect the window. Keep felt and wood grain
        // readable in direct afternoon light and under the night lamp.
        vec3 soft=c*vec3(.908,.879,.864)*(.754+.159*lambert+.09*up);
        colour=mix(soft,colour,.242);
        colour-=.671*max(vec3(.0),colour-.861);
    }
    // The cupboard sits in a recess. Light the whole desk from the
    // little souvenir when it is brought close and the wick is lit.
    if (world.x>2.1 && world.z<-.91) {
        float dist=length((world-vec3(3.18,1.486,-1.827))*vec3(.93,1.,1.72));
        float spotlight=1.-smoothstep(.238,.531,dist);
        colour*=1.-inspecting*(1.-spotlight)*.618;
        colour+=spotlight*inspecting*.088*c;
        colour-=max(vec3(.0),colour-.854)*(.517*spotlight*inspecting);
        colour+=vec3(1.,.466,.119)*shelf_light*(.373+.033*sin(TIME*6.3))*atten(world-vec3(3.18,1.466,-1.827),.316);
        if(type_of==8){
            float rim=pow(1.-clamp(dot(v,n),.0,1.),4.);
            colour+=rim*vec3(.109,.109,.079)*inspecting*spotlight;
        }
    }
    ALBEDO=colour;
}
