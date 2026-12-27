extends RefCounted
## Everything in the tin is real geometry. Keep the four hand-painted
## people separate from their sockets, even when the box is upside down.
const STOCK="res://assets/props/oldcoach.glb"
const WOOD=preload("res://shaders/maplewood.gdshader")
const TAGS=["Lin","Gu","Lan","Tao","Man"]
const H=[.973,1.,1.,1.,.868]
const PITCH=.072
const CAB=Vector3(.156,.0779,.0)
const LAMP=Vector3(.0,.06211,.0351)
const R=.01462
const MASS=.813
const UP=Vector3.UP
const Z=Vector3.BACK
var varnish:ShaderMaterial
var wall:ShaderMaterial
var shelf:ShaderMaterial
var propeller:Node3D
var cloud:Node3D
var steam=[]
var petals=[]
var parts={}
var scene:Node3D
var hinge:Node3D
var lid:Node3D
var hills:Node3D
var base:Node3D
var train:Node3D
var key:Node3D
var cab:Node3D
var shutter=[]
var seal:Node3D
var lamps=[]
var rolling=[]
var trays=[]
var heads=[]
var palms=[]
var halos=[]
var turn=.0

func part(name0,parent,where=Vector3.ZERO):
    var piece=MeshInstance3D.new()
    piece.name=name0
    piece.mesh=parts[name0]
    piece.material_override=wall if name0 in ["CoachHill","CoachTown","CoachCloud","CoachMill"] else (shelf if name0 in ["CoachCounter","CoachCase","CoachBed"] else varnish)
    piece.position=where
    piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    piece.lod_bias=2.7
    parent.add_child(piece)
    return piece
func pivot(parent,where=Vector3.ZERO):
    var p=Node3D.new()
    p.position=where
    parent.add_child(p)
    return p
static func seat(n):
    return Vector3(PITCH*n-.132,.0779,.0)
func create(parent):
    if is_instance_valid(scene):return
    var model=load(STOCK).instantiate()
    for m in model.find_children("*","MeshInstance3D",true,false):
        parts[m.name.get_slice("_",0)]=m.mesh
    model.free()
    varnish=ShaderMaterial.new()
    varnish.shader=WOOD
    wall=varnish.duplicate()
    shelf=varnish.duplicate()
    wall.set_shader_parameter('wall',true)
    shelf.set_shader_parameter('shelf',true)
    scene=pivot(parent)
    scene.name="FirstRail"
    part("CoachCounter",scene)
    base=part("CoachCase",scene)
    hinge=pivot(scene,Vector3(.0,.02391,-.0649))
    lid=part("CoachLid",hinge)
    hills=part("CoachHill",hinge)
    part("CoachTown",hinge)
    cloud=part("CoachCloud",hinge)
    propeller=part("CoachMill",hinge,Vector3(-.20507,.105,.0366))
    train=pivot(scene,Vector3(.0,.0,.0038))
    part("CoachBed",train)
    part("CoachEngine",train)
    key=part("CoachKey",train,Vector3(.2237,.06169,.0))
    cab=part("CoachHut",train,CAB)
    for j in 10:shutter.append(part("CoachBlind",cab))
    seal=part("CoachFlour",cab)
    for x in [-.212,-.179,-.151,-.113,-.079,-.041,-.007,.031,.065,.103,.137,.175]:
        for s in [-1.,1.]:
            var wheel=part("CoachWheel",train,Vector3(x,.04469,s*.02399))
            if s<0:wheel.rotation.y=PI
            rolling.append(wheel)
    for j in 5:
        var doll=pivot(train,seat(j))
        trays.append(doll)
        doll.name="Passenger"+str(j)
        doll.scale=H[j]*Vector3.ONE
        part("Charm"+TAGS[j],doll)
        heads.append(part("Visage"+TAGS[j],doll,UP*.045))
        palms.append([])
        for k in 2:
            var a=Vector3((2.*k-1.)*.015,.035,.0)
            palms[j].append(part("Palm"+TAGS[j]+("R" if k else "L"),doll,a))
        var bulb=part("CoachLamp",train,LAMP+Vector3.RIGHT*seat(j).x)
        lamps.append(bulb)
        bulb.hide()
        var glow=part("CoachStar",train,seat(j)+UP*.00124)
        halos.append(glow)
        glow.hide()
    cover(.0)
    for i in 4:
        steam.append(part("CoachSteam",train))
        steam[-1].hide()
    for i in 18:
        petals.append(part("CoachPetal",scene))
        petals[-1].hide()
    parts.clear()

func cover(rise):
    var d=clampf(rise,.0,1.)
    # A guided slatted shutter rolls away from the lower edge, following
    # a quadrant of the brass roller before going out of sight under the roof.
    for j in shutter.size():
        var plank=shutter[j]
        var h=.00474+.00944*j+.106*d
        var a=clampf((h-.0883)/.0067,.0,PI*.5)
        plank.rotation.x=-a
        plank.position=Vector3(.0,minf(h,.0883)+.0067*sin(a),.02946-.0067*(1.-cos(a)))
        plank.visible=h<.0987
    seal.position=Vector3(.0,.0465+.109*d,.03283)
    seal.rotation.z=-5.24*d
    seal.visible=d<.406
    seal.scale=Vector3.ONE*maxf(.012,1.-smoothstep(.047,.412,d))
    lamps[4].visible=d>.851
    trays[4].visible=d>.003

func crank(angle):
    turn=angle
    key.rotation.x=angle
    for j in rolling.size():
        rolling[j].rotation.z=angle*(-1. if j%2 else 1.)*2.333

func lay(state,lit):
    for i in 4:
        var j=state[i]
        trays[j].position=seat(i)
        lamps[i].visible=lit[j]
        halos[i].visible=false
    trays[4].position=CAB+UP*.002
    shadow()
func shadow():
    var pose=scene.global_transform.affine_inverse()
    var figures=PackedVector4Array()
    for j in 5:
        var p=pose*trays[j].global_position
        figures.append(Vector4(p.x,p.y,p.z,1. if trays[j].visible else .0))
    for m in [shelf,wall]:
        m.set_shader_parameter("toys",figures)
        m.set_shader_parameter("cabinet",pose)

func dispose():
    if is_instance_valid(scene):scene.queue_free()
    lamps.clear()
    trays.clear()
    heads.clear()
    palms.clear()
    rolling.clear()
    shutter.clear()
    steam.clear()
    petals.clear()
    halos.clear()
    scene=null

# A guided track for each hand. One arrives in front of the other. Both
# have to clear the hats of any passengers still standing between them.
const FRONT=.149
const BACK_ROW=.073
const AXLE=Vector3(-.20916,.13843,.0)
var cog=.0
var pulse=.0
var fly=.0
var puff=.0
var breeze=.0
var chimes=[.0,.0,.0,.0,.0]
var sending=.0

func reset():
    turn=.0
    cog=.0
    fly=.0
    pulse=.0
    puff=.0
    breeze=.0
    sending=.0
    chimes.fill(.0)
    for n in range(5):
        heads[n].rotation=Vector3.ZERO
        trays[n].rotation=Vector3.ZERO
        trays[n].scale=Vector3.ONE*H[n]
        for hand in palms[n]:hand.rotation=Vector3.ZERO
    for p in petals+steam:p.hide()
    cloud.position=Vector3.ZERO
    propeller.rotation=Vector3.ZERO
    train.position=Vector3(.0,.0,.0038)
    crank(.446)

func wind(strength=1.):
    cog=clampf(cog+5.917*strength,-21.,21.)
    puff=maxf(puff,1.331+absf(strength)*.691)
    pulse=1.

func festive():
    wind(2.481)
    sending=.001
    chimes.fill(.813)

func run_clock(dt,clock,quiet):
    var t=clock
    var slow=.183 if quiet else 1.
    var velocity=cog*slow
    fly+=velocity*dt
    cog*=exp(-dt*1.198)
    var phase=wrapf(turn+dt*velocity,-3.*TAU,3.*TAU)
    # A detent leaves the two ears of the key at a comfortable angle,
    # visible from the counter instead of resting completely edge-on.
    if absf(cog)<1.28:
        var detent=.441+PI*roundf((phase-.441)/PI)
        phase=lerpf(phase,detent,1.-exp(-3.41*dt))
    crank(phase)
    # A pair of travel stops on the brass rails. The train runs only
    # a few millimetres in either direction before returning to centre.
    pulse=move_toward(pulse,.0,.397*dt)
    puff=maxf(.0,puff-dt)
    train.position.x=.0032*sin(fly*1.15)*pulse if not quiet else .0
    train.position.y=.00052*(1.-cos(fly*8.))*pulse if not quiet else .0
    cloud.position.x=.0094*sin(.46*t)*slow
    propeller.rotation.z+=dt*(.339+.126*cos(t*.483)+.449*absf(cog))*slow
    breeze+=dt*(.796+.036*absf(cog))*slow
    for i in 4:
        var u=fposmod(breeze+.25*i,1.)
        var p=steam[i]
        var density=smoothstep(.0,.561,puff)
        p.visible=not quiet and puff>.0 and u>.004 and u<.998
        if not p.visible:continue
        var rise=.149*sin(PI*u)
        p.position=AXLE+Vector3(.021*u+.0068*sin(7.81*u+t+i),.0729*u,.012*u)
        p.scale=Vector3.ONE*maxf(.013,density*rise*(3.91+.927*i))
        p.rotation.z=.331*sin(t*2.75+i*.784)
    if sending<=.0:return
    sending+=dt
    for i in petals.size():
        var p=petals[i]
        var u=(sending-.074*(i%8))/(2.26+.117*(i%5))
        p.visible=u>.0 and u<1. and not quiet
        if not p.visible:continue
        var w=.6+1.583*i
        var x=-.246+.467*float((i*7)%18)/17.
        p.position=Vector3(x+.025*sin(7.447*u+w),.29-.297*u+.013*sin(w+13.*u),.013+.047*u+.023*cos(w+u*5.167))
        p.rotation=Vector3(3.7*u+.218*w,w+8.58*u,w+3.497*u)
        var amount=smoothstep(.0,.132,u)*(1.-smoothstep(.741,1.,u))
        p.scale=Vector3.ONE*maxf(.007,(.75+.277*cos(w))*amount)
    if sending>3.516:sending=.0

func cast(i,in_hand,target=false):
    halos[i].visible=in_hand or target
    if halos[i].visible:
        halos[i].scale=Vector3.ONE*(1.052 if target else .921)

func ask(j):
    chimes[j]=1.

func faces(dt,clock,quiet,saying,favourite,hold):
    for i in 5:
        var v=chimes[i]
        chimes[i]=move_toward(v,.0,dt*.502)
        var a=clock*2.547+2.07*i
        var b=clock*.951+2.231*i
        var slow=.198 if quiet else 1.
        var greet=sin(PI*v) if v>.0 else .0
        var voice=1. if i==saying else .0
        var attention=.0
        if favourite>=0 and favourite!=i:
            var delta=trays[favourite].position.x-trays[i].position.x
            attention=clampf(delta*1.894,-.327,.327)
        var chin=-.093-.032*sin(a*.713)-.122*voice*absf(sin(a*2.38))
        var hair=.031*sin(b*.971)+(greet*.147+.042*voice)*sin(a*1.93)
        if i==hold:chin-=.137
        var goal=Vector3(chin,.091*cos(.813*b)+attention,hair)*slow
        heads[i].rotation=heads[i].rotation.lerp(goal,1.-exp(-12.1*dt))
        for k in 2:
            var s=1. if k==1 else -1.
            var swing=greet if i==4 or k==(i%2) else .148*voice
            var hand=palms[i][k]
            var wink=sin(a*4.673)
            hand.rotation.x=(.031*cos(b+k)-swing*(.47+.14*wink))*slow
            hand.rotation.z=s*(.036+.0236*sin(b+k)+swing*(.389+.137*cos(a*3.44)))*slow

# The doll nearest the player travels along the outer track. The smaller
# depth of the inner track lets the second pass behind it, above the rim.
func lifted(slot,x,lift=.063):
    return Vector3(x,seat(slot).y+lift,FRONT)

func crossing(id,begin,end,outer,u,was,quiet):
    var src=seat(begin)
    var dest=seat(end)
    var piece=trays[id]
    var lead=clampf(was.z/FRONT,.0,1.)
    var ramp=.286*(1.-.827*lead)
    var land=.727 if outer else .684
    var rise=smoothstep(.0,ramp,u)
    var settle=smoothstep(land,1.,u)
    var along=smoothstep(ramp*.94,land+.037,u)
    var height=.039 if outer else .0143
    var travel=was.lerp(dest,along)
    travel.z=lerpf(was.z,FRONT if outer else BACK_ROW,rise)*(1.-settle)
    travel.y=lerpf(was.y,src.y+height,rise)
    travel.y=lerpf(travel.y,dest.y,settle)
    var arc=sin(along*PI)
    if not quiet:
        travel.y+=(.029 if outer else .0091)*arc
        travel.y+=.00279*sin(PI*settle)
    var dx=signf(dest.x-src.x)
    piece.position=travel
    piece.rotation=Vector3(.0,-dx*arc*.114,dx*arc*.083)*(0. if quiet else 1.)
    piece.scale=Vector3.ONE*H[id]*(1.-.118*travel.z/FRONT)

func place(j,slot,dt,target,quiet):
    var tray=trays[j]
    var follow=1. if quiet else 1.-exp(-dt*22.71)
    var dest=seat(slot)
    if target!=null:
        # First lift the foot clear, then follow the finger.
        dest=target
        dest.x=lerpf(tray.position.x,dest.x,smoothstep(.027,.069,tray.position.z))
    var tilt=clampf((dest.x-tray.position.x)*1.314,-.117,.117)
    tray.position=tray.position.lerp(dest,follow)
    if tray.position.distance_squared_to(dest)<.000000033:tray.position=dest
    tray.rotation=tray.rotation.lerp(Vector3(.0,-.731*tilt,tilt) if not quiet else Vector3.ZERO,follow)
    tray.scale=Vector3.ONE*H[j]*(1.-.118*tray.position.z/FRONT)
