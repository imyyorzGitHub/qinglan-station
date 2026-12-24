shader_type spatial;
render_mode unshaded, cull_back, skip_vertex_transform;
uniform vec3 light_dir = vec3(-0.60, 0.73, 0.41);
uniform int fabric = 0;
uniform float evening = 0.0;
uniform float night = 0.0;
uniform float shelter = 0.0;
varying vec3 n;
varying vec3 base;
varying vec3 sight;
void vertex(){
    n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
    sight = normalize(CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz);
    base = max(1.055*pow(COLOR.rgb,vec3(0.416666667))-0.055,vec3(0.));
    VERTEX=(MODELVIEW_MATRIX*vec4(VERTEX,1.0)).xyz;
    NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz);
}
void fragment(){
    vec3 N=normalize(n);
    vec3 L=normalize(light_dir);
    float light=dot(N,L);
    float sun=smoothstep(-0.06,.13,light);
    float crown=smoothstep(.56,.84,light);
    vec3 key=mix(vec3(1.035,1.013,.98),vec3(1.16,.907,.72),evening);
    vec3 penumbra=mix(vec3(.76,.756,.794),vec3(.826,.682,.723),evening);
    vec3 lit=base*mix(penumbra,key*(.944+.089*crown),sun);
    float edge=pow(clamp(1.-dot(N,normalize(sight)),0.,1.),3.6);
    lit+=vec3(.20,.18,.096)*edge*sun;
    lit+=base*(.081*N.y+.03);
    if (fabric==1) {
        lit=mix(base*mix(vec3(.926,.852,.852),key,.27),base*key,smoothstep(-.42,.25,light));
        lit+=base*.031*smoothstep(.3,.76,light)+vec3(.16,.096,.054)*edge*sun;
    }
    if (fabric==2) lit=base;
    if (fabric==3) lit+=vec3(.076,.052,.038)*smoothstep(.69,.77,light)*(.45+.55*max(0.,N.y));
    if (fabric==4) lit+=.29*vec3(1.,.93,.64)*smoothstep(.89,.96,dot(N,normalize(L+sight)));
    lit=mix(lit,base*vec3(.82,.84,.93),shelter*.66);
    // Cool open sky, with warm reflected light from the lanterns below
    // and a thin violet edge on moving hair and dark coats.
    vec3 moon=base*vec3(.633,.671,.896)+.012;
    float lamp=smoothstep(-.62,.44,dot(N,normalize(vec3(-.91,-.31,.371))));
    moon+=lamp*base*vec3(.343,.14,.021)+edge*vec3(.263,.209,.232);
    ALBEDO=mix(lit,moon,night*.91);
}
