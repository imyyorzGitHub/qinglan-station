float bend(float d,float phase){
    float f=smoothstep(0.69,6.43,d);
    return f*(sin(phase-d*.415)*1.083+.114*sin(phase*2.-d*.574));
}
float flex(inout vec3 p,vec4 wave){
        float phi=wave.x;
        float energy=wave.y;
        float d=-p.z;
        float swing=bend(d,phi);
        float slope=(bend(d+.028,phi)-bend(d-.028,phi))*17.85714;
        float pitch=atan(slope*energy);
        p.yz=vec2(cos(pitch)*p.y+energy*swing,sin(pitch)*p.y-d);
        float k=smoothstep(1.1,5.55,d);
        p.x+=k*k*wave.z*.661+.101*k*sin(phi*.526-1.716);
        return pitch;
}
