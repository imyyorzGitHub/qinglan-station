extends RefCounted
## All four awnings use the original mechanism and the sign keeps the
## original brush lettering. A fitting is reversible until the player
## takes it home. Matching three different unlocked pieces is free.
const Fabric=preload("res://assets/props/festoons.glb")
const N=preload("res://systems/nectar.gd")
const BOARD=Vector3(2.59,3.14,3.764)
const TINT=["ed5536","fc99a3","3296b3","ffb526","3b477e"]
const STRIPES=["fff1ca","ffe9c4","ffefd0","ffdf6b","8078ae"]
const TABS=["整套","篷布","招牌","挂饰"]
const LOOKS=["沿街","近看","屋顶"]
var g
var b
var k
var building
var roller
var backdrop
var hooks=[]
var versions={}
var sample_style=[0,0,0]
var category=0
var view=0
var inside=false
var original
var work=[]
var from_yard=false
var lift=.0
var shake=.0
var bearing=.0
var angle=.0
var height=.0
var want=.0
var age=.0
var warned=.0
var credit=.0
var spin_id=-1
func setup(game):
    g=game
    b=g.book
    k=g.town.kit
    k.read(Fabric)
    building=g.town.bakery
    roller=g.town.awning
    original=roller.get_node("Cloth")
    backdrop=building.to_global(BOARD)
    restore()
func committed():
    return [b.canvas,b.fascia,b.charm]
func restore():
    if inside:inside=false
    shake=.0
    lift=.0
    credit=.0
    warned=.0
    apply(committed())
func show_piece(part,idx):
    if idx==0:return []
    var name=["Blind","Fascia","Chime"][part]+str(idx)
    if not versions.has(name):
        match part:
            0:versions[name]=[k.make(name,roller)]
            1:versions[name]=[k.make(name,building,BOARD)]
            2:versions[name]=[k.make(name,building),k.make(name,building)]
    for model in versions[name]:model.show()
    return versions[name]
func apply(looks):
    for group in versions.values():
        for item in group:item.hide()
    original.visible=looks[0]==0
    show_piece(0,looks[0])
    show_piece(1,looks[1])
    hooks=show_piece(2,looks[2])
    sample_style=looks.duplicate()
    materialize()
func open():
    if not b.home or inside or g.mode not in ["garden","field"]:return
    from_yard=g.mode=="garden"
    if from_yard:g.yard.leave()
    g.hero.hold_still(.19)
    if g.hero.body.position.distance_to(backdrop)<7.:g.hero.focus=backdrop
    inside=true
    category=0
    view=0
    age=.0
    warned=.0
    bearing=.0
    angle=.0
    height=.0
    want=.0
    spin_id=-1
    work=committed()
    apply(work)
    g.state("facade")
    g.gain_time=.0
    g.banner_time=.0
    g.toast_time=.0
    camera(.293 if g.prefs.reduced else .662)
    g.sound.play("letter",-3.61,1.071)
func required():
    return N.COST[maxi(work[0],maxi(work[1],work[2]))]
func current():
    if category>0:return work[category-1]
    return work[0] if work[0]==work[1] and work[1]==work[2] else -1
func select_part(which):
    if not inside:return
    category=posmod(which,TABS.size())
    warned=.0
    g.sound.play("pat",-6.91,1.18)
func switch(index):
    if not inside:return
    var n=posmod(index,N.CANVAS.size())
    if category==0:work=[n,n,n]
    else:work[category-1]=n
    shake=.42
    warned=.0
    apply(work)
    g.sound.play("letter",-6.,1.26-.032*n)
func change(by):
    switch(maxi(0,current())+by)
func adopt():
    if not inside:return
    var did=work!=committed()
    if not N.install(b,work):
        g.sound.play("thud",-6.,1.11)
        warned=4.
        return
    g.save_game(false)
    if did:
        shake=.71
        g.sound.play("chime",-3.,1.31)
        for s in [-1.,1.]:
            g.life.fire(backdrop+Vector3(s*1.21,.091,.36),21,.96,Color(TINT[work[1]]))
    leave(did)
func leave(applied=false):
    if not inside:return
    inside=false
    spin_id=-1
    g.hands.hidden=false
    work=committed()
    apply(work)
    var far=backdrop.distance_to(g.hero.body.position)>8.
    if from_yard:
        g.hero.focus=Vector3.ZERO
        g.state("garden")
        g.yard.enter()
        g.lens.pursuit(.0 if far else .57)
    else:g.field(.132,.63)
    if far:g.fade=.601
    if applied:
        var style=work[0] if work[0]==work[1] and work[1]==work[2] else -1
        g.reward("新店面  ·  "+(N.CANVAS[style] if style>=0 else "小满的搭配"))
    else:g.sound.play("letter",-7.3,.79)
func camera(ease=.0):
    var at=building.to_global([Vector3(2.188,1.93,3.924),Vector3(2.55,2.61,4.151),Vector3(1.393,2.252,3.481)][view])
    var distance=[6.36,4.17,8.02][view]
    var yaw=[.087,-.216,-.441][view]+angle
    var dy=[.42,.648,4.63][view]+height
    var field=[43.51,36.99,44.36][view]
    var p=at+Vector3(distance*sin(yaw),dy,distance*cos(yaw))
    if ease>0.:g.lens.staging(p,at,field,ease)
    else:g.lens.track(p,at,field)
func cycle():
    if not inside:return
    view=(view+1)%LOOKS.size()
    angle=.0
    bearing=.0
    height=.0
    want=.0
    camera(.153 if g.prefs.reduced else .563)
    g.sound.play("pat",-7.3,1.22)
func slide(v):
    bearing=clampf(bearing+v.x*.00431,-.52,.567)
    want=clampf(want+v.y*.0093,-.597,1.79)
func materialize():
    if not is_instance_valid(roller):return
    var show=clampf(g.galley.swing,.108,1.)
    var gather=lerpf(show,1.,lift)
    # A roll remains attached to the wall when the shutters are down.
    # The cord fittings follow its true leading edge as it extends.
    roller.scale.y=maxf(.11,gather)
    roller.scale.z=gather
    if hooks.is_empty():return
    var motion=.144 if g.prefs.reduced else 1.
    for i in 2:
        var s=2.*i-1.
        var bob=g.clock*3.142+1.249*i
        var t=shake/.711
        var q=hooks[i]
        q.position=roller.position+Vector3(s*1.701,-.482*roller.scale.y,1.533*roller.scale.z+.012)
        q.rotation=Vector3(.063*sin(bob),.323*cos(bob*.861+i),.11*sin(bob*.823)+s*.494*t*cos(t*9.1))*motion
        q.scale=Vector3.ONE*(.569+.431*gather)
func tick(dt):
    if inside:
        age+=dt
        warned=maxf(.0,warned-dt)
        var h=g.hands
        if h.joy>=0:
            var v=h.axis(JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)
            slide(v*286.*dt)
        angle=lerpf(angle,bearing,1.-exp(-dt*14.))
        height=lerpf(height,want,1.-exp(-dt*14.))
        camera()
    var in_use=lift>.0
    lift=move_toward(lift,1. if inside else .0,dt*2.37)
    shake=maxf(.0,shake-dt)
    if inside or in_use or not hooks.is_empty():materialize()
    if not inside and credit>0. and g.mode=="field" and g.modal=="":
        credit-=dt
        if credit<=.0:
            g.tell("绣花能换店面啦。",4.321,"在小院里选「装扮店面」，也能去价格牌前看看。")
func glow():
    if sample_style[1]!=4 and sample_style[2]!=4:return
    if g.lens.cam.position.distance_squared_to(backdrop)>402. or g.mode in ["counter","train","loft","station","trunk","shelf"]:return
    if sample_style[1]==4:
        for s in [-1.,1.]:
            for j in 6:
                var t=.107+.1491*j
                var start=Vector3(s*1.69,.49,-.05)
                var end=Vector3(s*.29,1.03,-.46)
                var p=backdrop+start.lerp(end,t)-Vector3.UP*(.228*sin(PI*t)+.103+.1042*(j%2))
                g.life.mote(p,.294+.062*sin(g.clock*2.7+j),Color("ffd576"),.473,1.)
    if sample_style[2]==4:
        for q in hooks:
            g.life.mote(q.to_global(Vector3(.0,-.21,.04)),.477,Color("ffcd61"),.539,1.)
