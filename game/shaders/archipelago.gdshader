shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, shadows_disabled, cull_back;
#include "res://shaders/atmosphere.gdshaderinc"
// Draw the opaque outer islands in their own pass. A camera can never
// enter them, so no screen-door cutout or local lamp shading is needed.
uniform sampler2D texture_a : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D texture_b : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D folds : source_color,filter_linear_mipmap,repeat_disable;
uniform int kind = 5;
varying vec3 terrain;
varying vec3 ridge_axis;
varying float distance_m;
varying float quay;
vec3 slope(vec2 uv){
    // A softened seam in azurite. Keep screen-space derivatives from
    // the extended surface so the wrap never selects the coarsest mip.
    vec2 u=fract(uv)*vec2(.843,.849);
    vec2 dx=dFdx(uv)*vec2(.843,.849)*.667;
    vec2 dy=dFdy(uv)*vec2(.843,.849)*.667;
    vec3 a=textureGrad(folds,u,dx,dy).rgb;
    if(u.x<.157){
        vec3 b=textureGrad(folds,u+vec2(.843,0.),dx,dy).rgb;
        a=mix(b,a,smoothstep(.0,.157,u.x));
    }
    if(u.y<.151){
        vec3 b=textureGrad(folds,u+vec2(0.,.849),dx,dy).rgb;
        if(u.x<.157)b=mix(textureGrad(folds,u+vec2(.843,.849),dx,dy).rgb,b,smoothstep(.0,.157,u.x));
        a=mix(b,a,smoothstep(.0,.151,u.y));
    }
    return a;
}
varying vec3 point;
varying vec3 base;
varying vec3 face;
varying vec3 additive;
varying float haze;
void vertex(){
    point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    base=to_srgb(COLOR.rgb);
    quay=1.-step(.825,COLOR.a);
    face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    distance_m=distance(CAMERA_POSITION_WORLD,point);
    haze=mist(distance_m);
    // Each ridge has its own axes and its own length of folded terrain.
    // Using a single oblique world-space projection smears the other coasts.
    vec2 origin=MODEL_MATRIX[3].xz;
    float l=fract(dot(origin,vec2(.15337,.24171)));
    float side=l>.44?1.:-1.;
    ridge_axis=normalize(MODEL_MATRIX[0].xyz);
    terrain=vec3((VERTEX.x+VERTEX.z*.177)*side+(l-.5)*117.,VERTEX.y,VERTEX.z);

}
void fragment(){
    float haze_here=haze;
    vec3 n=normalize(face);
    float nd=dot(n,sun_v);
    vec3 ambient=fill_color()*(.923+.1*n.y);
    additive=max(vec3(0.),sun_color()-ambient)*dapple_light(nd);
    vec3 c=base;
    if(kind==14){
        vec2 valley=vec2(terrain.x*.0131,1.064-terrain.y*.0311+terrain.z*.0031);
        vec3 woods=slope(valley);
        float wash=(woods.g-.459)*1.92;
        float shoulder=dot(n,sun_v);
        float high=smoothstep(-.232,.168,shoulder+wash*.17);
        float hills=clamp(.39+base.g*4.21-base.b*3.37+.336*high+.27*wash,.0,1.);
        vec3 shade=vec3(.071,.245,.466)+woods*vec3(.367,.414,.419);
        vec3 vivid=woods*vec3(1.11,1.01,.903)+vec3(.017,.038,.026);
        c=mix(shade,vivid,hills);
        c+=vec3(.101,.114,.072)*wash;
        // Sunlit outcrops, ink in the gullies and a cooler blue high up.
        c+=.096*high*vec3(.819,.777,.598);
        c=mix(c,vec3(.169,.372,.704),.246*smoothstep(7.,19.,point.y));
        c=mix(c,c*vec3(.61,.417,.601)+vec3(.207,.027,.101)+vec3(.244,.166,.089)*hills,day_phase.y);
        c=mix(c,vec3(.046,.079,.213)+c*vec3(.189,.222,.294),day_phase.z);
        float foothill=1.-smoothstep(.18,6.76,point.y+1.871*wash);
        float air=smoothstep(63.,224.,distance_m);
        haze_here=clamp(.098+.471*air+.192*foothill+.34*sunshower.x,.097,.81);
        additive=vec3(.0);
        ambient=vec3(1.);
    }else{
        vec2 washes=vec2(terrain.x+.16*terrain.z,.133*point.x+point.y);
        float trees=texture(texture_b,washes*.062).r;
        float paper=texture(texture_a,washes*.136).g;
        float shade=smoothstep(.031,.263,base.g-base.r);
        float ink=clamp((trees-.629)*2.1+(paper-.755)*2.8,-.66,.68);
        float lit=dapple_light(nd);
        vec3 salt=mix(vec3(.166,.313,.481),vec3(.347,.623,.576),lit);
        ambient=mix(ambient,vec3(.92,.944,.927),.71);
        haze_here=clamp(haze*.837+.022,.169,.812);
        // Follow the broken rise from limestone to hanging greenery.
        // The first few metres carry the most concentrated rock detail.
        float height=max(.0,terrain.y-.066*terrain.z+.41);
        float level=1.034-.637*(1.-exp(-height*.204))-.019*max(.0,height-3.1);
        level+=.0074*terrain.z;
        level=.023+abs(level-.023);
        float side=abs(dot(n,ridge_axis));
        vec2 slopes=vec2(terrain.x*.0343,clamp(level,.019,1.132));
        vec3 ground=slope(slopes);
        vec3 lateral=slope(vec2(terrain.z*.0321+terrain.x*.004-.26,slopes.y));
        ground=mix(ground,lateral,smoothstep(.48,.837,side));
        float ridge=(ground.g-.44)*1.862;
        vec3 verdure=mix(base,salt,.14+shade*.067);
        verdure=verdure*(.58+.26*ink+.181*lit+.54*ridge);
        vec3 gouache=ground*vec3(.947,.931,.924)*(.788+.301*lit+.19*ink);
        gouache+=vec3(.041,.041,.067);
        verdure=mix(verdure,gouache,.748);
        vec3 buildings=base*vec3(.983,.963,.916)*(.968+.151*ink+.039*lit);
        buildings*=vec3(.96,.973,.985)+vec3(.122,.091,.071)*lit;
        c=mix(verdure,buildings,quay);
        c=mix(vec3(.607,.847,.806),c,smoothstep(.0,.218,point.y+ink*.11));
        additive*=.427-.11*quay;
        haze_here=clamp(haze*.661+.026,.126,.83);
        ambient=mix(ambient,fill_color(),.121+.177*quay);
        if(day_phase.z>.005){
            // The green shutters on the far cape have their own paint
            // swatch even in the smallest LOD. Leave a few rooms asleep.
            float glass=1.-smoothstep(.021,.052,distance(base,vec3(.13333,.38824,.38039)));
            float warm=day_phase.z*glass*smoothstep(-.58,.02,cos(point.x*.68-point.z*.477+point.y*.531));
            c*=mix(vec3(1.),vec3(.512,.518,.741),day_phase.z);
            c=mix(c,vec3(1.,.754,.415),warm);
            ambient+=vec3(.456,.26,.04)*warm;
            haze_here*=1.-.769*warm;
        }
    }
    ALBEDO=c*(1.-haze_here);
    EMISSION=ALBEDO*ambient+mist_color()*haze_here;
}
void light(){
    DIFFUSE_LIGHT+=additive;
}
