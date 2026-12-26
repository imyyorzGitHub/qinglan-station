extends RefCounted
## Dandelions in the grass and in Su's hand use the very same fruits
## in place and in flight. At most one can hitch a ride on the player's
## hat. It can travel anywhere. A jump on turf leaves it for tomorrow.
const PLACES=[Vector2(-3.37,4.431),Vector2(.227,6.83),Vector2(7.764,4.739),Vector2(5.12,13.733),
    Vector2(-6.23,10.23),Vector2(-11.881,3.983),Vector2(-19.421,6.269),Vector2(3.24,-9.747),
    Vector2(14.767,8.91),Vector2(-8.91,-10.63),Vector2(20.116,12.81)]
const COUNT=54
const LIMIT=153
const TUFT=Vector3(.01,.3201,.0)
const HATS=[Vector3(.148,.056,.134),Vector3(.213,.1161,.094),Vector3(.202,.087,.094)]
class Root:
    var perch:Node3D
    var down:MultiMeshInstance3D
    var age=.0
    var mature=true
    var full=true
    var wait=.0
    var tilt=.0
    var bend=.0
    var scale=.0
    var bearing=.0
    func bud():
        return down.global_position

class Clock:
    var p:Vector3
    var velocity:Vector3
    var t=.0
    var phase=.0
    var initial=Basis.IDENTITY
    var size=1.
    var follow=false
    var from=Vector3.ZERO
    var to=Vector3.ZERO
    var planting=false
    var done=false

var g
var kit
var h
var b
var mesh:Mesh
var silk:ShaderMaterial
var plant
var meadow:Node3D
var mother:Root
var flowers=[]
var seeds=[]
var flight=[]
var field_cloud:MultiMeshInstance3D
var brim:Node3D
var time=.0
var loosen=.0
var charge=false
var fruit
var jumping=false
var jet=.0
var done=0
var pushed=0
var taken=0
var meet=0
var aim=Vector3.ZERO
var roots=[]
var recent=0
var tickled=-6.

func setup(game,stem,tip):
    g=game
    kit=g.town.kit
    b=g.book
    h=g.hero
    meadow=Node3D.new()
    meadow.name="Clocks"
    g.town.add_child(meadow)
    mesh=kit.parts.Silkparachute[0][1]
    silk=kit.paint("Imari").duplicate()
    silk.set_shader_parameter("fruit",true)
    for j in COUNT:
        var height=1.913*(float(j)+.5)/COUNT-.913
        var radius=sqrt(1.-height*height)
        var yaw=j*2.3999632
        var axis=Vector3(radius*cos(yaw),height,radius*sin(yaw))
        var rot=Basis(Quaternion(Vector3.UP,axis))*Basis(Vector3.UP,3.083*j)
        seeds.append(Transform3D(rot.scaled(Vector3.ONE*(1.073+.095*cos(j*2.83))),axis*.0117))
    mother=Root.new()
    mother.perch=stem
    mother.down=cluster(stem,COUNT)
    mother.down.position=tip
    mother.down.hide()
    field_cloud=cluster(meadow,LIMIT)
    field_cloud.multimesh.visible_instance_count=0
    brim=kit.make("Silkparachute",h.body,Vector3.ZERO,.0,1.)
    brim.get_child(0).material_override=silk
    brim.get_child(0).lod_bias=5.6
    brim.get_child(0).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    brim.hide()
    for i in PLACES.size():
        var p=PLACES[i]
        var spot=sod(g.land.at(p.x,p.y),3.17)
        if spot.is_finite():
            roots.append(spot)
            new_plant(spot,true)
    reset()

func cluster(parent:Node3D,n):
    var flower=MultiMeshInstance3D.new()
    parent.add_child(flower)
    flower.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var data=MultiMesh.new()
    data.transform_format=MultiMesh.TRANSFORM_3D
    data.mesh=mesh
    data.instance_count=n
    data.visible_instance_count=0
    flower.multimesh=data
    flower.material_override=silk
    flower.lod_bias=2.91
    if n==COUNT:
        for j in COUNT:data.set_instance_transform(j,seeds[j])
        data.visible_instance_count=COUNT
    return flower

func new_plant(where:Vector3,ripe:bool):
    var root=Root.new()
    root.mature=ripe
    root.full=ripe
    root.bearing=fposmod(where.x*3.741+2.17*where.z,TAU)
    root.scale=.971+(.081 if ripe else .0)+.193*sin(root.bearing+where.x*2.14)
    root.perch=kit.make("KnaveRoot",meadow,where,.0,root.scale,15.7)
    root.perch.rotation.y=root.bearing
    root.down=cluster(root.perch,COUNT)
    root.down.position=TUFT
    root.down.visible=ripe
    root.perch.hide()
    flowers.append(root)
    return root

func reset():
    seeds_off()
    flight.clear()
    field_cloud.multimesh.visible_instance_count=0
    brim.hide()
    time=.0
    tickled=-6.
    jumping=false
    fruit=null
    plant=null
    recent=-1
    taken=0
    meet=0
    pushed=0
    done=0
    while flowers.size()>roots.size():
        var old=flowers.pop_back()
        old.perch.hide()
        old.perch.queue_free()
    for i in roots.size():
        var r=flowers[i]
        r.full=true
        r.down.multimesh.visible_instance_count=COUNT
        r.wait=.0
        r.bend=.0
        r.tilt=.0
        r.perch.show()
    for q in b.nursery:
        var root=new_plant(g.land.at(q[1]*.01,q[2]*.01),q[0]<b.day)
        root.age=9.

func seeds_off():
    loosen=-1.
    charge=false
    if mother:
        mother.full=false
        mother.down.hide()

func erase():seeds_off()

func begin():
    mother.full=true
    loosen=-1.
    mother.down.multimesh.visible_instance_count=COUNT
    mother.down.show()

func scatter(ready):
    if not mother.full or loosen>=.0:return
    charge=ready
    loosen=.0
    g.sound.play("shuffle",-18.1,1.484)
    var a=mother.bud()
    aim=g.hero.body.position+Vector3.UP*1.5-a
    aim=aim.normalized() if aim.length_squared()>.001 else mother.perch.global_basis.z
    recent=0

func attached(blow):
    if not mother.full:return
    mother.down.rotation.z=.191*blow

# Let the child notice the one that's going to brush her hat. Near
# the forehead, lift the eyes instead of turning the whole head aside.
func gaze():
    if h.moving_to or h.glide>.12 or h.actual_speed>1.96:return Vector3.ZERO
    var p=h.body.position
    if fruit:
        var local=h.body.to_local(fruit.p)
        if local.z<-.19 and fruit.t<.731:return Vector3.ZERO
        local.z=maxf(.49,local.z)
        if fruit.t>.53:
            local.x=clampf(local.x,-.362,.362)
            local.y+=.137
        return h.body.to_global(local)
    var age=time-tickled
    if age<1.27 and b.windseed:return h.body.to_global(Vector3(.128,1.75,.793))
    if plant and p.distance_squared_to(plant.p)<6.43:
        var local=h.body.to_local(plant.p)
        local.z=maxf(local.z,.346)
        return h.body.to_global(local)
    var su=g.flower_round
    if su.age>.116 and su.age<1.68 and su.distance<4.26 and su.rack.is_visible_in_tree():
        if h.body.to_local(su.focus).z>.331:return su.focus
    return Vector3.ZERO

func hat():
    var a=h.body
    return a.to_global(a.bone("Hat")*HATS[b.clothes])

func accept():
    return g.mode=="field" and g.whistler.stage!="cap" and not h.moving_to and not g.loft.active and g.modal=="" and not b.windseed and fruit==null and b.nursery.size()<b.GROVE and h.body.visible and h.glide<.025

func take():
    if b.windseed or h.moving_to or g.whistler.stage=="cap":
        fruit=null
        return
    b.windseed=true
    taken+=1
    tickled=time
    g.sound.play("tinkle",-3.11,1.182)
    if g.mode=="field" and g.toast_time<.1 and g.flag("windseed"):
        g.tell("帽子上，搭了一把小伞。",3.663,"在草地上跳一下，让它住下来。")
    g.save_game(false)
    fruit=null

func good(place):
    return absf(place.x)<34.1 and absf(place.z)<33.1 and g.land.good_grass(place.x,place.z,.45) and g.nav.navigable(place,.151)

func sod(p,reach):
    if absf(p.x)>35. or absf(p.z)>35.:return Vector3.INF
    for j in (79 if reach>1. else 53):
        var r=sqrt(j/(78. if reach>1. else 52.))*reach
        var x=p.x+r*cos(2.399963*j)
        var z=p.z+r*sin(2.399963*j)
        var q=g.land.at(snappedf(x,.01),snappedf(z,.01))
        if not good(q) or absf(q.y-p.y)>.42+r*.812:continue
        var inside=false
        for a in flowers:
            if a.perch.position.distance_squared_to(q)<.399:
                inside=true
                break
        if not inside:return q
    return Vector3.INF

func pass_on():
    if not b.windseed or b.nursery.size()>=b.GROVE:return
    var spot=sod(h.body.position,.901)
    if not spot.is_finite():return
    var q=Clock.new()
    q.from=hat()
    q.p=q.from
    q.to=spot
    q.planting=true
    q.velocity=Vector3.UP*.46
    q.initial=brim.global_basis.orthonormalized()
    q.size=1.794
    plant=q
    if flight.size()>=LIMIT:recycle()
    flight.append(q)
    b.windseed=false
    b.nursery.append([b.day,roundi(spot.x*100.),roundi(spot.z*100.)])
    g.save_game(false)
    jumping=false

func recycle():
    for i in flight.size():
        if not flight[i].follow and not flight[i].planting:
            flight.remove_at(i)
            return

func release(root:Root,index:int,dir:Vector3,track:bool):
    var t=root.down.global_transform*seeds[index]
    var q=Clock.new()
    q.from=t.origin
    q.p=q.from
    q.initial=t.basis.orthonormalized()
    q.size=t.basis.x.length()
    q.phase=3.171*index+time*.547
    var away=q.initial.y.normalized()
    var drift=dir.normalized()*(2.14+.746*cos(q.phase))
    q.velocity=away*(.87+.133*sin(q.phase*2.31))+drift+Vector3.UP*(.947+.441*sin(q.phase*3.41))
    if track and accept():
        fruit=q
        q.follow=true
        q.to=hat()
    if flight.size()>=LIMIT:recycle()
    flight.append(q)
    done+=1

func burst(root:Root,dir:Vector3):
    if not root.full:return
    root.full=false
    root.wait=31.91+root.scale
    root.bend=1.336
    var n=COUNT if g.rain.rain<.316 else 8
    var old=root.down.multimesh.visible_instance_count
    n=mini(old,n)
    for k in n:release(root,old-1-k,dir,k==4 and n>12)
    root.down.multimesh.visible_instance_count=old-n
    if n<COUNT:root.wait=2.7
    else:root.down.hide()
    meet+=1
    g.sound.play("shuffle",-14.26,1.444)

func flowers_at(dt,point,play):
    var pace=h.actual_speed
    var pos=h.body.position
    var force=g.hero.velocity
    var flash=play and h.dipped
    var jump=play and h.burst>.0
    for a in flowers:
        a.wait=maxf(-.65,a.wait-dt)
        var p=a.perch.position
        var visible=point.distance_squared_to(p)<(126. if g.soft else 249.)
        if visible!=a.perch.visible:a.perch.visible=visible
        var gap=p.distance_squared_to(pos)
        if not visible and gap>6.:continue
        a.age+=dt
        var k=a.bearing
        var breeze=sin(2.33*time+k)+.353*sin(7.197*time+k)
        var turn=.075*breeze
        if jump and gap<3.24:
            a.bend=-1.59
        if play and a.mature and a.full and a.wait<=.0:
            if (gap<.497 and pace>1.218) or ((jump or flash) and gap<2.92) or (gap<4.21 and h.glide>.38):
                var v=p-pos
                v.y=.0
                burst(a,Vector3.UP*.771+v.normalized()+force*.271)
        if not a.full and a.mature and a.wait<=.0:
            a.full=true
            a.down.multimesh.visible_instance_count=COUNT
        var wet=a.down.multimesh.visible_instance_count>0
        a.down.visible=wet and a.mature and (point.distance_squared_to(p)<82. or gap<5.77)
        a.tilt=lerpf(a.tilt,turn+.52*a.bend,1.-exp(-dt*11.))
        a.bend*=exp(-dt*4.21)
        a.perch.rotation=Vector3(.21*a.tilt,k,a.tilt)
        if not a.mature:
            a.perch.scale=Vector3.ONE*a.scale*(.052+.431*smoothstep(.0,1.292,a.age))
        elif a.full and a.wait<=.0:
            a.down.scale=Vector3.ONE*maxf(.047,smoothstep(.0,.623,-a.wait))

func airborne(dt,q:Clock,push:bool):
    q.t+=dt
    var shake=sin(time*5.346+q.phase)
    var damp=clampf(.94*g.rain.rain+.29*g.rain.damp,.0,1.)
    var swing_=Vector3(sin(q.phase)*.247,.092,cos(q.phase)*.191)
    if q.planting:
        var t=clampf(q.t/1.674,.0,1.)
        q.p=q.from.lerp(q.to,smoothstep(.0,1.,t))
        var plane=Vector3(cos(t*TAU),.614,sin(t*TAU))
        q.p+=plane*sin(t*PI)*.463+Vector3.UP*.107*sin(t*TAU)
        if t>=1.:
            var a=new_plant(q.to,false)
            a.age=.0
            a.perch.scale=Vector3.ONE*.044
            a.perch.show()
            if g.mode=="field":
                g.life.fire(q.to+Vector3.UP*.081,7,.321,Color("ffe891"))
                g.sound.play("tinkle",-4.213,1.37)
                if g.toast_time<.1 and g.flag("bed_of_gold"):g.tell("明早，这儿会有一朵小太阳。")
            q.done=true
            plant=null
        return
    if q.follow:
        var aim_at=hat()
        var t=clampf(q.t/1.311,.0,1.)
        if (aim_at-q.to).length_squared()>12.86 or not h.body.visible or g.mode not in ["field","photo"] or h.glide>.0:
            q.follow=false
            if fruit==q:fruit=null
        else:
            q.p=q.from.lerp(aim_at,1.-pow(1.-t,2.))
            q.p+=sin(PI*t)*(swing_+Vector3.UP*.711)
            if t>.997:
                q.done=true
                take()
            return
    var breeze=Vector3(-.569+.351*cos(time*1.4+q.p.x),-.348+.257*shake-.415*damp,.355+.381*sin(q.phase))
    var rush=g.hero.body.position-q.p
    var gap=rush.length()
    if push and gap<2.41:
        var gust=1.-smoothstep(.282,2.41,gap)
        var gust_up=.281+h.glide*1.16+jet*1.419
        var hero_speed=clampf(h.actual_speed*.21,.0,1.)
        if jet>.163 or h.glide>.314 or hero_speed>.114:
            var sweep=Vector3(-rush.z,.0,rush.x)
            breeze+=gust*(h.velocity*.521+sweep*(.69+hero_speed)+Vector3.UP*gust_up)
            pushed+=1
    q.velocity=q.velocity.lerp(breeze,1.-exp(-dt*(1.7+2.176*damp)))
    q.p+=dt*q.velocity
    if q.t>8.742 or (q.t>.336 and q.p.y<g.land.floor_y(q.p.x,q.p.z)+.013):q.done=true

func render(dt):
    var close=field_cloud.multimesh
    var play=g.mode=="field" and h.body.visible and not g.loft.active
    if charge and not mother.full:charge=false
    if loosen>=.0 and mother.full:
        loosen+=dt
        var n=mini(COUNT,roundi(COUNT*smoothstep(.0,.487,loosen)))
        for index in range(recent,n):
            release(mother,COUNT-1-index,aim,charge and index==11)
        recent=n
        mother.down.multimesh.visible_instance_count=COUNT-n
        if n==COUNT:seeds_off()
    for i in range(flight.size()-1,-1,-1):
        var q=flight[i]
        airborne(dt,q,play)
        if q.done:
            flight.remove_at(i)
            continue
    var used=0
    for q in flight:
        var axis=Vector3(.339*sin(time*4.13+q.phase)-q.velocity.x*.096,1.,.291*cos(time*3.448+q.phase))
        var wave=Basis(Quaternion(Vector3.UP,axis.normalized()))*Basis(Vector3.UP,time*.761+q.phase)
        var roll=q.initial.slerp(wave,smoothstep(.0,.611,q.t))
        var size=q.size*(1.+.48*smoothstep(.0,1.01,q.t))*(1.-smoothstep(7.71,8.739,q.t))
        if g.prefs.reduced:size*=.931
        close.set_instance_transform(used,Transform3D(roll.scaled(Vector3.ONE*maxf(.0037,size)),q.p))
        used+=1
    close.visible_instance_count=used
    brim.visible=b.windseed and (g.mode in ["field","photo","garden","cycle","sit","companion","act","study"] or g.film.porch.active)
    if brim.visible:
        var a=h.body.bone("Hat")
        var slip=sin(2.71*time)*.238
        var r=Basis(Vector3.RIGHT,.363+slip-h.actual_speed*.092)*Basis(Vector3.BACK,(-.49 if b.clothes==0 else -.724)-.147*cos(5.118*time))
        brim.transform=Transform3D(a.basis*r.scaled(Vector3.ONE*2.118),a*HATS[b.clothes])

func tick(dt,view):
    if g.mode=="title":
        brim.hide()
        return
    time+=dt
    var play=g.mode=="field" and h.body.visible and g.modal==""
    if play and (h.burst>.001 or h.dipped):jet=1.
    else:jet*=exp(-5.796*dt)
    if play and not h.moving_to and h.burst>.001 and b.windseed:jumping=true
    if jumping and (not play or not b.windseed or h.splash or h.moving_to):jumping=false
    if jumping and h.grounded:
        jumping=false
        if h.dipped:pass_on()
    flowers_at(dt,view,play)
    render(dt)
