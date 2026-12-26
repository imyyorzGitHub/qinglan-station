extends RefCounted
## A little game with the harbour guide. One hop gets an echo. A second
## hop before she loses interest offers her the straw hat as a perch.
## All times are simulation times. No control, camera or cargo is taken.
const UP=Vector3.UP
const CENTRE=Vector3(.0,.1156,.0227)
const NORMAL=Vector3(-.065,1.,-.201)
const WHISPER="再跳一下，你还跟吗？"
const DURATION=4.27
var invitation=.0
var repeat=false
var spoken=false
var latch=false
var place=Vector3.ZERO
var phase=""
var age=.0
var length=.0
var angle=.0
var facing=.0
var bearing=.0
var side=1.
var start=Vector3.ZERO
var via=Vector3.ZERO
var wing=Vector3.ZERO
var joining=false
var join_at=.0
var together=false
var anchor=Transform3D.IDENTITY
var contact=.0
var weight=.0
var flinch=.0
var laugh=.0
var chin=.0
var lean=.0
var blink=.0
var sink=.0
var release=.0
var attempts=0

func on_camera():
    return phase=="roost" or (phase=="rise" and age>length-.314) or (phase=="leave" and together and age<.384)

func reset(q):
    if q.h and q.h.body and q.h.body.visitor==self:q.h.body.visitor=null
    phase=""
    age=.0
    contact=.0
    clear(q)
    attempts=0
    latch=false

func clear(q):
    invitation=.0
    repeat=false
    if spoken and q.g.visits and q.g.visits.small_line==WHISPER:q.g.visits.talk_time=.0
    spoken=false

func still(q):
    var h=q.h
    var v=h.body
    if q.g.mode!="field" or q.g.book.delivered or v.outfit!="man":return false
    if h.moving_to or not v.desired_load or v.vessel!="Saltbread" or v.gesture!="":return false
    if h.wish.length_squared()>.01 or h.actual_speed>.319:return false
    return Vector2(v.position.x-place.x,v.position.z-place.z).length_squared()<.051

func watch(q,gap,dt):
    var h=q.h
    var v=h.body
    var fresh=h.burst>.0 and not latch
    latch=h.burst>.0
    invitation=maxf(.0,invitation-dt)
    if invitation<=.0 or not still(q):clear(q)
    if fresh and gap>1.634 and gap<4.832 and not repeat:
        if invitation<=.0:place=v.position
        if still(q):
            repeat=invitation>.0
            invitation=4.93
            if repeat and spoken and q.g.visits.small_line==WHISPER:q.g.visits.talk_time=.0
    if invitation<=.0:return false
    if not repeat:
        if not spoken and h.grounded and invitation<4.19 and invitation>1.1:
            q.g.visits.line("man",WHISPER,minf(2.77,invitation))
            spoken=q.g.visits.talk_time>.0 and q.g.visits.small_line==WHISPER
        return false
    if q.jump>.0 or (q.hop_age>=.0 and q.hop_age<.661) or not h.grounded:return false
    clear(q)
    q.change("cap")
    attempts+=1
    phase="spring"
    age=.0
    var k=q.bird
    var path=v.position-k.position
    path.y=.0
    start=k.position
    angle=k.rotation.y
    facing=atan2(path.x,path.z)
    side=1. if wrapf(facing-v.rotation.y,-PI,PI)>.0 else -1.
    bearing=side*minf(1.03,absf(wrapf(facing-v.rotation.y,-PI,PI))+.128)
    length=clampf(.771+.158*path.length(),1.039,1.542)
    q.cooldown=.0
    q.speak("peep",-.831)
    q.g.sound.play("flutter",-5.6,1.12,.198)
    return true

func reaction(v,t):
    # Duck under the last downstroke. The knees yield to the little
    # impact a beat later. Eyes turn upwards again before the head.
    var present=smoothstep(-.941,-.149,t)
    var rebound=sin(PI*smoothstep(-.048,.372,t))
    var giggle=sin(PI*smoothstep(.154,.978,t))
    var chirp=sin(PI*smoothstep(1.636,2.741,t))
    weight=present
    sink=.036*rebound+.009*smoothstep(.0,.127,t)+.006*chirp
    lean=side*(-.061*rebound+.052*sin(3.553*t-.36)+.031*chirp)*present
    flinch=smoothstep(-.909,-.27,t)*(1.-smoothstep(-.092,.269,t))
    laugh=.24*smoothstep(.11,.397,t)+.699*giggle+.618*chirp
    chin=-.189-.14*flinch+.237*rebound-.068*chirp+.032*sin(3.87*t)
    blink=smoothstep(-.094,.024,t)*(1.-smoothstep(.037,.174,t))
    if present>.0:v.visitor=self

func locate(v):
    # children.py, Figure.straw. The crown tilts in both directions.
    # Anchor the feet in the weave, even while her head moves beneath.
    var hat=v.global_transform*v.bone("Hat")
    var normal=(hat.basis*NORMAL).normalized()
    var forward=(hat.basis*Vector3.BACK.rotated(UP,bearing)).slide(normal).normalized()
    anchor=Transform3D(Basis(normal.cross(forward),normal,forward),hat*CENTRE)
    return anchor.origin-forward*.024-UP*.006

func spring(q):
    var k=q.bird
    var t=smoothstep(.0,.288,age)
    k.rotation.y=lerp_angle(angle,facing,t)
    k.gazing=k.gazing.lerp(Vector2(.0,-.268),t)
    k.feet=.0
    k.crouch=.948*sin(PI*t)
    k.incline=.118*sin(PI*t)-.147*t
    k.spread=.65*t
    k.effort=.577*t
    k.wingbeat=3.77
    if age>=.288:
        age-=.288
        phase="rise"
        k.wave=2.12
        via=start+Vector3.BACK.rotated(UP,facing)*.689+UP*2.27

func rise(q,dt):
    var k=q.bird
    var v=q.h.body
    var t=clampf(age/length,.0,1.)
    var end=locate(v)
    var ahead=anchor.basis.z.slide(UP).normalized()
    var rail=end-ahead*.948+UP*.736
    # A quick vertical launch, a high approach and an extended flare
    # rather than a straight path that stops abruptly on the crown.
    var u=t*(.768+.232*smoothstep(.0,.356,t))
    u=1.-(1.-u)*(.234+.766*smoothstep(.0,.511,1.-u))
    var touch=smoothstep(.669,.989,t)
    k.position=start.bezier_interpolate(via,rail,end,u)
    var tangent=start.bezier_derivative(via,rail,end,u)
    var goal=atan2(tangent.x,tangent.z)
    var turn=wrapf(goal-k.rotation.y,-PI,PI)
    k.rotation.y=lerp_angle(k.rotation.y,goal,maxf(touch,1.-exp(-dt*11.3)))
    k.gazing=k.gazing.lerp(Vector2(clampf(turn,-.39,.39),-.172+.224*t),1.-exp(-dt*8.87))
    k.air=smoothstep(.0,.201,t)*(1.-smoothstep(.742,1.,t))
    k.effort=lerpf(.878,.277,smoothstep(.216,.583,t))+.326*sin(PI*smoothstep(.558,.953,t))
    k.wingbeat=4.31-.887*sin(t*PI)
    k.brace=.682*smoothstep(.486,.913,t)
    k.spread=.65+.35*smoothstep(.0,.163,t)
    k.turn=-clampf(turn*2.11,-.918,.918)*(1.-touch)
    k.incline=-.212+.229*smoothstep(.137,.609,t)-.118*touch
    k.wind=.29*sin(PI*t)
    contact=smoothstep(.848,1.,t)
    reaction(v,age-length)
    if t>=1.:
        phase="roost"
        age-=length
        q.g.sound.play("flutter",-7.84,1.23)
        q.g.sound.play("pat",-11.16,1.17)
        q.cooldown=.0
        q.speak("laugh",-5.12)

func roost(q,dt):
    var k=q.bird
    var v=q.h.body
    var fold=1.-smoothstep(.14,.894,age)
    var takeoff=smoothstep(DURATION-.337,DURATION,age)
    var step_back=sin(PI*smoothstep(.0,.493,age))
    var peek=smoothstep(.832,1.384,age)*(1.-smoothstep(2.312,2.879,age))
    var flutter=sin(PI*smoothstep(1.682,2.357,age))
    reaction(v,age)
    k.position=locate(v)
    var dir=anchor.basis.z
    k.rotation.y=atan2(dir.x,dir.z)
    k.feet=.0
    k.air=.0
    k.wind=.0
    k.spread=fold+.179*flutter+.629*takeoff
    k.effort=.272*fold+.145*step_back+.632*takeoff
    k.brace=.682*fold
    k.wingbeat=3.89
    k.crouch=.781*step_back+.107*peek+.877*sin(takeoff*PI)
    k.incline=-.098*fold+.146*peek-.121*k.laugh-.133*takeoff
    k.turn=.162*sin(12.61*age)*fold-side*.171*flutter
    var look=side*(.319*sin(2.61*age)-.758*peek+.369*takeoff)
    k.gazing=k.gazing.lerp(Vector2(look,.597*peek-.256*k.laugh-.217*takeoff),1.-exp(-dt*9.31))
    contact=1.
    if age>=DURATION:fly_off(q)

func fly_off(q):
    # Release her instantly when she walks, jumps or starts talking.
    var k=q.bird
    var path=q.line[0]-k.position
    path.y=.0
    var heading=k.basis.z.normalized()
    var dir=heading*.658 if path.length_squared()>1. else heading*.314
    together=(phase=="roost" or (phase=="rise" and age>length-.288)) and not q.h.grounded and q.h.dy>.0
    phase="leave"
    age=.0
    length=clampf(.742+path.length()*.133,.837,1.449)
    start=k.position
    via=start+dir+UP*(2.816 if together else 1.627)
    wing=q.line[0]-path.normalized()*.96+UP*.533
    angle=k.rotation.y
    joining=false
    release=weight
    k.wave=1.82
    q.g.sound.play("flutter",-5.9,1.177)

func back(q,dt):
    var k=q.bird
    var v=q.h.body
    var t=clampf(age/length,.0,1.)
    var next=q.line[1]-q.line[0]
    if v.visitor==self:
        weight=release*(1.-smoothstep(.0,.322,age))
        lean*=exp(-dt*14.7)
        flinch*=exp(-dt*13.)
        sink*=exp(-dt*12.)
        blink*=exp(-dt*14.)
        laugh*=exp(-dt*8.31)
        if age>.322:v.visitor=null
    if t<.579:
        var here=q.perch[0]-v.position
        if not joining and (q.h.velocity.z>1.36 or here.z<1.143 or here.length()<1.748):
            joining=true
            join_at=t
    var join=smoothstep(join_at,1.,t) if joining else .0
    var landing=smoothstep(.438,1.,t)*(1.-join)
    var end=q.line[0]
    var arrival=wing.lerp(end-next*.153,join)
    var loc=start.bezier_interpolate(via,arrival,end,t)
    loc.y-=1.677*landing
    if together and age<.59:
        # She can hop again at any point. Start this stroke with her
        # own upward momentum, including the first frame of a jump.
        var hat=locate(v)
        loc.y=maxf(loc.y,hat.y+.057*smoothstep(.0,.189,age))
    var tangent=start.bezier_derivative(via,arrival,end,t)
    var face=atan2(tangent.x,tangent.z)
    var swing=wrapf(face-k.rotation.y,-PI,PI)
    k.position=loc
    k.rotation.y=lerp_angle(k.rotation.y,face,1.-exp(-dt*11.96))
    k.gazing=k.gazing.lerp(Vector2(clampf(swing,-.469,.469),-.135+.208*t),1.-exp(-dt*8.31))
    var soaring=smoothstep(.0,.169,t)
    k.turn=lerpf(k.turn,-clampf(swing*1.56,-.97,.97)*(1.-landing),1.-exp(-dt*11.3))
    k.crouch=move_toward(k.crouch,.0,dt*5.77)
    k.wind=.121+.119*sin(q.active*4.27)
    k.effort=lerpf(k.effort,.347+.521*(1.-smoothstep(.0,.469,t))+.261*landing,1.-exp(-dt*14.))
    k.air=soaring*(1.-smoothstep(.718,1.,t) if not joining else 1.)
    k.brace=lerpf(k.brace,landing,1.-exp(-dt*14.))
    k.spread=move_toward(k.spread,1.,dt*6.03)
    k.incline=lerpf(k.incline,-.19*(1.-soaring)+.088*sin(t*PI),1.-exp(-dt*11.1))
    contact=.0
    if t>=1.:
        phase=""
        if joining:q.launch_to(1,false)
        else:
            k.position=q.perch[0]
            q.change("rest")

func tick(q,dt):
    age+=dt
    if phase!="leave" and (not still(q) or not q.h.grounded):
        fly_off(q)
        if together:age=dt
    if phase=="spring":spring(q)
    if phase=="rise":rise(q,dt)
    if phase=="roost":roost(q,dt)
    if phase=="leave":back(q,dt)

func steer(k,key,basis):
    var bone=k.idx[key]
    var wish=basis.get_rotation_quaternion()
    if contact<1.:wish=k.sk.get_bone_pose_rotation(bone).slerp(wish,contact)
    k.sk.set_bone_pose_rotation(bone,wish)

func sole(s):
    return anchor*Vector3(.0277*s,.0128,-.0186)

func plant(k):
    if contact<=.0:return
    # The head is a moving and tilted surface. Plant both ankles in the
    # same two patches of straw. Give the longer leg room by lowering
    # the keel and bend both hocks towards the tail, independently.
    var legs=[]
    var drop=.0
    for s in [1.,-1.]:
        var key="L" if s>.0 else "R"
        var hip=k.joint("Thigh"+key).origin
        var thigh=k.home["Hock"+key]
        var tarsus=k.home["Foot"+key]
        var end=k.to_local(sole(s))
        var axis=hip-end
        var length_out=(thigh.length()+tarsus.length())*.988
        var available=sqrt(maxf(.001,length_out*length_out-axis.x*axis.x-axis.z*axis.z))
        drop=maxf(drop,axis.y-available)
        legs.append([s,key,hip,thigh,tarsus,end])
    drop=minf(drop,.047)*contact
    k.body_pos.y-=drop
    k.sk.set_bone_pose_position(k.idx.Keel,k.body_pos)
    for row in legs:
        var s=row[0]
        var key=row[1]
        var hip=row[2]-UP*drop
        var thigh=row[3]
        var tarsus=row[4]
        var axis=row[5]-hip
        var d=maxf(.001,axis.length())
        var forward=axis/d
        var along=(thigh.length_squared()-tarsus.length_squared()+d*d)/(2.*d)
        var radius=sqrt(maxf(.0,thigh.length_squared()-along*along))
        var knee=forward*along+Vector3.FORWARD.slide(forward).normalized()*radius
        var upper=Basis(Quaternion(thigh.normalized(),knee.normalized()))
        var lower=Basis(Quaternion(tarsus.normalized(),(axis-knee).normalized()))
        var toe=k.global_basis.orthonormalized().inverse()*anchor.basis*Basis(UP,.061*s)
        steer(k,"Thigh"+key,k.joint("Keel").basis.inverse()*upper)
        steer(k,"Hock"+key,upper.inverse()*lower)
        steer(k,"Foot"+key,lower.inverse()*toe)
