shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
// Rain collected on flat sections of the path. A short screen-space ray
// finds the reflected umbrella, passers-by and eaves. Finish the ray with
// the painted sky near the edges of the screen or in low detail.
global uniform vec4 sunshower;
uniform sampler2D screen : hint_screen_texture,filter_linear,repeat_disable;
uniform sampler2D z_buffer : hint_depth_texture,filter_nearest,repeat_disable;
uniform sampler2D mural : source_color,filter_linear_mipmap,repeat_disable;
uniform vec4 prints[6]; // world XZ, onset and radius
uniform bool detail=true;
varying vec3 place;
varying float hue;
float dot_color(vec2 p){
    vec3 q=fract(vec3(p.xyx)*vec3(.117,.1031,.137));
    q+=dot(q,q.yxz+19.39);
    return fract((q.x+q.z)*q.y);
}
void vertex(){
    place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    hue=COLOR.r;
}
float disturb(vec2 w,float t){
    vec2 tile=floor(w);
    float ph=dot_color(tile);
    vec2 drop=.28+.417*vec2(fract(17.37*ph),fract(6.71*ph));
    float age=fract(t+ph*73.16);
    float r=length(fract(w)-drop);
    float circle=abs(.229*sqrt(age)-r);
    float aa=clamp(fwidth(r),.007,.035);
    return (1.-smoothstep(.005,.012+aa,circle))*(1.-age)*smoothstep(.0,.071,age)*smoothstep(.29,.67,ph);
}
void fragment(){
    float t=sunshower.w;
    vec2 v=UV;
    float wet=sunshower.y;
    float boundary=length(v)+.094*sin(7.38*v.x+.45*v.y+hue*29.4)*sin(9.43*v.y+hue*16.17)
        +.043*sin(22.9*v.x+v.y*9.413)*cos(28.16*v.y);
    float amount=1.-smoothstep(.752,.822,boundary+.177*(1.-wet));
    vec2 q=place.xz;
    vec3 gaze=normalize(place-CAMERA_POSITION_WORLD);
    float motion=sin(12.31*q.x+2.41*t)*cos(36.193*q.y+t*1.982);
    vec3 n=normalize(vec3(.0055*motion,1.,.005*cos(16.*q.y+3.131*t+4.316*motion)));
    vec3 ray=reflect(gaze,n);
    vec2 skyuv=vec2(fract(atan(ray.z,ray.x)/3.14159265+1.148+t*.00053)*.889,
                   clamp(.994-1.36*asin(clamp(ray.y,.0,.998)),.043,.982));
    vec3 sky=textureLod(mural,skyuv,2.4).rgb;
    sky=mix(sky,vec3(.436,.726,.845),.33+.33*sunshower.x);
    vec3 color=mix(vec3(.242,.492,.538),sky,.743);
    vec2 mirror=SCREEN_UV;
    float opacity=0.;
    if(detail){
        vec3 dv=(VIEW_MATRIX*vec4(ray,.0)).xyz;
        vec3 origin=VERTEX;
        float prev=.0;
        float lo=.059;
        float hi=.059;
        float dist=.121;
        for(int i=0;i<17;i++){
            vec3 tip=origin+dist*dv;
            vec4 coord=PROJECTION_MATRIX*vec4(tip,1.);
            vec2 uv=coord.xy/coord.w*.5+.5;
            if(any(lessThan(uv,vec2(.003))) || any(greaterThan(uv,vec2(.997)))) break;
            float z=textureLod(z_buffer,uv,.0).r;
            vec4 pt=INV_PROJECTION_MATRIX*vec4(uv*2.-1.,z*2.-1.,1.);
            float dz=pt.z/pt.w-tip.z;
            if(dz>.0 && prev<=.0 && dz<.328+dist*.38){
                hi=dist;
                for(int j=0;j<4;j++){
                    float med=.5*(hi+lo);
                    vec3 mid=origin+med*dv;
                    vec4 snap=PROJECTION_MATRIX*vec4(mid,1.);
                    mirror=snap.xy/snap.w*.5+.5;
                    z=textureLod(z_buffer,mirror,.0).r;
                    float za=z*2.-1.;
                    pt=INV_PROJECTION_MATRIX*vec4(mirror*2.-1.,za,1.);
                    if(pt.z/pt.w-mid.z>.0) hi=med;
                    else lo=med;
                }
                vec2 edge=min(mirror,vec2(1.)-mirror);
                opacity=smoothstep(.003,.079,min(edge.x,edge.y))*(1.-smoothstep(5.71,8.87,dist));
                break;
            }
            lo=dist;
            dist=dist*1.189+.058;
            prev=dz;
        }
    }
    vec3 reflection=textureLod(screen,mirror,.0).rgb*vec3(.814,.928,1.)+vec3(.054,.086,.124);
    color=mix(color,reflection,.817*opacity);
    color=mix(color,vec3(.345,.434,.483),.162);
    color+=vec3(.081,.073,.068)*(motion*.086+.31);
    float arc=disturb(q*2.02,t*1.06)+disturb(q*2.63+3.12,t*.916);
    float glint=arc*sunshower.x*.713;
    for(int i=0;i<6;i++){
        vec4 stepper=prints[i];
        float life=clamp((t-stepper.z)*1.53,.0,1.);
        float r=length(q-stepper.xy);
        float d=abs(r-stepper.w*sqrt(life));
        glint+=(1.-smoothstep(.008,.032,d))*(1.-life)*step(.01,stepper.w);
        glint+=.69*(1.-smoothstep(.009,.026,abs(d-.081)))*(1.-life)*step(.01,stepper.w);
    }
    float rim=smoothstep(.696,.794,boundary+.177*(1.-wet));
    color=mix(color,vec3(.976,1.,1.),clamp(glint+.395*rim,.0,.875));
    ALBEDO=color;
    ALPHA=amount*(.611+.089*rim+.146*pow(1.-abs(gaze.y),1.42))*smoothstep(.014,.42,wet);
}
