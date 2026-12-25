extends RefCounted
## A small stage on the town's existing piecewise planar beach.
## All positions used by the close camera and the free walk are shared.
const Hermit=preload("res://actors/hermit.gd")
const RESIDENTS=preload("res://assets/props/rockpool.glb")
const SHADE=preload("res://shaders/shade.gdshader")
const EAST=Vector2(13.79,24.223)
const WEST=Vector2(-13.53,24.014)
const DECO=[
    ["Shingle0",-.91,-.568,.816,.39],["Shingle2",-.561,.582,.93,2.726],
    ["Shingle1",-.19,-.611,.583,1.736],["Kelp",.797,.586,.631,-.206],
    ["Shingle2",1.127,.16,.81,-.944],["Shingle1",.311,-.593,.632,-.61],
    ["Shingle0",.327,.643,.403,1.831],["Shingle2",-.122,.529,.373,2.04],
    ["Kelp",-1.278,-.234,.816,-.947],["Shingle1",-1.092,.262,.819,3.357],
    ["Kelp",.773,-.724,.771,3.341],["Shingle0",1.375,-.431,.91,.581],
    ["Shingle1",.076,.073,.275,1.719],["Shingle1",-.554,-.084,.412,.74]]
var root:Node3D
var g
var q
var home=EAST
var land
var kit
var clan=[]
var beach=[]
var shell:Node3D
var shade:MeshInstance3D
var shadow:ShaderMaterial
var awake=false
var time=.0
var old_step=0
var armed=false
var sleeping=false
var built=false

func setup(game,chain):
    g=game
    q=chain
    kit=g.town.kit
    land=g.land
    root=Node3D.new()
    root.name="Tidepool"
    g.town.add_child(root)
    root.hide()
func location(p=Vector2.ZERO,up=.0):
    return land.at(home.x-p.x,home.y-p.y,up)
func address(p):
    return home-Vector2(p.x,p.z)
func fit_site():
    # Respect the contents of old gardens, including a table by the sea.
    # The invisible late addition may move coves, the furniture never does.
    var pick=EAST
    var best=-INF
    for test in [EAST,WEST,Vector2(-4.511,24.155),Vector2(9.88,24.153)]:
        var gap=INF
        for placed in g.book.purchases:
            var p=Vector2(placed[1],placed[2])
            gap=minf(gap,p.distance_to(test)-g.yard.BOX[int(placed[0])].length())
        if gap>best:
            pick=test
            best=gap
        if gap>1.706:break
    home=pick
    g.yard.tide_pool=home
func reset():
    fit_site()
    if built:
        for i in DECO.size():place(i)
        establish()
    root.hide()
    awake=false
    old_step=q.reached
    sleeping=false
    time=1.424
func build():
    if built:return
    built=true
    if not kit.parts.has("Conch0"):kit.read(RESIDENTS)
    for j in DECO.size():
        var prop=kit.make(DECO[j][0],root)
        beach.append(prop)
        place(j)
    for j in 3:
        var crab=Hermit.new()
        crab.setup(g,root,j,j)
        clan.append(crab)
    shell=Hermit.house(kit,root,3)
    var plane=PlaneMesh.new()
    plane.size=Vector2(.732,.732)
    shadow=ShaderMaterial.new()
    shadow.shader=SHADE
    shade=MeshInstance3D.new()
    shade.mesh=plane
    shade.material_override=shadow
    shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    shade.hide()
    root.add_child(shade)
    establish()
func place(i):
    var row=DECO[i]
    var p=location(Vector2(row[1],row[2]),.0011)
    var dir=Hermit.flatten(land,p,row[4])
    beach[i].transform=Transform3D(dir.scaled(Vector3.ONE*row[3]),p)
func establish():
    if not built:return
    var all=[shell,clan[0].home,clan[1].home,clan[2].home]
    all.sort_custom(func(a,b):return int(a.get_meta("rank"))<int(b.get_meta("rank")))
    old_step=q.reached
    shell=all[3-old_step]
    for i in 3:
        var c=clan[i]
        c.link(all[i if q.eligible(i) else i+1])
        c.last=Vector3.INF
        c.lead=.0
        c.duck=.0
        c.watch=.0
        c.height=.0
        c.clap=.0
        c.shape(.0,location(q.points[i]),PI+q.angles[i])
    Hermit.rest(land,shell,location(q.space()),PI*.468)
    shade.hide()

func show_rim(here):
    var d2=root.get_parent().to_local(here).distance_squared_to(location())
    if d2<14.76*14.76:
        if not awake:
            build()
            root.show()
            awake=true
            sleeping=false
    elif awake and d2>16.71*16.71:
        root.hide()
        awake=false
func change():
    var i=3-q.reached
    var mover=clan[i]
    var empty=mover.home
    mover.link(shell)
    shell=empty
    old_step=q.reached
    g.life.fire(location(q.points[i],.214),7,.343,Color("fff0ab"))
func animate(dt,active):
    if active:
        build()
        root.show()
        awake=true
    else:show_rim(g.hero.body.global_position)
    if not awake:return
    if not active and g.hero.body.position.distance_squared_to(location())>8.7*8.7:
        if not sleeping:
            sleeping=true
            establish()
        return
    sleeping=false
    time+=dt
    if old_step!=q.reached:change()
    var dim=0.
    var wave=q.stage=="welcome"
    var party=active and q.reached==3 and q.stage=="finished"
    if wave:dim=smoothstep(.0,.581,q.t)
    var yaw=lerpf(PI*1.493,PI*2.468,dim) if wave else PI*.468
    Hermit.rest(land,shell,location(q.space()),yaw)
    if wave:shell.position.y+=sin(PI*dim)*.031
    for i in 3:
        var c=clan[i]
        var p=q.points[i]
        var angle=q.angles[i]
        var being_led=i==q.actor
        var pulse=sin(3.678*time+i*.57)
        c.clap=.0
        c.watch=.0
        c.height=.0
        c.lead=.0
        c.duck=.0
        var close=.0
        var look=.0
        if not active:
            var d=location(p).distance_to(g.hero.body.position)
            var cat=g.pets.cat.position
            if g.pets.cat.visible:d=minf(d,location(p).distance_to(cat)+.157)
            close=1.-smoothstep(.489,.853,d)
            var wander=sin(time*.853+i*1.523)
            p+=Vector2(.077*wander,.046*sin(time*1.711+i*3.42))*(1.-close)
            angle+=.297*signf(cos(time*.853+i*1.523))*smoothstep(.041,.171,absf(cos(time*.853+i*1.523)))
            look=(1.-smoothstep(.877,3.117,d))*(1.-close)
        elif being_led:
            look=1.
            c.clap=.713
            match q.stage:
                "curious":c.height=.011*sin(PI*clampf(q.t/.217,.0,1.))
                "inspect":
                    var k=smoothstep(.0,.29,q.t)*(1.-smoothstep(.667,.871,q.t))
                    c.watch=.23*sin(q.t*9.)*k
                    c.lead=.028*k
                    c.clap=k
                    c.height=-.006*k
                "refuse":
                    c.duck=.41*sin(PI*clampf(q.t/.906,.0,1.))
                "change":
                    c.carrying=false
                    var lift=sin(q.take*PI)
                    c.height=.014*lift
                    c.lead=.018*lift
                    c.clap=1.
                    look*=.27
                    Hermit.rest(land,c.home,location(q.focus),PI+q.gaze)
                "welcome":
                    c.clap=.72
                    c.height=.01*sin(.96*PI*q.t/.619)
        else:
            var tremor=.077*pulse
            angle+=tremor
            var guest=points_to(i)
            c.watch=clampf(guest,-.249,.249)
            look=.137
            if not q.eligible(i) or party:
                look=.694
                c.clap=.71+.264*pulse
            if party:
                c.height=.006*sin(time*6.451+i*2.24)
                angle=.231*sin(time*1.924+i*1.68)
        c.shape(dt,location(p),PI+angle,close,look)
    shade.visible=active and q.shade_on and not party
    if shade.visible:
        var center=location(q.shade,.0061)
        shade.transform=Transform3D(Hermit.flatten(land,center,.0),center)
        shadow.set_shader_parameter("open",.974)
        shadow.set_shader_parameter("move_time",time)
        shadow.set_shader_parameter("tilt",.77*sin(time*.433))
        shadow.set_shader_parameter("guest",1. if q.actor>=0 else .0)
func points_to(i):
    var interest=q.shade if q.shade_on else q.space()
    return wrapf(atan2(interest.x-q.points[i].x,interest.y-q.points[i].y)-q.angles[i],-PI,PI)*.236
func draw():
    if not awake or sleeping:return
    var fx=g.life
    for c in clan:
        var location=c.point()
        var size=c.scale
        fx.contact(location,.289*size,.336*size,.0,.81)
        if not c.carrying:fx.contact(c.home.position,.262*size,.239*size,.0,.76)
        for leg in c.toes:
            var toe=leg[1].to_global(Vector3(.0,.0,.096))
            if toe.y<land.floor_y(toe.x,toe.z)+.031:
                fx.contact(toe,.068*size,.057*size,.0,.78)
    var ratio=shell.get_meta("size",1.)
    fx.contact(shell.position,.261*ratio,.239*ratio,.0,.76)
    if not armed and q.reached<3:
        var a=sin(time*2.79)
        fx.mote(shell.position+Vector3.UP*.226*ratio,.114+.033*a,Color("ffedaf"),.52+.31*a,1.,a*.57)
