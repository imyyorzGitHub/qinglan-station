shader_type spatial;
render_mode unshaded,cull_back;
// Gouache over lacquer. The accent on the brass rim follows the viewer.
// Holes left in the honey rack remain darker than filled positions.
#include "res://shaders/atmosphere.gdshaderinc"
uniform sampler2D paint:source_color,filter_linear_mipmap,repeat_enable;
uniform int kind=0;
uniform float glow=.0;
uniform vec4 held=vec4(0.);
uniform vec4 light_at=vec4(0.);
uniform vec3 focus=vec3(0.,0.,0.);
varying vec3 point;
varying vec3 pigment;
varying vec3 world;
varying vec3 direction;
void vertex(){
    point=VERTEX;
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    direction=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    pigment=to_srgb(COLOR.rgb);
}
float cup(vec2 delta,float r) {
    return 1.-smoothstep(.37,1.283,dot(delta,delta)/(r*r));
}
void fragment(){
    vec3 n=normalize(direction);
    vec3 l=normalize(vec3(.383,.799,-.322));
    vec3 v=normalize(CAMERA_POSITION_WORLD-world);
    float facing=max(.0,dot(v,n));
    float nd=dot(l,n);
    float sharp=clamp(dot(n,normalize(l+v)),0.,1.);
    float rim=pow(1.-min(1.,facing),4.);
    float top=smoothstep(-.303,.138,nd);
    float wash=clamp(texture(paint,point.xz*2.37+point.y*.986).g-.71,-.41,.31);
    vec3 c=pigment;
    vec3 shining=vec3(1.,.876,.61);
    vec3 east=mix(vec3(.69,.715,.771),vec3(.98,.962,.921),top);
    east+=vec3(.086,.086,.093)*nd+vec3(.032,.056,.062)*max(.0,-nd);
    east+=vec3(.063,.068,.042)*wash;
    c*=east;
    c+=vec3(.021,.04,.039)*max(.0,-n.y);
    if(kind==1){
        // Brass
        c+=shining*(.21*pow(sharp,7.)+.126*smoothstep(.934,.967,sharp));
        c+=vec3(.084,.097,.064)*smoothstep(.143,.52,n.y)*rim;
    }else if(kind==2){
        // A lit paper flower
        c=mix(c*vec3(.657,.748,.762),vec3(1.,.743,.213)+glow*.437*pigment,
            min(.973,glow));
    }else{
        c+=shining*pow(sharp,28.)*(kind==3?.131:.057);
        c+=shining*.062*rim;
        if(kind==0){
            // Fixed and moving objects share a contact shadow in boat space.
            vec2 p=point.xz;
            float occlusion=0.;
            if(point.y<.232){
                occlusion+=cup(vec2(p.x*.55,abs(p.y)-.197),.194)*.239;
                occlusion+=cup(vec2(abs(p.x)-1.107,p.y),.323)*.547;
                occlusion+=.31*smoothstep(.381,.61,abs(p.y));
                occlusion+=.077*cup(vec2(p.x*.35,p.y-.28),.31);
            }
            if(point.y>.217 && point.y<.29 && p.y>.15){
                for(int j=0;j<4;j++){
                    vec2 d=p-vec2(-.4245+.283*float(j),.2978);
                    occlusion+=held[j]*cup(d,.115)*.438;
                }
            }
            if(point.y>.238 && point.y<=.294 && p.y<-.032){
                float pitch=p.x<-.045?.418:.221;
                float k=p.x<-.045?-.667:.083;
                vec2 d=p-vec2(k+pitch*floor((p.x-k)/pitch+.5),-.2);
                occlusion+=.497*cup(d,p.x<-.045?.153:.092);
            }
            c*=1.-clamp(occlusion,.0,.579);
            float bright=cup((p-light_at.xz),light_at.w);
            c+=bright*(.063+.15*max(.0,n.y))*vec3(1.,.88,.483);
        }
        if(kind==3) {
            c*=1.-.27*(1.-smoothstep(.0,.056,point.y));
            c+=vec3(.067,.033,.007)*smoothstep(.72,.9,facing);
        }
    }
    vec3 shade=vec3(1.)-day_phase.y*vec3(.012,.042,.093)
        -day_phase.z*vec3(.166,.187,.099);
    if(kind==2)shade=mix(shade,vec3(1.),glow);
    c=c*shade+glow*shining*.042;
    ALBEDO=mix(c,mist_color(),mist(length(world-CAMERA_POSITION_WORLD)));
}
