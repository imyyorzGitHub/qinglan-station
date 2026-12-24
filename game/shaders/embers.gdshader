shader_type spatial;
render_mode unshaded;
global uniform vec4 oven_glow;
uniform float clock=.0;
varying vec3 hue;
varying vec3 place;
void vertex(){
    place=VERTEX;
    hue=max(1.055*pow(max(COLOR.rgb,vec3(.000001)),vec3(.416666667))-.055,vec3(.0));
}
void fragment(){
    float pulse=sin(6.36*clock+43.*place.x+15.*place.z);
    float warmth=oven_glow.w*(.819+.191*pulse);
    float ember=smoothstep(.4,.766,hue.r);
    vec3 c=hue*vec3(.799,.771,.796)+vec3(.627,.167,.042)*warmth;
    c+=vec3(.376,.367,.217)*ember*(warmth+.147);
    ALBEDO=c;
}
