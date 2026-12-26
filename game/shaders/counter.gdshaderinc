// The camera may slide through the back of a shop. Use the same
// threshold on its wood, brass and glass, including the movable parts.
// Negative values leave ordinary props under their own sightline rules.
uniform float counter_cut=-1.;
bool behind_counter(vec2 pixel,float orthographic){
    return counter_cut>0. && orthographic<.5 && counter_cut>screen_dither(pixel);
}
