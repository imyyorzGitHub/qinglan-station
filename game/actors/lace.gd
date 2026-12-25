extends RefCounted
## Borrow, never consume, up to two real apricots while the player is
## deciding. Only the bakery's single add() commits the recipe. The
## physical gesture advances the same mesh used for the quick recipe.
const BOARD=preload("res://systems/rolling.gd").MAT
const Arm=preload("res://actors/cradle.gd")
const Baker=preload("res://actors/confectioner.gd")
const PIE_IN=.425
const PIE_OUT=.861
const ROLL_IN=.384
const ROLL_OUT=.936
const RAW=Vector3(.0,.072,.007)
const REST=Vector3(.0,.058,.0)
const FACE=Vector3(.137,.788,.644)
const GAZE=Vector3(.0,.059,-.034)
const NEAR=Vector3(.258,.476,.421)
const AIM=Vector3(.0,.081,.0)
var fruits=[]
var lift=[.0,.0]
var aim=[Vector3.ZERO,Vector3.ZERO]
var release=[.0,.0]
var side_of=[]
var using=[false,false]
var chosen=-1
var drag=-1
var grab=Vector2.ZERO
var here=Vector2.ZERO
var held=false
var manual=false
var taking=false
var recipe=-1
var ready=false
var rolled=false
var row=0
var reach=.0
var want=.0
var last=.0
var pause=.0
var onward=false
var pending=false
var tick=.0
var sway=.0
var sound_at=.0
var first_motion=.0
var assist=false
var cuts=Vector2(-1.,-1.)

func clear():
    held=false
    drag=-1
    grab=Vector2.ZERO
    here=Vector2.ZERO
    tick=.0
    onward=false

func clean():
    for r in fruits:
        if is_instance_valid(r[0]):r[0].show()
    fruits.clear()
    side_of.clear()
    using.fill(false)
    lift.fill(.0)
    release.fill(.0)
    clear()
    chosen=-1
    recipe=-1
    manual=false
    taking=false
    rolled=false
    ready=false
    cuts=Vector2(-1.,-1.)
    row=0
    reach=.0
    want=.0
    last=.0
    pause=.0
    sound_at=.0
    first_motion=.0
    sway=.0
    pending=false
    assist=false

func bring(g,m):
    var k=g.galley
    for i in mini(2,g.book.fruit()):
        var fruit=k.ingredients[3+g.book.fruit()-i]
        var home=BOARD+Vector3(.225*(i*2-1),.001,.034)
        var bowl=m.spawn(k,"Plate",-1,home)
        var item=m.spawn(k,"Apricotgold",-1,fruit.position)
        var clay=ShaderMaterial.new()
        clay.shader=preload("res://shaders/celadon.gdshader")
        for mesh in bowl.get_children():
            if mesh is MeshInstance3D:mesh.material_override=clay
        bowl.scale=Vector3.ONE*.507
        item.rotation=Vector3(.161,1.28-i*2.631,-.167)
        fruit.hide()
        fruits.append([fruit,bowl,item,home,fruit.position,clay])

func present(g,m,dt):
    if fruits.is_empty():bring(g,m)
    var bench=g.galley.table_spot
    var cam=g.lens.cam
    for i in fruits.size():
        var r=fruits[i]
        var v=smoothstep(.036+.097*i,.472+.097*i,m.local_time)
        var bowl=r[1]
        var piece=r[2]
        var home:Vector3=r[3]
        var start:Vector3=r[4]
        bowl.position=home+Vector3.RIGHT*(i*2.-1.)*(1.-v)*.496
        var to=home+REST
        var hold=drag==i
        var pair=chosen>=0 and drag>=0 and chosen!=drag
        var side=i*2.-1.
        if i==chosen:
            to=BOARD+RAW
            if pair:to+=Vector3(side*.056,-.004,.0)
        if hold:
            var origin=bench.to_local(cam.project_ray_origin(here))
            var ray=bench.global_basis.inverse()*cam.project_ray_normal(here)
            var hit=origin+ray*((BOARD.y+.108-origin.y)/minf(ray.y,-.0143))
            to=BOARD+Vector3(clampf(hit.x,-.364,.364),.108,clampf(hit.z-BOARD.z,-.091,.16))
            if pair:to.x=side*maxf(.054,to.x*side)
        if v>=1.:
            piece.position=piece.position.lerp(to,1.-exp(-dt*(39. if hold else 17.)))
        else:
            piece.position=start.lerp(to,v)+Vector3.UP*(sin(v*PI)*.158)
        var scale=.717+.137*(1.-v)+(.051 if hold else .0)
        piece.scale=Vector3.ONE*scale
        piece.rotation.y=1.28-i*2.631-(1.-v)*4.72
        piece.rotation.z=-.167+.08*sin(3.2*m.elapsed+i)*(.1+float(hold))
        r[5].set_shader_parameter("plum",piece.global_position)
        m.maple.set_shader_parameter("dish_a" if i==0 else "dish_b",bowl.global_position)
        m.coats[0].set_shader_parameter("fruit_a" if i==0 else "fruit_b",piece.global_position)
        if not g.prefs.reduced:piece.rotation.x=.213+.16*(1.-v)+.48*(piece.position.z-home.z)

func toggle(g):
    manual=not manual
    if not manual:chosen=-1
    g.sound.play("letter",-4.,1.13 if manual else .874)

func take(g,m):
    var places=[]
    for i in fruits.size():
        var f=fruits[i]
        f[0].show()
        f[1].hide()
        f[2].hide()
        places.append(f[2].position)
        side_of.append(side_of.size())
    if chosen==1 and m.kind==1:
        places.reverse()
        side_of.reverse()
    wipe(m)
    fruits.clear()
    taking=manual
    recipe=m.kind
    pending=g.hands.pad_confirm or g.hands.key(KEY_SPACE)
    return places

func center(g):
    return g.lens.cam.unproject_position(g.galley.table_spot.to_global(BOARD+RAW))
func handle(g,i):
    return g.lens.cam.unproject_position(fruits[i][2].global_position)
func unit(g):
    # The pastry keeps its projected width when a tablet grows taller.
    var frame=g.get_viewport().get_visible_rect().size
    return maxf(312.,minf(frame.y,frame.x*9./16.))
func prompt_axis():
    if recipe==1:return Vector2(.463,.887)
    return Vector2.UP if row==0 else Vector2.RIGHT
func down(g,m,p):
    clear()
    held=true
    grab=p
    here=p
    if m.state=="pick" and m.local_time>.303:
        var dist=.129*unit(g)
        for i in fruits.size():
            var d=handle(g,i).distance_to(p)
            if d<dist:
                drag=i
                dist=d
        if drag>=0:
            release[drag]=.31
            using[drag]=true
            g.sound.play("pat",-8.,1.21)
    elif m.state=="assemble" and not rolled:
        if not taking and m.local_time<m.LEAD+m.BAKE_TIME*(PIE_IN if recipe==0 else ROLL_IN):
            taking=true
            manual=true
        if taking:onward=true

func move(g,m,p):
    if not held:return
    var delta=p-here
    here=p
    if not taking or not ready or rolled:return
    var shift=delta.dot(prompt_axis())/(unit(g)*(.301 if recipe==0 else .288))
    if absf(shift)>.00001:
        onward=true
        want=clampf(want+shift,.0,1.)
        if grab.distance_to(p)>9.:tick=-100.

func drop(g,m,p,cancelled):
    if cancelled or m.state!="pick":return
    var span=unit(g)
    var tap=grab.distance_to(p)<.034*span
    var hit=p.distance_to(center(g))<.19*span
    if drag<0:
        # A light tap on exposed dough also rolls the fruit already there.
        if tap and hit and chosen>=0:m.choose(g,1)
        return
    if not hit and not tap:
        if drag==chosen:chosen=-1
        g.sound.play("pat",-8.,.741)
        return
    manual=true
    if chosen==-1:
        chosen=drag
        g.sound.play("pat",-2.,1.139)
    elif chosen!=drag:
        m.choose(g,0)
    elif tap:
        m.choose(g,1)

func onset(m):
    return m.LEAD+m.BAKE_TIME*(PIE_IN if recipe==0 else ROLL_IN)
func finish(m):
    return m.LEAD+m.BAKE_TIME*(PIE_OUT if recipe==0 else ROLL_OUT)

func progress():
    if recipe==1:return reach
    return .5*(row+reach)

func run(g,m,dt,proposed):
    var low=onset(m)
    var high=finish(m)
    var past=m.local_time
    if not taking or proposed<low:return proposed
    if rolled:
        sway=maxf(.0,sway-dt*5.16)
        return proposed
    var keys=g.hands
    var held_key=keys.key(KEY_SPACE) or keys.pad_confirm
    if not held_key:pending=false
    if not ready:
        ready=true
        last=.0
        want=.0
        reach=.0
        if recipe==0:cuts=Vector2.ZERO
    pause=maxf(.0,pause-dt)
    first_motion+=dt
    sound_at=maxf(.0,sound_at-dt)
    if pause>.0:return past
    if held:tick+=dt
    var forward=keys.movement().dot(prompt_axis())
    if recipe==1:
        var dy=keys.movement().y
        if absf(dy)>.17:forward=dy
    var direct=assist or (held_key and not pending) or (onward and tick>.289)
    var old=reach
    if direct or absf(forward)>.125:
        var speed=1.24 if recipe==0 else .809
        var rate=1. if direct else forward
        want=clampf(want+speed*rate*dt,.0,1.)
    reach=move_toward(reach,want,dt*(1.99 if recipe==0 else 1.53))
    var effort=absf(reach-old)/maxf(.001,dt)
    sway=lerpf(sway,minf(1.,effort),1.-exp(-dt*18.))
    if absf(reach-last)>.112 and sound_at<=.0:
        last=reach
        sound_at=.241
        g.sound.play("brush1" if row==0 else "brush2",-2.17,1.018+.301*reach+.053*row)
    if recipe==0:cuts[row]=reach
    if reach>=1.:
        g.sound.play("knead",-2.71,.951 if recipe==1 else 1.12+.127*row)
        m.dust(g.galley,BOARD+Vector3(.0,.051,.016),1.,.453)
        if row==0 and recipe==0:
            row=1
            reach=.0
            want=.0
            last=.0
            pause=.307
            tick=.0
            onward=false
        else:
            rolled=true
    return lerpf(low,high,progress())

# Follow the rolled edge on the actual diameter of the pie. At the
# corner one hand holds the first row while the other swings around.
func guide(side:float,work:float)->Vector3:
    var u=reach if row==0 else 1.
    var z=lerpf(.087,-.089,clampf(1.36*u-.132,.0,1.))
    var over=Vector3(side*.048,.084-.017*pow(z/.09,2.),z).rotated(Vector3.UP,.49)
    if row==0:return over
    var v=clampf(reach*1.36-.126,.0,1.)
    var x=lerpf(-.094,.094,v)
    # Both hands approach the centre, with the guiding fingers raised
    # until their partners have released the ribbon. Keep the wrists on
    # their own sides of the seam throughout the exchange.
    var active=(smoothstep(.209,.468,v) if side>0. else 1.-smoothstep(.543,.829,v))
    var grip=maxf(.0515,side*x)
    var high=.011*smoothstep(.33,.47,v)*(1.-smoothstep(.539,.657,v))
    var center=Vector3(side*grip,.084-.009*grip/.094+high*side,-.013*side-.005)
    var rest=Vector3(side*.128,.088+.011*side,-.048+.016*side)
    var tip=rest.lerp(center,active).rotated(Vector3.UP,.49)
    var t=1.-smoothstep(.0,.307,pause)
    tip=over.lerp(tip,t)+Vector3.UP*.053*sin(t*PI)
    var place=smoothstep(.811,.897,work)
    return tip.lerp(Vector3(side*.129,.061,-.011),place)

func wipe(m):
    for tag in ["dish_a","dish_b"]:
        m.maple.set_shader_parameter(tag,Vector3.ZERO)
    for tag in ["fruit_a","fruit_b"]:
        m.coats[0].set_shader_parameter(tag,Vector3.ZERO)

# A finger on a fruit is also a cue to Xiaoman. Take the nearer hand off
# its handle, curl the thumb around the outside, and open the fingers as
# the fruit settles. A cancelled pointer releases both the grip and stock.
func carry(k,body,m,dt):
    var bench=k.table_spot
    for i in 2:
        if not using[i]:continue
        var side=i*2.-1.
        var index=side_of.find(i)
        var preparing=m.state=="pick"
        if preparing and drag==i:release[i]=.223
        else:release[i]=maxf(.0,release[i]-dt)
        var wished=1. if release[i]>.055 else .0
        lift[i]=move_toward(lift[i],wished,dt*(7.271 if wished>.0 else 5.71))
        var effect=smoothstep(.0,1.,lift[i])
        if m.state=="assemble":effect*=1.-smoothstep(.049,.292,m.local_time)
        if effect<=.001:
            using[i]=false
            continue
        var point=aim[i]
        if preparing and i<fruits.size():point=fruits[i][2].position
        elif index>=0 and index<m.fruits.size():point=m.fruits[index][0].position
        aim[i]=point
        var near=clampf(point.x*side,-.068,.274)
        var contact=Vector3(side*near,maxf(BOARD.y+.062,point.y),minf(BOARD.z+.095,point.z))
        var bump=sin(effect*PI)
        contact+=Vector3(side*.037,.032+.057*bump,-.019-.026*bump)
        var pad=Vector3(-.014*side,-.057,.006)
        var palm=Basis(Vector3.UP,-.294*side)*Basis(Vector3.BACK,-side*.938)*(Arm.RIGHT if i==1 else Arm.LEFT)
        Baker.fold(body,side,palm,pad,body.to_local(bench.to_global(contact)),effect,.238)
        body.fingers(side,"L" if i==1 else "R",lerpf(.84,.496-.218*bump,effect),.043)
