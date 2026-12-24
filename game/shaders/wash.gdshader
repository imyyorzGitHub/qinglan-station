shader_type spatial;
render_mode cull_disabled, unshaded;
// A single-sample wash for the light mode. No shadow/depth texture reads.
uniform bool leaf=false;
uniform bool ground=false;
uniform vec2 courier_at=vec2(0.);
varying vec2 contact;
uniform bool figure=false;
uniform float breeze=1.0;
uniform float wind=0.;
varying float depth_wash;
varying vec3 paint;
varying float sun;
varying vec2 plane;
void vertex(){
    vec3 v=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    if(wind>0.0)VERTEX.x+=wind*breeze*sin(TIME*2.0+v.x+v.z);
    depth_wash=smoothstep(7.,36.,length(v-CAMERA_POSITION_WORLD))*.29;
    contact=(v.xz-courier_at)*vec2(2.29,3.12);
    plane=v.xy+vec2(.21,.83)*v.z;
    sun=dot(MODEL_NORMAL_MATRIX*NORMAL,vec3(-.403,.743,.534));
    paint=sqrt(max(vec3(.0001),COLOR.rgb))*1.011+.013;
}
uniform sampler2D pigments: filter_linear_mipmap, repeat_enable;
void fragment(){
    float s=FRONT_FACING?sun:-sun;
    float grain=texture(pigments,plane*vec2(.21,.47)).r;
    float lit=leaf?(.39+.61*smoothstep(-.35,.68,s)):(smoothstep(-.06,.13,s)*(.52+.48*max(s,0.)));
    vec3 shade=mix(figure?vec3(.76,.778,.845):vec3(.54,.67,.855),vec3(1.071,1.037,.974),lit);
    vec3 color=paint*shade*(leaf?(.893+.112*smoothstep(.38,.45,grain)+.126*smoothstep(.5,.588,grain)):(.91+.161*grain));
    if(ground)color*=1.-.36*(1.-smoothstep(.12,1.,dot(contact,contact)));
    ALBEDO=mix(color,vec3(.62,.839,.889),depth_wash);
}
