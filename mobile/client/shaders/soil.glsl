uniform sampler2D sand;
void main(){
    vec2 p=worldPoint.xz;
    vec4 a=texture2D(brush,p*.106);
    vec4 b=texture2D(sand,p*.151);
    float lane=min(abs(p.y-1.12)-1.6,abs(p.x+1.05+.22*sin(p.y)) -1.18);
    lane=min(lane,length((p-vec2(-1.97,.46))*vec2(.61,1.)) -3.06);
    float era=lane+.47*a.g+.16*sin(p.x*3.17+p.y*.611);
    float sod=smoothstep(-.47,.198,era);
    vec3 road=mix(b.rgb,vec3(.953,.768,.525),.28);
    vec3 grass=a.rgb*vec3(.892,1.047,.864);
    vec3 base=mix(road,grass,sod);
    float f=shadowRate();
    vec3 lit=base*(.958+.127*dapple(worldPoint))*mix(vec3(1.),vec3(.746,.775,.939),f);
    gl_FragColor=vec4(day(lit,base,0.),1.);
}
