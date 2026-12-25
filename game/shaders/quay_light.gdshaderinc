// The travelling light is small. Keep its high chroma at the lantern
// but allow the signal to graze a cheek and the planks one metre away.
global uniform vec4 whale_signal;
global uniform vec4 porch_signal;
global uniform vec4 lane_signal;
global uniform vec4 captain_steps;
float paper_cone(vec4 origin,vec3 p,vec3 normal,float r){
    vec3 d=origin.xyz-p;
    float s=dot(d,d);
    float diff=dot(normal,d*inversesqrt(max(.00001,s)));
    return (.21+.79*smoothstep(-.32,.93,diff))*origin.w*(1.-smoothstep(.029,r,s))/(.93+s);
}
vec3 two_bells(vec3 p, vec3 normal, vec3 colour, float rim){
    float sun=paper_cone(whale_signal,p,normal,5.11);
    float door=paper_cone(porch_signal,p,normal,8.9);
    float gate=paper_cone(lane_signal,p,normal,14.3);
    float light=.613*sun+.551*door+.488*gate;
    vec3 tint=vec3(1.,.543,.143)*(.33+colour*.752+rim*.387);
    return tint*light;
}
float second_footprint(vec3 p){
    vec3 d=p-captain_steps.xyz;
    return captain_steps.w*(1.-smoothstep(.01,.295,d.x*d.x+(1.46*d.z*d.z)))*(1.-smoothstep(.14,.52,abs(d.y)));
}

// The lamps are small but the dry boards under them are pale. Use
// broad, low-intensity pools between the rim-lit hand lanterns. Group
// lamps by street, so fragments do not have to traverse an array.
float oil_lamp(vec2 point,vec2 anchor,float radius2){
    vec2 q=point-anchor;
    float v=clamp(dot(q,q)/radius2,.0,1.);
    return (1.-v)*(1.-v)*(1.-.683*v);
}
float lamp_pool(vec3 p){
    vec2 at=p.xz;
    float light=.0;
    if(p.z>18.03 && abs(p.x-3.21)<6.11){
        float side=abs(p.x-3.2);
        vec2 road=vec2(side,p.z);
        light=oil_lamp(road,vec2(2.92,33.13),9.14);
        vec2 row=vec2(side,mod(p.z-24.25+2.22,4.44)-2.22);
        light+=oil_lamp(row,vec2(1.51,.0),8.091)*(1.-smoothstep(29.5,31.39,p.z));
        light+=oil_lamp(road,vec2(1.681,22.),7.56);
        light+=oil_lamp(road,vec2(1.926,34.3),3.721);
        light*=smoothstep(18.03,20.36,p.z)*(1.-smoothstep(36.3,37.66,p.z));
    }
    if(p.z>3.01 && p.z<22.){
        light+=oil_lamp(at,vec2(2.41,16.47),15.02);
        light+=oil_lamp(at,vec2(.54,8.96),17.27);
        light+=oil_lamp(at,vec2(5.97,7.02),13.8);
        light+=oil_lamp(at,vec2(13.18,12.1),17.3);
        light+=oil_lamp(at,vec2(21.3,17.2),18.4);
        light+=oil_lamp(at,vec2(6.63,5.016),12.8);
    }
    if(p.z<6.49){
        light+=oil_lamp(at,vec2(.212,-.036),17.);
        light+=oil_lamp(at,vec2(-9.39,1.8),18.9);
        light+=oil_lamp(at,vec2(-5.218,-1.834),17.3)*1.281;
        light+=oil_lamp(at,vec2(-1.89,-1.48),12.3);
        light+=oil_lamp(at,vec2(-22.6,-4.803),18.6);
        light+=oil_lamp(at,vec2(-12.22,-5.93),18.6);
    }
    return min(1.074,light*.847)*(1.-smoothstep(2.8,6.16,p.y));
}
vec3 indigo(vec3 point,vec3 n,vec3 c,float pool){
    // Blue fill in shadow and a thin violet sky reflection on slate.
    float gray=dot(c,vec3(.216,.642,.142));
    float turn=.39+.446*clamp(n.y,0.,1.);
    vec3 ink=mix(c,vec3(gray),.091+.125*turn)*vec3(.871,.916,1.143);
    ink+=gray*vec3(.012,.051,.248)*turn;
    return mix(ink,c,clamp(pool*.882,.0,1.));
}
