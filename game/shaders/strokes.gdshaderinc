// Pen widths are measured in undeformed facial coordinates. Lay marks on
// the painted skin, clipped to the two independent moving lids. All markings
// share the same lighting, surface depth and anti-aliasing at any angle.
float fill_pen(float dist,float aa){
    return 1.-smoothstep(-aa,aa,dist);
}
vec4 stroke_on(vec4 old,vec3 ink,float load){
    float a=old.a+(1.-old.a)*load;
    return vec4(mix(old.rgb,ink,load/max(a,.00001)),a);
}
float flick(vec2 p,vec2 root,vec2 end,float w,float aa){
    vec2 segment=end-root;
    float t=clamp(dot(p-root,segment)/max(.001,dot(segment,segment)),0.,1.);
    return fill_pen(length(p-root-t*segment)-w*(1.-t*t),aa);
}
float spot(vec2 p,vec2 r,float aa){
    return fill_pen((length(p/r)-1.)*min(r.x,r.y),aa);
}
float arch(float u){
    return pow(max(.0,1.-u*u),.692);
}
float flour_speck(vec2 x){
    vec3 z=fract(x.xyx*vec3(.1731,.1031,.1279));
    z+=dot(z,z.yzx+19.61);
    return fract((z.y+z.x)*z.z);
}
float dust_mark(vec2 p,float aa) {
    // A thumb-shaped smudge across the bridge and a few loose specks.
    vec2 q=p-vec2(-.27,130.254);
    q.y-=.22*q.x;
    vec2 v=p-vec2(4.963,129.49);
    v.y-=.412*v.x;
    float noise=flour_speck(floor(p*9.67));
    float rough=.141*(noise-.5);
    float k=spot(q,vec2(1.167,.381+rough),aa)*.945;
    k=max(k,spot(q+vec2(.964,.193),vec2(.33,.279),aa)*.61);
    k=max(k,spot(v,vec2(1.457,.523+rough),aa)*.817);
    k=max(k,spot(v+vec2(-.41,.427),vec2(.941,.231),aa)*.69);
    k=max(k,spot(v+vec2(1.542,-.413),vec2(.279,.191),aa)*.932);
    k=max(k,spot(v+vec2(-1.739,.142),vec2(.343,.267),aa)*.93);
    k=max(k,spot(v+vec2(.93,.76),vec2(.191,.119),aa)*.87);
    k=max(k,spot(p-vec2(-3.74,129.884),vec2(.316,.28),aa)*.856);
    k=max(k,spot(p-vec2(-4.641,129.491),vec2(.201,.184),aa)*.942);
    return clamp(k*(.878+.23*noise),.0,1.);
}
vec4 expression_ink(vec2 local){
    vec4 v=vec4(.0);
    vec2 limits=abs(dFdx(local))+abs(dFdy(local));
    float aa=clamp(.426*max(limits.x,limits.y),.025,1.073);
    float s=sign(local.x);
    float x=abs(local.x);
    float z=local.y;
    // Back of head, ears and scalp are deliberately left uncharted.
    if(x>11.65 || z<121.53 || z>144.37) return v;
    float joy=glances.w;
    float wonder=expression.z;
    float working=expression.w;
    float rounded=expression.y;
    float jaw=expression.x;
    float shut=wink*(1.-step(.0,s));
    float closing=max(shut,max(glances.z,smoothstep(.213,.829,joy)));
    float height=character.x;
    float worry=inflection.x;
    float decide=inflection.y;
    float hope=inflection.z;
    float beat=inflection.w;
    vec3 coffee=vec3(.171,.079,.069);
    if(z>129.74 && z<139.87 && x>.6){
        float lean=.207+.151*working+.019*s-.26*worry-.21*decide*s-.11*hope;
        vec2 p=vec2(x-5.866,(z-134.92)/height);
        float u=p.x/3.272;
        float root=arch(u);
        float base_line=lean*u-.36;
        float awake=.978+.111*wonder-.132*working-.16*decide+.066*hope;
        float on_top=2.632*awake;
        float on_bottom=1.482+.21*wonder-.152*working-.207*worry;
        float gate=base_line+mix(.485-.943*root,.447+1.228*root,smoothstep(.016,.613,max(joy,shut)));
        float lower=mix(base_line-on_bottom*root,gate,closing);
        float upper=mix(base_line+on_top*root+.127*u*root,gate,closing);
        float usable=min(upper-p.y,p.y-lower);
        // The eye line follows the curve into each corner. Fade a line
        // thinner than one pixel, retaining a dark contour at a distance.
        float edge=smoothstep(.61,1.029,abs(u));
        float feather=(aa/height)*mix(1.,1.76,edge);
        float inside=fill_pen(max(-usable,abs(p.x)-3.263),feather);
        vec2 origin=vec2(-.402+s*glances.x,.094+glances.y);
        vec2 d=p-origin;
        vec2 size=vec2(1.642,2.147)*(.993-.047*wonder+.033*joy);
        vec3 sky=vec3(1.,.989,.934);
        float under_lid=1.-smoothstep(.275,.961,upper-p.y);
        vec3 white=sky*mix(vec3(1.),vec3(.818,.731,.75),.8*under_lid);
        vec3 caramel=mix(chestnut,vec3(.943,.612,.241),.751*(1.-smoothstep(-2.11,-.12,d.y)));
        caramel=mix(caramel,coffee,smoothstep(.38,1.49,d.y)*.823);
        float glimmer=spot((d-vec2(.01,-1.027)),vec2(1.255,.831),aa);
        caramel+=vec3(.102,.081,.049)*glimmer;
        vec3 iris=mix(white,coffee,spot(d,size,aa));
        iris=mix(iris,caramel,spot(d,size-vec2(.245,.243),aa));
        iris=mix(iris,vec3(.113,.062,.074),spot(d-vec2(.0,.073),vec2(1.004,1.546),aa));
        iris*=1.-.113*under_lid;
        vec2 near_light=vec2(-s*.557,.797);
        float high=spot(d-near_light,vec2(.386,.456),aa);
        float small=spot(d-vec2(.712*s,-1.002),vec2(.187,.209),aa);
        float pin=spot(d-vec2(-.914*s,.183),vec2(.107,.099),aa);
        iris=mix(iris,vec3(1.,1.,.958),max(high,.84*pin));
        iris=mix(iris,vec3(1.,.873,.566),small);
        v=stroke_on(v,iris,inside);
        float hull=fill_pen(abs(p.x)-3.313,aa);
        float sunset=fill_pen(abs(p.y-lower)-(.063+.058*smoothstep(.36,.941,u)+.041*aa),feather);
        v=stroke_on(v,vec3(.482,.194,.119),hull*sunset*(1.-closing)*.926);
        float tip=.076+.218*root+.064*u+.13*aa;
        tip=mix(tip,.04+.235*root+.062*aa,closing);
        float arch_line=fill_pen(abs(p.y-upper)-tip,feather)*hull;
        if(character.y>.02){
            float wing=.926-.19*closing;
            vec2 a=vec2(2.688,mix(-.36+lean*.821+(.104+on_top)*arch(.821),gate,closing));
            vec2 wing_p=p;
            wing_p.y-=.516*pow(max(.0,p.x-a.x),2.);
            float line=flick(wing_p,a+vec2(-.054,.194),a+vec2(1.105*wing,.168-.876*closing),.162,aa);
            vec2 b=vec2(2.213,mix(-.36+lean*.677+(.085+on_top)*arch(.677),gate,closing));
            wing_p.y=p.y-.634*pow(max(.0,p.x-b.x),2.);
            line=max(line,flick(wing_p,b+vec2(-.08,.124),b+vec2(.788*wing,.565-.93*closing),.142,aa));
            arch_line=max(arch_line,character.y*line*(1.-.73*closing));
            float crease=fill_pen(abs(p.y-upper-.693)-.065,feather)*(1.-smoothstep(.472,.824,abs(u)));
            v=stroke_on(v,vec3(.607,.312,.204),.674*crease*(1.-closing));
        }
        v=stroke_on(v,coffee,arch_line);
    }
    if(z>136.53){
        float u=(x-5.94)/3.46;
        float question=wonder+.241*hope+character.w;
        float bow=139.127+character.w*.417+.459*joy+.81*question-.562*working+.198*jaw;
        bow+=(.212+.605*working-.416*question)*u;
        bow+=(1.174+.145*question-.393*working)*(1.-u*u);
        bow+=.132*s*(.21+question)+.227*s*u*jaw;
        bow+=.472*hope+.273*beat+.511*decide*s-.143*decide;
        bow+=worry*(.137-1.583*u-.483*(1.-u*u))-.344*decide*u;
        float radius=(.047+.282*arch(u)-.059*u)*character.z+.117*aa;
        float brow=fill_pen(max(abs(z-bow)-radius,x-9.45),aa);
        brow*=fill_pen(2.482-x,aa);
        v=stroke_on(v,brows,brow);
    }
    if(z<129.253 && x<5.8){
        float smile=.834+.351*joy-.784*wonder-.513*working-1.543*worry-.732*decide+.266*hope;
        float width=2.826+.42*joy+.264*jaw-.416*working-.51*worry-.691*decide;
        width=mix(width,1.351+.15*jaw,rounded);
        float u=local.x/width;
        float peak=arch(u);
        float line=125.653+smile*(.861*u*u-.284)+(.132+.076*working+.27*decide)*u*(1.-rounded);
        line+=smoothstep(.82,1.024,abs(u))*.19*smile;
        float open=jaw*(1.918+1.018*joy+.561*rounded);
        float upper=line+peak*open*(.477+.205*smile);
        float lower=line-peak*open*(.562-.081*smile);
        float edge=smoothstep(.571,1.,abs(u))*rounded;
        float feather=aa*(1.+.723*edge);
        float rim=.048+.074*peak+.189*aa;
        float cavity=max(max(z-upper,lower-z),x-width);
        float lip=fill_pen(cavity-rim,feather);
        float border=fill_pen(cavity+.018,feather)*smoothstep(.0,.584,open);
        vec3 red=vec3(.371,.129,.103);
        vec3 heart=vec3(.417,.122,.124);
        float teeth=fill_pen(upper-z-(.265+.281*joy)*sqrt(jaw),aa);
        teeth*=smoothstep(.175,.541,jaw)*smoothstep(.17,.526,smile);
        float tongue=fill_pen(z-lower+.428*open*u*u-.36*open,aa);
        heart=mix(heart,vec3(.989,.538,.459),tongue);
        heart=mix(heart,vec3(1.,.967,.843),teeth);
        v=stroke_on(v,mix(red,heart,border),lip);
        float blush=spot(vec2(local.x-.01,z-lower+.422),vec2(1.172,.154),aa);
        float highlight=spot(vec2(local.x-.261,z-lower+.443),vec2(.437,.096),aa);
        v=stroke_on(v,vec3(.941,.484,.317),blush*.723);
        v=stroke_on(v,vec3(1.,.937,.776),highlight*.875);
    }
    if(flour_dab>.001 && z>126. && z<132.5){
        float specks=dust_mark(local,aa);
        v=stroke_on(v,vec3(1.,.986,.904),flour_dab*specks);
    }
    return v;
}
