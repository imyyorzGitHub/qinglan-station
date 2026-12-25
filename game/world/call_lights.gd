extends RefCounted
## The light in the child's hand wakes the harbour. Each lamp receives
## a delayed copy of the gesture in *world* space, so the wave keeps
## travelling inland even if the player looks back at the boat.
const Fin=preload("res://actors/night_light.gd")
const SUN=Color("ffbe53")
const CENTRE=Color("fff9b5")
const COLD=Color("84f8dc")
const Y=Vector3.UP
const LAMP="whale_signal"
const PORCH="porch_signal"
const FLASH="lane_signal"
const FEET="captain_steps"
const HEAD=Vector3(.0,2.19,.0)
const BELL=Vector3(-.135,-.221,.033)
var g
var group
var whale=Fin.new()
var twin=Fin.new()
var pair
var lights=[]
var calls=[]
var points=PackedVector3Array()
var storehouse
var now=.0
var silvery=Color("fff8d5")
var lin
var active=false
var visible_motes=0

class Beacon:
    var at:Vector3
    var holder:Node3D
    var local:Vector3
    var halo:MeshInstance3D
    var body:Node3D
    var skin=[]
    var size=1.
    var age=11.
    var level=.0
    var drift=.0
    var ferry=false
    var cold=false
    var upper=false
    func point(where):
        at=holder.to_global(local) if holder else local
        return where-at
    func make(kit,site,model,staff,span):
        if model:
            body=Fin.create(kit,"Pilot",site,skin)
            body.scale=Vector3.ONE*span
            body.position=at
            if staff:Fin.create(kit,"Beacon",body,skin)
        halo=Fin.diffuse(site,2.964*size)
        halo.material_override.set_shader_parameter("pastel",Vector3(.394,1.,.731) if cold else Vector3(1.,.59,.215))
    func paint(index,clock,center,eye,capped):
        var to=point(eye)
        var show=to.length_squared()<46.*46. and (to.length_squared()>1.78 or not body)
        if body:body.visible=show
        var inner=.0 if not body else .395
        halo.visible=show and (level>.023 or inner>.0)
        if not halo.visible:return
        var from=at+to.normalized()*(.261*size if not ferry else .073)
        if body:
            var ray=center-eye
            var along=(at-eye).dot(ray)/maxf(.001,ray.length_squared())
            if along>-.082 and along<.892 and (at-eye-ray*along).length_squared()<.483:
                body.hide()
                halo.hide()
                return
            for mat in skin:
                mat.set_shader_parameter("flame",.549+.071*sin(clock*3.55+index)+.981*level)
        halo.position=from
        var p=halo.material_override
        p.set_shader_parameter("twist",.236+sin(clock*1.76+index)*.159 if not capped else .11)
        p.set_shader_parameter("amount",inner+level*(1.174 if capped else 2.011))
        p.set_shader_parameter("star",level*.987)

func put(parent,spot,scale1=.0,staff=false,cold=false,size=1.):
    var wick=Beacon.new()
    wick.holder=parent
    wick.local=spot
    wick.cold=cold
    wick.size=size
    wick.point(Vector3.ZERO)
    wick.make(storehouse,group,scale1>.0,staff,scale1)
    lights.append(wick)
    return wick

func prepare(game,partners,granny):
    if group:return
    g=game
    pair=partners
    lin=granny
    group=Node3D.new()
    group.name="FisherLights"
    g.town.add_child(group)
    group.hide()
    storehouse=Fin.bank()
    whale.attach(g,storehouse,group,pair.child)
    twin.attach(g,storehouse,group,lin,true)
    var town=g.town
    for s in [-1.,1.]:
        # Cap the lashings of two pairs of timber piles leaving a clear
        # space for the ropes and the head of the gate.
        for i in [1,3,5]:
            var scale1=.871 if i!=5 else .96
            var p=Vector3(s*(1.51 if i!=5 else 2.92),.941+scale1*.309,-7.53+i*2.22)
            put(town.jetty,p,scale1)
        put(town.jetty,Vector3(s*1.49,3.28,-7.61),.0,false,false,.889)
    for x in [-2.36,.614,1.652]:
        put(town.ferry,Vector3(x,2.312,-1.064),.0,false,false,1.271).ferry=true
    put(town.ferry,Vector3(-.922,3.141,-.937),.0,false,true,1.08).ferry=true
    for top in town.tops:put(null,top,.0,false,false,1.149)
    put(town.bakery,Vector3(.14,2.293,3.421))
    put(town.bakery,Vector3(-1.89,2.211,3.437))
    put(town.bell,BELL,.0,false,true)
    put(town.bakery,Vector3(2.282,1.926,3.682),.0,false,false,1.56)
    # The two iron lamp standards stand outside the traversable channel,
    # against the fingerposts. Leave the playable yard untouched.
    for p in [Vector2(5.952,7.269),Vector2(1.083,20.654)]:
        var at=g.land.at(p.x,p.y)+HEAD*.938
        var offset=Vector3(.0,.0,-.258) if p.y<16. else Vector3(-.253,.0,.0)
        put(null,at+offset,.938,true)
    for j in 24:
        var u=.5+.5*cos(3.78*j)
        var v=.5+.5*sin(1.466*j)
        points.append(Vector3(u,.0,v))

func start():
    now=.0
    calls.clear()
    for wick in lights:
        wick.age=11.
        wick.level=.0
        wick.halo.hide()
    whale.reset()
    twin.reset()
    group.show()
    active=true

func stop():
    if not active:return
    if is_instance_valid(group):group.hide()
    active=false
    calls.clear()
    for key in [LAMP,PORCH,FLASH,FEET]:
        RenderingServer.global_shader_parameter_set(key,Vector4.ZERO)

func wave(from:Vector3,back=false):
    calls.append([from,.0,back])
    if calls.size()>10:calls.pop_front()

func tick(dt):
    if not active:return
    now+=dt
    whale.tick(dt)
    twin.tick(dt)
    var at=pair.captain.position
    RenderingServer.global_shader_parameter_set(FEET,Vector4(at.x,at.y,at.z,1.))
    RenderingServer.global_shader_parameter_set(LAMP,whale.point())
    RenderingServer.global_shader_parameter_set(PORCH,twin.point())
    for k in range(calls.size()-1,-1,-1):
        var call=calls[k]
        call[1]+=dt
        if call[1]>5.771:calls.remove_at(k)
    var glow=Vector4.ZERO
    var best=.011
    for wick in lights:
        wick.age+=dt
        var to=wick.point(pair.mid+Y)
        var light=.0
        for call in calls:
            var span=wick.at.distance_to(call[0])
            if span>55.:continue
            var t=call[1]-(.143 if call[2] else .426)-.0653*span
            if t<.0 or t>1.37:continue
            var x=smoothstep(.0,.226,t)*(1.-smoothstep(.309,1.054,t))
            if x>light:
                light=x
                wick.age=t
        wick.level=light
        if light<.011:continue
        var value=light/(1.+.048*to.length_squared())
        if value>best:
            best=value
            glow=Vector4(wick.at.x,wick.at.y,wick.at.z,light*3.794)
    RenderingServer.global_shader_parameter_set(FLASH,glow)

func grain(pos,radius,weight,tint,star=false,rotation=.0):
    var life=g.life
    life.mote(pos,radius*2.59,tint,weight*.344)
    life.mote(pos,radius,tint,weight*.726,4.)
    life.mote(pos,radius*.631,silvery,weight,1. if star else 4.,rotation)
    visible_motes+=1

func draw():
    if not active:return
    var eye=g.lens.cam.position
    var center=pair.mid+Y
    var reduced=g.prefs.reduced
    visible_motes=0
    twin.root.visible=lin.sk.is_visible_in_tree()
    g.life.beneath(pair.captain)
    if twin.root.visible:g.life.beneath(lin)
    var index=0
    for wick in lights:
        index+=1
        wick.paint(index,now,center,eye,reduced)
        if not wick.halo.visible or wick.level<.02:continue
        var rel=eye-wick.at
        var pt=wick.at+rel.normalized()*(.261 if not wick.ferry else .117)
        var a=wick.level*(.591 if reduced else .966)
        grain(pt,.298*wick.size,a,COLD if wick.cold else CENTRE,true,.14)
        if reduced or rel.length_squared()>441.:continue
        for i in 3:
            var phase=wick.age
            var t=phase*4.47+i*3.7
            var pos=pt+Vector3(.279*sin(t),phase*(.372+.062*i),.311*cos(t))
            grain(pos,.091,a,SUN)
    if reduced:return
    # Groups of insects near the verges and little flecks of light
    # ascending with the warmed air, anchored to the world.
    for j in points.size():
        var wick=lights[j%lights.size()]
        var dir=eye-wick.at
        if dir.length_squared()>331.:continue
        var seed=points[j]
        var phi=seed.x*6.1+now*.866
        var gain=smoothstep(-.36,.937,sin(now*2.56+seed.z*25.1))
        if gain<.05:continue
        var p=wick.at+Vector3(1.215*cos(phi)+.521*sin(phi*2.719),-.763+.53*sin(phi*2.36),1.432*sin(phi*.587))
        if p.distance_squared_to(eye)<1.49:continue
        grain(p,.121,gain,Color("ffec6c") if j%4!=2 else COLD)
    for fin in [whale,twin]:
        if fin.root.visible and fin.energy>.038:
            for i in 4:
                var age=fposmod(1.234*now+i*.25,1.)
                var angle=age*1.61+i*1.76
                var p=fin.where+Vector3(.257*cos(angle),age*.529,.267*sin(angle))
                grain(p,.086,sin(PI*age)*fin.energy,CENTRE,true,angle*.287)
