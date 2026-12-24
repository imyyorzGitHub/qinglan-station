extends RefCounted
## From the player's last step on the pier into the captain's arms.
## Solve in a common frame. The local Z axis runs along the approach
## from Xiaoman to her mother, even if she came around the other side.
const Cradle=preload("res://actors/cradle.gd")
const LENGTH=6.17
var g
var h
var child
var elder
var mom
var base=Vector3.ZERO
var basis=Basis.IDENTITY
var heading=.0
var span=.0
var which=1.
var ready=false
var palm_gap=.0
var head_gap=.0
var join=.0
var t=.0
var stamp=.0
var limited=false
var anchor
var visor
var uncle
func start(game):
    g=game
    h=g.hero
    child=h.body
    elder=g.crowd.people.lan
    mom=elder.actor
    limited=g.prefs.reduced
    elder.strolling=true
    elder.path.clear()
    g.crowd.stand_back=true
    g.crowd.anchored=true
    g.pets.waiting=true
    g.lens.cam.near=.053
    mom.terrain=g.nav
    mom.visible=true
    mom.rotation=Vector3(.0,mom.rotation.y,.0)
    uncle=g.crowd.where("tao")
    uncle.visible=false
    base=mom.position
    var direction=base-child.position
    direction.y=.0
    span=direction.length()
    # Leave enough room to clear two hat brims even when the player
    # brings Xiaoman right up to the captain before pressing E.
    if span<1.11:
        if span<.071: direction=-mom.basis.z
        direction.y=.0
        span=1.11
        direction=direction.normalized()*span
        child.position=base-direction
    heading=atan2(direction.x,direction.z)
    basis=Basis(Vector3.UP,heading)
    which=1. if basis.x.z<.31 else -1.
    # The camera is always on the landward side. The sunfish and the
    # name of the ferry can be seen just beyond the two profiles.
    h.hold_still(.137)
    child.rotation.y=heading
    child.target=mom.position+Vector3.UP*1.481
    mom.target=child.position+Vector3.UP*1.319
    mom.talk=true
    mom.pose("wave",1.12)
    child.pose("",.17)
    ready=true
    stamp=.0
    t=.0
    join=.0
    palm_gap=.0
    head_gap=4.
    anchor=child.sk.get_bone_rest(child.index.Hat).origin
    visor=mom.sk.get_bone_rest(mom.index.Hat).origin
    g.fade=.521
    camera(true)
func finish():
    if not ready: return
    ready=false
    elder.strolling=false
    g.pets.waiting=false
    g.crowd.stand_back=false
    g.crowd.anchored=false
    child.sk.set_bone_pose_position(child.index.Hat,anchor)
    mom.sk.set_bone_pose_position(mom.index.Hat,visor)
    uncle.visible=true
    for v in [mom,child]:
        v.smile_override=.0
        v.target=Vector3.ZERO
        v.talk=false
        v.hat_angle=.0
        v.pose("",.03)
    h.stepped=0
    h.actual_speed=.0
    h.dipped=false
    h.grounded=true
    h.velocity=Vector3.ZERO
    h.dy=.0
func segment(a,b,c,d):
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))
func at(x,y,z):
    return base+basis*Vector3(x*which,y,z)
func camera(first=false):
    var lens=g.lens
    var eye
    var focus
    var zoom
    if t<.849:
        # First see the face picking Xiaoman out of the crowd.
        var k=.0 if limited else smoothstep(.0,1.41,t)
        var close=1.-smoothstep(1.32,1.81,span)
        eye=at(-.884-.356*close,1.615,-1.851+.194*k+.351*close)
        focus=at(.07,1.38,-.042)
        zoom=37.
    elif t<2.016:
        var k=.0 if limited else smoothstep(.853,2.127,t)
        eye=at(3.868-k*.687,1.01+.132*k,-1.311+.536*k)
        focus=at(.0,.985,-.863+.636*k)
        zoom=39.
    elif t<3.48:
        var k=.0 if limited else smoothstep(2.,3.776,t)
        eye=at(.39-.64*k,1.388,-1.92)
        focus=at(.031,1.246+.052*k,-.094)
        zoom=33.7
    elif t<4.84:
        var k=.0 if limited else smoothstep(3.46,5.207,t)
        eye=at(-.067+.374*k,1.384,1.782)
        focus=at(.04,1.267,-.1)
        zoom=33.51
    else:
        var k=.0 if limited else smoothstep(4.84,6.51,t)
        eye=at(2.036+.816*k,1.373,-.269-.721*k)
        focus=at(.0,1.209,-.077-.39*k)
        zoom=35.816+k*2.
    if first: lens.staging(eye,focus,zoom,.0)
    else: lens.track(eye,focus,zoom)
func turn(v,key,rot,k=1.):
    if k<.0001: return
    var id=v.index[key]
    var goal=Quaternion.from_euler(rot)
    var q=v.sk.get_bone_pose_rotation(id).slerp(goal,k)
    v.sk.set_bone_pose_rotation(id,q)
func stride_back(side):
    if side>0.: return .714*smoothstep(4.849,5.405,t)
    return .396*smoothstep(4.417,4.887,t)+.318*smoothstep(5.344,5.811,t)
func leg(v,side,offset,k,adult):
    var suffix="L" if side>0. else "R"
    var i=v.index["Thigh"+suffix]
    var j=v.index["Calf"+suffix]
    var h1=v.index["Foot"+suffix]
    var upper=v.sk.get_bone_rest(j).origin
    var lower=v.sk.get_bone_rest(h1).origin
    var hip=v.sk.get_bone_global_pose(i).origin
    var d=offset-hip
    var r=clampf(d.length(),.06,upper.length()+lower.length()-.00031)
    var line=d.normalized()
    var pole=Vector3(side*(1.49 if adult else .24),.0,1.192)
    var kdir=pole.slide(line).normalized()
    var seg=(upper.length_squared()-lower.length_squared()+r*r)/(2.*r)
    var high=line*seg+kdir*sqrt(maxf(.0,upper.length_squared()-seg*seg))
    var low=line*r-high
    var reach=Basis(Quaternion(upper.normalized(),high.normalized()))
    var fold=Basis(Quaternion((reach*lower).normalized(),low.normalized()))*reach
    var foot=Basis(Vector3.UP,.143*side)
    var parent=v.bone("Pelvis").basis.orthonormalized()
    Cradle.rotate_joint(v.sk,i,parent.inverse()*reach,k)
    Cradle.rotate_joint(v.sk,j,reach.inverse()*fold,k)
    Cradle.rotate_joint(v.sk,h1,fold.inverse()*foot,k)
    turn(v,"Toe"+suffix,Vector3.ZERO,k)
func plant(v,drop,push,k,adult):
    if k<.001: return
    var waist=Vector3(.0,-drop,-push)
    var retreat=(stride_back(1.)+stride_back(-1.))*.5
    if not adult:
        var spread=(stride_back(-1.)-stride_back(1.))*.5
        waist.y-=spread*spread*1.185
        waist.x+=.021*sin((t-4.48)*6.87)*segment(4.417,4.626,5.537,5.817)
    # Blending two bent knees makes the boot dip through the planks.
    # First interpolate the contact point, then solve the whole leg.
    var boots=[v.bone("FootR").origin,v.bone("FootL").origin]
    var before=v.sk.get_bone_pose_position(0)
    v.sk.set_bone_pose_position(0,before.lerp(v.root_position+waist,k))
    turn(v,"Pelvis",Vector3.ZERO,k)
    for side in [-1.,1.]:
        var ankle=Vector3(side*(.167 if adult else .094),.0867,side*(.083 if adult else .045))
        if not adult:
            var step1=segment(4.416,4.661,4.672,4.888)
            var step2=segment(4.849,5.173,5.181,5.405)
            var step3=segment(5.342,5.542,5.567,5.813)
            ankle.y+=.108*step2 if side>0. else step1*.079+.071*step3
            ankle.z+=retreat-stride_back(side)
            var along=smoothstep(.0,.396,stride_back(side))
            ankle.x+=.103*which*((1.-along)-join)
        leg(v,side,boots[0 if side<.0 else 1].lerp(ankle,k),1.,adult)
func hats():
    var tilt=segment(.951,1.758,4.811,5.573)
    var drift=segment(1.189,1.78,4.886,5.62)
    var up=segment(.728,1.171,5.426,5.768)
    var rebound=.039*sin((t-1.74)*13.45)*segment(1.5,1.771,1.962,2.921)
    var bone=child.sk
    var origin=anchor+Vector3(.009*tilt,-.059*drift+.019*up,-.149*tilt)
    bone.set_bone_pose_position(child.index.Hat,origin)
    turn(child,"Hat",Vector3(-.055-.767*tilt+rebound,-.018,.037*tilt),up)
    mom.sk.set_bone_pose_position(mom.index.Hat,visor+Vector3.UP*.026*join)
    turn(mom,"Hat",Vector3(-.087,.013,-.028),join)
func body():
    var open=segment(.573,1.393,4.331,5.569)
    var brace=segment(1.442,1.839,5.729,6.153)
    var settle=segment(2.879,3.188,3.439,4.691)
    var lift=segment(1.642,1.862,2.034,2.541)
    var up=segment(2.12,2.704,3.772,4.501)
    var tip=segment(.971,1.684,4.79,5.448)
    var squeeze=segment(2.103,2.52,3.739,4.386)
    var hug=.004*cos(4.314*t)
    var bend=.198+.113*lift-.061*up+.045*settle
    var grown=.074+.107*open+.071*lift-.052*up+.028*cos(t*4.)
    var lower=.019+.047*lift-.012*up
    plant(mom,grown,.027*open,open,true)
    plant(child,lower,.0,brace,false)
    # The two chins pass on opposite sides of a shoulder. A last
    # little squeeze is delayed, after the feet have come to rest.
    turn(mom,"Spine",Vector3(bend*.54,-.06*tip,-.148*which*tip),open)
    turn(mom,"Chest",Vector3(bend*.46,.116*tip,-.069*which*tip),open)
    turn(mom,"Neck",Vector3(-.074,-.129*which,-.061*which),tip)
    turn(mom,"Head",Vector3(.116+.117*squeeze,-.323*which,-.046*which),tip)
    turn(child,"Spine",Vector3(.088,hug,-.092*which),tip)
    turn(child,"Chest",Vector3(.073,-.037*which,-.102*which),tip)
    turn(child,"Neck",Vector3(-.041,-.046*which,-.086*which),tip)
    turn(child,"Head",Vector3(-.034+.078*squeeze,-.453*which,-.212*which),tip)
    hats()
    for s in [-1.,1.]:
        around(child,mom,s,false)
        around(mom,child,s,true)
func around(v,other,side,adult):
    var delay=.094 if side<.0 else .0
    var opening=segment(.627+delay,1.417,4.838,5.689) if adult else segment(1.014,1.479,4.747,5.502)
    if opening<.001: return
    var close=segment(1.552+delay,2.082+delay,4.31+delay,4.937+delay)
    var squeeze=segment(2.396,2.842,3.761,4.146)
    var height=1.022 if adult else .79
    var around=.116 if adult else .118
    var width=.072 if adult else .084
    var hand_height=height+.015*side
    var close_in=other.to_global(Vector3(-side*width,hand_height,-around))
    var tap=segment(3.172,3.514,3.666,3.886) if adult and side>0. else .0
    close_in.y+=.024*squeeze+.041*tap
    var dot=v.to_local(close_in)
    var wide=Vector3(.428*side,1.151 if not adult else .978,.231)
    var wrist=wide.lerp(dot,close)
    wrist.x+=.052*side*sin(PI*close)
    wrist.y+=.032*sin(close*PI)
    var grip=Basis(Vector3.RIGHT,-PI*.5)*Basis(Vector3.BACK,-side*close*.897)
    var pad=Vector3(-.022*side,-.068,.017)
    var hinge=Vector3(1.149*side,-.386 if adult else -.592,-.324)
    var target=wrist-grip*pad
    Cradle.solve(v,side,target,grip,hinge,opening)
    if v.index.has("IndexL"):
        var suffix="L" if side>0. else "R"
        v.fingers(side,suffix,.13+.126*close,.071-.03*close)
    if close>.98 and opening>.99:
        var touch=v.to_global(v.bone("HandL" if side>0 else "HandR")*pad)
        palm_gap=maxf(palm_gap,touch.distance_to(close_in))
func step(dt,elapsed):
    t=elapsed
    var launch=clampf(inverse_lerp(.538+.355*(1.-smoothstep(1.31,3.36,span)),1.847,t),.0,1.)
    var run=smoothstep(.0,1.,launch)
    var last=segment(1.532,1.792,1.926,2.312)
    var separate=(stride_back(-1.)+stride_back(1.))*.5
    join=segment(.989,1.584,4.752,5.251)
    var contact=.221+.019*(1.-last)
    var lead=lerpf(span,contact,run)+separate
    var old=child.position
    child.position=at(.103*join,.0,-lead)
    var delta=child.position-old
    var speed=delta.length()/maxf(.0001,dt)
    child.rotation.y=heading-.039*join
    mom.rotation.y=lerp_angle(mom.rotation.y,heading+PI+.042*join,1.-exp(-17.*dt))
    child.target=mom.position+Vector3.UP*1.438
    child.smile_override=segment(1.609,1.988,4.26,4.811)
    mom.target=child.position+Vector3.UP*1.287
    mom.smile_override=segment(2.019,2.456,4.383,4.887)
    child.talk=t>.67 and t<1.18
    mom.talk=t<.634
    child.tick(dt,speed*(1.-smoothstep(1.581,1.879,t)))
    mom.tick(dt,.0)
    body()
    if join>.84:
        for v in [mom,child]:
            v.shrink("Mouth",.001,.001,.001)
            v.shrink("Lip",1.133,1.074)
    if speed>.475 and child.step_side!=0 and stamp<=.0:
        stamp=.096
        g.sound.play("thud",-8.77 if speed>2.7 else -12.4,1.+.048*child.step_side)
    stamp-=dt
    if g.film.once("reunited",1.791):
        g.sound.play("pat",-6.3,.821)
        g.sound.play("flutter",-11.,.91,.156)
    if g.film.once("look_up",4.616): g.sound.play("tinkle",-9.66,1.128)
    h.actual_speed=speed
    h.stepped=0
    h.dipped=false
    RenderingServer.global_shader_parameter_set("girl_position",child.position)
    if join>.99:
        var a=child.to_global(child.bone("Head")*Vector3(.0,.124,-.009))
        var c=mom.to_global(mom.bone("Head")*Vector3(.0,.103,-.012))
        head_gap=minf(head_gap,a.distance_to(c))
    camera()
