shader_type spatial;
render_mode unshaded, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Reconstruct the surface in each little volume, using view space
// throughout so an ankle is as accurate on the island as by the shop.
uniform sampler2D z_buffer : hint_depth_texture,filter_nearest,repeat_disable;
varying flat vec3 pivot;
varying flat vec3 across;
varying flat vec3 along;
varying flat vec3 vertical;
varying flat vec4 weight;
void vertex(){
    pivot=MODELVIEW_MATRIX[3].xyz;
    vec3 sx=MODELVIEW_MATRIX[0].xyz;
    vec3 sy=MODELVIEW_MATRIX[1].xyz;
    vec3 sz=MODELVIEW_MATRIX[2].xyz;
    across=sx/dot(sx,sx);
    along=sz/dot(sz,sz);
    vertical=sy/dot(sy,sy);
    weight=INSTANCE_CUSTOM;
}
void fragment(){
    float z=textureLod(z_buffer,SCREEN_UV,.0).r;
    vec4 v=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,z*2.-1.,1.);
    vec3 d=v.xyz/max(.00001,v.w)-pivot;
    vec2 feet=vec2(dot(d,across),dot(d,along));
    float lift=dot(d,vertical);
    // Most of a contact's falloff is below its sole. The upper part
    // may touch a cobble but should not wash up the side of a sock.
    float band=1.-smoothstep(weight.g,1.,abs(lift)*mix(1.,weight.b,step(.0,lift)));
    float radius=dot(feet,feet);
    float edge=1.-smoothstep(.13,1.,radius);
    float core=1.-smoothstep(.003,.519,radius);
    float shade=mix(edge,core,weight.a);
    ALBEDO=vec3(.093,.077,.131);
    ALPHA=weight.r*shade*band;
}
