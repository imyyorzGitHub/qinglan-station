extends RefCounted
## A short flight with known departure and arrival perches. Separable
## lift and travel curves keep the feet clear of walls at either end.
## end_at can move as the hand reaches out or a post finishes settling.
const REST=.183
const FOLD=.231
var start:Transform3D
var end_at:Transform3D
var bird
var time=.0
var span=.0
var climb=.0
var turn=.0
var long_leg=.0
var grip=.0
var far=.0
var out=.0
var arc=Vector3.ZERO
var a=Quaternion.IDENTITY
var b=Quaternion.IDENTITY
var swing=.0
var sound_start=false
var sound_end=false
var from_air=false
var to_air=false
var done=false
var initial=Vector3.ZERO
var initial_tuck=.0

func begin(who,target:Transform3D,rise=-1.,seconds=.0,aloft=false,launch=false):
    bird=who
    start=bird.transform
    initial=bird.aim
    initial_tuck=bird.tuck
    end_at=target
    from_air=aloft
    to_air=launch
    time=REST if from_air else .0
    var v=(end_at.origin-start.origin)*Vector3(1.,.0,1.)
    far=v.length()
    arc=Vector3.UP.cross(v).normalized()
    swing=clampf(.05+.123*far,.083,2.261)
    long_leg=smoothstep(2.1,17.,far)
    climb=rise if rise>=.0 else minf(.398+.181*far,3.1)+long_leg*7.88
    span=seconds if seconds>.0 else (.321+far*.084+climb*.129+absf(start.origin.y-target.origin.y)*.056)
    span=maxf(span,.363)
    out=span+REST
    sound_start=from_air
    sound_end=to_air
    a=start.basis.get_rotation_quaternion()
    b=end_at.basis.get_rotation_quaternion()
    grip=.0
    done=false

func eased(u):
    var k=1.-u
    # Catching from flight carries speed in. Launching carries speed out.
    if from_air:return u+u*u*k
    if to_air:return u*u*(1.+k)
    return u*u*(3.-2.*u)

func at(u):
    var t=clampf(u,.0,1.)
    var k=eased(t)
    var v=start.origin.lerp(end_at.origin,k)+arc*(swing*sin(PI*k))
    var z=sin(PI*t)
    var push=.086/span
    if not from_air:z*=1.-exp(-t/push)
    if not to_air:z*=1.-exp(-(1.-t)/push)
    # Little hop to a finger, high catenary reversed over the roofs.
    var p=t*(1.-t)
    # A push by the legs then a pair of powerful downstrokes.
    var up=p*(1.-.847*exp(-23.56*p))
    var high=1.-pow(maxf(.0,1.-4.*up),1.624)
    v.y+=climb*lerpf(z,high,long_leg)
    return v

func direction(u):
    var v=at(u+.014)-at(u-.014)
    if v.length_squared()<.000000001:return end_at.basis
    var yaw=atan2(v.x,v.z)
    var pitch=-clampf(atan2(v.y,maxf(.077,Vector2(v.x,v.z).length()))*.481,-.311,.616)
    return Basis.from_euler(Vector3(pitch,yaw,.0))

func arrival():
    return time-out

func move(dt,stage,end:Transform3D,volume=.0,visible=true):
    time+=dt
    end_at=end
    var before=time-REST
    var after=time-out
    var q=clampf(before/span,.0,1.)
    var life=eased(q)
    var wing=1. if from_air else smoothstep(.013,.157,before+.097)
    var opening=1. if from_air else smoothstep(.0,.13,before)
    var catch=1. if to_air else 1.-smoothstep(.0,FOLD,after)
    var flying=opening*catch
    var feel=1. if to_air else 1.-smoothstep(-.091,.017,after)
    var close=1. if to_air else 1.-smoothstep(-minf(.39,span*.53),.0,after)
    var leave=1. if from_air else smoothstep(.023,REST+.116,time)
    var align=1. if to_air else 1.-smoothstep(-minf(.283,span*.513),.0,after)
    var rotating=direction(q).get_rotation_quaternion()
    rotating=a.slerp(rotating,smoothstep(.0,minf(.516,.43*span),before) if from_air else leave)
    if not to_air:rotating=rotating.slerp(end.basis.get_rotation_quaternion(),1.-align)
    else:rotating=rotating.slerp(b,smoothstep(.49,1.,q))
    bird.transform=Transform3D(Basis(rotating),at(q))
    if before<=.0:bird.transform.origin=start.origin
    if after>=.0:bird.transform=end
    grip=1.-feel
    bird.squeeze=grip*.88
    bird.span=wing*catch
    bird.airborne=flying*feel
    bird.effort=lerpf(.78,1.,smoothstep(.118,.23,before))
    if from_air:bird.effort=1.
    var coast=long_leg*smoothstep(.241,.46,q)*(1.-smoothstep(.688,.791,q))
    bird.effort*=1.-coast*.817
    bird.flare=(1.-close)*(1.-smoothstep(-.04,.179,after))
    bird.bank=.528*align*leave*sin(life*PI)*clampf(far/1.361,.0,1.)
    var ready=.0 if from_air else smoothstep(.0,.162,time)*(1.-smoothstep(.119,.236,time))
    var impact=.0 if to_air else smoothstep(-.061,.058,after)*(1.-smoothstep(.063,.332,after))
    bird.tuck=ready+.57*impact+initial_tuck*(1.-leave)
    bird.hz=lerpf(6.201,4.977,smoothstep(.172,.55,before))+.731*(1.-close)
    bird.aim=initial.lerp(Vector3(-.337*bird.bank,.232*close*flying,.0),leave)
    bird.aim.y-=.128*grip
    bird.ruffle=.27*impact
    bird.nod=.12*impact
    bird.sing=.0
    bird.open=.0
    bird.blink=pow(impact,9.)
    if visible:bird.pose(dt)
    if not sound_start and before>-.088:
        if visible and stage:stage.play("wingclap" if span>1.41 else "land",volume,1.082 if span>.89 else 1.194)
        sound_start=true
    if not sound_end and after>-.388:
        if visible and stage and span>1.21:stage.play("land",volume-1.37,.961)
        sound_end=true
    done=after>=(.0 if to_air else .342)
    return done
