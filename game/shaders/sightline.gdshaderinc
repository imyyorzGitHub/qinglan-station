// 0 staged, 1 free orbit, 1..2 when the camera had to pull up inside a
// solid wall. Use a single aperture for glass, shutters, shelves and stucco.
global uniform float follow_view;
global uniform vec4 near_wall;
bool blocks_hero(vec3 point,vec3 eye,vec2 pixel){
    vec3 axis=girl_position+vec3(0.,1.01,0.)-eye;
    vec3 v=point-eye;
    float depth=dot(v,axis)/max(.001,dot(axis,axis));
    float cut=clamp(follow_view-1.,.0,1.);
    if(cut>.003 && point.y>girl_position.y-.39){
        vec2 offset=point.xz-near_wall.xy;
        float half_width=length(near_wall.zw);
        vec2 normal=near_wall.zw/max(.01,half_width);
        float across=abs(dot(offset,vec2(normal.y,-normal.x)));
        float along=dot(offset,normal);
        if(half_width>.01 && across<=half_width+.21 && abs(along)<.81 && dot(girl_position.xz-near_wall.xy,normal)>.19){
            if(smoothstep(.003,.24,cut)>screen_dither(pixel))return true;
        }
    }
    bool raised=point.y>girl_position.y+.043 || eye.y<girl_position.y+.313;
    bool room=cut>.005 && depth<.974 && point.y>girl_position.y-.592;
    if(depth<.995 && (raised || room)){
        vec3 side=v-axis*depth;
        float reach=length(axis)*(1.-depth);
        float gap=length(side*vec3(1.,.79,1.))/clamp(depth,.538,1.);
        // Reveal the foreground from the centre out as the lens backs
        // into the room. Objects beside and behind the girl stay solid.
        float radius=.85+cut*mix(4.862,.415,smoothstep(.72,1.102,depth));
        radius+=.516*(1.-smoothstep(.0,.352,depth));
        float mask=smoothstep(radius,radius+.29+.36*cut,gap);
        // A close bevel on a stall or the front step can run nearly
        // parallel to the lens. Keep its outer edge outside the shot
        // when we are already looking out from inside a solid wall.
        float front=smoothstep(mix(.106,-.133,cut),mix(.288,.038,cut),reach);
        if(front*(1.-mask)>screen_dither(pixel))return true;
    }
    return false;
}
