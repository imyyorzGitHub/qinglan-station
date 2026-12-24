// Clear a path to the player through buildings and tall props.
global uniform float follow_view;
bool blocks_hero(vec3 point,vec3 eye,vec2 pixel){
    vec3 axis=girl_position+vec3(0.,1.01,0.)-eye;
    vec3 v=point-eye;
    float depth=dot(v,axis)/max(.001,dot(axis,axis));
    if(depth<.995 && (point.y>girl_position.y+.04 || eye.y<girl_position.y+.313)){
        vec3 side=v-axis*depth;
        float reach=length(axis)*(1.-depth);
        // Project the silhouette to this depth before revealing it. Keep
        // solid flooring below the player's feet, including the pier.
        float gap=length(side*vec3(1.,.79,1.))/clamp(depth,.538,1.);
        // A clear centre and a narrow stippled lip. A round oven
        // or a door has several shells, all of which need to yield.
        float mask=smoothstep(.826,1.128,gap);
        float front=smoothstep(.106,.288,reach);
        if(front*(1.-mask)>screen_dither(pixel))return true;
    }
    return false;
}
