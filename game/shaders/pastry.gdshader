shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/atmosphere.gdshaderinc"
// Same coating from the worktop to the neighbour's hand. Grain grows
// with the pastry. The icing and fruit glint even on raw dough.
uniform float browning : hint_range(0.,1.)=1.;
uniform float hearth : hint_range(0.,1.)=0.;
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
void vertex(){
    crust=to_srgb(COLOR.rgb);
    facing=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    eye=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    point=VERTEX;
    mask=COLOR.a;
}
void fragment(){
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
    float flicker=.69+.091*sin(TIME*8.)+.07*cos(TIME*16.);
    c+=hearth*flicker*vec3(.153,.071,.024)*(.47+.47*n.y);
    c*=mix(vec3(1.),vec3(1.079,.899,.804),day_phase.y);
    c=mix(c,c*vec3(.66,.706,.88)+.022,day_phase.z);
    ALBEDO=mix(c,mist_color(),mist(length(eye)));
}
