precision highp float;
varying vec3 worldPoint;
varying vec3 n;
varying vec4 pigment;
varying vec2 extra;
varying vec3 surface;
uniform vec3 eye;
uniform vec4 style;
uniform vec4 weather;
uniform vec3 light;
uniform sampler2D tree;
uniform sampler2D brush;
uniform sampler2D shadowAtlas;
uniform vec4 shadowOrigin;
uniform vec4 brim;
// Shared, warm light, distance mist and projected contact under the eaves.
vec3 mist(vec3 c,float d){
    vec3 air=mix(vec3(.684,.859,.917),vec3(1.,.773,.527),weather.y);
    air=mix(air,vec3(.23,.301,.493),weather.z);
    float k=smoothstep(4.,48.,d)*.39+.47*smoothstep(24.,108.,d);
    return mix(c,air,k);
}
float dapple(vec3 p){
    vec2 uv=p.xz-p.y*light.xz/light.y;
    return .54+.46*sin(.821*uv.x+.21*weather.x+.71*sin(uv.y*.837-.21*weather.x))*cos(uv.y*.442+.142*weather.x);
}
vec3 day(vec3 lit,vec3 base,float shine){
    lit=mix(lit,lit*vec3(1.155,.893,.784)+vec3(.046,.008,.012),weather.y);
    vec3 moon=base*vec3(.505,.568,.776)+vec3(.022,.028,.066);
    float lamp=1.-smoothstep(.24,11.,dot(worldPoint.xz-vec2(-1.65,-1.2),worldPoint.xz-vec2(-1.65,-1.2)));
    moon+=lamp*vec3(.609,.382,.209)*(.26+base);
    return mist(mix(lit,moon,weather.z*.875)+shine*vec3(.56,.323,.105)*weather.z,surface.y);
}
float shadowRate(){
    if(shadowOrigin.w<.001)return 0.;
    vec3 p=worldPoint;
    vec2 uv=(p.xz-light.xz*p.y/light.y-shadowOrigin.xy)*shadowOrigin.z+.5;
    if(uv.x<.001||uv.y<.001||uv.x>.999||uv.y>.999)return 0.;
    vec2 sheet=texture2D(shadowAtlas,uv).rg;
    float shadow=smoothstep(.07,.176,sheet.r*16.-1.-p.y);
    return shadow*mix(1.,.68+.32*dapple(p),sheet.g);
}
