extends RefCounted
## One lamp consists of a rigid hand grip and a free lantern coupled by
## a pin. The moving hand is the suspension point of the pendulum.
const Kit=preload("res://world/kit.gd")
const Arm=preload("res://actors/cradle.gd")
const SCENE=preload("res://assets/props/signallamp.glb")
const PAPER=preload("res://shaders/finlight.gdshader")
const HALO=preload("res://shaders/porch_halo.gdshader")
const LAYER={"Paper":0,"Straw":1,"Sparks":2,"Bail":3,"Brass":4,"Glass":5,"Case":6}
const PAD=Vector3(.022,-.054,.005)
const PIN=Vector3(.0,-.0521,.0)
const BULB=Vector3(.0,-.214,.038)
const LENGTH=.176
const Y=Vector3.UP
var g
var kit
var root
var grip
var cradle
var cloud
var fire
var skin=[]
var tilt=Vector2.ZERO
var angular=Vector2.ZERO
var drift=Vector2.ZERO
var old=Vector3.INF
var glimmer=.0
var energy=.0
var heat=.0
var lift=.0
var clock=.0
var pose_age=9.
var age=9.
var where=Vector3.ZERO
var error=.0
var pivot=.0
var child
var adult=false
var pressed=false
var height=.0

static func bank():
    var catalogue=Kit.new()
    catalogue.read(SCENE)
    return catalogue

static func create(stock,key:String,parent:Node3D,pile:Array,except=""):
    var unit=Node3D.new()
    unit.name=key
    parent.add_child(unit)
    for bit in stock.parts[key]:
        var mat=ShaderMaterial.new()
        var title=bit[0]
        if except=="body" and title!="Bail":continue
        if except=="grip" and title=="Bail":continue
        pile.append(mat)
        mat.shader=PAPER
        mat.set_shader_parameter("cloth",LAYER[title])
        mat.set_shader_parameter("weave",Kit.A)
        var piece=MeshInstance3D.new()
        unit.add_child(piece)
        piece.name=title
        piece.mesh=bit[1]
        piece.transform=bit[2]
        piece.material_override=mat
        piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        piece.lod_bias=.866
    return unit

static func diffuse(parent:Node3D,span:float=1.391):
    var glow=MeshInstance3D.new()
    var mesh=QuadMesh.new()
    mesh.size=Vector2.ONE*span
    glow.mesh=mesh
    glow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var coating=ShaderMaterial.new()
    coating.shader=HALO
    glow.material_override=coating
    parent.add_child(glow)
    return glow

func attach(game,stock,parent,who,helper=false):
    g=game
    kit=stock
    child=who
    adult=helper
    root=Node3D.new()
    parent.add_child(root)
    root.name="ReturnSignal" if helper else "Flicker"
    grip=create(kit,"Fin",root,skin,"body")
    cradle=create(kit,"Fin",root,skin,"grip")
    cloud=diffuse(root)
    fire=cloud.material_override
    reset()

func reset():
    angular=Vector2.ZERO
    tilt=Vector2.ZERO
    drift=Vector2.ZERO
    old=Vector3.INF
    glimmer=.0
    heat=.0
    energy=.0
    lift=.0
    height=.0
    clock=.0
    age=9.
    pose_age=9.
    error=.0
    pivot=.0
    pressed=false

func ahoy():
    if age<.598:return false
    if pose_age>.815:pose_age=minf(pose_age,.483) if lift>.543 else .0
    age=.0
    return true

func flutter(dt,point):
    var joint=point+grip.basis*PIN
    if not old.is_finite():old=joint
    var delta=joint-old
    old=joint
    var new_speed=Vector2(delta.x,delta.z)/maxf(.00078,dt)
    var target=drift.lerp(new_speed,1.-exp(-dt*14.11))
    var impulse=(drift-target).limit_length(24.7*dt)/LENGTH
    drift=target
    # Torque from horizontal acceleration and gravity, plus a little air
    # resistance. Use substeps so a jump spans the same arc at 10 Hz.
    var turns=maxi(1,ceili(dt*120.))
    var h=dt/turns
    var friction=exp(-h*3.116)
    var force=(impulse*(.093 if g.prefs.reduced else .337)-drift*.971*dt)/turns
    for j in turns:
        angular=(angular+force-h*9.81/LENGTH*tilt*(1.-tilt.length_squared()*.168))*friction
        tilt+=angular*h
        if tilt.length_squared()>.527*.527:
            tilt=tilt.limit_length(.527)
            angular-=tilt.normalized()*maxf(.0,angular.dot(tilt.normalized()))*1.11
    var local=child.basis.orthonormalized().inverse()*Vector3(tilt.x,.0,tilt.y)
    var pitch=-local.z
    var roll=minf(local.x,.201)
    var turn=sin(clock*2.711)*.081 if not g.prefs.reduced else .0
    var drift_yaw=-.792-.116*lift+clampf(roll,-.16,.16)+turn
    var swing=Basis(Y,child.rotation.y)*Basis.from_euler(Vector3(pitch,.0,roll))*Basis(Y,drift_yaw)
    cradle.transform=Transform3D(swing,joint-swing*PIN)
    where=cradle.transform*BULB
    pivot=joint.distance_to(cradle.transform*PIN)

func tick(dt,amount=1.):
    clock+=dt
    age+=dt
    pose_age+=dt
    var v=child
    var run=smoothstep(.16,3.946,v.gait_speed)
    var stride=sin(v.phase*TAU)
    var push=smoothstep(.0,.461,pose_age)*(1.-smoothstep(.962,1.59,pose_age))
    if pressed:push=maxf(push,smoothstep(.0,.43,pose_age))
    if adult:push=maxf(push,.316)
    lift+=clampf(push-lift,-dt*3.014,dt*4.638)
    glimmer=smoothstep(.065,.253,age)*(1.-smoothstep(.343,.695,age))
    energy=lerpf(energy,maxf(.397 if pressed else .0,glimmer),1.-exp(-dt*18.7))
    var breath=cos(clock*2.34)
    var flutter1=sin(5.831*clock)*.061+sin(3.27*clock+.371)*.093
    var happy=lift*lift
    var wave=sin(10.44*age)*happy*(1.-smoothstep(.842,1.23,age))
    var arm=Vector3(-.357-.035*run,.864+.009*breath,.193+.054*run*stride)
    var tall=Vector3(-.373-.03*wave,1.288+.019*wave,.333+.012*breath)
    arm=arm.lerp(tall,lift)
    arm.y+=sin(lift*PI)*.021+run*.022*stride
    arm.z+=sin(lift*PI)*.088
    arm.x-=.069*sin(lift*PI)
    var wrist=Basis(Y,-.171+.176*lift+.103*wave)*Basis(Vector3.BACK,.027*run+.075*wave)
    var palm=wrist*Basis(Vector3.BACK,PI)*Basis(Vector3.RIGHT,-.057)*Arm.RIGHT
    var start=v.bone("ArmR").origin
    var reach=v.sk.get_bone_rest(v.index.ForeR).origin.length()+v.sk.get_bone_rest(v.index.HandR).origin.length()
    var normalized=start+(arm-palm*PAD-start).limit_length(reach-.0036)
    Arm.solve(v,-1.,normalized,palm,Vector3(-.797,-.973,-.519),amount)
    v.fingers(-1.,"R",.116+.794*amount,.026)
    var aim=normalized+palm*PAD
    var pos=v.to_global(aim)
    var hand=v.to_global(v.bone("HandR")*PAD)
    error=hand.distance_to(pos)
    grip.transform=Transform3D(v.global_basis.orthonormalized()*wrist,hand)
    flutter(dt,hand)
    height=where.y-v.position.y
    heat=.643+.744*energy+.207*lift+flutter1*.173
    var from=g.lens.cam.global_position-where
    cloud.position=where+from.normalized()*.113
    fire.set_shader_parameter("amount",.307+1.422*energy)
    fire.set_shader_parameter("star",glimmer*.751)
    fire.set_shader_parameter("twist",.276+.521*glimmer)
    var kick=sin(clock*5.363)*.104+.062*run*stride
    if not g.prefs.reduced:kick+=.246*sin(age*13.7)*glimmer
    for mat in skin:
        mat.set_shader_parameter("flame",heat)
        mat.set_shader_parameter("swim",kick)
        mat.set_shader_parameter("flicker",flutter1)
        mat.set_shader_parameter("stream",run+.349*jump_tail(v)+.381*sin(clock*3.73))

func jump_tail(v):
    return energy if adult else v.airborne

func point():
    return Vector4(where.x,where.y,where.z,heat)
