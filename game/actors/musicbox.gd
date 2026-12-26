extends RefCounted
## Captain's clockwork town, a model on a table above the regular scenery.
## One viewport. The original camera is not moved or reset.
const MODEL=preload("res://assets/props/keepsakecity.glb")
const COAT=preload("res://shaders/porcelain.gdshader")
const AIR=preload("res://shaders/june.gdshader")
const PUNCH="res://assets/props/pins.field"
const STEREO=preload("res://assets/sound/porcelain.ogg")
const HEIGHT=138.
const LAYER=1<<14
const SHELL=Vector3(.0,.099,.0)
const ROSETTE=Vector3(.0,.022,.35481)
const SQUARE=Vector3(.0,.0377,.20277)
const EYE=Vector3(.0,.111,.017)
const ARM=.917
const LEN=28.16
const EAVES=Vector3(.0,.1948,.0)
var coat:ShaderMaterial
var root:Node3D
var cam:Camera3D
var manor:Node3D
var sun:SpotLight3D
var base:Node3D
var drum:Node3D
var players=[]
var top:Node3D
var gates=[]
var sights=[]
var girl:Node3D
var mother:Node3D
var sea:Node3D
var ferry:Node3D
var couplers=[]
var steam=[]
var incense:MultiMeshInstance3D
var beams=[]
var fireflies=16
var dim=false
var bell:Node3D
var train=[]
var tram:Node3D
var wheel:Node3D
var teeth=[]
var cogs=[]
var whale:Node3D
var bottles=[]
var bulbs=[]
var pips=[]
var badge=[]
var rolls=[]
var key:Node3D
var rod:Node3D
var parts={}
var notes=[]
var glow=0.
var full=false
static func around(a:float,r:float,h=.0):
    return Vector3(sin(a)*r,h,cos(a)*r)

func mount(parent:Node,point=Vector3.ZERO,yaw=.0):
    var node=Node3D.new()
    parent.add_child(node)
    node.position=point
    node.rotation.y=yaw
    return node
func part(label:String,parent:Node,point=Vector3.ZERO,yaw=.0):
    var m=MeshInstance3D.new()
    m.name="Box"+label
    m.mesh=parts[label]
    m.material_override=coat
    m.position=point
    m.rotation.y=yaw
    m.layers=LAYER
    m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
    m.lod_bias=7.8
    parent.add_child(m)
    return m
func attach(parent:Node):
    if root:return
    coat=ShaderMaterial.new()
    coat.shader=COAT
    var tree=MODEL.instantiate()
    for piece in tree.find_children("*","MeshInstance3D",true,false):
        var id=String(piece.name).get_slice("_",0).trim_prefix("Carillon")
        parts[id]=piece.mesh
    tree.free()
    notes=JSON.parse_string(FileAccess.get_file_as_string(PUNCH))
    root=mount(parent,Vector3.UP*HEIGHT)
    root.name="Present"
    cam=Camera3D.new()
    cam.name="MagnifyingGlass"
    cam.cull_mask=LAYER
    cam.near=.017
    cam.far=5.317
    cam.keep_aspect=Camera3D.KEEP_HEIGHT
    root.add_child(cam)
    sun=SpotLight3D.new()
    sun.layers=LAYER
    sun.light_cull_mask=LAYER
    sun.shadow_caster_mask=LAYER
    sun.spot_angle=23.4
    sun.spot_attenuation=.167
    sun.spot_angle_attenuation=.091
    sun.spot_range=5.22
    sun.shadow_enabled=true
    sun.shadow_bias=.028
    sun.shadow_normal_bias=.68
    sun.shadow_blur=1.731
    root.add_child(sun)
    sun.position=Vector3(-1.139,1.781,1.169)
    sun.look_at(root.global_position,Vector3.UP)
    base=mount(root)
    part("Chart",base)
    part("Foot",base)
    drum=part("Barrel",base,Vector3(.0,.0949,.3899))
    for j in 18:
        var k=part("Tine",base,Vector3(.01025*(j-8.5),.123,.4598))
        teeth.append(k)
    for side in [-1.,1.]:
        cogs.append(part("Cog16",base,Vector3(.1459*side,.1037,.3753)))
        cogs.append(part("Cog11",base,Vector3(.1532*side,.1037,.4112)))
    rod=mount(base,around(ARM,.439,.05663),ARM)
    key=part("Key",rod)
    top=mount(base,SHELL)
    part("Table",top)
    part("Stairs",base,SHELL+Vector3.UP*.04855)
    manor=mount(base,EAVES,-.439)
    var home=part("Bakery",manor)
    mother=part("Captain",home,Vector3(.07731,.00023,.06731))
    girl=part("Baker",home,Vector3(.03567,.00027,.08773))
    for j in 12:
        steam.append(part("Steam",base if j<6 else top))
    bell=part("Chime",home,Vector3(-.0381,.1903,.01126))
    for k in 4:
        var where1=Vector3((1.719+(k-1.5)*1.963)*.01,.04346,.05596)
        rolls.append([part("Loaf0",home,where1),part("Loaf1",home,where1)])
    for i in 4:
        var a=PI*.5*i
        var plot=mount(top,Vector3.ZERO,a)
        var actor=part(["Station","Trestle","Kiosk","Theatre"][i],plot,SQUARE)
        gates.append(plot)
        sights.append(actor)
        badge.append(part("Rosette",plot,ROSETTE))
    for j in 5:pips.append(part("Market",sights[0],Vector3(-.03932+j*.02133,.01154,.0531)))
    for i in 3:
        var car=part("Engine" if not i else "Carriage",top)
        for side in [-1,1]:
            part("Wheels",car,Vector3((.0192 if not i else .01361)*side,.0,.0))
        train.append(car)
    for j in 2:couplers.append(part("Link",top))
    sea=part("Foam",base)
    ferry=part("Swallow",sea)
    tram=part("Tram",sights[1])
    wheel=part("Petals",tram,Vector3(.0,.0887,.0051))
    for j in 6:
        var front=j<3
        var who=part("Rider"+str(j),tram,Vector3((j%3-1)*.022,.024,.0093 if front else -.0091),.0 if front else PI)
        players.append(who)
    for j in 7:
        bottles.append(part("Bottle"+str(j),sights[2],Vector3((j-3)*.02134-.01724,.03121,.04766)))
    whale=part("Whale",sights[3])
    for k in 8:
        var theta=-1.266+2.532*k/7.
        bulbs.append(part("Lamp",sights[3],Vector3(.09384*sin(theta),.01879+.10681*cos(theta),-.01391)))
    hang_lights()
    root.hide()

func lamp(anchor,point,area,power):
    beams.append([anchor,point,area,power])
func hang_lights():
    lamp(manor,Vector3(-.05224,.0471,.0521),.103,.476)
    lamp(manor,Vector3(.0151,.0536,.0507),.193,.404)
    lamp(bell,Vector3(.0,-.022,.0179),.116,.292)
    lamp(train[0],Vector3(.033,.019,.0),.064,.674)
    lamp(sights[0],Vector3(-.014,.0418,.0401),.153,.494)
    lamp(sights[1],Vector3(.044,.0873,.0249),.082,.379)
    lamp(sights[2],Vector3(-.013,.051,.0399),.126,.543)
    lamp(sights[3],Vector3(-.07613,.1325,-.02572),.155,.734)
    for k in bulbs:lamp(k,Vector3(.0,.0,.0054),.067,.336)
    for k in badge:lamp(k,Vector3.UP*.005,.053,.608)
    for k in pips:lamp(k,Vector3(.0,.0,.003),.037,.396)
    lamp(ferry,Vector3(-.004,.033,.017),.107,.554)
    incense=MultiMeshInstance3D.new()
    incense.name="Midsummer"
    incense.layers=LAYER
    incense.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mesh=MultiMesh.new()
    mesh.transform_format=MultiMesh.TRANSFORM_3D
    mesh.use_custom_data=true
    var quad=QuadMesh.new()
    quad.size=Vector2.ONE
    var glint=ShaderMaterial.new()
    glint.shader=AIR
    quad.material=glint
    mesh.mesh=quad
    mesh.instance_count=beams.size()+fireflies
    incense.multimesh=mesh
    base.add_child(incense)
func twilight(clock,sunset):
    incense.visible=sunset>.012
    if not incense.visible:return
    var mesh=incense.multimesh
    var shade=.68+.33*glow
    var i=0
    for beam in beams:
        if not beam[0].is_visible_in_tree():continue
        var point=base.to_local(beam[0].to_global(beam[1]))
        mesh.set_instance_transform(i,Transform3D(Basis(),point))
        mesh.set_instance_custom_data(i,Color(beam[2],sunset*shade*beam[3],.0,.414))
        i+=1
    if not dim:
        for j in fireflies:
            var t=j*9.532
            var u=clock*(.489+.264*sin(t*5.13))+t*1.669
            var a=t+clock*.063+.109*sin(u*.372)
            var p=around(a,.31+.151*sin(t*37.68)+.026*cos(u),.287+.124*sin(u*.652)+.016*sin(4.*u))
            var scale1=.4+.6*pow(.5+.5*sin(u*3.27),2.)
            mesh.set_instance_transform(i,Transform3D(Basis(),p))
            mesh.set_instance_custom_data(i,Color(.021+.027*scale1,sunset*scale1,1.,.277))
            i+=1
    mesh.visible_instance_count=i

func refresh(b):
    for k in rolls.size():
        for i in 2:rolls[k][i].visible=k<b.first_bake.size() and b.first_bake[k]==i
    for i in 5:pips[i].visible=b.departures&(1<<i)!=0
    var manifest=b.breakfast[1] if b.breakfast else []
    for i in 6:
        players[i].visible=not manifest.is_empty() and manifest[i]>0
    for i in bottles.size():bottles[i].visible=i<b.cellar.size()
    for i in bulbs.size():bulbs[i].visible=i<b.lantern
    badge[0].visible=b.departures!=0
    badge[1].visible=not manifest.is_empty()
    badge[2].visible=b.cellar.size()==7
    badge[3].visible=b.lantern>=8
    full=badge.all(func(it):return it.visible)
    sea.visible=full

func move_crank(angle):
    key.rotation.z=angle
func drive(pos,clock,evening=.0,running=true):
    var angle=TAU*pos/LEN
    var beat=angle*8.
    var energy=0.
    drum.rotation.x=angle
    if running:
        for note in notes:
            var age=pos-.001*note[0]
            if age<-.076:break
            if age>.464:continue
            energy=maxf(energy,smoothstep(-.05,.0,age)*(1.-smoothstep(.0,.264,age))*(.48+note[2]*.005))
    glow=energy
    for t in teeth:t.rotation.x=.038
    if running:
        for note in notes:
            var age=pos-.001*note[0]
            if age<-.111:break
            if age>.241:continue
            var hit=.069*smoothstep(-.111,.0,age) if age<.0 else .069*exp(-age*17.96)*cos(61.*age)
            teeth[int(note[1])].rotation.x+=hit
    for i in cogs.size():
        var mesh=cogs[i]
        var spin=angle*4.+(0. if i<2 else .13)
        var axis=atan2(.0073 if i>=2 else -.0073,.0359)
        mesh.rotation.y=spin if not i%2 else (27.*axis-16.*spin)/11.
    var turns=angle*(1. if badge[0].visible else .0)
    for i in train.size():
        var bearing=turns-1.323-.204*i
        var item=train[i]
        item.position=around(bearing,.32594,.03331)
        item.rotation.y=bearing
        for wheel1 in item.get_children():
            wheel1.rotation.z=-turns*.32594/.00716
    for i in 2:
        var h=turns-1.323-.204*(i+.5)
        couplers[i].position=around(h,.32424,.03331)
        couplers[i].rotation.y=h
    var moving=angle if badge[1].visible else .0
    tram.position=Vector3(-.03912*cos(moving*3.),.05921,-.00757)
    wheel.rotation.z=-moving*11.-.151
    for j in 7:
        var m=bottles[j]
        if m.visible:
            m.position.y=.03121+.01264*pow(maxf(.0,sin(beat-.94*j)),6.)
            m.rotation.z=.071*sin(beat*2.-.91*j)
    var swim=angle if bulbs[0].visible else .0
    whale.position=Vector3(.016-.0252*sin(swim*2.),.04973+.02127*sin(swim*6.-1.232),.0298)
    whale.rotation.z=-.253*cos(swim*6.-1.232)
    bell.rotation.z=.536*(.71+.233*energy)*sin(beat*1.75)
    var together=pow(.5-.5*cos(3.*angle),2.)
    mother.rotation.y=.321-.671*together
    girl.rotation.y=.34+.891*together
    girl.rotation.z=-.061*together+.076*energy
    mother.rotation.z=.104*together
    girl.position.y=.00027+.000576*together+.00113*energy
    mother.position.y=.00023+.001*together
    if full:
        var spin=angle-.123
        sea.position=around(spin,.3871,.1498)
        sea.rotation.y=spin
        ferry.position.y=.001+.00236*sin(angle*19.)
        ferry.rotation.z=.056*sin(angle*19.-.84)
        ferry.rotation.x=.042*cos(angle*17.)
    var smokestack=manor.transform*Vector3(.05497,.16479,-.01465)
    for k in 12:
        var cloud=steam[k]
        var locomotive=k>=6
        cloud.visible=running and (not locomotive or badge[0].visible)
        if not cloud.visible:continue
        var u=fposmod((angle/TAU)*(20. if locomotive else 11.)+(k%6)/6.,1.)
        var size=.027+(.829+u*(.9 if locomotive else 1.4))*smoothstep(.0,.191,u)*(1.-smoothstep(.597,1.,u))
        cloud.scale=Vector3.ONE*size*clampf(minf(pos,LEN-pos)*3.,.001,1.)
        if locomotive:
            var ray=turns-1.323-.232*u
            cloud.position=around(ray,.32594,.03331)+Vector3(.01846-.0082*u,.042+.0542*u,.0057*sin(u*6.28)*u).rotated(Vector3.UP,ray)
        else:
            cloud.position=smokestack+Vector3(-.017*u-.067*u*u,.0,.014*sin(11.*u+angle*4.)*u)
            cloud.position.y+=.11*u
    twilight(clock,evening)
    coat.set_shader_parameter("clock",clock)
    coat.set_shader_parameter("evening",evening)
    coat.set_shader_parameter("flash",energy)
    coat.set_shader_parameter("wind",angle*3.)
    coat.set_shader_parameter("selected",Vector3(.0,energy,.196))
func shoot(yaw,lean=.0,detail=.0,bench=.0,shift=.0,porch=.0):
    top.rotation.y=yaw
    var aim=EYE.lerp(Vector3(.0,.203,.188),detail)
    aim=aim.lerp(Vector3(.0,.104,.379),bench)
    var fov=25.51-detail*6.2-bench*5.41
    var radius=2.021-detail*.93-bench*1.118
    var height=.617+.052*detail+.218*bench
    radius=lerpf(radius,.678,porch)
    height=lerpf(height,.412,porch)
    fov=lerpf(fov,12.371,porch)
    aim=aim.lerp(Vector3(.0,.232,.079),porch)
    var line=Vector3(sin(lean)*cos(height),sin(height),cos(lean)*cos(height))
    var side=Vector3(cos(lean),.0,-sin(lean))
    aim+=side*shift*radius
    cam.position=aim+line*radius
    cam.fov=fov
    cam.look_at(root.global_position+aim,Vector3.UP)
func open(b):
    refresh(b)
    root.show()
    cam.make_current()
    shoot(.0)
    drive(.0,.0)
    move_crank(.0)
func hide(previous):
    root.hide()
    previous.make_current()
