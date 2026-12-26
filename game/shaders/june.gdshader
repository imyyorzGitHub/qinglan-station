shader_type spatial;
render_mode blend_add, cull_disabled, unshaded, depth_draw_never, fog_disabled;
// Tiny rings of scattered light around the varnished lights. Their
// centres are fixed to actual moving parts. Occlusion is depth tested.
varying vec3 wick;
void vertex(){
    vec4 centre=MODELVIEW_MATRIX*vec4(0.,0.,0.,1.);
    centre.z+=.18*INSTANCE_CUSTOM.x;
    POSITION=PROJECTION_MATRIX*(centre+vec4(VERTEX.xy*INSTANCE_CUSTOM.x,0.,0.));
    wick=INSTANCE_CUSTOM.yzw;
}
void fragment(){
    vec2 q=(UV-.5)*2.;
    float d=dot(q,q);
    float edge=1.-smoothstep(.15,.949,d);
    float grain=exp(-d*85.);
    vec2 aq=abs(q);
    float crosslight=pow(1.-min(min(aq.x,aq.y)*5.2,1.),2.)*exp(-d*6.);
    float lamp=.53*exp(-d*3.2)+.75*exp(-d*13.)+.69*grain;
    float bug=.136*exp(-d*3.1)+.251*exp(-d*26.)+1.56*grain;
    ALBEDO=mix(vec3(.978,.51,.122),vec3(1.,.891,.473),grain);
    ALPHA=edge*min(1.,wick.x*(mix(lamp,bug,wick.y)+wick.z*crosslight));
}
