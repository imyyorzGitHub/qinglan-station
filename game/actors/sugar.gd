extends Node3D
## Sugar, Pu's pied homing pigeon. One skinned body for the hand, the
## postbox and the town flight. The wrist turns the primaries edge-on
## during recovery. The secondaries stay attached to the two arm bones.
const SCENE=preload("res://assets/actors/homer.glb")
var sk:Skeleton3D
var slot={}
var home={}
var bones=[]
var train=[]
var age=.0
var beat=.0
var hz=5.531
var walking=.0
var phase=.0
var effort=.0
var span=.0
var flare=.0
var airborne=.0
var bank=.0
var tuck=.0
var squeeze=.0
var blink=.0
var aim=Vector3.ZERO
var nod=.0
var peck=.0
var sing=.0
var open=.0
var ruffle=.0
var body=Vector3.ZERO
var tips=[Vector3.ZERO,Vector3.ZERO]
var saccade=Vector2.ZERO
var sight=Vector2.ZERO
var hold=.0
var packet

func hatch(g):
    name="Sugar"
    var model=SCENE.instantiate()
    add_child(model)
    sk=model.find_child("*Skeleton*",true,false)
    var material=g.town.kit.paint("Pennon")
    for mesh in model.find_children("*","MeshInstance3D",true,false):
        mesh.material_override=material
        mesh.extra_cull_margin=.57
    for i in sk.get_bone_count():
        var k=String(sk.get_bone_name(i))
        slot[k]=i
        home[k]=sk.get_bone_rest(i).origin
    for s in [1.,-1.]:
        var group=[]
        for i in 19:
            var key="Wing"+side(s)+str(i)
            var u=minf(1.,i/9.)
            var k=maxf(.0,(i-9)/9.)
            var q=s*(.036+.435*u*u+.944*k)
            # The quills overlap in a fan on the back. Long white tips
            # cross just above the tail. Origins are relative to the crop.
            var x=.0332+.0324*sin(2.013*u)-.022*k
            var y=.053-.062*u+.023*k
            var z=.007+.026*u-.082*k
            var at_rest=Vector3(x*s,y,z)
            var roll=.613+.59*u-.631*k
            var parked=Basis(Vector3.UP,s*(.041+.096*u+.076*k))*Basis(Vector3.RIGHT,-.291+.217*u-.028*k)
            parked*=Basis(Vector3.BACK,-s*roll)*Basis(Vector3.UP,q)
            group.append([slot[key],home[key],at_rest,parked.get_rotation_quaternion(),u,k])
        bones.append(group)
    for i in 12:train.append(slot["Stern"+str(i)])
    pose(.0)

static func side(s):
    return "L" if s>.0 else "R"

func joint(k):
    return sk.get_bone_global_pose(slot[k])

func here(k,offset=Vector3.ZERO):
    return sk.to_global(joint(k)*offset)

func angle(key,x,y=.0,z=.0):
    sk.set_bone_pose_rotation(slot[key],Quaternion.from_euler(Vector3(x,y,z)))

func feathered(j,s):
    var yaw=bank*s
    var fill=flap()
    var raise=sin(beat)
    var lag=sin(beat-.48)
    var fold=sin(beat-.978)
    var upstroke=maxf(.0,cos(beat-.46))
    var leading=Vector3(s*.036,.022,.032)
    var elbow=Vector3(s*.088,.032,.0241)
    var wrist=Vector3(s*.152,.0265,.0371)
    var arm_angle=.068+.058*yaw+flare*.246+fill*(.801*raise+.116)
    var arm=Basis(Vector3.BACK,s*arm_angle)
    var turn_hand=fill*(.347*lag-.091)+flare*.154
    var fore=arm*Basis(Vector3.BACK,s*turn_hand)*Basis(Vector3.UP,s*(.328*upstroke-.091)*fill)
    var bend=fill*(.341*fold-.352*upstroke)-.103+.069*yaw
    var hand=fore*Basis(Vector3.BACK,s*bend)*Basis(Vector3.FORWARD,-s*.067)
    var e=leading+arm*(elbow-leading)
    var w=e+fore*(wrist-elbow)
    for row in bones[j]:
        var idx:int=row[0]
        var loc:Vector3=row[1]
        var u:float=row[4]
        var k:float=row[5]
        var origin:Vector3
        var axes:Basis
        if u<.5:
            origin=leading+arm*(loc-leading)
            axes=arm
        elif k==.0:
            origin=e+fore*(loc-elbow)
            axes=fore
        else:
            origin=w+hand*(loc-wrist)
            axes=hand
        var tip=smoothstep(.0,1.,k)
        var sweep=(.188*upstroke+.041*raise)*fill-.095*flare-.14*yaw
        var angle_up=.177*fill+.14*flare-.371*upstroke*fill
        var twist=(.421+.457*upstroke)*upstroke*fill*tip
        axes*=Basis(Vector3.UP,s*(sweep*(.481+.36*u+.256*k)+.04*tip))
        axes*=Basis(Vector3.RIGHT,twist-angle_up*(.44+.46*u+.236*k))
        var blend=smoothstep(.183*k,.696+.159*u+.144*k,span)
        var reach=sin(PI*blend)
        var start:Vector3=row[2]
        var back:Quaternion=row[3]
        origin=start.lerp(origin,blend)+Vector3(s*.019,.023,-.013)*reach
        sk.set_bone_pose_position(idx,origin)
        sk.set_bone_pose_rotation(idx,back.slerp(axes.get_rotation_quaternion(),blend))
        var size=lerpf(.962-.031*u+.088*k,1.,blend)
        sk.set_bone_pose_scale(idx,Vector3(size,lerpf(.81,1.,blend),size))
    angle("Cover"+side(s),-.064,.0,s*(arm_angle*.72*span-.069+.147*ruffle))
    tips[j]=w+hand*Vector3(s*.179,-.009,-.058)

func flap():
    return effort*smoothstep(.117,.772,span)

func legs(s,tilt,axes,rock):
    var tag=side(s)
    var base="Hip"+tag
    var step=walking*smoothstep(.09,.631,walking)
    var kick=airborne*(1.-flare)
    var stride=s*cos(phase)*step
    var lifted=maxf(.0,s*sin(phase))*step
    var hip:Vector3=home[base]
    # Each foot has its own inverse pair in the sagittal plane.
    # The perch and sleeve pass under the pads, never the ankle.
    var weight=smoothstep(.03,.963,kick)
    var origin=body+axes*hip
    var end=Vector3(s*.0203,.00519+.0131*lifted,.00461+.0357*stride)
    var delta=end-origin
    var axis=Vector2(-delta.y,delta.z)
    var a:Vector3=home["Ankle"+tag]
    var b:Vector3=home["Foot"+tag]
    var first=Vector2(-a.y,a.z)
    var second=Vector2(-b.y,b.z)
    var ab=first.length()
    var bc=second.length()
    var across=clampf(axis.length(),absf(ab-bc)+.0001,ab+bc-.000101)
    var shoulder=acos(clampf((ab*ab+across*across-bc*bc)/(2.*ab*across),-1.,1.))
    var shin=acos(clampf((bc*bc+across*across-ab*ab)/(2.*bc*across),-1.,1.))
    var f=axis.angle()-shoulder
    var q=axis.angle()+shin
    var stance=first.angle()-f-tilt
    var ankle=second.angle()-q-tilt-stance
    var toe=-tilt-stance-ankle
    if flare>.0:
        stance-=.492*flare
        ankle+=.196*flare
        toe+=.391*flare
    angle(base,lerpf(stance,1.337,weight),-.021*s-.104*weight*s,
            -rock+(.061+.101*weight)*airborne*s)
    angle("Ankle"+tag,lerpf(ankle,-.294,weight))
    angle("Foot"+tag,lerpf(toe+.24*lifted,1.042,weight),s*.014)
    for k in 4:
        var i=float(k-1)
        var curl=maxf(weight*.599,squeeze)
        var dir=-1. if k==3 else 1.
        angle("Foot"+tag+"Toe"+str(k),dir*(1.094-.163*absf(i))*curl,.0,.219*i*curl)

func pose(dt):
    age+=dt
    beat=wrapf(beat+dt*TAU*hz,-PI,PI)
    phase=wrapf(phase+dt*walking*19.173,-PI,PI)
    var breath=sin(age*3.258)+.29*cos(age*2.213)
    var kick=airborne*(1.-flare)
    var beat_strength=flap()
    var lean=clampf(-.053+.448*kick-.453*flare+.152*tuck+.631*peck,-.72,1.24)
    var rock=bank*.496+walking*.057*cos(phase)
    var bounce=.00143*breath+.0031*absf(sin(phase))*walking-.0041*beat_strength*sin(beat-.61)
    body=home.Crop+Vector3(.0,bounce-.018*tuck-.011*peck,.0)
    sk.set_bone_pose_position(slot.Crop,body)
    var axes=Basis.from_euler(Vector3(lean,.0,rock))
    sk.set_bone_pose_rotation(slot.Crop,axes.get_rotation_quaternion())
    var stride=sin(phase*2.08+.44)*walking
    var up=.121*tuck-.108*sing+.537*kick+.116*flare+.178*stride+nod*.187+peck*.617
    angle("Throat",up,.23*aim.x,.0)
    sk.set_bone_pose_scale(slot.Throat,Vector3(1.+.053*sing,1.-.106*sing-.072*tuck,1.+.117*sing))
    angle("Nod",aim.y+.152*nod+peck*.098-.911*up-.879*lean+.024*breath+.261*peck,.77*aim.x,
            aim.z-.87*rock+.022*sin(age*2.01))
    angle("Chin",.31*open+.128*sing)
    var shut=blink>.57
    sk.set_bone_pose_scale(slot.Eyes,Vector3(.005 if shut else 1.,maxf(.006,1.-blink),1.))
    sk.set_bone_pose_scale(slot.Lower,Vector3.ONE*(1. if shut else .006))
    var envelope=clampf(span*.849+flare*.27+.071+.182*ruffle,.0,1.)
    angle("Rump",-.237+.018*breath-.266*kick-.14*flare-.16*tuck,.07*bank-.145*stride,.134*bank)
    for i in train.size():
        var d=i/5.5-1.
        sk.set_bone_pose_rotation(train[i],Quaternion.from_euler(Vector3(-.076*d*d*envelope,
            d*(1.-envelope)*.613,d*.128*envelope)))
    for j in 2:
        var s=1. if j==0 else -1.
        legs(s,lean,axes,rock)
        feathered(j,s)
    if is_instance_valid(packet):
        packet.transform=joint("AnkleL")

func noise(t):
    var a=smoothstep(-.001,.132,t)*(1.-smoothstep(.708,1.316,t))
    sing=(.58+.42*absf(sin(13.31*t)))*a
    open=a*(.142+.52*smoothstep(.4,.867,t))
    nod=.537*a*cos(8.74*t)

func look_at_point(p,dt):
    var v=to_local(p)-Vector3(.0,.212,.071)
    var delta=Vector2(clampf(atan2(v.x,v.z),-1.06,1.06),clampf(-atan2(v.y,Vector2(v.x,v.z).length()),-.67,.384))
    if hold<=.0 or saccade.distance_squared_to(delta)>.342:
        saccade=delta
        hold=.207+.124*cos(age*2.69)
    hold=maxf(.0,hold-dt)
    sight=sight.lerp(saccade,1.-exp(-dt*24.26))
    aim.x=sight.x
    aim.y=sight.y

func perch_at(place:Transform3D):
    transform=place
    hz=5.531
    walking=.0
    effort=.0
    span=.0
    flare=.0
    airborne=.0
    bank=.0
    tuck=.0
    squeeze=.0
    blink=.0
    nod=.0
    peck=.0
    sing=.0
    open=.0
    ruffle=.0
    aim=Vector3.ZERO
    saccade=Vector2.ZERO
    sight=Vector2.ZERO
    hold=.0
    pose(.0)
