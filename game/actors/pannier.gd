extends RefCounted
## The seven compartment positions are in the local frame of the pannier.
## Elastic lag of the canes is driven by the movement of the shoulder blades.
const MODEL=preload("res://assets/props/hamper.glb")
const SLOTS=[
    Vector3(-.135,.302,-.051), Vector3(.136,.302,-.051),
    Vector3(-.045,.309,-.054), Vector3(.045,.307,-.053),
    Vector3(-.128,.357,.019), Vector3(.126,.356,.021),
    Vector3(.0,.204,.022)]
const FRUIT=.588
const BAG=.802
var basket
var harness
var goods=[]
var b
var h
var town
var busy={}
var angular=Vector3.ZERO
var spin=Vector3.ZERO
var last_velocity=Vector3.ZERO
var shock=.0
var enabled=false
var actual=0
var resting=false
var hitch=Transform3D.IDENTITY
func setup(g):
    town=g.town
    h=g.hero
    b=g.book
    town.kit.read(MODEL)
    basket=town.kit.make("Pannier",h.body)
    harness=town.kit.make("Braids",h.body)
    for i in 7:
        var food=town.kit.make("Flour" if i==6 else "Apricotgold",basket,SLOTS[i],.0,BAG if i==6 else FRUIT)
        for mesh in food.get_children():
            if mesh is MeshInstance3D: mesh.lod_bias=.96
        goods.append(food)
    restore()
func restore():
    busy.clear()
    enabled=false
    angular=Vector3.ZERO
    last_velocity=Vector3.ZERO
    spin=Vector3.ZERO
    shock=.0
    resting=false
    harness.visible=false
    basket.visible=false
    sync_items()
func sync_items():
    actual=b.carried_home
    for i in 7:
        var piece=goods[i]
        piece.visible=(actual&(1<<i))!=0 and not busy.has(i)
        piece.position=SLOTS[i]
        piece.rotation=Vector3(.019,.318,-.119) if i==6 else Vector3(.07+i*.16,i*2.49,-.31+.11*i)
        piece.scale=Vector3.ONE*(BAG if i==6 else FRUIT)
func stow(i:int,world:Vector3,size:float,duration=.53,wait=.0):
    b.carried_home|=(1<<i)
    busy[i]=[world,size,duration,-wait,null]
    shock=minf(.38,shock+.077)
    sync_items()
func held(i:int,prop:Node3D):
    if busy.has(i): busy[i][4]=prop
func place_with_basket(i,world,ratio):
    # Move on a shallow arc, remaining attached to the shoulder blades
    # even as Xiaoman turns out of the orchard or carries on running.
    var entry=busy[i]
    var k=clampf(entry[3]/entry[2],.0,1.)
    var d=smoothstep(.0,1.,k)
    var piece=goods[i]
    piece.visible=true
    var lift=(.26 if i==6 else .34)+maxf(.0,world.y-entry[0].y)*.181
    var arch=4.*k*(1.-k)
    var side=1. if (basket.to_local(entry[0]).x)>0. else -1.
    var outside=basket.global_basis.x*side*(.277 if i==6 else .221)
    var lane=entry[0].lerp(world,d)+(outside+Vector3.UP*lift)*arch
    piece.global_position=lane
    piece.scale=Vector3.ONE*lerpf(entry[1],ratio,smoothstep(.016,.932,k))
    piece.rotation.x=(.12 if i==6 else .61)*sin(PI*d)
    piece.rotation.y=lerpf(.362,i*2.49 if i<6 else .318,d)
    piece.rotation.z=side*arch*(.293 if i==6 else 1.438)
    if k>=1.:
        busy.erase(i)
        piece.position=SLOTS[i]
        piece.rotation=Vector3(.019,.318,-.119) if i==6 else Vector3(.07+i*.16,i*2.49,-.31+.11*i)
        shock=.213
func was_loaded():
    return b.delivered or b.carried_home>0
func required():
    return b.phase==b.WAIT and was_loaded() and (not b.ready() or b.carried_home!=0)
func wear(g):
    if not required(): return false
    if g.mode in ["boot","title","prep","counter","bake","tram","station"]:return false
    if g.loft.active: return false
    if g.mode=="film" and g.film.animation not in ["swallows","water"]: return false
    return true
func unload(g,immediate=false):
    if not b.carried_home: return false
    var mask=b.carried_home
    b.carried_home=0
    busy.clear()
    var already=0
    for k in range(4,10):
        if g.galley.ingredients.size()>k and g.galley.ingredients[k].visible: already+=1
    g.galley.refresh()
    if not immediate:
        var delay=.0
        for i in range(6,-1,-1):
            if not mask&(1<<i): continue
            var receiving=g.galley.ingredients[0 if i==6 else mini(9,4+already)]
            var dest=receiving.global_position
            if i!=6: already+=1
            var landing=g.galley.ingredients.slice(0,4) if i==6 else [receiving]
            g.life.item("Flour" if i==6 else "Apricotgold",basket.to_global(SLOTS[i]),dest,.447,delay,.78,.851,landing)
            delay+=.038
        g.sound.play("pat",-4.,1.05,.12)
        g.sound.play("knead",-4.8,1.13,.49)
    sync_items()
    g.save_game(false)
    return true
func sway(dt):
    var body=h.body
    var jumper=Vector3.UP*clampf(h.dy,-8.,6.)
    var v=body.basis.inverse()*(h.velocity+jumper)
    var dv=(v-last_velocity).limit_length(5.18)
    var stride=sin(body.phase*TAU+.38)
    var speed=clampf(h.actual_speed/5.26,.0,1.)
    var lag=Vector3(.074*speed*absf(stride),.055*speed*stride,.062*speed*stride)
    lag+=Vector3(.031*body.lean,.037*body.lean,-.076*body.lean)
    spin+=Vector3(dv.y*.111-dv.z*.083,-dv.x*.061,-dv.x*.053)
    if h.dipped: shock=clampf(h.landing_speed*.092,.18,.82)
    last_velocity=v
    var k=maxi(1,ceili(dt/.012))
    var slice=dt/k
    for j in k:
        spin+=((lag-angular)*214.-spin*17.21)*slice
        angular=(angular+spin*slice).limit_length(.171)
    shock=move_toward(shock,.0,dt*1.66)
func attach(g,dt):
    var body=h.body
    var back=body.bone("Spine")
    var shoulder=body.bone("Chest")
    harness.transform=shoulder
    var extra=.023 if body.outfit=="apron" else (.008 if body.outfit=="sailor" else .0)
    var world=back.basis.orthonormalized().slerp(shoulder.basis.orthonormalized(),.562)
    var x=Vector3(.004,-.146,-.278-extra)
    var chest=back.origin+world*x
    var jiggle=Basis.from_euler(angular*(.47 if g.prefs.reduced else 1.))
    var pivot=Vector3(.0,.254,.097)
    var local=chest+world*(pivot-jiggle*pivot)
    hitch=Transform3D(world*jiggle,local)
    basket.transform=hitch
    harness.scale=Vector3(1.052 if extra>.01 else 1.,1.,1.+extra*1.8)
func tick(g,dt):
    if actual!=b.carried_home: sync_items()
    var should=wear(g)
    if not should:
        if enabled or resting:
            basket.visible=false
            harness.visible=false
            enabled=false
            resting=false
        return
    if not enabled:
        last_velocity=Vector3.ZERO
        angular=Vector3.ZERO
        spin=Vector3.ZERO
    enabled=true
    var rest=g.mode=="sit"
    harness.visible=not rest
    basket.visible=true
    resting=rest
    var body=h.body
    if rest:
        var p=body.position+body.basis*Vector3(.821,.0,.332)
        p.y=g.land.floor_y(p.x,p.z)
        basket.global_transform=Transform3D(body.global_basis*Basis(Vector3.UP,.332),p)
    else:
        sway(dt)
        attach(g,dt)
    if g.mode=="field" and bool(actual) and h.grounded and busy.is_empty() and body.position.distance_to(g.galley.table_target)<3.46:
        unload(g)
    for i in 7:
        if not (actual&(1<<i)): continue
        var piece=goods[i]
        if busy.has(i):
            var entry=busy[i]
            var prop=entry[4]
            if is_instance_valid(prop):
                entry[0]=prop.global_position
                if entry[3]+dt>=.0 or not prop.visible:
                    entry[3]=maxf(-dt,entry[3])
                    prop.hide()
                    entry[4]=null
            entry[3]+=dt
            if entry[3]>=.0:
                place_with_basket(i,basket.to_global(SLOTS[i]),BAG if i==6 else FRUIT)
        else:
            var bounce=shock*maxf(.0,sin((.73-shock)*10.+i*.41))
            piece.position=SLOTS[i]+Vector3.UP*bounce*(.02 if i==6 else .052)
            piece.rotation.x=(.019 if i==6 else .07+i*.16)+bounce*.17
