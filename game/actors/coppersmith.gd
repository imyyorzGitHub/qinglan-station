extends RefCounted
## The same tools run in the background and in the customer's close-up.
## Heights below are measured from the damp timber of the quay. The shaft
## has its own pivot. The flat of the peen comes to rest on the shoulder,
## leaving a recess on the stake for the little enamel flower.
const Arm=preload("res://actors/cradle.gd")
const AXIS=1.86
const REST=Vector3(-.359,.950,.604)
const CENTRE=Vector3(-.105,1.001,.526)
const GRASP=Vector3(.0,.0727,-.224)
const HANDLE=Vector3(.1692,.0,-.1398)
const SCHEDULE=[.707,1.159,1.947]
const WORK=[.758,1.259,2.047,3.511,3.907,4.47,5.31]
const PERIOD=8.721
var g
var shop:Vector3
var root:Node3D
var mallet:Node3D
var jaw:Node3D
var lid:Node3D
var flower:Node3D
var stem:Node3D
var rivet:Node3D
var buoy:Node3D
var hook=[]
var coins=[]
var shells=[]
var working=false
var close=false
var prior:Transform3D
var apart:Transform3D
var safe:Vector3
var finger_miss=.0
var offered=0
var child_count=0
var extended=.0
var place=.0
var age=.0
var count=0
var last_hit=-2.
var ring=0
var lift=.0
var point=Vector3.ZERO
var current_gap=.0
var gaps=Vector2.ZERO
var max_gap=.0
var samples=0
var impact=false
var bite=.0

func build(scene):
    g=scene
    var town=g.town
    var spot=g.Crowd.WALKS.tao[0]
    shop=g.land.at(spot.x,spot.y)
    var rail=shop+Vector3(.0,.0,.576).rotated(Vector3.UP,AXIS)
    town.block(rail.x,rail.z,.55,.248,.984,AXIS)
    var mast=shop+Vector3(-.49,.0,.76).rotated(Vector3.UP,AXIS)
    town.post(mast.x,mast.z,.055,1.98)
    var kit=town.kit
    kit.read(preload("res://assets/props/planish.glb"))
    root=kit.make("Tinbench",town,shop,AXIS,1.,32.)
    buoy=kit.make("Handbell",root,Vector3(-.26,1.735,.76),.0,1.,22.)
    for i in 2:
        var shell=kit.make("Shell",buoy,Vector3(.08*(1.-2.*i),-.386,.0),.0,.401,16.)
        shell.rotation.x=PI*.5
        shell.hide()
        hook.append(shell)
    mallet=kit.make("Peen",root,REST,.0,1.,17.)
    jaw=kit.make("Flatjaw",root,CENTRE+Vector3.RIGHT*.089,.0,1.,18.)
    lid=kit.make("Portlid",root,CENTRE,.0,1.,16.)
    flower=kit.make("Blossom",root,CENTRE+Vector3.FORWARD*.03)
    flower.rotation.x=-PI*.5
    stem=kit.make("Bail",root,CENTRE)
    rivet=kit.make("Keeper",root,CENTRE+Vector3(-.074,.031,.0))
    for i in 10:
        var coin=kit.make("Coin",root,Vector3.ZERO,.0,.255)
        coin.rotation.x=-PI*.5
        coin.hide()
        coins.append(coin)
    for i in 2:
        var clay=kit.make("Shell",root,Vector3.ZERO,.0,.228)
        clay.hide()
        shells.append(clay)
    kit.miniature("SmallBench",root,9.721,32.)
    set_job(false)
    pose(.0)

func set_job(urgent):
    lid.visible=not urgent
    flower.visible=urgent
    stem.visible=urgent
    rivet.visible=urgent
    if not urgent:
        for item in coins: item.hide()
        for item in shells: item.hide()
    for i in 2: hook[i].visible=i<maxi(g.book.trades,offered)

func reset():
    finish()
    offered=0
    set_job(false)
    var p=g.crowd.people.tao
    if p.visiting or p.strolling or p.line>=0:return
    if not (g.book.rang and not g.book.home):
        p.actor.position=shop
        p.face=AXIS
        p.actor.rotation.y=AXIS
        p.actor.target=Vector3.ZERO
        p.path.clear()
        p.cursor=0
        p.speed=.0
func return_to_work():
    offered=0
    set_job(false)
    var p=g.crowd.people.tao
    if p.visiting or p.strolling or p.line>=0:return
    p.face=AXIS
    p.travel(g.land,g.nav,g.Crowd.WALKS.tao[0],1.22)
    p.greeting=1.86
func rest(v):
    if not working: return
    working=false
    extended=.0
    v.tea_lean=.0
    v.tea_reach=.0
    mallet.transform=Transform3D(Basis.IDENTITY,REST)
    jaw.transform=Transform3D(Basis.IDENTITY,CENTRE+Vector3.RIGHT*.089)
    place=.0
    lift=.0
    impact=false
func begin():
    var v=g.crowd.where("tao")
    prior=v.transform
    v.desired_load=false
    v.hold=.0
    v.pose("",.07)
    if is_instance_valid(v.carry): v.carry.hide()
    v.rotation.y=AXIS
    v.position=shop
    apart=g.hero.body.transform
    safe=g.hero.safe
    g.hero.warp(root.to_global(Vector3(.654,.0,-.023)))
    g.hero.focus=root.to_global(CENTRE)
    g.hero.turn_to(root.to_global(Vector3(.027,.0,.663)),.0,true)
    g.hero.body.head_x=.327
    g.hero.body.head_y=.0
    g.hero.body.hold=.0
    g.hero.body.pose("",.056)
    g.hero.body.mood="consider"
    finger_miss=.0
    child_count=0
    working=true
    extended=1.
    place=1.
    close=true
    age=.0
    count=0
    last_hit=-3.
    samples=0
    max_gap=.0
    set_job(true)
    payment(.0)
    pose(.0)
    g.sound.play("paid",-11.,.916)
func finish():
    if not close: return
    var v=g.crowd.where("tao")
    close=false
    offered=clampi(g.book.short_by(),0,2)
    rest(v)
    v.smile_override=.0
    set_job(false)
    v.transform=prior
    if is_instance_valid(v.carry):
        v.carry.show()
        v.desired_load=true
        v.hold=1.
    v.head_x=.168
    v.head_y=.0
    v.target=g.crowd.eye("man")
    g.hero.warp(apart.origin,apart.basis.get_euler().y)
    g.hero.safe=safe
    g.hero.body.tea_lean=.0
    g.hero.body.tea_reach=.0
    g.hero.body.smile_override=.0
    g.hero.body.cheek=.0
    g.hero.body.hat_angle=.0
    g.hero.body.mood="calm"
    g.hero.focus=g.crowd.eye("tao")+g.film.facing*.41
    g.hero.turn_to(v.position+g.film.facing*.236,.0,true)
    v.tick(.0,.0)
func payment(dt):
    # Do not spend the currency here. Payment is applied once, on exit
    # from the conversation, even if a player immediately skips the shot.
    var shortage=clampi(g.book.short_by(),0,2)
    for i in 10:
        var ceramic=i>=10-shortage
        var piece=shells[9-i] if ceramic else coins[i]
        var land=.13+.0493*i
        var t=clampf((age-land+.253)/.253,.0,1.)
        piece.visible=t>.003
        if not piece.visible:continue
        if t>=1. and age-dt>land and dt>0. and not ceramic:continue
        var point_x=(i%5-2)*.0626
        var low=1. if i>4 else -1.
        var p=Vector3(.2638+point_x,.8471,.6793+low*.0317)
        if ceramic: p.y-=.0017
        piece.position=p+Vector3(.119,.276,-.113)*(1.-t)+Vector3.UP*sin(t*PI)*.153
        var base=Basis(Vector3.UP,.371*sin(i*2.43)+1.86*(1.-t))
        if ceramic:base=base*Basis(Vector3.RIGHT,.314*(1.-t))
        else:base=base*Basis(Vector3.RIGHT,-PI*.5-TAU*(1.-t))
        piece.basis=base.scaled(Vector3.ONE*(.228 if ceramic else .255))
        if ceramic and age>2.249:
            var k=9-i
            var end=2.957+.214*k
            var w=smoothstep(end-.69,end,age)
            var target=buoy.transform*hook[k].transform
            piece.transform=piece.transform.interpolate_with(target,w)
            piece.position+=Vector3(-.019,.191,.027)*sin(PI*w)
            hook[k].visible=w>=1.
            piece.visible=not hook[k].visible
            if age>=end and age-dt<end:
                g.sound.play("tap_shell",-1.03,1.28+.11*k)
                g.sound.play("tinkle",-2.701,1.38+.164*k)
        if age>=land and age-dt<land:
            if ceramic: g.sound.play("tap_shell",-2.,1.071+.029*i)
            elif i in [2,5,8]: g.sound.play("coin",-11.,1.12+.067*i)
func step():
    if working and not close and g.crowd.people.tao.strolling: rest(g.crowd.where("tao"))
    if root.position.distance_squared_to(g.lens.cam.position)<627.:
        var time=g.clock
        var gust=sin(time*1.36)*.46+.51
        if close:gust+=1.671*smoothstep(2.72,3.21,age)*(1.-smoothstep(3.62,6.711,age))
        var spin=sin(time*.79)*.181
        buoy.rotation=Vector3(.081+.113*sin(time*3.879)*gust,spin+.361,.148*sin(time*3.679+.17)*gust-.057)
        for i in 2:
            if hook[i].visible:
                hook[i].rotation=Vector3(PI*.5+.27*sin(time*4.361+i*2.44)*gust,.12*cos(time*3.821+1.4*i),.136*sin(time*4.179+2.06*i))

# From the landing the customer sees the hammer at rest as he turns.
# No interruption when another director has sent Tao for lunch, attached
# him to the railcar, or put him on stage to meet the returning ferry.
func duty(p,dt,far,gap,engaged):
    var v=p.actor
    if not close:
        if engaged or p.visiting or p.strolling or p.joining or p.pacing() or p.line>=0 or p.lead>.0 or p.holding>.0 or is_instance_valid(v.carry) or v.position.distance_squared_to(shop)>.028 or far>287.:
            rest(v)
            return false
        var interested=gap<(6.61 if extended>.01 else 8.61)
        if not working and interested: return false
        var prev=extended
        if not interested:
            p.face=AXIS
            var angle=angle_difference(v.rotation.y,AXIS)
            v.rotation.y=lerp_angle(v.rotation.y,AXIS,1.-exp(-dt*8.21))
            if absf(angle)>.173: return false
        if not working:
            v.pose("",.054)
            working=true
            age=.0
            count=0
            last_hit=-3.
        extended=move_toward(extended,.0 if interested else 1.,dt*(2.236 if interested else 1.44))
        if prev>.37 and extended<=.37 and gap<37.: g.sound.play("settle",-5.91)
        if extended==.0:
            rest(v)
            return false
        v.position=shop
        v.rotation.y=AXIS
    advance(dt)
    if close:
        payment(dt)
        if age>=2.291 and age-dt<2.291:
            g.sound.play("tinkle",.56,1.22)
            g.life.fire(root.to_global(CENTRE)+Vector3.UP*.049,4,.21,Color("ffda89"))
    v.tea_lean=(.235-.045*lift+.018*cos(age*4.22)+.038*bite)*smoothstep(.0,.443,extended)
    v.tea_reach=(.021-.009*lift)*smoothstep(.0,.61,extended)
    if close:
        var up=smoothstep(3.127,3.86,age)
        v.tea_lean*=1.-.91*up
        v.rotation.y=AXIS+.527*up
        v.smile_override=.836*smoothstep(3.676,4.239,age)
    return true
func looking():
    var metal=root.to_global(point+Vector3(.0,-.109,.0))
    if not close: return metal
    return metal.lerp(g.crowd.eye("man")+root.basis*Vector3(.0,.016,.102),smoothstep(3.121,3.739,age))

func advance(dt):
    impact=false
    var hits=SCHEDULE if close else WORK
    if extended>=.99:
        age+=dt
        if not close and age>=PERIOD:
            age-=PERIOD
            count=0
        if count<hits.size() and age>=hits[count]:
            impact=true
            last_hit=age
            count+=1
    var rise=.0
    # Curve from the slow lift through the short acceleration and back
    # through the wrist on the rebound. Preserve a contact frame even
    # at the slowest update rate.
    var rebound=clampf((age-last_hit-.016)/.217,.0,1.)
    bite=1.-smoothstep(.01,.216,age-last_hit)
    if count<hits.size():
        var before=hits[count]-age
        var peak=.172 if count%3==1 else .221
        var take=.408 if count%3==1 else .648
        var k=smoothstep(take,peak,before)
        var swing=k*(1.-pow(1.-clampf(before/peak,.0,1.),2.))
        rise=swing*(.632 if count%3==1 else 1.)
    var release=smoothstep(.0,.341,age-SCHEDULE[2]) if close else smoothstep(.0,.419,age-WORK[-1])
    var tilt=.171*(.78+.22*cos(age*3.12))
    lift=(tilt+.289*sin(rebound*PI))*smoothstep(.0,.083,age-last_hit)+rise*.887
    if impact: lift=.0
    place=smoothstep(.386,.962,extended)
    if close:place*=1.-smoothstep(2.24,2.84,age)
    pose(.0 if impact else release)
    if impact: strike()
    if close:
        var flick=smoothstep(2.521,3.079,age)
        jaw.rotation.y=.181*flick
        jaw.position+=Vector3(.058,.0,-.049)*flick+Vector3.UP*.053*sin(flick*PI)
        if 2.473<=age and age-dt<2.473:g.sound.play("settle",-4.13,.943)

func pose(release):
    var theta=.0
    if not close:
        var previous=maxi(0,count-1)
        var turn=smoothstep(.059,.281,age-last_hit)
        if count==0: turn=.0
        theta=.18*sin((previous+turn)*1.95)
        lid.rotation.y=theta+.61*(previous+turn)
    else:
        # The rivet progressively broadens to bridge the aperture.
        var formed=clampf(count/3.,.0,1.)
        rivet.scale=Vector3(1.+.55*formed,1.-.59*formed,1.+.55*formed)
        stem.position=CENTRE+Vector3.LEFT*(1.-smoothstep(.0,.552,age))*.101
    jaw.position=CENTRE+Vector3(.089,.0,.0).rotated(Vector3.UP,theta)
    jaw.rotation.y=theta
    point=CENTRE+Vector3(-.074,.0351,.0).rotated(Vector3.UP,theta)
    if close:point.y=CENTRE.y+.031+.0158*rivet.scale.y
    var up=lift*.138+.04*release
    var offset=Vector3(-.037*lift,up,-.021*lift)
    var yaw=theta*.421+lift*.192
    var angle=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,-.792*lift)*Basis(Vector3.BACK,.066*lift)
    var center=point+offset+GRASP.rotated(Vector3.UP,theta*.421)-angle*GRASP
    var lo=sin(place*PI)
    mallet.position=REST.lerp(center,place)+Vector3.UP*.102*lo
    mallet.basis=Basis.IDENTITY.slerp(angle,place)
func strike():
    var distance=g.hero.body.global_position.distance_to(root.global_position)
    if not close and (distance>14.61 or g.mode not in ["field","sit","photo","cycle","companion"]):return
    var damp=-.5 if close else -3.73-17.*smoothstep(2.51,14.6,distance)
    var index=(ring+1 if ring%3==2 else ring)%4
    ring+=1
    g.sound.play("peen"+str(index+1),damp,.966+.047*sin(ring*2.13))
    if close:
        g.sound.play("pat",-9.,.879+.072*(ring%3))
        g.hands.controller.feel("hammer",.847+.09*(ring%3))
    # The flat catches a short reflection. Cold copper throws no sparks.
    if close or distance<8.86:
        var gleam=mallet.to_global(Vector3(.013,.012,.0297))
        g.life.effects.append([gleam,Vector3(.0,.097,.0),Color("ffecae"),.0,.182,.129,3.,.14])

func direct(v):
    current_gap=.0
    var right=smoothstep(.0,.36,extended)
    var left=smoothstep(.242,.832,extended)
    if close:
        right*=1.-smoothstep(2.821,3.181,age)
        left*=1.-smoothstep(3.031,3.417,age)
    for i in 2:
        var strength=right if i==0 else left
        if strength<=.001:continue
        var s=-1. if i==0 else 1.
        var handle=mallet if i==0 else jaw
        var hold=GRASP if i==0 else HANDLE
        var pad=Vector3(-.0243*s,-.051,.0103)
        var pivot=v.to_local(handle.to_global(hold))
        var palm
        if i==0:
            palm=mallet.basis*Basis(Vector3.UP,.083)*Basis(Vector3.RIGHT,-.263)*Basis(Vector3.BACK,-.644)
        else:
            palm=jaw.basis*Basis(Vector3.UP,-.864)*Basis(Vector3.BACK,1.133)
        var pole=Vector3(.746*s,-.948,-.741)
        Arm.solve(v,s,pivot-palm*pad,palm,pole,strength)
        var hand="R" if i==0 else "L"
        v.fingers(s,hand,(.963 if i==0 else .87)*strength,.062)
        if strength>.9999:
            var error=v.to_global(v.bone("Hand"+hand)*pad).distance_to(handle.to_global(hold))
            gaps[i]=error
            samples+=1
            current_gap=maxf(current_gap,error)
    max_gap=maxf(max_gap,current_gap)

# The money is in the foreground. Follow the blows across the block
# towards the emblem. Avoid a hard cut while the wrist is moving.
func lens_line():
    if age>=2.191:
        var k=smoothstep(2.18,4.123,age) if not g.prefs.reduced else .67
        var near=Vector3(.249,1.313+.053*k,.091)
        var from=Vector3(.847-.313*k,1.683-.109*k,2.104-.245*k)
        return [root.to_global(from),root.to_global(near),39.41]
    var sweep=smoothstep(.656,2.15,age)
    var settle=smoothstep(1.78,3.5,age)
    if g.prefs.reduced:
        sweep=.31
        settle=.19
    var look=Vector3(.055,.939,.618).lerp(Vector3(-.087,1.079-.086*settle,.54),sweep)
    var camera=look+Vector3(.211+.145*sweep,.921-.29*sweep,.641+.068*sweep)
    return [root.to_global(camera),root.to_global(look),44.43-4.61*sweep-1.28*settle]

# Her hands stay still on the bench while she follows the glint with
# her eyes. Then she looks up at Tao before he can explain what it is.
func watch(_dt):
    var listen=smoothstep(2.114,2.419,age)
    var look_up=smoothstep(2.677,3.441,age)
    var x=g.hero.body
    var spot=root.to_global(CENTRE+Vector3.UP*lift*.194)
    g.hero.focus=spot.lerp(g.crowd.eye("tao")+root.basis*Vector3(.0,-.096,.211),look_up)
    x.tea_lean=.21+.057*lift+.033*bite-.137*look_up
    x.tea_reach=.055+.01*lift
    x.cheek=-.105*listen
    x.hat_angle=-.142+.088*look_up+.026*lift
    x.mood="hope" if listen>.07 else "consider"
    x.smile_override=.88*smoothstep(2.417,2.81,age)
    if age>=2.16 and age<2.38:x.mood="surprise"
func waiting_palms():
    var x=g.hero.body
    for i in 2:
        var side=1. if i==1 else -1.
        var id="L" if i==1 else "R"
        var spot=root.to_global(Vector3(.537 if i else .349,.842,.316 if i else .306))
        var facing=x.global_basis.orthonormalized().inverse()*root.global_basis
        var pad=Vector3(-side*.0188,-.045,.011)
        var palm=facing*Basis(Vector3.UP,-.286-.174*side)*Basis(Vector3.RIGHT,-PI*.5)*Basis(Vector3.UP,-side*PI*.5)
        var wrist=x.to_local(spot)-palm*pad
        var pole=Vector3(side*.297,-.923,-.371)
        Arm.solve(x,side,wrist,palm,pole,1.)
        x.fingers(side,id,.103,.049)
        var error=x.to_global(x.bone("Hand"+id)*pad).distance_to(spot)
        finger_miss=maxf(finger_miss,error)
        child_count+=1
