shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
// Cedar, Brass, Pearl lamps, the two velvet curtains, the swag,
// the sky, painted wooden toys, bright paper, cut waves, rolling hills.
uniform int layer=0;
uniform vec4 state=vec4(1.,1.,.0,.0); // curtains open, light, clock, shift
uniform sampler2D stains: filter_linear_mipmap, repeat_enable;
uniform sampler2D river: source_color, filter_linear_mipmap, repeat_disable;
varying vec3 dye;
varying vec3 gaze;
varying vec3 n;
varying vec3 model;
varying vec3 front;
void vertex(){
    vec3 p=VERTEX;
    float t=state.z;
    float s=sign(p.x+.25);
    dye=to_srgb(COLOR.rgb);
    if(layer==3){
        float width=.792-s*(p.x+.25);
        float edge=UV.x;
        float depth=UV.y;
        float closed=1.-state.x;
        float over=sin(edge*3.14159);
        p.x-=s*(edge*.806-width)*closed;
        p.z+=.009*over*cos(t*2.18-edge*2.91)*state.x+.044*closed;
        p.y-=.016*edge*cos(t*1.81+edge*18.3)*state.x;
        p.z+=.006*sin(t*2.371+edge*6.1)*depth;
    }
    if(layer==4){
        p.z+=.0054*sin(5.297*p.x+2.67*t);
    }
    if(layer==8){
        float up=smoothstep(.0,.071,p.y);
        p.y+=.011*up*sin(p.x*42.+t*2.);
    }
    front=MODEL_NORMAL_MATRIX*vec3(0.,0.,1.);
    model=p;
    vec3 position1=(MODEL_MATRIX*vec4(p,1.)).xyz;
    gaze=CAMERA_POSITION_WORLD-position1;
    n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    VERTEX=p;
}
float oval(vec2 q,vec2 inv){
    q*=inv;
    return 1.-smoothstep(.11,1.,dot(q,q));
}
#include "res://shaders/counter.gdshaderinc"
void fragment(){
    if(behind_counter(FRAGCOORD.xy,PROJECTION_MATRIX[3][3])){discard;}
    vec3 no=normalize(n);
    vec3 eye=normalize(gaze);
    if(dot(no,eye)<.0)no=-no;
    vec3 base=dye;
    vec3 lamp=normalize(normalize(front)*.73+vec3(-.376,.759,.11));
    float incidence=dot(no,lamp);
    float s=smoothstep(-.14,.16,incidence);
    float shade=.536+.153*s+.311*smoothstep(-.33,.87,incidence);
    vec2 q=model.xy+vec2(-.376,.51)*model.z;
    float paper=texture(stains,q*vec2(3.149,5.471)+.065).b;
    float threads=texture(stains,q*vec2(7.1,31.663)).g;
    float glint=dot(no,normalize(lamp+eye));
    float edge=1.-clamp(dot(no,eye),.0,1.);
    float bright=state.y;
    float night=day_phase.z;
    float falloff=clamp(.85+.176*cos(model.x*2.91-.91),.0,1.);
    float grain=.174*(paper-.49)+.067*(threads-.583);
    float warm=smoothstep(.125,.54,base.r-base.b);
    vec3 tint=mix(vec3(.942,.91,.963),vec3(1.128,.969,.833),s);
    vec3 colour=base*tint*(shade+grain);
    colour+=vec3(.058,.047,.053)*edge;
    if(layer==0){
        // Wash of varnish, darkened where the front meets the footlights.
        vec2 p=model.xy;
        float contact=.682+.318*smoothstep(.0,.177,p.y);
        float pocket=oval(p-vec2(.796,.991),vec2(6.07,6.21));
        float glass=oval(p-vec2(.796,1.456),vec2(5.21,5.46));
        float inset=smoothstep(-.12,.201,model.z)*smoothstep(.913,.972,p.y)*(1.-smoothstep(1.613,1.762,p.y));
        float spill=oval(p-vec2(-.25,1.253),vec2(1.111,2.682));
        colour*=contact*(1.-.361*pocket-.171*glass);
        colour+=vec3(.173,.083,.036)*spill*bright*(.551+.71*inset);
        colour+=vec3(.129,.067,.042)*smoothstep(.93,.969,glint);
        colour*=.938+.071*cos(241.*p.y+paper*3.4)*warm;
    }else if(layer==1){
        vec3 brass=base*vec3(1.096,.916,.791);
        float dip=dot(no,normalize(front));
        float gleam=.37*smoothstep(-.29,-.141,-no.y)+.293*smoothstep(.471,.744,dip);
        colour=mix(colour,brass*(.47+gleam+.143*incidence),.633)+vec3(.031,.016,.0);
        colour+=vec3(.477,.371,.16)*smoothstep(.924,.973,glint);
        colour+=vec3(.366,.219,.027)*pow(edge,2.616);
    }else if(layer==2){
        float spark=cos(state.z*2.77+model.x*11.15);
        colour=mix(base*.52,base*1.191+vec3(.25,.136,.091)*(.72+.28*spark),bright);
    }else if(layer==3 || layer==4){
        float stitch=cos(961.*q.y)*sin(1091.*q.x+1.43*paper);
        stitch*=1.-smoothstep(.0009,.0042,length(fwidth(q)));
        colour+=vec3(.111,.032,.037)*smoothstep(.057,.37,base.r)*bright;
        colour+=vec3(.119,.06,.025)*(pow(edge,1.54)+.43*smoothstep(.7,.98,glint));
        colour*=.958+.083*stitch+.126*grain;
    }else if(layer==5){
        float u=UV.x;
        vec2 field=vec2(.147+.693*u+.003*cos(state.z*.161),UV.y*.814+.127);
        vec3 panorama=texture(river,field).rgb;
        float mask=smoothstep(.0,.38,u)*(1.-smoothstep(.63,1.,u));
        vec3 glow=vec3(.093,.191,.249)*smoothstep(.163,.81,UV.y);
        colour=(panorama+.73*glow)*(.81+.19*mask)*(.14+.91*bright);
    }else if(layer==6 || layer==7){
        colour=mix(base*(.73+.247*s+grain),colour,.43);
        colour*=vec3(.819,.922,1.032)*(.267+.81*bright);
        if(layer==7)colour=base*(.156+1.34*bright);
    }else if(layer==8 || layer==9){
        colour=base*(.777+.21*s+grain)*(.24+.81*bright);
    }
    float indoor=layer>=5?1.:.0;
    float access=length(gaze);
    float bulb=layer==2?1.:.0;
    colour*=mix(vec3(1.),vec3(.71,.776,.923),night*(1.-indoor)*(1.-bulb));
    colour*=.957+falloff*.059;
    ALBEDO=mix(colour,mist_color(),mist(access));
}
