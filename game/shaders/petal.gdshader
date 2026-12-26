shader_type spatial;
render_mode unshaded, cull_back;
// The blind catches most of the direct sunlight. Soft bounce from the
// cream stucco and the opening at the right are the two light sources.
#include "res://shaders/atmosphere.gdshaderinc"
uniform sampler2D wash:source_color,filter_linear_mipmap,repeat_enable;
uniform int type_of=0;
uniform vec4 sprays[5];
uniform vec4 bow=vec4(.0);
uniform vec4 grip=vec4(.0);
uniform vec4 grip2=vec4(.0);
uniform vec2 glance=vec2(3.);
varying vec3 base;
varying vec3 n;
varying vec3 p;
varying vec3 model;
void vertex(){
    p=VERTEX;
    base=to_srgb(COLOR.rgb);
    n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    model=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float occlude(vec3 v,vec4 obj){
    vec2 d=(v.xz-obj.xy)-vec2(-.17,.21)*max(.0,obj.z-v.y);
    float dist=dot(d,d);
    float r=obj.w+.263*max(.0,obj.z-v.y);
    // The soft shadow leaves a warmer, sharper contact at the cut edge.
    float dim=smoothstep(.0034,.072,obj.z-v.y);
    return (.432-.227*dim)*(1.-smoothstep(.1,1.33+.216*dim,dist/max(.000001,r*r)))*step(v.y-.0086,obj.z)*step(.0001,obj.w);
}
#include "res://shaders/counter.gdshaderinc"
void fragment(){
    if(behind_counter(FRAGCOORD.xy,PROJECTION_MATRIX[3][3])){discard;}
    vec3 normal=normalize(n);
    vec3 light=normalize(vec3(.36,.77,-.47));
    float nd=dot(light,normal);
    float tilt=.86+.157*max(nd,-.36)+.051*max(dot(normal,vec3(-.7,.33,.647)),.0);
    float grain=texture(wash,p.xz*4.13+p.y*2.31).g;
    float fibre=clamp(1.016+(grain-.78)*.136,.953,1.081);
    vec3 paint=base*vec3(1.024,.998,.977);
    vec3 view=normalize(CAMERA_POSITION_WORLD-model);
    float shine=pow(max(.0,dot(normal,normalize(view+light))),19.);
    if(type_of==0){
        float shade=.0;
        if(abs(p.z)<.256){
            if(abs(p.x)<.23){
                shade=occlude(p,vec4(-.041,.017,.052,.055))*.673;
                shade+=occlude(p,vec4(.041,.017,.052,.055))*.673;
                for(int i=0;i<5;i++){
                    float k=occlude(p,sprays[i]);
                    shade=max(shade,k)+min(shade,k)*.263;
                }
                shade+=.732*occlude(p,bow);
                // Tiny raised piping around the edge of the pad.
                if(abs(p.x)<.217&&p.y>.025){
                    vec2 stitch=sin(p.xz*2043.);
                    paint+=vec3(.84,.71,.62)*.021*(stitch.x+stitch.y);
                    paint=mix(paint,vec3(.157,.44,.374),.089);
                }
            }else if(abs(p.x)<.39){
                vec2 h=vec2(sign(p.x)*.30946,floor(.5+p.z/.15023)*.15023);
                shade=occlude(p,vec4(h,.04,.056));
            }else if(p.x>.39){
                vec2 h=vec2(.4547,-.1564+floor(.5+(p.z+.1564)/.1083)*.1083);
                shade=occlude(p,vec4(h,.039,.039));
            }else{
                vec2 h=vec2(-.457-.113*(p.z+.095),clamp(p.z,-.184,-.021));
                shade=.593*occlude(p,vec4(h,.024,.017));
            }
            shade+=occlude(p,grip)*.923;
            shade+=occlude(p,grip2)*.923;
        }
        float halo=1.-smoothstep(.047,.121,distance(glance,p.xz));
        paint=mix(paint,vec3(1.,.823,.54),.17*halo);
        paint*=1.-min(.623,shade)*vec3(.994,1.,.93);
        tilt+=.032+grain*.04+.044*smoothstep(-.43,.477,p.x);
        paint+=.041*pow(max(.0,dot(normal,normalize(view+light))),27.);
    }else if(type_of==1){
        // Lit tips and darker dyed folds. Keep the white paper luminous
        // when looking almost along the plane of a petal.
        tilt=.877+.17*nd+.024*max(.0,normal.y);
        paint+=vec3(.043,.038,.029)*shine;
        paint+=vec3(.033,.026,.021)*(1.-abs(dot(normal,view)));
    }else if(type_of==2){
        tilt=.817+.162*nd+.088*max(.0,normal.y);
        vec3 blush=vec3(.066,.015,-.026);
        paint+=blush*max(.0,-nd);
        fibre=.994+(grain-.73)*.063;
        paint+=vec3(.054,.056,.042)*shine;
    }else{
        paint+=vec3(.197,.183,.123)*shine;
    }
    float haze=mist(distance(model,CAMERA_POSITION_WORLD));
    vec3 light_filter=vec3(1.,1.,1.)-vec3(.016,.063,.114)*day_phase.y-vec3(.03,.034,.073)*day_phase.z;
    ALBEDO=mix(paint*tilt*fibre*light_filter,mist_color(),haze);
}
