shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;

// Shared vertex paint material. The air wash is keyed to camera distance.
uniform float wind = 0.0;
uniform bool leaf = false;
uniform bool ground = false;
uniform vec2 courier_at=vec2(0.);
uniform bool figure = false;
uniform sampler2D pigments: filter_linear_mipmap, repeat_enable;
uniform float breeze = 1.0;
varying vec3 world_pos;
varying float air;
void vertex() {
    vec3 w = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
    if (wind>0.0) {
        float wave = sin(TIME*1.7+w.x*1.12+w.z*.84)+0.4*sin(TIME*3.5+w.z*2.1);
        float influence = leaf ? 1.0 : 0.38+0.62*smoothstep(0.0,1.0, COLOR.r);
        VERTEX.x += wind * wave * influence * breeze;
        VERTEX.z += wind * .54 * cos(TIME*2.2+w.x*2.7+w.z) * influence * breeze;
    }
    world_pos = w;
    air = smoothstep(6.,35.,length(w-CAMERA_POSITION_WORLD))*.277;
}
void fragment() {
    vec3 tint = pow(max(vec3(.00001), COLOR.rgb),vec3(.48));
    tint = tint*.99+vec3(.009,.006,.008);
    vec2 plane = world_pos.xy + vec2(.21,.83)*world_pos.z + vec2(.45,.36)*sin(world_pos.zx*2.153+world_pos.yy);
    float grain = texture(pigments, plane*vec2(.197,.342)).r;
    float dry = texture(pigments,plane*1.4).r;
    if (leaf) {
        float value=grain*.69+dry*.31;
        tint *= .914 + .072 * smoothstep(.31,.42,value) + .14 * smoothstep(.53,.575,value);
        tint += vec3(.080,.064,.0)*smoothstep(.595,.71,value);
    } else {
        tint *= .936 + .083*grain+.048*dry;
    }
    if (!FRONT_FACING) NORMAL=-NORMAL;
    if (ground || leaf) {
        float dapple=sin(world_pos.x*11.45+world_pos.z*5.8)*sin(world_pos.z*14.2-world_pos.x*8.56);
        tint*=1.+.029*dapple;
    }
    if(ground){
        vec2 d=(world_pos.xz-courier_at)*vec2(2.29,3.12);
        tint*=1.-.29*(1.-smoothstep(.13,1.,dot(d,d)));
    }
    ALBEDO=mix(tint, vec3(.62,.839,.889), air);
    ROUGHNESS=1.0;
}
void light(){
    float d=dot(NORMAL,LIGHT);
    float sunlit = smoothstep(-.06,.13,d);
    float lit = sunlit*(.52+.48*max(d,0.0))*ATTENUATION;
    if (leaf) lit = (.39+.61*smoothstep(-.35,.68,d))*ATTENUATION;
    vec3 shadow = vec3(.54,.67,.855);
    if (figure) shadow=vec3(.76,.778,.845);
    vec3 col=mix(shadow,vec3(1.071,1.037,.974),lit);
    DIFFUSE_LIGHT+=mix(col,vec3(1.),air);
}
