extends RefCounted
## One tumbler, always attached to its own service tray or counter.
## The straw tip is also the socket for the drinking gesture.
const STRAW=Vector3(.0537,.247,-.0147)
const LEMON=Vector3(-.0364,.1498,.0398)
const SECOND=Vector3(.036,.15,.039)
var cup
var straw
var top
var extra
var syrup
var jet
var gas=[]
var extra_added=-1.
var age=.0
func setup(kit,parent,busy=true):
    cup=kit.make("Tumbler",parent)
    syrup=kit.make("TonicFill",cup,Vector3.UP*.008)
    top=kit.make("Rind",cup,LEMON)
    straw=kit.make("Bendy",cup)
    extra=kit.make("Rind",cup,SECOND,-.033)
    extra.visible=false
    if busy:
        jet=kit.make("Jet",cup)
        for j in 13:
            var bubble=kit.make("Fizz",cup)
            gas.append(bubble)
    set_full()
func set_full():
    show_liquid(1.,1.)
    if jet:jet.hide()
    for v in gas:v.hide()
func show_liquid(fill,mix):
    syrup.scale=Vector3(.914+.086*fill,maxf(.005,fill),.914+.086*fill)
    syrup.visible=fill>.002
    var r=smoothstep(.16,.861,mix)
    top.visible=r>.004
    top.position=LEMON+Vector3(-.241,.861,.082)*(1.-r)+Vector3.UP*.08*sin(PI*r)
    top.rotation.z=-1.71*(1.-r)
    var s=smoothstep(.0,.61,mix)
    straw.visible=s>.02
    straw.position=Vector3(.0,.642,-.119)*(1.-s)
    straw.rotation.x=.31*(1.-s)
func add_slice():
    if extra_added>=.0:return false
    extra_added=age
    return true
func sparkle(dt,fill,stream):
    age+=dt
    if extra_added>=.0:
        var u=clampf((age-extra_added)/.54,.0,1.)
        extra.visible=true
        extra.position=SECOND+Vector3(.081,.601,.164)*(1.-u)+Vector3.UP*(.066*sin(u*PI))
        extra.rotation=Vector3(.431*(1.-u),-.151,(1.-u)*6.02+.21)
    if jet:
        jet.visible=stream>.01
        var gap=maxf(.026,.254/cup.scale.y-.008-.129*fill)
        jet.position=Vector3(.003,.254/cup.scale.y,.0)
        jet.scale=Vector3(stream,gap*10.,stream)
    for j in gas.size():
        var q=gas[j]
        q.visible=fill>.111
        if not q.visible:continue
        var spin=j*9.136+age*.76
        var t=fposmod(age*(1.13+.181*(j%3))+.1751*j,1.)
        var distance=.042+.011*sin(TAU*t+.818*j)
        q.position=Vector3(distance*cos(spin),.026+fill*.119+(.109*t-.043),distance*sin(spin))
        q.scale=Vector3.ONE*(.437+.369*(j%3))*maxf(.031,sin(PI*t))
func release():
    gas.clear()
    if is_instance_valid(cup):cup.queue_free()
