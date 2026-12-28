#ifdef FACE
uniform vec4 glances;
uniform vec4 expression;
uniform float wink;
uniform float flour_dab;
uniform vec4 inflection;
uniform vec4 character;
uniform vec3 chestnut;
uniform vec3 brows;
#include ink
#endif
void main(){
    vec3 normal=normalize(n);
    vec3 toEye=normalize(eye-worldPoint);
    vec3 base=pigment.rgb;
    float kind=surface.x;
    float hole=clamp((1.-pigment.a)*1.04,.0,.95);
    float sun=dot(light,normal);
    float noon=smoothstep(-.065,.162,sun);
    float crest=smoothstep(.56,.84,sun);
    float edge=pow(clamp(1.-dot(normal,toEye),0.,1.),3.6);
    float backlight=pow(clamp(dot(normal,normalize(light+toEye)),0.,1.),26.);
    vec3 lit=base*mix(vec3(.767,.753,.811),vec3(1.016,1.005,.981)*(.958+.064*crest),noon);
    lit+=vec3(.174,.138,.088)*edge*noon;
    lit+=base*(.057*normal.y+.023);
    vec3 toHat=brim.xyz-worldPoint;
    float dart=toHat.y/light.y;
    float hatShade=brim.w*(1.-smoothstep(.246,.324,length(toHat.xz-light.xz*dart)))*smoothstep(.018,.061,toHat.y);
#ifdef FACE
    float halfshade=smoothstep(-.395,.313,sun);
    float blush=smoothstep(-.16,-.057,-abs(sun+.027));
    lit=mix(base*vec3(.942,.844,.861),base*vec3(1.016,1.005,.981),halfshade);
    lit+=vec3(.041,.007,.0)*blush+.023*base*crest;
    lit+=vec3(.118,.076,.05)*edge*noon;
    lit*=1.-hole*vec3(.201,.346,.333);
    lit+=vec3(.047,.019,.006)*hole;
    lit*=mix(vec3(1.),vec3(.978,.891,.868),hatShade);
    vec2 face_point=vec2((extra.x-.5)*32.,extra.y*40.+116.);
    vec4 stroke=expression_ink(face_point);
    lit=mix(lit,stroke.rgb*vec3(.994,.974,.967),stroke.a);
    base=mix(base,stroke.rgb,stroke.a);
#else
    if(abs(kind-5.)<.48){
        float band=abs(extra.y-.034*cos(extra.x*8.4)-1.349-.031*sin(49.*extra.x));
        float shine=(1.-smoothstep(.012,.046,band))*(.135+.74*backlight);
        lit+=vec3(.375,.206,.127)*shine+vec3(.216,.124,.084)*backlight;
        lit+=vec3(.075,.044,.037)*edge*noon;
        lit*=mix(vec3(1.),vec3(.898,.835,.87),hatShade);
    }else if(abs(kind-6.)<.48){
        float straw=smoothstep(.13,.29,base.r-base.b)*smoothstep(.48,.681,base.g);
        float fine=1.-smoothstep(1.51,3.12,surface.y);
        float r=length(toHat.xz),angle=atan(toHat.z,toHat.x+.00001);
        float rib=r*656.2-angle+.467*sin(angle*8.+r*6.);
        float weave=cos(rib)+.77*cos(89.*angle+1.78*sin(rib));
        lit+=vec3(.044,.037,.021)*weave*straw*fine;
        lit+=vec3(.079,.037,.011)*max(-normal.y,.0)*straw;
    }else if(abs(kind-16.)<.48){
        // A warm reflected light on palms, arms and under the chin keeps
        // adjacent skin tones continuous, away from the twill shader.
        float plane=smoothstep(-.35,.33,sun);
        lit=base*mix(vec3(.934,.821,.849),vec3(1.031,1.012,.987),plane);
        lit+=vec3(.051,.018,.007)*(.46+.54*plane)+vec3(.091,.067,.041)*edge*noon;
        lit*=mix(vec3(1.),vec3(.959,.875,.86),hatShade);
        hole*=.69;
    }else{
        lit+=vec3(.137,.122,.086)*backlight;
        lit*=mix(vec3(1.),vec3(.79,.779,.812),hatShade);
        vec2 grain=extra*vec2(229.,312.);
        lit+=.019*sin(grain.x)*cos(grain.y)*base*(1.-smoothstep(1.4,2.83,surface.y));
    }
    lit*=1.-vec3(.323,.357,.346)*hole;
    lit+=vec3(.051,.024,.009)*hole*clamp(1.-base.b,.0,.83);
#endif
    lit=mix(lit,lit*vec3(.863,.89,.959)+.01,shadowRate());
    gl_FragColor=vec4(day(lit,base,0.),1.);
}
