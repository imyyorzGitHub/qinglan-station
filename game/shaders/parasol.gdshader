shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/atmosphere.gdshaderinc"

// The vertex groups and the open pattern are in art/headroom.py.
// cane: initial angle from straight down, change per rib, runner,
// length of the telescopic section. stay.xy: upper pin from the runner.
uniform vec4 cane=vec4(1.48,.646,.785072,1.);
uniform float sliding=1.;
uniform float unroll=1.;
uniform vec2 stay=vec2(.403744,.226627);
uniform vec4 stream=vec4(.0,.0,.0,.0);
varying vec3 tint;
varying vec3 paint_at;
varying vec3 facing;
varying vec3 view_ray;
varying float silk;
varying float metal;
varying float seam;

vec2 rib(float k,vec2 bow) {
    float span=k*bow.y*.5;
    float heading=bow.x-span;
    float reach=.985*k*(1.-span*span*(.16666667-.00833333*span*span));
    return vec2(.027,1.105)+reach*vec2(sin(heading),-cos(heading));
}
vec2 pivot(vec2 x,vec2 rotor) {
    return vec2(dot(x,rotor*vec2(1.,-1.)),dot(x,rotor.yx));
}
void vertex() {
    vec3 q=VERTEX;
    vec3 n=NORMAL;
    int piece=int(round(COLOR.a*15.));
    float u=UV.x;
    vec2 foil=vec2(1.48,.646);
    float clock=stream.x;
    float sway=stream.y;
    float run=stream.z;
    float angle=UV.y*TAU;
    float close=1.-stream.w;
    float span=cane.w;
    silk=piece==7||piece==9||piece==11 ? 1. : .0;
    metal=piece==1||piece==4||piece==6||piece==10||piece==12 ? 1. : .0;
    seam=0.;
    if(piece>=5 && piece<=9){
        // Keep the whole rib at constant arc length. The mast, hinge
        // and ferrule follow the centreline. Stand the cloth and its
        // stitches off it in the rotated local frame.
        vec2 e=normalize(q.xz+vec2(.0000001,.0));
        vec2 delta=vec2(length(q.xz),q.y)-rib(u,foil);
        float v=u-(1.-sliding)*max(.0,u-.461);
        float theta=cane.x-foil.x-v*cane.y+u*foil.y;
        vec2 rotor=vec2(cos(theta),sin(theta));
        vec2 next=rib(v,cane.xy)+pivot(delta,rotor);
        if(piece>=7){
            float p=abs(sin(angle*6.));
            float edge=smoothstep(.71,1.,u);
            float flutter=sin(angle*3.+clock*6.06+u*4.72)
                +.49*cos(angle*7.-clock*8.16)+sway*.361;
            float crease=sin(angle*18.)*sin(angle*6.);
            float fold=(.013+.021*u)*close*crease;
            next.x+=fold;
            next.y+=p*edge*(.009+.013*run)*flutter*stream.w;
            seam=p;
        }
        q.xz=e*max(.008,next.x);
        q.y=next.y;
        float radial=dot(e,n.xz);
        vec2 cross_section=pivot(vec2(radial,n.y),rotor);
        n.xz+=e*(cross_section.x-radial);
        n.y=cross_section.y;
    }else if(piece==3){
        // Rotate the straight wooden stretcher between its pins.
        vec2 e=vec2(cos(angle),-sin(angle));
        vec2 old=vec2(.40374387,.2266272);
        vec2 from=vec2(.027,.78507208)+u*old;
        vec2 to=vec2(.027,cane.z)+u*stay;
        vec2 rotor=vec2(dot(old,stay),old.x*stay.y-old.y*stay.x)/(.463*.463);
        float r=dot(e,q.xz);
        vec2 end=to+pivot(vec2(r,q.y)-from,rotor);
        q.xz+=e*(end.x-r);
        q.y=end.y;
        float radial=dot(e,n.xz);
        vec2 normal_slice=pivot(vec2(radial,n.y),rotor);
        n.xz+=e*(normal_slice.x-radial);
        n.y=normal_slice.y;
    }else if(piece==4){
        q.y+=cane.z-.78507208;
    }else if(piece==11){
        // Two cloth pennants; the root stays bound to the brass cap.
        q.x+=u*(.053*sin(q.z*11.241+clock*6.834)+.024*cos(clock*11.49+q.y*3.)-.179*sway);
        q.y+=u*(.049*sin(clock*6.347+q.x*5.341+q.z*8.23)+.038*run-.174*close);
        q.z+=u*(.18*close-.013*run+.021*cos(clock*8.73+q.x*4.));
    }else if(piece==15){
        q.x+=u*(.023*sin(clock*4.082)-.083*sway);
        q.z-=u*(.026*sin(clock*6.08)+.031*run);
    }
    // Shorten the nested lengths before she folds the handle away.
    // The hook and leather knob have their own fixed scale.
    if(piece==2){
        q.y-=(1.-span)*.895;
    }else if(piece==14){
        q.y-=(1.-span)*.579;
    }else if(piece>=3 && piece<=12){
        if(piece>=10){
            q.y-=(1.-span)*.895;
        }else{
            q.y=.21+(q.y-.21)*span;
        }
    }
    // Captive lengths slide into a brass ferrule held within the
    // closed hand. The handle emerges before the fabric fans out.
    if(unroll<.99999) {
        float metal_out=smoothstep(.0,.61,unroll);
        float silk_out=smoothstep(.107,.989,unroll);
        float z=q.y-.062;
        float dist=abs(z);
        float first=min(.091,dist);
        float travel=first*(.196+.804*metal_out)+(dist-first)*silk_out;
        q.y=.062+sign(z)*travel;
        float turn=smoothstep(.02,.73,unroll);
        float wide=length(q.xz);
        float inner=min(.014,wide);
        float radius=inner*(.68+.32*metal_out)+(wide-inner)*turn;
        q.xz*=radius/max(.0001,wide);
    }
    VERTEX=q;
    facing=normalize(MODEL_NORMAL_MATRIX*n);
    paint_at=q;
    view_ray=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(q,1.)).xyz;
    tint=to_srgb(COLOR.rgb);
}

float speckle(vec2 p) {
    vec3 a=fract(p.xyx*vec3(.1093,.1071,.0987));
    a+=dot(a,a.yzx+19.572);
    return fract((a.x+a.y)*a.z);
}
void fragment(){
    vec3 n=normalize(facing);
    vec3 eye=normalize(view_ray);
    float sun=dot(n,sun_v);
    float up=n.y*.5+.5;
    float bounce=dapple_light(sun);
    float edge=1.-sat(dot(n,eye));
    float through=silk*(1.-smoothstep(-.45,.61,sun));
    vec2 a=paint_at.xz+vec2(.18,1.)*paint_at.y;
    float width=length(fwidth(a));
    float near=1.-smoothstep(.0014,.0057,width);
    float fibre=sin(a.x*1139.273)*sin(a.y*1093.777);
    float thread=(speckle(floor(a*vec2(428.,322.)))-.5)*.082+fibre*.047;
    float ink=1.+silk*(.021*sin(a.y*49.2-a.x*29.174)+thread*near-.082*(1.-smoothstep(.0,.21,seam)));
    vec3 paint=tint*ink;
    vec3 sky=fill_color()*(.814+.106*up);
    sky+=vec3(.283,.19,.099)*(1.-up);
    vec3 c=paint*(sky+sun_color()*(.272*bounce+.065*up));
    c=mix(c,c*(.67+.181*up)+paint*vec3(.417,.314,.25),through);
    c+=vec3(.082,.061,.035)*edge*edge;
    vec3 excess=max(c-.867,vec3(.0));
    c-=excess*excess/(.154+excess);
    float glint=sat(dot(n,normalize(eye+sun_v)));
    c+=metal*(vec3(.32,.214,.106)*smoothstep(.819,.931,glint)+vec3(.619,.57,.352)*smoothstep(.97,.991,glint));
    c=mix(c,vec3(1.,.874,.434),.651*(1.-smoothstep(.034,.747,unroll)));
    c*=mix(vec3(1.),vec3(1.052,.833,.71),day_phase.y);
    c=mix(c,c*vec3(.626,.667,.832)+.03,day_phase.z);
    c=mix(c,c*vec3(.851,.903,.986),sunshower.x);
    ALBEDO=mix(c,mist_color(),mist(length(view_ray)));
}
