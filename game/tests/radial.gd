extends SceneTree
## Render the actual foliage cutaway in plan view. No local copy of the
## falloff function. The player stands at (0, 4) looking away from the
## camera. The left and right banks as well as the entire other half
## of the world must survive. Use a graphics driver, e.g. under Xvfb.
const CODE="""shader_type canvas_item;
render_mode unshaded;
#include "res://shaders/atmosphere.gdshaderinc"
void fragment() {
    vec2 xz=(UV-vec2(.5))*vec2(24.,64.);
    float amount=open_view(vec3(xz.x,0.,xz.y),vec3(0.));
    float lamp=lamppost_view(vec3(xz.x,-2.14,xz.y),vec3(0.));
    float high=lamppost_view(vec3(xz.x,3.11,xz.y),vec3(0.));
    COLOR=vec4(amount,lamp,high,1.);
}
"""
var failed=0
var checked=[0,0,0,0,0,0]
func _initialize():
    call_deferred("run")

func expect(on,i,x,z,value):
    checked[i]+=1
    if (on and value<.97) or (not on and value>.03):
        if failed<4:printerr("FAIL at ",x," ",z," expected ",on," got ",value)
        failed+=1

func run():
    if DisplayServer.get_name()=="headless":
        printerr("Needs the rendering driver")
        quit(2)
        return
    var port=SubViewport.new()
    port.size=Vector2i(120,320)
    port.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    root.add_child(port)
    var sheet=ColorRect.new()
    sheet.size=Vector2(port.size)
    var mat=ShaderMaterial.new()
    mat.shader=Shader.new()
    mat.shader.code=CODE
    sheet.material=mat
    port.add_child(sheet)
    RenderingServer.global_shader_parameter_set("girl_position",Vector3(.0,-1.,4.))
    for key in ["golden_pair_a","golden_pair_b","clear_stage"]:
        RenderingServer.global_shader_parameter_set(key,Vector4.ZERO)
    for _i in 3:await process_frame
    await RenderingServer.frame_post_draw
    var capture=port.get_texture().get_image()
    for j in capture.get_height():
        var z=(j+.5)*.2-32.
        for i in capture.get_width():
            var x=(i+.5)*.2-12.
            var pixel=capture.get_pixel(i,j)
            var value=pixel.r
            if pixel.r<.03 or pixel.r>.97:expect(pixel.r>.5,4,x,z,pixel.g)
            expect(true,5,x,z,pixel.b)
            if z<.0 and Vector2(x,z).length()>2.32:expect(true,0,x,z,value)
            elif z>4.17:expect(true,1,x,z,value)
            elif absf(x)>2.41:expect(true,2,x,z,value)
            elif absf(x)<.62 and z>.0 and z<3.4:expect(false,3,x,z,value)
    print("RADIAL ",checked," checks ",failed," failures")
    quit(1 if failed else 0)
