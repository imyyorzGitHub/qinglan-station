extends RefCounted
## Two enamel half-suns on a common plane. They meet over the shutters,
## never on the till. Pausing or abandoning a drag leaves no extra coin.
var sun=[]
var holding=false
var joined=-1.
var a:Vector3
var b:Vector3
var peak:Vector3
var from_hand=false
const LIFE=.797

func mount(k,box):
    if not sun.is_empty():return
    for name in ["Sunwest","Suneast"]:
        var piece=k.kit.make(name,box,Vector3.ZERO,.0,1.,10.71)
        piece.hide()
        sun.append(piece)
func clear():
    holding=false
    joined=-1.
    for piece in sun:piece.hide()

func point(t,i):
    return t.tokens[i].face.position+Vector3(-.003,.031,.012)
func pose(i,p,s,r):
    sun[i].show()
    sun[i].position=p
    sun[i].scale=Vector3.ONE*s
    sun[i].rotation=Vector3(.0,r,.0)

func grab(g,t,i,p):
    if g.prefs.reduced:return
    mount(g.galley,t.box)
    joined=-1.
    holding=true
    var cam=g.lens.cam
    var depth=-cam.to_local(t.box.global_position).z-.083
    var target=t.box.to_local(cam.project_position(p,depth))
    pose(0,target,2.47,-.286)
    sun[1].hide()

func merge(g,t,from,to):
    if g.prefs.reduced:return
    mount(g.galley,t.box)
    from_hand=holding
    a=sun[0].position if from_hand else point(t,from)
    b=point(t,to)
    var centre=(point(t,from)+b)*.5
    peak=Vector3(centre.x,.065,-.113)
    holding=false
    joined=.0
    if not from_hand:pose(0,a,1.48,-.11)
    pose(1,b,1.48,.11)

func tick(g,dt):
    if joined<.0:return
    var before=joined
    joined+=dt
    if joined>=LIFE or g.prefs.reduced:
        clear()
        return
    if before<.334 and joined>=.334:g.sound.play("coin",-7.22,1.263)
    var meet=smoothstep(.0,.338,joined)
    var descend=smoothstep(.528,LIFE,joined)
    var scale=(1.48+.657*meet+.29*sin(PI*smoothstep(.334,.522,joined)))*(1.-descend)
    for j in 2:
        var hand=1. if j else -1.
        var start=b if j else a
        var outward=sin(meet*PI)
        var at=start.lerp(peak,meet)+Vector3(.059*hand,.025,-.046)*outward
        at=at.lerp((b+Vector3(.0,.011,.0)),descend)
        var size=scale
        var angle=hand*(.11*(1.-meet)+.575*outward)+.537*descend
        if from_hand and j==0:
            size=lerpf(2.47,size,meet)
            angle=lerpf(-.286,angle,meet)
        pose(j,at,size,angle)
