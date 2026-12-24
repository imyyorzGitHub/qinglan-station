extends RefCounted
## The souvenirs remain on a physical shelf behind the train. Each is the
## actual prop from the outing. The child can take it down and play with it.
const CABINET=preload("res://assets/props/cabinet.glb")
const SITE=Vector3(3.18,1.209,-2.568)
const CAM=Vector3(3.18,1.571,-1.229)
const LOOK=Vector3(3.18,1.391,-2.39)
const CLOSE=Vector3(3.18,1.492,-1.827)
const POSITIONS=[-.57915,-.19305,.19305,.57915]
const INVITE=["第二天，阿浦约我去水车边的池塘。","第三天，和阿穗去杏林看花雨。","第四天，顾先生要把风车搬进市集。","第五天，妈妈说要带我去码头看星星。"]
const AFTER=["野餐日，收店后去水车旁的池塘。","杏花会，和阿穗去杏林接花。","赶集日，陪顾先生一起修风车。","长夏节，妈妈会在码头等我。"]
const STORY=["蜡纸上还有一点黄油的香气。","我一低头，帽檐上就下起一阵小雨。","顾先生把摊顶的大风车，做成了掌心这么小。","把它留在阁楼里，妈妈出海就有两盏灯了。"]
const AGAIN=["阿浦还没给这艘船取名字。就叫甜卷号吧。","外婆说像她小时候，新裙子上那一圈。","每次转到红色那一面，麦粒就伸爪子。","一盏挂在码头，一盏在家里。"]
const GOLD=["四份野餐，船队一个也没落下。","六颗杏核，一个也没浪费。","四架风车，四家摊位都开张了。","十五盏灯，从街口一直亮到海上。"]
const ACTION=["吹一口气","摇一摇","转风车","点亮它"]
const SFX=["letter","flutter","flap","tinkle"]
var room:
    get: return g.loft
var g
var b
var cabinet
var keeps=[]
var ribbons=[]
var glints=[]
var petals=[]
var fan
var lamp
var alive=.0
var choice=0
var held=false
var lift=.0
var yaw=.0
var tilt=.0
var spin=.0
var age=.0
var fx=.0
var repeats=0
var hidden=false
var lit=false
var sparkle=.0
var slant=.0
var active=false
func setup(a):
    g=a.g
    b=g.book
    for resource in [CABINET,g.fairs.SUMMER,g.fairs.PRESSED,g.fairs.MARKET.MODELS,g.fairs.LASTNIGHT.NIGHT]:
        a.kit.read(resource)
    cabinet=a.prop("Curios",SITE,.0,1.,null,true)
    for j in 4:
        var hub=Node3D.new()
        hub.name="Memory"+str(j)
        a.place.add_child(hub)
        keeps.append(hub)
        var seal=SITE+Vector3(POSITIONS[j],-.024,.259)
        ribbons.append(a.prop("Gilt",seal,.0,1.,null,true))
    var boat=a.prop("Fold0",Vector3(.0,-.096,.0),1.316,.459,keeps[0],true)
    boat.rotation.z=-.022
    var crown=a.prop("Circlet",Vector3(.0,.014,.0),.0,.591,keeps[1],true)
    crown.rotation.x=1.277
    var stick=a.prop("Swizzle",Vector3(.0,-.121,.0),.0,.717,keeps[2],true)
    fan=a.prop("Whirl1",Vector3(.0,.362,.047),.0,1.319,stick,true)
    lamp=a.prop("Starlight",Vector3(.0,-.122,.0),.176,.932,keeps[3],true)
    for j in 17:
        var speck=a.prop("Duststar",Vector3.ZERO,.0,.5,null,true)
        speck.hide()
        glints.append(speck)
        if j<12:
            var petal=a.prop("Catch"+str(j%3),Vector3.ZERO,.0,.22,null,true)
            petal.hide()
            petals.append(petal)
    reset_items()
func reset_items():
    for j in 4:
        var thing=keeps[j]
        thing.position=pedestal(j)
        thing.scale=Vector3.ONE
        thing.rotation=Vector3.ZERO
        thing.visible=exists(j)
        ribbons[j].visible=gold(j)
    for n in glints+petals: n.hide()
    held=false
    lift=.0
    yaw=.0
    spin=.0
    tilt=.0
    lit=false
    fx=.0
    alive=.0
    sparkle=.0
    slant=.0
    hidden=false
    repeats=0
    glow(.0)
func glow(value):
    for coat in room.coats.values():
        coat.set_shader_parameter("shelf_light",value)
        coat.set_shader_parameter("inspecting",lift)
func pedestal(j):
    return SITE+Vector3(POSITIONS[j],.134,.137)
func exists(j):
    return (b.keepsakes&(1<<j))!=0
func gold(j):
    return (b.golden&(1<<j))!=0
func remark():
    if not exists(choice):
        if b.day<choice+2: return INVITE[choice]
        return AFTER[choice]
    if held and repeats>0: return AGAIN[choice] if not gold(choice) or repeats%2==0 else GOLD[choice]
    return STORY[choice]
func begin():
    active=true
    reset_items()
    choice=posmod(b.outing-2,5) if b.keepsakes>0 else 0
    if choice>3 or not exists(choice): choice=0
    room.still=.0
    room.rail.desk.hide()
    g.state("shelf")
    g.fade=.479
    compose()
    g.sound.play("letter",-2.,.88)
func compose():
    var view=g.lens.cam.get_viewport().get_visible_rect().size
    var ratio=view.x/view.y
    var width=maxf(55.459,rad_to_deg(2.*atan(.825/maxf(.631,ratio))))
    room.pose(CAM,LOOK,width,.0)
func leave():
    if not active: return
    active=false
    reset_items()
    room.rail.desk.show()
    g.fade=.561
func back():
    if held:
        held=false
        lit=false
        repeats=0
        fx=.0
        g.sound.play("thud",-5.)
        return
    leave()
    room.resume(.0)
func select(j,take_now=false):
    if held or lift>.01: return
    choice=posmod(j,4)
    if take_now:
        take()
    else:
        g.sound.play("stamp",-6.,1.12)
func take():
    if lift>.01 and not held: return
    if not exists(choice):
        g.sound.play("letter",-4.,.973)
        slant=.637
        return
    if held: play();return
    held=true
    fx=.0
    repeats=0
    tilt=.0
    yaw=.0
    spin=.0
    age=.0
    g.sound.play("letter",.0,1.02)
func play():
    if not held or lift<.439 or fx>1.573: return
    lit=true if choice!=3 else not lit
    repeats+=1
    fx=1.97
    g.sound.play(SFX[choice],2.1,1.029)
    if choice==2: spin=maxf(spin,1.1)
    if choice==3 and not lit: g.sound.play("thud",-4.,1.17)
func touch(p):
    if held: play();return
    if lift>.0: return
    var cam=g.lens.cam
    var size=cam.get_viewport().get_visible_rect().size
    var best=-1
    var dist=size.y*.181
    for j in 4:
        var delta=cam.unproject_position(keeps[j].global_position)-p
        var nearby=Vector2(delta.x,.778*delta.y).length()
        if nearby<dist: best=j;dist=nearby
    if best>=0: select(best,true)
func turn(v):
    if not held: return
    yaw+=v.x*.00913
    tilt=clampf(tilt-v.y*.00571,-.797,.796)
    spin=clampf(v.x*.164,-3.84,3.84)
func key(code):
    if code==KEY_P: g.picture()
    elif code==KEY_H: hidden=not hidden
    elif code in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER,KEY_E,KEY_F]: take()
    elif code==KEY_R:
        if held: back()
        else: select(choice+1)
    elif code in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:
        var delta=-1 if code in [KEY_A,KEY_LEFT] else 1
        if held: turn(Vector2(delta*30.,.0))
        elif lift<=.0: select(choice+delta)
    elif code>=KEY_1 and code<=KEY_4 and lift<=.0:
        select(code-KEY_1,true)
func sprays(dt):
    var t=1.97-fx
    var scaled=lift*(1.-.61*float(g.prefs.reduced))
    for j in 17:
        var k=t*1.07-.113*(j%8)
        var p=glints[j]
        p.visible=fx>.0 and k>.0 and k<1. and choice!=1 and lift>.01 and (choice!=3 or lit)
        if not p.visible: continue
        var phi=2.37*j+k*.554
        var path=Vector3(cos(phi),sin(phi),.0)
        if choice==0:
            path.x=1.-k*1.831
            path.y=-.481+.166*sin(6.*k+j)
        p.position=CLOSE+path*(.139+.087*k)+Vector3.UP*(.057*k)
        p.rotation.z=.74*t+1.817*j
        p.scale=Vector3.ONE*maxf(.001,scaled*sin(k*PI)*(.38+.347*sin(1.86*j)))
    for j in petals.size():
        var p=petals[j]
        var k=.88*t-.106*(j%6)
        p.visible=fx>.0 and k>.0 and k<1. and choice==1 and lift>.01
        if not p.visible: continue
        p.position=CLOSE+Vector3(.181*sin(3.1*j+2.31*k)+.079*cos(j),.219-.497*k,.013+.074*sin(j+.49*k))
        p.rotation=Vector3(.81*t+2.336*j,1.47*k+j,.39*t+1.463*j)
        p.scale=Vector3.ONE*maxf(.001,scaled*(.207+.144*sin(1.86*j))*sin(PI*k))
func tick(dt):
    fan.rotation.z-=dt*(.163+(.36+.281*sin(room.age))*(1. if active else .31))
    if not active: return
    slant=maxf(.0,slant-dt)
    age+=dt
    lift=move_toward(lift,1. if held else .0,dt*(5.47 if g.prefs.reduced else 2.63))
    var u=smoothstep(.0,1.,lift)
    fx=maxf(.0,fx-dt)
    var joy=sin((1.97-fx)*PI/1.97)
    var motion=.206 if g.prefs.reduced else 1.
    if held:
        var d=g.hands.movement()
        yaw+=d.x*dt*2.29
        tilt=clampf(tilt-d.y*dt,-.797,.796)
    yaw+=spin*dt
    spin=lerpf(spin,.0,1.-exp(-dt*5.8))
    var n=keeps[choice]
    var pos=pedestal(choice)
    var lift_off=sin(u*PI)
    var centre=CLOSE-Vector3.UP*[.0,.0,.041,.026][choice]
    n.position=pos.lerp(centre,u)+Vector3(.0,.053,.108)*lift_off
    n.position.y+=.0052*sin(age*3.07)*u*motion
    var pose=Vector3(tilt+.05,yaw+.036*sin(room.age),.0)
    if choice==0:
        pose.z=motion*(.116*sin(4.18*age)+.207*joy*sin(fx*9.42))
        pose.x+=.217
        n.position.x-=.09*joy*motion
    if choice==1: pose.z=motion*.424*joy*sin(fx*13.52)
    if choice==2: fan.rotation.z-=dt*fx*8.18*motion
    if choice==3:
        alive=lerpf(alive,1. if lit else .0,1.-exp(-dt*6.49))
        pose.y+=.18
    n.rotation=pose*u
    n.scale=Vector3.ONE*lerpf(1.,[1.114,1.073,.791,.863][choice],u)
    glow(alive*u)
    sprays(dt)
