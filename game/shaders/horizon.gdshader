shader_type canvas_item;
render_mode unshaded;
uniform sampler2D painting: source_color, filter_linear, repeat_disable;
uniform float horizon=0.45;
uniform float pan=0.0;
uniform float stretch=1.0;
void fragment() {
    vec2 uv = vec2(.5 + (UV.x-.5)*.84+pan, .713 + (UV.y-horizon)*min(1.335*stretch,.707/max(.12,horizon)));
    vec3 t = texture(painting,vec2(uv.x,clamp(uv.y,.001,.998))).rgb;
    if (uv.y>1.) {
        t = mix(t, vec3(.049,.631,.725),smoothstep(.975,1.01,uv.y));
    }
    COLOR = vec4(t,1.);
}
