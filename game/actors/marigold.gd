extends RefCounted
## The two lamps are carried on springs. Static lettering, receivers,
## animated jars and focus targets all travel with the same hull.
const PATH="res://assets/props/flowerboat.glb"
const Market=preload("res://systems/honey_market.gd")
const Gilding=preload("res://shaders/candied.gdshader")
const StainedGlass=preload("res://shaders/mica.gdshader")
const Tumbler=preload("res://shaders/tumbler.gdshader")
const Shine=preload("res://shaders/porch_halo.gdshader")
const Berth=Vector3(-8.06,.06,33.84)
const AZIMUTH=3.253
const SLOT=[-.667,-.249,.083,.304,.525,.746]
const PRICES=[-.45817,.41326]
const DURATION=1.132
const EMPTY=67.
const EYE=Vector3(-.062,2.682,2.476)
const AIM=Vector3(-.062,.285,.032)
const FOV=30.82
var a
var g
var home
var hull
var body
var face
var lights=[]
var flappers=[]
var eyes=[]
var glass=[]
var halves=[]
var jugs=[]
var lids=[]
var cloths=[]
var folds=[]
var spouts=[]
var beads=[]
var grab=-1
var palm=Vector3.INF
var preview_target=-1
var peg=0
var liquid=[]
var cups=[]
var jars=[]
var signboards=[]
var limes=[]
var paints={}
var wave=0.
var brace=0.
var calm=false
var fast=.0
var aim=Vector2.ZERO
var to_light=0
var watt=[.0,.0]
var flare=[.0,.0]
var sparkle=[]
var shine=[]
var splash=[]
var focus
var wet=true
var picked=-1
var target=-1
var origin=-1
var rec=[-1,-1,-1,-1]
var last=[-1,-1,-1,-1]
var since=EMPTY
var offset=Vector3.ZERO
var whirl=Vector2.ZERO
var tip=Vector2.ZERO
var pos=Vector2.ZERO
var active=false

static func shade(shader):
    var mat=ShaderMaterial.new()
    mat.shader=shader
    return mat

func colour(type):
    if not paints.has(type):
        var mat=shade(Gilding)
        mat.set_shader_parameter("paint",a.Pigment.Wash)
        mat.set_shader_parameter("kind",type)
        paints[type]=mat
    return paints[type]
func make(id,owner,p=Vector3.ZERO,yaw=.0,size=1.,skin=4):
    var ob=a.kit.make(id,owner,p,yaw,size)
    for mesh in ob.get_children():
        if not mesh is MeshInstance3D:continue
        mesh.lod_bias=1.07
        match str(mesh.name):
            "Brass":mesh.material_override=colour(1)
            "Mica":
                if not paints.has(5):paints[5]=shade(StainedGlass)
                mesh.material_override=paints[5]
            "Lamp":
                var mat=colour(2).duplicate()
                mesh.material_override=mat
                lights.append(mat)
            "Glass":
                var mat=shade(Tumbler)
                mat.set_shader_parameter("seed",glass.size()*1.617)
                glass.append(mat)
                mesh.material_override=mat
            _:mesh.material_override=colour(skin)
    return ob
func object_mesh(parent,mesh,surface):
    var o=MeshInstance3D.new()
    parent.add_child(o)
    o.mesh=mesh
    o.material_override=surface
    o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return o
static func orb(width):
    var mesh=SphereMesh.new()
    mesh.radius=width
    mesh.height=2.*width
    mesh.radial_segments=12
    mesh.rings=6
    return mesh

static func pot(i):
    return Vector3((i-1.5)*.283,.2423,.2978)
static func spot(i):
    return Vector3(SLOT[i],.29327,-.20)
static func cap(i):
    return spot(i)+Vector3.UP*(.174 if i<2 else .153)

func setup(art):
    if is_instance_valid(home):return
    a=art
    g=a.g
    if not a.kit.parts.has("HoneyPunt"):a.kit.read(PATH)
    home=Node3D.new()
    g.town.add_child(home)
    home.name="NightGarden"
    home.position=Berth
    home.rotation.y=AZIMUTH
    hull=make("HoneyPunt",home,Vector3.ZERO,.0,1.,0)
    make("FlowerStand",hull,Vector3.ZERO,.0,1.,0)
    a.line(hull,"小  蜜  号",Vector3(0.,.132,.6385),.073,"fff6cd",true)
    var post=Basis(Vector3.UP,.218)
    var rack=Vector3(1.10,.243,.0)
    for j in 4:
        var row=Vector3(.081*(j%2*2.-1.),.02471,.081*(j/2*2.-1.))
        limes.append(make("OneLemon",hull,rack+post*row,.218))
    var name1=a.line(hull,"封 好 了",rack+post*Vector3(.0,.114,.231),.062,"482b22")
    name1.rotation.y=.218
    for i in 2:
        var sign1=Vector3(PRICES[i],.2973,.00874)
        var frame=Basis(Vector3.RIGHT,-.697)
        var label=a.line(hull,"",sign1+frame*Vector3(0.,.0,.0238),.0547,"ffefc5")
        label.rotation.x=-.697
        signboards.append(label)
        jugs.append(make("TwoLemons",hull,spot(i),-.069+i*.048,1.,3))
        lids.append(make("PitcherTop",jugs[i],Vector3(.0,.25498,-.07833)))
        for j in 2:
            var p=spot(i)+Vector3.RIGHT*(j*2.-1.)*.081
            halves.append(make("OneLemon",hull,p,(j*2.-1.)*.123,1.,3))
    for i in 4:
        cups.append(make("Honeystem",hull,spot(i+2),.087+i*.27))
        liquid.append(make("CombFloat",hull,spot(i+2),.087-i*.36))
        jars.append(make("Spoonful",hull,pot(i),sin(i*1.662)*.193,1.,3))
        cloths.append(make("HiveCloth",jars[i],Vector3(.0,.18617,-.07)))
        for j in 2:
            var wing=make("Dew"+["Port","Starboard"][j],jars[i],Vector3((2.*j-1.)*.073,.106,-.024),.0,.263)
            folds.append(wing)
            wing.hide()
    body=make("Saffron",hull,Vector3(-1.112,.256,.013),.104)
    face=make("PoppyFace",body,Vector3(.0,.29,.04))
    for i in 2:
        var s=i*2.-1.
        var part=make("BeePearl",face,Vector3(s*.0794,.033,.1619),s*.388)
        eyes.append(part)
        var ant=make("PollenLamp",face,Vector3(s*.20183,.3146,.01))
        ant.rotation.x=.956
        ant.rotation.y=s*.129
        flappers.append(make("Dew"+["Port","Starboard"][i],body,Vector3(s*.145,.118,-.042)))
        var mat=shade(Shine)
        mat.set_shader_parameter("pastel",Vector3(1.,.594,.191))
        sparkle.append(mat)
        var mesh=QuadMesh.new()
        mesh.size=Vector2(.712,.712)
        var bloom=object_mesh(ant,mesh,mat)
        bloom.position=Vector3(.0,.127,.0)
        shine.append(bloom)
    var amber=preload("res://actors/confluence.gd").enamel("ffbd26")
    var milk=preload("res://actors/confluence.gd").enamel("fff188")
    for i in 3:
        var s=object_mesh(hull,orb(1.),amber if i==0 else milk)
        s.hide()
        spouts.append(s)
        var m=object_mesh(hull,orb(.014),milk)
        beads.append(m)
        m.hide()
    var drop=orb(.012)
    for i in 13:
        var m=object_mesh(hull,drop,milk if i%3==0 else amber)
        splash.append(m)
        m.hide()
    focus=make_focus()
    home.hide()

func make_focus():
    var ring=TorusMesh.new()
    ring.inner_radius=.981
    ring.outer_radius=1.058
    ring.rings=42
    ring.ring_segments=8
    var mat=preload("res://actors/confluence.gd").enamel("fff285")
    var ob=object_mesh(hull,ring,mat)
    ob.hide()
    return ob

func open(art,row):
    setup(art)
    calm=g.prefs.reduced
    home.show()
    home.position=Berth
    home.rotation.y=AZIMUTH
    aim=Vector2.ZERO
    wave=.0
    brace=.0
    fast=.0
    tip=Vector2.ZERO
    whirl=Vector2.ZERO
    active=true
    settled(row)
    clear_palm()
    watt=[.0,.0]
    flare=[.0,.0]
    update(.0,-1,Vector3.INF)
    shot(EYE,AIM,FOV,true)
func shot(eye,at,fov,enter=false):
    if enter:g.lens.staging(home.to_global(eye),home.to_global(at),fov,.0)
    else:g.lens.track(home.to_global(eye),home.to_global(at),fov)
func settled(row):
    since=EMPTY
    picked=-1
    last=row.duplicate()
    rec=row.duplicate()
    to_light=Market.lights(rec)
func release():
    if not is_instance_valid(home):return
    active=false
    home.hide()
    if wet and g.land.sea_mat:
        g.land.sea_mat.set_shader_parameter("honey_punt",Vector4(.0,.0,.0,-1.))
func point(p):
    return a.camera.unproject_position(hull.to_global(p))
func raise_eye(look):
    aim=Vector2(clampf((look.x+1.119)*.172,-.134,.391),clampf((look.y-.547)*.54,-.159,.236))
func eyes_on(look,dt):
    var t=wave
    var wink=absf(fmod(t+.631,3.847)-2.263)
    var near=.04+.96*smoothstep(.016,.106,wink)
    var move=.0 if calm else sin(1.623*t)
    var side=-.063+.147*move
    var up=.0 if calm else .042*cos(2.49*t)
    body.position.y=.256+.0051*move
    if look.is_finite():
        raise_eye(look)
    else:aim=Vector2(.029+.139*move,up)
    pos=pos.lerp(aim,1.-exp(-dt*6.91))
    face.rotation.y=-.016+pos.x
    face.rotation.x=-.207-pos.y+.063*maxf(flare[0],flare[1])*sin(17.*t)
    face.rotation.z=.037*move+side*.31
    for i in 2:
        var s=2.*i-1.
        var blade=flappers[i]
        var pupil=eyes[i]
        pupil.scale.y=near if not calm else 1.
        pupil.position.x=s*.0794+.047*(aim.x-pos.x)
        var beat=0. if calm else (.49+fast*.326)*sin(t*21.481+i*.312)
        var fan=.754 if i==0 else .682
        var floatiness=.413*(sin(6.112*t) if not calm else .0)
        var wing_yaw=-1.05+.321*beat+.206*floatiness
        var wing_rise=(.527 if i==0 else .966)+.413*beat
        blade.basis=Basis(Vector3.UP,s*wing_yaw)*Basis(Vector3.BACK,s*wing_rise)*Basis(Vector3.RIGHT,-1.13+beat*.79)
        blade.scale=Vector3.ONE*fan
        var glow=1. if i<to_light else .0
        watt[i]=lerpf(watt[i],glow,1.-exp(-dt*9.8)) if dt>.0 else glow
        var power=watt[i]
        lights[i].set_shader_parameter("glow",power)
        var f=flare[i]
        sparkle[i].set_shader_parameter("amount",power*(2.681+.237*move+3.21*f))
        sparkle[i].set_shader_parameter("twist",side+.8*i+f*1.73)
        sparkle[i].set_shader_parameter("star",power*(.392+.651*f))
        shine[i].visible=power>.015
        flare[i]=maxf(.0,f-dt*1.729)

func lay_station(k,mix,at_rest=true):
    if k<2:
        var jug=jugs[k]
        var scale1=1.-smoothstep(.12,.53,mix)
        jug.visible=scale1>.006
        if jug.visible:
            jug.scale=Vector3.ONE*scale1
            jug.rotation.y=-.069+k*.048+mix*1.346
        for i in 2:
            var bottle=halves[2*k+i]
            var s=2.*i-1.
            var t=smoothstep(.426,.927,mix)
            bottle.visible=t>.006
            if bottle.visible:
                var rise=sin(PI*t)
                bottle.position=spot(k)+Vector3(s*.081*t,.062*rise,.0)
                bottle.rotation.z=s*rise*.284
                bottle.scale=Vector3.ONE*t
    else:
        var mat=glass[k-2]
        var float1=liquid[k-2]
        var t=smoothstep(.037,.94,mix)
        var y=lerpf(.074,.214,t)
        mat.set_shader_parameter("head",y)
        mat.set_shader_parameter("clock",.0 if calm else wave)
        mat.set_shader_parameter("current",.0 if at_rest else .834)
        float1.visible=t>.093
        if float1.visible:
            float1.position.y=spot(k).y+y
            float1.scale=Vector3.ONE*minf(1.,t*1.8)
            float1.rotation.y=.1-.36*(k-2)+t*.78+.113*sin(wave*2.79+k)

func arrange():
    var held=Vector4.ZERO
    clear_drops()
    for lid in lids:lid.rotation.x=.0
    for cap1 in cloths:cap1.rotation.x=.0
    for blade in folds:blade.hide()
    for j in 4:
        var m=jars[j]
        var ready=rec[j]<0
        m.visible=ready
        if ready:
            m.position=pot(j)
            m.rotation=Vector3(.0,.193*sin(j*1.662),.0)
            m.scale=Vector3.ONE*.936
            held[j]=.0 if grab==j or (since<DURATION and picked==j) else 1.
    colour(0).set_shader_parameter("held",held)
    for k in 6:
        lay_station(k,1. if k in rec else .0)
    var ready_order=last if since<DURATION*.747 and target>=0 else rec
    var open=2-int(ready_order.has(0))-int(ready_order.has(1))
    if open==0:signboards[0].text="柠 檬 蜜     5 枚"
    elif open==1:signboards[0].text="7.5 枚      5 × 2 枚" if not ready_order.has(0) else "5 × 2 枚      7.5 枚"
    else:signboards[0].text="双 柠 蜜     7.5 枚"
    signboards[1].text="蜜   露     1.5 枚"
func update(dt,mark=-1,dragging=Vector3.INF):
    wave+=dt
    var w=.0 if calm else 1.
    hull.position.y=w*.0129*sin(wave*2.471)
    hull.rotation.z=w*(.0114*cos(wave*1.731)+whirl.y)
    hull.rotation.x=w*(.0121*sin(wave*1.34)+whirl.x)
    var look=Vector3.INF
    if mark>=0:look=cap(mark)
    if dragging.is_finite():look=dragging
    if since<DURATION and target>=0:look=cap(target)
    eyes_on(look,dt)
    if wet and g.land.sea_mat:
        var p1=home.global_position
        g.land.sea_mat.set_shader_parameter("honey_punt",Vector4(p1.x,p1.z,home.rotation.y,fast))
        g.land.sea_mat.set_shader_parameter("honey_lights",Vector2(watt[0],watt[1]))
    arrange()
    move_pot(dt,dragging)
    focus.visible=mark>=0
    if mark>=0:
        focus.position=spot(mark)+Vector3.UP*.013
        focus.scale=Vector3.ONE*(.189 if mark<2 else .097)
        var p=focus.position
        colour(0).set_shader_parameter("light_at",Vector4(p.x,p.y,p.z,focus.scale.x*1.23))
    else:colour(0).set_shader_parameter("light_at",Vector4(.0,-.1,.0,.001))

# Work in the rocking boat's local space to keep each receiver directly
# under its inlet. The visible height of a held jar is the drag plane.
const CARRY=.521
const SPOUT=.1873
func clear_palm():
    grab=-1
    palm=Vector3.INF
    preview_target=-1
func at_cursor(coord):
    var camera=a.camera
    var inverse=hull.global_transform.affine_inverse()
    var u=inverse*camera.project_ray_origin(coord)
    var d=inverse.basis*camera.project_ray_normal(coord)
    if d.y>=-.003:return Vector3.INF
    var v=u+d*((CARRY+.091-u.y)/d.y)
    return Vector3(clampf(v.x,-.911,.946),CARRY,clampf(v.z,-.526,.652))
func clear_drops():
    for m in spouts:m.hide()
    for m in splash:m.hide()
    for m in beads:m.hide()
func tap_bottle(jar,at,side):
    grab=jar
    preview_target=side
    palm=at
func pulse(i,v):
    var road=folds[2*i]
    var back=folds[2*i+1]
    for j in 2:
        var wing=road if j==0 else back
        var s=j*2.-1.
        wing.visible=v>.042
        if not wing.visible:continue
        var action=.0 if calm else sin(wave*47.+j*.382)
        wing.rotation=Vector3(-1.387+.317*action,s*(-.13+.53*action),s*(.439+.406*action))
        wing.scale=Vector3.ONE*.267*minf(1.,v*1.254)
func perch(i):
    return pot(i) if rec[i]<0 else cap(rec[i])+Vector3.UP*.043
func carry(i,where,side):
    if grab!=i:tap_bottle(i,perch(i),side)
    palm=where
    preview_target=side
func animate(market,loose=false):
    if since<DURATION:
        # A new move can be made before the previous splash has settled.
        to_light=Market.lights(rec)
    picked=market.picked
    last=market.before.duplicate()
    rec=market.places.duplicate()
    target=rec[picked]
    origin=last[picked]
    offset=palm if loose and grab==picked and palm.is_finite() else Vector3.INF
    clear_palm()
    since=.0
    peg=0
    if calm:
        since=EMPTY
        to_light=Market.lights(rec)
    else:
        whirl=Vector2(.004,.004*(target-1))
        tip=Vector2(.013,-.01)
        g.sound.play("drawer",-11.61,1.332)
func oil(a1,b1,i,weight):
    var cord=spouts[i]
    if weight<.003 or a1.distance_squared_to(b1)<.000001:return
    cord.visible=true
    var d=b1-a1
    var v=Quaternion(Vector3.UP,d.normalized())
    cord.transform=Transform3D(Basis(v).scaled_local(Vector3(weight,d.length()*.532,weight)),(a1+b1)*.5)
    if i==0:
        var pearl=beads[0]
        pearl.show()
        pearl.position=b1
        pearl.scale=Vector3.ONE*minf(1.52,weight*101.)
func spill(k,from,t):
    var to=spot(k)
    if k<2:to+=Vector3.UP*.258
    else:to+=Vector3.UP*lerpf(.109,.231,smoothstep(.01,.747,t))
    var leading=smoothstep(.0,.297,t)
    var trailing=smoothstep(.617,1.,t)
    var u=from.lerp(to,trailing)
    var v=from.lerp(to,leading)
    var r=.0165*sin(PI*minf(1.,t))**.47
    if r>.002:
        oil(u,v,0,r)
        var shift=Vector3(.262,.0,.832)*r
        oil(u.lerp(v,.047)+shift,v.lerp(u,.073)+shift,1,r*.259)
        var mouse=beads[1]
        mouse.show()
        mouse.position=to+Vector3.UP*.003
        mouse.scale=Vector3(3.1,.617,3.1)*sin(PI*t)
func fizz(k,t):
    if t<=.0 or t>=1.:return
    var o=spot(k)
    var side=1. if k%2 else -1.
    for j in splash.size():
        var d=splash[j]
        var p=(t-.037*float(j%6))*(1. if j<5 else 1.327)
        if p<=.0 or p>=1.:continue
        d.show()
        var h=.068+.0417*(j%4)
        var y=(.161 if k<2 else .195)+sin(PI*p)*h
        var a1=2.4*j+side*p*.68
        var r=(.063+.035*(j%4))*sqrt(p)
        d.position=o+Vector3(r*sin(a1),y,r*cos(a1))
        d.scale=Vector3.ONE*(.582+.286*float(j%4))*sin(p*PI)
func move_pot(dt,dragging):
    tip-=whirl*(dt*87.)
    tip*=exp(-dt*6.11)
    whirl+=tip*dt
    var busy=since<DURATION
    var in_hand=dragging.is_finite() and grab>=0
    # The same hand can immediately pick up a second bottle. Finish the
    # first uncorking first so no recycled lid appears on a second neck.
    if in_hand and busy:
        to_light=Market.lights(rec)
        since=EMPTY
        busy=false
    if in_hand:
        var bottle=jars[grab]
        bottle.visible=true
        bottle.position=dragging
        bottle.scale=Vector3.ONE*.879
        bottle.rotation=Vector3(.0,-.086,0.)
        if not calm:
            bottle.rotation.z=.074*cos(wave*7.374)
            bottle.rotation.x=.053*sin(wave*7.619)
        pulse(grab,1.)
        if rec[grab]>=0:lay_station(rec[grab],.0)
        if preview_target in [0,1]:lids[preview_target].rotation.x=-.381
        return
    if not busy:return
    since+=dt
    var reverse=target<0
    var duration=DURATION*(.594 if reverse else 1.)
    var t=minf(1.,since/duration)
    # If the player moved a full glass to a second spot, pour the
    # surplus back into the jar before reclaiming its former place.
    if origin>=0:
        lay_station(origin,1.-smoothstep(.0,.405,t),false)
    var jar=jars[picked]
    var has_hand=offset.is_finite()
    var start=offset if has_hand else pot(picked) if origin<0 else cap(origin)+Vector3.UP*.151
    var size=.936
    var angle=.0
    var position=start
    var opened=smoothstep(.067,.324,t)
    if reverse:
        if not has_hand:size*=smoothstep(.0,.287,t)
        position=start.lerp(pot(picked),smoothstep(.0,.83,t))
        position.y+=.127*sin(PI*minf(1.,t/.83))
        angle=.23*sin(PI*minf(1.,t/.86))
        opened=1.-opened
    else:
        # Keep the lip fixed in space as the pot tilts, as if pouring
        # into a narrow neck. For the first jet, stop above the rim.
        var s=1. if target<2 else -1.
        var place=spot(target)
        var lip=place+Vector3(.0,.397 if target<2 else .38,.0)
        var lift=smoothstep(.0,.347 if not has_hand else .275,t)
        angle=s*(2.34*smoothstep(.116,.404,t)+.26*smoothstep(.391,.687,t))
        var spin=Basis(Vector3.BACK,angle)
        size*=1.-smoothstep(.618,.838,t)
        if origin>=0 and not has_hand:size*=smoothstep(.0,.176,t)
        position=start.lerp(lip-spin*Vector3.UP*SPOUT*size,lift)
        position.y+=.131*sin(PI*lift)
        if target<SLOT.size():
            var head=position+spin*Vector3.UP*SPOUT*size
            if t>.313 and t<.752:spill(target,head,(t-.313)/.439)
            var fill=smoothstep(.402 if target>=2 else .641,.843 if target>=2 else .979,t)
            lay_station(target,fill,false)
            if target<2:lids[target].rotation.x=-1.498*smoothstep(.072,.271,t)
            if t>.428:fizz(target,(t-.428)/.572)
    if peg==0 and t>=.22:
        peg=1
        g.sound.play("glug" if not reverse else "tuck",-6.56,1.369)
    if peg<2 and t>=.73:
        peg=2
        var n=Market.lights(rec)
        if n>to_light:
            flare[n-1]=1.
            g.sound.play("tinkle",-3.313,1.07+.096*n)
        elif not reverse:g.sound.play("fizz",-7.74,1.37)
        to_light=n
        g.hands.controller.feel("glass",.787)
    if t>=1.:since=EMPTY
    jar.visible=size>.003
    if jar.visible:
        jar.rotation=Vector3(.0,.0,angle)
        jar.scale=Vector3.ONE*size
        jar.position=position
        cloths[picked].rotation.x=-1.996*opened
        pulse(picked,smoothstep(.0,.119,t)*(1.-smoothstep(.579,.861,t)))
