extends RefCounted
## Lin left the spring press under the workbench. Its jaws fit over the
## regular pan, and the maple rolling pin sits in the two brass hooks.
## Everything up to the audible click is reversible.
const Cards=preload("res://systems/mould_book.gd")
const FILE="res://assets/props/biscuit.glb"
const DESIGN=["PieRelief","TwirlRelief","WheatRelief"]
const BASE=.885
const HEIGHT=.318
const STROKE=.199
const CAMERA=Vector3(.0,2.157,.984)
const AIM=Vector3(.0,1.166,-.151)
const WIDTH=36.7
const RETURN=.921
var cards=Cards.new()
var swallow=preload("res://actors/enamel_swallow.gd").new()
var active=false
var scene:Node3D
var plate:Node3D
var springs=[]
var panels=[]
var pattern=[2,2,2,2]
var next_turn=0
var turning=[-1.,-1.,-1.,-1.]
var sign_=1.
var stocks=[]
var origins=[]
var load_order=[]
var phase=""
var age=.0
var turn=.0
var force=.0
var travel=.0
var want=.0
var finger=-1
var motion=""
var start=Vector2.ZERO
var tap=""
var pin_at=Vector3.ZERO
var rolled=.0
var settled=false
var latched=false
var pressed=false
var thump=false
var murmured=false
var position=0.
var seconds=.0

func available(g):
    var b=g.book
    var w=g.craft
    var k=g.galley
    return not active and g.mode=="prep" and g.modal=="" and b.day>1 and not b.archive.is_empty() and b.home and b.ready() and b.phase==b.WAIT and b.tray.is_empty() and w.pointer<0 and not w.placed and not k.handmade.active and k.shaping<=.0

func build(k):
    if is_instance_valid(scene):return
    var kit=k.kit
    kit.read(FILE)
    scene=kit.make("MouldShoes",k.table_spot,Vector3.UP*BASE)
    plate=kit.make("SwallowMould",scene)
    for s in [-1.,1.]:
        for t in [-1.,1.]:
            springs.append(kit.make("LoafSpring",scene,Vector3(.5073*s,.041,.1115*t)))
    for i in 4:
        var ring=Node3D.new()
        plate.add_child(ring)
        ring.position=Vector3(k.SLOTS[i].x,.047,.0)
        panels.append(ring)
    swallow.build(kit,self)

func replace(k,i,kind):
    var ring=panels[i]
    if pattern[i]==kind and ring.get_child_count()>0:return
    for obj in ring.get_children():obj.free()
    k.kit.make(DESIGN[kind],ring)
    pattern[i]=kind

func set_row(g,by=0):
    var k=g.galley
    var rec=cards.next(by)
    swallow.on_page(rec.pieces.size())
    sign_=1. if by>=0 else -1.
    load_order=[]
    var q=0
    var fruit=[]
    for index in [9,4,8,5,7,6]:
        if index>=10-2*rec.x-rec.y:fruit.append(index)
    var fast=by==0 or g.prefs.reduced
    for i in 4:
        var kind=rec.pieces[i] if i<rec.pieces.size() else 2
        turning[i]=-.042*(i if by>=0 else 3-i) if not fast else 1.
        var face=panels[i]
        if fast:
            face.rotation=Vector3.ZERO
            face.position.y=.047
            replace(k,i,kind)
        else:
            # A medallion really has two sides. Both faces turn with
            # the hinge, so the viewer never sees a featureless back.
            var back=k.kit.make(DESIGN[kind],face)
            back.rotation.x=PI
        if kind==2:continue
        var loc=k.SLOTS[i]+Vector3.UP*.909
        var j=rec.pieces.size()-1-i
        load_order.append([3-j,loc,.059*j])
        for n in 2-kind:
            var offset=Vector3((n-.5*(1-kind))*.086,.087,.009)
            load_order.append([fruit[q],loc+offset,.298+.0436*q])
            q+=1
    if by!=0:
        g.sound.play("cog2",-3.2,1.063+.024*(cards.at%5))
        g.hands.controller.feel("reel")
    turn=.429 if not fast else .0

func forward(g,by):
    if not active or phase!="ready" or latched or travel>.006 or cards.recipes.size()<2:return
    if finger!=-1:return
    if turn>.0:
        next_turn=(next_turn+by)%cards.recipes.size()
        return
    set_row(g,by)

func mount(g):
    if not available(g) or not cards.open(g.book):return
    var k=g.galley
    k.rim.finish_entrance(g)
    k.finish_shaping()
    build(k)
    g.craft.tally.reset(g)
    g.craft.last_time=.0
    g.toast_time=.0
    g.hands.reset_press()
    active=true
    next_turn=0
    phase="ready" if g.prefs.reduced else "arrive"
    age=.0
    seconds=.0
    force=.0
    travel=.0
    want=.0
    latched=false
    pressed=false
    thump=false
    murmured=false
    settled=false
    pin_at=k.rolling.pin.position
    rolled=k.rolling.pin.rotation.x
    k.rolling.factor=1.
    position=1. if g.prefs.reduced else .0
    scene.show()
    swallow.reset(g)
    for obj in k.ingredients:
        stocks.append(obj)
        origins.append(obj.transform)
    set_row(g)
    g.lens.staging(k.table_pos+CAMERA,k.table_pos+AIM,WIDTH,.0 if g.prefs.reduced else .614)
    g.sound.play("drawer",-6.2,1.135)
    update_press(g)
    focus(g)

func clear_touch():
    swallow.clear_hand()
    finger=-1
    motion=""
    tap=""
    if not latched:want=.0

func cancel(g):
    if not active:return
    if phase=="leave":return
    clear_touch()
    if pressed or g.prefs.reduced or phase=="arrive":
        leave(g)
        return
    latched=false
    want=.0
    phase="back"
    if travel<=.0:slide_out(g)

func slide_out(g):
    phase="leave"
    age=.0
    want=.0
    travel=.0
    force=.0
    clear_touch()
    g.sound.play("slide",-3.11,1.144)

func restore_stock():
    for i in stocks.size():
        if is_instance_valid(stocks[i]):
            stocks[i].transform=origins[i]
            stocks[i].show()

func leave(g,returning=true):
    if not active:return
    active=false
    phase=""
    clear_touch()
    var k=g.galley
    scene.hide()
    swallow.reset(g)
    if turn>.0:
        next_turn=0
        flip(g,1.)
    k.rolling.pin.position=k.rolling.REST
    k.rolling.pin.rotation=Vector3.ZERO
    k.rolling.spirit=.11
    k.rolling.force=.0
    g.hero.body.at_pin=.11
    if not pressed:restore_stock()
    else:unfold(k,1.)
    stocks.clear()
    origins.clear()
    if not returning:return
    if pressed:
        g.craft.label("照着第 %d 天压好了    今天能卖 %d 枚"%[cards.current().day,g.book.projected()])
        k.rolling.look_time=1.573
    k.prep_camera(g.lens,.0 if g.prefs.reduced else .46)

func commit(g):
    if phase!="ready" or finger>=0 or latched:return
    latched=true
    want=1.
    if g.prefs.reduced:
        press(g)
        leave(g)
func press(g):
    var k=g.galley
    pressed=cards.repeat(g.book)
    if not pressed:
        cancel(g)
        return
    swallow.stamp(g)
    phase="lift"
    age=.0
    stocks.clear()
    origins.clear()
    k.refresh()
    unfold(k,.0)
    g.sound.play("stamp",-2.39,.886)
    g.hands.controller.feel("die")
    if not g.prefs.reduced:
        for i in k.slices.size():
            g.life.impact(k.tray_point(i)+Vector3(.0,-.019,.102),7)
    g.save_game(false)

func unfold(k,t):
    for i in k.slices.size():
        var u=smoothstep(.0,.54,t-.12*i)
        var bounce=.133*sin(PI*smoothstep(.086,.776,t-.069*i))
        k.slices[i].scale=Vector3(.89,lerpf(.139,.69,u)+bounce,.89)

# Keep the raw stock outside the brass guides. Buns travel from
# left to right with the far one first. The fruit moves in reverse.
static func run_in(origin,end,apple,t):
    var side=1. if apple else -1.
    var gate=Vector3(.664*side,1.166,.328)
    var low=Vector3(.349*side,1.058 if apple else 1.033,.281)
    var height=1.38 if apple else 1.317
    if t<.387:
        var a=Vector3(origin.x,height,origin.z+.034)
        var b=Vector3(side*.684,height,.305)
        return origin.bezier_interpolate(a,b,gate,t/.387)
    if t<.617:
        var a=Vector3(side*.572,1.136,.337)
        return gate.bezier_interpolate(a,Vector3(.42*side,1.061,.324),low,(t-.387)/.23)
    var u=(t-.617)/.383
    return low.bezier_interpolate(Vector3(end.x,low.y+.009,.239),end+Vector3(.0,.028,.043),end,u)

static func squash(distance):
    return .143*smoothstep(.0,.763,distance)+.857*smoothstep(.779,.997,distance)

func ingredients():
    for entry in load_order:
        var slot=entry[0]
        var obj=stocks[slot]
        var origin=origins[slot]
        var apple=slot>=4
        var t=smoothstep(.0,.312 if apple else .358,travel-entry[2])
        var end=entry[1]
        var compression=smoothstep(.163,.986,force)
        var amount=Vector3(.51,.526,.525) if apple else Vector3(.941,.738,.891)
        amount=origin.basis.get_scale().lerp(amount,smoothstep(.0,.57,t))
        amount.y*=1.-compression*.762
        obj.position=run_in(origin.origin,end,apple,t)
        # The stalks clear the lip before they cross it. Let the
        # flat edge of the dough touch down first, under the fruit.
        var pitch=-.533*sin(PI*smoothstep(.041,.714,t))
        if apple:
            obj.position.y+=.025*smoothstep(.757,.969,t)*(1.-smoothstep(.687,.869,travel))-.078*compression
            pitch=TAU*smoothstep(.021,.706,t)
        obj.basis=(Basis(Vector3.RIGHT,pitch)*origin.basis.orthonormalized()).scaled_local(amount)
        obj.visible=force<.984

func flip(g,dt):
    if turn<=.0:return
    var row=cards.current().pieces
    var old=turn
    turn=maxf(.0,turn-dt)
    if old>.192 and turn<=.192:g.sound.play("switch",-6.735,1.416)
    for i in 4:
        turning[i]+=dt
        var t=smoothstep(.0,.297,turning[i])
        var face=panels[i]
        face.rotation.x=sign_*t*PI
        face.position.y=.047+.097*sin(PI*t)
        if turn<=.0:
            face.get_child(0).free()
            face.get_child(0).rotation=Vector3.ZERO
            face.rotation=Vector3.ZERO
            pattern[i]=row[i] if row.size()>i else 2
    if turn<=.0 and next_turn!=0:
        var jump=next_turn
        next_turn=0
        set_row(g,jump)

func update_press(g):
    var height=HEIGHT-force*STROKE
    var d=1.-position
    var k=g.galley
    scene.position=Vector3(.0,BASE+.286*smoothstep(.12,.824,d),1.137*d)
    plate.position=Vector3.UP*height
    for bellows in springs:bellows.scale.y=(height-.069)*10.
    var q=k.rolling
    var handle=Vector3(.0,height+BASE+.046,-.413)
    var lift=.0
    var frac=1.
    if phase=="arrive":
        frac=smoothstep(.0,.579,age)
        lift=.063*sin(PI*frac)
    elif phase=="leave":
        var out=smoothstep(.0,.592,age)
        frac=1.-out
        lift=.074*sin(PI*out)
    var home=Vector3(.0,q.REST.y,q.REST.z) if phase=="leave" else pin_at
    q.pin.position=home.lerp(handle,frac)+Vector3.UP*lift
    q.pin.rotation.x=lerpf(.0 if phase=="leave" else rolled,.213,frac)
    q.force=force
    q.spirit=.127+force*.328
    g.hero.body.at_pin=q.spirit

func focus(g):
    var k=g.galley
    var r=k.rolling
    var body=g.hero.body
    g.hero.focus=k.table_pos+Vector3(.163*cos(seconds*2.18),1.206-.155*force,.1)
    for s in [-1.,1.]:
        var hand=r.Arm.RIGHT if s>0. else r.Arm.LEFT
        var palm=Basis(Vector3.RIGHT,.036)*Basis(Vector3.UP,.067*s)*hand
        var pad=Vector3(-.022*s,-.051,.009)
        var touch=r.pin.to_global(Vector3(.251*s,.0,.0))+Vector3.UP*.013
        r.Arm.grasp(body,s,body.to_local(touch),pad,palm,Vector3(s,.21,-.467),1.,1.024)
        body.fingers(s,"L" if s>0. else "R",.817+.093*force,.012)

func step(g,dt):
    if not active:return
    seconds+=dt
    age+=dt
    var k=g.galley
    if g.prefs.reduced:
        if pressed or phase in ["back","leave"]:
            leave(g)
            return
        phase="ready"
        position=1.
        if turn>0.:flip(g,1.)
        if latched:
            press(g)
            leave(g)
            return
    flip(g,dt)
    match phase:
        "arrive":
            position=smoothstep(.0,.468,age)
            if age>=.629:
                phase="ready"
                age=.0
                g.sound.play("latch",-5.8,.928)
        "ready","back":
            var target=.0 if motion=="turn" else minf(want,1. if latched else .877)
            if turn<=.0:travel=move_toward(travel,target,dt*(1.19 if target>travel else 1.87))
            if not murmured and travel>.078:
                murmured=true
                g.sound.play("fluff",-4.91,.971)
            if not thump and travel>.441:
                thump=true
                g.sound.play("plump",-5.3,1.141)
            if travel<.017:
                murmured=false
                thump=false
            force=squash(travel)
            if g.prefs.reduced:force=.0
            else:ingredients()
            if phase=="back" and travel<=.0:slide_out(g)
            elif latched and travel>=1.:press(g)
        "lift":
            force=1.-smoothstep(.112,.482,age)
            unfold(k,1.-force)
            if not settled and age>.239:
                g.sound.play("cog1",-6.71,1.212)
                settled=true
            if age>.552:slide_out(g)
        "leave":
            position=1.-smoothstep(.181,.778,age)
            if age>=RETURN:
                leave(g)
                return
    update_press(g)
    focus(g)
    swallow.tick(g,self,dt)

func point(g,at):
    return g.lens.cam.unproject_position(plate.to_global(at))

func hit(g,p):
    # The knobs move with the plate. Use the same camera for the handle
    # and for screen taps, also while the player changes window size.
    for s in [-1.,1.]:
        var knob=point(g,Vector3(.507*s,.095,.0))
        var rim=point(g,Vector3(.433*s,.095,.0))
        if p.distance_to(knob)<maxf(45.,knob.distance_to(rim)):return "mould_prev" if s<.0 else "mould_next"
    if turn<=.0 and swallow.hit(self,g,p):return "mould_pin"
    var middle=point(g,Vector3(.0,.056,.0))
    var right=point(g,Vector3(.487,.056,.0))
    var upper=point(g,Vector3(.0,.067,-.484))
    var edge=point(g,Vector3(.0,-.016,.197))
    var f=absf(p.x-middle.x)/maxf(.01,absf(right.x-middle.x))
    var shoulder=point(g,Vector3(.0,.073,-.155))
    if f<=1. and p.y<=edge.y and p.y>=minf(upper.y if f<.674 else shoulder.y,shoulder.y):return "mould_go"
    return ""

func down(g,id,p):
    if phase!="ready" or finger!=-1 or latched:return false
    finger=id
    start=p
    motion=""
    tap=hit(g,p)
    return true

func drag(g,p):
    if finger<0 or not active:return
    var size=g.get_viewport().get_visible_rect().size
    var v=p-start
    var unit=maxf(302.,minf(size.y,size.x*9./16.))
    if motion=="" and v.length()>.014*unit:
        motion="bird" if tap=="mould_pin" else "turn" if absf(v.x)>absf(v.y)*1.12 else "stamp"
    if motion=="bird":
        swallow.hold(self,g,p)
    elif motion=="stamp":
        want=clampf(.988*v.y/(.196*unit),.0,1.)
    elif motion=="turn":
        want=clampf(v.x/(.203*unit),-1.,1.) if cards.recipes.size()>1 else .0

func up(g,p,cancelled):
    if not cancelled:drag(g,p)
    var take=tap
    var goal=want
    var path=motion
    if path=="bird" and not cancelled and g.mode=="prep" and g.modal=="":
        var target=swallow.aiming
        if target!=-1 or swallow.hit(self,g,p):swallow.choose(self,g,target)
    clear_touch()
    if cancelled or phase!="ready" or g.mode!="prep" or g.modal!="" or path=="bird":return
    if path=="stamp":
        if goal>.676:commit(g)
    elif path=="turn":
        if absf(goal)>.457:forward(g,-1 if goal>.0 else 1)
    else:command(g,take)

func command(g,action):
    if not active or g.modal!="":return
    match action:
        "mould_go":commit(g)
        "mould_pin":swallow.next(self,g)
        "mould_prev":forward(g,-1)
        "mould_next":forward(g,1)
        "mould_back":cancel(g)

func key(g,code):
    if not active:return
    match code:
        KEY_F:swallow.next(self,g)
        KEY_LEFT,KEY_A:forward(g,-1)
        KEY_RIGHT,KEY_D:forward(g,1)
        KEY_BACKSPACE,KEY_Q,KEY_X:cancel(g)
        KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_E,KEY_DOWN:commit(g)

func pad(g,button):
    match button:
        JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_LEFT_SHOULDER:forward(g,-1)
        JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_RIGHT_SHOULDER:forward(g,1)
        JOY_BUTTON_X:swallow.next(self,g)
        JOY_BUTTON_B:cancel(g)
        JOY_BUTTON_A,JOY_BUTTON_DPAD_DOWN:commit(g)
