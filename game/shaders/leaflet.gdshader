shader_type spatial;
render_mode unshaded,cull_back;
#include "res://shaders/atmosphere.gdshaderinc"
uniform sampler2D print : repeat_disable, filter_linear_mipmap;
uniform bool sample_page=true;
uniform float shelter=1.;
varying vec3 ray;
void vertex(){
    ray=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 c=texture(print,UV).rgb;
    vec3 paper=vec3(1.,.975,.914);
    if(sample_page){
        // Pocket studies of the pond and the coast. Leave one
        // corner quite unfinished until the next sitting.
        float light=dot(c,vec3(.279,.556,.165));
        float wet=smoothstep(.276,.337,UV.x*.461+UV.y+.024*sin(29.*UV.x));
        c=mix(paper,pow(abs(c),vec3(.849))+.012,.591+.394*wet);
        c=mix(c,paper,smoothstep(.0,.7,.51-light)*.27);
    }
    vec2 d=min(UV,1.-UV);
    float deckle=smoothstep(.0,.009,min(d.x,d.y));
    c=mix(paper,c,deckle);
    c*=mix(vec3(1.),vec3(1.,.906,.827),day_phase.y*shelter);
    c*=mix(vec3(1.),vec3(.675,.755,.904),day_phase.z*shelter);
    c*=mix(vec3(1.),vec3(.863,.886,.996),sunshower.x*shelter);
    ALBEDO=mix(c,mist_color(),mist(length(ray)));
}
