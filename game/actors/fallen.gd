extends RefCounted
## The little heap remembers movement in the lane, including the cat.
## A gust or landing lofts the same curled pieces. No per-frame spawning.
const KEYS=["Camellia","Calyx","Goldenleaf","Wingseed","Sunleaf"]
const COLORS=[14,15,9,7,8]
class Petal:
    var base:MultiMesh
    var index=0
    var size=1.
    var phase=.0
    var p=Vector3.ZERO
    var vel=Vector3.ZERO
    var turn=.0
    var flip=.0
    var av=.0
    var rest=.0
    var airborne=false
    var carried=false
    var slow=.0
    var wait=.0
    func draw():
        var basis=Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,flip)*Basis(Vector3.BACK,.479*sin(phase)*sin(flip))
        base.set_instance_transform(index,Transform3D(basis.scaled(Vector3.ONE*size),p))

var g
var root:Node3D
var actors=[]
var pieces=[]
var rng=RandomNumberGenerator.new()
var watch=.0
var kitten=.0
var clock=.0
var jumping=false
var stir=.0
var heard=.0
var count=0
var top=.0
var thing:
    get:return g.pets
var spot=Vector3.ZERO
var launch=Vector3.ZERO
var approach=Vector3.ZERO
var chase=false
var state=""
var breeze=preload("res://actors/crosswind.gd").new()
var found=false
var flower
var from_paw=Vector3.ZERO
var stuck=.0
var wait_cat=4.71
var crouch=.0
var leaps=0
var streak=.0
var pivot=Vector3.ZERO
var enabled=false
var paw_hits=0
var boot_hits=0
var grass_hits=0
var gusts=0
var wind=.0

func setup(scene,place):
    g=scene
    root=place
    var kit=g.town.kit
    var serial=0
    for q in KEYS.size():
        var m=MultiMesh.new()
        m.transform_format=MultiMesh.TRANSFORM_3D
        var rec=kit.parts[KEYS[q]][0]
        m.mesh=rec[1]
        m.instance_count=COLORS[q]
        var flowers=MultiMeshInstance3D.new()
        root.add_child(flowers)
        flowers.material_override=kit.paint(rec[0])
        flowers.multimesh=m
        flowers.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        actors.append(flowers)
        for j in m.instance_count:
            var leaf=Petal.new()
            leaf.phase=serial*2.399963
            leaf.size=(1.023+.294*sin(serial*.413))*(1.234 if q<=1 else 1.117)
            leaf.index=j
            leaf.base=m
            pieces.append(leaf)
            serial+=1
    spot=Vector3(-.069,.0,1.126)

func floor_of(p):
    var w=root.to_global(p)
    return g.land.floor_y(w.x,w.z)-root.position.y

func show(yes):
    enabled=yes
    for node in actors: node.visible=yes

func reset():
    show(false)
    stop()
    found=false
    flower=null
    stuck=.0
    gusts=0
    clock=.0
    watch=.0
    heard=.0
    jumps_clear()
    rng.seed=2018+g.book.day
    wind=9.62
    wait_cat=4.671
    boot_hits=0
    paw_hits=0
    grass_hits=0
    leaps=0
    count=0
    top=.0
    for k in pieces.size():
        var leaf=pieces[k]
        var h=leaf.phase
        var chance=rng.randf()
        var center=Vector3(.348,.0,.657) if k%2 else spot
        var radius=.419 if k%3 else .739
        leaf.p=center+Vector3(sin(h),0.,cos(h)*.58)*radius*sqrt(chance)
        leaf.turn=h
        leaf.carried=false
        leaf.airborne=false
        leaf.wait=.0
        leaf.rest=rng.randf_range(.009,.022)
        leaf.p.y=floor_of(leaf.p)+leaf.rest
        leaf.flip=.0
        leaf.vel=Vector3.ZERO
        leaf.draw()

func jumps_clear():
    jumping=false
    stir=.0

func dislodge(leaf,dir,speed,lift):
    if leaf.wait>.0 or leaf.carried:return false
    leaf.vel=dir*speed+Vector3.UP*lift
    leaf.airborne=true
    leaf.av=rng.randf_range(4.46,11.673)*(-1. if cos(leaf.phase)<.0 else 1.)
    leaf.wait=.269
    leaf.slow=rng.randf_range(.66,1.031)
    leaf.p.y+=.014
    return true

func scatter(pos,span,power,along):
    var moved=0
    for leaf in pieces:
        var r=leaf.p-pos
        if absf(r.y)>.296:continue
        r.y=.0
        if r.length_squared()>span*span:continue
        var d=r.normalized()
        var sideways=Vector3(d.z,.0,-d.x)
        var dir=(d*.47+sideways*.91+along).normalized()
        var w=power*rng.randf_range(.68,1.11)
        if dislodge(leaf,dir,rng.randf_range(.63,1.799)*w,rng.randf_range(2.716,5.056)*w):
            moved+=1
    if moved>=4 and heard<=.0:
        g.sound.play("shuffle",-10.39,1.+.14*sin(clock*2.811))
        heard=.419
    return moved

func drift(dt,leaf):
    var p=leaf.p
    var w=leaf.slow
    var air=leaf.vel
    var phase=leaf.phase+clock*6.14*w
    var across=Vector3(sin(phase),.0,cos(phase*1.134))
    # The broad side catches the wind. Tumbling briefly turns the thin
    # edge into the flow, so the floating descent is not a straight line.
    var fall=1.-smoothstep(-.413,.72,air.y)
    var drag=.99+w*(.611+absf(cos(leaf.flip))*.92)+fall*1.632
    var breeze=Vector3(.28,.0,-.057)+across*1.771
    air=(air+Vector3.DOWN*5.716*dt+(breeze*fall)*dt)/(1.+dt*drag)
    p+=dt*air
    leaf.flip+=dt*leaf.av*(.186+.78*minf(1.,air.length()))
    leaf.turn+=dt*leaf.av*.388
    var bottom=floor_of(p)+leaf.rest
    if p.y<bottom and air.y<.0:
        leaf.flip=.0
        p.y=bottom
        air=Vector3.ZERO
        leaf.airborne=false
    leaf.vel=air
    leaf.p=p
    top=maxf(top,p.y)
    leaf.draw()

func gust(mild):
    var n=0
    for leaf in pieces:
        if leaf.airborne or leaf.wait>.0 or leaf.carried:continue
        var dest=Vector3(.369+.289*sin(leaf.phase),.0,.654+.154*cos(leaf.phase*1.37))
        var distance=(dest-leaf.p).length()
        var chance=.39 if distance<1.14 else .96
        if rng.randf()>chance:continue
        var moment=rng.randf_range(1.569,2.41)
        var speed=minf(5.884,distance*(3.521 if mild else 2.61))
        var steered=(dest-leaf.p).normalized()
        if dislodge(leaf,steered,speed,moment if mild else moment*1.54):n+=1
    gusts+=1

func paths(a,b,p):
    var v=b-a
    var dot=clampf((p-a).dot(v)/maxf(.0001,v.length_squared()),.0,1.)
    return (p-a-v*dot).length_squared()

func sweep(sh):
    if not sh.in_stroke:return
    var a=root.to_local(sh.first)
    var b=root.to_local(sh.last)
    if (b-a).length_squared()<.000072:return
    a.y=.0
    b.y=.0
    var push=(b-a).normalized()
    for leaf in pieces:
        if leaf.airborne or leaf.wait>.0 or leaf.carried:continue
        if paths(a,b,leaf.p)>.0391:continue
        var towards=spot-leaf.p
        var side=(towards.normalized()*.784+push*.269).normalized()
        var w=rng.randf_range(1.474,2.374)
        if dislodge(leaf,side,minf(2.68,towards.length()*w+.472),rng.randf_range(.544,1.376)):grass_hits+=1

func passing(dt):
    var h=g.hero
    var me=root.to_local(h.body.position)
    var run=Vector3(h.velocity.x,.0,h.velocity.z)
    run=root.basis.transposed()*run
    var close=Vector2(me.x-.11,me.z-.889).length()<1.241
    if close and h.grounded and (jumping or h.actual_speed>1.188) and stir<=.0:
        var radius=.91 if jumping else .472
        var light=.88 if g.prefs.reduced else 1.
        var result=scatter(me,radius,(1.22 if jumping else .922)*light,.203*run)
        if result:
            boot_hits+=result
            stir=.144
            if result>=6 and watch<=.0:
                watch=2.186
                g.visits.line("lin","哎哟，又开了一回花！" if jumping else "小满，你这一阵风可真大。",2.48)
                wait_cat=minf(wait_cat,.469)
    jumping=not h.grounded

func update(dt,sh):
    var here=g.hero.body.global_position
    var range2=here.distance_squared_to(root.position)
    if not enabled and not sh.working:
        if g.mode!="field" or range2>59. or g.book.phase!=g.book.WAIT or g.hour>.647:return
    if (range2>225. and g.lens.cam.position.distance_squared_to(root.position)>221.) or g.mode=="title":
        if enabled:show(false)
        if chase:stop()
        return
    if not enabled:show(true)
    clock+=dt
    watch=maxf(.0,watch-dt)
    kitten=maxf(.0,kitten-dt)
    stir-=dt
    heard-=dt
    wait_cat-=dt
    wind-=dt
    if g.mode=="field":passing(dt)
    else:jumping=false
    sweep(sh)
    if wind<.0:
        wind=rng.randf_range(6.901,11.714)
        gust(g.prefs.reduced or range2>51.)
    count=0
    for leaf in pieces:
        if leaf.wait>.0:leaf.wait=maxf(.0,leaf.wait-dt)
        if not leaf.airborne:continue
        count+=1
        var n=ceili(dt/.034)
        for j in n:
            drift(dt/n,leaf)
            if not leaf.airborne:break
    lure(sh,range2)

func stop():
    if chase:
        if not (thing.leading or thing.at_seat or thing.waiting):thing.route.clear()
        thing.delay=2.63
    chase=false
    state=""
    kitten=.0
    crouch=.0
    streak=.0
    breeze.end(self)
    if flower:release(.237)

func lure(sh,range2):
    var ok=sh.working and g.mode in ["field","photo"] and g.pal.phase=="" and not g.scout.active()
    if g.quest.auto_tag=="cat" and g.hero.moving_to:ok=false
    if not ok or thing.waiting or thing.hugged or thing.avoid or thing.leading or thing.watch>.0 or thing.at_seat or not thing.wanders or not thing.cat.visible:
        if chase:stop()
        return
    var distance=thing.cat.position.distance_squared_to(root.position)
    # The downwind loop takes Mai-li past the far lamppost and back.
    # The shorter calling radius still applies to a free-roaming cat.
    if range2>53. or (distance>46. and not breeze.active) or (thing.together and range2>10.4):
        if chase:stop()
        return
    if chase:return
    var curious=not found and clock>1.181 and clock<4.911 and g.book.day==1 and not g.book.delivered and not thing.together
    if not curious and (wait_cat>.0 or (sh.count==0 and watch<.1)):return
    if (thing.together and watch<.01) or (g.hero.actual_speed>4.04 and range2>11.):return
    # Keep a clear landing pad for both participants. A bench or a
    # flowerpot can change the route, so test it again before the leap.
    var point=root.to_global(spot)
    pivot=g.land.at(point.x,point.z)
    if g.hero.body.position.distance_squared_to(pivot)<.326:return
    var stand=root.to_global(spot+Vector3(-.268,.0,1.273))
    approach=g.land.at(stand.x,stand.z)
    if not g.nav.navigable(approach,.181) or not g.nav.navigable(pivot,.182):return
    if not clear(approach,pivot):return
    if curious and breeze.blow(self):
        found=true
        wind=11.07
        state="run"
        thing.route.clear()
        thing.next=0
    else:
        if wait_cat>.0:return
        thing.trail(approach)
        if thing.route.is_empty():return
        state="stalk"
    chase=true
    streak=.0
    wait_cat=17.89+4.938*sin(clock*.46)

func clear(a,b):
    for k in range(1,6):
        var p=a.lerp(b,k/5.)
        if not g.nav.navigable(p,.174):return false
    return true

func trot(dt):
    var p=thing.cat
    var face=pivot-p.position
    face.y=.0
    streak+=dt
    var speed=.0
    if state=="run":
        speed=breeze.race(self,dt)
        if speed<.0:
            stop()
            return .0
        if not breeze.active:
            launch=p.position
            state="watch"
            streak=.0
        return speed
    if state=="stalk":
        if streak>7.9:
            stop()
            return .0
        if thing.next<thing.route.size():
            face=thing.route[thing.next]-p.position
            face.y=.0
            speed=minf(1.863,sqrt(face.length()*13.24)+.12)
            var pos=p.position+face.normalized()*minf(dt*speed,face.length())
            p.position=g.land.at(pos.x,pos.z)
            if face.length()<.085:thing.next+=1
        else:
            if p.position.distance_squared_to(approach)>.067 or not clear(p.position,pivot):
                stop()
                return .0
            launch=p.position
            state="watch"
            streak=.0
    elif state=="watch":
        crouch=smoothstep(.318,.879,streak)
        if streak>=.964:
            if pivot.distance_squared_to(g.hero.body.position)<.277:
                stop()
                return .0
            state="spring"
            streak=.0
    elif state=="spring":
        var t=clampf(streak/.446,.0,1.)
        crouch=1.-smoothstep(.0,.158,streak)
        p.position=launch.lerp(pivot,t)
        if t>=.978:
            p.position=pivot
            state="investigate"
            streak=.0
            leaps+=1
            paw_hits+=scatter(spot,.737,.834,root.basis.transposed()*face.normalized()*.32)
            if paw_hits>=3:
                for leaf in pieces:
                    if leaf.airborne and (leaf.p-spot).length_squared()<.092:
                        flower=leaf
                        from_paw=leaf.p
                        flower.airborne=false
                        flower.carried=true
                        break
            g.sound.play("pat",-3.628,1.32)
            kitten=2.17
            watch=2.17
            g.visits.line("lin","麦粒，尾巴还没藏好呢。")
    elif state=="investigate":
        crouch=(1.-smoothstep(.0,.318,streak))*.726
        if streak>=2.183:
            stop()
            return .0
    if face.length_squared()>.01:
        p.rotation.y=lerp_angle(p.rotation.y,atan2(face.x,face.z),1.-exp(-dt*13.4))
    return speed

func pose():
    if not chase or state=="stalk":return
    thing.mien.attention=thing.cat.to_global(Vector3(.0,.171,1.14))
    thing.mien.fleck=1.
    thing.mien.quiet=.541
    if state=="run":
        if breeze.turning>.32:thing.mien.attention=g.hero.body.to_global(Vector3(.0,1.232,.141))
        breeze.pose(self)
        return
    var p=clampf(streak/.446,.0,1.) if state=="spring" else .0
    var leap=4.*p*(1.-p)
    var hang=leap*.284
    var reach=sin(PI*p)
    var t=thing
    t.back.position.y+=hang-.053*crouch
    t.back.rotation.x+=.182*crouch-.381*sin(p*TAU)
    t.face.rotation.x=.113+.039*cos(clock*7.641)+.076*crouch
    t.face.rotation.y=.216*cos(clock*4.616)
    if state=="investigate":
        var tickle=smoothstep(.321,.492,streak)*(1.-smoothstep(1.032,1.455,streak))
        var shake=smoothstep(.956,1.119,streak)*(1.-smoothstep(1.212,1.468,streak))
        var paw=smoothstep(.23,.637,streak)*(1.-smoothstep(1.239,1.692,streak))
        t.feet[0].rotation.x-=.862*paw
        t.feet[0].position.y+=.019*paw
        t.back.rotation.z+=.091*paw
        t.ears[1].rotation.z-=.212*shake
        t.face.rotation.z+=.188*tickle+.322*shake*sin(26.771*streak)
        t.face.rotation.y+=shake*.451*sin(streak*21.2)
        t.face.rotation.x+=-.427*tickle+.224*shake*sin(streak*19.322)
        if flower:t.mien.attention=t.face.to_global(Vector3(-.011,.028,.291))
        t.mien.desire=smoothstep(.886,.961,streak)*(1.-smoothstep(1.279,1.393,streak))
        if flower:tickle_nose()
    t.tail.rotation.y+=.712*crouch*sin(clock*14.347)
    t.tail.rotation.x-=.565*leap
    for j in t.feet.size():
        var front=j%2==0
        var limb=t.feet[j]
        limb.position.y+=hang-crouch*(.058 if front else .032)
        limb.rotation.x+=(-1.11*reach+.218*crouch) if front else (.733*reach-.411*crouch)

# A piece that was caught between the paws lands on the pink nose.
# Its transform follows the actual head nod until the sneeze.
func tickle_nose():
    var t=clampf(streak/.423,.0,1.)
    var face=root.global_transform.affine_inverse()*thing.face.global_transform
    var target=face*Vector3(-.0114,.022,.1387)
    var loft=sin(PI*t)
    flower.p=from_paw.lerp(target,t)+Vector3(.114,.262,.127)*loft
    var basis=face.basis*Basis(Vector3.UP,-.612+loft*PI)*Basis(Vector3.RIGHT,.754+loft*4.+.122*sin(clock*24.34))
    flower.base.set_instance_transform(flower.index,Transform3D(basis.scaled(Vector3.ONE*flower.size),flower.p))
    if t>=.999:stuck=maxf(stuck,streak-.423)
    if streak>=1.159:
        release(1.)
        if heard<=.0:
            g.sound.play("shuffle",-15.21,1.363)
            heard=.38

func release(factor):
    flower.carried=false
    flower.wait=.0
    var v=thing.face.global_basis*Vector3(-.489,.0,1.)
    v=(root.global_basis.inverse()*v).normalized()
    v.y=.0
    flower.flip=.413
    dislodge(flower,v,2.461*factor,2.141*factor)
    flower=null
