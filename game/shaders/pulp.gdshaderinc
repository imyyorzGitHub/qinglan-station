float tooth(vec2 p){
    vec3 k=fract(p.xyx*vec3(.1031,.0973,.1099));
    k+=dot(k,k.yzx+33.33);
    return fract((k.x+k.y)*k.z);
}
float wash(vec2 p){
    vec2 j=floor(p);
    vec2 a=smoothstep(vec2(.0),vec2(1.),fract(p));
    return mix(mix(tooth(j),tooth(j+vec2(1.,0.)),a.x),
               mix(tooth(j+vec2(.0,1.)),tooth(j+1.),a.x),a.y);
}
float fleece(vec2 a){
    vec2 b=a*vec2(1.691,.973);
    return .43*wash(b*.703)+.27*wash(b*.36)+.3*tooth(floor(a));
}
vec2 wiggle(vec2 at){
    return vec2(wash(at),wash(at+61.42))-.5;
}
