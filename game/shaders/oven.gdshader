shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float heat = .2;
uniform float roll = 0.;
float peak(float x, float center, float width) {
    float u=clamp(1.-abs(x-center)/width,0.,1.);
    return u*u*(2.-u);
}
void fragment(){
    float x=UV.x*2.-1.;
    float y=1.-UV.y;
    float wind=sin(roll*3.2+x*5.)*.093+cos(roll*8.3+x*5.8)*.026;
    float curl=x+wind*y*1.5+.041*sin(y*12.-roll*7.5+x*4.)*y;
    float f=.15+peak(curl,-.25+.03*cos(roll*4.),.42)*(.43+.17*sin(roll*6.7));
    f+=peak(curl,.59,.3)*(.34+.11*sin(roll*7.4));
    f+=peak(curl,.19,.3)*(.44+.22*cos(roll*6.85));
    f+=peak(curl,-.59,.21)*(.32+.13*sin(roll*6.9+.3));
    f*=.72+.76*heat;
    f+=.047*cos(y*19.-roll*14.+x*12.);
    float dist=f-y;
    float l=length(vec2(x*.71,y));
    float radiance=max(0.,1.-l);
    vec3 c=mix(vec3(.17,.067,.074),vec3(.96,.213,.029),radiance*(.78+.4*heat));
    c=mix(c,vec3(1.,.368,.068),smoothstep(-.012,.0,dist));
    c=mix(c,vec3(1.,.735,.099),smoothstep(.076,.089,dist-.12*y));
    c=mix(c,vec3(1.,.958,.62),smoothstep(.193,.223,dist-.38*y));
    for (int i=0; i<9; ++i){
        float n=float(i);
        float age=fract(roll*(.5+.42*fract(n*.77))+.371*n);
        float sx=sin(3.7*n)*.72+age*age*.18*sin(roll*4.+n*.64);
        float sy=.15+age*.81;
        float sparks=1.-smoothstep(.004,.017,length(vec2(x-sx,(y-sy)*.4)));
        c+=vec3(1.,.8,.27)*sparks*(1.-age*age);
    }
    float edge=(1.-smoothstep(.76,1.,abs(x)))*(1.-smoothstep(.788,1.,y));
    ALBEDO=mix(vec3(.14,.075,.084),c,edge);
    ALPHA=edge*1.0;
}
