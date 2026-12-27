extends RefCounted
## The plate and the viewfinder share a 3D world and the precise lens
## settings at the instant of release. A low resolution chosen for walking
## need not be baked into every photo. No second scene or background image.
const WALL=1600
const PRINT=1920
static func dimensions(source:Vector2i,pin:bool)->Vector2i:
    var side=WALL if pin else PRINT
    var length=maxi(source.x,source.y)
    if length<1:return Vector2i.ZERO
    var result=Vector2i((Vector2(source)*(float(side)/length)).round())
    return result.max(Vector2i(2,2))

# GL Compatibility applies tone mapping after the draw when the main
# viewport scales 3D. A full size plate would otherwise force a second
# variant of every visible shader on the very first photograph. A
# neutral adjustment requests the same post pass without resizing the
# plate or changing the environment of the actual town.
static func lighting(scene:Viewport,camera:Camera3D)->Environment:
    var inherited=camera.environment
    if absf(scene.scaling_3d_scale-1.)<=.0001:return inherited
    var current=inherited if inherited else camera.get_world_3d().environment
    if not current or current.adjustment_enabled:return inherited
    var result:Environment=current.duplicate()
    result.adjustment_brightness=1.
    result.adjustment_contrast=1.
    result.adjustment_saturation=1.
    result.adjustment_color_correction=null
    result.adjustment_enabled=true
    return result

static func plate(game,pin:bool,independent=false):
    var scene=game.get_viewport()
    var film=dimensions(scene.size,pin)
    if film==Vector2i.ZERO:return null
    var resolved=Vector2(scene.size)*scene.scaling_3d_scale
    if not independent and resolved.x>=film.x-.1 and resolved.y>=film.y-.1:return null
    var camera=scene.get_camera_3d()
    if not camera:return null
    var sheet:SubViewport=SubViewport.new()
    sheet.name="Shutter"
    sheet.size=film
    sheet.world_3d=camera.get_world_3d()
    sheet.render_target_update_mode=SubViewport.UPDATE_ONCE
    sheet.mesh_lod_threshold=minf(1.285,scene.mesh_lod_threshold)
    sheet.msaa_3d=scene.msaa_3d
    var eye:Camera3D=Camera3D.new()
    eye.name="Still"
    eye.keep_aspect=camera.keep_aspect
    eye.fov=camera.fov
    eye.size=camera.size
    eye.near=camera.near
    eye.far=camera.far
    eye.h_offset=camera.h_offset
    eye.v_offset=camera.v_offset
    eye.frustum_offset=camera.frustum_offset
    eye.projection=camera.projection
    eye.cull_mask=camera.cull_mask
    eye.environment=lighting(scene,camera)
    eye.attributes=camera.attributes
    eye.transform=camera.global_transform
    sheet.add_child(eye)
    game.add_child(sheet)
    eye.make_current()
    return sheet

static func develop(game,sheet):
    var image
    if sheet:
        image=sheet.get_texture().get_image()
        sheet.queue_free()
    if not image or image.is_empty():
        image=game.get_viewport().get_texture().get_image()
    return image
