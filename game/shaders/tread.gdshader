shader_type spatial;
render_mode unshaded, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Each little box is parallel to the supporting surface. Use the depth
// at this pixel to keep a print on the sand, including across a seam.
uniform sampler2D z_buffer : hint_depth_texture,filter_nearest,repeat_disable;
global uniform vec3 day_phase;
global uniform vec3 sun_v;
varying flat vec2 sunshine;
varying flat float salt;
varying flat vec3 pivot;
varying flat vec3 across;
varying flat vec3 along;
varying flat vec3 vertical;
varying flat vec4 dye;
void vertex(){
    pivot=MODELVIEW_MATRIX[3].xyz;
    vec3 sx=MODELVIEW_MATRIX[0].xyz;
    vec3 sy=MODELVIEW_MATRIX[1].xyz;
    vec3 sz=MODELVIEW_MATRIX[2].xyz;
    across=sx/dot(sx,sx);
    along=sz/dot(sz,sz);
    vertical=sy/dot(sy,sy);
    dye=INSTANCE_CUSTOM;
    vec3 s=normalize(MODEL_MATRIX[0].xyz);
    vec3 t=normalize(MODEL_MATRIX[2].xyz);
    sunshine=vec2(dot(s,sun_v),dot(t,sun_v));
    salt=dot(MODEL_MATRIX[3].xz,vec2(6.393,5.963));
}
// Normalised left shoe, toe at +y. The outside arch inked more deeply
// than the instep. A three-part heel and little fishbone ribs.
float boot(vec2 v){
    vec2 p=vec2(v.x,v.y*1.72);
    vec2 h=p-vec2(.022,-1.025);
    vec2 back=abs(h)-vec2(.246,.126);
    float heel=length(max(back,.0))+min(max(back.x,back.y),.0)-.303;
    vec2 front=p-vec2(.016,.593);
    front.x+=.065*p.y;
    front.y-=clamp(front.y,-.274,.377);
    float sole=length(front*vec2(.943,1.022))-.578;
    return min(heel,sole);
}
float ribs(vec2 p){
    float w=abs(p.x);
    float toe=abs(fract((p.y-.146*w-.157)*5.991)-.5);
    float along_rim=abs(fract((w+.041)*4.172)-.5);
    float first=(1.-smoothstep(.091,.152,toe))*(1.-smoothstep(.375,.442,w))*smoothstep(-.078,.031,p.y)*(1.-smoothstep(.577,.676,p.y));
    float second=(1.-smoothstep(.09,.161,along_rim))*(1.-smoothstep(.276,.339,w))*(1.-smoothstep(.073,.123,abs(p.y+.584)));
    return max(first,second);
}
float paw(vec2 v){
    vec2 p=vec2(abs(v.x),v.y);
    vec2 pad=vec2(p.x,p.y+.271);
    float heart=min(length(pad-vec2(.183,-.082))-.323,length(pad-vec2(0.,.047))-.346);
    vec2 tip=p-vec2(.178,.467);
    vec2 toe=p-vec2(.509,.292);
    float arc=length(vec2(tip.x+.179*tip.y,tip.y*.741))-.137;
    float outmost=length(vec2(toe.x+.253*toe.y,toe.y*.811))-.141;
    return min(heart,min(arc,outmost));
}
float silhouette(vec2 p){
    return dye.a>.5?paw(p):boot(vec2(p.x*dye.b,p.y));
}
void fragment(){
    float z=textureLod(z_buffer,SCREEN_UV,.0).r;
    vec4 v=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,z*2.-1.,1.);
    vec3 d=v.xyz/max(.00001,v.w)-pivot;
    vec2 p=vec2(dot(d,across),dot(d,along));
    float band=1.-smoothstep(.22,1.,abs(dot(d,vertical)));
    float near=1.-smoothstep(1.5,5.21,-pivot.z);
    float salt_a=sin(p.x*43.+salt+sin(p.y*37.))*sin(p.y*47.+sin(p.x*21.));
    float grain=sin(p.x*19.4+p.y*12.9+salt)*sin(p.y*16.3-p.x*8.62);
    float edge_rough=.029*grain+near*salt_a*.027;
    float shape=silhouette(p)+edge_rough;
    float feather=clamp(fwidth(shape)*.622,.03,.222);
    float mark=1.-smoothstep(-feather,feather,shape);
    float crest=1.-smoothstep(.027,.099+feather,abs(shape-.064));
    float side=silhouette(p+sunshine*.089)-silhouette(p-sunshine*.089);
    float angle=clamp(6.6*side,-1.,1.);
    float bank=(1.-smoothstep(.025,.198+feather,abs(shape+.08)))*angle;
    vec3 sand=vec3(.461,.298,.215)-bank*vec3(.296,.217,.164);
    vec3 water=vec3(.174,.229,.289)+vec3(.412,.565,.621)*max(.0,-bank)*.57;
    float grit=(.079*salt_a+.069*grain)*near;
    vec3 pigment=mix(water,sand,dye.g)+grit;
    float rim=clamp(.41+angle*.914+.187*grain,.0,1.)*crest;
    vec3 edge=mix(vec3(.846,.941,1.),vec3(1.,.998,.893),dye.g);
    vec3 color=mix(pigment,edge,clamp(rim*1.49*(1.-mark)+max(.0,-bank)*.174,.0,1.));
    float ribs_mask=dye.a>.5?.0:ribs(p)*near*(.609+.138*grain);
    float force=1.-.078*grain-.074*salt_a-ribs_mask;
    ALBEDO=color*mix(vec3(1.),vec3(.386,.424,.583),day_phase.z);
    ALPHA=dye.r*band*max(mark*force,rim*(.872+.534*near));
}
