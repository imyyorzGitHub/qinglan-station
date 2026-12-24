shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
uniform float rate=1.;
uniform float mouth=10.;
uniform vec2 paddles=vec2(0.); // revolutions in blades, engagement
uniform int type=0;
uniform sampler2D paint: source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D leaves: source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D terrain : filter_linear, repeat_disable;
uniform sampler2D shelter : hint_default_black, filter_linear_mipmap, repeat_disable;
uniform vec4 brood[4]; // x,z,heading,speed
uniform vec4 fleet[4]; // paper boats, negative speeds while put away
uniform vec4 steps[4]; // x,z,age,weight
varying vec3 pos;
void vertex(){
    pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float band(float x,float width){
    float w=width+.383*fwidth(x);
    return 1.-smoothstep(w*.139,w,abs(x));
}
vec3 pool(vec3 p,vec3 eye,float t,float brook){
    vec2 x=p.xz;
    float directed=brook*(1.-smoothstep(1.91,4.91,p.z));
    vec2 shift=vec2(.018*t,-t*(.064+.582*directed));
    vec2 bent=vec2(sin(x.y*3.+t*.379),sin(x.x*5.53-x.y*1.243-t*.497));
    vec2 q=x+.063*bent;
    float scatter=texture(paint,q*.112+shift*.481).g-.792;
    float light=texture(paint,x.yx*vec2(.216,.15)-shift*.391).r-.665;
    float wave=texture(paint,q*vec2(.29,.561)+shift).r-.671;
    float noise=(2.265*scatter+2.167*wave+2.8*light);
    vec2 flick=q+vec2(wave,light)*.14;
    float stroke=texture(paint,flick*vec2(.48,1.79)+vec2(.051,-.144)*t).g-.78;
    float broken=texture(paint,flick.yx*vec2(.87,1.686)-.62*shift).r-.684;
    float floor_y=texture(terrain,x/96.4+.5).r;
    float depth=smoothstep(-.053,.349,p.y-floor_y+.026*noise);
    float bank_shade=texture(shelter,x*(1./72.)+.5).r;
    vec3 bed=mix(vec3(.685,.818,.574),vec3(.206,.677,.564),depth);
    bed=mix(bed,vec3(.026,.47,.518),smoothstep(.023,.454,depth)*(.52+1.52*scatter));
    bed+=vec3(.122,.171,.108)*(4.1*light+1.67*wave);
    vec2 ray=eye.xz/max(.241,eye.y);
    vec2 up=x-ray*2.41+vec2(stroke,broken)*1.481;
    vec4 boughs=texture(leaves,up*.103-scatter*.286);
    float reflection=.159+.72*(1.-smoothstep(.056,.751,eye.y));
    vec3 sky=mix(vec3(.501,.817,.903),vec3(.836,.9,.949),smoothstep(-.1,.251,scatter+light*.711));
    vec3 shade=mix(vec3(.079,.324,.262),vec3(.238,.576,.284),boughs.g);
    float crown=smoothstep(-.081,.049,boughs.a-.432+light*2.9)*(.28+.748*smoothstep(.24,.75,depth));
    vec3 c=mix(bed,mix(sky,shade,crown),reflection*.836);
    // The baked channel is occlusion *on the stream bed*. A river
    // stone cannot cast a black spot on water above its crown.
    float length_to_bed=clamp(p.y-floor_y,.0,.42);
    vec2 bed_pos=x+.136*vec2(wave,light)-length_to_bed*.28*eye.xz;
    float stone=texture(shelter,bed_pos*(1./72.)+.5).r;
    float bank=smoothstep(.063,.56,bank_shade)*(.423-.223*depth);
    vec3 river_stone=mix(vec3(.20,.444,.411),vec3(.698,.789,.568),smoothstep(.56,.96,stone+.61*light));
    river_stone*=1.+.84*stroke+.32*scatter;
    c=mix(c,river_stone,smoothstep(.321,.881,stone)*.62*(1.-reflection));
    c=mix(c,c*vec3(.32,.54,.781),bank);
    c=max(c,vec3(.073,.307,.332));
    vec3 white=vec3(.908,.994,.935);
    float glitter=smoothstep(.093,.167,stroke)*smoothstep(.013,.123,light+.41*scatter);
    float trace=smoothstep(.073,.118,broken)*smoothstep(.081,.141,stroke+.87*light);
    c=mix(c,white,clamp(.631*glitter+.395*trace,.0,.86));
    float rim=band(p.y-floor_y-.041+noise*.024,.027);
    c=mix(c,vec3(.821,.967,.749),rim*(.231+.467*smoothstep(-.174,.29,noise)));
    if(brook>.5){
        float froth=band(abs(x.x+16.55-.14*sin(p.z*.63))-.886+.081*noise,.124);
        float foam=smoothstep(.031,.103,stroke+wave);
        vec2 splash=(p.xz-vec2(-16.53,-15.84))*vec2(1.,.823);
        float hit=length(splash)+.114*noise;
        float wake=.93*band(hit-.54*fract(.991*t),.048)+.4*band(hit-.36,.079);
        c=mix(c,white,clamp(wake*(.42+1.181*stroke)+.47*(1.-smoothstep(.07,.464,hit))+.16*foam,0.,.893));
        c=mix(c,white,directed*(.23+.56*foam)*froth);
        c+=directed*.12*smoothstep(.05,.137,light+scatter);
        // Two wakes spill from the ends of each actual paddle. The
        // first ripple grows downstream from the point of emergence.
        vec2 mill=x-vec2(-16.62,-10.21);
        if(abs(mill.y)<3.24){
            float end=abs(mill.x)+.071*noise;
            float outer=1.-smoothstep(.473,.695,end);
            float rear=mill.y-.506;
            float exit=rear+.112*noise+.211*wave;
            float travel=clamp(rear,0.,2.3);
            float echo=1.-smoothstep(.05,2.44,rear);
            float ruffle=1.-smoothstep(.016,.164,abs(exit));
            float trail=1.-smoothstep(.0,.175,abs(end-.563-.146*travel));
            float chop=band(sin(6.283185*(exit*1.2314-paddles.x)+noise*1.85),.167);
            float spit=smoothstep(-.034,.101,broken+wave*.67+.61*stroke);
            float heel=1.-smoothstep(.04,.31,abs(mill.y+.913+noise*.09));
            float swell=echo*smoothstep(-.27,.084,rear);
            float churn=(.37+.53*spit)*(.531+.39*chop);
            float waterline=(heel*.601+ruffle)*outer+swell*(.891*trail+.737*outer*chop);
            float shadow=outer*(1.-smoothstep(.11,1.372,abs(mill.y+.311)));
            c=mix(c,vec3(.153,.364,.352),shadow*.471);
            c=mix(c,vec3(.402,.878,.857),paddles.y*clamp(.308*waterline+.374*swell*outer,.0,.67));
            c=mix(c,white,paddles.y*clamp(waterline*(churn+.274)+swell*spit*outer*.469,.0,.942));
        }
        c=mix(c,vec3(.31,.864,.844),smoothstep(4.82,6.41,p.y)*.56);
    }else{
        for(int j=0;j<4;j++){
            vec4 boat=fleet[j];
            if(boat.w>=.0 && dot(boat.xy,boat.xy)>1.){
                vec2 ahead=vec2(sin(boat.z),cos(boat.z));
                vec2 delta=(x-boat.xy)*(j==0?.936:1.22);
                vec2 qy=vec2(dot(delta,ahead),dot(delta,vec2(-ahead.y,ahead.x)));
                float hull=length(qy*vec2(.331,1.));
                float trim=band(hull+.011*noise-.112,.016);
                float wash=1.-smoothstep(.102,.247,hull);
                float fall=clamp(.07-qy.x,.0,1.117);
                float crest=band(abs(qy.y)-.094-fall*.296+noise*.046,.024);
                float wake=crest*smoothstep(.06,.53,boat.w)*smoothstep(.0,.26,fall)*(1.-smoothstep(.397,.956,fall));
                c=mix(c,c*vec3(.342,.54,.552),wash*.76);
                c=mix(c,white,sat(trim*.476+.61*wake)*(.624+stroke*1.1));
                vec2 sail=delta-ray*.176+vec2(stroke,.53*broken);
                float reflection_d=length(vec2(dot(sail,ahead)*.63,dot(sail,vec2(-ahead.y,ahead.x))));
                c=mix(c,white,(1.-smoothstep(.048,.127,reflection_d))*.296);
            }
            vec4 duck=brood[j];
            float size=j==0?1.10:.581;
            vec2 head=vec2(sin(duck.z),cos(duck.z));
            vec2 across=vec2(-head.y,head.x);
            vec2 displacement=(x-duck.xy)/size;
            float range_d=length(displacement);
            vec2 local=vec2(dot(head,displacement),dot(across,displacement));
            float silhouette=length(local*vec2(.396,.52));
            c=mix(c,c*vec3(.214,.541,.413),.846*(1.-smoothstep(.039,.233,silhouette-.023*noise)));
            // The far side of the duck paints a broken reflection of breast,
            // bill and head. The wake is pinned to the direction of swimming.
            vec2 wobble=displacement+vec2(stroke,broken)*.59-ray*.102;
            float breast=length(vec2(dot(head,wobble)*.783,dot(across,wobble)));
            vec2 neck=wobble-ray*.103-head*.141;
            float cap=length(neck);
            float beak=length(neck-head*.156);
            vec3 down=j==0 ? vec3(.947,.979,.912) : vec3(1.,.76,.186);
            float mask=max(1.-smoothstep(.103,.187,breast),1.-smoothstep(.096,.126,cap));
            mask=max(mask,1.-smoothstep(.061,.084,beak));
            c=mix(c,mix(down,vec3(.997,.472,.126),1.-smoothstep(.049,.086,beak)),
                mask*(.41+.836*stroke+.531*broken));
            float r=length(local*vec2(.742,1.));
            float edge=band(r+.014*noise-.193,.019);
            float trail=clamp(-local.x,.0,1.32);
            float flow=smoothstep(.0,.694,duck.w);
            float arch=abs(local.y)-.19-.371*trail+.049*noise+.034*sin(19.*local.x+t*7.);
            float crest=band(arch,.021)+.61*band(arch-.119,.014);
            float tip=smoothstep(-.07,.16,-local.x)*(1.-smoothstep(.319,1.133,trail));
            float ring=band(r-.2-.537*fract(.731*t+duck.y*.425)+.016*noise,.017);
            float trail_mask=flow*tip*crest;
            float pale=ring*.271*(1.-smoothstep(.28,.72,r))+.596*edge+.54*trail_mask;
            c=mix(c,white,sat(pale*(.72+stroke*2.32+scatter*2.21)));
        }
    }
    // Four little rings persist in world space after each step.
    for(int j=0;j<4;j++){
        vec4 foot=steps[j];
        float a=foot.z;
        float r=length(x-foot.xy);
        float d=r-.08-.82*a+.013*noise;
        float crest=.71*band(d,.022)+.413*band(d+.121,.014);
        c=mix(c,white,sat(crest*(1.-smoothstep(.042,.993,a))*foot.w*(.79+stroke*3.94)));
    }
    return c;
}
void fragment(){
    vec3 eye=normalize(CAMERA_POSITION_WORLD-pos);
    vec3 c;
    if(type==1 || type==2){
        float tip=mouth-pos.z+.083*sin(pos.x*11.3+TIME*6.3);
        if(type==1 && tip<0.)discard;
        float extent=length((pos.xz-vec2(-17.,7.51))/vec2(3.32,2.73));
        float bed=abs(pos.x+16.55-.14*sin(.63*pos.z));
        if(type==2 && extent>1.217 && (bed>1.263 || pos.z>7.1)) discard;
        if(type==1 && bed>1.234 && extent>1.173 && pos.z<-1.36) discard;
        c=pool(pos,eye,TIME,type==1?1.:0.);
        if(type==1)c=mix(c,vec3(.91,1.,.982),.631*(1.-smoothstep(.02,.313,tip)));
    }else{
        vec2 coord=vec2(UV.x+.074*cos(4.*UV.y-1.9*TIME*rate),UV.y-.61*TIME*rate);
        float grain=texture(paint,coord*vec2(.77,.57)).g;
        float w=sin(coord.y*21.+4.*sin(UV.x*9.+TIME)+grain*8.);
        float bright=smoothstep(.82,.99,w)*smoothstep(.687,.85,grain);
        c=mix(vec3(.101,.596,.674),vec3(.387,.886,.855),.55+2.4*(grain-.74)+.135*w);
        if(type==3) c=mix(c,vec3(.846,1.,.969),.35);
        c+=bright*.321;
    }
    c*=mix(vec3(1.),sun_color(),.72);
    c=mix(c,vec3(.838,.627,.535)+vec3(.1*eye.x,.058,.045),.324*day_phase.y);
    c=mix(c,c*vec3(.577,.667,.921),day_phase.z);
    ALBEDO=mix(c,mist_color(),mist(distance(pos,CAMERA_POSITION_WORLD)));
}
