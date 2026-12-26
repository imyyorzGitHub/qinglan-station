#include "res://shaders/atmosphere.gdshaderinc"
#include "res://shaders/trade_wind.gdshaderinc"
#include "res://shaders/quay_light.gdshaderinc"
#ifdef SOFTWARE
#include "res://shaders/dayfield.gdshaderinc"
uniform sampler2D survey_paint : filter_linear, repeat_disable;
uniform sampler2D meadow : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D ochre : source_color, filter_linear_mipmap, repeat_enable;
#else
global uniform vec3 feet;
uniform sampler2D meadow : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ochre : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
#endif
uniform sampler2D shelter : hint_default_black,filter_linear_mipmap,repeat_disable;
varying vec3 point;
varying vec3 additive;
varying float haze;
varying vec3 facing;
void vertex(){
    point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    facing=MODEL_NORMAL_MATRIX*NORMAL;
    haze=mist(length(CAMERA_POSITION_WORLD-point));
}
void fragment(){
    vec2 w=point.xz;
#ifdef SOFTWARE
    // Paint is independent of the number of triangles on a distant hill.
    vec4 zones=texture(survey_paint,w*(1./96.4)+.5);
#else
    vec4 zones=COLOR;
#endif
    vec2 warp=.032*vec2(sin(w.y*.92+w.x*.23),cos(w.x*.64));
    vec3 green=texture(meadow,w*.22+warp).rgb;
    vec3 road=texture(ochre,w*.235+warp).rgb;
    vec3 detail=texture(meadow,w*.062+vec2(.4,.21)).rgb;
    float bits=(green.g-.775)*2.76+(road.b-.527)*.85;
    float travel=smoothstep(.23,.77,zones.r+bits*.46);
    float wet=1.-smoothstep(.015,.39,point.y+bits*.082);
    green=mix(green*vec3(.764,.868,.837)+(detail-vec3(.69,.79,.34))*.31,vec3(.253,.599,.438),.178);
    vec3 earth=road*vec3(.914,.882,.888);
    vec3 sand=mix(road*vec3(.977,1.,1.056),vec3(.956,.837,.679),.57)-wet*vec3(.161,.171,.139);
    vec3 rock=(road*.68+green*.18)*vec3(.834,.89,.963)+.016;
    vec3 c=mix(green,earth,travel*.99);
    c=mix(c,sand,smoothstep(.13,.87,zones.g+bits*.21));
    c=mix(c,rock,smoothstep(.23,.83,zones.b+bits*.27));
    float sheltering=texture(shelter,w*(1./72.)+.5).r;
    vec3 normal=normalize(facing);
    float nd=dot(normal,sun_v);
    c*=vec3(.965,.978,1.)*(zones.a*.48+.47)*(.91+.09*normal.y);
    c*=1.-vec3(.836,.858,.739)*min(sheltering,.626);
    vec3 ambient=fill_color()*(.88+.13*normal.y);
    float cloud=shade_in_breeze(point,sun_v);
    additive=(sun_color()-ambient)*dapple_light(nd)*(1.-.536*cloud);
    float rain=sunshower.y;
    if(rain>.005){
        vec3 view=normalize(CAMERA_POSITION_WORLD-point);
        vec3 glint=normalize(sun_v+view);
        float shine=smoothstep(.82,.996,dot(glint,normal)+.079*bits);
        float darken=max(.37*travel,.177);
        c*=1.-rain*vec3(.949,.939,.731)*darken;
        c+=rain*vec3(.194,.204,.217)*shine*travel*(.631+bits);
        c+=rain*vec3(.026,.042,.079)*(1.-shine);
    }
    float heel=length((feet.xz-point.xz)*vec2(1.,1.27));
    float ao=(1.-smoothstep(0.,.534,heel))*(1.-smoothstep(.19,.99,abs(point.y-feet.y)));
    ambient*=mix(vec3(1.),vec3(.49,.481,.58),ao);
    if(whale_signal.w>.001){
        {
            float pool=lamp_pool(point);
            c=indigo(point,normal,c,pool);
            ambient*=vec3(.614,.661,.903);
            ambient+=vec3(.751,.405,.109)*pool*(.624+.376*normal.y);
            additive*=vec3(.509,.678,.814);
        }
        c+=two_bells(point,normal,c,.028)*1.643;
        float foot2=second_footprint(point);
        ambient*=1.-foot2*.511;
        additive*=1.-foot2*.723;
    }
    additive*=1.-.78*ao;
#ifdef SOFTWARE
    ALBEDO=c*(1.-haze)*(ambient+additive*beneath(point))+mist_color()*haze;
#else
    ALBEDO=c*(1.-haze);
    EMISSION=ALBEDO*ambient+mist_color()*haze;
}
void light(){
    DIFFUSE_LIGHT+=additive*ATTENUATION;
#endif
}
