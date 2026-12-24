shader_type spatial;
render_mode unshaded, fog_disabled;
uniform vec3 edge : source_color = vec3(.96,.40784,.03529);
uniform vec3 body : source_color = vec3(1.,.70,.03137);
uniform vec3 glint : source_color = vec3(1.,.9509,.64);
void fragment() {
    float a = clamp(dot(VIEW, NORMAL), 0.0, 1.0);
    vec3 colour=mix(edge,body,smoothstep(.1,.868,a));
    float phase = TIME*5.85 - UV.y*7.4;
    float pulse = smoothstep(.186,.878,sin(phase));
    float streak = abs(NORMAL.x+.483+.069*cos(phase));
    colour = mix(colour, glint,(1.0-smoothstep(.043,.28,streak))*(.336+.635*pulse));
    ALBEDO = colour;
}
