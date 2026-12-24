shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,skip_vertex_transform;
global uniform vec4 sunshower;
uniform sampler2D roofs : filter_linear,repeat_disable;
uniform vec4 first=vec4(0.);
uniform vec4 second=vec4(0.);
varying float opacity;
varying float splash;
float cover(vec3 point,vec4 umbrella){
    vec3 d=point-umbrella.xyz;
    return step(umbrella.w,.01)+step(.0,d.y)+smoothstep(.81,1.04,length(d.xz)/max(.2,umbrella.w));
}
void vertex(){
    vec4 rnd=INSTANCE_CUSTOM;
    vec3 box=vec3(23.91,12.62,23.91);
    vec3 travel=vec3(1.31,-8.43,.53)*(.76+rnd.w*.47);
    vec3 q=box*rnd.xyz+travel*sunshower.w;
    vec3 center=CAMERA_POSITION_WORLD-INV_VIEW_MATRIX[2].xyz*4.52;
    vec3 origin=mod(q-center+box*.5,box)+center-box*.5;
    vec3 eye=origin-CAMERA_POSITION_WORLD;
    float range=length(eye);
    vec3 across=INV_VIEW_MATRIX[0].xyz;
    float visible=smoothstep(.82,1.86,range)*(1.-smoothstep(9.37,14.82,range));
    float roof=textureLod(roofs,origin.xz*(1./192.)+.5,.0).g*23.;
    float gap=origin.y-roof;
    float shelters=min(1.,cover(origin,first))*min(1.,cover(origin,second));
    float width=mix(.0119,.041,smoothstep(1.,12.,range));
    vec3 p=origin+across*width*VERTEX.x+travel*(.017+.012*rnd.z)*VERTEX.y;
    splash=0.;
    if(gap<-.066 && gap>-.591){
        // For half a metre of travel let a drop leave a tiny stroke on
        // a roof, stone or the water. Heights come from the actual town.
        float t=clamp((-gap-.066)*1.9,.0,1.);
        p=origin-vec3(.0,gap,.0);
        p+=vec3(.0,.041+.119*sin(t*3.14159),.0);
        p+=across*VERTEX.x*.073+vec3(0.,.063,0.)*VERTEX.y;
        visible*=.66*(1.-t);
        splash=1.;
    }else{
        visible*=smoothstep(-.028,.093,gap);
    }
    opacity=visible*shelters*(.279+.48*rnd.w)*smoothstep(.012,.63,sunshower.x);
    VERTEX=(VIEW_MATRIX*vec4(p,1.)).xyz;
}
void fragment(){
    float v=1.-abs(UV.y*2.-1.);
    float mask=smoothstep(.0,.44,v)*smoothstep(.0,.581,1.-abs(UV.x*2.-1.));
    if(splash>.5) mask=1.-smoothstep(.16,.51,length(UV-.5));
    ALBEDO=vec3(.831,.974,1.);
    ALPHA=opacity*mask;
}
