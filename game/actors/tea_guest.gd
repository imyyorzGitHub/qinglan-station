extends RefCounted
## A neighbour follows one of the side aisles, pulls out the chair,
## slides between chair and table, sits, then draws the chair in.
const Plan=preload("res://systems/lamps.gd")
const Arm=preload("res://actors/cradle.gd")
const Actor=preload("res://actors/performer.gd")
const Pebble=preload("res://actors/pebble.gd")
const Service=preload("res://actors/tea_service.gd")
const RAIL=.341
const FLOOR=.009
const CONTACT=.438
const Y=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
var g
var r
var i=0
var v
var s
var chair
var here=Vector3.ZERO
var scale1=1.
var state=""
var t=.0
var now=.0
var delay=.0
var side=1
var walk=Curve3D.new()
var pace=.0
var distance=.0
var length=.0
var speed=.0
var forward=Z
var edge=X
var normal=.0
var foot=.0
var face=.0
var cheers=.0
var smile=.0
var talk=false
var admire=false
var cup_error=.0
var sip_error=.0
var contact_t=.0
var where=[]
var play=.0
var pace_of_sip=1.
var toasted=false
var shadow
var taste=.0
var holding=.0
var tilt=.0
var saluting=.0
var listen=.0
var gaze_at=Vector3.ZERO

func build(game,room,index):
    g=game
    r=room
    s=r.service
    i=index
    if i==7:
        v=g.hero.body
    else:
        v=Pebble.new() if i==0 else Actor.new()
        r.root.add_child(v)
        v.name="Visitor"+str(i)
        var key=Plan.WHO[i]
        if i==0:v.fit(null,true)
        else:
            v.dress(g.crowd.FACES[key],true,5.73+1.409*i)
            v.scale=Vector3.ONE*g.crowd.SIZE[key]
        v.hide()
    scale1=v.scale.x
    side=-1 if i<4 else 1
    chair=r.chairs[i]
    normal=Plan.angle(i)
    here=Plan.chair(i)
    forward=Basis(Y,normal).z
    edge=Z if i<2 or i>5 else X*side
    shadow=s.imprint(r.root,Vector3.ZERO,.748*scale1,.627*scale1,2)
    path()
    clear()

func clear():
    state=""
    t=.0
    now=.0
    contact_t=.0
    foot=.0
    smile=.0
    delay=.0
    talk=false
    admire=false
    toasted=false
    saluting=.0
    cheers=.0
    play=.0
    speed=.0
    tilt=.0
    holding=.0
    taste=.0
    shadow.hide()
    chair.position=here
    if i!=7:v.hide()
    s.reset_tea(i)

func seat():
    var lift=.021 if i==0 else .0
    return here+Y*(.49-CONTACT*scale1+lift)+forward*(.056 if i==0 else .013)

func gate():
    return here-forward*.097+edge*.597+Y*FLOOR

func path():
    # Rounded joins keep heads turning towards the next free piece
    # of floor and prevent a shoulder from cutting through the cabinet.
    var lane=side*3.562
    var aisle=gate()
    var route=[Vector3(lane,FLOOR,3.976)]
    if i in [2,3,4,5]:
        route.append(Vector3(lane,FLOOR,-1.91))
        route.append(Vector3(side*3.247,FLOOR,-2.491))
        route.append(Vector3(aisle.x,FLOOR,-2.491))
    elif i!=7:
        route.append(Vector3(lane,FLOOR,aisle.z))
    else:
        route=[Vector3(.431,FLOOR,1.69),Vector3(.896,FLOOR,2.327),
            Vector3(2.637,FLOOR,2.327)]
    route.append(aisle)
    walk.clear_points()
    walk.bake_interval=.028
    walk.add_point(route[0])
    for j in range(1,route.size()-1):
        var p=route[j]
        var a=p.move_toward(route[j-1],.236)
        var b=p.move_toward(route[j+1],.236)
        walk.add_point(a,Vector3.ZERO,(p-a)*.647)
        walk.add_point(b,(p-b)*.647,Vector3.ZERO)
    walk.add_point(aisle)
    length=walk.get_baked_length()

func reset_body():
    v.wind=.127
    v.terrain=r
    v.gesture=""
    v.seated=false
    v.sit_blend=.0
    v.hold=.0
    v.mood="calm"
    v.smile_override=.13
    v.gait_speed=.0
    v.lean=.0
    v.paused=false
    v.talk=false
    v.tea_lean=.0
    v.tea_reach=.0
    v.hat_angle=-.071 if i!=7 else -.136
    v.voicing=false
    v.slow_blink=.0
    for sole in v.boots:sole.empty()

func welcome():
    reset_body()
    state="host"
    t=.0
    v.position=gate()
    v.rotation=Y*(-.342)
    v.show()
    v.pose("listen",1.86)
    face=-.342

func come(after=.0,immediate=false):
    if state=="host":
        state="chair"
        t=.0
        return
    if state!="":return
    reset_body()
    distance=.0
    speed=.0
    pace=[2.273,2.032,2.277,1.983,2.23,2.188,2.394,2.529][i]
    delay=after
    face=PI if i!=7 else .83
    state="waiting"
    t=.0
    v.position=walk.sample_baked(.0)
    v.rotation=Y*face
    v.visible=immediate
    if immediate:
        v.position=seat()
        v.seated=true
        v.sit_blend=1.
        face=normal
        v.rotation=Y*normal
        v.terrain=null
        state="sat"
        t=2.49
        for j in 5:v.tick(.039,.0)

func sat():
    return state=="sat"

func turn_to(spot):
    var axis=spot-v.position
    return atan2(axis.x,axis.z)

func stroll(dt):
    speed=move_toward(speed,minf(pace,sqrt(21.31*maxf(length-distance,.0))),dt*12.09)
    distance=minf(length,distance+speed*dt)
    v.position=walk.sample_baked(distance,true)
    var ahead=walk.sample_baked(minf(length,distance+.198),true)
    if length-distance>.04:face=turn_to(ahead)
    gaze_at=ahead+(ahead-v.position)*3.7+Y*(1.121*scale1)
    if distance>length-.003:
        speed=.0
        state="chair"
        t=.0
        face=turn_to(here)
        g.sound.play("shuffle",-8.61,1.028/scale1,.117)

func interval(start,rise,stop,tail,a):
    return smoothstep(start,rise,a)*(1.-smoothstep(stop,tail,a))

func tuck(dt):
    var draw=smoothstep(.117,.449,t)
    var sidle=smoothstep(.398,.79,t)
    var lower=smoothstep(.773,1.148,t)
    var scoot=smoothstep(.866,1.298,t)
    face=lerp_angle(atan2(-edge.x,-edge.z),normal,smoothstep(.227,.756,t))
    var pull=RAIL*draw*(1.-scoot)
    chair.position=here-forward*pull
    var beside=gate()-forward*.112*draw
    var middle=here-forward*.067+Y*FLOOR
    var from=beside.lerp(middle,sidle)
    var to=seat()-forward*pull
    var p=from.lerp(to,lower)
    speed=minf(1.836,Vector2(p.x-v.position.x,p.z-v.position.z).length()/maxf(.001,dt))*(1.-lower)
    v.position=p
    v.tea_lean=interval(.0,.123,.391,.719,t)*(.081+.108*scale1)+.127*sin(lower*PI)
    v.tea_reach=.029*sin(sidle*PI)
    if t>.756:
        v.seated=true
        v.terrain=null
        v.sit_blend=clampf(lower-4.63*dt,.0,1.)
    gaze_at=s.cups[i].position+Y*.114
    if t>1.283:
        v.position=seat()
        chair.position=here
        state="sat"
        t=.0
        speed=.0
        g.sound.play("tuck",-3.378,1.046/scale1)
        v.pose("wave" if i in [0,4,6] else "listen",1.876)

func grip(side1,spot,palm,power,curl,tag=""):
    if power<.001:return
    var pad=Vector3(-.022*side1,-.054,.009)
    var ask=v.transform.affine_inverse()*spot-palm*pad
    var name="R" if side1<.0 else "L"
    Arm.solve(v,side1,ask,palm,Vector3(.729*side1,-.911,-.409),power)
    v.fingers(side1,name,.16+curl*power,.037)
    if power>.998 and tag=="handle":
        var actual=v.transform*(v.bone("Hand"+name)*pad)
        var d=actual.distance_to(spot)
        if d>cup_error:
            cup_error=d
            where=[now,holding,tilt,v.position,spot,actual]

func chair_hand():
    var reach=interval(.0,.169,.354,.683,t)
    var radial=Basis(Y,normal)
    var side1=signf(radial.x.dot(edge))
    var rail=chair.position+radial*Vector3(.214*side1,.848,-.267)
    var side2=1. if (v.transform.basis.x.dot(-forward)>0.) else -1.
    var wrist=Basis(Vector3.RIGHT,-1.239)*Basis(Vector3.BACK,side2*.217)
    grip(side2,rail,wrist,reach,.523)

func ready_to_drink():
    return sat() and play<=.0 and holding<.01 and taste<.01

func salut():
    pace_of_sip=[.913,.959,1.041,.896,1.021,.992,1.084,.969][i]
    play=.001
    toasted=true

func small_sip():
    if ready_to_drink():
        pace_of_sip=.963+.129*sin(t*1.64+float(i))
        play=.001
        toasted=false

func enjoy(dt):
    v.position=seat()
    face=normal
    speed=.0
    if play>.0:
        var prev=play
        play+=dt*pace_of_sip
        var off=1.064 if toasted else .0
        # Reach, close on the handle, lift clear of the petals, tip
        # only at the lips, and withdraw in reverse order.
        holding=interval(.017,.459,3.592+off,4.129+off,play)
        cheers=interval(.497,.998,2.947+off,3.539+off,play)
        saluting=interval(.72,1.135,1.626,2.168,play) if toasted else .0
        taste=interval(1.117+off,1.69+off,2.561+off,3.062+off,play)
        tilt=interval(1.709+off,2.098+off,2.271+off,2.553+off,play)
        if prev<3.532+off and play>=3.532+off:
            g.sound.play("china",-10.9 if toasted else -4.921,1.037/scale1)
        if play>4.17+off:
            play=.0
            toasted=false
    var blink=interval(.013,.46,.726,.99,tilt) if i==1 else smoothstep(.071,.78,tilt)
    v.slow_blink=blink*[1.,.95,.26,.87,.69,1.,.97,.87][i]
    var dwarf=1.-smoothstep(.705,1.12,scale1)
    var lean=(.187+.143*dwarf)*holding*(1.-.668*cheers)+.078*cheers
    v.tea_lean=lean-.077*tilt+.054*admiration()
    v.tea_reach=(.092+.139*dwarf)*holding*(1.-.771*cheers)
    v.blow=interval(.932,1.037,1.126,1.47,play) if play>.0 and not toasted else .0
    v.hat_angle=-.097-.17*holding-.048*admiration()
    if i==7:v.hat_angle-=.071
    if saluting>.01:
        gaze_at=Vector3(.0,1.354,.531)
    elif holding>.01:
        gaze_at=gaze_at.lerp(s.cups[i].position+Y*.019,holding*(1.-taste*.706))
        gaze_at=gaze_at.lerp(v.position+(forward*.79+Y*1.318)*scale1,taste)
    elif t<.673:gaze_at=s.cups[i].position

func admiration():
    return smoothstep(.0,.599,listen) if admire else .0

func drink():
    var cup=s.cups[i]
    var tea=s.broth[i]
    if holding<.001:
        s.reset_tea(i)
        return
    var radius=.0522
    var rim=Vector3(.0,.0789,-radius)
    var rot=Basis(Y,normal)*Basis(X,-.366*tilt-.077*taste)
    var lip=v.transform*v.bone("Lip").origin
    var drink_at=lip+forward*.0063-Y*.0023-rot*rim
    var p=s.rest(i)
    var reach=seat()+Basis(Y,normal)*Vector3(-.041*saluting,.992,.349)*scale1
    reach.y=maxf(p.y+.098,reach.y)
    p=p.lerp(reach,cheers)
    p+=Y*(.028*sin(cheers*PI)+(.041 if i==0 else .059)*saluting)
    p+=forward*(.031 if i==0 else .063)*saluting
    p=p.lerp(drink_at,taste)
    cup.transform=Transform3D(rot,p)
    var level=.0621-.013*tilt
    tea.position=Y*level
    tea.basis=rot.inverse()*Basis.from_scale(Vector3.ONE*(1.-.048*tilt))
    var socket=cup.transform*s.SOCKET
    var turn=Basis(X,-1.121+.181*tilt)
    grip(-1.,socket,turn,holding,.794,"handle")
    var below=Arm.LEFT*Basis(Vector3.FORWARD,-.211)
    grip(1.,cup.transform*Vector3(.041,.019,-.026),below,holding*cheers,.347)
    if taste>.999:
        contact_t+=1.
        sip_error=maxf(sip_error,lip.distance_to(cup.transform*rim))

func look(at):
    var glass=s.cups[i].position
    var beat=fmod(now+float(i)*3.159,12.613)
    var target=Vector3(.193,1.237,-.13)
    var wish=0 if beat<3.54 else 1 if beat<6.844 else 2 if beat<9.377 else 3
    if wish==0:target=at
    if wish==1:target=Plan.chair([1,6,3,4,3,2,0,0][i])+Y*1.127
    if wish==3:target=glass+Y*.061
    if beat>8.46 and i==0:target=Vector3(.126,.142,1.788)
    if talk or t<3.116:target=at
    gaze_at=target

func tick(dt,at:Vector3,camera_point:Vector3,cam=.0,chat=false,interest=false):
    if state=="":return
    t+=dt
    now+=dt
    if state=="waiting":
        if t<delay:return
        state="enter"
        t=.0
        v.show()
    v.talk=chat
    talk=chat
    admire=interest
    listen=move_toward(listen,1. if interest else .0,dt*2.)
    foot-=dt
    v.tea_lean=.0
    v.tea_reach=.0
    match state:
        "enter":stroll(dt)
        "chair":tuck(dt)
        "sat":
            look(at)
            enjoy(dt)
    var before=v.rotation.y
    if sat():v.rotation.y=lerp_angle(before,normal,1.-exp(-dt*15.))
    else:v.rotation.y=lerp_angle(before,face,1.-exp(-dt*12.291))
    var turn_rate=angle_difference(before,v.rotation.y)/maxf(.0001,dt)
    if interest:gaze_at=at
    var aim=gaze_at.lerp(camera_point,cam)
    v.target=r.root.to_global(aim)
    var joy=.213+.152*cos(now*1.761+i*1.91)+.139*sin(now*.751+i*3.127)
    var soft=smoothstep(.0,.93,t)*(1.-smoothstep(1.743,2.784,t)) if sat() else .0
    var laugh=.59*cam+.523*saluting+.37*soft
    smile=lerpf(smile,clampf(.066+joy+laugh+.175*listen,.067,.988),1.-exp(-dt*6.2))
    v.smile_override=smile*(1.-.916*taste)
    v.tick(dt,speed/scale1,.0,false,turn_rate)
    if state=="chair":chair_hand()
    if sat():drink()
    shadow.visible=not sat()
    shadow.position=v.position
    shadow.position.y=.016
    if not sat() and v.step_side!=0 and foot<.0 and speed>.34:
        g.sound.foot+=1
        g.sound.play("walk"+str(1+g.sound.foot%4),-9.81,.98/scale1)
        foot=.131
