extends "res://tests/speed.gd"
## Attribute actual frame geometry (after visibility culling and LOD)
## to different parts of the scene. Debug camera layers only, never saved.
## With "props only=props" also sample the largest prop families inside
## the frustum (estimated bounds omit some partially occluded parts).
const GROUPS=["ground","sea","tree","woods","grass","flowers","house","shop","work","girl","crowd","cat","animals","props","far","broom","many","clothes","street","other"]
const PEOPLE=["Gull","Duck","Duckling","Butter","Sulphur","SailL","SailR","Pigeon","Seabird"]
const SHOP=["Bakery","Door","Oven","Awning","Cupboard","Worktable","Clockpost","Billboard","Pan","Clapper","Bell"]
const WORK=["Stoke","Terrazzo","Glaze","Pie","Roll","Tray","Stoneware","Sugar","Box","Saltbread","Palm","Knead","Rattan"]
const STREET=["Post","Flag","Bunting","Streetlight","Streamers","Light","Clothes","Paving","Barrel","Reach","Lamp"]
var areas=[]
func category(part):
    var shader=""
    if part.material_override is ShaderMaterial:
        var obj=part.material_override.shader
        if obj:shader=obj.resource_path.get_file().get_basename().trim_prefix("soft_")
    if shader in ["ground","sea"]:return shader
    if shader in ["grove","wood","archipelago"]:return "woods"
    if shader=="canopy":return "tree"
    if shader=="meadow":return "grass"
    if shader=="facade":return "house"
    if g.pets.cat.is_ancestor_of(part):return "cat"
    if g.stoop.root.is_ancestor_of(part):return "broom"
    if shader in ["portrait","figure","outline"]:
        if g.hero.body.is_ancestor_of(part):return "girl"
        return "crowd"
    if g.hero.body.is_ancestor_of(part):return "clothes"
    if part is MultiMeshInstance3D:return "many"
    var surf=String(part.name)
    if surf in ["Bark","Canopy","Crown","Trunk","Orchard","Branches"]:return "tree"
    if surf in ["Far","Woods","Mountain"]:return "far"
    if surf in ["Rush","Leaves","Lotus","Petals","Blush"]:return "flowers"
    var obj=part
    while obj and obj!=g.town and obj!=g.land:
        var key=String(obj.name).rstrip("0123456789")
        if key in PEOPLE:return "animals"
        if key in SHOP:return "shop"
        if key in WORK:return "work"
        if key in STREET:return "street"
        obj=obj.get_parent()
    if g.town.is_ancestor_of(part):return "props"
    return "other"

func group():
    var all=g.land.find_children("*","GeometryInstance3D",true,false)
    for piece in all:
        var name=category(piece)
        var index=GROUPS.find(name)
        assert(index>=0,name)
        piece.layers=1<<index

var workshops={}
func prop_name(piece):
    if piece is MultiMeshInstance3D:
        if piece.multimesh.mesh in workshops:return workshops[piece.multimesh.mesh]
        if piece.material_override is ShaderMaterial:return piece.material_override.shader.resource_path.get_file().get_basename()
        return String(piece.multimesh.mesh.get_class())
    if piece.mesh in workshops:return workshops[piece.mesh]
    var p=piece.get_parent()
    var key=String(p.name).rstrip("0123456789")
    if key.begins_with("@") or key=="":key=String(piece.name).rstrip("0123456789")
    return key

func sample_props(label):
    var cam=g.lens.cam
    var frustum=cam.get_frustum()
    var groups={}
    var accepted=(1<<GROUPS.find("props"))|(1<<GROUPS.find("many"))
    if "broad" in args:accepted=(1<<20)-1
    for id in g.town.kit.parts:
        for rec in g.town.kit.parts[id]:workshops[rec[1]]=id
    for p in g.land.find_children("*","GeometryInstance3D",true,false):
        if not (p.layers & accepted) or not p.is_visible_in_tree():continue
        if p is MultiMeshInstance3D:
            if not p.multimesh or not p.multimesh.mesh:continue
        elif not p is MeshInstance3D or not p.mesh:continue
        var bounds=p.global_transform*p.get_aabb()
        var gap=bounds.get_center().distance_to(cam.global_position)
        if (p.visibility_range_end>.0 and gap>p.visibility_range_end+.01) or gap<p.visibility_range_begin:continue
        var seen=true
        for plane in frustum:
            if plane.is_point_over(bounds.get_support(-plane.normal)):
                seen=false
                break
        if not seen:continue
        var key=prop_name(p)
        if not key in groups:groups[key]=[]
        groups[key].append(p)
    for piece in g.land.find_children("*","GeometryInstance3D",true,false):piece.layers=1<<19
    var rows=[]
    var q=0
    var order=[]
    var mask=1<<19
    for key in groups:
        order.append(key)
        for piece in groups[key]:piece.layers=1<<q
        q+=1
        if q==19 or key==groups.keys().back():
            for i in order.size():
                var measured=await counter(1<<i)
                if not measured.x:continue
                var p=groups[order[i]][0]
                var box=p.global_transform*p.get_aabb()
                rows.append([measured.x,measured.y,order[i],snappedf(box.get_center().distance_to(cam.global_position),.1),snappedf(p.visibility_range_end,.1),snappedf(p.lod_bias,.01),String(p.get_path())])
            for name in order:
                for p in groups[name]:p.layers=mask
            order.clear()
            q=0
    rows.sort_custom(func(a,b):return a[0]>b[0])
    var tally=Vector2i.ZERO
    for r in rows:
        if "verbose" in args or r[0]>=300:print(label," prop ",r[2]," ",r[0]," ",r[1]," ~",r[3],"/",r[4]," @",r[5]," ",r[6])
        tally+=Vector2i(r[0],r[1])
    print(label," SAMPLE ",tally)
    group()

func counter(mask):
    g.lens.cam.cull_mask=mask
    await RenderingServer.frame_post_draw
    var polys=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
    var calls=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
    return Vector2i(polys,calls)

func time(label):
    if not areas:
        g.ui.hide()
        g.land.root_sun.shadow_enabled=false
        group()
        for j in args:
            if j.begins_with("only="):areas=Array(j.substr(5).split(","))
        if not areas:areas=GROUPS.duplicate()
    for j in args:
        if j.begins_with("frame=") and not label in j.substr(6).split(","):return
    if "limited" in args and label not in ["opening","street","shop","wharf"]:return
    for j in 3:g.advance(.029)
    if label=="street" and "later" in args:
        for k in 90:g.advance(.067)
    await process_frame
    await process_frame
    var all=(1<<20)-1
    var full=await counter(all)
    print(label," total ",full)
    var subtotal=Vector2i.ZERO
    for j in GROUPS.size():
        if GROUPS[j] not in areas:continue
        var sample=await counter(1<<j)
        if sample.x>0:print(label," ",GROUPS[j]," ",sample.x," ",sample.y)
        subtotal+=sample
    if "props" in args:
        await sample_props(label)
    var again=await counter(all)
    print(label," sum ",subtotal," check ",again)
