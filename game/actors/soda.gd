extends RefCounted
## The shop has two brass rings, two soda taps and a tall and a short
## cup. Both people turn the hatch, step back, raise their glasses and sip.
const Arm=preload("res://actors/cradle.gd")
const Glass=preload("res://actors/tonic.gd")
const PAUSE=4.681
const LIFT=5.33
const CLINK=6.789
const END=11.099
var g
var w
var bench
var crew=[]
var glasses=[]
var origins=[]
var newborn=false
var t=.0
var delay=.0
var active=false
var waiting=false
var served=false
var turns=0
var angle=.0
var last=[]
var errors={}
var distance=.0
var clinked=false
var aim=Vector3.ZERO
var eye=Vector3.ZERO
var focal=.0
var stage=0
var heart=false
func begin(game,visit):
    g=game
    w=g.town.isle
    bench=w.store
    crew=[g.hero.body,g.crowd.where("lan")]
    active=true
    glasses.clear()
    origins.clear()
    errors.clear()
    last.clear()
    waiting=false
    served=false
    heart=false
    delay=.0
    distance=.0
    turns=0
    newborn=visit
    clinked=false
    t=.0 if newborn else 1.783
    g.toast_time=.0
    g.gain_time=.0
    g.banner_time=.0
    g.fade=.383
    for j in 2:
        var s=float(2*j-1)
        var actor=crew[j]
        var size=1.123+.057*j
        var drink=Glass.new()
        drink.setup(g.town.kit,bench)
        glasses.append(drink)
        var base=Transform3D(Basis(Vector3.UP,-s*1.54),Vector3(s*.314,.954,1.459)).scaled_local(Vector3.ONE*size)
        drink.cup.transform=base
        origins.append(base)
        actor.target=Vector3.ZERO
        actor.smile_override=.0
        actor.tea_lean=.0
        actor.tea_reach=.0
        actor.pose("",.1)
        last.append(Vector3.INF)
    set_scene(0,0.)
    if newborn:
        g.voyage.speech("妈妈","咦，这扇小窗怎么变矮了？",2.621)
        g.sound.play("pulley",-5.71,1.03,.46)
    else:g.voyage.speech("妈妈","还是两杯？",1.806)
    update(.001)
func set_scene(n,shift):
    stage=n
    var lens=g.lens
    if n==0:
        eye=Vector3(-.711,1.832,5.918)
        aim=Vector3(.0,1.213,1.853)
        focal=33.368
    if n==1:
        eye=Vector3(.0,1.319,2.769)
        aim=Vector3(.0,1.131,1.42)
        focal=31.61
    if n==2:
        eye=Vector3(-.068,1.637,4.537)
        aim=Vector3(.0,1.112,2.211)
        focal=38.238
    if n==3:
        eye=Vector3(.157,1.487,4.323)
        aim=Vector3(.0,1.214,2.396)
        focal=37.117
    lens.staging(bench.to_global(eye),bench.to_global(aim),focal,shift)
func cue(past):
    if past<1.811 and t>=1.811:
        g.sound.play("catch",-6.,1.07)
        set_scene(1,.647)
    if past<2.147 and t>=2.147:g.sound.play("fizz",1.9,1.153)
    if past<2.79 and t>=2.79:
        g.voyage.speech("小满","是妈妈长高啦。今天换我请你！" if newborn else "两杯，等会儿再给外婆做一杯。",2.104)
    if past<4.066 and t>=4.066:g.sound.play("drop",-3.8,1.213)
    if past<PAUSE and t>=PAUSE and not served:
        t=PAUSE
        waiting=true
        g.voyage.hide_in=.0
    if past<LIFT and t>=LIFT:g.sound.play("ceramic",-6.7,1.196)
    if past<CLINK and t>=CLINK:
        g.sound.play("toast",.67,1.151)
        clinked=true
    if past<7.08 and t>=7.08:set_scene(3,.676)
    if past<7.89 and t>=7.89:g.sound.play("glug",-8.316,1.287)
    if past<8.891 and t>=8.891:
        var line="呀，这一杯也有两片。谁教你的？" if heart else "唔，酸得我一下子又十一岁啦。"
        if not heart and turns>0:line="你的那杯，和我小时候的一模一样。"
        g.voyage.speech("妈妈",line,END-8.933)
func update(dt):
    if not active:return false
    var past=t
    delay=maxf(.0,delay-dt)
    if not waiting:t=minf(END,t+dt)
    cue(past)
    w.lid=smoothstep(.517,1.816,t) if newborn else 1.
    angle=1.457*smoothstep(.0,1.,w.lid)
    w.shutter.rotation.x=-angle
    var taps=smoothstep(1.817,2.32,t)*(1.-smoothstep(3.787,4.166,t))
    for i in 2:
        var side=i*2.-1.
        w.taps[i].rotation.y=-side*PI*.5*(1.-taps)
        actor(i,dt,side)
        glass(i,dt,side)
    if stage>=2:
        var pos=glasses[0].cup.to_global(Vector3(.0,.148,.0))
        var gap=pos.distance_to(glasses[1].cup.to_global(Vector3(.0,.148,.0)))
        if t>CLINK-.122 and t<CLINK+.16:distance=gap if distance==.0 else minf(distance,gap)
    return t>=END
func phase(a,b,c,d):
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))
func grip(actor,name,s,goal,rotation,weight,curl=.499):
    if weight<.001:return
    var label="L" if s>.0 else "R"
    var pole=Vector3(s*.647,-.716,-.547)
    var pad=Vector3(-.021*s,-.053,.011)
    var wrist=actor.to_local(goal)-rotation*pad
    Arm.solve(actor,s,wrist,rotation,pole,weight)
    actor.fingers(s,label,.181+weight*curl,.043)
    if weight>=.999:
        var gap=actor.to_global(actor.bone("Hand"+label)*pad).distance_to(goal)
        var before=errors.get(name,[.0,.0])
        if gap>before[0]:errors[name]=[gap,t]
func actor(j,dt,s):
    var who=crew[j]
    var ring=w.shutter.to_global(Vector3(s*.551,-1.01,.11))
    var r=bench.to_local(ring)
    var retreat=smoothstep(1.203,1.912,t)
    var return_to_window=smoothstep(2.273,5.174,t)
    var x=lerpf(.696,.623+.036*j,return_to_window)
    x=lerpf(x,.457,smoothstep(4.682,5.16,t))
    var foot=r.z+.399+.0285*j
    foot=lerpf(foot,2.806,retreat)
    foot=lerpf(foot,1.893,return_to_window)
    var reach=phase(4.632,5.12,5.451,5.968)
    var back=smoothstep(5.52,6.113,t)
    var turn=smoothstep(5.59,6.449,t)
    var clink=phase(6.103,6.749,6.84,7.474)
    var sip=phase(7.174+.173*j,7.879+.16*j,8.776+.031*j,9.291+.153*j)
    var towards=-s*lerpf(PI,1.089,turn)
    var standing=Vector3(s*(x+back*.066),.0,foot+back*.417)
    var world=bench.to_global(standing)
    world.y=g.land.floor_y(world.x,world.z)
    var pace=.0 if last[j]==Vector3.INF else last[j].distance_to(world)/maxf(.001,dt)
    who.backwards=(t<2.1 or t>5.09)
    who.position=world
    last[j]=world
    who.rotation=Vector3(.0,PI+towards,.0)
    who.tea_lean=.166*reach+.133*clink+.066*sip-.039*phase(.717,1.01,1.216,1.873)
    who.tea_reach=.087*reach+.054*clink
    who.smile_override=.26*reach+.161*clink+.687*smoothstep(8.657,9.227,t)
    var other=Vector3(-s*.534,1.326-j*.128,2.391)
    var drink=origins[j].origin+Vector3.UP*.131
    var mark=r.lerp(drink,smoothstep(1.533,2.339,t))
    mark=mark.lerp(other,turn)
    who.target=bench.to_global(mark)
    who.tick(dt,minf(pace,1.928))
    var take=phase(.0,.419,.977+.073*j,1.311+.052*j)
    if newborn and take>.001:
        var palm=Basis(Vector3.RIGHT,.063-angle)*(Arm.LEFT if s>.0 else Arm.RIGHT)
        grip(who,"brass"+str(j),s,ring,palm,take,.631)
func glass(j,dt,s):
    var who=crew[j]
    var tonic=glasses[j]
    var cup=tonic.cup
    var mix=clampf((t-3.83)/.857,.0,1.)
    var stream=phase(2.32,2.463,3.63,3.778)
    var poured=smoothstep(2.347,3.776,t)
    var rest=origins[j]
    var size=rest.basis.get_scale().x
    var rise=smoothstep(LIFT,5.922,t)
    var turn=smoothstep(5.59,6.449,t)
    var cheers=phase(6.103,6.749,6.84,7.474)
    var sip=phase(7.174+.173*j,7.879+.16*j,8.776+.031*j,9.291+.153*j)
    var round2=smoothstep(7.665,8.873,t)
    var held=Transform3D(who.basis.orthonormalized(),who.position)
    var angle_y=-s*lerpf(PI,1.089,turn)
    var twist=Basis(Vector3.UP,lerp_angle(.143*s,angle_y+1.547,smoothstep(5.281,5.986,t)))
    var basis=twist*Basis(Vector3.BACK,-.192*sip)
    var a=rest.origin
    var carry=bench.to_local(held*Vector3(s*.134,.876+.143*j,.329))
    carry.y+=.077*sin(PI*rise)
    var p=a.lerp(carry,rise)
    var bumped=Vector3(s*.0659,1.061-.008434*j,2.481)
    p=p.lerp(bumped,cheers)
    var lip=bench.to_local(who.to_global(who.bone("Lip").origin))
    var tip=lip-basis*Glass.STRAW*size
    p=p.lerp(tip,sip)
    cup.transform=Transform3D(basis,p).scaled_local(Vector3.ONE*size)
    tonic.show_liquid(poured-.426*round2,mix)
    tonic.sparkle(dt,poured-.426*round2,stream)
    var hand=smoothstep(4.721,5.229,t)
    var contact=cup.global_position+held.basis*Vector3(.049*s,.092,-.032)
    var rotation=Basis(Vector3.UP,-.313*s)*Basis(Vector3.RIGHT,-.09)*(Arm.LEFT if s>.0 else Arm.RIGHT)
    grip(who,"glass"+str(j),s,contact,rotation,hand,.362)
    if sip>.0:
        var below=cup.global_position+held.basis*Vector3(-.032*s,.037,-.01)
        var other=Basis(Vector3.UP,.394*s)*(Arm.LEFT if s<.0 else Arm.RIGHT)
        grip(who,"cradle"+str(j),-s,below,other,sip,.316)
func selected(j):
    return glasses[j].extra_added>=.0
func tap(j=-1):
    if not waiting or delay>.0:return
    if j<0:j=0 if selected(1) else 1
    if glasses[j].add_slice():
        turns+=1
        delay=.531
        heart=selected(1)
        g.sound.play("drop",-2.,.986+j*.112,.42)
func toast():
    if not waiting or delay>.0:return
    waiting=false
    served=true
    set_scene(2,.553)
func hit(p):
    if not waiting:return
    for j in 2:
        var cam=g.lens.cam
        var q=cam.unproject_position(glasses[j].cup.to_global(Vector3.UP*.087))
        if p.distance_to(q)<181.:tap(j);return
func finish():
    if not active:return
    active=false
    waiting=false
    for tonic in glasses:tonic.release()
    glasses.clear()
    for j in 2:
        w.taps[j].rotation.y=-(j*2.-1.)*PI*.5
    w.lid=1.
    w.shutter.rotation.x=-1.457
    for actor in crew:
        actor.tea_reach=.0
        actor.tea_lean=.0
        actor.smile_override=.0
        actor.backwards=false
        actor.target=Vector3.ZERO
