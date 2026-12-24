shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/atmosphere.gdshaderinc"
uniform sampler2D grain:source_color, filter_linear_mipmap, repeat_enable;
uniform float supplied=1.;
uniform float upstream=0.;
uniform float distance_in=0.;
uniform float path_length=1.31;
uniform float pouring=0.;
uniform float age=0.;
uniform float cold_start=0.;
varying vec3 location;
varying vec2 course;
void vertex(){
    float run=mix(UV.y,1.-UV.y,upstream);
    float shore=mix(UV.x,1.-UV.x,upstream);
    float across=shore*2.-1.;
    float s=distance_in+run*path_length;
    float swell=.0043*cos(23.*s+across*4.-age*17.14)+.0048*sin(16.*s-age*8.12+across*2.);
    if(pouring>.5){
        VERTEX.z+=.0091*sin(across*22.+s*8.32-age*14.)*smoothstep(0.,.21,run);
        VERTEX.x+=.0132*sin(age*8.+run*8.4)*run;
    }else{
        VERTEX.y+=swell-.026*across*across+.018*smoothstep(.89,1.,across*across);
        VERTEX.y+=.018*(1.-smoothstep(.0,.11,abs(run-supplied)+step(1.,supplied)));
    }
    location=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    course=vec2(across,s);
}
void fragment(){
    float run=mix(UV.y,1.-UV.y,upstream);
    float across=course.x;
    float s=course.y;
    float t=age;
    vec2 f=vec2(.47*across,s-1.056*t);
    float bent=.069*sin(14.*s+t*1.43)+.065*sin(7.*s-t*1.269);
    float knot=texture(grain,f*vec2(.604,.479)+vec2(.487,.246)).g-.77;
    vec2 w=f+vec2(knot+bent,.016*sin(across*12.+s*9.-t*9.1));
    float fleck=texture(grain,w*vec2(.784,.127)-vec2(.041,.006)*t).r-.653;
    float daub=texture(grain,w.yx*vec2(1.07,1.56)-.06*t).g-.781;
    float swerve=sin(across*17.+3.7*sin(w.y*5.74)+t*1.46+fleck*18.);
    float edge=supplied-run+.019*(knot*4.+sin(8.*across+t*6.74));
    if(supplied<.999 && edge<0.)discard;
    vec3 deep=vec3(.024,.408,.428);
    vec3 aqua=vec3(.189,.812,.827);
    float bank=smoothstep(.54,.99,abs(across));
    vec3 col=mix(deep,aqua,clamp(.87+.128*swerve+.821*knot+1.199*fleck-.579*bank,0.,1.));
    col=mix(col,vec3(.521,.947,.871),.48*smoothstep(.033,.103,daub+knot*.66));
    float wave=smoothstep(.872,.989,swerve)*smoothstep(.063,.125,daub+fleck*.461);
    float seam=1.-smoothstep(.013,.058,abs(abs(across)-.89+.093*knot-.029*swerve));
    float curls=1.-smoothstep(.003,.018,abs(fract(1.85*w.y+.049*sin(across*4.47)+knot*.17)-.381));
    float streak=1.-smoothstep(.016,.161,abs(daub+fleck-.236));
    float new_edge=(1.-step(.999,supplied))*(1.-smoothstep(.004,.086,edge));
    float foam=.49*seam+.661*wave+.557*streak+.512*curls*smoothstep(-.077,.067,knot+daub)+.87*new_edge;
    if(pouring>.5){
        float rush=smoothstep(.1,.478,run);
        float white=smoothstep(.289,1.,run+1.204*fleck);
        col+=vec3(.26,.144,.12)*white;
        foam+=white*.326+.26*rush*smoothstep(-.01,.648,swerve);
    }else if(cold_start>.5) foam+=.582*(1.-smoothstep(.0,.184,run+fleck*.522));
    col=mix(col,vec3(.93,1.,.975),min(1.,foam));
    col*=mix(vec3(1.),sun_color(),.53);
    col*=mix(vec3(1.),vec3(.647,.741,.89),day_phase.z);
    ALBEDO=mix(col,mist_color(),mist(distance(location,CAMERA_POSITION_WORLD)));
}
