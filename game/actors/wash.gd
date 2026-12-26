extends RefCounted
## A plate records *this* scene when the sitter is ready. All the
## expensive washes happen just once. Only the small map of brush
## strokes changes while the player is touching the paper.
const PREPARE=preload("res://shaders/underpainting.gdshader")
const MIX=preload("res://shaders/seablue.gdshader")
const SIZE=Vector2i(1296,800)
const SMALL=Vector2i(972,600)
const RATIO=1.62
const MASK=Vector2i(324,200)
const TINTS=["ffffff","eda43b","d14327","b9383c","8c4562","955025","81622b","91ad45","228660","006298","324293","453965","41372e"]
const NAMES=["清水","藤黄","朱砂","茜红","紫菀","赭石","黄土","嫩绿","孔雀绿","湖蓝","群青","黛紫","焦茶","吸水布"]
const RAG=13
const RADII=[17,6,33]
const STEPS=23
var g
var res=SIZE
var stamp={}
var layers
var sheet
var drawing:ShaderMaterial
var mark:Image
var glaze:ImageTexture
var strokes=[]
var touched=false
var stroke_from=Vector2.INF
var stain_size=0
var paint=0
var filled=.0
var changed=false
var pressure=.0
var point=Vector2(-1.,-1.)
var count=0
var stage=1.
var assist=.0
var generation=0

func setup(game):
    g=game
    mark=Image.create_empty(MASK.x,MASK.y,false,Image.FORMAT_RGBA8)
func erase():
    generation+=1
    if is_instance_valid(sheet):
        sheet.get_child(0).material=null
        sheet.queue_free()
    layers=null
    sheet=null
    glaze=null
    drawing=null
    stage=1.
    count=0
    touched=false
    stroke_from=Vector2.INF
    pressure=.0
    filled=.0
    paint=0
    stain_size=0
    assist=.0
    changed=false
    strokes.clear()
    mark.fill(Color.TRANSPARENT)
    point=Vector2(-1.,-1.)

func blank(name_:String,dims:Vector2i):
    var view=SubViewport.new()
    view.size=dims
    view.name=name_
    view.disable_3d=true
    view.render_target_update_mode=SubViewport.UPDATE_DISABLED
    var rect=ColorRect.new()
    rect.size=Vector2(dims)
    rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
    view.add_child(rect)
    rect.material=ShaderMaterial.new()
    g.add_child(view)
    return view

func prepare(scene:Image):
    erase()
    var serial=generation
    res=SMALL if g.soft else SIZE
    if DisplayServer.get_name()=="headless":return true
    if not scene or scene.is_empty():return false
    scene.convert(Image.FORMAT_RGB8)
    scene.generate_mipmaps()
    var source=ImageTexture.create_from_image(scene)
    var block=blank("Washes",Vector2i(res.x,res.y*2))
    var mat=block.get_child(0).material
    mat.shader=PREPARE
    mat.set_shader_parameter("motif",source)
    mat.set_shader_parameter("scope",float(res.x)/SIZE.x)
    mat.set_shader_parameter("res",Vector2(res))
    block.render_target_update_mode=SubViewport.UPDATE_ONCE
    await RenderingServer.frame_post_draw
    var baked=block.get_texture().get_image()
    block.queue_free()
    if generation!=serial or not baked or baked.is_empty():return false
    layers=ImageTexture.create_from_image(baked)
    glaze=ImageTexture.create_from_image(mark)
    sheet=blank("CottonPaper",res)
    drawing=sheet.get_child(0).material
    drawing.shader=MIX
    drawing.set_shader_parameter("layers",layers)
    drawing.set_shader_parameter("water",glaze)
    drawing.set_shader_parameter("resolution",Vector2(res))
    stage=.0
    refresh()
    await RenderingServer.frame_post_draw
    return serial==generation

func refresh():
    if not sheet:return
    if changed:
        glaze.update(mark)
        changed=false
    drawing.set_shader_parameter("contact",point)
    drawing.set_shader_parameter("damp",pressure)
    drawing.set_shader_parameter("background",filled)
    drawing.set_shader_parameter("finish",assist)
    drawing.set_shader_parameter("line",stage)
    sheet.render_target_update_mode=SubViewport.UPDATE_ONCE

func recipe(k,r):
    var key=k*100+r
    if stamp.has(key):return stamp[key]
    var tile=Image.create_empty(2*r+1,2*r+1,false,Image.FORMAT_RGBA8)
    var colour=Color(TINTS[k]) if k<RAG else Color.WHITE
    for j in 2*r+1:
        for i in 2*r+1:
            var v=Vector2(i-r,j-r)
            var a=atan2(v.y,v.x)
            var t=Vector2(v.x+.186*v.y,v.y*1.128).length()/r
            var grain=.079*sin(14.812*i+35.833*j)*cos(7.272*i+1.974*j)
            var dry=.067*sin(a*5.3)+.023*cos(a*17.6)
            var force=clampf(1.-smoothstep(.118,1.,t+dry+grain),.0,1.)
            var ink=.487*pow(force,.773)
            tile.set_pixel(i,j,Color(colour,ink))
    stamp[key]=tile
    return tile

func snapshot():
    if strokes.size()>=STEPS:strokes.pop_front()
    strokes.append([mark.duplicate(),filled,count])

func down(p:Vector2):
    if not Rect2(Vector2.ZERO,Vector2.ONE).has_point(p):return
    if touched:up()
    touched=true
    snapshot()
    stroke_from=Vector2.INF
    count+=1
    brush(p,true)

func daub(coord:Vector2i):
    var r=RADII[stain_size]
    var tile=recipe(paint,r)
    var corner=coord-Vector2i(r,r)
    if paint==RAG:
        var lo=corner.max(Vector2i.ZERO)
        var hi=(corner+tile.get_size()).min(MASK)
        for j in range(lo.y,hi.y):
            for i in range(lo.x,hi.x):
                var alpha=tile.get_pixel(i-corner.x,j-corner.y).a
                if alpha<=.001:continue
                var c=mark.get_pixel(i,j)
                mark.set_pixel(i,j,Color(c,c.a*(1.-alpha*1.96)))
    else:mark.blend_rect(tile,Rect2i(Vector2i.ZERO,tile.get_size()),corner)
    changed=true

func brush(p:Vector2,first=false):
    if not touched:return
    var coords=Vector2(MASK)*p.clamp(Vector2.ZERO,Vector2.ONE)
    point=p
    var r=RADII[stain_size]
    if first or not stroke_from.is_finite():
        daub(Vector2i(coords))
        stroke_from=coords
    var d=stroke_from.distance_to(coords)
    var stride=r*.26
    var n=floori(d/stride)
    var dir=stroke_from.direction_to(coords)
    for i in range(1,n+1):daub(Vector2i(stroke_from+dir*i*stride))
    stroke_from+=dir*n*stride
    pressure=1.

func up():
    touched=false
    stroke_from=Vector2.INF

func back():
    up()
    if strokes.is_empty():return false
    var old=strokes.pop_back()
    mark=old[0]
    filled=old[1]
    count=old[2]
    pressure=.0
    changed=true
    refresh()
    return true

func automatic():
    up()
    if filled>.99:return false
    snapshot()
    pressure=.0
    return true

func settle():
    filled=1.
    assist=.0
    refresh()
func tick(dt):
    if pressure>.0 or changed:
        pressure=move_toward(pressure,.0,dt*3.91)
        refresh()

func photograph():
    if not is_instance_valid(sheet):return null
    return sheet.get_texture().get_image()

# Compose the view inside a matching inset in the live screen.
static func plate(game,frame_fov):
    var here=game.get_viewport()
    var lens=game.lens.cam
    var view=SubViewport.new()
    view.name="Sketch"
    view.size=SMALL if game.soft else SIZE
    view.world_3d=lens.get_world_3d()
    view.render_target_update_mode=SubViewport.UPDATE_ONCE
    view.mesh_lod_threshold=minf(1.074,here.mesh_lod_threshold)
    view.msaa_3d=here.msaa_3d
    var camera=Camera3D.new()
    camera.keep_aspect=Camera3D.KEEP_HEIGHT
    camera.fov=frame_fov
    camera.environment=game.Exposure.lighting(here,lens)
    camera.attributes=lens.attributes
    camera.near=lens.near
    camera.far=lens.far
    camera.transform=lens.global_transform
    camera.cull_mask=lens.cull_mask
    view.add_child(camera)
    game.add_child(view)
    camera.make_current()
    return view
