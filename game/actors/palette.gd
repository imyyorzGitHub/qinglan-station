extends RefCounted

const COLOR_SHADER=preload("res://shaders/figure.gdshader")
const EDGE_SHADER=preload("res://shaders/outline.gdshader")
const PORTRAIT=preload("res://shaders/portrait.gdshader")
const PEOPLE={
    "man":[1.,1.,1.,"79422b","3b211e"],
    "lin":[.634,.7,1.19,"794b39","744939"],
    "tao":[.677,.0,1.912,"583228","3b2524"],
    "lan":[.867,.94,.927,"694744","281823"],
    "su":[.943,1.,.916,"609280","64302c"],
    "pu":[1.072,.0,.994,"763928","421f1a"],
    "zhu":[1.048,1.,1.04,"754128","35222b"],
    "gu":[.727,.0,1.121,"47566a","171925"]
}
static func pigment(hex:String):
    var c=Color(hex)
    return Vector3(c.r,c.g,c.b)
static var portraits=[]
static var paints={}
static var sun_volume:ImageTexture
static func sky_tint():
    if not sun_volume:
        var raw=FileAccess.get_file_as_bytes("res://assets/nature/sunlight.field")
        var samples=raw.decompress(1536*960*3,FileAccess.COMPRESSION_ZSTD)
        sun_volume=ImageTexture.create_from_image(Image.create_from_data(1536,960,false,Image.FORMAT_RGB8,samples))
    return sun_volume
static func paint_figure(root:Node3D,outlines=true,small_lod=false,outfit=""):
    var face
    var moving=not outfit.is_empty()
    for part in root.find_children("*","MeshInstance3D",true,false):
        # The rig may have picked up flowers, brushes or a live sheet
        # of paper since dressing. Only recolour the imported costume.
        if moving and part.owner!=root:continue
        var key=String(part.name)
        if key=="Ink" and moving:
            # The posed reference ink is kept with the Blender rig. In
            # motion the animated strokes live directly on the skin.
            part.hide()
            continue
        if key=="Shadow":
            part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
            part.extra_cull_margin=1.
            continue
        var kind={"Portrait":1,"Ink":2,"Accents":2,"Features":2,"Hair":3,"Findings":4,"Bonnet":5}.get(key,0)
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
        if key=="Portrait" and moving:
            var feature=PEOPLE.get(outfit,PEOPLE.man)
            face=ShaderMaterial.new()
            face.shader=PORTRAIT
            face.set_shader_parameter("fabric",1)
            face.set_shader_parameter("sun_volume",sky_tint())
            face.set_shader_parameter("chestnut",pigment(feature[3]))
            face.set_shader_parameter("brows",pigment(feature[4]))
            face.set_shader_parameter("character",Vector4(feature[0],feature[1],feature[2],.0))
            face.next_pass=paints[id].next_pass
            part.material_override=face
            portraits.append(weakref(face))
        else:part.material_override=paints[id]
        part.extra_cull_margin=1.
        part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return face
static func light(direction:Vector3,evening:float,night:float):
    var materials=paints.values()
    for i in range(portraits.size()-1,-1,-1):
        var face=portraits[i].get_ref()
        if face:materials.append(face)
        else:portraits.remove_at(i)
    for mat in materials:
        mat.set_shader_parameter("light_dir",direction)
        mat.set_shader_parameter("evening",evening)
        mat.set_shader_parameter("night",night)

