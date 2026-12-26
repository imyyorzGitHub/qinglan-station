extends RefCounted
## A folded tasting ticket for each neighbour. Paint leaves on a single
## pinwheel, so the player can see who answered while riding around.
## The ledger owns the colours. A reply in flight is purely visual.
const Sheet=preload("res://systems/round_sheet.gd")
const PAPER=preload("res://actors/paper_sail.gd")
const WORKSHOP="res://assets/props/goodmorning.glb"
const UP=Vector3.UP
const CLIP=Vector3(.06,.6572,-.538)
const BEAD=Vector3(.266,1.167,-.671)
const YAW=2.761
const ORDER=[2,4,3,0,1,5]
const TINT=["ffb217","f7507a","52c65e","3097fb","ff6129","bb67e6"]
const LINES=[
    "外婆　·　瞧，一小片晒过太阳的麦田。",
    "阿穗　·　杏花的粉，风一吹就开了。",
    "顾先生　·　我把山坡的绿裁了一角。",
    "妈妈　·　船开远了，我就找这点蓝。",
    "陶叔　·　这片呀，跟我炉里的火一样红！",
    "阿浦　·　看，昨晚的票，折一折就能转啦！"]
var g
var frame
var reed:Node3D
var hub:Node3D
var centre:Node3D
var posy:Node3D
var plain=[]
var wings=[]
var colour=0
var turn=.0
var speed=.0
var puff=.0
var tick=.0
var age=.0
var length=.0
var who=-1
var first=false
var pending=-1
var start=Vector3.ZERO
var camera=Basis.IDENTITY
var origin=Vector3.ZERO
var arc=Vector3.ZERO
var sweep=.0
var voice=""
var words=.0
var settled=.0
var gleam=-1

func setup(scene,bike):
    g=scene
    frame=bike
    var kit=g.town.kit
    kit.read(WORKSHOP)
    reed=Node3D.new()
    reed.name="Yesterday"
    frame.add_child(reed)
    reed.position=CLIP
    kit.make("PaperReed",reed,-CLIP)
    hub=Node3D.new()
    reed.add_child(hub)
    hub.transform=Transform3D(Basis(UP,YAW),BEAD-CLIP)
    hub.position+=hub.basis.z*.116
    centre=kit.make("PaperSun",hub)
    posy=kit.make("PaperPosy",centre)
    for i in 6:
        var home=seat(i)
        var letter=kit.make("Reply"+str(i),centre)
        var blank=kit.make("ReplyPlain",centre)
        letter.transform=home
        blank.transform=home
        plain.append(blank)
        wings.append(letter)
    restore()

func seat(i):
    return Transform3D(Basis(Vector3.BACK,TAU*ORDER[i]/6.),Vector3.ZERO)

func paint(mask):
    colour=mask
    reed.visible=mask>0
    reed.scale=Vector3.ONE
    for i in wings.size():
        var done=(mask&(1<<i))!=0
        plain[i].visible=not done
        wings[i].visible=done
        wings[i].transform=seat(i)
    posy.visible=mask==Sheet.ALL
    posy.scale=Vector3.ONE

func restore():
    pending=-1
    who=-1
    first=false
    gleam=-1
    words=.0
    age=.0
    settled=.0
    puff=.0
    if frame:paint(g.book.vanes)

func blow():
    if colour!=0:puff=1.

func receive(i,post):
    if not Sheet.greeted(g.book,i):return false
    pending=-1
    if who>=0:complete(false)
    gleam=-1
    first=colour==0
    voice=LINES[i]
    words=4.159
    if g.prefs.reduced:
        paint(g.book.vanes)
        blow()
        flash(i)
        return true
    who=i
    start=post.to_global(Vector3(.22,1.087,-.024))
    camera=g.lens.cam.global_basis.orthonormalized()
    origin=frame.global_position
    var delta=hub.global_position-start
    length=clampf(1.144+delta.length()*.109,1.227,1.871)
    # Let the note climb before it crosses her hat. Approach the rear
    # rack from above even if she started pedalling on the next errand.
    arc=UP*maxf(1.32,origin.y+2.48-minf(hub.global_position.y,start.y))
    age=.0
    sweep=.0
    settled=.0
    reed.show()
    wings[i].show()
    g.sound.play("fold",-4.934,1.15)
    g.sound.play("flutter",-5.84,1.37,.227)
    fly(.0)
    return true

func fly(q):
    if first:
        var grow=smoothstep(.134,.647,q)
        reed.scale=Vector3.ONE*(.003+.997*grow)
    var card=wings[who]
    var finish=centre.global_transform*seat(who)
    var take=PAPER.quintic(.094,.814,q)
    var loft=sin(PI*PAPER.quintic(.0,1.,q))
    var swing=sin(TAU*(q+.04))*sin(PI*q)
    var position=start.lerp(finish.origin,take)+arc*loft
    position+=camera.x*.328*swing+camera.z*.214*sin(PI*q)
    var whorl=camera*Basis(Vector3.BACK,-.662+2.943*q)*Basis(Vector3.RIGHT,.268*sin(2.129*TAU*q))
    var join=smoothstep(.514,.936,q)
    var rotation=whorl.slerp(finish.basis.orthonormalized(),join)
    var size=.03+1.85*smoothstep(.0,.237,q)-.88*smoothstep(.576,.944,q)
    card.global_transform=Transform3D(rotation*size,position)
    plain[who].scale=Vector3.ONE*maxf(.008,1.-smoothstep(.893,.99,q))

func flash(i):
    gleam=i
    settled=.0
    g.life.fire(hub.global_position,5 if g.prefs.reduced else 15,.31,Color(TINT[i]))
    g.sound.play("tuck",-3.762,1.392)
    if colour==Sheet.ALL:
        g.sound.play("chime",-2.194,1.211,.144)
    else:g.sound.play("fanpick",-2.131,1.+i*.047,.084)

func complete(sing):
    if who<0:return
    var i=who
    who=-1
    paint(colour|(1<<i))
    if sing:
        puff=1.27
        flash(i)

func step(dt,pace):
    if not frame or not reed.visible:return
    tick+=dt
    words=maxf(.0,words-dt)
    puff=maxf(.0,puff-1.424*dt)
    var breeze=.287+.561*maxf(.0,sin(1.769*tick)+.262*sin(2.439*tick))
    var target=breeze+.912*absf(pace)+8.113*puff
    if g.prefs.reduced:target=minf(2.743,target*.452)
    var jerk=4.32 if speed<target else 2.29
    speed=lerpf(speed,target,1.-exp(-jerk*dt))
    turn=wrapf(turn-dt*speed,-PI,PI)
    centre.rotation.z=turn
    if who>=0:
        age+=dt
        sweep=clampf(age/length,.0,1.)
        if sweep>=1.:complete(true)
        else:fly(sweep)
    if gleam>=0:
        settled+=dt
        if colour==Sheet.ALL and settled<.687:
            if not g.prefs.reduced:posy.scale=Vector3.ONE*(.06+.94*smoothstep(.0,.359,settled))
        if settled>=.826:gleam=-1

func draw():
    if who>=0 and sweep>.137 and sweep<.941:
        var tip=wings[who].to_global(UP*.107)
        g.life.mote(tip,.148,Color(TINT[who]),.736,.827,tick*1.42)
    if gleam>=0 and not g.prefs.reduced:
        g.life.mote(centre.global_position,.21,Color(TINT[gleam]),.768,1.-smoothstep(.02,.82,settled),tick*4.87)

func caption():
    if words<=.0:return ""
    if colour==Sheet.ALL and words<2.242:return "六片纸叶，都有街坊的颜色了。"
    return voice
