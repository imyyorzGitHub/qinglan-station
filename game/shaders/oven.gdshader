shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float heat=.2;
uniform float roll=.0;
uniform float wind=.0;
void fragment(){
    float x=UV.x*2.-1.;
    float y=1.-UV.y;
    float t=roll*4.;
    float flicker=sin(roll*6.89)*.047+.037*cos(t*1.176+x*9.);
    float lengthwise=length(vec2(x*.71,y*(1.316-.431*heat)));
    float edge=(1.-smoothstep(.79,.99,abs(x)))*(1.-smoothstep(.861,1.,y));
    float halo=clamp(1.17-lengthwise+.1*wind+flicker,.0,1.);
    vec3 light=mix(vec3(.158,.051,.079),vec3(.902,.17,.018),halo);
    light=mix(light,vec3(1.,.477,.041),smoothstep(.76,.984,halo));
    float specks=.0;
    for (int i=0; i<14; ++i){
        float n=float(i);
        float age=fract(roll*(.5+.47*fract(n*.77))+.371*n);
        float sx=sin(3.7*n)*.69+age*age*(.156*sin(t+n*.64)-.184*wind);
        float sy=.121+age*.844;
        float sparks=1.-smoothstep(.004,.016,length(vec2(x-sx,(y-sy)*(.513-.243*wind))));
        specks+=sparks*(1.-age*age);
    }
    ALBEDO=light+vec3(1.,.8,.27)*specks;
    ALPHA=edge*clamp(.446+.39*heat+.34*halo+specks,.0,1.);
}
