extends RefCounted
## Follow from the tail, swing beside a wing or turn to a portrait over
## the sea. Store the orbit in the bird's frame so the arc has a radius.
const LABELS=["乘风","并肩","蓝天合影","小镇俯瞰"]
const STOPS=[
    Vector4(PI,.321,1.716,49.75),
    Vector4(1.284,.129,1.345,34.31),
    Vector4(.244,.046,.991,35.39),
    Vector4(PI,1.063,3.371,48.676)]
var g
var bird
var road
var eye=Vector3.ZERO
var aim=Vector3.ZERO
var fov=45.
var index=0
var lens
var scale_factor=1.
var now=STOPS[0]
var to=STOPS[0]
var yaw=.0
var pitch=.0
var bank=.0
var gear=.0
var calm=false
var close=.0

func begin(game,r,b):
    g=game
    lens=g.lens
    bird=b
    road=r
    calm=road.reduced
    index=0
    now=STOPS[index]
    to=now
    yaw=road.heading
    pitch=.0
    bank=.0
    gear=.0
    close=.0
    scale_factor=1.
    track(.0)

func change(which=-1):
    index=posmod(index+1 if which<0 else which,STOPS.size())
    to=STOPS[index]
    if calm:now=to
    close=.0

func orbit(turn):
    to.x=wrapf(to.x+turn.x,-PI,PI)
    to.y=clampf(to.y+turn.y,-.542,1.291)
    close=1.
func zoom(scale1):
    scale_factor=clampf(scale_factor*scale1,.717,1.717)
func track(dt):
    var a=1.-exp(-dt*7.45)
    var s=1.-exp(-dt*4.29)
    var r=road
    yaw=lerp_angle(yaw,r.heading,1.-exp(-dt*10.382))
    pitch=lerpf(pitch,r.pitch,a)
    gear=lerpf(gear,r.rush,s)
    bank=lerpf(bank,r.bank,a)
    var az=lerp_angle(now.x,to.x,1.-exp(-dt*4.98))
    now=now.lerp(to,s)
    now.x=az
    var at=bird.position
    var follow=smoothstep(.118,.946,-cos(az))
    var head=1.-smoothstep(.0,1.2,absf(angle_difference(.0,az)))
    var up=1.-smoothstep(.39,1.17,now.y)
    var curve=follow*up
    var handle=yaw+az
    var w=sin(handle)
    var h=cos(handle)
    var direction=Vector3(w,.0,h)
    var travel=r.straight(r.heading)
    var pivot=at+Vector3.UP*.132
    var length1=now.z*scale_factor*(1.+.114*gear*curve)
    var look=now.y-.471*pitch*curve+.131*head*pitch
    if calm:look=now.y-.163*pitch*curve
    var anchor=travel*(.317*follow+.037*head)
    anchor.y+=.034+.062*curve+.022*gear
    var reach=length1*cos(look)
    var min_y=maxf(.394,r.air.sample(at+direction*reach)-.284)
    var dy=maxf(min_y-pivot.y,length1*sin(look))
    dy=clampf(dy,-length1*.961,length1*.981)
    var radius=sqrt(maxf(.016,length1*length1-dy*dy))
    eye=pivot+direction*radius+Vector3.UP*dy
    eye.y=maxf(eye.y,r.air.sample(eye)-.361)
    aim=pivot+anchor
    fov=now.w+5.896*gear*curve*(.46 if calm else 1.)
    lens.roll=(.0 if calm else -.107)*bank*curve
    lens.cam.near=clampf(.196*length1,.107,.628)
    lens.track(eye,aim,fov)

func enter():
    lens.staging(eye,aim,fov,.0,1.43)

func end():
    lens.roll=.0
    lens.reference_width=16./9.
