shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
// Small two-colour woodcuts on the actual pastry paper. Ink follows
// the original rectangular sheet all the way to the rim of the boat.
uniform vec3 ink : source_color = vec3(.96,.27,.16);
uniform vec3 shade : source_color = vec3(.45,.1,.1);
uniform vec3 trim : source_color = vec3(1.,.761,.243);
uniform int plate=0;
uniform float varnish=1.0;
varying vec3 normal_ws;
varying vec3 paper_down;
void vertex(){
    normal_ws=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    paper_down=normalize(MODEL_NORMAL_MATRIX*vec3(0.,-1.,0.));
}
float within(float d){
    float k=max(.0027, .62*fwidth(d));
    return 1.-smoothstep(-k,k,d);
}
float oval(vec2 p,vec2 a){
    vec2 q=p/a;
    return length(q)-1.;
}
float nib(vec2 p,vec2 a,vec2 b){
    vec2 w=b-a;
    return length(p-mix(a,b,clamp(dot(p-a,w)/dot(w,w),0.,1.)));
}
vec3 stamp(vec2 p,vec3 body,vec3 fill,vec3 detail) {
    vec2 a=vec2(abs(p.x),p.y);
    if(plate==0){
        // Mail-shop cat, with one pale cheek.
        float ear=max(max(.243-a.y,a.y-.831),max(a.x-.757+.137*a.y,.131+.596*(a.y-.281)-a.x));
        float m=min(ear, oval(p+vec2(0.,.077),vec2(.742,.647)));
        body=mix(body,fill,within(m));
        body=mix(body,detail,within(ear+.076));
        float eyes=within(oval(a-vec2(.332,.03),vec2(.071,.112)));
        float nose=within(max(abs(p.y+.119)-.048,a.x-.107-.679*(p.y+.118)));
        float grin=within(max(abs(length(a-vec2(.096,-.194))-.095)-.026,p.y+.18));
        float whisker=within(min(nib(a,vec2(.47,-.18),vec2(.89,-.104)),nib(a,vec2(.472,-.265),vec2(.86,-.321)))-.023);
        return mix(body,detail,max(max(eyes,nose),max(grin,whisker)));
    }else if(plate==1){
        // A little tern, looking out to sea.
        vec2 q=p;
        q.y+=.13;
        float wing=abs(q.x)*.459+.156*sin(3.57*abs(q.x));
        float w=max(abs(q.x)-.976,abs(q.y-wing)-(.248-.238*abs(q.x)));
        float head=oval(q-vec2(.11,.147),vec2(.24,.232));
        float bill=max(q.x-.589,abs(q.y-.14)-.081+.214*abs(q.x-.311));
        float tail=max(abs(q.y+.326)-.207,abs(abs(q.x)+.399*q.y)-.091);
        body=mix(body,fill,within(min(w,min(tail,head))));
        body=mix(body,detail,within(max(.29-q.x,bill)));
        body=mix(body,trim,within(oval(p-vec2(-.133,.597),vec2(.193))));
        return mix(body,detail,within(oval(p-vec2(.17,.092),vec2(.052,.065))));
    }else if(plate==2){
        float a0=atan(p.y,p.x);
        a0=abs(mod(a0+.62832,1.25664)-.62832);
        float f=length(p);
        vec2 petal=f*vec2(cos(a0),sin(a0));
        body=mix(body,fill,within(oval(petal-vec2(.495,0.),vec2(.397,.235))));
        body=mix(body,detail,within(oval(petal-vec2(.318,0.),vec2(.133,.041))));
        return mix(body,trim,within(f-.211));
    }
    float peel=oval(p+vec2(.0,.178),vec2(.722,.594));
    vec2 q=p-vec2(.235,.587);
    float leaf=oval(mat2(vec2(.93,-.36),vec2(.36,.93))*q,vec2(.358,.143));
    body=mix(body,fill,within(leaf));
    body=mix(body,trim,within(peel));
    float glint=oval(p-vec2(-.348,.094),vec2(.152,.068));
    float stem=nib(p,vec2(-.032,.336),vec2(.0,.711))-.044;
    body=mix(body,detail,within(stem));
    return mix(body,fill,within(glint));
}
float pulp(vec2 uv){
    vec3 h=fract(vec3(uv.xyx)*vec3(.1031,.11369,.13787));
    h+=dot(h,h.yzx+19.19);
    return fract((h.x+h.y)*h.z)-.5;
}
void fragment(){
    vec3 rice=vec3(1.,.965,.805);
    vec3 lining=vec3(1.,.914,.66);
    vec3 shadow=mix(shade,ink,.391);
    vec2 page=vec2(2.*UV.x-1.,(UV.y-.5)*2.725);
    vec2 q=vec2(abs(page.x),1.-abs(page.y));
    vec2 mark=vec2((q.x-.497)*sign(page.x),q.y+.182);
    vec3 tone=mix(ink,shadow,.26*clamp(1.-q.y,0.,1.));
    float band=.156+.014*sin(14.*q.x+.77);
    vec2 weave=mod((q+vec2(.019,.019))/.055,2.);
    float checkered=step(1.,weave.x)*.162+step(1.,weave.y)*.171;
    vec3 plaid=mix(tone,lining,checkered);
    float gilding=within(abs(q.y-band)-.016);
    vec2 diamond=abs(mod((q-.06),.223)-.1115);
    float specks=within(diamond.x+diamond.y-.029);
    tone=mix(tone,rice,.311*specks);
    tone=mix(tone,plaid,within(q.y-band));
    tone=mix(tone,trim,gilding);
    float rim=within(q.y+.018);
    vec3 wash=mix(ink,shade,.08+.23*clamp(q.x,.0,1.));
    float wave=abs(mark.y+.046*sin(16.*q.x));
    float whitecap=within(wave-.016)+.371*within(wave-.032);
    wash=mix(wash,lining,.69*min(1.,whitecap)*smoothstep(.141,.226,abs(mark.x)));
    wash=mix(wash,trim,within(abs(mark.y)-.164)*(1.-within(abs(mark.y)-.136)));
    wash=mix(wash,rice,within(abs(abs(mark.y)-.122)-.0045));
    vec3 badge=stamp(mark/.137,wash,rice,shade);
    float white=within(abs(q.x-.9)-.014);
    tone=mix(tone,badge,rim);
    tone=mix(tone,rice,.65*white);
    // A repeat at the heart of the sheet shows in the open boat.
    vec2 motif=vec2((q.x-.23)*sign(page.x),q.y-.645)/.195;
    tone=stamp(motif,tone,rice,shadow);
    float lines=min(abs(abs(page.x)-1.),abs(1.3625-abs(page.y)));
    float border=within(lines-.0111);
    tone=mix(tone,lining,border);
    float crease=min(q.x,min(abs(q.y),abs(abs(q.y)+q.x-1.)*.707));
    float bent=min(abs(abs(q.y)-q.x)*.707,crease);
    float tick=(1.-smoothstep(.001,.013,bent))*.136;
    vec3 n=normalize(normal_ws);
    vec3 l=normalize(vec3(-.34,.763,-.531));
    float rim_light=pow(abs(dot(n,normalize(l+vec3(.0,.649,.141)))),19.);
    float lum=.758+.225*abs(dot(n,l))+.045*abs(dot(n,paper_down));
    float grain=pulp(floor(UV*vec2(291.,398.)));
    float fleck=pulp(floor(UV*vec2(791.,179.)));
    float fibre=(grain*.071+fleck*.046)*.83;
    float fold=COLOR.r;
    ALBEDO=tone*(lum+fibre-tick)*fold+vec3(1.,.876,.637)*(.032+.061*rim_light)*varnish;
}
