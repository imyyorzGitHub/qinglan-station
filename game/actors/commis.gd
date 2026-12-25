extends RefCounted
## Stances on either side of the bread table, and two sets of hands
## underneath the lips of a single tray when it leaves for the ferry.
const Arm=preload("res://actors/cradle.gd")
const SIDE=[-.68,.723,.0]
var g
var tools
var table
var girl
var mate
var mom
var keep=[]
var dt_sum=.0
var coming=0
var start=.0
var hx=.0
var previous=.0
var delta_x=.0
var duration=.0
var time=.0
var step_gap=.0
var errors={}
var moved=false
func begin(game,model):
    g=game
    tools=model
    table=tools.table
    girl=g.hero.body
    hx=.0
    previous=.0
    dt_sum=.0
    time=.0
    duration=.0
    coming=2
    start=.0
    moved=false
    errors.clear()
    g.hero.warp(at(.0,-.747),.0)
    girl.terrain=g.nav
    girl.target=tools.tray.global_position
    girl.pose("",.1)
    girl.tick(.066,.0)
func at(x,z):
    var p=table.to_global(Vector3(x,.0,z))
    return g.land.at(p.x,p.z)
func walk_to(k):
    if k==coming:return
    delta_x=SIDE[k]-hx
    coming=k
    time=.0
    duration=clampf(.12+absf(delta_x)*.453,.273,.784)
    start=hx
func approach():
    return 1. if duration<.001 else clampf(time/duration,.0,1.)
func span(a,b,c,d,t):
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))
func grip(who,s,tag,center,pose,amount,curl=.44):
    if amount<=.001:return
    var suffix="L" if s>.0 else "R"
    var patch=Vector3(-.021*s,-.053,.008)
    var elbow=Vector3(s*.792,-.913,-.433)
    var p=who.to_local(center)-pose*patch
    Arm.solve(who,s,p,pose,elbow,amount)
    who.fingers(s,suffix,.142+amount*curl,.059)
    if amount>.999:
        var error=who.to_global(who.bone("Hand"+suffix)*patch).distance_to(center)
        if error>errors.get(tag,[.0,.0])[0]:errors[tag]=[error,dt_sum]
func preparing(dt,effort,reply=.0):
    dt_sum+=dt
    time+=dt
    var x=approach()
    hx=lerpf(start,SIDE[coming],smoothstep(.0,1.,x))
    var m=sin(x*PI)
    var stride=absf(hx-previous)/maxf(dt,.001)
    previous=hx
    var spot=at(hx,-.739)
    var turn=signf(delta_x)*m*1.316 if duration>.0 else .0
    var grip_time=smoothstep(.546,.979,x)*effort
    girl.position=spot
    girl.rotation=Vector3(.0,turn,.0)
    var station=tools.tray.global_position
    if coming==0:station=tools.knob()
    if coming==1:station=tools.handle()
    girl.tea_lean=grip_time*(.173 if coming==0 else .213)
    girl.tea_reach=grip_time*.054
    girl.target=station
    girl.smile_override=.101+.497*reply
    girl.tick(dt,stride)
    if grip_time>.0 and coming<2:
        var wrist=Basis(Vector3.RIGHT,.211)*Basis(Vector3.UP,-.037)*Arm.LEFT
        grip(girl,1.,"wheel" if not coming else "lid",station,wrist,grip_time,.589)
        var other=tools.root.to_global(Vector3(SIDE[coming]-.191,.026,-.451))
        grip(girl,-1.,"counter",other,Basis(Vector3.RIGHT,.254)*Arm.RIGHT,.953*grip_time,.13)
        var joint=girl.bone("HandL")
        var pad=joint*Vector3(-.021,-.053,.008)
        if grip_time>.995:step_gap=maxf(step_gap,pad.distance_to(girl.to_local(station)))
func present():
    mate=g.crowd.people.lan
    mom=mate.actor
    keep=[mom.transform,mom.target,mom.visible,mate.strolling,mom.terrain,mom.paused,mom.talk]
    mom.visible=true
    mom.paused=false
    mate.strolling=true
    mom.pose("",.06)
    mom.talk=false
    mom.terrain=g.nav
    for node in [mom.get_child(0),mom.item_spot]:node.show()
    girl.position=at(.0,-.723)
    girl.rotation=Vector3.ZERO
    mom.position=at(.0,.783)
    mom.rotation=Vector3(.0,PI,.0)
    tools.tray.position=Vector3(.0,.014,-.072)
    moved=true
    g.fade=.419
    var seat=tools.root
    g.lens.staging(seat.to_global(Vector3(2.316,.926,.979)),seat.to_global(Vector3(.0,.382,.0)),38.3,.0)
func handoff(t,dt):
    dt_sum=t
    var lift=smoothstep(.519,1.076,t)
    var give=smoothstep(1.06,2.371,t)
    var take=smoothstep(2.171,2.976,t)
    var wait=smoothstep(2.613,3.611,t)
    var slide=smoothstep(3.33,4.169,t)
    var z=-.072-.04*lift+.227*give+.269*take+.352*slide
    var y=.014+.126*lift+.027*sin(give*PI)+.108*take
    var tray=tools.tray
    tray.position=Vector3(.0,y,z)
    tray.rotation=Vector3(.0,.128*slide,.0)
    var girl_grip=span(.081,.464,1.873,2.42,t)
    var mom_grip=smoothstep(1.257,1.737,t)
    for j in 2:
        var who=girl if not j else mom
        var pressure=girl_grip if not j else mom_grip
        var looking=wait if j else smoothstep(1.882,2.48,t)
        var lean=span(.0,.47,2.081,2.82,t) if not j else span(.976,1.646,2.136,3.047,t)
        var extra=sin(give*PI)
        if not j:
            who.tea_lean=.331*lean+.041*extra
            who.tea_reach=.136*lean
        else:
            who.tea_lean=.316*lean+.084*extra
            who.tea_reach=.125*lean
            who.position=at(.0,.784+.269*slide)
            who.rotation.y=PI+.123*slide
            who.backwards=true
        who.smile_override=looking*.66
        var look=tools.root.to_global(Vector3(.0,.522-.182*j,.71*(1.-2.*j)))
        who.target=tray.global_position.lerp(look,looking)
        who.tick(dt,.643*sin(slide*PI) if j else .0)
        for s in [-1.,1.]:
            var wrist=Basis(Vector3.UP,-.106*s)*(Arm.LEFT if s>.0 else Arm.RIGHT)
            var p=tray.to_global(Vector3(.18*s*(1.-2*j),.013,-.171*(1.-2*j)))
            grip(who,s,"pass"+str(j)+str(s),p,wrist,pressure,.241)
    if not g.prefs.reduced:
        var eye=Vector3(2.316,.926,.979).lerp(Vector3(2.212,.821,-.799),smoothstep(.0,3.97,t))
        var mark=Vector3(.0,.382+take*.027,.0+take*.056+slide*.057)
        g.lens.track(tools.root.to_global(eye),tools.root.to_global(mark),38.3)
func stop():
    if not keep.is_empty():
        mom.transform=keep[0]
        mom.target=keep[1]
        mom.visible=keep[2]
        mate.strolling=keep[3]
        mom.terrain=keep[4]
        mom.paused=keep[5]
        mom.talk=keep[6]
        mom.smile_override=.0
        mom.tea_lean=.0
        mom.tea_reach=.0
        mom.backwards=false
        keep.clear()
    girl.smile_override=.0
    girl.tea_lean=.0
    girl.tea_reach=.0
    girl.target=Vector3.ZERO
    girl.tick(.041,.0)
