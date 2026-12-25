extends RefCounted
## A small shore crab in a replaceable home. Its two pairs of walking
## legs plant independently of its claws. The shell lives on the sand
## beside this rig so another crab can move into it.
const HOUSES=[.699,.919,1.172,1.487]
const BODIES=[.792,1.011,1.286]
const STRIDE=.119
var floor_map
var pivot:Node3D
var head:Node3D
var eyes=[]
var feelers=[]
var claws=[]
var toes=[]
var home:Node3D
var scale=1.
var step=.0
var time=.0
var speed=.0
var last=Vector3.INF
var shy=.0
var interest=.0
var height=.0
var duck=.0
var offset=Vector3.ZERO
var watch=.0
var clap=.0
var lead=.0
var carrying=true

static func flatten(land,p,heading):
    var g=land.floor_y(p.x+.098,p.z)-land.floor_y(p.x-.098,p.z)
    var r=land.floor_y(p.x,p.z+.098)-land.floor_y(p.x,p.z-.098)
    var normal=Vector3(-g,.196,-r).normalized()
    var z=Vector3(sin(heading),0.,cos(heading)).slide(normal).normalized()
    return Basis(normal.cross(z),normal,z)
static func rest(land,node:Node3D,p:Vector3,heading:float):
    var rot=flatten(land,p,heading)
    var k=node.get_meta("size",1.)
    node.transform=Transform3D((rot*Basis.from_euler(Vector3(-.217,.0,.087))).scaled(Vector3.ONE*k),p-rot.y*.0087*k)
static func house(kit,parent,id):
    var node=kit.make("Conch"+str(id),parent)
    node.set_meta("size",HOUSES[id])
    node.set_meta("rank",id)
    return node
func setup(g,town,id:int,number:int):
    var kit=g.town.kit
    floor_map=g.land
    scale=BODIES[id]
    time=3.762*id+.215
    pivot=Node3D.new()
    pivot.name="LittleTenant"+str(id)
    town.add_child(pivot)
    head=kit.make("Hermit",pivot)
    for i in 2:
        var s=1. if i==0 else -1.
        var part="L" if i==0 else "R"
        eyes.append(kit.make("Eyestalk",head,Vector3(s*.0203,.0982,.0897)))
        feelers.append(kit.make("Whisker",head,Vector3(s*.036,.081,.106)))
        var arm=kit.make("Chela"+part,head,Vector3(s*.026,.057,.074),.0,1.036 if i==0 else .756)
        var dactyl=kit.make("Dactyl"+part,arm,Vector3(s*.009,.0093,.076))
        claws.append([arm,dactyl])
        for k in 2:
            var front=k==0
            var start=Vector3(s*.035,.058,.077 if front else .048)
            var foot=Vector3(s*(.136 if front else .123),.0,.118 if front else -.027)
            var pole=Vector3(s*.351,.903,.18 if front else -.249)
            toes.append([kit.make("CrabArm",pivot),kit.make("CrabToe",pivot),s,start,foot,pole])
    home=house(kit,town,number)
func link(s:Node3D):
    home=s
    carrying=true
func point():
    return pivot.position

func shape(dt,location:Vector3,bearing:float,shelter=.0,attention=.0):
    time+=dt
    var basis=flatten(floor_map,location,bearing)
    pivot.transform=Transform3D(basis.scaled(Vector3.ONE*scale),location)
    var u=Vector3.ZERO
    if last.is_finite():u=(location-last)/scale
    if u.length()>.286:u=Vector3.ZERO
    last=location
    var dist=u.length()
    if dt>.0001:
        speed=lerpf(speed,minf(dist/dt,1.074),1.-exp(-dt*16.))
        shy=lerpf(shy,shelter,1.-exp(-dt*(11.34 if shelter>shy else 6.22)))
        interest=lerpf(interest,attention,1.-exp(-dt*7.1))
    else:
        speed=.0
        shy=shelter
        interest=attention
    var v=smoothstep(.014,.34,speed)
    if dist>.00004:offset=(basis.inverse()*u).normalized()
    step=fposmod(step+dist/STRIDE,1.)
    var rhythm=step*TAU
    var bob=.0027*sin(time*3.646)+.0039*v*(1.-cos(2.*rhythm))+.009*interest
    var hide=clampf(shy+duck,.0,1.)
    var shrink=1.-.539*hide
    head.position=Vector3(.00181*sin(time*2.124),(.049*hide+bob+height),lead-.067*hide)
    head.scale=Vector3.ONE*shrink
    head.rotation=Vector3(-.068*interest+.031*sin(time*2.391),watch+.046*sin(time*3.233),.041*sin(time*4.501)+.081*sin(rhythm)*v)
    var wink=pow(maxf(.0,cos(time*1.812)),151.)
    var curious=.5+.5*cos(time*1.672)
    for i in 2:
        var s=1. if i==0 else -1.
        var eye=eyes[i]
        var feeler=feelers[i]
        var tilt=.5+.5*cos(5.622*time+s*.743)
        eye.rotation=Vector3(-.151+.18*tilt-.208*interest+.742*hide,.0,-s*(.083+.104*curious))
        eye.scale.y=1.-.13*tilt-.346*wink-.166*hide
        feeler.rotation=Vector3(-.114+.202*sin(8.41*time+s)-.291*interest+hide,s*(.659+.195*sin(4.931*time+s*.837)),s*.491)
        var arm=claws[i][0]
        arm.rotation=Vector3(-.026-.142*v*s*cos(rhythm)-.103*sin(time*3.927+s)+.684*hide-.31*clap,
            s*(.049+.121*tilt+.021*v-.093*interest-.157*hide),-.217*s-.139*clap*s)
        claws[i][1].rotation.y=-s*(.111+.156*tilt+.278*clap*(.5+.5*cos(time*19.772)))
    for i in 4:
        var leg=toes[i]
        var p=fposmod(step+(.5 if i in [0,3] else .0),1.)
        var down=p<.58
        var r=p/.58 if down else (p-.58)/.42
        var push=(.5-r if down else smoothstep(.0,1.,r)-.5)*STRIDE*.58
        var base=head.transform*leg[3]
        var foot=leg[4]+offset*push*v
        foot.y+=-.002+(.0 if down else .028*sin(PI*r)*v)
        foot.y+=height
        foot.z+=lead*.943
        if hide>.0:
            foot=foot.lerp(Vector3(leg[2]*.039,.056,.032),hide)
        join(leg,base,foot,shrink)
    if carrying:
        var size=home.get_meta("size",1.)
        var swing=.039*sin(time*2.761)+.097*v*sin(rhythm)
        var rear=basis*Basis.from_euler(Vector3(.043*cos(time*2.77)-.031*v,.061*sin(time*1.649),swing))
        var anchor=location+basis*Vector3(.013*size,.0026*size+.008*v+.001*cos(rhythm*2.),-.005)
        home.transform=Transform3D(rear.scaled(Vector3.ONE*size),anchor)
func join(bits,hip,foot,cover):
    var ray=foot-hip
    var a=.0682*cover
    var b=.0954*cover
    var length=clampf(ray.length(),b-a+.00016,a+b-.00017)
    var forward=ray.normalized()
    var t=(a*a+length*length-b*b)/(2.*length)
    var mid=hip+forward*t+bits[5].slide(forward).normalized()*sqrt(maxf(.0,a*a-t*t))
    var first=(mid-hip).normalized()
    var second=(forward*length+hip-mid).normalized()
    var ref=Vector3.RIGHT
    bits[0].transform=Transform3D(Basis.looking_at(first,ref,true).scaled(Vector3.ONE*cover),hip)
    bits[1].transform=Transform3D(Basis.looking_at(second,ref,true).scaled(Vector3.ONE*cover),mid)
