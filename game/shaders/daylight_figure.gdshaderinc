#include "res://shaders/lamplight.gdshaderinc"
#include "res://shaders/trade_wind.gdshaderinc"
global uniform vec3 day_phase;
global uniform vec4 sunshower;
global uniform vec4 oven_glow;
global uniform vec4 stationery_light;
global uniform vec4 brim_pivot;
global uniform vec4 brim_plane;
global uniform vec3 brim_side;
uniform vec3 light_dir = vec3(-0.60, 0.73, 0.41);
uniform int fabric = 0;
uniform float evening = 0.0;
uniform float night = 0.0;
uniform sampler2D sun_volume : hint_default_black, filter_linear, repeat_disable;
varying vec3 n;
varying vec3 base;
varying vec3 sight;
varying float aloft;
varying float fold;
varying vec2 thread;
varying vec3 to_brim;
vec2 plane_at(vec2 uv,float layer){
    vec2 cell=vec2(mod(layer,8.),floor(layer*.125));
    return (cell+uv)*vec2(.125,.2);
}
float shade_at(vec3 point){
    vec2 uv=clamp(point.xz/96.+.5,vec2(.003),vec2(.997));
    float h=clamp(point.y*2.+.5,.0,38.99);
    vec3 a=textureLod(sun_volume,plane_at(uv,floor(h)),0.).rgb;
    vec3 b=textureLod(sun_volume,plane_at(uv,floor(h)+1.),0.).rgb;
    vec3 v=mix(a,b,fract(h));
    return mix(mix(v.r,v.g,smoothstep(.071,.859,day_phase.x)),v.b,day_phase.y);
}
void vertex(){
    n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
#ifdef PORTRAIT
    face_point=vec2((UV2.x-.5)*32.,UV2.y*40.+116.);
#endif
    vec3 place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    sight=CAMERA_POSITION_WORLD-place;
    to_brim=brim_pivot.xyz-place;
    base=max(1.055*pow(max(COLOR.rgb,vec3(.000001)),vec3(.416666667))-.055,vec3(.0));
    fold=1.-COLOR.a;
    thread=vec2(UV.x-.5,(UV.y-.055)*1.88679);
    // Keep the face readable while still picking up the cast shadow of
    // the awning. Interpolate at the vertices so there is no screen noise.
    aloft=shade_at(place+vec3(.0,.088,.0));
    VERTEX=(MODELVIEW_MATRIX*vec4(VERTEX,1.0)).xyz;
    NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz);
}
// The hat is a tilted disk in its own moving space. Project *along
// the light ray*, including the small deformation at the outer edge.
float brim_shadow(vec3 L){
    float axis=dot(L,brim_plane.xyz);
    float height=dot(to_brim,brim_plane.xyz);
    float run=height/max(.084,axis);
    vec3 at=L*run-to_brim;
    float width=length(at)+.003*dot(at,brim_side);
    float k=smoothstep(-.087,.24,axis)*smoothstep(.002,.026,height);
    k*=1.-smoothstep(.54,1.031,run);
    float lengthwise=width-brim_pivot.w;
    float feather=.013+.077*max(.0,height);
    return k*(1.-smoothstep(-feather,feather,lengthwise));
}
// Indigo cotton. Use the unposed cloth coordinates so the slanted
// warp and the uneven wash stay on the knee when the fabric folds.
vec3 cotton(vec3 colour,vec2 p,float fine){
    float blue=smoothstep(.072,.159,colour.b-colour.r)*smoothstep(.125,.278,colour.g);
    float ecru=smoothstep(.762,.921,colour.g)*smoothstep(.632,.806,colour.b);
    float stroke=sin(dot(p,vec2(113.,62.))+.972*sin(p.y*147.));
    float stain=cos(61.*p.x-39.*p.y+stroke)*sin(124.*p.y+21.*p.x);
    float width=length(fwidth(p));
    float close=1.-smoothstep(.00087,.00245,width);
    float far=1.-smoothstep(.0042,.0132,width);
    vec2 lines=p*vec2(1767.,1346.);
    float twill=sin(lines.x+lines.y+.199*stroke);
    float pick=sin(p.x*1352.33)*cos(p.y*2138.);
    float thread_mark=close*(.51*twill+.385*pick+.12*twill*pick);
    float indigo=thread_mark+.233*stain*far+.142*stroke*fine;
    return vec3(.047,.052,.045)*indigo*blue+vec3(.024,.027,.025)*ecru*thread_mark;
}
vec3 weave_shape(vec2 p){
    // A slightly lopsided spiral, with short interlocked straws. Fade
    // the finest strands when each would be smaller than a pixel.
    float r=length(p);
    float angle=atan(p.y,p.x+.0001);
    float radial=r*107.31-angle*.159155+.072*sin(angle*8.+r*6.);
    float ribs=radial*6.2831853;
    float step_length=fwidth(r);
    float stitched=cos(ribs)+.451*cos(2.*ribs+.33);
    float height=1.-smoothstep(.0016,.0059,step_length);
    float plait=cos(138.*angle+2.01*sin(3.*angle)+1.68*sin(ribs));
    float plait_mask=height*(1.-smoothstep(.002,.004,step_length));
    float edge=smoothstep(.121,.20,r);
    // Each turn of the braid makes short diagonal marks, slightly
    // offset from those on the previous turn. Fade by footprint along
    // both axes. Evaluate on a circular path to avoid a visible join.
    float lateral=step_length/max(.001,r);
    float stride=60.*angle+2.4*sin(3.*angle+.63)+.816*cos(angle*7.);
    float march=stride+2.79*radial+1.3*sin(.186*radial);
    float dash=smoothstep(-.13,.377,cos(march));
    float cut=smoothstep(.597,.939,cos(ribs-.36*sin(march)));
    float blend=(1.-smoothstep(.0026,.0053,step_length))*(1.-smoothstep(.017,.033,lateral));
    return vec3(stitched*height,plait*plait_mask,dash*cut*blend)*edge;
}
void fragment(){
    vec3 N=normalize(n);
    vec3 L=normalize(light_dir);
    vec3 eye_vec=normalize(sight);
    float light=dot(N,L);
    float sun=smoothstep(-.065,.162,light);
    float crown=smoothstep(.56,.84,light);
    vec3 key=mix(vec3(1.016,1.005,.981),vec3(1.153,.91,.746),evening);
    vec3 penumbra=mix(vec3(.767,.753,.811),vec3(.826,.682,.723),evening);
    vec3 lit=base*mix(penumbra,key*(.958+.064*crown),sun);
    float edge=pow(clamp(1.-dot(N,eye_vec),0.,1.),3.6);
    float shade=smoothstep(.03,.986,aloft);
    float cavity=clamp(fold*1.04,.0,.95);
    float fall=1.-.75*shade;
    lit+=vec3(.16,.14,.083)*edge*sun*fall;
    lit+=base*(.057*N.y+.023);
    float fine=1.-smoothstep(.002,.005,length(fwidth(thread)));
    if(fabric==1){
        // Three broad planes, pink reflected light, a warm narrow band
        // around the chin. Leave the face and ink free of paper grain.
        float high=smoothstep(1.307+.132*thread.x,1.412+.112*thread.x,thread.y);
        float halfshade=smoothstep(-.395,.313,light);
        float blush=smoothstep(-.16,-.057,-abs(light+.027));
        lit=mix(base*vec3(.942,.844,.861),base*key,halfshade);
        lit+=vec3(.041,.007,.0)*blush+.023*base*crown;
        lit+=vec3(.118,.076,.05)*edge*sun*fall;
        lit*=mix(vec3(1.),vec3(.946,.857,.841),high*.71);
        lit*=1.-cavity*vec3(.201,.346,.333);
        lit+=vec3(.047,.019,.006)*cavity;
    }else if(fabric==2){
        lit=base;
    }else{
        if(fabric==0) lit+=cotton(base,thread,fine);
        if(fabric==3){
            float glint=dot(normalize(L+eye_vec+vec3(0.,.2,0.)),N);
            float band=abs(thread.y-.034*cos(thread.x*8.4)-1.349-.031*sin(49.*thread.x));
            float line=(1.-smoothstep(.004,.011,band))*smoothstep(.061,.336,light);
            float gold=smoothstep(.778,.926,glint)*(.62+.38*N.y);
            lit+=vec3(.089,.067,.044)*(.66*line+1.12*gold)*fall;
            lit+=vec3(.112,.082,.062)*edge*sun*fall;
            if(UV2.y>.026 && UV2.y<.978){
                // Brush marks run around the sculpted surface in the same
                // direction as the comb, including quick turns at the ends.
                vec2 strand=(UV2-vec2(.03,.057))/vec2(.94,.88);
                float across=strand.x+.0131*sin(10.13*strand.y+7.4*thread.x);
                float path=6.2831853*across;
                float hairline=1.-smoothstep(.01,.043,length(fwidth(strand)));
                float rib=cos(7.*path+.91*sin(path*3.67))+.39*sin(12.*path);
                float tip=smoothstep(.04,.43,strand.y)*(1.-smoothstep(.827,.992,strand.y));
                lit+=hairline*tip*vec3(.022,.013,.009)*rib;
                float notch=cos(5.*path)+.55*cos(14.*path);
                float flash=abs(strand.y-.498-.047*sin(3.*path)-.155*thread.x);
                float window=1.-smoothstep(.011,.066,flash);
                float silk=window*smoothstep(-.39,.873,notch)*(.274+.51*gold+.304*sun);
                lit+=vec3(.196,.116,.081)*silk*fall;
            }
        }
        if(fabric==4) lit+=.265*vec3(1.,.93,.64)*smoothstep(.89,.96,dot(N,normalize(L+eye_vec)))*fall;
        if(fabric==5){
            vec3 twill=to_brim;
            vec2 local=vec2(dot(twill,brim_side),dot(twill,cross(brim_side,brim_plane.xyz)));
            vec3 rush=weave_shape(local);
            // Tiny woven dashes only in very close shots.
            float straw=smoothstep(.13,.29,base.r-base.b)*smoothstep(.48,.681,base.g);
            float spot=cos(728.*thread.y+5.*sin(44.*thread.x))*cos(462.*thread.x+149.*thread.y);
            float sunhat=brim_plane.w*(1.-smoothstep(.304,.403,length(twill)));
            float strand=.034*rush.x+.037*rush.y+.016*rush.x*rush.y;
            lit+=fine*vec3(.035,.038,.024)*spot*straw*(1.-.741*sunhat);
            lit+=straw*vec3(.928,.852,.634)*strand*sunhat;
            lit-=straw*vec3(.181,.182,.149)*rush.z*sunhat;
            lit+=straw*vec3(.054,.037,.013)*max(-N.y,.0)*sunhat;
        }
        lit*=1.-vec3(.337,.367,.345)*cavity;
        lit+=vec3(.051,.024,.009)*cavity*clamp(1.-base.b,.0,.83);
    }
    if(fabric!=5){
        float umbra=brim_shadow(L)*fall*(1.-sunshower.x*.81);
        // Reflected apricot light under the chin, a softer shadow over
        // the eyes, a crisper break where the brim crosses the blouse.
        vec3 tinted=vec3(.773,.737,.772);
        if(fabric==1){
            tinted=vec3(.963,.847,.837);
            lit+=vec3(.056,.031,.009)*smoothstep(.02,.971,umbra)*(1.-smoothstep(.71,1.0,umbra));
        }
        if(fabric==2)tinted=vec3(.996,.954,.963);
        if(fabric==3)tinted=vec3(.869,.824,.857);
        lit=mix(lit,lit*tinted+vec3(.008,.004,.009),umbra);
    }
#ifdef PORTRAIT
    vec4 stroke=expression_ink(face_point);
    vec3 tincture=vec3(.994,.974,.967)*mix(vec3(1.),vec3(1.01,.954,.877),evening);
    lit=mix(lit,stroke.rgb*tincture,stroke.a);
#endif
    // Reflect the cool sky under the trees, the late sun on the street
    // and the lanterns below the pier at night.
    vec3 under=mix(vec3(.793,.848,.943),vec3(.827,.784,.884),evening);
    if(fabric==1 || fabric==2) under=mix(under,vec3(1.),.37);
    lit=mix(lit,lit*under+vec3(.014,.015,.028),shade);
    // Keep the eyes and cheeks bright. Tree shade already includes
    // cool skylight and is less affected by a high cloud.
    float shade_front=shade_in_breeze(CAMERA_POSITION_WORLD-sight,L);
    lit*=change_of_light(shade_front*(.665-.436*shade));
    lit=mix(lit,lit*vec3(.851,.884,.941)+edge*vec3(.089,.092,.103),sunshower.x*.884);
    vec3 moon=base*vec3(.622,.679,.896)+.012;
    float lamp=smoothstep(-.62,.44,dot(N,normalize(vec3(-.91,-.31,.371))));
    moon+=lamp*base*vec3(.343,.14,.021)+edge*vec3(.263,.209,.232);
    moon*=1.-.266*cavity;
#ifdef PORTRAIT
    moon=mix(moon,stroke.rgb*vec3(.883,.827,.903),stroke.a);
#endif
    ALBEDO=mix(lit,moon,night*.91);
    if(paper_port.w>.001){
        vec3 pigment=base;
#ifdef PORTRAIT
        pigment=mix(base,stroke.rgb,stroke.a);
#endif
        ALBEDO=deck_light(CAMERA_POSITION_WORLD-sight,N,eye_vec,ALBEDO,pigment);
    }
    if(window_light.w>.001){
        vec3 pigment=base;
#ifdef PORTRAIT
        pigment=mix(base,stroke.rgb,stroke.a);
#endif
        ALBEDO=parlour_light(CAMERA_POSITION_WORLD-sight,N,eye_vec,ALBEDO,pigment,day_phase.y);
    }
    if(whale_signal.w>.001){
        vec3 nightwalk=base;
#ifdef PORTRAIT
        nightwalk=mix(base,stroke.rgb,stroke.a);
#endif
        vec3 warm=two_bells(CAMERA_POSITION_WORLD-sight,N,nightwalk,edge);
        float pool=lamp_pool(CAMERA_POSITION_WORLD-sight);
        ALBEDO*=vec3(.798,.846,.984)+pool*vec3(.244,.113,.021);
        ALBEDO+=warm*(1.-.751*ALBEDO);
    }
    if(fabric==0 && stationery_light.w>.001){
        // A short-range bounce from the cream paper to the fingers.
        // Fade to the normal material over the length of the palm.
        vec3 offset=stationery_light.xyz-CAMERA_POSITION_WORLD+sight;
        float local=1.-smoothstep(.0031,.0247,dot(offset,offset));
        float arc=smoothstep(-.8,.8,dot(N,normalize(offset+vec3(.0001))));
        float bounce=stationery_light.w*local*(.821+.247*arc)*(1.-.528*night-.286*shade);
        ALBEDO+=vec3(.38,.221,.133)*bounce*(1.-ALBEDO);
    }
    if(oven_glow.w>.001){
        vec3 rd=oven_glow.xyz-CAMERA_POSITION_WORLD+sight;
        float power=1.-smoothstep(.16,2.31,dot(rd,rd));
        float fire=max(.0,dot(N,normalize(rd+vec3(.0001))));
        ALBEDO+=vec3(.34,.121,.023)*oven_glow.w*power*(.219+.86*fire+.233*edge);
    }
}
