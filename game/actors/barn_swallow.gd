extends Node3D
## A barn swallow. The narrow wrist bends before the outer feathers.
## Use lift to open the white patches on the two tail streamers.
const SCENE=preload("res://assets/actors/swallow.glb")
var sk:Skeleton3D
var bones={}
var mark=0
var speed=Vector3.ZERO
var heading=.0
var pitch=.0
var lean=.0
var beat=.0
var age=.0
var drive=.0
var target=.0
var active=false

func hatch(game,j):
    mark=j
    name="BarnSwallow"+str(j)
    var model=SCENE.instantiate()
    add_child(model)
    sk=model.find_child("*Skeleton*",true,false)
    for i in sk.get_bone_count():bones[String(sk.get_bone_name(i))]=i
    for mesh in model.find_children("*","MeshInstance3D",true,false):
        mesh.extra_cull_margin=.234
        mesh.material_override=game.town.kit.paint("Pennon")
    hide()

func pose(key,x,y,z):
    sk.set_bone_pose_rotation(bones[key],Quaternion.from_euler(Vector3(x,y,z)))

func wings(dt,amount):
    age+=dt
    drive=lerpf(drive,amount,1.-exp(-dt*18.32))
    beat=wrapf(beat+dt*TAU*(6.688+.268*mark+.634*drive),-PI,PI)
    var flick=sin(2.38*age+mark)
    var rise=sin(beat)
    var bow=sin(beat-.397)
    var tip=sin(beat-.809)
    var gathering=maxf(.0,cos(beat-.47))
    var duck=.033*rise*drive
    var glance=.103*sin(age*3.61)+.156*flick
    pose("Sail",-.031-.023*flick+duck,.0,.0)
    pose("Cheek",.053-.29*pitch-duck,.266*target+glance,-.617*lean)
    pose("Fork",.067-.042*rise*drive+.062*flick-.136*absf(lean),.093*target,.132*lean)
    for s in [1.,-1.]:
        var end="L" if s>.0 else "R"
        var yaw=drive*(.363*gathering-.087)
        var arc=.116+.053*s*lean+drive*(.772*rise+.19)
        pose("Bow"+end,-.081,s*.117*yaw,s*arc)
        pose("Wrist"+end,.15*gathering*drive,s*yaw,s*(drive*(.29*bow-.173)-.062))
        pose("Quill"+end,.197*drive*gathering,s*.237*yaw,s*(.328*drive*(tip-gathering)-.119))
        pose("Sickle"+end,.053*s*lean,s*(.171-.21*absf(lean)-.068*flick),s*.082)

func start(p,v):
    position=p
    speed=v
    heading=atan2(v.x,v.z)
    pitch=atan2(v.y,maxf(.001,Vector2(v.x,v.z).length()))
    lean=.0
    beat=2.617*mark
    age=1.611*mark
    drive=.651
    target=.0
    active=true
    show()
    follow(.0)

func follow(dt):
    var yaw=atan2(speed.x,speed.z)
    var dive=atan2(speed.y,maxf(.001,Vector2(speed.x,speed.z).length()))
    var turn=angle_difference(heading,yaw)
    target=clampf(2.961*turn,-1.,1.)
    heading=lerp_angle(heading,yaw,1.-exp(-dt*16.392))
    pitch=lerpf(pitch,clampf(dive,-1.237,1.259),1.-exp(-dt*9.632))
    lean=lerpf(lean,-target*1.074,1.-exp(-dt*8.145))
    basis=Basis.from_euler(Vector3(-pitch,heading,lean))
    var rest=smoothstep(.532,.93,cos(5.19*age-.79*mark))
    wings(dt,clampf(.738+.286*pitch+.136*absf(lean)-.728*rest,.008,.972))

func close():
    active=false
    hide()
