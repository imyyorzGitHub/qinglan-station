extends RefCounted
## On software drivers there is one painted skin per cottage. Relief pieces
## share the projection of the wall and lift away from it as the eye nears.
const SOURCE="res://assets/town/facades.field"
const FORMS=preload("res://assets/town/facades.glb")
const SHADER=preload("res://shaders/facade.gdshader")
var parts={}
var trim={}
var mat
var entries=[]
var prior=-1
var last=Vector3.INF
var enabled=true
static func pigment(path,width):
    var size=width*(width/2)*4
    var bytes=FileAccess.get_file_as_bytes(path).decompress(size,FileAccess.COMPRESSION_ZSTD)
    if bytes.size()!=size:return null
    var img=Image.create_from_data(width,width/2,false,Image.FORMAT_RGBA8,bytes)
    img.generate_mipmaps()
    var look=ShaderMaterial.new()
    look.shader=SHADER
    look.set_shader_parameter("masonry",ImageTexture.create_from_image(img))
    return look
func ready():
    mat=pigment(SOURCE,2048)
    if not mat:return
    var root=FORMS.instantiate()
    for child in root.find_children("*","MeshInstance3D",true,false):
        var target=trim if child.name.ends_with("_Trim") else parts
        target[String(child.name).get_slice("_",0)]=child.mesh
    root.free()
func attach(key,midpoint,far):
    if not (parts.has(key) and trim.has(key)): return
    var radius=13.42 if key=="Bakery" else (11.64 if key=="Mill" else 10.03)
    var sill=MeshInstance3D.new()
    sill.mesh=trim[key]
    sill.material_override=mat
    sill.lod_bias=18.4
    sill.visible=false
    sill.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    far.add_child(sill)
    entries.append([far,midpoint,radius,parts[key],far.mesh,far.material_override,sill])
    prior=-1
func update(eye:Vector3,soft:bool):
    var paint=soft and enabled
    if prior==int(paint) and (not paint or eye.distance_squared_to(last)<.072): return
    last=eye
    prior=int(paint)
    for rec in entries:
        var shell=rec[0]
        if (shell.mesh==rec[3])!=paint:
            shell.mesh=rec[3] if paint else rec[4]
            shell.material_override=mat if paint else rec[5]
            shell.lod_bias=29. if paint else 1.58
        var window=rec[6]
        var edge=rec[2]+(.97 if window.visible else -.48)
        window.visible=paint and eye.distance_squared_to(rec[1])<edge*edge
