shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/pulp.gdshaderinc"
// Gu's wash and pencil share one texture. The small RGBA wet map
// holds a tint and the amount of water left by the player's own brush.
uniform sampler2D layers : repeat_disable, filter_linear;
uniform sampler2D water : repeat_disable, filter_linear;
uniform vec2 resolution=vec2(1296.,800.);
uniform float background=0.;
uniform float line=1.;
uniform float finish=0.;
uniform vec2 contact=vec2(-1.);
uniform float damp=.0;
void fragment(){
    vec2 uv=UV;
    vec2 p=resolution*uv;
    float paper=fleece(p);
    vec2 fine=wiggle(p*.161);
    vec2 offset=wiggle(p*.042+fine*.139);
    vec2 washAt=uv+(offset*5.6+fine*3.45)/resolution;
    vec4 dye=texture(water,washAt);
    float cloud=wash(p*.0171+.21*fine);
    float stain=mix(dye.a,texture(water,uv).a,.19);
    float nap=paper-.517;
    float bleed=smoothstep(.051,.611,stain)*(1.-smoothstep(.59,.831,stain));
    float wet=clamp(stain+bleed*(.117*nap+.223*(cloud-.497)),0.,1.);
    float dist=length((contact-uv)*vec2(1.62,1.));
    float wetshine=(1.-smoothstep(.0,.166,dist))*damp;
    float strength=max(background,smoothstep(.0,.914,wet));
    vec2 limits=min(uv,1.-uv)*resolution;
    float deckle=smoothstep(3.,9.,min(limits.x,limits.y)+2.83*nap+2.21*offset.x);
    float edge=smoothstep(-1.1,1.1,min(limits.x,limits.y)-9.+1.7*fine.y+4.48*offset.x+2.971*nap);
    vec3 blank=vec3(.989,.966,.902)+nap*.14;
    vec3 grey=texture(layers,vec2(uv.x,.5+.5*uv.y)).rgb;
    vec3 wash_color=texture(layers,vec2(uv.x,.5*uv.y)).rgb;
    // A dilute glaze tints the existing washes. Whites from the
    // pencil drawing remain on top even after several passes.
    float amt=clamp((1.-min(min(dye.r,dye.g),dye.b))*1.48,0.,1.);
    float value=dot(wash_color,vec3(.299,.559,.142));
    vec3 tint=mix(vec3(.0),dye.rgb,amt);
    float ink=dot(tint,vec3(.299,.559,.142));
    vec3 colour=wash_color+(.408*tint-.225*ink-.131*amt)*(.44+.56*value)*stain;
    colour-=vec3(.093,.079,.075)*bleed*(1.-.71*background);
    float coming=1.-smoothstep(-.046,.036,uv.x-1.19*finish+offset.y*.093+cloud*.043);
    float page=max(coming*smoothstep(.0,.077,finish),strength);
    float pass=smoothstep(-.05,.04,1.107*line-uv.y+offset.x*.017+fine.y*.012);
    float knot=clamp((1.-grey.g)*1.21,.0,.94);
    vec3 image=mix(grey,colour*(1.-.54*knot)+.039*knot,page*edge);
    image+=vec3(.168,.146,.085)*wetshine*(.41+nap+.261*cloud);
    image=mix(blank,image,deckle*pass);
    COLOR=vec4(clamp(image,0.,1.),1.);
}
