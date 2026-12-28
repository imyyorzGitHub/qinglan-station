precision highp float;
uniform vec3 eye;
uniform vec4 style;
uniform sampler2D brush;
varying vec3 inkPos;
varying vec3 normal;
varying vec3 world;
varying vec3 paper;
varying vec4 enamel;
void main(){
    vec3 n=normalize(normal);
    vec3 v=normalize(eye-world);
    if(dot(n,v)<0.)n=-n;
    vec3 light=normalize(vec3(-.424,.813,.388));
    float k=dot(n,light);
    float diff=.61+.167*smoothstep(-.352,-.197,k)+.22*smoothstep(-.227,.948,k);
    float edge=clamp(1.-abs(dot(n,v)),0.,1.);
    float high=smoothstep(-1.81,1.377,inkPos.y);
    vec3 tint=mix(vec3(1.,.69,.57),vec3(.683,.848,1.074),high);
    vec3 col=paper*mix(vec3(.954,.953,.938),tint,style.z*.82)*diff;
    float warm=smoothstep(.0,.61,paper.r-paper.b);
    if(enamel.w>.5){
        vec2 uv=vec2(inkPos.z-.37*inkPos.y,.61*inkPos.y+inkPos.x*.511);
        vec3 ink=texture2D(brush,uv*.346).rgb;
        float grain=clamp(.232*(ink.r-.5)+.12*(texture2D(brush,uv*1.153+vec2(.34,.184)).b-.46),-.139,.103);
        col=mix(col,paper,.182)+style.y*(.06+.17*warm)*paper*vec3(1.07,.921,.831);
        col+=(vec3(.033,.056,.094)*edge*edge+vec3(.043,.083,.094)*warm)*high;
        col*=1.02+grain;
    }
    float shine=dot(normalize(v+light),n);
    col+=enamel.y*smoothstep(.938,.997,shine)*vec3(.561,.354,.181)*(.31+.635*warm);
    if(abs(enamel.x-9.)<.5){
        float gap=distance(vec3(abs(inkPos.x),inkPos.yz),vec3(.91,3.05,2.86));
        col+=vec3(.343,.191,.061)*(1.-smoothstep(.147,1.661,gap));
    }
    if(abs(enamel.x-3.)<.5)col=mix(col,paper,.714);
    col+=enamel.z*style.y*(abs(enamel.x-4.)<.5?vec3(.91,.666,.228):paper);
    col+=pow(edge,3.73)*vec3(.131,.176,.208)*(.32+.49*style.z);
    gl_FragColor=vec4(min(col*(.636+.364*style.y),vec3(1.)),1.);
}
