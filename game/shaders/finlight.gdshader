shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
uniform int cloth=0;
uniform sampler2D weave:source_color, repeat_enable, filter_linear_mipmap;
uniform float flame=.1;
uniform float swim=0.;
uniform float stream=0.;
uniform float flicker=0.;
varying vec3 paint;
varying vec3 v_local;
varying vec3 dir;
varying vec3 eye;
void vertex(){
    paint=to_srgb(COLOR.rgb);
    v_local=VERTEX;
    vec3 n=NORMAL;
    // Both the tin leaf and the ribs of the paper shell bend around
    // the same station. Displacement and slope vanish at the hook.
    if(cloth<=2){
        float y=VERTEX.y;
        float r=smoothstep(.065,.244,-VERTEX.z);
        float a=swim*r;
        mat2 tail=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
        VERTEX.yz=tail*(VERTEX.yz+vec2(.219,.063))-vec2(.219,.063);
        n.yz=tail*n.yz;
        float fin=sign(VERTEX.x)*smoothstep(.098,.156,abs(VERTEX.x))*swim;
        VERTEX.y+=fin*.083;
        if(y<-.331){
            float u=smoothstep(.331,.404,-y);
            VERTEX.x+=stream*.021*u;
            VERTEX.z+=stream*.043*u;
        }
    }
    dir=mat3(MODEL_MATRIX)*n;
    eye=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 n=normalize(dir);
    vec3 v=normalize(eye);
    float nd=dot(n,v);
    float rim=1.-smoothstep(.04,.416,abs(nd));
    float gleam=max(.0,dot(n,normalize(v+vec3(-.31,.846,.146))));
    vec3 light=paint*(.637+.293*smoothstep(-.24,.56,dot(n,sun_v))+.132*n.y);
    vec3 gold=vec3(1.,.533,.214);
    float lit=flame*(.982+.034*flicker);
    if(cloth==0 || cloth==2){
        vec3 wash=texture(weave,v_local.xy*2.67+v_local.z*(1.34)).rgb;
        float pulp=.876+.361*wash.g;
        float blue=smoothstep(-.026,.148,paint.b-paint.r);
        float pale=smoothstep(.281,.929,paint.r);
        vec3 inside=mix(gold,vec3(.276,.983,1.),blue);
        float edge=clamp(dot(v,normalize(-vec3(v_local.x,v_local.y+.212,v_local.z))),-.81,1.);
        float fill=mix(.06+.25*blue+.58*pale,.12,floor(float(cloth)*.5));
        vec3 dye=paint*(.978+.027*blue+.042*lit);
        vec3 paper=dye+lit*(inside*(.074+.14*fill+.038*edge));
        light=mix(light,paper*pulp,.194+.624*sat(lit));
        light+=rim*.128*inside+(.128+.152*lit)*smoothstep(.96,1.,gleam)*paint;
    } else if(cloth==5){
        float bright=.49+.68*lit+.096*n.y;
        light=paint*bright+lit*vec3(.421,.283,.102);
        light+=rim*vec3(.122,.066,.018);
    } else {
        vec3 glint=vec3(.51,.233,.082)*smoothstep(.94,.996,gleam);
        float sp=cloth==1?.106:.416;
        vec3 inner=mix(vec3(.962,.63,.357),vec3(1.,.324,.15),.511*n.y+.5);
        light+=lit*inner*(.047+sp*(1.-smoothstep(-.31,.544,n.y)))+.311*rim*gold+glint;
    }
    ALBEDO=mix(light,mist_color(),mist(length(eye))*.813);
}
