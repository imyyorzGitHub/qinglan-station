extends RefCounted
## Keep the little wax tray and the pastry which just changed hands.
## A customer's performance continues in the square after the camera
## goes back to the next order.
const Arm=preload("res://actors/cradle.gd")
const Syrup=preload("res://actors/syrup.gd")
# Offsets on the imported rigs, from Lip to the painted mouth on each
# different face. A shorter chin lowers the mouth relative to the joint.
const MOUTH={
    "pu":Vector3(.0,.0016,.0189),"su":Vector3(.0,-.037,.0064),
    "gu":Vector3(.0,-.0372,-.0034),"lin":Vector3(.0,-.0141,.028)
}
const AT=3.177
const END=5.884
var g
var p
var v
var name=""
var item
var paper
var folds
var stash
var broken
var thread
var smear
var dust=[]
var particles=[]
var grain_clock=.0
var hold_size=1.
var roll=false
var time=.0
var lag=.0
var power=.0
var steam=.0
var heat=.0
var relief=.0
var cold=false
var tasted=false
var chewed=.0
var hot=false
var close=false
var awake=false
var wound=Vector3.ZERO
var crumbs=0
var peak=.0
var mouth_error=.0
var touches=0
var start_faces=[]
var wipe=.0
var wipe_gap=.0
var swipe_at=Vector3.ZERO
var portion=""
var day=0

func setup(game,parcel,attentive):
    g=game
    p=parcel.resident
    v=p.actor
    name=p.name
    day=g.book.day
    close=attentive
    portion=parcel.model
    roll=portion=="Roll"
    hold_size=parcel.hold_size
    item=parcel.pastry
    paper=parcel.paper
    folds=parcel.leaves
    p.snack=self
    # The paper should travel some way past the first turn in the road.
    p.holding=maxf(p.holding,7.851 if attentive else 6.23)
    heat=.327+.157*g.book.warmth+(.031 if roll else .114)
    steam=heat
    lag={"pu":-.107,"su":.033,"gu":.074,"lin":.13}[name]
    hot=heat>.614
    for mesh in item.get_children():
        if mesh is MeshInstance3D:
            start_faces.append(mesh)
            mesh.lod_bias=1.789
    var kit=g.town.kit
    broken=kit.make("Nibbled"+portion,item)
    kit.make("Broken"+portion,broken)
    broken.hide()
    thread=Syrup.make(v)
    smear=kit.make("Drip" if name in ["pu","su"] else "Streusel2",v)
    smear.hide()
    stash=Node3D.new()
    v.item_spot.add_child(stash)
    for j in 6:
        var fleck=kit.make("Streusel"+str(j%3),stash)
        fleck.hide()
        dust.append(fleck)
        particles.append([Vector3.ZERO,Vector3.ZERO,0])
    return self

func fits():
    if p.snack!=self or not is_instance_valid(item) or not is_instance_valid(paper) or v.carry!=paper:return false
    if p.line>=0 or v.seated or p.joining or p.strolling or g.book.day!=day:return false
    if g.crowd.anchored and (v.talk or g.film.partner==name):return false
    return true

func look():
    return v.to_global(lip())

func lip():
    return v.bone("Lip")*MOUTH[name]

func pulse(t,a,b,c,d):
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func audible():
    return close or (g.mode=="field" and g.hero.body.position.distance_to(v.position)<4.76)

func play(cue,volume=.0,bend=1.):
    if audible():g.sound.play(cue,volume-(.0 if close else 9.11),bend)

func age(dt):
    var old=time-lag
    time+=dt
    var t=time-lag
    # Air is useful while the steam is still rising. A roll has a
    # smaller pocket of hot fruit than a pie. There is no change in price.
    if t<AT-.11:
        relief+=minf(dt,.114)*power*(.986 if roll else .759)
        steam=clampf(heat-.108*maxf(.0,t-.416)-relief,.0,1.)
        cold=steam<.261
        hot=steam>.378
    else:steam=move_toward(steam,.0,dt*.34)
    if old<1.417 and t>=1.417:play("tuck",-5.69,1.247)
    if not tasted and t>=AT:
        tasted=true
        if roll:
            play("thin" if p.name=="su" else "sugarroll",-.84,.98 if name=="gu" else 1.09)
            play("icing",-5.71,1.34)
        else:
            play("flaky" if name=="pu" else "crumble" if name=="gu" else "fluted",-.09,1.04 if cold else .934)
        play("jam",-6.47,.967 if roll else 1.144)
        for mesh in start_faces:
            if is_instance_valid(mesh):mesh.hide()
        if broken:broken.show()
    if old<AT+.381 and t>=AT+.381 and hot:
        play("blow",-3.13,1.311 if name=="pu" else .964)
    if old<AT+.954 and t>=AT+.954 and roll:play("crackle",-8.41,1.28)
    if t>=END and not close:
        clear_pose()
        return false
    return true

func clear_pose():
    if p.snack!=self:return
    if awake:
        v.ease=Vector3.ZERO
        v.tea_lean=.0
        v.blow=.0
        v.delight=.0
        v.slow_blink=.0
        v.sharing=.0
        v.wink=.0
        if not v.talk and v.mood in ["surprise","happy","hope"]:v.mood="calm"
        if not g.crowd.anchored:v.target=Vector3.ZERO
        v.smile_override=.0
        v.hat_angle=.0
    awake=false

func finish(put_away=false):
    clear_pose()
    for prop in [stash,thread,smear]:
        if is_instance_valid(prop):prop.queue_free()
    dust.clear()
    if p.snack==self:
        p.snack=null
        if put_away and is_instance_valid(paper) and v.carry==paper:
            v.carry_object()
            p.holding=.0

func prepare():
    var t=time-lag
    if t<.83:return
    awake=true
    var grab=smoothstep(.88,1.364,t)
    var afterward=1.-smoothstep(5.21,5.826,t)
    var sweet=grab*afterward
    var smell=pulse(t,1.016,1.678,1.731,2.187)
    var wind=pulse(t,1.76,2.084,2.36,2.719)
    var take=pulse(t,2.32,2.997,3.251,3.749)
    var chew=pulse(t,3.31,3.685,4.78,5.17)
    var ouch=pulse(t,3.12,3.401,3.663,4.164) if hot else .0
    var bite=sin(17.25*(t-3.371))*chew
    var laugh=pulse(t,3.912,4.423,4.97,5.496)
    var sigh=pulse(t,3.2,3.713,4.341,4.972)
    var curve=.0
    var twist=.0
    var angle=.0
    var heat_puff=wind*clampf(.38+steam*.88,.0,1.)
    var gleam=smell*.147+chew*.311+grab*.072
    match name:
        "pu":
            angle=.107*smell-.118*ouch-.081*chew+.024*bite
            curve=.036*smell-.068*take-.129*ouch+.165*laugh
            twist=.065*wind+.089*ouch-.103*laugh
            heat_puff+=.91*ouch
            gleam+=.831*laugh
            v.hat_angle=-.073*laugh-.142*ouch+.033*chew*sin(14.*t)
        "su":
            curve=-.087*smell+.052*take+.129*sigh
            twist=.043*wind-.066*chew
            angle=.03*smell-.039*chew+.014*bite
            heat_puff+=.52*ouch
            gleam+=.693*sigh+.267*laugh
        "gu":
            curve=-.048*smell+.049*wind-.071*ouch-.07*sigh
            twist=.074*sigh
            angle=.091*smell-.068*ouch+.011*bite
            heat_puff=.51*heat_puff+.43*ouch
            gleam+=.56*laugh
        "lin":
            curve=.073*smell-.116*chew-.032*laugh
            angle=.077*smell+.061*wind+.041*chew+.007*bite
            twist=.034*chew
            heat_puff+=.29*ouch
            gleam+=.818*sigh+.264*laugh
    if hot:gleam*=1.-ouch*.96
    v.ease=Vector3(.158*twist,twist,curve)*sweet
    v.tea_lean=(angle+.051*take)*sweet
    v.sharing=chew
    v.blow=minf(heat_puff,1.)
    v.smile_override=gleam*afterward
    v.slow_blink=clampf(.731*smell+.891*take-.27*wind+.236*chew,.0,1.)
    if name=="pu" and cold:v.wink=pulse(t,4.109,4.293,4.61,4.863)
    v.mood="surprise" if ouch>.13 else ("hope" if 1.89<t and t<2.36 and cold else "calm")
    v.talk=false
    var home=v.to_global(Vector3(.012,1.102-.133*smell+.067*wind+.114*take+.028*ouch,.484))
    var thanks=g.crowd.eye("man") if close else v.to_global(Vector3(.651,1.54,3.54))
    v.target=home.lerp(thanks,smoothstep(3.612,4.37,t))
    if not close and t>4.87:v.target=v.to_global(Vector3(-.53,1.497,3.71))

func direct():
    var t=time-lag
    if t<1.078 or not awake:return
    var hand=v.item_spot
    var scale0=hold_size
    var relax=smoothstep(1.13,1.731,t)*(1.-smoothstep(4.847,5.708,t))
    var sniff=pulse(t,1.296,1.831,1.982,2.467)
    var fond=pulse(t,3.671,4.059,4.713,5.421)
    var jerk=pulse(t,3.304,3.567,3.738,4.096) if hot else .0
    var rise=pulse(t,2.354,3.099,3.222,3.826)
    var approach=smoothstep(2.91,AT+.037,t)
    var turn=pulse(t,3.436,4.191,4.838,5.617)
    var wipe_start=3.841 if name!="lin" else 3.911
    wipe=pulse(t,wipe_start,4.341,4.718,5.286)
    var pinch=pulse(t,2.98,3.142,3.219,3.491)
    var take=pulse(t,2.697,3.009,3.15,3.346)
    var press=pulse(t,3.061,3.197,3.302,3.546)
    var air=pulse(t,1.931,2.237,2.415,2.789)
    var gaze=v.bone("Lip").basis.orthonormalized()
    var lift=Vector3(.021*cos(2.59*t)+.017*air,.989+.063*sniff+.038*air-.033*jerk-.076*fond,.324+.046*jerk+.039*fond)
    var point=lip()
    var swing=1. if name=="su" else -1.
    var back=Vector3(.053*turn,.939+.051*turn,.318-.017*turn)
    var after=smoothstep(3.671,4.732,t)
    lift.x+=.093*turn
    var flat=Basis.from_euler(Vector3(-.097-.14*sniff+.236*turn,.017+.067*sin(3.17*t)+1.107*turn,.027*sin(t*3.11)+.097*jerk+.119*swing*turn))
    var pitch_gaze=Basis.from_euler(Vector3(.025+.094*rise-.054*(1.-approach),.013,.061))
    var toward=Vector3(-.004, .054 if roll else .051,-(.088 if roll else .117)+(.026 if roll else .034)*approach)
    toward.y*=1.-(.32 if roll else .146)*pinch
    var support=point-pitch_gaze*toward*scale0
    var pose=Transform3D(flat.slerp(pitch_gaze,rise),lift.lerp(back,after).lerp(support,rise))
    pose.origin.z=clampf(pose.origin.z,.15,.382)
    if relax>.0:
        hand.transform=hand.transform.interpolate_with(pose,relax)
        Arm.put(v,hand.transform,portion,scale0,1.)
        for sign_of_hand in [-1.,1.]:
            var left=sign_of_hand>.0
            var suffix="L" if left else "R"
            v.fingers(sign_of_hand,suffix,.149+.216*rise+.041*fond,.038)
            if relax>.995:
                var centre=v.bone("Hand"+suffix)*Vector3(-.022*sign_of_hand,-.046,.009)
                var aim=hand.transform*(Vector3(sign_of_hand*.041,-.007 if roll else .002,-.012)*scale0)
                peak=maxf(peak,centre.distance_to(aim)*v.scale.x)
        if wipe>.0:brush(t,gaze,point)
    var peel=pulse(t,.987,1.667,4.628,5.519)
    for i in folds.size():
        var base=.269+.027*cos(t*5.9+i)*relax
        var wing=[.184,.413,1.554,.377][i]*peel
        if i in [1,3]:wing+=turn*.597
        folds[i].rotation.x=base+wing
    item.scale.y=1.-(.32 if roll else .146)*pinch
    item.scale.x=1.+.042*pinch
    item.position.y=.003+.006*rise
    var jaw=sin((t-3.328)*15.741)
    chewed=pulse(t,3.286,3.497,4.636,5.171)
    if v.portrait and (take>.0 or press>.0 or chewed>.0):
        var opened=maxf(v.jaw*(1.-press),take*.893+chewed*(.163+.149*jaw))
        v.portrait.set_shader_parameter("expression",Vector4(opened,maxf(v.pursed,chewed*.466),v.startled,v.focused))
    if rise>.997 and pinch>.989:
        mouth_error=maxf(mouth_error,(hand.transform*(toward*scale0)).distance_to(point)*v.scale.x)
        touches+=1
    wound=item.to_global(Vector3(-.01,.052,-.048 if roll else -.067))
    effect(t-AT,gaze)

func brush(t,gaze,point):
    var upper=Vector3(.018,-.067,.036)
    var swing=smoothstep(4.369,4.761,t)
    var face=Basis(Vector3.FORWARD,Vector3.LEFT,Vector3.UP)
    var palm=gaze*Basis(Vector3.UP,-.33+.784*swing)*Basis(Vector3.BACK,.107+.178*swing)*face
    var wipe_mark=point+gaze*Vector3(.018-.079*swing,.0+.012*sin(swing*PI),.003+.014*swing)
    var target=wipe_mark-palm*upper
    var idle=v.bone("HandR")
    var where=idle.origin.lerp(target,wipe)
    where.x-=.377*wipe*(1.-wipe)
    where.z+=.126*wipe*(1.-wipe)
    var normal=idle.basis.orthonormalized().slerp(palm,wipe)
    Arm.solve(v,-1.,where,normal,Vector3(-.832,-.92,-.397),1.)
    v.fingers(-1.,"R",.189+.646*wipe,.028)
    swipe_at=v.to_global(v.bone("HandR")*upper)
    if wipe>.999:wipe_gap=maxf(wipe_gap,swipe_at.distance_to(v.to_global(wipe_mark)))

func effect(t,gaze):
    if not is_instance_valid(stash):return
    var lip_at=look()
    var jam=t>.012 and t<.452
    if jam and (cold or roll):
        var thread0=lip_at.lerp(wound,smoothstep(.261,.452,t))
        var width=lerpf(.0031,.0006,smoothstep(.112,.461,t))
        Syrup.pour(thread,thread0,wound,width)
    else:thread.hide()
    var mark=pulse(t,.024,.211,1.214,1.464)
    if not cold:mark*=.534
    smear.visible=mark>.01
    if smear.visible:
        var pick=.022 if name=="pu" else .0249
        var cheek=lip_at+v.global_basis*gaze*Vector3(-pick-smoothstep(1.287,1.457,t)*.026,.0047,-.002)
        smear.global_position=cheek
        smear.rotation=Vector3(-.162,.217,.462)
        smear.scale=Vector3.ONE*(1.057 if name=="pu" else .94)*mark
    if t>.0:flakes(t)

func flakes(t):
    # Integrate in the paper's moving frame. The lower flap catches the
    # falling flakes. They bounce once or twice before coming to rest.
    var gravity=paper.global_basis.inverse()*Vector3.DOWN*9.81
    for i in dust.size():
        var fleck=dust[i]
        var d=t-i*.015
        if d<=.0:continue
        var state=particles[i]
        if state[2]>=2:continue
        var sign_x=sin(2.795*i)
        if not fleck.visible:
            fleck.show()
            state[0]=paper.to_local(wound)+Vector3(.017*sign_x,.012,-.016)
            state[1]=Vector3(sign_x*.206,.161+.142*sin(5.427*i),-.149-.066*cos(2.623*i))
            fleck.scale=Vector3.ONE*(.861+.325*cos(i*4.613))
            fleck.rotation=Vector3(i,-i*.61,.0)
        var pos:Vector3=state[0]
        var vel:Vector3=state[1]
        var interval=minf(d,t-grain_clock)
        while interval>0. and state[2]<2:
            var dt=minf(interval,1./179.)
            vel+=gravity*dt
            pos+=vel*dt
            fleck.rotation+=Vector3(9.66,13.18,-14.93)*dt
            if pos.z<-.111:
                pos.z=-.111
                vel.z=absf(vel.z)*.341
            if pos.y<=.0061:
                pos.y=.0061
                vel*=Vector3(.481,-.227,.643)
                state[2]+=1
                if state[2]==2:crumbs+=1
            interval-=dt
        state[0]=pos
        state[1]=vel
        fleck.global_position=paper.to_global(pos)
    grain_clock=t
