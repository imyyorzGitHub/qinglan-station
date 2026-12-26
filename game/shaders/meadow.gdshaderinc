#include "res://shaders/atmosphere.gdshaderinc"
#include "res://shaders/trade_wind.gdshaderinc"
#include "res://shaders/quay_light.gdshaderinc"
#ifdef SOFTWARE
#include "res://shaders/dayfield.gdshaderinc"
#endif
varying vec3 tip_position;
varying vec3 base;
varying vec3 direct;
varying float haze;
uniform bool parlour=false;
// Sweep the moving footprint over a stem, not the individual corners
// of its corolla. xyz is a position in the village. w unwinds to zero
// in a little over half a second. Use the same arc for each tuft on
// both sides of a chunk border and at all camera distances.
uniform vec4 footpath[12];
uniform float passing_time=0.;
void lean(in vec3 stem, in vec4 newer, in vec4 older, in float radius, inout vec4 weight) {
    vec3 arc=newer.xyz-older.xyz;
    vec3 from=stem-older.xyz;
    float t=1.-clamp(dot(newer.xyz-stem,arc)/max(dot(arc,arc),.00001),.0,1.);
    vec3 diff=from-arc*t;
    float d=dot(diff.xz,diff.xz);
    float press=(1.-smoothstep(.118,1.,sqrt(d)/radius))*
        (1.-smoothstep(.16,.529,abs(diff.y)))*mix(older.w,newer.w,t);
    // A little forward motion at the ankle. Perpendicular to the trail
    // the stems part on either side. Blending the contributions avoids a
    // change of sign or a second downward stroke when two paths meet.
    vec2 away=diff.xz+arc.xz*.139;
    away*=inversesqrt(.0063+dot(away,away));
    float sq=press*press;
    weight+=vec4(away*press,press,1.)*sq;
}
vec3 brushed(in vec3 stem) {
    vec4 sum=vec4(0.);
    vec2 gap=stem.xz-footpath[0].xz;
    if(footpath[0].w>.0&&dot(gap,gap)<26.01) {
        lean(stem,footpath[0],footpath[1],.614,sum);
        lean(stem,footpath[1],footpath[2],.614,sum);
        lean(stem,footpath[2],footpath[3],.614,sum);
        lean(stem,footpath[3],footpath[4],.614,sum);
    }
    gap=stem.xz-footpath[5].xz;
    if(footpath[5].w>.0&&dot(gap,gap)<19.36) {
        lean(stem,footpath[5],footpath[6],.544,sum);
        lean(stem,footpath[6],footpath[7],.544,sum);
        lean(stem,footpath[7],footpath[8],.544,sum);
    }
    gap=stem.xz-footpath[9].xz;
    if(footpath[9].w>.0&&dot(gap,gap)<9.) {
        lean(stem,footpath[9],footpath[10],.411,sum);
        lean(stem,footpath[10],footpath[11],.411,sum);
    }
    return sum.xyz/max(.0002,sum.w);
}
void vertex(){
    float slope=dot(UV,INSTANCE_CUSTOM.rg);
    VERTEX.y+=slope;
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    vec3 q=MODEL_MATRIX[3].xyz;
    tip_position=p;
    float w=breeze(q,passing_time);
    float tip=COLOR.a;
    vec3 root=(MODEL_MATRIX*vec4(UV.x,UV2.x+slope,UV.y,1.)).xyz;
    vec3 response=brushed(root)*INSTANCE_CUSTOM.a;
    float d=length(p-CAMERA_POSITION_WORLD);
    haze=mist(d);
    vec3 disp=vec3(w*wind_power*.152,0.,w*.042)*(1.-response.z*.684);
    disp.y-=smoothstep(19.,29.,d)*.51;
    vec3 add=disp*tip;
    if(response.z>.00001) {
        // Rotate the complete stem and head about the root. The centre
        // line of a shoe also presses down, where no sideways direction
        // is preferred. Only the stem compresses, never the flower head.
        vec2 sn=response.xy*.904;
        float cs=sqrt(max(1.-dot(sn,sn),.0));
        vec3 rel=p-root;
        float along=dot(sn,rel.xz);
        vec3 turn;
        turn.xz=sn*(rel.y-along/(1.+cs));
        turn.y=(cs-1.)*rel.y-along;
        float stem_scale=dot(MODEL_MATRIX[0].xyz,MODEL_MATRIX[0].xyz);
        float press=max(.0,.696*response.z+cs-1.);
        float height=tip>.999?UV2.y:clamp(VERTEX.y-UV2.x-slope,.0,UV2.y);
        turn.y-=press*sqrt(stem_scale)*height;
        add+=turn/max(.001,stem_scale);
    }
    VERTEX+=vec3(dot(MODEL_MATRIX[0].xyz,add),dot(MODEL_MATRIX[1].xyz,add),dot(MODEL_MATRIX[2].xyz,add));
    if(parlour&&abs(q.x+4.292)<4.97&&abs(q.z+5.54)<5.23)VERTEX.y-=4.;
    base=COLOR.rgb*(.976+.071*cos(q.x*5.17+q.z*1.29)+.044*w+.064*tip);
    base*=mix(vec3(.74,.812,.82),vec3(1.),smoothstep(.0,.736,tip));
    if(whale_signal.w>.0){
        vec3 n=vec3(.0,1.,.0);
        float pool=lamp_pool(q);
        base=indigo(q,n,base,pool)*(vec3(.621,.696,.902)+pool*vec3(.641,.521,.17));
        base+=two_bells(p,n,base,.05)*1.26;
    }
}
void fragment(){
    vec3 ambient=fill_color()*.968;
    direct=(sun_color()-ambient)*(1.-.536*shade_in_breeze(tip_position,sun_v));
#ifdef SOFTWARE
    ALBEDO=base*(1.-haze)*(ambient+direct*beneath(tip_position))+mist_color()*haze;
#else
    ALBEDO=base*(1.-haze);
    EMISSION=ALBEDO*ambient+mist_color()*haze;
}
void light(){
    DIFFUSE_LIGHT+=direct*ATTENUATION;
#endif
}
