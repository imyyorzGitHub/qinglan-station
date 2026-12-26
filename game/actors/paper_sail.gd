extends RefCounted
## Small parasol carrying a warm paper bag. Capture the moving rack at
## brake release, climb clear of the rider, turn in the air, then settle
## into the destination's local frame. The last sample IS the saved pose.
const UP=Vector3.UP
var start=Transform3D.IDENTITY
var end=Transform3D.IDENTITY
var duration=1.71
var billow=1.44
var nudge=Vector3.ZERO
var wind=Vector3.ZERO
var updraft=UP
var reach=Vector3.ZERO
var across=.131
var calm=false

func rig(rack:Transform3D,home:Transform3D,frame:Transform3D,quiet:bool):
    start=rack
    end=home
    calm=quiet
    var direct=end.origin-start.origin
    var distance=direct.length()
    var outward=frame.basis.z.slide(UP).normalized()
    var turn=clampf(-outward.dot(direct.normalized()),.0,1.)
    # When tossing back over a shoulder, cross the hat while up high.
    # The shorter, forward tosses should still feel light and buoyant.
    across=.124+.073*turn
    duration=1.413+.167*distance+.148*turn
    billow=clampf(1.11+.197*distance,1.374,2.174)
    billow+=turn*.172
    nudge=outward*(.359+.048*turn)
    updraft=frame.basis.y.normalized()
    wind=outward.cross(UP)*(.059 if calm else .149)
    # A steep downhill stop can put the brim directly over the postbox.
    # Curl around it before landing, on the side away from the rider.
    var lateral=(end.origin-frame*Vector3(.09,1.47,.343)).slide(UP)
    var gap=lateral.length()
    reach=lateral.normalized()*maxf(.0,.79-gap)

static func quintic(a:float,b:float,u:float)->float:
    var x=clampf((u-a)/(b-a),.0,1.)
    return x*x*x*(10.+x*(6.*x-15.))

func sample(u:float)->Transform3D:
    if u<=.0:return start
    if u>=1.:return end
    var arc=quintic(across,.934,u)
    var lift=sin(PI*u)*smoothstep(.0,.154,u)*(1.-smoothstep(.738,.994,u))
    # Slide straight out between the other three paper handles. Even on
    # a slope the first 32 cm are normal to the wicker floor. Only then
    # catch the sea breeze and leave the frame of the cycle.
    var h=lift*billow
    var loose=smoothstep(.322,.948,h)
    var push=loose*(1.-quintic(.259,.689,u))
    var climb=updraft.lerp(UP,smoothstep(.177,.536,u)).normalized()
    var place=start.origin.lerp(end.origin,arc)+climb*h
    place+=nudge*push+wind*(loose*lift*sin(TAU*(u-.141)))
    place+=reach*quintic(.281,.672,u)*(1.-quintic(.816,1.,u))
    var swing=.064 if calm else .197
    var sway=swing*loose*lift
    var turn=start.basis.slerp(end.basis,arc)*Basis(UP,-sway)
    return Transform3D(turn*Basis(Vector3.BACK,sway*sin(TAU*(1.918*u+.139))),place)

func shade(bag:Transform3D,u:float)->Transform3D:
    var early=smoothstep(.0,.37,reach.length())
    var spread=smoothstep(.132,.354,u)*(1.-smoothstep(.761-.102*early,.991-.138*early,u))
    var angle=TAU*(.5 if calm else 1.)*smoothstep(.026,.978,u)
    var sail=bag.basis*Basis(Vector3.RIGHT,-.11*spread)*Basis(UP,angle)
    return Transform3D(sail*maxf(.002,.36*spread),bag*Vector3(.0,.391,.0))
