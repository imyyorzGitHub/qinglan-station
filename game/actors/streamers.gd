extends RefCounted
## Secondary animation in the girl's moving frame. Each bend has its own
## natural frequency. Integrate the wind and changing velocity over a
## frame, so an abrupt stop cannot displace the free end a frame early.
class Bend:
    var angle=Vector3.ZERO
    var rate=Vector3.ZERO
    var previous=Vector3.ZERO
    var fresh=true
    func sample(goal:Vector3,dt:float,hz:float,damping:float)->Vector3:
        var w=TAU*hz
        var loss=w*damping
        var wd=w*sqrt(1.-damping*damping)
        var shrink=exp(-loss*dt)
        var c=cos(wd*dt)*shrink
        var s=sin(wd*dt)*shrink/wd
        # The moving equilibrium is a ramp. Its particular solution
        # trails the target by 2*zeta/w times the velocity of that ramp.
        # Only the remaining displacement follows free damped motion.
        var drift=Vector3.ZERO
        if not fresh and dt>.0005:drift=(goal-previous)/dt
        else:previous=goal
        var lag=drift*(2.*damping/w)
        var delta=angle-previous+lag
        var relative=rate-drift
        angle=goal-lag+delta*(c+loss*s)+relative*s
        rate=drift+relative*(c-loss*s)-delta*(w*w*s)
        previous=goal
        fresh=false
        return angle

var prev=Vector3.ZERO
var first=true
var sides=[Bend.new(),Bend.new()]
var wisps=[Bend.new(),Bend.new()]
var tips=[Bend.new(),Bend.new()]
var bands=[Bend.new(),Bend.new()]
var ends=[Bend.new(),Bend.new()]
var nape=Bend.new()
var knot=Bend.new()
var charm=Bend.new()
# The back of the satchel sits at .58 radians to the waist. Swing on
# the flap, then lift away from it. Gravity acts in the bag frame.
const LONG=Vector3(.83646265,.0,-.54802394)
const OUT=Vector3(-.54802394,.0,-.83646265)
var inertia=Vector3.ZERO
var boost=Vector3.ZERO
var last_speed=.0
# A rooftop gust reaches the knot, short curls and loose ends in turn.
var cross_wind=.0

func wind(p,dt:float,head:Vector3,rise:float,land:float,pace:float,run:float,lag:float,sway:float):
    var t=p.clock
    var air=p.airborne
    var walking=pace*(1.-air)
    var damper=1.-exp(-dt*12.)
    var turning=clampf(p.lean,-1.,1.)
    if dt>.0001:
        if not first:
            var change=(head-prev)/dt
            var start=clampf((p.gait_speed-last_speed)/dt,-19.,19.)
            boost=Vector3(clampf(change.x,-5.,5.),clampf(change.y,-5.,5.),start)
            inertia=inertia.lerp(boost,damper)
        prev=head
        last_speed=p.gait_speed
        first=false
    var slide=inertia.y*.107+turning
    var pitch=-inertia.x*.132
    var lift=clampf(-rise/5.,-1.,1.)*air
    var trail=.0127*inertia.z
    var gust=p.wind*(.53*sin(3.2*t+.346)+.34*sin(4.17*t)+.231*cos(6.84*t+.78))
    # The bob swings on a short lever under the rim. Walks give two
    # vertical impulses per cycle, turns produce a small sideways fan.
    var flow=.013+.046*run+.024*pace+.078*air+.073*land+.093*lag*walking+.127*trail+.036*gust+.037*pitch
    var fan_out=cross_wind*(.951+.117*sin(3.14*t))
    flow+=.083*fan_out
    var swish=.078*slide+.042*sway*walking+.052*gust-.081*fan_out
    var q=nape.sample(Vector3(flow,.024*gust-.061*slide+.075*fan_out,swish),dt,4.18,.61)
    p.rot("Bob",q.x,q.y,q.z)
    var straw=p.outfit=="man"
    if p.index.has("Whale"):
        var down=p.bone("Pouch").basis.inverse()*Vector3.DOWN
        var period=.093*gust+.118*sway*walking+.182*lag*run
        var swing=clampf(LONG.dot(down)+period+.084*slide+.37*trail,-.58,.48)
        var away=clampf(OUT.dot(down)+.105*run+.248*air+.096*land+.44*trail,.0,.529)
        var hook=charm.sample(Vector3(swing,away,.096*gust+.163*slide+.091*lag*walking),dt,2.76,.393)
        var outward=clampf(hook.y,.0,.718)
        var hang=Quaternion(-OUT,clampf(hook.x,-.68,.63))*Quaternion(LONG,outward)
        var rocking=Quaternion(Vector3.UP,clampf(hook.z,-.224,.224))
        p.sk.set_bone_pose_rotation(p.index.Whale,hang*rocking)
    var knot_goal=Vector3(.019+.038*gust+.021*lag*walking+.127*run+.093*air,
        -.036*slide+.027*gust+.219*fan_out,.037*sway*walking+.028*gust-.041*fan_out)
    var fixed=knot.sample(knot_goal,dt,3.71,.72)
    p.rot("Bows",fixed.x,fixed.y,fixed.z)
    for i in 2:
        var sign=1. if i==0 else -1.
        var tag="L" if i==0 else "R"
        var flutter=sin(t*(6.677+i*.891)+1.661*sign)+.32*sin(10.17*t+.178*sign)
        var flip=flutter*(.414*p.wind+.411*walking+.624*air)
        var fan=.055+.071*land+.054*air+.036*lag*walking+.028*run+.057*flip
        # Stiffer at the temples. Keep the ends away from the cheeks
        # when she bends down to pet the cat or press dough.
        var downwind=fan_out*(.31 if i==0 else 1.)
        var a=sides[i].sample(Vector3(.27*flow+sign*.042*swish-.038*lag*walking+.054*downwind,
            -.074*slide+.033*flip+.11*downwind,.047*swish+sign*fan-.142*downwind),dt,3.334+sign*.29,.47)
        p.rot("Curl"+tag,a.x,a.y,a.z)
        # The last few centimetres of hair catch air separately. Turn
        # speed moves the tips toward one shoulder or the other, while
        # the locks in front of the ears remain close to the face.
        var split=.063+.087*pace+.192*run+.071*air+.097*land+.321*trail
        var drag=.081*flip+.088*gust+.076*lag*walking-.147*lift
        var flutter_goal=Vector3(split+drag+.061*pitch,
            -.127*slide+.091*flip+.02*sway*walking,sign*(.082*run+.113*flip+.052*air)+.083*slide)
        flutter_goal+=Vector3(.194+.031*flutter,.269+.077*flutter,-.347+.091*flutter)*downwind
        var plume=tips[i].sample(flutter_goal-.021*sides[i].rate,dt,3.37+.228*sign,.486)
        p.rot("Wisp"+tag,clampf(plume.x,-.224,.653),plume.y,plume.z)
        var b=wisps[i].sample(Vector3(-.033-.083*fan-.071*trail-.034*pitch+.028*flip,
            -.026*slide+.046*downwind,.079*swish+sign*(.63*fan+.021*flip)-.108*downwind),dt,4.88+sign*.26,.57)
        p.rot("Temple"+tag,b.x,b.y,b.z)
        var pull=clampf(.067+.123*pace+.263*run+.197*air+.129*lift+.141*land+
            .082*gust+.086*flip+.091*lag*walking+.643*trail,-.037,.719)
        pull+=(.444+.116*sign+.054*flutter)*fan_out
        var sweep=-.177*slide+.187*gust+.046*flip+(.571+.107*flutter+.061*sign)*fan_out
        var roll=sign*(.046+.083*flip+.043*run)+.049*walking*sway-(.397+.093*sign)*fan_out
        var c=bands[i].sample(Vector3(pull*(.84 if straw else 1.),sweep,roll),dt,2.68+.157*sign,.571)
        p.rot("Tail"+tag,c.x,c.y,c.z)
        # Drag on the second section follows the change of direction of
        # the first instead of continuing to orbit after an abrupt stop.
        var goal=Vector3(.57*c.x+.106*flip+.081*lift-.048,
            c.y*.639+.102*flip,sign*(.023+.092*flip)+.032*sway*walking-.191*fan_out)
        var d=ends[i].sample(goal-.021*bands[i].rate,dt,2.87-.182*sign,.482)
        p.rot("Tip"+tag,d.x,d.y,d.z)
