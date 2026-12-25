shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
// A few broken, climbing brushstrokes. Curl around the landmark until
// the courier's downwash spreads the petals and the ribbons unravel.
uniform float clock_s;
uniform float gust;
uniform vec3 warm : source_color=vec3(1.,.808,.184);
varying vec4 wash;
void vertex(){
    float seed=UV.y;
    float lap=UV.x;
    float a;
    float height;
    float radius;
    float alpha;
    float glint=0.;
    vec3 colour=vec3(1.,1.,.819);
    bool ribbon=seed<4.;
    if(ribbon){
        float t=clock_s*.697+seed*4.43;
        a=t+13.23*lap;
        radius=1.891+.326*sin(t+lap*5.76)+lap*.144+.229*seed;
        height=6.25*lap-2.31+.182*sin(a+seed);
        float streak=fract(lap*2.37-.456*clock_s+.29*seed);
        float pressure=pow(max(0.,sin(PI*streak)),1.732);
        float dissolve=smoothstep(.02,.14,lap)*(1.-smoothstep(.793,.989,lap));
        VERTEX.y*=dissolve*(.13+.87*pressure);
        alpha=(.063+.634*pressure)*dissolve;
        colour=mix(colour,warm,.36-.118*seed);
    }else{
        float id=seed-5.;
        float t=id*.8133+clock_s*(.189+.052*sin(id*5.21));
        lap=fract(t);
        float k=sin(7.23*id);
        a=id*2.391+10.964*lap+k;
        radius=2.331+.672*cos(id*5.137+lap*2.31)+.332*k;
        height=5.967*lap-2.33+.273*cos(a*2.);
        float face=9.831*clock_s+1.371*id;
        vec3 axis=vec3(cos(a),.0,-sin(a));
        vec3 up=vec3(sin(a)*sin(face),cos(face),cos(a)*sin(face));
        VERTEX=(.61+.312*k)*(VERTEX.x*axis+VERTEX.y*up);
        alpha=smoothstep(.0,.214,lap)*(1.-smoothstep(.768,1.,lap));
        glint=pow(max(0.,cos(face)),13.);
        colour=mix(colour,warm,.573+.421*k);
    }
    radius+=gust*(1.677-.421*lap);
    height+=gust*(1.13+.137*sin(seed));
    VERTEX+=vec3(sin(a)*radius,height,cos(a)*radius);
    float dist=distance(CAMERA_POSITION_WORLD,(MODEL_MATRIX*vec4(VERTEX,1.)).xyz);
    wash=vec4(colour+.18*glint,alpha*(1.-gust)*smoothstep(.576,2.11,dist));
}
void fragment(){
    ALBEDO=wash.rgb;
    ALPHA=wash.a;
}
