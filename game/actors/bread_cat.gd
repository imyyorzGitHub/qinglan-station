extends RefCounted
## The hundredth breakfast. On the counter the six bundles are packed
## in ticket order. Changing the route after dawn can't move the cat to
## a different bag. The cash, the signed manifest and the letter flags
## belong to the delivery game; this little toy only listens to them.
const Sheet=preload("res://systems/round_sheet.gd")
const Lane=preload("res://systems/postroad.gd")
const PIVOT=Vector3(.0,.334,.077)
const TACK=Vector3(.0,.246,.064)
const OUT=Vector3(.0,.371,.166)
const NOSE=2
const CHIME=3
const GOAL=100
const KEEPSAKE="milkbread:bell"
var target=-1
var parcel
var face:Node3D
var ears=[]
var eyes=[]
var smiling=[]
var paws=[]
var pin:Node3D
var bell:Node3D
var fold:Node3D
var reach=[.0,.0]
var slant=[.0,.0]
var eyelid=[1.,1.]
var flap=[.0,.0]
var action=-1
var greeting=1
var watching=false
var age=0.
var elapsed=0.
var tick=.0
var turns=0
var quiet=false
var spark=false
var showing=.0
var offset=.0

static func address(b):
    if not b.run_sheet or b.run_sheet[2] or b.bags<GOAL:return -1
    var packed=b.bags-Sheet.total(b)
    if packed>=GOAL:return -1
    for i in 6:
        packed+=Sheet.parcel(b,i)
        if packed>=GOAL:return i
    return -1
func reset():
    target=-1
    parcel=null
    face=null
    ears.clear()
    eyes.clear()
    smiling.clear()
    paws.clear()
    pin=null
    bell=null
    fold=null
    reach=[.0,.0]
    slant=[.0,.0]
    eyelid=[1.,1.]
    flap=[.0,.0]
    action=-1
    greeting=1
    watching=false
    turns=0
    tick=.0
    elapsed=.0
    age=.0
    showing=.0
    offset=.0
func fasten(post):
    var b=post.b
    var dest=address(b)
    if dest<0:return
    var id=post.cycle.numbers.find(dest)
    var bag=post.cycle.bags[id] if id>=0 else post.lots[dest]
    if not is_instance_valid(bag):return
    target=dest
    mount(post.g,bag)
func mount(g,holder):
    parcel=holder
    var kit=g.town.kit
    quiet=g.prefs.reduced
    kit.make("LoafLatch",parcel,TACK)
    fold=kit.make("LoafPleat",parcel,TACK)
    face=kit.make("LoafKit",parcel,PIVOT)
    for i in 2:
        var signum=2.*i-1.
        var hinge=Vector3(signum*.0451,.0321,.0065+i*.0022)
        ears.append(kit.make("LoafAuricle"+("A" if not i else "B"),face,hinge))
        var eye=Vector3(signum*.0277,.0029,.00316)
        eyes.append(kit.make("LoafGaze",face,eye))
        smiling.append(kit.make("LoafJoy",face,eye))
        paws.append(kit.make("LoafPaw",face,Vector3(signum*.054,-.061,.0102)))
    pin=kit.make("LoafTicket",face,Vector3(.0,-.0707,.00831))
    bell=kit.make("LoafChime",face,Vector3(.0,-.0266,.01578),.0,.781)
    pose(.0)
func present(bike):
    if target<0 or not is_instance_valid(parcel) or not bike.ready() or bike.answer or bike.road.waiting:return false
    if bike.parcels.active() or bike.chorus.active or bike.fan.pending>=0 or bike.fan.who>=0 or bike.fan.gleam>=0:return false
    if not bike.b.run_sheet or bike.b.run_sheet[2] or not Sheet.answered(bike.b,target) or bike.parcels.lots[target]!=parcel:return false
    if absf(bike.rolling.speed)>.179 or bike.reachable()>=0 or bike.call_at()>=0:return false
    return bike.road.distance(target)<Lane.ZONE or (bike.parcels.who==target and bike.stopover!=Vector3.INF and bike.where().distance_squared_to(bike.stopover)<.237)
func release(bike):
    if not watching:return
    watching=false
    bike.g.moments.iris.release()
    if bike.g.lens.style=="frame":
        bike.g.lens.pursuit(.0)
        bike.g.fade=.167
func command(bike,what=NOSE):
    if not present(bike):return false
    var g=bike.g
    if watching and age<.428:return true
    quiet=g.prefs.reduced
    bike.tutor=.0
    bike.last_ring=.676
    bike.driver.ring=.95
    bike.driver.grin=1.
    if not watching:
        if g.flag(KEEPSAKE):g.save_game(false)
        bike.shot.release()
        bike.lens_wait=.0
        bike.lane=0
        elapsed=.0
        offset=choose(bike)
        watching=true
        g.lens.staging(eye(),aim(),35.,.0)
        g.fade=.257
        turns=0
        what=-1
        g.sound.play("ding",-6.294,1.149)
    elif what==CHIME:
        g.sound.play("ding",-6.37,1.337)
        g.sound.play("tinkle",-7.64,1.274,.192)
    elif what<NOSE:
        g.sound.play("tuck",-6.32,1.152)
    else:
        g.sound.play("tinkle",-8.54,1.119,.057)
    turns+=1
    action=what
    greeting=what if what in [0,1] else turns%2
    age=.0
    spark=false
    g.sound.play("fold",-6.917 if what<0 else -9.264,1.129,.147 if what<0 else .034)
    g.hands.controller.feel("silk",.515)
    return true

func choose(bike):
    # Each post has a view. Keep well away from the bars, basket and
    # rider when she parks right beside the pegs on the stand.
    var v=bike.vehicle.frame
    var items=[bike.where()+Vector3.UP, v.to_global(Vector3(.0,.976,.721)),
        v.to_global(Vector3(.0,.91,-.46)),v.to_global(Vector3(.0,.947,.273))]
    var best=INF
    var desired=[.71,-.796,1.12,-1.37,-1.581,.867][target]
    var tilt=desired
    for angle in [desired,-.84,.791,-.341,.186,-1.549,1.438,.0]:
        var end=parcel.to_global(OUT+Vector3(.45*sin(angle),.068,.45*cos(angle)))
        var start=parcel.to_global(OUT)
        var cost=absf(angle-desired)
        for point in items:
            var p=Geometry3D.get_closest_point_to_segment(point,start,end)
            cost+=11.74*(1.-smoothstep(.137,.423,p.distance_to(point)))
        if cost<best:
            best=cost
            tilt=angle
    return tilt
func aim():
    var q=.679+.321*smoothstep(.0,.761,elapsed) if not quiet else 1.
    return parcel.to_global(PIVOT.lerp(OUT,q)+Vector3(.0,-.009,.0))
func eye():
    var alpha=1. if quiet else smoothstep(.0,2.716,elapsed)
    var r=.482-.054*alpha
    var a=offset*(.935+.131*alpha)
    return aim()+parcel.global_basis*Vector3(sin(a)*r,.098-alpha*.037,cos(a)*r)

static func spring(t):
    if t<=.0:return .0
    return 1.-exp(-6.93*t)*(cos(15.14*t)+.458*sin(15.14*t))
static func pulse(t,a,b,c,d):
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func pose(dt):
    var time=age if watching else .0
    var k=smoothstep(.046,.927,showing)
    var breathe=.0 if quiet else sin(3.843*tick)
    var rub=action==NOSE
    var ring=action==CHIME
    var paw=action in [0,1]
    var reaction=sin(PI*smoothstep(.057,.847,time))*exp(-1.129*maxf(.0,time-.414))
    var dip=.0 if quiet else k*(.028*breathe+.045*sin(5.662*tick))
    var hop=.0 if quiet else .0062*sin(13.786*elapsed-1.066)*exp(-3.18*maxf(.0,elapsed-.29))*k
    var up=(.0047 if action<0 else -.012 if rub else .0081)*reaction
    var here=PIVOT.lerp(OUT+Vector3(.021*sin(offset),hop+up,.0),k)
    var twist=(1. if greeting else -1.)*reaction
    var turn=offset*(.866+.041*k)*k+.054*breathe*k
    var nod=-.04-.054*k+(.214 if rub else -.069 if paw else .037)*reaction
    var roll=dip+twist*(.117 if rub else .069)
    face.position=here
    face.rotation=Vector3(nod,turn,roll)
    var tongue=face.transform*Vector3(.0,-.047,-.021)
    var delta=tongue-TACK
    var y=delta.normalized()
    var z=Vector3.RIGHT.cross(y).normalized()
    fold.transform=Transform3D(Basis(y.cross(z),y*(delta.length()*10.),z),TACK)
    var sway=pulse(time,.054 if paw else .286,.274 if paw else .534,1.25 if paw else 1.579,1.665 if paw else 2.142)
    var response=1.-exp(-dt*(26.41 if watching else 15.747))
    for i in 2:
        var s=2.*i-1.
        var amount=k
        if watching:
            var late=maxf(.0,elapsed-.223-.124*i)
            var opening=smoothstep(.0,.274,late) if quiet else spring(late)
            var flinch=(.529 if i==greeting else .152)*reaction if turns>1 else .0
            if ring and not quiet:flinch=.6*pow(sin(9.451*time),2)*exp(-1.453*time)
            amount=opening*(1.-flinch)
        flap[i]=lerpf(flap[i],amount,response)
        var flex=0. if quiet else sin(7.14*tick+i)*.052
        # The two leaves lie in different planes and one trails the other.
        var ear=flap[i]
        ears[i].rotation=Vector3(.028+ear*.082,s*(1.-ear)*.047,s*(1.478*(1.-ear)-.049+flex*ear))
        var squint=1.-smoothstep(.309,.446,elapsed)
        if watching:
            if paw and i==greeting:squint=maxf(squint,pulse(time,.154,.287,.716,.88))
            if rub:squint=maxf(squint,pulse(time,.057,.194,.881,1.073))
            if ring:squint=maxf(squint,pulse(time,.078,.189,.474,.646))
            squint=maxf(squint,pulse(time,1.497,1.623,2.137,2.273))
            squint=maxf(squint,pulse(time,4.164,4.236,4.311,4.44))
        else:squint=1.
        eyelid[i]=lerpf(eyelid[i],squint,response)
        var gap=eyelid[i]
        eyes[i].visible=gap<.69
        smiling[i].visible=gap>=.69
        eyes[i].scale.y=maxf(.112,1.-1.249*gap)
        smiling[i].scale.y=.386+.614*smoothstep(.671,.992,gap)
        var raise=(1. if i==greeting else .076)*sway
        if rub:raise=.44*reaction
        if ring:raise=.69*sway
        var swing=.0 if quiet else .339*sin(11.*time)
        reach[i]=lerpf(reach[i],raise,response)
        slant[i]=lerpf(slant[i],raise*(.741+swing) if not rub else -.33*reaction,response)
        paws[i].rotation.z=-s*(.224+slant[i])
        paws[i].position=Vector3(s*(.0478+.0017*reach[i]),-.0547+.0052*reach[i],.0114)
        paws[i].rotation.x=reach[i]*(.742 if paw else .286)
    pin.rotation.z=-dip*.836
    bell.rotation.z=.049*breathe+(.0 if quiet else (.741 if ring else .374)*sin(17.3*time)*exp(-1.881*time))

func step(bike,dt):
    if target<0:return
    if not is_instance_valid(face):
        release(bike)
        reset()
        return
    tick+=dt
    var g=bike.g
    quiet=g.prefs.reduced
    if watching:
        var moving=bike.hands.movement().length_squared()>.019 or bike.hands.looking() or bike.lens_wait>.0 or bike.lane!=0
        if moving or age>9.61 or not present(bike):
            release(bike)
        else:
            elapsed+=dt
            age+=dt
            bike.driver.gaze=face.global_position
            g.lens.track(eye(),aim(),35.)
            g.moments.iris.focus_on(g.lens.cam,face.global_position,.00931 if g.prefs.quality>0 else .0)
            if age>=(.633 if action<0 else .22) and not spark:
                spark=true
                if action==NOSE or action<0:
                    g.sound.play("mew",-4.467,1.04+.038*(turns%3))
                if action<0:g.sound.play("tinkle",-8.193,1.43,.123)
                if action in [0,1]:g.sound.play("tinkle",-7.377,1.147+.23*action)
                g.hands.controller.feel("silk",.229)
    showing=move_toward(showing,1. if watching else .0,dt*(2.14 if watching else 2.83))
    pose(dt)

func tap(what=NOSE):
    if what in [0,1]:return paws[what].to_global(Vector3(.0,.032,.001))
    if what==CHIME:return bell.to_global(Vector3(.0,-.014,.0))
    return face.to_global(Vector3(.0,-.009,.0078))
