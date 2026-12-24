shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float heat : hint_range(0.,1.)=.1;
uniform float clock=0.;
uniform float wind=0.;
varying vec3 band;
varying vec3 roll;
void vertex(){
    // Each ribbon is a stack of concentric oval rings. The updraft
    // bends the centreline and briefly detaches the tip on a gust.
    float layer=UV2.y;
    float seed=UV2.x;
    float y=UV.y;
    float a=UV.x;
    float t=clock*(6.91+1.48*sin(seed*2.13));
    float x=VERTEX.x;
    float crown=clamp(1.-x*x*7.36,.0,1.);
    float bend=sin(t+seed*9.14-8.31*y);
    float phase=.5+.5*sin(t+seed*5.96);
    float pulse=cos(t*.682+seed*12.34);
    float w=.66+.54*heat+.173*wind;
    float height=.054+crown*.283+.051*cos(seed*27.);
    height*=w*(.81+.37*phase+.174*pulse)*(.98-.287*layer);
    float narrow=smoothstep(.06,.891,y-.075*pulse);
    float waist=.872+.246*phase+.16*cos(12.6*y+seed*6.13-t*1.28);
    float r=.071*(1.-y*y)*waist*(1.-.39*narrow);
    r*=.9+.173*crown+.18*wind-.086*layer;
    float drift=-.081*wind+.022*wind*sin(t*.48);
    float wave=.027+bend*.034+.016*pulse+drift;
    float curl=.024*sin(9.8*y+seed-t*.69);
    VERTEX.x+=cos(a)*r+(wave+curl)*y;
    VERTEX.y+=y*max(.047,height);
    VERTEX.z+=sin(a)*(.294*r)+.013*y*cos(t-9.*y+seed)+.019*layer;
    band=vec3(abs(cos(a)),y,layer);
    roll=vec3(w,seed,t);
}
void fragment(){
    float hot=roll.x;
    float seed=roll.y;
    float t=roll.z;
    float y=band.y;
    float a=band.x;
    float noise=.032*cos(y*17.+t+seed)+.037*sin(y*12.+seed*5.96-t);
    float p=.92-y+.133*band.z-.226*a+noise+.092*(hot-.96);
    vec3 amber=mix(vec3(1.,.227,.032),vec3(1.,.461,.024),smoothstep(-.124,.058,p));
    vec3 gold=mix(amber,vec3(1.,.782,.128),smoothstep(.181,.239,p));
    vec3 colour=mix(gold,vec3(1.,.949,.591),smoothstep(.449,.501,p));
    colour+=vec3(.0,.082,.243)*smoothstep(.71,.819,p);
    colour+=vec3(.039,.031,.0)*smoothstep(.69,.983,y);
    ALBEDO=colour;
}
