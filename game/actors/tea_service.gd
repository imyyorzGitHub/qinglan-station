extends RefCounted
## The lit set is always computed from the table coordinates. Carrying
## a lamp changes a separate preview, never the saved arrangement.
const Plan=preload("res://systems/lamps.gd")
const HAZE=preload("res://shaders/tea_haze.gdshader")
const GLAZE=["f39b45","347594","54a487","bd5861","39738d","ed7649","c44636","e87339"]
const HANDLE=Vector3(.0,.426,.0)
const SOCKET=Vector3(-.086,.043,.0)
const STAND=Vector3(-.776,.0,2.146)
const DECK=.688
var lamps=[]
var glints=[]
var glass=[]
var cups=[]
var broth=[]
var haze=[]
var petals=[]
var plates=[]
var cakes=[]
var keeps=[]
var trolley
var last_boat
var seal
var cart_shadow
const BELL=Vector3(.527,.821,.125)
var wicks=[.0,.0,.0]
var awake=[.0,.0,.0]
var marks=[.0,.0,.0,.0,.0,.0,.0,.0]
var hot=0
var anticipated=0

static func rest(i:int):
    return Plan.xyz(Plan.CUPS[i],Plan.TRAY+.0125)
static func at_pad(i:int):
    return Plan.xyz(Plan.PADS[i],Plan.BRASS+.004)
static func aligned(i:int):
    return PI*.391 if i<3 else -PI*.391 if i>5 else .0
static func shelf(i:int):
    return STAND+Vector3((i-1)*.396,DECK,.0)

func imprint(parent,at,w,h,effect:int,seed1=.0):
    var v=MeshInstance3D.new()
    var picture=QuadMesh.new()
    picture.size=Vector2(w,h)
    v.mesh=picture
    parent.add_child(v)
    v.position=at
    if effect==2:v.rotation.x=-PI*.5
    v.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var m=ShaderMaterial.new()
    v.material_override=m
    m.shader=HAZE
    m.set_shader_parameter("effect",effect)
    m.set_shader_parameter("lit",1.)
    m.set_shader_parameter("seed",seed1)
    return v

func arrange(row):
    for i in 3:
        var slot=row[i] if i<row.size() else -1
        var on=slot>=0
        lamps[i].position=at_pad(slot) if on else shelf(i)
        lamps[i].rotation=Vector3.UP*(aligned(slot) if on else (1-i)*.167)
        wicks[i]=1. if on else .0
    hot=0
    for p in row:
        if p>=0:hot|=Plan.mask(p)

func reset_tea(i):
    cups[i].transform=Transform3D(Basis(Vector3.UP,Plan.angle(i)),rest(i))
    broth[i].position=Vector3.UP*.0621
    broth[i].basis=Basis.IDENTITY

func attach(r):
    trolley=r.make("Porter",STAND)
    cart_shadow=imprint(trolley,Vector3.UP*.011,1.806,.92,2)
    last_boat=r.make("LastBoat",BELL,.0,1.,trolley)
    for i in 3:
        var v=r.make("Harbour"+str(i),shelf(i),.0,1.,null,["Lens","Enamel"])
        lamps.append(v)
        glass.append(v.get_node("Lens").material_override)
        glints.append(imprint(v,Vector3(.0,.156,.0),1.12,1.12,0))
    for i in 8:
        var pos=Plan.xyz(Plan.CUPS[i],Plan.TRAY)
        var yaw=Plan.angle(i)
        var colour=Color.from_string(GLAZE[i],Color.WHITE)
        var dye=Vector3(colour.r,colour.g,colour.b)
        var tray=r.make("Saucer",pos,yaw,1.,null,["Enamel"])
        tray.get_node("Enamel").material_override.set_shader_parameter("dye",dye)
        plates.append(tray)
        imprint(tray,Vector3.UP*.002,.354,.354,2)
        petals.append(r.make("Primrose",pos,yaw,1.,null,["Bloom"]))
        var cup=r.make("Cup",rest(i),yaw,1.,null,["Enamel"])
        cup.get_node("Enamel").material_override.set_shader_parameter("dye",dye)
        cups.append(cup)
        broth.append(r.make("Steeped",Vector3.UP*.0621,.0,1.,cup))
        haze.append(imprint(cup,Vector3.UP*.204,.227,.262,1,i*1.719))
        var bun=r.make("LittleRoll",pos+Basis(Vector3.UP,yaw).x*.291,yaw+(i%3)*.451)
        imprint(bun,Vector3.UP*.002,.286,.286,2)
        cakes.append(bun)
        var piece=r.make("Treasure"+str(i),pos+Basis(Vector3.UP,yaw).x*(-.328 if i!=0 else -.266),yaw+.227*sin(i*3.283))
        imprint(piece,Vector3.UP*.002,.257,.216,2)
        keeps.append(piece)
    arrange([])

func stamp(g):
    if g.seal.art.canvas and g.book.emblem:
        if not is_instance_valid(seal):
            seal=g.seal.art.square(trolley,.154,Vector3(.0,.532,.258),g.seal.art.wrapping,false)
        seal.material_override=g.seal.art.wrapping
        seal.visible=true
    elif is_instance_valid(seal):seal.visible=false

func tick(r,dt):
    var t=r.elapsed
    for i in 3:
        awake[i]=lerpf(awake[i],wicks[i],1.-exp(-10.61*dt))
        var u=t+i*2.134
        var spark=awake[i]*(1.+.046*sin(u*7.82)+.028*cos(u*19.61))
        var at=lamps[i].transform*Vector3(.0,.162,.0)
        r.warmth[i]=Vector4(at.x,at.y,at.z,spark)
        glass[i].set_shader_parameter("awake",spark)
        glints[i].visible=spark>.004
        glints[i].material_override.set_shader_parameter("lit",spark)
    for i in 8:
        var bit=1<<i
        var a=1. if (hot&bit)!=0 else .483 if (anticipated&bit)!=0 else .0
        marks[i]=move_toward(marks[i],a,2.891*dt)
        var v=marks[i]
        petals[i].visible=v>.004
        petals[i].get_node("Bloom").material_override.set_shader_parameter("awake",v)
        haze[i].visible=v>.493
        if haze[i].visible:
            haze[i].material_override.set_shader_parameter("lit",smoothstep(.493,.938,v))
            haze[i].material_override.set_shader_parameter("tick",t)
