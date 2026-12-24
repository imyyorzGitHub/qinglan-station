extends Node3D
## Feet at the origin. A bent wrist folds the long primary feathers away
## from the ground when the bird is at rest.
var breast:Node3D
var head:Node3D
var tail:Node3D
var toes:Node3D
var wings=[]
var primaries=[]
var age=0.
var cycle=0.
func hatch(kit,parent,size,seed_time):
    name="Cottonseed"
    parent.add_child(self)
    age=seed_time
    scale=Vector3.ONE*size
    breast=kit.make("Cotton",self,Vector3(.0,.096,.0))
    head=kit.make("CottonCap",breast,Vector3(.0,.061,.041))
    tail=kit.make("CottonTail",breast,Vector3(.0,.014,-.068))
    toes=kit.make("CottonToes",self,Vector3(.0,.041,.0))
    for signum in [-1,1]:
        var key="L" if signum>0 else "R"
        var wing=kit.make("Cotton"+key,breast,Vector3(.047*signum,.017,.018))
        wings.append(wing)
        primaries.append(kit.make("Quill"+key,wing,Vector3(.057*signum,.0,.0)))
    pose(.0,.0,.0,.0,.0,.0)
func pose(dt,spread,peck,glide,twist,hop):
    age+=dt
    cycle=fposmod(cycle+dt*TAU*(7.82+1.6*sin(age*.41)),TAU)
    var t=age
    var rest=1.-spread
    var p=peck*rest
    var dance=.0044*sin(4.34*t)+.0021*cos(t*9.2)
    breast.position=Vector3(.0,lerpf(.096+dance-.013*hop,.067,p),.012*p)
    breast.rotation.x=lerpf(.007-.054*spread+.042*sin(t*4.153),.685,p)
    var tilt=sin(t*1.226)+.46*cos(t*4.34)
    var quick=smoothstep(-.38,.38,tilt)-.5
    head.rotation=Vector3(lerpf(-.061+.135*rest*sin(t*2.277),.847,p),
        (twist+rest*.77*quick)*(1.-p),.36*quick*(1.-p))
    tail.rotation.x=.2+(.128*sin(t*5.93)+.36*pow(maxf(.0,sin(t*3.7)),16.))*rest-.29*spread
    tail.rotation.y=.067*rest*sin(t*7.1)
    toes.rotation.x=spread*1.25-.22*hop
    toes.position.y=.041+.023*spread
    var beat=sin(cycle)*(.95-glide*.84)+.153
    var sweep=cos(cycle)*(.5-glide*.4)
    for j in 2:
        var s=-1. if j==0 else 1.
        var wing=wings[j]
        wing.scale=Vector3(.783+.217*spread,.861+.139*spread,1.)
        wing.basis=Basis(Vector3.UP,s*(1.437*rest+(.17+.188*sweep)*spread))*Basis(Vector3.BACK,s*(-.118*rest+beat*spread))*Basis(Vector3.RIGHT,-1.251*rest+.521*spread*sweep)
        var tip=primaries[j]
        var lag=.661*cos(cycle-.73)*(.93-glide*.71)
        tip.basis=Basis(Vector3.BACK,s*(-.133*rest-lag*spread))*Basis(Vector3.UP,s*(.32*rest+.236*spread*(1.+sweep)))
        tip.scale=Vector3(.77+.23*spread,.81+.19*spread,1.)

