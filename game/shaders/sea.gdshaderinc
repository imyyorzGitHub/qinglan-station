#include "res://shaders/atmosphere.gdshaderinc"
#include "res://shaders/trade_wind.gdshaderinc"
uniform sampler2D citrus : filter_linear, repeat_disable;
uniform sampler2D terrain : filter_linear, repeat_disable;
uniform sampler2D brush : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D tidal : filter_linear_mipmap, repeat_disable;
global uniform float lamp_count;
uniform vec4 moored[8]; // harbour x, z, yaw, signed scale (+ for a sail)
varying vec3 world;
// Centre, heading, wash. Negative w until the packet rounds the point.
uniform vec4 lark = vec4(0.,0.,0.,-1.);
uniform vec2 mainsail;
// World centre and heading of the airborne paper lantern.
uniform vec4 lantern_ship=vec4(.0,-1.,.0,.0);
// The flower float on the western side of the pier. Its hull has a
// short, broad wash. xz in the first two entries, yaw and paddle speed.
uniform vec4 honey_punt=vec4(.0,.0,.0,-1.);
uniform vec2 honey_lights=vec2(.0);
uniform vec4 packet = vec4(0.,0.,0.,-1.);
void vertex(){
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float nf(vec2 v) {
    vec3 p=fract(v.xyx*vec3(.1031,.1099,.1187));
    p+=dot(p,p.yzx+33.33);
    return fract((p.x+p.y)*p.z);
}
float fleck(vec2 uv) {
    vec2 cell=floor(uv);
    vec2 fr=fract(uv);
    fr=fr*fr*(3.-2.*fr);
    return mix(mix(nf(cell),nf(cell+vec2(1.,0.)),fr.x),mix(nf(cell+vec2(0.,1.)),nf(cell+vec2(1.)),fr.x),fr.y);
}
vec3 boats(vec3 water,vec2 p,vec3 ray,float grain,float strokes,float wave,float noise,vec3 white){
    // Intersect the reflected view ray with each little sail and hull.
    // This needs no mirrored viewport, and the masts narrow in an end view.
    for(int j=0;j<8;j++){
        vec4 ship=moored[j];
        vec2 offset=p-ship.xy;
        float r=length(offset);
        if(r>25. || ship.w==0.) continue;
        vec2 f=vec2(cos(ship.z),-sin(ship.z));
        vec2 across=vec2(-f.y,f.x);
        vec2 wharf=vec2(dot(f,offset),dot(across,offset))/abs(ship.w);
        vec2 dir=vec2(dot(f,ray.xz),dot(across,ray.xz));
        float hull=length(wharf*vec2(.429,1.438));
        float trace=1.-smoothstep(.964,1.728,hull+.157*noise);
        water=mix(water,water*vec3(.247,.431,.485)+vec3(.018,.043,.067),trace*.93);
        vec2 ripple=wharf+vec2(.251*wave+.21*noise,.116*grain);
        vec2 q=ripple-dir*(.327/max(.126,ray.y));
        float inside=length(q*vec2(.376,1.07));
        float back=1.-smoothstep(.8,1.116,inside);
        water=mix(water,vec3(.111,.306,.359),back*(.48+.41*strokes));
#ifndef SOFTWARE
        if(ship.w>0. && abs(dir.y)>.01 && dir.y*wharf.y>.0){
            float t=ripple.y/dir.y;
            float h=ray.y*t;
            float x=ripple.x-dir.x*t-.26;
            float foot=1.24+.153*noise+.071*wave;
            float side=.139+1.631*(1.-(h-foot)/(x>.0?3.62:3.25));
            float limb=smoothstep(.0,.177,side-abs(x));
            float sail=smoothstep(.11,.48,abs(dir.y))*limb*smoothstep(foot-.1,foot+.1,h);
            float spar=(1.-smoothstep(.018,.143,abs(x)))*smoothstep(.8,1.1,h)*(1.-smoothstep(4.9,5.61,h));
            vec3 wool=mix(vec3(.879,.371,.162),white,smoothstep(1.76,2.,h));
            if(x<.0) wool=white;
            water=mix(water,mix(wool,vec3(.239,.293,.312),spar),max(.34*spar,.696*sail)*(.18+.77*strokes)*(1.-smoothstep(9.,25.,r)));
        }
#endif
        float foam=(1.-smoothstep(.031,.188,abs(hull-.991+.071*noise+.058*grain)))*(.281+.664*strokes);
        water=mix(water,white,foam);
    }
    return water;
}
// Intersect a mirrored ray with a few soft ellipsoids. The reflection
// of the empty sky remains blue between the fins, tail and cabin.
float outline(vec3 o,vec3 d,vec3 inv){
    vec3 p=o*inv;
    vec3 u=d*inv;
    float k=dot(p,u)/max(dot(u,u),.0001);
    vec3 diff=p-u*max(k,.0);
    return dot(diff,diff);
}
vec3 night_swimmer(vec3 sea,vec3 ray,float brush_mark,float wiggle,float ripple){
    vec2 f=vec2(sin(lantern_ship.w),cos(lantern_ship.w));
    vec2 side=vec2(f.y,-f.x);
    vec3 delta=lantern_ship.xyz-world;
    vec3 p=vec3(dot(delta.xz,side),delta.y,dot(delta.xz,f));
    vec3 u=vec3(-dot(ray.xz,side),ray.y,-dot(ray.xz,f));
    float miss=length(cross(p,u));
    if(miss>9.6 || dot(p,u)<.0)return sea;
    p.x+=.29*wiggle+.16*ripple;
    p.z+=.31*wiggle-.4*brush_mark;
    p.y+=.7*ripple+.37*wiggle;
    float body=outline(p+vec3(.0,.0,1.21),u,vec3(.491,.537,.205));
    float fluke=outline(p-vec3(.0,.0,5.89),u,vec3(.349,1.97,.766));
    float wing=outline(p+vec3(.0,-.316,.61),u,vec3(.183,1.849,.791));
    float tail=outline(p-vec3(.0,.0,3.559),u,vec3(1.34,1.75,.29));
    float mat=min(min(body,tail),min(wing,fluke));
    float tint=1.-smoothstep(.61,1.34,mat);
    float line=1.-smoothstep(.16,.55,abs(body-.81));
    float shine=clamp(.477+.983*brush_mark+.184*wiggle,.0,1.);
    float gold=1.-smoothstep(.14,.887,body);
    vec3 coat=mix(vec3(.02,.119,.221),vec3(1.,.622,.254),gold);
    coat+=vec3(.74,.493,.134)*line;
    coat+=vec3(.332,.616,.754)*smoothstep(.0,.661,mat)*.477;
    return mix(sea,coat,tint*(.243+.412*shine));
}
void fragment(){
    vec2 p=world.xz;
    float time=TIME*.94;
    float distance_m=length(world-CAMERA_POSITION_WORLD);
    vec3 ray=normalize(CAMERA_POSITION_WORLD-world);
    vec2 uv=p/96.4+vec2(.5);
    vec2 harbor=p/192.+vec2(.5);
    vec4 shoals=texture(tidal,harbor);
    float edge_m=10.*mix(shoals.r,1.,smoothstep(92.,96.,max(abs(p.x),abs(p.y))));
    float height=texture(terrain,uv).r;
    height=mix(height,-6.,smoothstep(39.2,47.8,max(abs(p.x),abs(p.y))));
    vec2 isle=p-vec2(22.,117.);
    if(max(abs(isle.x),abs(isle.y))<16.) {
        vec2 bank=(isle*5.+vec2(80.5))/161.;
        float beach=texture(citrus,bank).r;
        float k=smoothstep(13.17,15.93,max(abs(isle.x),abs(isle.y)));
        height=mix(beach,-6.,k);
        edge_m=mix(clamp((.06-beach)*2.81,0.,10.),10.,k);
    }
#ifdef SOFTWARE
    float curl=texture(brush,p*.058+vec2(.017,.031)*time).g*3.45-2.182;
    float broad=texture(brush,p*.028+vec2(-.013,.014)*time).r*3.91-2.188;
#else
    float curl=fleck(p*.27+vec2(.041,.073)*time);
    float broad=fleck(p*.132+vec2(-.017,.021)*time);
#endif
    vec2 q=p+vec2(.346*sin(p.y*1.1-time*.7),.472*cos(p.x*.87+time*.35));
    q+=vec2(.79,-.29)*(curl-.5)*2.;
    float v=texture(brush,q*vec2(.087,.253)+vec2(-.016,.038)*time).g;
    float u=texture(brush,q.yx*vec2(.171,.054)+vec2(.027,-.036)*time).r;
    float noise=(v-.78)*3.46+(u-.675)*2.81+.34*(curl-.5);
    float wave=.044*sin(time*1.831+p.y*2.+p.x*.4+noise*.7)+.061*cos(p.x*.71-time*1.36+noise);
    float depth=world.y-height+.1*noise;
    float outer=smoothstep(38.,57.,length(p));
    depth=min(depth,max(.0,edge_m)*mix(1.53,.686,outer)+.223+.12*noise);
    vec3 shallow=vec3(.444,.931,.854);
    vec3 shoal=vec3(.112,.803,.795);
    vec3 sea=vec3(.048,.644,.826);
    vec3 blue=vec3(.064,.477,.773);
    vec3 c=mix(shallow,shoal,smoothstep(-.1,.55,depth));
    c=mix(c,sea,smoothstep(.31,2.65,depth));
    c=mix(c,blue,smoothstep(1.7,5.6,depth));
    c=mix(c,vec3(.24,.711,.804),smoothstep(16.,94.,distance_m)*.76);
    // Broad shadows adrift on the channel. Farther out, a splash of
    // sun on the right shows where the cloud has just passed.
    float drift_light=sin(.103*p.x+.078*p.y-time*.054)+.431*cos(.149*p.y+.146*p.x+.16*curl-time*.217);
    float sun_patch=smoothstep(-.519,.482,drift_light+.413*broad);
    // Let the same patch continue over the shoreline. Ripples catch
    // a little stray sunlight, even under the darkest part of a cloud.
    float shade_front=clamp(shade_in_breeze(world,sun_v),.0,1.);
    sun_patch=mix(sun_patch,1.,trade_wind.z*.65)*(1.-shade_front*.934);
    c=mix(c,vec3(.044,.293,.609)+.31*c,(1.-sun_patch)*.402);
    c+=vec3(.029,.075,.066)*sun_patch*smoothstep(.0,41.,distance_m);
    c+=vec3(.076,.142,.104)*(broad-.5);
    c+=vec3(.031,.039,.047)*smoothstep(.561,.785,curl);
    float warm=pow(sat(dot(normalize(ray.xz),-normalize(sun_v.xz))),10.);
    vec3 orange=mix(vec3(.456,.493,.651),vec3(1.,.753,.466),warm*.7+.18);
    c=mix(c,orange,day_phase.y*(.62+.28*warm));
    vec3 indigo=mix(vec3(.061,.168,.286),vec3(.173,.259,.451),smoothstep(.0,1.13,.627*broad+.479*curl));
    indigo+=vec3(.0,.109,.058)*(1.-smoothstep(.0,3.,depth));
    c=mix(c,indigo,day_phase.z);
    vec3 white=mix(vec3(.902,1.,.978),vec3(1.,.889,.622),day_phase.y);
    white=mix(white,vec3(.488,.715,.973),day_phase.z);
    // Small broken strokes instead of synchronous parallel stripes.
    vec2 axial=vec2(p.x+.116*p.y,p.y-.116*p.x);
    vec2 brush_uv=axial*vec2(.884,4.38)+vec2(time*.38,time*-1.07);
    brush_uv.y+=curl*3.28+.536*noise+.28*sin(time+p.x*1.38);
#ifdef SOFTWARE
    float strokes=clamp(texture(brush,brush_uv*.125).g*5.933-4.18,0.,1.);
    float soft=1.-strokes;
#else
    float strokes=fleck(brush_uv);
    float soft=fleck(brush_uv*.614+vec2(.31*time,.76*time));
#endif
    float ripples=(strokes-.5)*2.;
    float fade=1.-smoothstep(28.,92.,distance_m);
    float glints=smoothstep(.738,.923,strokes+.109*noise+.22*(soft-.46))*smoothstep(.31,.66,curl);
    float streaks=smoothstep(.79,.868,soft)*smoothstep(.25,.65,strokes);
    float mirror=.0;
    float drift=clamp(.494+noise+.329*ripples,.0,1.);
    float veil=1.-smoothstep(.41,.991,ray.y);
#ifndef SOFTWARE
    // March through a blurred height field of the cliffs, in the reflected
    // direction. Taper distant strokes and break them with the local swell.
    if(distance_m<112. && veil>.01){
        float k=1.33+.197*drift;
        vec2 turn=vec2(-ray.z,ray.x);
        for(int j=0;j<9;j++){
            vec2 m=harbor+(turn*(.187*ripples+.1*noise)-ray.xz)*(k/192.);
            // A clamped texel at the end of the channel otherwise
            // projects a straight band all the way past Lemon Island.
            float border=max(abs(m.x-.5),abs(m.y-.5));
            float h=textureLod(tidal,m,clamp(.58+.076*k,.0,2.81)).g*23.;
            h*=1.-smoothstep(.481,.499,border);
            mirror=max(mirror,smoothstep(.07,1.09,h-ray.y*k)*(.337+.663*exp(-k*.086)));
            k*=1.519;
        }
    }
    if(p.y>80. && p.y<151.){
        vec2 across=vec2(-ray.z,ray.x);
        float k=.729;
        for(int i=0;i<8;i++){
            vec2 landward=isle-(ray.xz+across*(.161*ripples+.087*noise))*k;
            if(max(abs(landward.x),abs(landward.y))<15.96){
                float h=texture(citrus,(landward*5.+vec2(80.5))/161.).r;
                float grove=(1.-smoothstep(1.7,5.6,length(landward-vec2(-4.,1.6))))*3.;
                float counter=(1.-smoothstep(1.8,3.2,length(landward-vec2(3.36,5.3))))*3.973;
                mirror=max(mirror,smoothstep(.031,.91,h+grove+counter-ray.y*k)*exp(-k*.067));
            }
            k*=1.672;
        }
    }
    mirror*=veil*(1.-smoothstep(91.,111.,distance_m));
    vec3 shadow=mix(vec3(.056,.384,.447),vec3(.199,.311,.381),day_phase.y);
    c=mix(c,shadow,mirror*(.621-.25*drift));
#endif
    float light_mask=mix(shoals.b,shoals.a,day_phase.y)*(1.-smoothstep(92.,96.,p.y));
    float board=length((p-vec2(20.45,104.3))*vec2(.871,.237));
    light_mask=max(light_mask,1.-smoothstep(.77,1.26,board));
    glints*=1.-.751*shade_front;
    c+=noise*.051+(ripples*.034+glints*vec3(.393,.354,.299)+streaks*vec3(.187,.165,.123))*fade;
    c*=vec3(1.)-light_mask*vec3(.51,.342,.229);
    c*=1.-vec3(.171,.084,.069)*shade_front;
    float reflection=smoothstep(.982,.9998,dot(normalize(ray.xz),-normalize(sun_v.xz))+.018*noise);
    c=mix(c,white,smoothstep(.244,.573,noise+.346*ripples)*reflection*(.83-.68*day_phase.z)*fade*(1.-mirror*.69)*(1.-.773*shade_front));
    float foam=1.-smoothstep(.06,.161,abs(depth+wave-.071));
    float breaker=(1.-smoothstep(.018,.063,abs(depth+wave-.413)))*smoothstep(-.47,.12,noise+wave);
    float tideline=(1.-smoothstep(.044,.287,edge_m+.133*noise-.172*wave))*(.416+.73*strokes);
    float ink=(1.-smoothstep(.058,.29,abs(edge_m-.334*noise-.48-.313*wave)))*smoothstep(.418,.735,soft);
    c=mix(c,white,clamp(max(.92*max(foam,breaker),max(tideline,.81*ink)),.0,1.));
    if(day_phase.z>.02){
        float lunar=smoothstep(.983,.999,dot(normalize(ray.xz),normalize(vec2(.497,-.865)))+.023*noise);
        float scatter=smoothstep(.943,.994,dot(normalize(ray.xz),normalize(vec2(.497,-.865)))+.076*noise);
        c+=vec3(.061,.117,.178)*scatter*day_phase.z*(.492+.507*curl);
        float foil=smoothstep(.581,.892,strokes+.124*noise+.113*soft);
        c=mix(c,vec3(.687,.788,.992),day_phase.z*lunar*max(foil,glints)*(.131+.68*soft));
    }
    // A broken ribbon of fire on the bay, directly below each paid lamp.
    if(lamp_count>.5 && day_phase.y>.42 && p.y>11. && abs(p.x-3.2)<26.){
        for(int k=0;k<3;++k){
            float fk=float(k);
            vec2 centre=vec2(3.2,24.25+4.44*fk);
            float reach=k==2?2.92:1.51;
            vec2 q2=p-centre;
            vec2 view=normalize(ray.xz+vec2(.00001));
            vec2 side=vec2(view.y,-view.x);
            float along=dot(q2,view);
            float across=dot(q2,side);
            float count=clamp(lamp_count-5.*fk,0.,5.);
            float col=clamp(round((across/(max(.07,abs(side.x))*sign(side.x)+.0001))/(reach*.394)),-2.,2.);
            float off=col*reach*.394;
            float dist=abs(across-side.x*off+.247*noise+.211*ripples);
            float line=(1.-smoothstep(.091,.674,dist))*step(col+2.5,count);
            float foot=along-view.x*off;
            float want=3.78*length(ray.xz)/max(.05,ray.y);
            float stroke=1.-smoothstep(.1,1.7,abs(foot-want*(.67+.29*soft+.16*noise))/(1.+.207*want));
            float glitter=line*stroke*(.27+.69*strokes)*smoothstep(.44,1.,day_phase.y);
            c=mix(c,vec3(1.,.633,.245),glitter);
        }
    }
    if(distance_m<98.) c=boats(c,p,ray,ripples,strokes,soft,noise,white);
    if(lark.w>=0. && distance(p,lark.xy)<23.){
        // A second, much smaller vessel with a turning boom and a
        // dry well. Express both the hull and the sail in boat space.
        vec2 f=vec2(sin(lark.z),cos(lark.z));
        vec2 starboard=vec2(f.y,-f.x);
        vec2 shift=p-lark.xy;
        vec2 body=vec2(dot(shift,starboard),dot(shift,f));
        float progress=sat((2.08-body.y)/4.03);
        float stem=sin(1.57*sat(progress/.567));
        float tail=max(0.,(progress-.568)*2.);
        float beam=.478+.229*stem;
        beam*=pow(stem,.726)*(1.-(.719*progress+.143)*tail*tail*tail);
        float margin=abs(body.x)-beam;
        float plank=max(margin,max(body.y-2.036,-body.y-1.913));
        if(plank<-.044) { discard; }
        vec2 shim=vec2(ripples*.17+.13*noise,wave+soft*.183);
        vec2 puddle=shift+shim;
        float backlit=smoothstep(.116,.681,ray.y);
        vec2 reflected=vec2(dot(puddle,starboard),dot(puddle,f));
        reflected-=vec2(dot(ray.xz,starboard),dot(ray.xz,f))*.555;
        float belly=length((reflected+vec2(.0,.176))*vec2(1.31,.46));
        float mirror=1.-smoothstep(.859,1.232,belly);
        vec3 bowpaint=mix(vec3(.129,.458,.523),white,.47+.37*strokes);
        c=mix(c,bowpaint,mirror*.649);
#ifndef SOFTWARE
        vec2 aft=-vec2(sin(mainsail.x),cos(mainsail.x));
        vec2 abeam=vec2(aft.y,-aft.x);
        vec2 mast=puddle-f*.96;
        float side=dot(ray.xz,abeam);
        float t=dot(mast,abeam)/(side+.0001);
        float r=dot(mast-ray.xz*t,aft);
        float height_m=ray.y*t+noise*.157;
        float spar=length(mast-ray.xz*dot(mast,ray.xz)/max(.01,dot(ray.xz,ray.xz)));
        float stick=(1.-smoothstep(.021,.132,spar))*smoothstep(.0,.181,dot(mast,ray.xz));
        c=mix(c,vec3(.29,.348,.369),stick*.73*(1.-smoothstep(4.,5.,length(mast)*ray.y)));
        if(r>0. && r<2.27 && height_m>1.88 && height_m<1.918+(1.94+.478*r)*mainsail.y){
            float sail=1.-smoothstep(2.14,2.46,r+(height_m-1.91)*.411);
            vec3 cloth=mix(white,vec3(.984,.397,.196),1.-smoothstep(.26,.527,length(vec2(r-.91,height_m-3.03))));
            c=mix(c,cloth,sail*(.187+.541*strokes)*smoothstep(.028,.149,abs(side)));
        }
#endif
        float dark=1.-smoothstep(-.09,.68,plank-.122*noise-.17*ripples);
        c=mix(c,c*vec3(.267,.53,.61),dark*(.91-.16*backlit));
        float foam_line=abs(plank+.067*noise+.043*ripples);
        float halo=1.-smoothstep(.0,.188,foam_line);
        float move=smoothstep(.23,5.7,lark.w);
        float run=2.061-body.y;
        float border=abs(body.x)-.631*sqrt(max(.0,run))-.096*run;
        float upset=border+.194*noise+.137*ripples+.073*sin(body.y*3.11+time*7.92);
        float inside=1.-smoothstep(-.161,.471,upset);
        float rip=1.-smoothstep(.043,.284,abs(upset));
        float curl_edge=1.-smoothstep(.016,.119,abs(upset-.428-.13*noise));
        float speed=move*smoothstep(.0,.61,run)*(1.-smoothstep(3.22,5.7,run));
        c=mix(c,vec3(.316,.807,.888),.42*speed*inside);
        float wake=max(rip,curl_edge*.66)*speed*(.272+.691*strokes);
        c=mix(c,white,max(wake,halo*(.14+.437*strokes+.29*move)));
    }
    if(packet.w>=0. && distance(p,packet.xy)<35.){
        vec2 f=vec2(cos(packet.z),-sin(packet.z));
        vec2 r=vec2(-f.y,f.x);
        vec2 at=p-packet.xy;
        vec2 boat=vec2(dot(f,at),dot(r,at));
        float dx=3.35-boat.x;
        float width=abs(boat.y);
        float hull=length(boat*vec2(.266,.696));
        float shadow=1.-smoothstep(.7,1.55,hull+.053*noise);
        c=mix(c,c*vec3(.32,.47,.52)+vec3(.018,.031,.043),shadow*.79);
        // Two interrupted golden reflections for the lit cabin windows.
        vec2 side=ray.xz;
        vec2 mir=boat-vec2(dot(side,f),dot(side,r))*(1.41+2.6*soft+.93*ripples);
        float pane=1.-smoothstep(1.28,2.,abs(mir.x+.51+noise*.34));
        float glow=1.-smoothstep(.15,1.,abs(abs(mir.y)-1.04));
        float flash=smoothstep(.36,.68,strokes+.162*noise)*smoothstep(-.12,.54,cos(mir.x*7.86+.49+noise*1.21));
        c=mix(c,vec3(1.,.734,.332),glow*pane*(.24+.71*flash)*day_phase.y);
        // A narrow bow wave opens into two fading, broken brushstrokes.
        float motion=packet.w;
        float tail=smoothstep(-.15,.47,dx)*(1.-smoothstep(4.,26.,dx));
        float crest=width-sqrt(max(0.,dx))*.789-dx*.133;
        float bend=.16*sin(boat.x*3.6+time*9.1+curl*4.7)+.351*noise+.168*ripples;
        float edge=crest+bend;
        float primary=1.-smoothstep(.13,.54,abs(edge));
        float outer=(1.-smoothstep(.029,.162,abs(edge-.669-.22*cos(time+boat.x))))*.61;
        float trailing=smoothstep(5.86,7.38,dx)*(1.-smoothstep(7.18,20.,dx))*(1.-smoothstep(.1,1.51+dx*.154,width));
        float churn=(.46+.41*strokes+.19*curl)*max(primary*.99,outer)*tail+trailing*(.28+.65*strokes);
        float ring=(1.-smoothstep(.00,.12,abs(hull-.815-bend*.159)))*(.22+.6*strokes);
        float bow=1.-smoothstep(.0,.237,abs(hull-.88+noise*.23));
        c=mix(c,vec3(.443,.834,.891),.41*motion*tail*(1.-smoothstep(.13,.84,crest)));
        vec3 wash=mix(white,vec3(.871,1.,.991),.785);
        c=mix(c,wash,min(1.,max(ring*.69,motion*max(churn,bow*.69))));
    }
    if(honey_punt.w>=.0 && distance(p,honey_punt.xy)<9.){
        vec2 x=vec2(cos(honey_punt.z),-sin(honey_punt.z));
        vec2 z=vec2(-x.y,x.x);
        vec2 off=p-honey_punt.xy;
        vec2 boat=vec2(dot(off,x),dot(off,z));
        vec2 r=vec2(dot(ray.xz,x),dot(ray.xz,z))/max(.321,ray.y);
        float chop=.17*ripples+.18*noise+.351*sin(dot(p,vec2(2.,31.1))-time*5.83);
        vec2 st=boat/(vec2(1.394,.562)+.025*chop);
        float d=pow(dot(abs(st*st*st),vec2(1.)),.333);
        float ebb=smoothstep(.94,1.22,d)-smoothstep(1.28,1.72,d);
        float thin=sin(p.x*16.4+p.y*45.16+time*3.2+2.68*noise);
        float cut=smoothstep(.024,.422,thin*.57+strokes*.452+.26*chop);
        float flicker=smoothstep(.015,.42,.36*chop+.55*thin+.376*strokes);
        float shade1=1.-smoothstep(.91,1.617,d-.144*chop);
        c=mix(c,c*vec3(.333,.546,.645)-vec3(.0,.061,.058),.871*shade1);
        vec2 col=boat-(.272+.091*chop)*r+vec2(.089*chop);
        float keel=1.-smoothstep(.38,.671,abs(col.y));
        float length1=1.-smoothstep(1.226,1.62,abs(col.x));
        c=mix(c,mix(vec3(.062,.228,.289),vec3(.956,.474,.178),cut),
            keel*length1*(.529+.157*flicker));
        for(int k=0;k<2;k++){
            vec2 d2=boat-vec2(-1.112+(float(k)*2.-1.)*.183,.0)-r*(.844+.174*chop);
            d2+=vec2(.114*chop,.048*thin);
            d2*=vec2(2.861,1.843);
            c=mix(c,vec3(1.,.842,.293),exp(-2.31*dot(d2,d2))*(.683*cut+.265)*honey_lights[k]);
        }
        float line1=abs(d-1.041-.033*chop-.019*thin);
        float rim=(1.-smoothstep(.0,.071,line1))*(.417+.54*cut);
        float f=smoothstep(.94,1.54,boat.x)*(1.-smoothstep(2.,6.,boat.x));
        float foam=abs(abs(boat.y)-.42-boat.x*.162-.107*chop);
        float track=(1.-smoothstep(.033,.261,foam))*f*(.287+.517*flicker);
        c=mix(c,vec3(.878,1.,.984),max(rim,.124*cut*ebb)+honey_punt.w*track);
    }
    if(lantern_ship.y>.01)c=night_swimmer(c,ray,strokes,noise,ripples);
    float line=smoothstep(68.,176.,distance_m);
    c=mix(c,white,.13*sun_patch*smoothstep(.632,.828,strokes)*line);
    ALBEDO=mix(c,mist_color(),line);
}
