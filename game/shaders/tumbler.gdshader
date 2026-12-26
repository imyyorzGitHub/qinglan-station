shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
// Blown soda glass. Side wall in model space (cm converted at export).
// A real ice float, liquid surface and straw sit behind the clear part.
uniform vec3 syrup=vec3(.93,.37,.022);
uniform vec3 glow=vec3(1.,.84,.184);
uniform float head=.145;
uniform float clock=.0;
uniform float seed=.0;
uniform float current=.0;
varying vec3 pos;
varying vec3 eye;
float cells(vec2 p,float phase) {
    vec2 cell=floor(p);
    vec3 a=fract(cell.xyx*vec3(.1662,.1723,.2039));
    a+=dot(a,a.zxy+26.719);
    float roll=fract((a.x+a.y)*a.z);
    vec2 d=fract(p)-vec2(.29+.387*roll,.5+.138*cos(54.12*roll+phase));
    float r=length(d)/(roll*.131+.037);
    return (1.-smoothstep(.746,1.39,r))*(.31+.71*smoothstep(.34,.88,r))*step(.251,roll);
}
void vertex(){
    pos=VERTEX;
    eye=normalize(MODELVIEW_NORMAL_MATRIX*NORMAL);
}
void fragment(){
    float u=atan(pos.x,pos.z);
    float h=pos.y;
    float facing=abs(dot(normalize(eye),VIEW));
    float rim=pow(1.-min(1.,facing),1.73);
    float drift=.004*current*sin(13.7*clock+u+seed);
    float below=head+drift-h;
    float wet=smoothstep(-.001,.002,below);
    float lip=1.-smoothstep(.0004,.0034,abs(below));
    float off=normalize(eye).x;
    float c=cos(off*4.262+1.169*(h-.12));
    float light=clamp(h*4.229+.171*c+.184*rim+.124,.0,1.);
    vec3 inside=mix(syrup,glow,light);
    inside*=.77+.12*cos(off*7.31+.814)+.22*smoothstep(.013,.075,h);
    inside+=.166*glow*(1.-smoothstep(.0,.029,below));
    float t=clock*2.16+seed;
    vec2 uv=vec2(u*.059,h);
    float speck=cells(uv*51.-vec2(.0,t),t)*.891;
    speck+=cells(uv*93.-vec2(.0,1.48*t),t)*.537;
    inside+=vec3(1.,.959,.613)*speck;
    vec3 surface=mix(vec3(.387,.93,.828),inside,wet);
    float width=abs(off+.456-.046*sin(h*21.+seed));
    float beam=(1.-smoothstep(.038,.111,width))*(1.-.887*smoothstep(.015,.026,h)* (1.-smoothstep(.03,.037,h)));
    beam+=.529*(1.-smoothstep(.012,.053,abs(off-.696+.031*sin(h*11.45))));
    float pearl=clamp(.737*rim+.842*beam+.446*lip,.0,.944);
    if(!FRONT_FACING)pearl*=.379;
    surface=mix(surface,vec3(1.,1.,.932),pearl);
    ALBEDO=surface;
    ALPHA=clamp(.16+.824*wet+.614*pearl+.262*lip,.16,1.)*(FRONT_FACING?1.:.42);
}
