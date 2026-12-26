varying vec3 crust;
varying vec3 facing;
varying vec3 point;
varying vec3 eye;
varying float mask;
float fleck(vec2 q){
    vec3 m=fract(q.xyx*vec3(.1091,.11369,.13787));
    m+=dot(m,m.yzx+19.19);
    return fract((m.x+m.y)*m.z);
}
float sugared(vec2 p){
    vec2 cell=floor(p);
    vec2 w=fract(p); w=w*w*(3.-2.*w);
    return mix(mix(fleck(cell),fleck(cell+vec2(1.,0.)),w.x),
               mix(fleck(cell+vec2(0.,1.)),fleck(cell+1.),w.x),w.y);
}
#include "res://shaders/counter.gdshaderinc"
void fragment(){
    if(behind_counter(FRAGCOORD.xy,PROJECTION_MATRIX[3][3])){discard;}
    vec3 n=normalize(facing);
    float sun=smoothstep(-.24,.38,dot(n,sun_v));
    float sky=smoothstep(-.57,.76,n.y);
    vec2 uv=point.xz+point.y*vec2(.382,1.136);
    float aa=1.-smoothstep(.0019,.0051,length(fwidth(uv)));
    float grain=sugared(uv*118.+.59);
    float stroke=sugared(uv*vec2(68.,179.)+grain*.47);
    float toast=smoothstep(.141,.91,browning+.139*(stroke-.483)+.054*cos(point.x*83.));
    float oven=smoothstep(.724,.752,mask);
    float pulp=1.-smoothstep(.66,.698,mask);
    float glaze=step(.546,mask)*(1.-smoothstep(.891,.912,mask));
    float tray=1.-smoothstep(.21,.385,mask);
    float sugar=(1.-smoothstep(.474,.521,mask))*(1.-tray);
    vec3 flour=mix(vec3(.792,.431,.181),vec3(1.,.909,.692),.138+1.08*crust.g);
    flour*=.919+.103*crust.r;
    vec3 c=mix(crust,mix(flour,crust,toast),oven);
    float sheen=dot(n,normalize(normalize(eye)+normalize(vec3(-.38,.867,.483))));
    float gleam=smoothstep(.917,.971,sheen+.079*(stroke-.5));
    float holes=smoothstep(.81,.953,sugared(uv*394.+grain*1.421));
    float weave=sin(point.x*1764.)*sin(point.z*1703.);
    float mottling=.075*(stroke-.5)+.067*aa*(grain-.5)-.126*aa*holes;
    c*=1.+mix(mottling,.028*weave*aa+.051*(stroke-.54),tray);
    c*=mix(vec3(.78,.588,.54),vec3(1.04,1.039,.99),.58*sky+.33*sun+.09);
    c+=vec3(.081,.071,.064)*sugar*sky;
    c+=vec3(1.,.754,.33)*gleam*(.09+.165*glaze)*(.55+.45*toast)*(1.-tray);
    c+=vec3(1.,.934,.671)*glaze*.24*smoothstep(.986,.994,sheen+.033*grain);
    c+=.04*sky*vec3(1.,.65,.32)*pulp;
#ifdef HANDWORK
    vec3 location=CAMERA_POSITION_WORLD-eye;
    vec3 d=location-thumb_a;
    vec3 e=location-thumb_b;
    d.y*=.59;
    e.y*=.59;
    float soft=1.-smoothstep(.017,.118,min(length(d),length(e)));
    c*=1.-vec3(.219,.307,.313)*soft;
    vec3 near_a=(location-fruit_a)*vec3(1.,.64,1.);
    vec3 near_b=(location-fruit_b)*vec3(1.,.64,1.);
    float blush=1.-smoothstep(.036,.082,min(length(near_a),length(near_b)));
    c*=1.-vec3(.396,.574,.643)*blush;
#endif
#ifdef OFFCUTS
    vec3 spot=CAMERA_POSITION_WORLD-eye;
    vec3 reach=vec3(1.,.71,1.);
    float finger=min(length((spot-pad_a)*reach),length((spot-pad_b)*reach));
    float ao=.33*(1.-smoothstep(.006,.072,finger));
    if (piece==0){
        vec3 d=(spot-sugar_at)*vec3(1.,.59,1.);
        ao+=.43*(1.-smoothstep(.017,.039,length(d)));
        // Cooled dough has low ridges where its surface is pinched.
        c*=vec3(.936,.891,.815)+vec3(.017,.046,.065)*sky;
        c*=.957+.043*smoothstep(.002,.071,point.y);
    } else if (piece==1) {
        c*=vec3(.961,.934,.911);
    } else {
        c=crust*(.716+.171*sky+.121*sun+.052*gleam);
        if (piece==2){
            vec3 p=spot-bun_at.xyz;
            float rim=length(p.xz)-bun_at.w;
            float weight=1.-smoothstep(.011,.151,abs(p.y));
            ao+=weight*(.34*(1.-smoothstep(-.008,.013,rim))+
                      .32*(1.-smoothstep(-.007,.037,rim)));
        } else {
            c*=.919+.101*gleam;
        }
    }
    c*=1.-vec3(.69,.893,.924)*min(.817,ao);
#endif
    float flicker=.69+.091*sin(TIME*8.)+.07*cos(TIME*16.);
    c+=hearth*flicker*vec3(.153,.071,.024)*(.47+.47*n.y);
    c*=mix(vec3(1.),vec3(1.079,.899,.804),day_phase.y);
    c=mix(c,c*vec3(.66,.706,.88)+.022,day_phase.z);
    ALBEDO=mix(c,mist_color(),mist(length(eye)));
}
