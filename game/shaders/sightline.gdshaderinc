// 0 staged, 1 free orbit, 1..2 when the camera had to pull up inside a
// solid wall. Use a single aperture for glass, shutters, shelves and stucco.
global uniform float follow_view;
bool blocks_hero(vec3 point,vec3 eye,vec2 pixel){
    vec3 axis=girl_position+vec3(0.,1.01,0.)-eye;
    vec3 v=point-eye;
    float depth=dot(v,axis)/max(.001,dot(axis,axis));
    float cut=clamp(follow_view-1.,.0,1.);
    bool raised=point.y>girl_position.y+.043 || eye.y<girl_position.y+.313;
    bool room=cut>.005 && depth<.768 && point.y>girl_position.y-.592;
    if(depth<.995 && (raised || room)){
        vec3 side=v-axis*depth;
        float reach=length(axis)*(1.-depth);
        float gap=length(side*vec3(1.,.79,1.))/clamp(depth,.538,1.);
        // Reveal the foreground from the centre out as the lens backs
        // into the room. Objects beside and behind the girl stay solid.
        float radius=.85+cut*mix(4.862,.117,smoothstep(.61,1.023,depth));
        radius+=.516*(1.-smoothstep(.0,.352,depth));
        float mask=smoothstep(radius,radius+.29+.36*cut,gap);
        float front=smoothstep(.106,.288,reach);
        if(front*(1.-mask)>screen_dither(pixel))return true;
    }
    return false;
}
