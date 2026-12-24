shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, shadows_disabled, cull_back;
#include "res://shaders/atmosphere.gdshaderinc"
// Draw the opaque outer islands in their own pass. A camera can never
// enter them, so no screen-door cutout or local lamp shading is needed.
uniform sampler2D texture_a : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D texture_b : source_color,filter_linear_mipmap,repeat_enable;
uniform int kind = 5;
varying vec3 point;
varying vec3 base;
varying vec3 face;
varying vec3 additive;
varying float haze;
void vertex(){
    point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    base=to_srgb(COLOR.rgb);
    face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    haze=mist(distance(CAMERA_POSITION_WORLD,point));
}
void fragment(){
    float haze_here=haze;
    vec3 n=normalize(face);
    float nd=dot(n,sun_v);
    vec3 ambient=fill_color()*(.923+.1*n.y);
    additive=max(vec3(0.),sun_color()-ambient)*dapple_light(nd);
    vec3 c=base;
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
    }else{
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
    ALBEDO=c*(1.-haze_here);
    EMISSION=ALBEDO*ambient+mist_color()*haze_here;
}
void light(){
    DIFFUSE_LIGHT+=additive;
}
