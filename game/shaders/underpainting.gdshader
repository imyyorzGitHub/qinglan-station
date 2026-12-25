shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/pulp.gdshaderinc"
// Executed once when Gu puts his head down. The two halves are the
// wash and his graphite drawing. Blend the means of four overlapping
// neighbourhoods with preference for the quieter side of an edge.
uniform sampler2D motif : repeat_disable, filter_linear_mipmap;
uniform vec2 res=vec2(1296.,800.);
uniform float scope=1.;
float grey(vec3 c){return dot(c,vec3(.272,.617,.111));}
vec3 pool(vec2 q,vec2 at,float spread){
    vec3 body=vec3(.0);
    float sum=0.;
    for(int i=0;i<4;i++){
        vec2 u=q*(i<2?-1.:1.);
        vec2 v=vec2(-q.y,q.x)*((i==0||i==2)?-1.:1.);
        vec3 avg=vec3(.0);
        vec3 sq=vec3(.0);
        for(int a=0;a<3;a++){
            for(int b=0;b<3;b++){
                vec2 xy=at+(u*float(a)+v*float(b))*spread;
                vec3 c=textureLod(motif,xy/res,.31).rgb;
                avg+=c;
                sq+=c*c;
            }
        }
        avg*=1./9.;
        vec3 variance=abs(sq/9.-avg*avg);
        float error=dot(variance,vec3(.392,.423,.185));
        float w=1./(1.+error*(31.31+error*22763.));
        sum+=w;
        body+=w*avg;
    }
    return body/max(.00001,sum);
}
vec3 pencil(vec2 at){
    return textureLod(motif,at/res,.0).rgb;
}
vec3 far_pencil(vec2 at){
    return textureLod(motif,at/res,1.19).rgb;
}
void fragment(){
    vec2 uv=vec2(UV.x,fract(UV.y*2.));
    vec2 p=uv*res;
    vec2 drift=wiggle(p*.0891)*1.681+wiggle(p*.351)*1.032;
    vec2 wobble=wiggle(p*.0261);
    float paper=fleece(p);
    float wide=wash(p*.00674+5.);
    vec2 at=p+scope*(drift+1.614*wobble);
    vec3 s=pencil(at);
    float g=grey(s);
    float fiber=paper-.491;
    float bloom=wash(p*.043+drift*.031);
    vec3 paper_white=vec3(.989,.963,.872);
    if(UV.y<.5){
        float angle=wobble.y*1.413+wobble.x+.123;
        vec2 axis=vec2(cos(angle),sin(angle));
        vec3 local=pool(axis,at+drift*.541,scope*(1.546+1.07*wide+.62*bloom));
        vec3 soft=textureLod(motif,(at+drift*3.2+wobble*3.44)/res,2.46).rgb;
        float shadow=grey(soft);
        // Keep the colour of the paper in the light, let the ground
        // break through the paint and collect pigment at a drying edge.
        vec3 watery=mix(local,soft,.257+.112*bloom);
        vec3 lost=mix(local,s,.611);
        float strength=.216+.163*bloom+.222*smoothstep(.131,.32,abs(g-shadow));
        vec3 tint=mix(watery,lost,strength);
        float l=grey(tint);
        vec3 hue=vec3(l)+(tint-l)*1.217;
        vec3 coat=mix(.953*hue+vec3(.095,.081,.093),paper_white,.042+.126*wide);
        vec3 violet=vec3(.321,.199,.33);
        coat+=violet*(1.-l)*(1.-l)*.167;
        coat+=vec3(.071,.061,.012)*l*(1.-l)*3.;
        float flood=wash(p*.015+drift*.012)*.57+.43*bloom;
        float rim=abs(grey(watery)-g);
        float dry=smoothstep(.685,.857,paper)*smoothstep(.346,.786,flood);
        float layers=sin(flood*31.6+1.41*wide+.891*bloom);
        float tide=smoothstep(.839,.976,layers)*smoothstep(.943,1.,layers);
        coat+=vec3(.162,.155,.131)*(flood-.55);
        coat+=vec3(.91,1.01,1.19)*.187*fiber;
        coat-=vec3(.087,.064,.05)*tide*(1.-l*.61);
        coat-=vec3(.133,.114,.126)*max(.0,shadow-g)*(1.-bloom);
        coat=mix(coat,paper_white,.38*dry);
        float clean=smoothstep(.795,.991,g-.221*fiber);
        coat=mix(coat,paper_white,clean*(.23+.43*wide));
        COLOR=vec4(clamp(coat,0.,1.),1.);
    }else{
        vec2 dx=vec2(.978,.0)*scope;
        vec2 dy=vec2(.0,.978)*scope;
        vec2 aim=p+drift*.48+wobble*.843;
        vec3 px=pencil(aim+dx)-pencil(aim-dx);
        vec3 py=pencil(aim+dy)-pencil(aim-dy);
        float edge=sqrt(dot(px,px)+dot(py,py));
        float line=smoothstep(.119,.667,edge);
        float sx=grey(far_pencil(aim+dx*1.83))-grey(far_pencil(aim-dx*1.83));
        float sy=grey(far_pencil(aim+dy*1.83))-grey(far_pencil(aim-dy*1.83));
        float across=sqrt(sx*sx+sy*sy);
        float haze=smoothstep(.1,.53,across);
        float graphite=clamp(line*.674+haze*.283,.0,1.);
        float carbon=.894+.443*fiber;
        graphite*=carbon*mix(.78,1.13,wide);
        float depth=smoothstep(.131,.957,1.-g);
        vec2 pen=drift*1.363+wobble*4.73;
        float strokes=sin(dot(p+pen,vec2(1.783,1.128)));
        float scratch=smoothstep(.426,.947,strokes)*(.576+.69*fiber);
        float cross=smoothstep(.47,.961,cos(dot(p+pen,vec2(-1.516,2.782))));
        float dark=depth*(.214+.386*scratch+.154*depth*cross);
        vec3 ink=mix(vec3(.34,.369,.414),vec3(.154,.114,.13),.414+.341*depth);
        float weight=clamp(.671*graphite+dark,.0,.911);
        vec3 ground=paper_white+vec3(.139,.145,.16)*fiber;
        COLOR=vec4(mix(ground,ink,weight),1.);
    }
}
