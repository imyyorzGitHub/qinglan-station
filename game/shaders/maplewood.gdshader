shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
// A painted toy seen close to a station window. Everything from end
// grain to rubbed brass uses the same mesh with different varnishes.
uniform vec3 morning = vec3(1.);
uniform mat4 cabinet;
uniform vec4 toys[5];
uniform bool wall = false;
uniform bool shelf = false;
varying vec3 bench;
varying vec3 pigment;
varying float finish;
varying vec3 paper;
varying vec3 n;
varying vec3 sight;
void vertex() {
    pigment = max(vec3(.0),1.055*pow(max(vec3(.000001),COLOR.rgb),vec3(.416666667))-.055);
    finish = COLOR.a;
    paper = VERTEX*100.;
    bench = (cabinet * (MODEL_MATRIX * vec4(VERTEX,1.))).xyz*100.;
    n = normalize(MODELVIEW_NORMAL_MATRIX*NORMAL);
    sight = -(MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
    vec3 normal=normalize(n);
    if(!FRONT_FACING)normal=-normal;
    vec3 eye=normalize(sight);
    vec3 key=normalize(vec3(-.474,.847,.796));
    vec3 bisect=normalize(key+eye);
    float edge=max(.0,dot(eye,normal));
    float shine=max(.0,dot(normal,bisect));
    float diffuse=dot(normal,key);
    float lit=smoothstep(-.147,.281,diffuse)*.547+smoothstep(-.53,.906,diffuse)*.453;
    vec3 shade=mix(vec3(.699,.654,.73),vec3(1.022,.995,.952),lit);
    float high=smoothstep(.863,1.,shine);
    float rim=1.-smoothstep(.0,.322,edge);
    float a=sin(paper.x*1.1+paper.y*.816+paper.z);
    vec2 cell=vec2(paper.x*.77+paper.z*.466,paper.y*.48+paper.z*6.);
    float strip=sin(cell.y+.687*sin(cell.x+sin(.184*cell.x))+.117*a);
    float grain=strip*sin(2.071*cell.y+1.221*strip)*.036+sin(cell.y*5.+a)*.017;
    vec3 paint=pigment;
    float flash=.0;
    if(finish<.208){
        paint*=.994+.54*grain+.018*strip;
        flash=high*.054;
    }else if(finish<.395){
        flash=.044*high+.166*smoothstep(.978,.994,shine);
        paint+=.137*pow(1.-edge,4.);
    }else if(finish<.568){
        flash=.133*high+.247*smoothstep(.928,.98,shine);
        paint+=vec3(.12,.074,.03)*(1.-smoothstep(.0,.21,edge));
        paint+=.162*vec3(1.,.938,.724)*smoothstep(.971,.999,abs(dot(normal,normalize(vec3(-.791,.091,.697)))));
    }else if(finish<.741){
        paint*=1.+.44*grain;
        flash=high*.051;
    }else if(finish<.923){
        paint*=1.+.287*grain;
        flash=high*.029;
        shade=mix(shade,vec3(.99,.934,.869),.116);
    }else{
        flash=.078*high+.163*smoothstep(.966,.991,shine);
        paint+=.137*pow(1.-edge,4.);
    }
    vec3 coat=paint*shade+vec3(.019,.008,.018)+vec3(1.,.928,.786)*flash;
    coat+=rim*mix(vec3(-.039,-.053,-.059),vec3(.126,.092,.049),lit);
    if(wall || shelf){
        // Soft shadows of the five pegs. Each head rocks separately,
        // and a doll lifted for a swap no longer sits on its own shadow.
        float dark=.0;
        for(int j=0;j<5;j++){
            vec4 p=toys[j];
            if(wall) {
                vec2 q=bench.xy+vec2(-.54,.82)*clamp((p.z*100.-bench.z)*.42,.0,3.);
                vec2 delta=q-p.xy*100.;
                float head=length(delta-vec2(.0,6.66));
                float body=length((delta-vec2(.0,2.436))*vec2(1.17,.87));
                float ink=1.-smoothstep(1.977,3.909,min(head,body));
                dark=max(dark,ink*.207*p.w);
            }
            if(shelf){
                vec2 delta=bench.xz-p.xz*100.-vec2(.499,-.642);
                float under=1.-smoothstep(1.441,3.47,length(delta));
                float weight=1.-smoothstep(.006,.067,p.y-bench.y*.01);
                dark=max(dark,under*.401*p.w*weight*smoothstep(.413,.748,normal.y));
            }
        }
        if(wall){
            float rim_x=smoothstep(22.707,24.516,abs(bench.x));
            float rim_y=smoothstep(18.724,21.107,bench.y);
            dark=max(dark,.214*max(rim_x,rim_y));
            dark+=.19*(1.-smoothstep(5.132,10.176,bench.y));
            coat=mix(coat,vec3(.267,.533,.561),.139);
        }else{
            dark+=.191*(1.-smoothstep(.0,2.36,abs(bench.y-4.749)));
            if(bench.y<-.76){
                vec2 box = abs(bench.xz-vec2(.815,-.711))-vec2(25.211,6.917);
                float foot = length(abs(bench.xz)-vec2(24.49,6.021));
                dark+=.43*(1.-smoothstep(.0,3.,length(max(box,vec2(.0)))));
                dark+=.127*(1.-smoothstep(.0,1.585,foot));
            }
        }
        coat*=1.-dark*vec3(1.,.978,.671);
    }
    ALBEDO=coat*morning;
}
