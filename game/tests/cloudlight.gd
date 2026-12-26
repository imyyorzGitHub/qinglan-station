extends SceneTree
## Read the same moving projection from the shore, a spot 12 m up a
## sunbeam, and a point beyond both repeat edges of the weather field.
const DATA="res://assets/nature/cumulus.field"
const CODE="""shader_type canvas_item;
render_mode unshaded;
#include "res://shaders/trade_wind.gdshaderinc"
void fragment(){
    vec3 sun=normalize(vec3(-.694,.875,.55));
    vec3 p=vec3(UV.x-.5,.0,UV.y-.5)*108.;
    float shore=shade_in_breeze(p,sun);
    float ridge=shade_in_breeze(p+sun*12.,sun);
    float next=shade_in_breeze(p+vec3(-108.,.0,216.),sun);
    COLOR=vec4(vec3(shore,ridge,next)+.084,1.);
}
"""
var errors=0
func _initialize():call_deferred("run")
func run():
    if DisplayServer.get_name()=="headless":
        printerr("Needs the graphics driver")
        quit(2)
        return
    var data=FileAccess.get_file_as_bytes(DATA)
    var cover=Image.create_from_data(320,320,false,Image.FORMAT_R8,data)
    cover.generate_mipmaps()
    var sky=ImageTexture.create_from_image(cover)
    var port=SubViewport.new()
    port.size=Vector2i(320,320)
    port.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    root.add_child(port)
    var plate=ColorRect.new()
    plate.size=Vector2(port.size)
    var mat=ShaderMaterial.new()
    mat.shader=Shader.new()
    mat.shader.code=CODE
    plate.material=mat
    port.add_child(plate)
    RenderingServer.global_shader_parameter_set("cloud_bank",sky)
    for wind in [Vector2i.ZERO,Vector2i(-39,-28),Vector2i(319,319)]:
        RenderingServer.global_shader_parameter_set("trade_wind",Vector4(.5+wind.x/320.,.5+wind.y/320.,1.,.0))
        for i in 3:await process_frame
        await RenderingServer.frame_post_draw
        var image=port.get_texture().get_image()
        var worst=.0
        var misses=0
        var repeat=0
        var climb=0
        for z in 320:
            for x in 320:
                var target=data[posmod(z+wind.y,320)*320+posmod(x+wind.x,320)]
                var hue=image.get_pixel(x,z)
                var red=absf(hue.r*255.-target)
                var blue=absf(hue.b*255.-target)
                var green=absf(hue.g*255.-target)
                worst=maxf(worst,maxf(maxf(red,green),blue))
                if red>1.1:misses+=1
                if blue>1.1:repeat+=1
                if green>1.1:climb+=1
        print("Clouds ",wind," misses ",misses," slope ",climb," repeats ",repeat," peak ",worst)
        errors+=misses+climb+repeat
    print("LIGHT 921600 samples ",errors," misses")
    quit(1 if errors else 0)
