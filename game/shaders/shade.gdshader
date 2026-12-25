shader_type spatial;
// A scalloped silhouette of the folding parasol, projected onto the
// same slope as the actors' feet. Visible on the compatibility renderer.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float open = 1.0;
uniform float tilt = 0.0;
uniform float guest = 0.0;
uniform float move_time = 0.0;

void fragment() {
    vec2 v = UV*2.0-1.0;
    float th = atan(v.y,v.x+0.000001)+tilt;
    float rib = pow(max(0.0,.5+.5*cos(12.0*th)),2.7);
    float rim = .847+.058*rib+.008*sin(3.0*th+move_time);
    float r = length(v);
    float interior = 1.0-smoothstep(rim-.036,rim+.022,r);
    float edge = (1.0-smoothstep(.009,.024,abs(rim-r)));
    float trim = 1.0-smoothstep(.008,.017,abs(rim-r-.061));
    float canvas = cos(6.0*th);
    float lace = smoothstep(-.13,.16,canvas);
    vec3 sand = mix(vec3(.157,.166,.237), vec3(.143,.219,.31),lace);
    vec3 border = mix(vec3(1.0,.879,.604),vec3(.724,1.0,.925),guest);
    ALBEDO = mix(sand,border,clamp(edge*.92+trim*.415,0.,1.));
    ALPHA = open*(.33+.048*lace+.148*rib)*interior + open*(edge*.573+trim*.105);
}
