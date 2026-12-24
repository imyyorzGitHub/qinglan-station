extends Control
## Live, orthographic model of the pier. A 3D package is one action unit.
## A noninteger action scales the last package to the exact corresponding height.
const U=preload("res://ui/paper.gd")
const SET=preload("res://assets/models/freight.glb")
const BRUSH=preload("res://shaders/paint.gdshader")
const SKY=preload("res://assets/art/sea.png")
var view:SubViewport
var garden:Node3D
var props:Dictionary={}
var samples:Array=[]
var groups:Array=[]
var visitors:Array=[]
var animate_for:=0.
var quiet:=false
var coupons:=false
var previous:Array=[]
var handles:Dictionary={}
var initial:=true
const PLACES=[-6.,-2.,2.,6.]

func build(for_coupons:bool,reduced:bool,low:bool,noise:Texture2D):
    quiet=reduced
    coupons=for_coupons
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    clip_contents=true
    var sky=U.image(self,SKY,0,-413,1328,771,true)
    sky.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    view=SubViewport.new()
    view.size=Vector2i(1328,360)
    view.render_target_update_mode=SubViewport.UPDATE_ONCE
    view.transparent_bg=true
    view.own_world_3d=true
    view.handle_input_locally=false
    if not low:view.msaa_3d=Viewport.MSAA_2X
    add_child(view)
    garden=SET.instantiate()
    view.add_child(garden)
    var sun:=DirectionalLight3D.new()
    sun.rotation_degrees=Vector3(-48,-28,0)
    sun.directional_shadow_max_distance=33
    sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
    sun.shadow_normal_bias=1.
    sun.shadow_enabled=not low
    view.add_child(sun)
    var cam:=Camera3D.new()
    view.add_child(cam)
    cam.keep_aspect=Camera3D.KEEP_WIDTH
    cam.projection=Camera3D.PROJECTION_ORTHOGONAL
    cam.size=16.
    cam.position=Vector3(0,5.89,18.55)
    cam.look_at(Vector3(0,1.754,0))
    var mat:=ShaderMaterial.new()
    mat.shader=BRUSH
    mat.set_shader_parameter("pigments",noise)
    mat.set_shader_parameter("figure",true)
    for o in garden.find_children("*","MeshInstance3D",true,false):
        o.material_override=mat
        var nm=str(o.name)
        props[nm]=o
        var for_train=nm.begins_with("Wagon") or nm=="Rails"
        var fair=nm.begins_with("Guest") or nm.begins_with("Stall")
        o.visible=nm=="Seafront" or (coupons and fair) or (not coupons and for_train)
    for i in 4:
        var x:float=PLACES[i]
        var group:Array=[]
        if coupons:
            for token in ["SunPass","SeaPass","VoidPass"]:
                var t:Node3D=props[token].duplicate()
                garden.add_child(t)
                t.position=Vector3(x,.818,1.12)
                t.visible=false
                group.append(t)
            visitors.append(props["Guest"+str(i)])
        else:
            for k in 8:
                var c:Node3D=props["Parcel"+str(i)].duplicate()
                garden.add_child(c)
                c.position=Vector3(x+((k%4)-1.5)*.853,.944+floori(k/4.)*.659,.165)
                c.visible=false
                group.append(c)
        groups.append(group)
    var surface:=U.image(self,view.get_texture(),0,0,1328,360,true)
    surface.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    set_process(false)

func paint(values:Array):
    # Separate damaged/over-capacity cases from what fits on one platform.
    for i in 4:
        var amount:float=values[i] if i<values.size() else 0.
        if not initial and i<previous.size() and is_equal_approx(amount,float(previous[i])):continue
        if coupons:
            var key=-1
            if int(amount)>0:key=int(amount)-1
            if i==1 and int(amount)==2:key=2
            for j in 3:
                var pass_item=groups[i][j]
                pass_item.visible=j==key
                if j==key:drop(pass_item,.818,1.)
            if not initial and not quiet:nod(visitors[i])
        else:
            for k in 8:
                var piece:Node3D=groups[i][k]
                var fraction=clampf(amount-k,0.,1.)
                if fraction<=.00001:
                    piece.hide()
                    continue
                if not piece.visible or not is_equal_approx(piece.scale.y,fraction):
                    piece.show()
                    drop(piece,.944+floori(k/4.)*.659,fraction)
    previous=values.duplicate()
    initial=false
    view.render_target_update_mode=SubViewport.UPDATE_ONCE
    if not quiet:
        animate_for=.53
        set_process(true)

func motion(obj:Node3D)->Tween:
    var last=handles.get(obj)
    if last and last.is_valid():last.kill()
    var t:=create_tween()
    handles[obj]=t
    return t

func drop(obj:Node3D,y:float,height:float):
    obj.scale=Vector3(1.,height,1.)
    obj.position.y=y
    if quiet or initial:return
    obj.position.y=y+.54
    var t:=motion(obj)
    t.tween_property(obj,"position:y",y,.205).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
    t.tween_property(obj,"position:y",y+.069,.086).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    t.tween_property(obj,"position:y",y,.078).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func nod(obj:Node3D):
    var t:=motion(obj)
    t.tween_property(obj,"rotation:x",.067,.152).set_trans(Tween.TRANS_SINE)
    t.tween_property(obj,"rotation:x",0.,.235).set_trans(Tween.TRANS_SINE)

func _process(dt):
    view.render_target_update_mode=SubViewport.UPDATE_ONCE
    animate_for-=dt
    if animate_for<=0.:set_process(false)
