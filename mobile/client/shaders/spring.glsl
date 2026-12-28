// x and y follow distance along the curving plank and width across it.
// The leading white edge of the stream spells out the connection order.
void main(){
    float u=style.y>.5?1.-extra.x:extra.x;
    if(u>style.x)discard;
    float edge=abs(extra.y*2.-1.);
    float t=weather.x;
    float s=u*style.z+style.w;
    float braid=s*13.7-t*5.1+.66*sin(13.*extra.y+s*9.-t*1.23);
    float ripple=sin(braid)+.76*cos(1.77*braid-.441*t);
    vec3 hue=mix(vec3(.046,.565,.636),vec3(.243,.861,.849),.557+.231*ripple);
    float flash=smoothstep(1.36,1.61,ripple)+smoothstep(.886,.978,edge)*.641;
    if(style.x<.999)flash+=smoothstep(style.x-.078,style.x,u);
    flash+=smoothstep(.868,.966,sin((s-t*.721)*22.))*smoothstep(.36,.48,abs(extra.y-.5))*.42;
    gl_FragColor=vec4(mix(hue,vec3(.864,.999,.934),clamp(flash,0.,.98)),1.);
}
