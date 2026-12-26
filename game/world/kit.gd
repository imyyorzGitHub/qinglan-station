extends RefCounted
## Shared mesh and material library assembled from the Blender workshops.
const HEADLAND=preload("res://assets/textures/headland.png")
const AZURITE=preload("res://assets/textures/azurite.png")
const COPSE=preload("res://assets/textures/copse.png")
const WOODS=preload("res://shaders/grove.gdshader")
const CANOPY=preload("res://shaders/canopy.gdshader")
const GREEN=preload("res://assets/textures/canopy.png")
const SURFACE=preload("res://shaders/plaster.gdshader")
const A=preload("res://assets/textures/ochre.png")
const B=preload("res://assets/textures/meadow.png")
const KINDS={"Glass":1,"Cloth":2,"Leaves":3,"Glow":4,"Far":5,"Brass":6,"Bark":7,"Standard":7,"Crown":7,"Streamer":8,"Held":9,"Worktop":10,"Path":11,"Windscreen":12,"Lamp":13,"Mountain":14,"Feather":15,"Lotus":16,"Rush":17,"Pantry":18,"Rainwear":19,"Orchard":20,"Blush":21,"Wicker":22,"Joinery":23,"StandingSack":24,"Pennon":25,"Turned":26}
const FIRED={"Hearth":0,"HearthBrass":6,"HearthGlow":4}
var oven_mask=.0
func shade_oven(amount):
    oven_mask=amount
    for key in FIRED:
        if key in materials:materials[key].set_shader_parameter("hearth_mask",amount)
func finish_surface(mat,key):
    mat.set_shader_parameter("kind",FIRED.get(key,KINDS.get(key,0)))
    if key in ["Standard","Lamp"]:mat.set_shader_parameter("street_lamp",true)
    if key in FIRED:mat.set_shader_parameter("hearth_mask",oven_mask)

var parts={}
var scenery={}
var large_models=[]
var miniatures=[]
var enamel:ShaderMaterial
var roofs=preload("res://world/architecture.gd").new()
var distant_land=[]
var jetty_skin:MeshInstance3D
var tiny_hills=false
var forest=preload("res://world/woodland.gd").new()
func level_for_islands(level:int):
    var low=level==0
    if low==tiny_hills: return
    tiny_hills=low
    for rec in distant_land: rec[0].mesh=rec[2] if low else rec[1]
func landscape(scene:PackedScene):
    if software: roofs.ready()
    var root=scene.instantiate()
    for piece in root.find_children("*","MeshInstance3D",true,false):
        scenery[String(piece.name).get_slice("_",0)]=piece.mesh
    root.free()
func distance_models(camera:Vector3,level:int):
    level_for_islands(level)
    roofs.update(camera,using_soft)
    if jetty_skin:
        var edge=18.6 if jetty_skin.mesh==scenery["Breakwater"] else 21.7
        var distant=level==0 and camera.distance_squared_to(jetty_skin.global_position)>edge*edge
        var skin=scenery["Breakwater"] if distant else scenery["Jetty"]
        if jetty_skin.mesh!=skin: jetty_skin.mesh=skin
    if forest.records: forest.update(camera,0 if using_soft else level+1)
    for display in miniatures:display.update(camera,using_soft,level)
    for rec in large_models:
        var dist=camera.distance_squared_to(rec[0])
        var edge=rec[4] if using_soft else rec[3][level]
        var range_end=edge+(-1.52 if rec[1].visible else 1.07)
        var use_b=edge==0. or dist>range_end*range_end
        if rec[1].visible==use_b: continue
        rec[1].visible=use_b
        for node in rec[2]: node.visible=not use_b
var horizon:ImageTexture
var materials={}
var detail=2
var software=false
var using_soft=false
const SOFT_SURFACE=preload("res://shaders/soft_plaster.gdshader")
func lighting(soft):
    if using_soft==soft: return
    using_soft=soft
    for key in materials:
        if key in ["Picnic","Canopy","Woods","Pastry","Marmalade","Imari","Travelbox","Velvet","Far","Mountain"]: continue
        var mat=materials[key]
        mat.shader=SOFT_SURFACE if soft else SURFACE
        mat.set_shader_parameter("horizon",horizon)
        mat.set_shader_parameter("texture_a",A)
        mat.set_shader_parameter("texture_b",B)
        finish_surface(mat,key)
var counts={}
# Core village pieces are ready at startup. Rooms and outings arrive
# by resource path, so they need no scene tree until the first visit.
func read(source):
    var scene:PackedScene=load(source) if source is String else source
    var root=scene.instantiate()
    for item in root.find_children("*","MeshInstance3D",true,false):
        var name=String(item.name)
        var key=name.get_slice("_",0)
        var surface=name.get_slice("_",1)
        if key.begins_with("Shoal") and key.ends_with("Mini"):
            scenery[key.trim_suffix("Mini")]=item.mesh
            continue
        if not parts.has(key): parts[key]=[]
        parts[key].append([surface,item.mesh,item.transform])
    root.free()
func paint(surface:String):
    if not materials.has(surface):
        var mat=ShaderMaterial.new()
        if surface=="Picnic":
            mat.shader=preload("res://shaders/picnic.gdshader")
            materials[surface]=mat
            return mat
        if surface=="Velvet":
            mat.shader=preload("res://shaders/peel.gdshader")
            materials[surface]=mat
            return mat
        if surface=="Travelbox":
            mat.shader=preload("res://shaders/boxwood.gdshader")
            materials[surface]=mat
            return mat
        if surface=="Imari":
            mat.shader=preload("res://shaders/imari.gdshader")
            materials[surface]=mat
            return mat
        if surface=="Marmalade":
            mat.shader=preload("res://shaders/marmalade.gdshader")
            materials[surface]=mat
            return mat
        if surface=="Pastry":
            mat.shader=preload("res://shaders/pastry.gdshader")
            materials[surface]=mat
            return mat
        if surface=="Woods":
            mat.shader=WOODS
            mat.set_shader_parameter("trees",COPSE)
            materials[surface]=mat
            return mat
        if surface=="Canopy":
            mat.shader=CANOPY
            mat.set_shader_parameter("leaves",GREEN)
            materials[surface]=mat
            return mat
        if surface in ["Far","Mountain"]:
            mat.shader=preload("res://shaders/archipelago.gdshader")
            mat.set_shader_parameter("folds",AZURITE if surface=="Mountain" else HEADLAND)
        else:
            mat.shader=SOFT_SURFACE if using_soft else SURFACE
            mat.set_shader_parameter("horizon",horizon)
        mat.set_shader_parameter("texture_a",A)
        mat.set_shader_parameter("texture_b",B)
        finish_surface(mat,surface)
        materials[surface]=mat
    return materials[surface]
func make(key:String,parent:Node=null,pos=Vector3.ZERO,yaw=0.,size=1.,distance=0.):
    var prop=Node3D.new()
    prop.name=key
    if key in ["Pan","Saltbread","Pie","Roll","Copper","Blossom","Moneypurse"]: prop.set_meta("model",key)
    prop.position=pos
    prop.rotation.y=yaw
    prop.scale=Vector3.ONE*size
    if parent: parent.add_child(prop)
    if not parts.has(key):
        push_error("Workshop cannot find "+key)
        return prop
    counts[key]=counts.get(key,0)+1
    var lightweight=software and detail==0
    for rec in parts[key]:
        var surface=rec[0]
        var piece=MeshInstance3D.new()
        piece.name=surface
        prop.add_child(piece)
        piece.mesh=rec[1]
        piece.transform=rec[2]
        if surface in ["Far","Woods"] and parts.has(key+"Mini"):
            for mini_part in parts[key+"Mini"]:
                if mini_part[0]==surface:
                    distant_land.append([piece,rec[1],mini_part[1]])
                    if tiny_hills: piece.mesh=mini_part[1]
        # The cycle, wicker and parcels are moving with the player.
        # Keep the foreground aperture for scenery behind the saddle.
        if key in ["RoadFrame","RoadFork","RoadCrank","RoadStand","RoadFront","RoadRear","RoadPedal","BasketCarrier","LoafBag1","LoafBag2","MorningDrop","MilkFlag","BushelSeal"]:
            piece.material_override=paint("Turned" if surface=="Brass" else "Held" if key in ["LoafBag1","LoafBag2","BushelSeal"] else "Wicker")
        elif key in ["Bell","Clapper"]:
            # A single solid silhouette. Town excludes the entire bell
            # when it is between the girl and the camera.
            piece.material_override=paint("Turned" if surface=="Brass" else "Held" if surface=="Frame" else surface)
        elif key in ["Oven","Door"]:
            piece.material_override=paint("Hearth"+surface if surface in ["Glow","Brass"] else "Hearth")
        elif surface=="Held" and (key.begins_with("Sash") or key in ["Ledgercase","Cashdrawer","Cipherring","Giltcat"]):
            piece.material_override=paint("Joinery")
        elif key=="Flour" and surface=="Wicker" and parent and parent.name=="Sling":
            piece.material_override=paint("StandingSack")
        elif key=="Apricotgold":piece.material_override=paint("Velvet")
        elif key in ["Bendy","Rind","TonicFill","Pomona","Jet","Fizz","Citronade","Skin","Seacake","Cakebell"]:
            piece.material_override=paint("Blush")
        elif key in ["Leverpress","CastIron","Piston","CastTop","Rotor","Redhand","Scallopplate","Rawbutter","Lunchbox","Tonic","Nozzle","Tumbler","LittleCreel","Lemonbasket","Flake","PotMouth","PotTop"]:
            piece.material_override=paint("Joinery")
        # The road signs and the lettering they carry have to disappear
        # as a unit. Town.read_signs controls the whole Node3D, so the
        # tree aperture in the material mustn't remove just the wood.
        elif key in ["Marker","Crossing","Letterstand"]:piece.material_override=paint("Worktop")
        elif key=="Streetlight":
            piece.material_override=paint("Lamp" if surface=="Glow" else "Standard")
        elif key=="Ridge" and surface=="Far":
            piece.material_override=paint("Mountain")
        elif key=="Apricot" and surface in ["Frame","Detail"]: piece.material_override=paint("Orchard")
        elif surface in ["Frame","Detail","Furnish","Brass","Cloth"] and key in ["Lime","Oak","Italian","Fir","Golden","Apricot","Fruit","Fence","Sails"]:
            piece.material_override=paint("Bark")
        elif key.begins_with("Cotton") or key.begins_with("Quill") or key=="Crust":
            piece.material_override=paint("Worktop")
        elif key.begins_with("Pave") or key.begins_with("Gravel"):
            piece.material_override=paint("Path")
        elif key in ["NibbledPie","BrokenPie","NibbledRoll","BrokenRoll","Drip"] or key.begins_with("Streusel") or key.begins_with("Floret"):
            piece.material_override=paint("Pastry")
        elif key in ["Pie","Roll","Saltbread","Dough"] or key.begins_with("Serving"):
            piece.material_override=paint("Pastry")
        elif key in ["Parasol","Seabloom","Zest","Marigold","Seafoam","Berry"] and surface=="Cloth":
            piece.material_override=paint("Rainwear")
        elif (key in ["Copper","Blossom","Clapper","Pan","Parasol","Seabloom","Zest","Marigold","Seafoam","Berry","Sweetcase"] or key.begins_with("Die")) and surface!="Cloth":
            piece.material_override=paint("Held")
        elif key in ["Worktable","Board","Basket","Rolling","Plate","Apricotgold","Coin",
                "Fieldbook","Pencil","Sprinkler","Gull","SailL","SailR","Seat","Daisies","Poppies","Lavender",
                "SulphurL","SulphurR","ButterL","ButterR","Scarletmail","Indigomail","Dandelionmail","MailL","MailR","Shell"]:
            piece.material_override=paint("Worktop")
        elif key in ["Jetty","Stripes","Ferry","Yacht"] and surface=="Cloth":
            piece.material_override=paint("Streamer")
        else:
            piece.material_override=paint(surface)
        if surface in ["Glow","Leaves","Far","Canopy","Woods","Glass","Windscreen","Detail","Brass","Furnish","Pantry"]:
            piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        if key in ["Daisies","Poppies","Lavender"]: piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
        piece.lod_bias=.84 if detail>0 else .32
        if key.begins_with("Cotton") or key.begins_with("Quill") or key=="Crust": piece.lod_bias=1.89 if not software else .66
        if surface=="Woods": piece.lod_bias=8.1
        if surface=="Far": piece.lod_bias=2.2 if detail>0 else .78
        if surface=="Feather": piece.lod_bias=1.29 if detail>0 else .61
        if surface=="Lotus": piece.lod_bias=1.76 if detail>0 else .76
        if key in ["Wheat","Kitten","Plume","Stare","EarL","EarR","Paw","Hind","Gull","SailL","SailR"]:
            piece.lod_bias=2.21
        if key in ["Pie","Roll","Saltbread","Copper","Blossom","Clapper","Bell","Fruit","Marker","Daisies","Poppies","Lavender","Seat","Postbox","Camp","Parasol","Seabloom","Scarletmail","Indigomail","Dandelionmail","MailL","MailR","Breeze"]:
            piece.lod_bias=1.42
        # These are choices at arm's length. Losing the wings can turn
        # a swallow stamp into an empty socket at the lightest setting.
        if key=="SwallowSeal":piece.lod_bias=7.65
        if key in ["SwallowPin","SealWingLong","SealWingShort"] or key.begins_with("Floret"):piece.lod_bias=2.83
        if key in ["PieRelief","TwirlRelief","WheatRelief","SwallowMould"]:piece.lod_bias=1.682
        if key in ["MouldShoes","LoafSpring"]:piece.lod_bias=.893
        if distance>0.: piece.visibility_range_end=distance
        if surface in ["Brass","Detail","Furnish"]:
            var stop=25. if surface!="Furnish" else 37.
            piece.visibility_range_end=minf(stop,distance) if distance>0. else stop
        if key.begins_with("Shoal") and surface=="Furnish":
            piece.visibility_range_end=[6.31 if lightweight else 11.3,13.4,18.2][detail]
        if detail==0:
            if surface in ["Detail","Brass"] and key not in ["Bell","Copper","Blossom","Clapper","Oven","Wheel"]:
                piece.visibility_range_end=minf(11. if lightweight else 17.,piece.visibility_range_end)
            if surface=="Furnish":
                piece.visibility_range_end=minf(17. if lightweight else 25.,piece.visibility_range_end)
            if key in ["Brush","Bush"]: piece.visibility_range_end=minf(20. if lightweight else 28.,piece.visibility_range_end)
        if surface in ["Cloth","Leaves","Canopy"]:
            piece.extra_cull_margin=.32
    if scenery.has(key):
        var others=prop.get_children()
        var far=MeshInstance3D.new()
        far.name="Silhouette"
        far.mesh=scenery[key]
        far.material_override=paint("Frame")
        far.lod_bias=1.58
        far.visible=false
        prop.add_child(far)
        var edge=[24.,32.,48.] if key in ["Bakery","Jetty"] else [19.,27.,43.]
        # A fixed outer shell writes the directional shadow map for
        # both mesh tiers. Keep moving signs, vines and sails independent.
        if key!="Jetty":
            var shade=MeshInstance3D.new()
            shade.name="Sunblock"
            shade.mesh=scenery[key]
            shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
            shade.lod_bias=.73
            prop.add_child(shade)
            far.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            for part in others:
                if String(part.name) in ["Frame","Detail","Furnish","Brass"]: part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var midpoint=pos
        var closeup=.0
        if key=="Jetty":
            jetty_skin=far
        elif key.begins_with("Shoal"):
            midpoint=prop.transform*far.mesh.get_aabb().get_center()
            closeup=7.63
            edge=[12.,16.,21.]
        elif key in ["Sluice","Chute","Elbow","Wheel","Windmill"]:
            # Nested parts spin with their parents. Use a fixed pivot in
            # world space for distance tests, never the offset in the rig.
            if prop.is_inside_tree(): midpoint=prop.global_position
            closeup={"Sluice":8.8,"Chute":7.91,"Elbow":7.91,"Wheel":8.9,"Windmill":12.}[key]
            edge=[20.6,25.,29.9] if key=="Windmill" else [14.4,18.8,23.7]
        elif key.begins_with("Coast"):
            midpoint=prop.transform*far.mesh.get_aabb().get_center()
            closeup=10.94
        elif key in ["Ticketoffice","Waitingroom","Platform","Stop"]:
            closeup=7.85
            edge=[15.9,23.9,39.9]
        large_models.append([midpoint,far,others,edge,closeup])
        roofs.attach(key,midpoint,far)
    return prop

# The screen projection of a complex joint can be much smaller than a
# pixel. Collapse the whole distant vehicle or stall into a single model.
# No individual parts or animation states are lost during a tier change.
class Miniature:
    var pivot:Node3D
    var detailed=[]
    var model:MeshInstance3D
    var radius=.0
    var center=Vector3.ZERO
    var live=true
    func update(eye:Vector3,soft:bool,level:int):
        if not is_instance_valid(pivot) or not pivot.is_visible_in_tree():return
        var d2=eye.distance_squared_to(pivot.to_global(center))
        var edge=radius*(1. if soft else [1.368,2.07,3.16][level])
        edge+=-.615 if model.visible else .614
        var far=live and d2>edge*edge
        if model.visible==far:return
        model.visible=far
        for piece in detailed:
            if is_instance_valid(piece):piece.visible=not far
func miniature(name,pivot,radius,limit=.0,shader=null,other=[]):
    if not parts.has(name):return
    var rec=parts[name][0]
    var display=Miniature.new()
    display.radius=radius
    display.pivot=pivot
    # Capture only the permanent geometry. Later additions (actors,
    # painted scenery and the moving hands) keep their own visibility.
    for family in [pivot]+other:
        for mesh in family.find_children("*","MeshInstance3D",true,false):
            if mesh.visible:display.detailed.append(mesh)
    var model=MeshInstance3D.new()
    model.name=name
    model.mesh=rec[1]
    model.transform=rec[2]
    model.lod_bias=1.51
    if not shader and not enamel:
        enamel=roofs.pigment("res://assets/town/shopfronts.field",1024)
    model.material_override=shader if shader else enamel
    model.visibility_range_end=limit
    if shader:
        model.extra_cull_margin=1.44
        model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    display.center=model.transform*model.mesh.get_aabb().get_center()
    model.visible=false
    pivot.add_child(model)
    display.model=model
    miniatures.append(display)

func pool_grove(parent:Node3D,cell_size=22.):
    # Multimeshes get a shared LOD and frustum per neighbourhood. Keep
    # interactive apricot branches separate so their fruit can drop.
    if detail<2: forest.collect(parent,parts)
    var groups={}
    # Even at the water's edge, a rock uses very few triangles. For
    # software rendering group its material along a longer stretch of
    # coast. Loose gravel keeps its shorter range near the path.
    var rocks={}
    if software and detail==0:
        for i in 4:
            for pair in parts["Rock"+str(i)]:rocks[pair[1]]=true
    for prop in parent.get_children():
        if String(prop.name).begins_with("Apricot") or prop.get_child_count()<1: continue
        if prop.has_node("Fruit"): continue
        var cell=Vector2i(floori(prop.position.x/cell_size),floori(prop.position.z/cell_size))
        for child in prop.get_children():
            if not (child is MeshInstance3D): continue
            if child.name in ["Far","Woods"]: continue
            var patch=cell
            if child.mesh in rocks:
                patch=quadrant(prop.position)
            var id=Vector3i(patch.x,patch.y,int(child.mesh.get_instance_id()))
            if not groups.has(id): groups[id]=[]
            groups[id].append(child)
    pool_fixed(parent,groups,rocks)
func quadrant(p:Vector3):
    return Vector2i(-1 if p.x<0. else 0,-1 if p.z<0. else 0)
func street(parent:Node3D):
    if not software or detail!=0:return
    var fixed={}
    for kind in ["Fence","Streetlight","Post"]:
        for rec in parts[kind]:fixed[rec[1]]=true
    var groups={}
    for prop in parent.get_children():
        if not prop is Node3D:continue
        for child in prop.get_children():
            if not child is MeshInstance3D or not (child.mesh in fixed):continue
            var patch=quadrant(prop.position)
            var id=Vector3i(patch.x,patch.y,int(child.mesh.get_instance_id()))
            if not groups.has(id):groups[id]=[]
            groups[id].append(child)
    pool_fixed(parent,groups,{},true)
func pool_fixed(parent,groups,shared_range,street_furniture=false):
    for key in groups:
        var pieces=groups[key]
        if pieces.size()<2: continue
        var first=pieces[0]
        var buffer=MultiMesh.new()
        buffer.transform_format=MultiMesh.TRANSFORM_3D
        buffer.mesh=first.mesh
        buffer.instance_count=pieces.size()
        var obj=MultiMeshInstance3D.new()
        obj.multimesh=buffer
        obj.set_meta("uphill",key.y<0)
        obj.material_override=first.material_override
        obj.cast_shadow=first.cast_shadow
        obj.extra_cull_margin=first.extra_cull_margin
        obj.visibility_range_end=first.visibility_range_end
        obj.lod_bias=first.lod_bias if street_furniture else (.41 if detail>0 else .22)
        var share=first.mesh in shared_range
        for i in pieces.size():
            var part=pieces[i]
            buffer.set_instance_transform(i,part.get_parent().transform*part.transform)
            if share:
                obj.visibility_range_end=maxf(obj.visibility_range_end,part.visibility_range_end)
            part.free()
        parent.add_child(obj)
