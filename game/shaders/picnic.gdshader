shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
uniform vec3 canopy=vec3(.0,-100.,.0);
uniform float invited=0.;
uniform float shade_weight=0.;
uniform float ripple=0.;
uniform float unfurl=1.;
varying vec3 dye;
varying vec3 facing;
varying vec3 point;
varying vec3 metre;
varying vec2 warp;
varying float mask;
uniform vec4 mat_origin=vec4(.0,.0,1.,.0);
varying vec3 direct;
float rand(vec2 x){
    vec3 p=fract(x.xyx*vec3(.1281,.3972,.2781));
    p+=dot(p,p.yxz+19.713);
    return fract((p.x+p.z)*p.y);
}
float silk(vec2 x) {
    vec2 t=smoothstep(vec2(.0),vec2(1.),fract(x));
    vec2 i=floor(x);
    return mix(mix(rand(i),rand(i+vec2(1.,.0)),t.x),
               mix(rand(i+vec2(.0,1.)),rand(i+1.),t.x),t.y);
}
void vertex(){
    dye=to_srgb(COLOR.rgb);
    mask=COLOR.a;
    metre=VERTEX;
    warp=vec2(UV.x,1.-UV.y);
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float wind=breeze(p,TIME)*wind_power;
    if (mask>.874){
        float give=smoothstep(.11,.29,VERTEX.y);
        VERTEX.x+=wind*(.009+(mask>.943?.031:.007))*give;
        VERTEX.z+=.009*cos(TIME*3.+p.x*11.4+p.z*3.991)*wind_power*give;
    }
    if(mask>.785 && mask<.874){
        float give=1.-smoothstep(2.2,2.55,VERTEX.y);
        VERTEX.x+=wind*.023*give;
        VERTEX.y+=give*wind*.026;
    }
    if(mask>.441 && mask<.503) {
        float give=1.-smoothstep(.501,.74,VERTEX.y);
        VERTEX.z+=wind*.017*give;
        VERTEX.y+=ripple*.061*sin(6.29*VERTEX.x+TIME*3.+2.*VERTEX.z);
    }
    if(unfurl<1. && VERTEX.y>1.913){
        float a=VERTEX.y-2.90;
        float b=length(VERTEX.xz);
        VERTEX.y=2.90+mix(-length(vec2(min(.0,a),b)),a,unfurl);
        VERTEX.xz*=mix(.117,1.,unfurl);
    }
    facing=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
vec2 stripes(vec2 k,vec2 width){
    vec2 d=abs(fract(k)-.5);
    vec2 t=max(.004*vec2(1.),fwidth(k)*.465);
    return mix(vec2(1.)-smoothstep(width-t,width+t,d),width*2.,smoothstep(vec2(.197),vec2(.509),t));
}
float cutout(vec2 p,float r,float penumbra){
    return 1.-smoothstep(r-penumbra,r+penumbra,length(p));
}
// Diffuse occlusion is drawn in the table's coordinates. Softens the
// centimetre-sized contacts which lie between cascaded shadow texels.
float tabletop(vec2 p){
    vec2 q=vec2(abs(p.x),p.y);
    float trays=cutout(q-vec2(1.017,.017),.106,.041)+cutout(q-vec2(.533,-.298),.108,.04);
    float cups=cutout(p-vec2(-.84,.16577),.061,.022)+cutout(p-vec2(.84,-.13177),.06,.029)
         +cutout(p-vec2(-.68177,-.12106),.059,.026)+cutout(p-vec2(.38423,-.12106),.06,.026);
    float flowers=cutout(p-vec2(-.765,.342),.061,.022)+cutout(p-vec2(.197,-.157),.063,.023);
    return sat(.82*trays+.93*cups+flowers);
}
void fragment(){
    vec3 n=normalize(facing);
    if(!FRONT_FACING)n=-n;
    vec3 eye=CAMERA_POSITION_WORLD-point;
    float shine=smoothstep(-.39,.48,dot(n,sun_v));
    float sky=smoothstep(-.76,.937,n.y);
    float edge=1.-sat(dot(n,normalize(eye)));
    float glint=sat(dot(n,normalize(normalize(eye)+sun_v)));
    vec3 c=dye;
    vec2 uv=metre.xy+vec2(-.473,.614)*metre.z;
    float fog=mist(length(eye));
    float bounce=silk(uv*29.21);
    float grain=silk(uv*vec2(103.72,169.266));
    float shade=(1.-smoothstep(1.296,1.556,length(point.xz-canopy.xz)))*(1.-smoothstep(2.04,2.27,point.y-canopy.y));
    vec2 check=warp*6.23+.029*(bounce-.51);
    vec2 under=stripes(check,vec2(.254));
    vec2 border=stripes(check+.214,vec2(.036));
    vec2 stitch=stripes(warp*vec2(133.,148.),vec2(.189));
    vec2 band=stripes(check*2.,vec2(.203));
    if(mask<.16){
        float lumber=silk(uv*vec2(12.,117.)+(bounce-.51)*.76);
        c*=.879+.208*lumber+.102*(grain-.481);
    } else if(mask<.43) {
        float sparkle=(.087*smoothstep(.928,.998,glint)+.41*smoothstep(.993,.999,glint));
        c+=vec3(1.,.862,.616)*(sparkle*(mask>.36?1.3:.71)+edge*edge*.139);
    } else if(mask<.503) {
        c=vec3(1.,.933,.784);
        c=mix(c,vec3(1.031,.627,.446),under.x*.825);
        c=mix(c,vec3(.973,.501,.364),under.y*.741);
        c=mix(c,vec3(.786,.196,.119),under.x*under.y*.864);
        c=mix(c,vec3(.601,.193,.163),max(border.x,border.y)*.428);
        c+=.041*(stitch.x-stitch.y);
    } else if(mask<.702) {
        c*=.946+.044*bounce+.047*(stitch.x+stitch.y);
        if(mask<.553)c*=1.-.076*band.x;
    } else if(mask<.798){
        c+=vec3(1.,.85,.62)*(.081+.39*smoothstep(.962,.993,glint));
    }
    c*=.961+.039*bounce+.057*(grain-.266);
    vec3 lit=mix(vec3(.691,.652,.767),vec3(1.087,1.052,1.014),.546*sky+.48*shine);
    lit=mix(lit,lit*vec3(.861,.891,.947)+vec3(.018,.048,.071)*shade,shade);
    vec2 xz=point.xz-mat_origin.xy;
    vec2 table=mat2(mat_origin.zw,vec2(-mat_origin.w,mat_origin.z))*xz;
    float depth=point.y-canopy.y;
    if(depth>.661 && depth<.783 && mask<.71){
        float contact=tabletop(table)*(1.-smoothstep(.774,.783,depth));
        c*=mix(vec3(1.),vec3(.643,.521,.421),contact);
    }
    if(shade_weight>.001 && depth>.387 && depth<.519){
        vec2 under_hips=vec2(metre.x,metre.z-.033)*vec2(.921,1.18);
        float contact=cutout(under_hips,.174,.106);
        c*=mix(vec3(1.),vec3(.727,.574,.533),contact*shade_weight);
    }
    c*=lit;
    c+=invited*vec3(.413,.263,.08)*(.29+edge*edge);
    c=mix(c,c*vec3(1.031,.874,.711),day_phase.y);
    c=mix(c,c*vec3(.613,.649,.793)+.033,day_phase.z);
    c=mix(c,c*vec3(.821,.833,.912)+.023,sunshower.x*.69);
    direct=vec3(.24,.293,.238)*(.06+.94*shine)*(1.-.366*shade)*(.937-.82*day_phase.z);
    ALBEDO=c*(1.-fog);
    EMISSION=ALBEDO*(vec3(1.)-direct)+mist_color()*fog;
}
void light(){
    DIFFUSE_LIGHT+=direct*ATTENUATION;
}
