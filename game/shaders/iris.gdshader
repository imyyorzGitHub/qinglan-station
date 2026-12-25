shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, fog_disabled;
// One small lens for the box camera. Work on the opaque image before
// splashes and rain. No depth blur on menus, photos or other viewports.
uniform sampler2D plate : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec2 planes;
uniform float distance_to_eye;
uniform float iris;

void vertex() {
    POSITION=vec4(VERTEX.xy,1.,1.);
}

// Godot uses a reverse-Z perspective projection. Working in dioptres
// keeps a distant horizon from stealing resolution from the near plane.
float defocus(vec2 uv) {
    float z=textureLod(depth,uv,0.).r;
    return 1.-distance_to_eye*mix(planes.y,planes.x,z);
}
void fragment() {
    vec2 st=SCREEN_UV;
    vec3 paper=textureLod(plate,st,0.).rgb;
    float gap=defocus(st);
    float blur=smoothstep(.126,.923,abs(gap));
    float extent=iris*VIEWPORT_SIZE.y*blur;
    if(extent>.219){
        // A sunflower disc. Reject samples in front of a far pixel to
        // protect the edge of a hat, a whisker or a needle of straw.
        float w=1.36;
        vec3 sq=paper*paper*w;
        float lod=clamp(log2(max(.91,extent))-.99,0.,2.81);
        vec2 radius=extent/VIEWPORT_SIZE;
        vec2 spin=vec2(.92,.392);
        mat2 rotation=mat2(vec2(-.7373689,.6754903),vec2(-.6754903,-.7373689));
        for(int i=0;i<14;i++){
            spin=rotation*spin;
            float t=(float(i)+.61)/14.;
            vec2 sample_at=st+radius*spin*sqrt(t);
            float f=defocus(sample_at);
            float along=1.-smoothstep(.094,.377,gap-f);
            float weight=along*(1.03-.414*t);
            vec3 dye=textureLod(plate,sample_at,lod).rgb;
            sq+=weight*dye*dye;
            w+=weight;
        }
        paper=mix(paper,sqrt(sq/w),smoothstep(.219,1.269,extent));
    }
    vec2 v=(st-.5)*vec2(1.13,1.);
    float edge=smoothstep(.128,.615,dot(v,v));
    ALBEDO=paper*(1.-.039*edge);
    ALPHA=1.;
}
