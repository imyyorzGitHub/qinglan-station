extends RefCounted

const COLOR_SHADER=preload("res://shaders/figure.gdshader")
const EDGE_SHADER=preload("res://shaders/outline.gdshader")
static var paints={}
static var sun_volume:ImageTexture
static func sky_tint():
    if not sun_volume:
        var raw=FileAccess.get_file_as_bytes("res://assets/nature/sunlight.field")
        var samples=raw.decompress(1536*960*3,FileAccess.COMPRESSION_ZSTD)
        sun_volume=ImageTexture.create_from_image(Image.create_from_data(1536,960,false,Image.FORMAT_RGB8,samples))
    return sun_volume
static func paint_figure(root:Node3D,outlines=true,small_lod=false):
    for part in root.find_children("*","MeshInstance3D",true,false):
        var key=String(part.name)
        if key=="Shadow":
            part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
            part.extra_cull_margin=1.
            continue
        var kind={"Portrait":1,"Ink":2,"Accents":2,"Hair":3,"Findings":4,"Bonnet":5}.get(key,0)
        part.lod_bias=(.931 if key in ["Ink","Portrait","Accents"] else .512) if small_lod else 1.
        var line=outlines and key in ["Portrait","Hair","Bonnet","Costume"]
        var id=key+str(int(line))
        if not paints.has(id):
            var mat=ShaderMaterial.new()
            mat.shader=COLOR_SHADER
            mat.set_shader_parameter("fabric",kind)
            mat.set_shader_parameter("sun_volume",sky_tint())
            if line:
                var ink=ShaderMaterial.new()
                ink.shader=EDGE_SHADER
                ink.set_shader_parameter("width",.93 if key=="Hair" else .82)
                ink.set_shader_parameter("color",Vector3(.26,.125,.105) if key=="Portrait" else Vector3(.172,.106,.11))
                mat.next_pass=ink
            paints[id]=mat
        part.material_override=paints[id]
        part.extra_cull_margin=1.
        part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
static func light(direction:Vector3,evening:float,night:float):
    for mat in paints.values():
        mat.set_shader_parameter("light_dir",direction)
        mat.set_shader_parameter("evening",evening)
        mat.set_shader_parameter("night",night)

