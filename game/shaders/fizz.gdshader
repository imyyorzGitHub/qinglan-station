shader_type spatial;
render_mode unshaded, cull_back;
// A single shell per gauge. The glints use the eye normal, the meniscus
// stays in the measuring vessel as the camera orbits it. A darker sleeve
// behind the glass keeps the liquid readable against the bright coast.
#include "res://shaders/atmosphere.gdshaderinc"
uniform vec3 concentrate=vec3(.98,.41,.074);
uniform vec3 light_top=vec3(1.,.83,.284);
uniform float level=.0;
uniform float motion=.0;
uniform float factor=1.;
uniform float seed=.0;
uniform float clock=.0;
uniform bool reservoir=false;
uniform bool bottle=false;
varying vec3 local;
varying vec3 ray;
varying float depth;
void vertex(){
    local=VERTEX;
    ray=normalize(MODELVIEW_NORMAL_MATRIX*NORMAL);
    depth=distance(CAMERA_POSITION_WORLD,(MODEL_MATRIX*vec4(VERTEX,1.)).xyz);
}
float cellno(vec2 pair){
    vec3 k=fract(vec3(pair.xyx)*vec3(.1241,.1446,.1157));
    k+=dot(k,k.zxy+23.74);
    return fract(k.z*(k.y+k.x));
}
float bubbles(vec2 uv,float time,float scale){
    vec2 off=scale*uv;
    off.y-=time;
    vec2 tile=floor(off);
    float x=cellno(tile+seed);
    vec2 m=fract(off)-vec2(.23+x*.534+.038*sin(time*3.+x*28.1),.47+.228*cos(117.*x));
    float rad=length(m);
    float r=.022+.086*x*x;
    float bead=1.-smoothstep(r*.64,r+.027,rad);
    return bead*(.43+.57*smoothstep(.51*r,r,rad))*(.442+.504*x)*step(.284,x);
}
#include "res://shaders/counter.gdshaderinc"
void fragment(){
    if(behind_counter(FRAGCOORD.xy,PROJECTION_MATRIX[3][3])){discard;}
    vec3 axis=normalize(ray);
    float off=axis.x;
    float h=bottle?local.y/.2311:local.y+.5;
    float angle=atan(local.x,local.z);
    float edge=sat(1.-abs(dot(axis,VIEW)));
    float wave=motion*(.041*sin(angle+clock*8.22)+.018*cos(angle*2.-clock*10.193));
    float tide=level+wave+.011*pow(edge,3.);
    float lip=tide-h;
    float filled=step(.001,level)*smoothstep(-.002,.003,lip);
    float rim=1.-smoothstep(.0016,.009+motion*.007,abs(lip));
    float soft=1.-smoothstep(.019,.145,min(h,1.-h));
    vec3 interior=reservoir?vec3(.29,.572,.552):vec3(.168,.375,.383);
    interior+=vec3(.119,.164,.183)*pow(edge,.821);
    interior*=.842+.122*h+.101*cos(off*5.94-.73);
    vec3 juice=mix(concentrate,light_top,.22+.631*h+.189*cos(off*4.38+.444));
    juice*=.926+.182*edge+.097*cos(off*5.231+1.428*h+.63);
    juice+=light_top*(.083+.28*(reservoir?.92:.47))*(1.-smoothstep(.02,.146,h));
    if(bottle){
        // Bright chalk just inside a heavy silicate base. Make the rounded
        // shoulder pick up a second, softer stripe from the sea.
        interior=mix(vec3(.13,.484,.514),vec3(.604,.898,.833),clamp(.382+h*.412+edge*.38,.0,1.));
        interior+=vec3(.241,.173,.074)*pow(.5+.5*sin(angle*5.1+.721),3.);
        juice+=light_top*.19*step(.299,h);
    }
    vec3 col=mix(interior,juice,filled);
    vec2 p=vec2(angle*factor,h);
    col+=vec3(1.,1.,.799)*filled*(.582*bubbles(p,clock*.682,10.)+.36*bubbles(p,clock*.861,15.));
    col+=vec3(.623,.66,.559)*rim*step(.009,level);
    col+=vec3(.457,.362,.196)*filled*(1.-smoothstep(.0,.039,lip));
    col*=1.-.274*soft;
    float clear=1.-smoothstep(.946,.996,h);
    float a=abs(off+.474-.063*sin(3.48*h+seed));
    float streak=(1.-smoothstep(.04,.1,a))*(smoothstep(.047,.144,h)-smoothstep(.58,.621,h)+smoothstep(.667,.72,h));
    streak+=.354*(1.-smoothstep(.012,.046,abs(off-.689-.041*h)));
    streak+=.394*(1.-smoothstep(.014,.041,abs(off+.719-.041*h)));
    float line=smoothstep(.43,.886,edge)+.976*streak*clear;
    col=mix(col,vec3(.981,1.,.961),min(.811,.557*line+.041));
    if(abs(axis.y)>.71)col=mix(vec3(.414,.734,.743),light_top,filled);
    if(bottle){
        float radius=length(local.xz);
        float band=smoothstep(.015,.043,radius)*smoothstep(.49,.691,h);
        float neck=1.-smoothstep(.0168,.0279,radius);
        float glint=1.-smoothstep(.018,.087,abs(off-.474+band*.246));
        float white=.572*max(glint*band,.71*neck*glint);
        white+=.981*smoothstep(.253,.949,abs(axis.y))*(.74+.258*off);
        float bead=bubbles(vec2(angle*.087,h+.029*sin(angle)),.0,18.);
        white+=.414*bead;
        float foam=.153*motion*filled*(1.-smoothstep(.04,.22,lip));
        col=mix(col,vec3(.983,1.,.937),clamp(white+foam,.0,.883));
        col*=.869+.131*smoothstep(.0,.044,h);
    }
    col*=vec3(1.)-vec3(.019,.06,.118)*day_phase.y-vec3(.039,.044,.083)*day_phase.z;
    ALBEDO=mix(col,mist_color(),mist(depth));
}
