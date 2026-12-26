#include "res://shaders/atmosphere.gdshaderinc"
#include "res://shaders/trade_wind.gdshaderinc"
#include "res://shaders/quay_light.gdshaderinc"
#include "res://shaders/horizon.gdshaderinc"
uniform sampler2D texture_a : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D texture_b : source_color,filter_linear_mipmap,repeat_enable;
#include "res://shaders/sightline.gdshaderinc"
uniform int kind = 0; // stucco, glass, banners, leaves, light, distant, copper
uniform float dry=0.;
uniform bool street_lamp=false;
uniform float hearth_mask=-1.;
global uniform vec4 oven_glow;
varying vec3 point;
varying vec3 base;
varying vec3 face;
varying vec3 additive;
varying vec2 dabs;
varying float haze;
varying float lamp_visibility;
void vertex() {
    vec3 q=VERTEX;
    point=(MODEL_MATRIX*vec4(q,1.)).xyz;
    // On Compatibility, a MultiMesh has a common transform in fragment().
    // Sample the instance origin while the vertex stage still has it.
    lamp_visibility=street_lamp?lamppost_view(MODEL_MATRIX[3].xyz,CAMERA_POSITION_WORLD):1.;
    base=to_srgb(COLOR.rgb);
    face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    dabs=vec2(q.x-q.z,q.y+.382*q.x+.39*q.z)+vec2(.31,.73);
    haze=mist(distance(CAMERA_POSITION_WORLD,point));
    if(kind==19){
        float flag=1.-smoothstep(.239,.576,COLOR.a);
        float sway=breeze(point,TIME)*wind_power*flag;
        VERTEX.x+=.072*sway;
        VERTEX.y+=.034*sway;
    }
    if(kind==2 || kind==3 || kind==8){
        float w=breeze(point,TIME)*wind_power;
        float k=1.-COLOR.a;
        if(kind==2 || kind==8){
            VERTEX.x+=k*w*.156;
            VERTEX.y+=k*abs(w)*.074;
            VERTEX.z+=k*(.067+w*.146);
        }else{
            VERTEX.x+=w*k*.078;
            VERTEX.z+=w*k*.031;
        }
    }
}
#include "res://shaders/counter.gdshaderinc"
void fragment(){
    if(behind_counter(FRAGCOORD.xy,PROJECTION_MATRIX[3][3])){discard;}
    bool view_pass=PROJECTION_MATRIX[3][3]<.5;
    if(view_pass && follow_view>0. && kind==20){
        vec3 axis=girl_position+vec3(.0,1.03,.0)-CAMERA_POSITION_WORLD;
        vec3 ray=point-CAMERA_POSITION_WORLD;
        float t=dot(ray,axis)/max(.01,dot(axis,axis));
        vec2 trunk=MODEL_MATRIX[3].xz-girl_position.xz;
        vec2 toward=CAMERA_POSITION_WORLD.xz-girl_position.xz;
        bool across=dot(trunk,toward)>.628*length(trunk)*length(toward);
        if(t<.951 && (across || dot(trunk,trunk)>1.15)){
            vec3 radius=ray-axis*t;
            float mask=length(radius*vec3(1.,.57,1.))/clamp(t,.51,1.);
            if(smoothstep(.378,.653,mask)<screen_dither(FRAGCOORD.xy)){discard;}
        }
    }
    if(view_pass && (kind==7 || kind==8 || kind==13)){
        float exposed=street_lamp?lamp_visibility:open_view(point,CAMERA_POSITION_WORLD);
        if(exposed<screen_dither(FRAGCOORD.xy)){discard;}
    }
    if(view_pass && counter_cut<.0 && follow_view>0. && (kind<15 || kind==18 || kind==23 || kind==24) && kind!=13 && kind!=7 && kind!=8 && kind!=9 && kind!=10){
        if(hearth_mask>=.0){
            if(hearth_mask>screen_dither(FRAGCOORD.xy)){discard;}
        }else if(blocks_hero(point,CAMERA_POSITION_WORLD,FRAGCOORD.xy)){discard;}
    }
    vec3 n=normalize(face);
    float nd=dot(n,sun_v);
    float grain=(texture(texture_a,dabs*.531).g-.78)*.379;
#ifdef SOFTWARE
    float rough=grain*.5;
#else
    float rough=(texture(texture_b,dabs*1.83).r-.678)*.513;
#endif
    vec3 c=base*(.978+grain+rough);
    float worn=1.-smoothstep(.089,.438,point.y);
    c*=1.-worn*.16;
    vec3 ambient=fill_color()*(.923+.1*n.y);
    if(kind==18){
        // Pale light from the serving window, honey light from the nook.
        // The three oak shelves are fixed in the bakery's frame.
        float recess=1.-smoothstep(-3.04,-2.62,point.z);
        float side=.966+.035*cos(point.x*6.09);
        vec3 fill=mix(vec3(.946,.831,.746),vec3(1.123,.866,.556),day_phase.y);
        ambient=fill*(.937+min(.169,.189*n.y+.127*n.z)-.118*recess);
        c=base*(.972+grain*.491+rough*.214)*side;
    }
    if(kind==15 || kind==16){
        c=base*(.998+grain*.451);
        ambient=mix(ambient,vec3(.81,.853,.889),.52);
    }
    if(kind==19){
        // A thin layer of canvas backlit by the sky. The silhouette
        // stays solid even when the camera rises over a swept brim.
        ambient=mix(ambient,vec3(.927,.962,.988),.493);
        c+=vec3(.037,.044,.051)*(1.-sat(nd));
        vec3 spec=normalize(normalize(CAMERA_POSITION_WORLD-point)+sun_v);
        c+=sunshower.x*.06*pow(sat(dot(spec,n)),16.);
    }
    if(kind==22 || kind==24){
        vec3 eye=normalize(CAMERA_POSITION_WORLD-point);
        float wicker=smoothstep(.39,.83,n.y);
        float light=pow(1.-sat(dot(n,eye)),3.);
        c=base*(.984+.463*grain+.067*rough+.061*wicker);
        c+=vec3(.048,.029,.018)*(1.18*wicker+.633*light);
        ambient=mix(ambient,vec3(.925,.876,.842),.422);
    }
    if(kind==21){
        vec3 eye=normalize(CAMERA_POSITION_WORLD-point);
        vec3 h=normalize(eye+vec3(-.43,.81,.61));
        float skin=dot(h,n);
        float rim=1.-sat(dot(n,eye));
        ambient=mix(ambient,vec3(.986,.946,.846),.78);
        c=base*vec3(1.054,1.046,.98)*(.948+grain*.463+.078*n.y);
        if(c.r>.66 && c.g>.16){
            c+=vec3(.17,.116,.059)*rim*rim;
            c+=vec3(.311,.422,.323)*smoothstep(.976,.998,skin);
        }
    }
    if(kind==9 || kind==23){
        // Golden pastry, warm even in the shadow of the awning.
        ambient=mix(ambient,vec3(.928,.894,.841),.773);
        c*=vec3(1.041,1.006,.982);
    }
    if(kind==1){
        vec3 view=normalize(CAMERA_POSITION_WORLD-point);
        vec3 reflect_v=reflect(-view,n);
        float sheen=smoothstep(.18,.44,reflect_v.y);
        float glint=smoothstep(.82,.94,abs(sin(reflect_v.y*21.+reflect_v.x*5.6+rough)));
        c=mix(c,vec3(.84,.946,.98),.12+.29*sheen+.089*glint);
        c=mix(c,vec3(1.,.716,.35),day_phase.y*.83+.14*day_phase.z);
        ambient+=.91*day_phase.y;
    }
    if(kind==12){
        // Headlamps are lit, but the two little cabs reflect the sky.
        vec3 view=normalize(CAMERA_POSITION_WORLD-point);
        vec3 mirror=reflect(-view,n);
        float high=smoothstep(-.2,.51,mirror.y);
        vec3 dawn=mix(vec3(.31,.522,.647),vec3(.75,.891,.93),high);
        vec3 sunset=mix(vec3(.209,.293,.434),vec3(.796,.546,.44),high);
        vec3 glass_color=mix(dawn,sunset,day_phase.y);
        float stripe=sin(dabs.x*10.6+dabs.y*9.1+mirror.x*2.6+mirror.y+grain*.86);
        vec3 flash=vec3(.96,1.,1.)*(.29*high+.22);
        c=mix(base,glass_color,.78)+flash*(.6*smoothstep(.34,.46,stripe)-.312*smoothstep(.64,.73,stripe)+.63*smoothstep(.94,.96,stripe));
        ambient=vec3(.81,.846,.92);
    }
    if(kind==4 || kind==13){
        c=base;
        ambient=vec3(1.)+day_phase.y*.38;
    }
    if(kind==3){
        c=mix(c,vec3(.805,.579,.269)*(.83+grain),dry);
    }
    if(kind==6 || kind==26){
        vec3 half_v=normalize(normalize(CAMERA_POSITION_WORLD-point)+sun_v);
        c+=vec3(.32,.29,.17)*smoothstep(.819,.954,dot(half_v,n));
    }
    if(kind==11) {
        c=mix(c*vec3(.93,.94,.981),vec3(.591,.459,.309),.29);
    }
    float occlusion=.0;
    if(kind!=1 && kind!=12 && kind!=13 && kind!=4 && kind!=9 && kind!=11 && kind<15) {
        occlusion=corner_shade(point,n);
    }
    if(day_phase.z>.01){
        if(kind==1){
            float warm=smoothstep(.08,.46,base.g);
            c=mix(c,vec3(.98,.654,.276)+grain*.47,day_phase.z*(.52+.43*warm));
        }
        if(point.z>20. && point.z<37.2 && abs(point.x-3.2)<3.29){
            float pool=abs(mod(point.z-24.25+2.22,4.44)-2.22);
            float wash=(1.-smoothstep(.32,2.32,pool))*(1.-smoothstep(1.2,3.1,point.y));
            ambient+=day_phase.z*wash*vec3(.541,.278,.081);
        }
    }
    vec3 direct=sun_color();
    additive=max(vec3(0.),direct-ambient)*dapple_light(nd);
    if(kind==25){
        // Salt-white down has a warm glazed edge and a cool reflected
        // underside. Keep detail in the brightest part of the crown.
        float rim=1.-smoothstep(.042,.271,dot(n,normalize(CAMERA_POSITION_WORLD-point)));
        c=base*(.941+.031*n.y+.261*grain);
        // The barbules in Sugar's collar reflect teal at grazing
        // angles and plum at normal incidence. The alula stays matte.
        if(COLOR.a<.91){
            float ray=dot(n,normalize(CAMERA_POSITION_WORLD-point));
            float violet=smoothstep(.51,.916,ray+.041*n.y+.12*grain);
            c=mix(c,mix(vec3(.154,.552,.526),vec3(.557,.306,.557),violet),
                (.502+.126*n.y)*smoothstep(.12,.691,1.-COLOR.a));
        }
        c*=mix(vec3(1.),vec3(.621,.592,.638),rim*.568);
        ambient=mix(ambient,vec3(.751,.814,.899),.37);
        additive=max(vec3(0.),min(direct,vec3(1.049,1.038,1.019))-ambient)*(.21+.661*dapple_light(nd)+.118*n.y);
    }
    vec3 atten=vec3(.95,1.,.94)*min(.626,occlusion);
    ambient*=1.-atten*.749;
    additive*=1.-atten*.286;
    additive*=1.-.536*shade_in_breeze(point,sun_v);
    float haze_here=haze;
    if(sunshower.y>.001 && (kind==0 || kind==7 || kind==11 || kind==20)){
        float wet=sunshower.y*smoothstep(.42,.88,n.y);
        vec3 eye=normalize(CAMERA_POSITION_WORLD-point);
        float glint=pow(sat(dot(n,normalize(sun_v+eye))),22.);
        float rim=pow(1.-sat(dot(n,eye)),4.);
        c*=mix(vec3(1.),vec3(.781,.816,.867),wet);
        c+=vec3(.431,.561,.611)*wet*(rim*.293+glint*.51);
    }
    if(whale_signal.w>.001){
        if(kind!=4 && kind!=13 && kind!=1){
            float pool=lamp_pool(point);
            c=indigo(point,n,c,pool);
            ambient*=vec3(.614,.661,.903);
            ambient+=vec3(.751,.405,.109)*pool*(.624+.376*n.y);
            additive*=vec3(.509,.678,.814);
        }
        c+=two_bells(point,n,c,.028)*1.643;
        float foot2=second_footprint(point);
        ambient*=1.-foot2*.511;
        additive*=1.-foot2*.723;
    }
    if(oven_glow.w>.001){
        vec3 rd=oven_glow.xyz-point;
        float power=1.-smoothstep(.053,1.39,dot(rd,rd));
        float reflected=.273+.727*max(.0,dot(normalize(rd+vec3(.0001)),n));
        c+=oven_glow.w*power*reflected*vec3(.299,.092,.012);
    }
#ifdef SOFTWARE
    ALBEDO=c*(1.-haze_here)*(ambient+additive*.88)+mist_color()*haze_here;
#else
    ALBEDO=c*(1.-haze_here);
    EMISSION=ALBEDO*ambient+mist_color()*haze_here;
}
void light(){
    DIFFUSE_LIGHT+=additive*ATTENUATION;
#endif
}
