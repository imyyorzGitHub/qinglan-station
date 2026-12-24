#include "res://shaders/atmosphere.gdshaderinc"
#include "res://shaders/horizon.gdshaderinc"
uniform sampler2D texture_a : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D texture_b : source_color,filter_linear_mipmap,repeat_enable;
#include "res://shaders/sightline.gdshaderinc"
uniform int kind = 0; // stucco, glass, banners, leaves, light, distant, copper
uniform float dry=0.;
global uniform vec4 oven_glow;
varying vec3 point;
varying vec3 base;
varying vec3 face;
varying vec3 additive;
varying vec2 dabs;
varying float haze;
void vertex() {
    vec3 q=VERTEX;
    point=(MODEL_MATRIX*vec4(q,1.)).xyz;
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
void fragment(){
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
    if(view_pass && (kind==7 || kind==8 || kind==13) && open_view(point,CAMERA_POSITION_WORLD)<screen_dither(FRAGCOORD.xy)){discard;}
    if(view_pass && follow_view>0. && kind<15 && kind!=5 && kind!=14 && kind!=13 && kind!=7 && kind!=8 && kind!=9 && kind!=10){
        if(blocks_hero(point,CAMERA_POSITION_WORLD,FRAGCOORD.xy)){discard;}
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
    if(kind==22){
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
    if(kind==9){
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
    if(kind==6){
        vec3 half_v=normalize(normalize(CAMERA_POSITION_WORLD-point)+sun_v);
        c+=vec3(.32,.29,.17)*smoothstep(.819,.954,dot(half_v,n));
    }
    if(kind==11) {
        c=mix(c*vec3(.93,.94,.981),vec3(.591,.459,.309),.29);
    }
    float occlusion=.0;
    if(kind!=1 && kind!=12 && kind!=13 && kind!=14 && kind!=4 && kind!=5 && kind!=9 && kind!=11 && kind<15) {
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
    vec3 atten=vec3(.95,1.,.94)*min(.626,occlusion);
    ambient*=1.-atten*.749;
    additive*=1.-atten*.286;
    float haze_here=haze;
    if(sunshower.y>.001 && (kind==0 || kind==7 || kind==11 || kind==20)){
        float wet=sunshower.y*smoothstep(.42,.88,n.y);
        vec3 eye=normalize(CAMERA_POSITION_WORLD-point);
        float glint=pow(sat(dot(n,normalize(sun_v+eye))),22.);
        float rim=pow(1.-sat(dot(n,eye)),4.);
        c*=mix(vec3(1.),vec3(.781,.816,.867),wet);
        c+=vec3(.431,.561,.611)*wet*(rim*.293+glint*.51);
    }
    if(kind==14){
        vec2 valley=vec2(point.x+.64*point.z,point.y+.08*point.x);
        float paper=texture(texture_a,valley*vec2(.043,.071)).g-.767;
        float woods=texture(texture_b,valley*vec2(.08,.107)).r-.629;
        float rim=smoothstep(-.09,.084,nd+.251*paper);
        float light=clamp(.54+base.g*2.389-base.b*2.94+.446*rim+.969*paper+.597*woods,.0,1.);
        vec3 shadow=vec3(.138,.393,.57);
        vec3 sky_blue=vec3(.17,.517,.731);
        vec3 medium=mix(shadow,sky_blue,smoothstep(4.,17.,point.y));
        vec3 heather=mix(vec3(.29,.617,.511),vec3(.60,.732,.563),smoothstep(.54,.658,light));
        c=mix(medium,heather,light*.85);
        c+=vec3(.03,.066,.055)*(2.6*paper+.76*woods);
        c=mix(c,vec3(.244,.271,.449)+vec3(.42,.134,.076)*light,day_phase.y*.849);
        c=mix(c,vec3(.157,.184,.335),day_phase.z*.8);
        float fog=1.-smoothstep(.0,7.,point.y+.43*paper+.131*woods);
        haze_here=clamp(.087+.617*haze+.18*fog,.31,.851);
        additive=vec3(.0);
        ambient=vec3(1.);
    }
    if(kind==5) {
        vec2 washes=vec2(point.x+.86*point.z,.331*point.x+point.y);
        float trees=texture(texture_b,washes*.062).r;
        float paper=texture(texture_a,washes*.136).g;
        float shade=smoothstep(.031,.263,base.g-base.r);
        float ink=clamp((trees-.629)*2.1+(paper-.755)*2.8,-.66,.68);
        float lit=dapple_light(nd);
        vec3 salt=mix(vec3(.166,.313,.481),vec3(.347,.623,.576),lit);
        ambient=mix(ambient,vec3(.92,.944,.927),.71);
        haze_here=clamp(haze*.837+.022,.169,.812);
        c=mix(base,salt,.17+shade*.137);
        c=c*(.916+.283*ink+.127*lit);
        c+=vec3(.115,.098,.064)*smoothstep(.04,.466,ink)*shade;
        c=mix(vec3(.669,.87,.811),c,smoothstep(.0,.232,point.y+ink*.11));
        additive*=.487;
        if(day_phase.z>.005){
            // The green shutters on the far cape have their own paint
            // swatch even in the smallest LOD. Leave a few rooms asleep.
            float glass=1.-smoothstep(.021,.052,distance(base,vec3(.13333,.38824,.38039)));
            float warm=day_phase.z*glass*smoothstep(-.58,.02,cos(point.x*.68-point.z*.477+point.y*.531));
            c*=mix(vec3(1.),vec3(.512,.518,.741),day_phase.z);
            c=mix(c,vec3(1.,.754,.415),warm);
            ambient+=vec3(.456,.26,.04)*warm;
            haze_here*=1.-.769*warm;
        }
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
