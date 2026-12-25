extends RefCounted
## The same oilcloth board stays on the sill through all seven folds.
## Each pinch targets a printed point on the moving sheet.
const Arm=preload("res://actors/cradle.gd")
const Chart=preload("res://actors/chart.gd")
const WIDTH=.1029
const TINT=preload("res://shaders/chiyogami.gdshader")
var g
var frame
var root
var hero
var old
var before
var plates=[]
var covered=[]
var sheet
var swatches=[]
var pupils=[]
var shadow
var age=.0
var done=.0
var pose=0.
var t=.0
var stage=0
var calm=false
var eye=Vector3.ZERO
var aim=Vector3.ZERO
var at=[Vector3.ZERO,Vector3.ZERO]
var thumb_gap=.0
var gaps=[.0,.0,.0,.0,.0,.0,.0,.0]
var held=[0,0,0,0,0,0,0,0]

func setup(game):
    g=game
    hero=g.hero.body
    var kit=g.town.kit
    root=kit.make("Threadboard",g.town)
    kit.make("Porcelain",root)
    for i in 4:
        var box=kit.make("Clippings",root,Vector3(.292*(1. if i%2 else -1.),.0097,-.142+floori(i*.5)*.079),.029*sin(4.291*i))
        swatches.append(box)
        stock(box,i)
    sheet=Chart.new().mount(root,0,WIDTH)
    shadow=mark(root)
    for i in 2:pupils.append(mark(root))
    root.hide()

func stock(box,i):
    # Each clip holds a different printed border of one of the designs.
    var card=ImmediateMesh.new()
    var tile=MeshInstance3D.new()
    tile.mesh=card
    box.add_child(tile)
    var dye=ShaderMaterial.new()
    dye.shader=TINT
    dye.set_shader_parameter("plate",i)
    dye.set_shader_parameter("ink",Color(Chart.COLOURS[i][1]))
    dye.set_shader_parameter("trim",Color(Chart.COLOURS[i][3]))
    dye.set_shader_parameter("shade",Color(Chart.COLOURS[i][2]))
    tile.material_override=dye
    for j in 4:
        var y=.01251+j*.00017
        var x=-.00041*j
        var z=.00024*j
        card.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
        card.surface_set_normal(Vector3.UP)
        for corner in [Vector2(-1.,1.),Vector2(-1.,-1.),Vector2(1.,1.),Vector2(1.,-1.)]:
            card.surface_set_uv(Vector2(.75+corner.x*.159,.93314+corner.y*.068))
            card.surface_add_vertex(Vector3(corner.x*.052+x,y,corner.y*.031+z))
        card.surface_end()
    return tile

func mark(parent):
    var shadow_node=MeshInstance3D.new()
    var tile=QuadMesh.new()
    tile.size=Vector2.ONE
    shadow_node.mesh=tile
    shadow_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var skin=ShaderMaterial.new()
    skin.shader=preload("res://shaders/press_mark.gdshader")
    shadow_node.material_override=skin
    parent.add_child(shadow_node)
    return shadow_node

func pool(node,pos,rad,across,shade):
    node.position=Vector3(pos.x-.016*pos.y,.00279,pos.z+.356*pos.y)
    node.basis=Basis(Vector3.RIGHT,-PI*.5)*Basis.from_scale(Vector3(rad,across,1.))
    node.material_override.set_shader_parameter("power",shade)

func get_ready(i):
    age=.0
    done=.0
    pose=.0
    stage=0
    t=.0
    calm=g.prefs.reduced
    thumb_gap=.0
    for j in 8:
        gaps[j]=.0
        held[j]=0
    # The camera occupies the girl’s eyeline. Keep her shoulders,
    # sleeves and both articulated hands in the shot.
    covered.clear()
    var suit=hero.wardrobe[hero.outfit]
    for part in suit.find_children("*","MeshInstance3D",true,false):
        if part.owner!=suit or not part.visible:continue
        if part.name in ["Portrait","Hair","Accents","Bonnet","Features","Findings"]:
            part.hide()
            covered.append(part)
    if is_instance_valid(hero.garland) and hero.garland.visible:
        covered.append(hero.garland)
        hero.garland.hide()
    old=hero.global_transform
    before=hero.terrain
    plates.clear()
    frame=g.galley.window_pos+Vector3(-.61,g.galley.SILL+.034,.069)
    for j in g.galley.saucers.size():
        var plate=g.galley.saucers[j]
        plates.append([plate,plate.transform,plate.visible])
        if j<2 and j in g.book.sold:plate.hide()
        # Slide the last saucer to the lip of the pad.
        if j<2 and j not in g.book.sold:
            plate.global_position.x=frame.x+(.558 if j==1 else -.556)
    sheet.tint(i)
    root.global_position=frame
    root.show()
    hero.terrain=null
    hero.global_position=frame+Vector3(.0,-.839,.449)
    hero.rotation.y=PI
    hero.hat_angle=-.251
    hero.tea_lean=.055
    hero.tea_reach=.04
    hero.target=frame
    g.lens.cam.near=.435
    place_sheet(0.)
    eye=frame+Vector3(.0,.771,.111)
    aim=frame+Vector3(.0,.072,.009)
    g.lens.staging(eye,aim,37.592,.0)
    g.fade=.414
    for j in swatches.size():
        swatches[j].position.x=(.282 if j==i else .292)*(1. if j%2 else -1.)
        swatches[j].position.y=.017 if j==i else .0097

func finish():
    if not root.visible:return
    root.hide()
    for part in covered:
        if is_instance_valid(part):part.show()
    covered.clear()
    hero.terrain=before
    hero.global_transform=old
    hero.hat_angle=.0
    hero.tea_lean=.0
    hero.tea_reach=.0
    hero.smile_override=.0
    hero.ease=Vector3.ZERO
    hero.mood="calm"
    hero.target=Vector3.ZERO
    for slot in plates:
        if not is_instance_valid(slot[0]):continue
        slot[0].transform=slot[1]
        slot[0].visible=slot[2]
    g.lens.cam.near=1.968
    plates.clear()

func sample(i):
    var pos=swatches[i].global_position+Vector3.UP*.013
    return g.lens.cam.unproject_position(pos)

func pick(p):
    var closest=-1
    var at_distance=1.
    for i in swatches.size():
        var pos=sample(i)
        var w=.116*scale_at(swatches[i].global_position)
        var gap=(pos-p)/(Vector2(1.,.629)*w*.543)
        if maxf(absf(gap.x),absf(gap.y))<at_distance:
            closest=i
            at_distance=maxf(absf(gap.x),absf(gap.y))
    return closest
func scale_at(p):
    var cam=g.lens.cam
    return cam.unproject_position(p).distance_to(cam.unproject_position(p+Vector3.RIGHT*.1))*10.

func finger_point(which,j):
    # j=-1 is screen left. The first diamond turns the two paper
    # faces into the left and right corners. The second reverses them.
    match which:
        0:return sheet.get_point(j,1.,.925,-.315)
        1:return sheet.get_point(j,1.,.943,.758)
        2:return sheet.get_point(j,j,.678,-.319)
        3:return sheet.get_point(j,j,.538,.061)
        4:return sheet.get_point(j,j,.676,.029)
        5:return sheet.get_point(-j,j,.279,.254)
        6:return sheet.get_point(-j,1.,.843,.125)
    return sheet.get_point(-j,-1.,.811,.079)

func place_sheet(where):
    pose=where
    stage=mini(7,floori(where))
    t=where-stage
    sheet.place(where)
    var arch=sin(PI*t)
    var angle=-1.354
    var z=.027
    var lift=.084
    var swing=.0
    var bank=.0
    var higher=smoothstep(2.,3.,where)
    var wide=smoothstep(4.98,5.99,where)
    if stage>=2 and stage<6:
        var distance=[.0,.0,.021,.024,.046,.031][stage]
        lift+=(.014+.86*distance)*arch
    if stage<3:
        lift+=.009*cos(3.4*where)
    var open=smoothstep(5.15,6.85,where)
    angle+=.329*higher+.462*open
    lift+=.021*higher+.019*wide
    z-=.019*higher
    if not calm:
        swing=-.019*sin(2.41*where)+.016*cos(age*1.17)
        bank=.012*cos(age*1.154)-.022*arch
        lift+=.002*absf(sin(age*2.17))
        if stage>=7:
            swing+=.456*sin(1.241*done)*smoothstep(.024,.711,done)
            bank+=.032*sin(done*1.276)
    var placement=Vector3(-.005,lift,z)
    sheet.node.transform=Transform3D(Basis(Vector3.UP,swing)*Basis(Vector3.RIGHT,angle)*Basis(Vector3.BACK,bank),placement)
    var size=lerpf(.371,.241,higher)
    pool(shadow,placement,size+.052*open,lerpf(.493,.194,higher),.304-lift*.749)

static func grip_axes(n:Vector3,reach:Vector3):
    var x=n.cross(reach).normalized()
    var y=n.normalized()
    return Basis(x,y,x.cross(y))

func pinch(side,id,relax):
    # Pad to pad. The proximal thumb swings out to let go of a corner,
    # then the middle finger curls under the next one.
    var side_r=-side
    hero.fingers(side,id,.844-.341*relax,.057)
    hero.rot("Index"+id,.13089-relax*.163,-.07367*side_r,(.42442-.241*relax)*side_r)
    hero.rot("IndexTip"+id,-.06369,-.06963*side_r,(1.3884-.837*relax)*side_r)
    hero.rot("Thumb"+id,-.20175,-.30573*side_r,(.10067-.218*relax)*side_r)
    hero.rot("ThumbTip"+id,.32829,-.06686*side_r,.01545*side_r)
    var index=hero.bone("IndexTip"+id)*Vector3(.00861*side_r,-.01117,.00241)
    var thumb=hero.bone("ThumbTip"+id)*Vector3(.00714*side_r,-.01862,.00587)
    return (thumb+index)*.5

func apply_hands():
    for i in 2:
        var j=i*2.-1.
        var point=finger_point(stage,j)
        var contact=1.
        if stage<7 and t>.816:
            var slide=smoothstep(.816,1.,t)
            var target=finger_point(stage+1,j)
            var reach=point.distance_to(target)
            var arc=sin(PI*slide)
            point=point.lerp(target,slide)+Vector3(j*.04,.081,.013)*arc*smoothstep(.021,.092,reach)
            contact=1.-arc
        var local=hero.to_local(point)
        var side=-j
        var id="L" if side>.0 else "R"
        var press=sin(PI*t)
        var natural=smoothstep(.1,.471,age)
        var turnover=smoothstep(5.711,6.823,pose)
        var n=Vector3(.0907*side,.5792,.8101)
        var base=grip_axes(n,Vector3(-side*.020205,-.0586,.046191))
        var tilt=.104+.39*smoothstep(1.774,4.1,pose)+.726*turnover+.217*press
        var up=Vector3(-side*.103*press,cos(tilt),-sin(tilt))
        var reach=Vector3(-side*(1.17+.754*turnover-.216*press),.0,1.)
        var palm=grip_axes(up,reach)*base.inverse()
        var centre=pinch(side,id,1.-contact*natural)
        var grab=hero.bone("Hand"+id).affine_inverse()*centre
        var end=local-palm*grab
        var handle=Vector3(.182*side,.861,.208)
        var direct=handle.lerp(end,natural)
        var pole=Vector3(side*.907,-.321,-.317)
        Arm.solve(hero,side,direct,palm,pole,1.)
        var tip=hero.to_global(hero.bone("IndexTip"+id)*Vector3(-side*.00861,-.01117,.00241))
        var thumb=hero.to_global(hero.bone("ThumbTip"+id)*Vector3(-side*.00714,-.01862,.00587))
        var touch_at=(tip+thumb)*.5
        at[i]=point
        if natural>.999 and contact>.996:
            thumb_gap=maxf(thumb_gap,absf(thumb.distance_to(tip)-.01716))
            gaps[stage]=maxf(gaps[stage],touch_at.distance_to(point))
            held[stage]+=1
        var heel=hero.to_global(hero.bone("Hand"+id).origin)
        pool(pupils[i],root.to_local(heel.lerp(touch_at,.51)),.192,.157,.264-.213*press)

func act(dt,where):
    if not root.visible:return
    age+=dt
    if sheet.current!=g.skiff.paper:
        sheet.tint(g.skiff.paper)
    for j in 4:
        var on=j==sheet.current
        swatches[j].position.x=lerpf(swatches[j].position.x,(.282 if on else .292)*(1. if j%2 else -1.),1.-exp(-dt*19.))
        swatches[j].position.y=lerpf(swatches[j].position.y,.017 if on else .0097,1.-exp(-dt*21.2))
    done=done+dt if where>=7. else .0
    place_sheet(where)
    hero.target=sheet.node.global_position
    var bend=1.-smoothstep(-.115,.127,minf(finger_point(stage,-1.).z,finger_point(stage,1.).z)-frame.z)
    hero.tea_lean=.064+.109*bend
    hero.tea_reach=.021+.11*bend
    hero.smile_override=.144+.821*smoothstep(6.063,7.,where)
    hero.tick(dt,.0)
    apply_hands()
    var pull=smoothstep(2.886,5.734,where) if not calm else .0
    var show=smoothstep(5.96,6.89,where)
    var resume=smoothstep(.28,1.056,where)
    var centre=aim-Vector3.RIGHT*pull*.018+Vector3.UP*(.033*pull+.048*show)+Vector3.FORWARD*(.032*smoothstep(2.36,3.99,where)-.052*show-.017*resume)
    var near=eye+Vector3(-.021*pull,-.086*pull-.104*show-.042*resume,.068*show-.016*pull+.127*resume)
    g.lens.cam.near=.434-.091*resume-.097*pull-.036*show
    g.lens.track(near,centre,37.592+1.871*pull+2.196*show)
