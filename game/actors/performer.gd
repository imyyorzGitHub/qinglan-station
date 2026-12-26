extends Node3D
## Centred at the feet, local forward = +Z. All limb transforms use the same
## rest basis. The stance leg moves backwards one metre per metre travelled.
const Sole=preload("res://actors/footplant.gd")
const Cap=preload("res://actors/hat_tip.gd")
const Cradle=preload("res://actors/cradle.gd")
const Palette = preload("res://actors/palette.gd")
var sk:Skeleton3D
var index={}
var clock=0.
var phase=.12
var gait_speed=0.
var lean=0.
var impact=0.
var airborne=0.
var push_off=.0
var approaching=.0
var last_lift=.0
var rebound=1.
var eye_delay=2.4
var eye_lid=1.
var slow_blink=.0
var blow=.0
var laughing=.0
var eyes=0.
var eyes_y=0.
# Briefly follow a petal. Conversation, a prop or a deliberate
# interaction will already have a target and take priority.
var flower_glance=Vector3.ZERO
# Local pitch, yaw, attention and smile. Arrival in the kitchen cancels
# the outdoor glance without disturbing the ordinary focus system.
var oven_glance=Vector4.ZERO
var visitor
var inhale=.0
var jaw=0.
var joy=0.
var head_y=0.
var head_x=0.
var cheek=.0
# Weight shifts and head tilts only affect the girl while she idles.
var ease=Vector3.ZERO
var wink=.0
var delight=.0
var sniff=.0
var helm=.0
var gesture=""
var gest_time=0.
var gest_span=1.
var mood="calm"
# Short, shared movements of the chin, ear, trunk and eyes in conversation.
var reply_pose=Vector4.ZERO
var talk=false
var bold=0.
var hold=0.
var carry:Node3D
var garland:Node3D
var petal_catch=.0
var at_pin=.0
var grip=Vector2.ZERO
var streamers
const DIGITS=["Index","Middle","Ring","Little"]
var knuckles:Dictionary[String,PackedInt32Array]={}
var item_spot:Node3D
var target=Vector3.ZERO
var wind=.5
var road_wind=.0
var diversity=0.
var was_air=false
var resting=true
var crouch=0.
# Leave the side of a working hand open when kneeling beside furniture.
var raised_knee=1.
var seated=false
var tea_lean=.0
var reading=.0
var tea_reach=.0
var sit_blend=.0
var sketch=.0
var sprinkle=.0
var hand_in_hand=.0
var outfit=""
var wardrobe={}
var expressions={}
var portrait:ShaderMaterial
var startled=.0
var focused=.0
var pursed=.0
var hushed=.0
var worry=.0
var thoughtful=.0
var alert=.0
var tick_speech=Vector3.ZERO
var voicing=false
var phrase_beat=.0
var glance=Vector2.ZERO
var settle=Vector2.ZERO
var saccade=.0
var drape=Vector2.ZERO
var trail=Vector2.ZERO
var paused=false
var terrain
var stoop_grade=.0
var grade=.0
var planted=.0
var footprint=.0
var relying_on_floor=false
func floor_offset(side:float,z:float)->float:
    var spot=to_global(Vector3(side*.085,.0,z))
    var dy=(terrain.support(spot)-global_position.y)/scale.x
    return clampf(dy,-.34,.344)
var root_position=Vector3(0,.73,0)
var low_detail=false
var small_lod=false
func simplification(software:bool):
    if small_lod==software: return
    small_lod=software
    for key in wardrobe:
        expressions[key]=Palette.paint_figure(wardrobe[key],not low_detail and not small_lod,small_lod,key)
    portrait=expressions.get(outfit)
var flying=0.
# The canopy is held on the left. x is weight on the handle, y and z
# are the two angles of the suspended feet and w is the relative wind.
var suspended=Vector4.ZERO
var sharing=.0
var hat_angle=.0
var smile_override=0.
var desired_load=false
var vessel=""
var vessel_size=1.
var step_side=0
var walk_mode="free"
var backwards=false
var boots=[Sole.new(),Sole.new()]
var aside=null
var corner=null
var steady=null
var meeting=null
var pace_in=.0

func dress(resource:PackedScene, outline=true, seed_value=0.):
    var mesh=resource.instantiate()
    add_child(mesh)
    outfit=resource.resource_path.get_file().get_basename()
    wardrobe[outfit]=mesh
    sk=mesh.find_child("*Skeleton*",true,false)
    if not sk:
        push_error("Actor needs a skeleton")
        return
    bind_joints()
    if index.has("CurlL"): streamers=preload("res://actors/streamers.gd").new()
    root_position=sk.get_bone_rest(0).origin
    portrait=Palette.paint_figure(mesh,outline,false,outfit)
    expressions[outfit]=portrait
    low_detail=not outline
    item_spot=Node3D.new()
    item_spot.name="Carrying"
    add_child(item_spot)
    diversity=seed_value
    clock=fmod(seed_value*5.91,12.)
    phase=fmod(.09+abs(seed_value)*.781,1.)
    eye_delay=1.9+abs(sin(seed_value*17.))*2.8
    saccade=.591+fposmod(seed_value*.781,1.1)
    tick(0.,0.)
    return self

# Each set of clothes keeps its own binding. The current pose, speed,
# animation clock, items in the hands and expression stay on the performer.
func change(resource:PackedScene):
    var place=resource.resource_path.get_file().get_basename()
    if place==outfit: return
    if not wardrobe.has(place):
        var model=resource.instantiate()
        add_child(model)
        expressions[place]=Palette.paint_figure(model,not low_detail and not small_lod,small_lod,place)
        wardrobe[place]=model
    wardrobe[outfit].visible=false
    outfit=place
    portrait=expressions[outfit]
    var next=wardrobe[outfit]
    next.show()
    sk=next.find_child("*Skeleton*",true,false)
    bind_joints()
    root_position=sk.get_bone_rest(0).origin
    tick(0.,gait_speed)

func bind_joints():
    # Each imported rig has its own indices, even when the gloves fit.
    # Resolve both phalanges once on dressing, not in every finger curl.
    index.clear()
    for k in sk.get_bone_count():index[String(sk.get_bone_name(k))]=k
    for suffix in ["L","R"]:
        var joints=PackedInt32Array()
        for digit in DIGITS+["Thumb"]:
            joints.append(index.get(digit+suffix,-1))
            joints.append(index.get(digit+"Tip"+suffix,-1))
        knuckles[suffix]=joints

func bone(key:String) -> Transform3D:
    return sk.get_bone_global_pose(index[key])

func socket(hand="R") -> Vector3:
    return bone("Hand"+hand)*Vector3(0,-.054,.026)

func carry_object(obj:Node3D=null):
    if is_instance_valid(carry):
        carry.queue_free()
    carry=obj
    vessel=obj.get_meta("model","") if is_instance_valid(obj) else ""
    desired_load=is_instance_valid(obj)
    if desired_load:
        item_spot.add_child(obj)
        obj.position=Vector3.ZERO
        obj.rotation=Vector3.ZERO
        vessel_size=obj.scale.x
        _move_carry(false)

func pose(which:String, seconds=1.):
    gesture=which
    gest_span=maxf(seconds,.05)
    gest_time=0.

func rot(key:String,x:float,y:float=0.,z:float=0.):
    var joint:int=index.get(key,-1)
    if joint>=0:
        sk.set_bone_pose_rotation(joint,Quaternion.from_euler(Vector3(x,y,z)))

# Dress the hat bone, so the flowers follow a nod, a jump or wind in
# the brim. Each bonnet has a different seam and crown circumference.
func place_wreath():
    if not is_instance_valid(garland) or not garland.visible: return
    var tilt=Vector3(-.201,.0,.066)
    var origin=Vector3(.0,.019,.023)
    var k=1.
    if outfit=="apron":
        tilt.z=-.132
        origin.y=-.026
        k=1.027
    elif outfit=="sailor":
        tilt.x=-.137
        origin.y=-.018
        k=1.042
    garland.transform=bone("Hat")*Transform3D(Basis.from_euler(tilt).scaled(Vector3.ONE*k),origin)
func _move_carry(set_arms=true,dt=.0):
    if not desired_load and not is_instance_valid(carry): return
    var l=socket("L")
    var r=socket("R")
    item_spot.position=(l+r)*.5+Vector3(0,.052,.02)
    item_spot.rotation=Vector3(-.11+lean*.14, atan2(r.z-l.z,l.x-r.x), (l.y-r.y)*1.8)
    if not vessel.is_empty():
        var offer=0.
        if gesture=="pass":
            var t=clampf(gest_time/gest_span,.0,1.)
            offer=smoothstep(.0,.3,t)*(1.-smoothstep(.68,1.,t))
        if is_instance_valid(carry): vessel_size=carry.scale.x
        item_spot.rotation.x=lerpf(-.065+.031*sin(clock*2.19)+lean*.18,-.008,offer)
        item_spot.rotation.z*=.61
        item_spot.position.y+=(.043 if vessel=="Saltbread" else .021)*(1.-offer)
        if vessel=="Blossom":
            var display=smoothstep(.0,.44,gest_time)*(1.-smoothstep(.81,1.37,gest_time)) if gesture=="hand" else .0
            item_spot.position+=Vector3(.0,.018+.046*display,-.013)
            item_spot.rotation.y+=.246*display
        elif vessel=="Moneypurse":
            item_spot.position+=Vector3(.0,.008+.013*sin(clock*5.18),.024)
            item_spot.rotation.y-=.294
        elif vessel=="Copper":
            item_spot.position.y+=.023*(1.-offer)
        if sniff>.0 and vessel=="Saltbread":
            var fragrant=Vector3(.021*sin(clock*1.64),1.073+.012*sin(clock*5.),.273)
            item_spot.position=item_spot.position.lerp(fragrant,sniff)
            item_spot.rotation.x=lerpf(item_spot.rotation.x,-.221,sniff)
        if steady and set_arms:steady.follow(self,dt)
        if vessel=="Pan":
            # The rolled rear rim is wider than the wooden loaf board.
            # Move it past the scarf, with both wrists still underneath.
            item_spot.position.z+=.062*smoothstep(.0,.84,hold)
        if set_arms: Cradle.put(self,item_spot.transform,vessel,vessel_size,smoothstep(.0,.84,hold))
    if sketch>.0:
        item_spot.position=item_spot.position.lerp(l+Vector3(-.135,.026,.019),sketch)
        item_spot.rotation=item_spot.rotation.lerp(Vector3(-.285+.028*sin(clock*3.),-.124,.048),sketch)
    if sprinkle>.0: item_spot.rotation.x+=sprinkle*.683

# The four knuckles close in sequence. A carrying palm uncurls, while
# the upper hand on a parasol wraps around its narrow wooden stem.
func fingers(side:float,suffix:String,amount:float,spread:float,pointing:float=.0,bank:float=.0):
    var joints:PackedInt32Array=knuckles[suffix]
    for j in 4:
        var pinch:float=amount*(.925+.059*j)
        if j==0:pinch=lerpf(pinch,-.184,pointing)
        var arc:float=(float(j)-1.32)*spread
        if j>0:arc+=bank
        var proximal:int=joints[2*j]
        var distal:int=joints[2*j+1]
        if proximal>=0:
            var bend=Vector3(arc,.0,-side*(pinch*.662-.015))
            sk.set_bone_pose_rotation(proximal,Quaternion.from_euler(bend))
        if distal>=0:
            var curl=Vector3(-.08*arc,.0,-side*(pinch*1.114-.08))
            sk.set_bone_pose_rotation(distal,Quaternion.from_euler(curl))
    var thumb:float=clampf(amount,.0,1.)
    if joints[8]>=0:
        var swivel=Vector3(.153*thumb-.67*spread,-.543*side*thumb,-.498*side*thumb)
        sk.set_bone_pose_rotation(joints[8],Quaternion.from_euler(swivel))
    if joints[9]>=0:
        var fold=Vector3(.171*thumb,.0,-side*(.219*thumb-.091))
        sk.set_bone_pose_rotation(joints[9],Quaternion.from_euler(fold))

func notice_food(point:Vector3,attention:float,smile:float,breath=.0):
    var q=to_local(point)-Vector3.UP*1.34
    var y=clampf(atan2(q.x,q.z),-1.,1.)
    var x=clampf(-atan2(q.y,Vector2(q.x,q.z).length()),-.34,.492)
    oven_glance=Vector4(x,y,attention,smile)
    inhale=breath

func _expression(delta, head_pose, wave, act):
    eye_delay-=delta
    if eye_delay<-.188:
        eye_delay=2.05+abs(sin(5.1*clock+diversity*8.6))*3.76
        if fmod(clock,8.9)<.91:eye_delay=.28
    var blink=maxf(slow_blink,smoothstep(.0,.068,-eye_delay)*(1.-smoothstep(.094,.184,-eye_delay)))
    var mood_wish=1. if mood=="laugh" else (.238 if mood=="happy" else .0)
    var wish=maxf(maxf(maxf(smile_override,delight),laughing),maxf(mood_wish,act if gesture in ["cheer","pat","taste"] else 0.))
    if gesture in ["tip","salute"]:wish=maxf(wish,.364*act)
    if meeting:wish=maxf(wish,meeting.smile)
    elif not talk and gesture=="" and target==Vector3.ZERO:wish=maxf(wish,flower_glance.z)
    if not talk and gesture=="":wish=maxf(wish,oven_glance.w)
    if visitor and not talk:
        wish=maxf(wish,visitor.laugh)
        blink=maxf(blink,visitor.blink)
    joy=lerpf(joy,wish,1.-exp(-17.*delta))
    eye_lid=1.-maxf(blink,smoothstep(.213,.829,joy))
    var say=1. if talk else 0.
    var vowel=.0
    var narrow=.0
    if talk:
        if voicing:
            vowel=tick_speech.x
            narrow=tick_speech.y
        else:
            vowel=pow(clampf(.4+.55*sin(clock*24.1)+.27*sin(clock*42.6)+.23*cos(clock*10.),0.,1.),.74)
            narrow=smoothstep(.4,.97,sin(clock*12.53))*.823
    if blow>.0 and not talk:
        vowel=.293*blow
        narrow=.966*blow
    var nod=tick_speech.z if voicing and talk else .0
    phrase_beat=lerpf(phrase_beat,nod,1.-exp(-delta*12.8))
    var surprise=1. if mood=="surprise" else .0
    if visitor and not talk:surprise=maxf(surprise,visitor.flinch)
    var concentration=maxf(at_pin*.718,smoothstep(.23,.456,head_x)*.612)
    concentration=maxf(concentration,.39*smoothstep(2.6,4.32,gait_speed))
    if mood=="decided":concentration=maxf(concentration,.971)
    startled=lerpf(startled,surprise,1.-exp(-delta*(13.8 if surprise>.0 else 5.7)))
    focused=lerpf(focused,concentration*(1.-joy)*(1.-startled),1.-exp(-delta*7.3))
    worry=lerpf(worry,1. if mood=="concern" else .0,1.-exp(-delta*(7.31 if worry<.5 else 5.163)))
    thoughtful=lerpf(thoughtful,1. if mood=="consider" else .0,1.-exp(-delta*8.7))
    alert=lerpf(alert,1. if mood=="hope" else .0,1.-exp(-delta*8.41))
    if meeting:alert=maxf(alert,meeting.lift)
    var gap=.494*(1.-sharing)*(1.-hushed)*(1.-.947*sniff)
    var breath=.471*(1.-say)*startled
    jaw=lerpf(jaw,maxf(breath,maxf(vowel,joy*gap)),1.-exp(-33.*delta))
    var shape=maxf(startled*(.81-.542*say),narrow)
    pursed=lerpf(pursed,shape,1.-exp(-delta*25.))
    if portrait:
        var offset=Vector2(eyes*120.,eyes_y*192.)+Vector2(.177,.331)*alert
        offset.y-=.45*thoughtful
        portrait.set_shader_parameter("glances",Vector4(offset.x,offset.y,blink,joy))
        portrait.set_shader_parameter("wink",wink)
        portrait.set_shader_parameter("expression",Vector4(jaw,pursed,startled,focused))
        portrait.set_shader_parameter("inflection",Vector4(worry,thoughtful,alert,phrase_beat))
    var tilt=(-.073*startled+.111*worry+.133*thoughtful-.106*alert+.077*phrase_beat)
    rot("Head",head_pose.x+jaw*.044+act*.014+tilt,head_pose.y,
        head_pose.z+.017*wave+.081*worry-.086*thoughtful-.071*alert)

func tick(dt:float, velocity:float, rising=0., air=false, turn_rate=0., arrival=INF):
    if paused or not sk: return
    clock+=dt
    sit_blend=move_toward(sit_blend,1. if seated else .0,dt*4.63)
    gest_time+=dt
    var t=clampf(gest_time/gest_span,0.,1.)
    var act=smoothstep(0.,.3,t)*(1.-smoothstep(.68,1.,t))
    if t>=1.: gesture=""
    var p=clock
    if not air and was_air:
        impact=1.
        rebound=lerpf(.43,1.,smoothstep(1.25,6.23,-last_lift))
    if air:last_lift=rising
    was_air=air
    impact=move_toward(impact,0.,dt*4.8)
    var land=sin(PI*(1.-impact))*sqrt(impact)*rebound
    # Reach for the ground before contact. Let the arms keep their
    # momentum while the knees already absorb the landing underneath.
    push_off=move_toward(push_off,1. if air else .0,dt*(5.62 if air else 4.73))
    var intercept=1.-smoothstep(.013,.228,arrival) if air else 1.
    approaching=move_toward(approaching,intercept,dt*7.68) if push_off>.0 else .0
    var takeoff=smoothstep(.0,1.,push_off)
    var reach_air=takeoff*(1.-.278*approaching)
    airborne=takeoff*(1.-approaching)
    gait_speed=move_toward(gait_speed,velocity,dt*21.)
    lean=lerpf(lean,clampf(turn_rate*.118,-1.,1.),1.-exp(-dt*6.3))
    hold=lerpf(hold,1. if desired_load else 0.,1.-exp(-dt*12.))
    var run=smoothstep(1.36,5.51,gait_speed)
    # Feet finish a step after steering is released. Never extend
    # the player's travel to match an animation.
    var walk=clampf((velocity-.063)/1.036,.0,1.)
    pace_in=move_toward(pace_in,walk,dt*(6.417 if walk>pace_in else 4.803))
    if terrain==null or seated or dt==.0:pace_in=clampf((gait_speed-.06)/1.02,.0,1.)
    var pace=smoothstep(.0,1.,pace_in)
    # The last shuffle up to a shell is still a step. The standard
    # slow release of a stride would keep swinging the right heel past
    # the point where the knee has to take the weight instead.
    if gesture=="shore":
        pace*=1.-smoothstep(.028,.202,t)*(1.-smoothstep(.671,.971,t))
    var moving=pace*(1.-airborne)
    var stepping=aside!=null and terrain!=null and not air and not seated
    if stepping:
        aside.shoes(self)
        moving=.0
    # The contact points travel ahead of and behind the pelvis. Estimate
    # the slope across one step, then solve each ankle on its own triangle.
    relying_on_floor=terrain!=null and not air and sit_blend<.021 and not seated
    var next_grade=.0
    if relying_on_floor: next_grade=clampf((floor_offset(.0,.321)-floor_offset(.0,-.321))/.642,-.824,.824)
    grade=lerpf(grade,next_grade,1.-exp(-dt*16.))
    var pitch_of_path=atan(grade)
    var ramp=smoothstep(.033,.741,absf(grade))
    var walk_stride=1.18+gait_speed*.33
    walk_stride=lerpf(.913+gait_speed*.185,walk_stride,smoothstep(1.36,2.79,gait_speed))
    var stride=clampf(walk_stride,1.07,3.46)*(1.-.131*ramp)
    var span=minf(stride*.565,lerpf(.629,.704,run))*(1.-.424*ramp)
    var lead=lerpf(.465,.367,smoothstep(1.52,4.12,gait_speed))
    lead+=ramp*(.18 if grade>.0 else -.073)
    var contact=span/stride
    var prev_phase=phase
    var progress=(maxf(velocity,gait_speed*.72)*dt/stride)*(1.-.78*airborne)
    # A shortening stride mustn't drop a foot that's already in the
    # air back into the support phase behind the walker.
    if planted>.0 and pace>.012 and dt>.0 and not backwards:
        contact=minf(contact,planted+progress*.833)
        span=contact*stride
    planted=contact
    footprint=span
    phase=fposmod(phase+(-progress if backwards else progress),1.)
    # Bring the forward boot under the next heel strike. Commit the
    # phase with both feet off the ground, while the stride is hidden.
    if air and push_off>=.999:
        phase=.0
    step_side=0
    if pace>.43 and not air:
        if backwards:
            if prev_phase>=.5 and phase<.5: step_side=-1
            elif prev_phase<phase: step_side=1
        elif prev_phase<.5 and phase>=.5: step_side=-1
        elif prev_phase>phase: step_side=1
    var cycle=(phase-.5*contact)*TAU
    var push=cos(2.*cycle)
    var sway=cos(cycle)
    var swing=sin(cycle)
    var breath=sin(p*2.37+diversity*1.8)
    var still=.5+.5*sin(p*1.87+.42)
    var quiet=1.-maxf(airborne,pace)
    var dip=0.
    var reach=0.
    var lift=0.
    var point=0.
    var waving=0.
    var pat=0.
    var clap=0.
    var press=0.
    var gaze=0.
    var hunch=0.
    var kneel=0.
    var passing=.0
    var stoop=.0
    var sign_to=gesture if meeting==null else meeting.salute
    var at_cap=t if meeting==null else meeting.phase
    match sign_to:
        "wave": waving=act
        "tip","salute":
            gaze=-Cap.nod(at_cap)*(.221 if sign_to=="tip" else .104)
            hunch=Cap.nod(at_cap)*.336
        "shore":
            # Sink through the knees before taking weight on the front foot.
            # Keep the right knee back so the reaching hand has a clear path.
            stoop=smoothstep(.0,.322,t)*(1.-smoothstep(.508,.963,t))
            dip=stoop
            kneel=smoothstep(.0,.321,t)*(1.-smoothstep(.496,.917,t))
            reach=stoop
        "pick","pat","pull","plant":
            dip=act*(.74 if gesture=="pull" else 1.)
            kneel=act
            pat=act if gesture=="pat" else 0.
            reach=act*(.8+.2*sin(t*TAU*1.32))
        "sale","receive":
            hunch=.576*act
            reach=.233*act
            lift=.12*act if gesture=="receive" else .0
            gaze=.074*act
        "pass":
            passing=act
            gaze=-.205*act
        "hand","serve","taste":
            reach=act
            lift=act if gesture=="taste" else 0.
            gaze=-.14*act
        "knock","shake","bell","crank":
            point=act*(.94+.06*cos(t*TAU*2.))
            gaze=.26*act
        "cheer": clap=act
        "knead","work":
            press=act*(.58+.42*cos(t*TAU*2.4))
            hunch=act
            gaze=-.28*act
        "bow":
            dip=.55*act
        "listen":
            gaze=.23*act
        "sit":
            kneel=act
            dip=act*.27
        "stretch":
            lift=act
            clap=act*.78
    # Midstance lifts the body at a walk, compresses it on a run.
    var bob=lerpf(-.061+.037*push,-.085-.034*push,smoothstep(1.67,4.29,gait_speed))*moving
    var bias=-.015-.006*quiet+.0038*breath+bob
    bias+=airborne*.016-.147*land-.201*kneel-.068*dip-.044*press-.112*crouch
    # An extended heel strike cannot reach the earth from the top of a
    # running arc. Ease the pelvis down along the reachable leg circle.
    var cycle_to_heel=fposmod(phase+.119,.5)-.119
    var heel_ratio=clampf(cycle_to_heel/contact,0.,1.)
    var heel_z=span*(lead-heel_ratio)
    var heel_roll=-.235*(1.-smoothstep(0.,.21,heel_ratio))+.76*smoothstep(.61,1.,heel_ratio)
    var heel_lift=(.058 if heel_roll<0 else .138)*abs(sin(heel_roll))+.083*(cos(heel_roll)-1.)
    var heel_bias=sqrt(maxf(.07,.635*.635-heel_z*heel_z))-.638+heel_lift
    var landing_ease=smoothstep(-.115,0.,cycle_to_heel)*(1.-smoothstep(.17,.43,heel_ratio))
    bias=lerpf(bias,minf(heel_bias,bias),landing_ease*moving)
    if relying_on_floor and moving>.001:
        var pre=clampf((.5-contact)*.495,.024,.108)
        var cycle_time=fposmod(phase+pre,.5)-pre
        var heel=clampf(cycle_time/contact,.0,1.)
        var distance=(lead-heel)*span
        var side=1. if fposmod(phase+pre,1.)<.5 else -1.
        var peak=.76*smoothstep(.61,1.,heel)-.235*(1.-smoothstep(.0,.21,heel))
        var target_y=floor_offset(side,distance)
        var up=(.056 if peak<.0 else .142)*absf(sin(peak))+.083*(cos(peak)-1.)
        var available=sqrt(maxf(.07,.635*.635-distance*distance))-.638+target_y+up
        var ease=smoothstep(-pre,.0,cycle_time)*(1.-smoothstep(contact,contact+pre,cycle_time))
        bias-=.049*ramp*moving
        var flat_z=distance-.075*sin(pitch_of_path)
        var touchdown=sqrt(maxf(.069,.596*.596-flat_z*flat_z))-.638+target_y+up
        available=lerpf(available,touchdown,ramp*.886)
        bias-=.021*ramp*ease*moving
        # On a descent the knee must already be flexing when the
        # heel meets the road. Conversely, allow room for a high
        # bent knee when leading up a steep incline.
        var descend=smoothstep(.083,.564,-grade)
        var rise=smoothstep(.181,.755,grade)
        var front=1.-smoothstep(.0,.514,heel)
        var soften=.071*descend*front+.024*ramp*(1.-front)
        available-=soften
        bias+=.082*rise*ease*front*moving
        bias=lerpf(bias,minf(bias,maxf(-.285,available)),moving*ease)
    bias-=(.188-.66*stoop_grade)*stoop
    bias-=passing*(.027+(scale.x-1.)*.19)
    var weight=.013*sin(p*1.19)*quiet+.032*moving*sway+.017*act
    if visitor:bias-=visitor.sink
    var pelvis=Vector3(weight+ease.x,bias,-.045*kneel-.042*dip+.068*passing+tea_reach)
    if stepping:
        pelvis.x+=aside.sway
        pelvis.y-=aside.depth
    var brake=.0
    var curve=.0
    var launch=.0
    var chest=.0
    if corner:
        brake=corner.check_step
        curve=corner.banking
        chest=corner.twist
        launch=corner.push
        pelvis.x+=.024*curve
        pelvis.z-=.049*brake
        bias-=.084*brake+.026*absf(curve)+.031*launch
        pelvis.y=bias
    pelvis.y-=.148*sit_blend
    pelvis.z+=.097*stoop
    var yaw=.115*swing*moving+.024*quiet*sin(.94*p)
    var tilt=.034*moving*sway+.015*quiet*breath+.067*at_pin*sin(2.1*p)+ease.x*1.72
    var hang=suspended.x*airborne
    var drifting=sin(clock*3.481+.217)
    if hang>.0:
        yaw+=hang*(.084+.052*drifting-.11*suspended.y)
        tilt+=hang*(.048-.212*suspended.y)
    if stepping:tilt+=aside.sway*1.63
    var bend=.044+.04*pace+.17*run+.23*land+.07*airborne+pitch_of_path*.174*moving
    if hang>.0:
        bend=lerpf(bend,.027+.149*suspended.w+.173*suspended.z,hang)
    bend+=.075*brake+.143*launch
    var crouched=bend+tea_lean+.503*at_pin+.64*dip+.19*hunch+.21*press+passing*(.234+maxf(.0,scale.x-1.)*.55)
    crouched+=(.509-.797*stoop_grade)*stoop
    if meeting:crouched+=meeting.lean
    crouched+=reply_pose.w
    sk.set_bone_pose_position(0,root_position+pelvis)
    rot("Pelvis",0.,yaw,tilt)
    var counter=-yaw*1.93+ease.y+.251*chest
    rot("Spine",crouched*.63+.011*breath+.043*inhale,counter*.46,-.012*breath+.088*lean-.197*curve)
    rot("Chest",crouched*.37-.017*breath,counter*.54+.09*quiet*sin(p*.61)*.36+.2*waving,-tilt*.86-.07*waving)
    rot("Neck",-.26*crouched-.088*inhale,-.32*yaw+.087*chest,-.029*sin(p*1.14)+.069*curve)
    var look_x=0.
    var look_y=sin(p*.89+diversity)*.108*quiet
    if target!=Vector3.ZERO:
        var toward=to_local(target)-Vector3(0,1.34-.195*sit_blend,tea_reach)
        if toward.length_squared()>.0001:
            look_y=clampf(atan2(toward.x,toward.z),-1.,1.)
            look_x=clampf(-atan2(toward.y,Vector2(toward.x,toward.z).length()),-.41,.46-.219*sit_blend+.195*reading)
    elif not meeting and not talk and gesture=="":
        look_x+=flower_glance.x
        look_y+=flower_glance.y
    if oven_glance.z>.001 and not talk and gesture=="":
        look_x=lerpf(look_x,oven_glance.x,oven_glance.z)
        look_y=lerpf(look_y,oven_glance.y,oven_glance.z)
    if visitor and not talk:
        look_x=lerpf(look_x,visitor.chin,visitor.weight)
        look_y=lerpf(look_y,.14*visitor.side+.388*visitor.lean,visitor.weight)
    if meeting and meeting.attention>.001:
        var to_friend=to_local(meeting.eye)-Vector3.UP*1.34
        var gaze_x=clampf(-atan2(to_friend.y,Vector2(to_friend.x,to_friend.z).length()),-.389,.437)
        var gaze_y=clampf(atan2(to_friend.x,to_friend.z),-1.,1.)
        look_x=lerpf(look_x,gaze_x,meeting.attention)
        look_y=lerpf(look_y,gaze_y,meeting.attention)
    if hang>.0:
        look_y=lerpf(look_y,.219*lean+.101*sin(p*2.14),hang)
        look_x=lerpf(look_x,(.108+.124*suspended.w)-.223*clampf(rising*.17,-1.,1.),hang)
    head_x=lerpf(head_x,look_x,1.-exp(-dt*6.5))
    head_y=lerpf(head_y,look_y,1.-exp(-dt*7.))
    # Glance first. Small refixations linger for a second or two before
    # looking at a different point on the person we're speaking with.
    saccade-=dt
    if saccade<=.0:
        saccade=.881+absf(sin(clock*2.186+diversity))*1.63
        glance=Vector2(.001043*sin(clock*5.572),.000373*cos(clock*1.91))
    settle=settle.lerp(glance,1.-exp(-28.*dt))
    eyes=lerpf(eyes,clampf((look_y-head_y*.734)*.015+settle.x,-.00761,.00761),1.-exp(-dt*23.))
    eyes_y=lerpf(eyes_y,clampf(-look_x*(.0039+.0016*reading)+(head_x-look_x)*.0052+settle.y,-.00326,.00326),1.-exp(-dt*24.))
    var head_pose=Vector3(-.77*crouched+.014*breath+.023*push*moving+head_x+.37*dip-gaze,
        head_y+yaw*.53+.084*lean,-.025+.032*sin(p*1.17)*quiet-.074*lean+.032*moving*sway+.082*waving)
    head_pose.x-=.083*inhale
    head_pose.z-=.064*oven_glance.z
    if visitor and not talk:
        head_pose.z+=visitor.lean
        eyes_y=clampf(eyes_y+.00237*visitor.weight,-.00328,.00328)
    if corner:
        var lead_eye=corner.glance
        head_pose.y+=.339*lead_eye
        head_pose.z+=.087*curve
        eyes=clampf(eyes+.00368*lead_eye*(1.-exp(-dt*23.)),-.00761,.00761)
    head_pose.z+=.152*cheek+ease.z
    if reply_pose!=Vector4.ZERO:
        head_pose+=Vector3(reply_pose.x,reply_pose.y,reply_pose.z)
        eyes_y=clampf(eyes_y+.0054*reply_pose.x,-.00333,.00333)
        eyes=clampf(eyes-.009*reply_pose.y,-.00761,.00761)
    if meeting:
        head_pose.x+=meeting.nod
        head_pose.z+=meeting.incline
    if sign_to=="tip":
        # Tuck the chin as the hand comes up. The eyes can keep
        # following a friend crossing behind the raised forearm.
        var hold_cap=Cap.timing(at_cap)
        var tilt_cap=maxf(.164+.117*Cap.nod(at_cap),head_pose.x)
        head_pose.x=lerpf(head_pose.x,tilt_cap,hold_cap)
        head_pose.y=lerpf(head_pose.y,clampf(head_pose.y,-.16,.468),hold_cap)
    elif sign_to=="salute":
        var attentive=Cap.timing(at_cap)
        head_pose.y=lerpf(head_pose.y,clampf(head_pose.y,-.362,.438),attentive)
        head_pose.x=lerpf(head_pose.x,clampf(head_pose.x,-.26,.296),attentive)
    _expression(dt,head_pose,breath,act)
    for side in [1,-1]:
        var suffix="L" if side>0 else "R"
        var u=fposmod(phase+(.5 if side<0 else 0.),1.)
        var z=.0
        var y=.0
        var pitch=.0
        if u<contact:
            var a=u/contact
            pitch=-.235*(1.-smoothstep(0.,.21,a))+.76*smoothstep(.61,1.,a)
            z=span*(lead-a)
            y=(.058 if pitch<0 else .138)*abs(sin(pitch))+.083*(cos(pitch)-1.)
        else:
            var b=(u-contact)/(1.-contact)
            var from=-span*(1.-lead)
            var to=span*lead
            var hold_back=b*(1.-b)*(1.-2.*b)
            z=lerpf(from,to,smoothstep(.06,.95,b))-(stride-span)*hold_back*.64
            z+=.012*run*(1.-smoothstep(.0,.22,b))
            z-=(stride-span)*.189*maxf(.0,-hold_back)
            pitch=lerpf(.695,.797,run)+.222*sin(PI*b)
            pitch-=lerpf(.911,.872,run)*smoothstep(.298,.956,b)
            var lift_height=lerpf(.069,.32,run)
            y=.071*(1.-smoothstep(0.,.82,b))+.011*smoothstep(.63,1.,b)
            y+=lift_height*pow(maxf(0.,sin(PI*b)),1.25)*(1.2-.82*b)
            y+=.009*run*(1.-smoothstep(.0,.243,b))
        var slope=.0
        var sole=.0
        var idle_z=side*(.054*quiet+(.224*raised_knee-.054)*kneel)
        var az=z*moving+idle_z-pelvis.z+yaw*.071*side
        var settling=.0
        if relying_on_floor and pace>.0 and pace<1.:
            var extent=smoothstep(.077,.307,absf(z-side*.054))
            var unload=(.5-.5*cos((u/contact)*TAU)) if u<contact else .0
            settling=.059*extent*(1.-.825*unload)*sin(PI*pace)
        if relying_on_floor:
            var toe_line=z*moving+idle_z
            var at=floor_offset(side,toe_line)
            var forefoot=floor_offset(side,toe_line+.127)
            var heel=floor_offset(side,toe_line-.041)
            var gradient=clampf((forefoot-heel)/.168,-.911,.911)
            slope=(at+.006*absf(gradient)-.003)*(1.-airborne)
            sole=-atan(gradient)*.95*(1.-airborne)
        var ay=clampf(y*moving+slope+settling,-.342,.54)
        var jump_a=.5+.5*clampf(last_lift/5.,-1.,1.)
        ay+=airborne*((.13+.18*jump_a) if side>0 else (.24-.076*jump_a))
        az+=airborne*(.19*jump_a if side>0 else (-.29+.028*jump_a))
        pitch=pitch*moving+sole+airborne*(.1 if side>0 else .79)
        if side<.0 and stoop>.001:
            pitch=lerpf(pitch,1.237+sole*.53,smoothstep(.31,.987,stoop))
        var dy=.637+bias+tilt*.071*side-ay
        var dist=clampf(sqrt(dy*dy+az*az),.12,.637)
        if u>=contact and moving>.0:
            var timing=(u-contact)/(1.-contact)
            var soften=smoothstep(.017,.182,timing)*(1.-smoothstep(.733,.997,timing))
            var length1=sqrt(dy*dy+az*az)
            dist=lerpf(dist,Sole.soft(length1,.621,.067),soften*moving)
        var a=.3151
        var b=.3221
        var spread=acos(clampf((a*a+dist*dist-b*b)/(2.*a*dist),-1.,1.))
        var knee=PI-acos(clampf((a*a+b*b-dist*dist)/(2.*a*b),-1.,1.))-.05025
        var hip=.0254-atan2(az,dy)-spread
        var legroll=-weight*1.17-tilt+side*(.015+.148*kneel+.115*airborne)
        if hang>.0:
            # A push down on the handle straightens one leg. The other
            # knee trails it by part of a swing. Both toes soften last.
            var pedal=side*sin(p*3.481+1.121)
            var trail=side*sin(p*3.481-.147)
            var drag=suspended.w
            var rise_wind=clampf(rising*.18,-1.,1.)
            var angle=-.313+.279*drag+.137*pedal-.094*side-suspended.z
            var flex=.653+.087*rise_wind+.121*drag+.152*trail+.124*side
            hip=lerpf(hip,angle,hang)
            knee=lerpf(knee,flex,hang)
            legroll=lerpf(legroll,side*(.097+.034*pedal)-tilt+suspended.y,hang)
            pitch=lerpf(pitch,.608+.231*drag+.11*side*sin(p*3.481-.84)-.43*suspended.z,hang)
        if sit_blend>.0:
            var kick=sin(p*2.96+side*1.46)
            hip=lerpf(hip,-1.536+.016*kick,sit_blend)
            knee=lerpf(knee,1.49+.19*kick,sit_blend)
            pitch+=sit_blend*(.21+.21*kick)
            legroll+=side*.041*sit_blend
        if side<.0 and stoop>.001 and relying_on_floor:
            # The rear knee is the new contact point. Solve its height
            # and then that of the raised heel, each about its own pivot.
            # A single hip-to-ankle ray flips when they pass one another.
            var joint=bone("ThighR").origin
            var forward_knee=.24
            var rise=.0
            var ankle=.0
            var surface=.0
            for pass_no in 3:
                surface=floor_offset(-1.296,joint.z+forward_knee)+.058
                rise=clampf((joint.y-surface)/a,.113,.991)
                forward_knee=sqrt(maxf(.0,1.-rise*rise))*a
            var end_z=joint.z+forward_knee-.311
            for pass_no in 2:
                ankle=.149+floor_offset(-1.197,end_z+.093)
                end_z=joint.z+forward_knee-sqrt(maxf(.036,b*b-pow(ankle-surface,2.)))
            var fold=.0254-acos(rise)
            var shin=acos(clampf((surface-ankle)/b,-.672,.751))-.0249
            var land_knee=smoothstep(.212,.944,stoop)
            hip=lerpf(hip,fold,land_knee)
            knee=lerpf(knee,clampf(shin-fold,.931,2.946),land_knee)
        rot("Thigh"+suffix,hip,-yaw*.83,legroll)
        if stepping:legroll+=aside.spread[0 if side>0 else 1]*1.39
        if index.has("Pleat"+suffix):
            var lap=smoothstep(.038,.949,sit_blend)
            rot("Pleat"+suffix,hip+.031*lap,-yaw*.83,legroll*(1.-.42*lap))
            sk.set_bone_pose_scale(index["Pleat"+suffix],Vector3(1.+.037*lap,1.,1.-.603*lap))
        if index.has("Drape"+suffix):
            var joint=0 if side>0 else 1
            var follow=minf(.04,hip*.765)-.051+.039*sin(p*3.27+side)*wind
            var back=maxf(hip*.87,.026+.183*run+.23*airborne)+.015*sin(p*3.71+side)
            if sit_blend>.0:
                follow=lerpf(follow,hip+.046,sit_blend)
                back=lerpf(back,hip-.051,sit_blend)
            # A standing skirt bells out in a circle. On a chair it
            # flattens over the thighs, with its rear hem tucked onto
            # the seat. Shorten the side pleats into the turn.
            var lap=smoothstep(.021,.933,sit_blend)
            sk.set_bone_pose_scale(index["Drape"+suffix],Vector3(1.-lap*.086,1.+lap*.112,1.-lap*.469))
            sk.set_bone_pose_scale(index["Trail"+suffix],Vector3(1.-lap*.113,1.-lap*.318,1.-lap*.561))
            # Snap to a lifting knee. On the return stroke let the fabric
            # settle a little later than the leg underneath it.
            drape[joint]=minf(follow,lerpf(drape[joint],follow,1.-exp(-dt*14.1)))
            trail[joint]=maxf(back,lerpf(trail[joint],back,1.-exp(-dt*15.73)))
            rot("Drape"+suffix,drape[joint],-yaw*.56,legroll*.71+side*.043)
            rot("Trail"+suffix,lerpf(trail[joint],back,sit_blend),-yaw*.43,legroll*.88+side*.047)
            if index.has("PleatSide"+suffix):
                var border=lerpf(drape[joint],trail[joint],.47)
                rot("PleatSide"+suffix,lerpf(border,hip+.406,lap),-yaw*.383,legroll*.647+side*.021)
                sk.set_bone_pose_scale(index["PleatSide"+suffix],Vector3(1.-lap*.204,1.-lap*.134,1.-lap*.336))
        rot("Calf"+suffix,knee)
        rot("Foot"+suffix,pitch-hip-knee,side*.101-yaw*.15,-legroll-tilt)
        var dorsiflex=.82*smoothstep(.19,.36,u)
        if moving>.0:
            dorsiflex=lerpf(dorsiflex,.957,smoothstep(.41,.96,u/contact))
        rot("Toe"+suffix,-maxf(.0,pitch-sole)*lerpf(dorsiflex,.665,stoop)*(1.-airborne))
        var shoe=boots[0 if side>0 else 1]
        if stepping:
            shoe.empty()
            aside.plant(self,0 if side>0 else 1,suffix)
        elif relying_on_floor and gesture!="shore" and moving>.12 and not backwards:
            var lock=smoothstep(.194,.989,pace)*smoothstep(.122,1.268,gait_speed)*(1.-smoothstep(.026,.389,airborne))*(1.-.99*maxf(kneel,crouch))
            shoe.reach(self,suffix,side,u,contact,z*moving+idle_z,run,dt,lock)
        else:shoe.empty()
        if corner and relying_on_floor:
            corner.pads[0 if side>0 else 1].advance(self,side,suffix,u,contact,dt,corner)
        # Opposing arms. The elbow follows the shoulder by ~1/12 cycle.
        var jog=smoothstep(1.307,3.261,gait_speed)
        var arm_swing=sin(cycle+.119-.078*run)*side
        var pump=sin(cycle-.407)*side
        # The chest already inclines as she runs. Keep the swinging
        # arm clear of the bag on the way back, then fold the elbow
        # and bring the loose fist slightly across the ribcage.
        var pumping=.0 if stepping else pace
        var upper=(-.08-.026*breath)+pumping*(.108-.052*run-arm_swing*(.364+.139*jog+.244*run))
        var elbow=.087+.448*jog+.681*run+(.078+.134*jog+.068*run)*pump
        var fore=-.19-.055*still-pumping*elbow
        var arm_z=.026+.048*still+moving*(.073+.017*jog-.059*arm_swing)
        var arm_y=.039*sin(p*2.)+.015-moving*(.027+.134*jog+.068*run+.078*arm_swing)
        if side<0. and outfit in ["man","sailor"]:
            var away=smoothstep(-.71,.638,-arm_swing)
            arm_z+=moving*away*.044
            arm_y+=moving*away*.05
        var wrist=-.08+moving*(.036+.068*pump)
        var hand_z=-.086+.067*run*moving
        upper=lerpf(upper,-.35+side*.91-.48*jump_a,reach_air)
        fore=lerpf(fore,-.58+.23*side-.21*jump_a,reach_air)
        arm_z+=(.42+.21*side+.29*sin(PI*jump_a))*reach_air+.22*land
        if corner:
            arm_z+=.292*brake+.173*absf(chest)
            fore-=.202*brake
            upper+=.207*chest*side-.119*brake
        if sit_blend>.0:
            upper=lerpf(upper,-.1,sit_blend)
            fore=lerpf(fore,-1.26+.091*sin(p*1.9),sit_blend)
            arm_y=lerpf(arm_y,-.23,sit_blend)
            wrist=lerpf(wrist,.2,sit_blend)
        if hold>.001:
            upper=lerpf(upper,-.28-.21*run-.55*reach+.061*lift,hold)
            fore=lerpf(fore,-1.45+.52*reach-.53*lift,hold)
            arm_y=lerpf(arm_y,-.42,hold)
            arm_z=lerpf(arm_z,.091,hold)
            wrist=lerpf(wrist,.23,hold)
            hand_z=lerpf(hand_z,-.24,hold)
            if petal_catch>.0:
                upper-=.74*petal_catch
                fore+=.58*petal_catch
        if passing>.0:
            upper=lerpf(upper,-1.52+(scale.x-1.)*1.32,passing)
            fore=lerpf(fore,-.639,passing)
            arm_y=lerpf(arm_y,-.34,passing)
            arm_z=lerpf(arm_z,.036,passing)
            wrist=lerpf(wrist,.187,passing)
        if sketch>.0 and side<0:
            upper=lerpf(upper,-.41+.054*sin(p*5.2),sketch)
            fore=lerpf(fore,-1.53+.101*sin(p*4.49),sketch)
            arm_y=lerpf(arm_y,-.692+.081*sin(p*3.8),sketch)
            arm_z=lerpf(arm_z,.193+.042*cos(p*3.19),sketch)
            wrist=lerpf(wrist,.13+.26*sin(p*11.3),sketch)
        if sprinkle>.0:
            upper-=.171*sprinkle
            fore+=.403*sprinkle
        if side<0 and waving>0.:
            upper=lerpf(upper,-1.33,waving)
            fore=lerpf(fore,-1.09,waving)
            arm_z+=.38*waving
            arm_y-=.14*waving
            hand_z+=.46*waving*sin(t*TAU*3.2)
        if reach>.01 and hold<.5:
            var contact_reach=maxf(reach,kneel)*(.48 if side>0 and kneel>0. else 1.)
            upper=lerpf(upper,-1.04-.04*dip-.39*lift,contact_reach)
            fore=lerpf(fore,-.51-.23*pat*sin(t*TAU*3.)-.98*lift,contact_reach)
            arm_y-=contact_reach*.19
            arm_z-=contact_reach*.028
        if pat>.0 and side<0:
            upper=lerpf(upper,-1.278+.024*cos(t*TAU*3.),pat)
            fore=lerpf(fore,-.756-.069*sin(t*TAU*3.),pat)
            wrist=lerpf(wrist,.437-.21*sin(t*TAU*3.),pat)
            arm_y=lerpf(arm_y,-.155,pat)
        if point>0.:
            var swing_arm=point*(.26 if side>0 and gesture!="shake" else 1.)
            upper=lerpf(upper,-1.76+.32*sin(t*TAU*2.6),swing_arm)
            fore=lerpf(fore,-.43+.22*cos(t*TAU*2.6),swing_arm)
            arm_y-=swing_arm*.14
        if hunch>0.:
            upper=lerpf(upper,-.53-.16*press,hunch)
            fore=lerpf(fore,-.74+.55*press,hunch)
            arm_y-=.24*hunch
        if clap>0.:
            upper=lerpf(upper,-1.86,clap)
            fore=lerpf(fore,-1.19,clap)
            arm_z+=.39*clap
            arm_y-=.21*clap
        if flying>.001 and side<0:
            upper=lerpf(upper,.186+.114*sin(p*2.94),flying)
            arm_z=lerpf(arm_z,1.077+.21*lean+.07*sin(p*2.8),flying)
            fore=lerpf(fore,-.376-.23*lean,flying)
            wrist=lerpf(wrist,.23*sin(p*4.),flying)
            hand_z=lerpf(hand_z,-.22,flying)
            arm_z+=hang*(.166+.226*suspended.y)
            fore-=hang*(.074+.14*drifting)
        if flying>.001 and side>0:
            upper=lerpf(upper,-1.91,flying)
            fore=lerpf(fore,-.98,flying)
            arm_y=lerpf(arm_y,.31,flying)
            arm_z=lerpf(arm_z,.13,flying)
            hand_z=lerpf(hand_z,.08,flying)
        if absf(hand_in_hand)>.01 and hand_in_hand*side>0.:
            var adult=hand_in_hand<.0
            var k=absf(hand_in_hand)
            upper=lerpf(upper,.034 if adult else .41,k)
            fore=lerpf(fore,-.23 if adult else -1.02,k)
            arm_z=lerpf(arm_z,.24 if adult else .311,k)
            hand_z=lerpf(hand_z,-.49 if adult else -.58,k)
            arm_y=lerpf(arm_y,.0,k)
        if outfit=="apron":
            arm_z+=.161*(1.-hold)*(1.-.762*maxf(airborne,sit_blend))
            if side>0 and kneel>.01:
                fore=lerpf(fore,-1.233,kneel)
                upper=lerpf(upper,-.974,kneel)
                arm_z+=.12*kneel
            elif side<0: arm_z-=.16*pat
        if sharing>.001 and side<0:
            upper=lerpf(upper,-.878+.018*breath,sharing)
            fore=lerpf(fore,-.849-.019*breath,sharing)
            arm_y=lerpf(arm_y,.057,sharing)
            arm_z=lerpf(arm_z,.143,sharing)
            hand_z=lerpf(hand_z,-.097,sharing)
            wrist=lerpf(wrist,.25,sharing)
        if index.has("IndexL"):
            var grasp=.203+.116*pace+.125*jog+.246*run+.041*still+.044*swing*side*moving
            grasp=lerpf(grasp,.05,airborne)
            var fan=.023+.014*quiet
            var pointing=.0
            if side>0.:
                grasp=lerpf(grasp,.912,flying)
            else:
                var display=maxf(waving,pat)
                fan+=.106*display+.056*sharing
                grasp=lerpf(grasp,-.049,display)
                grasp=lerpf(grasp,.021,sharing)
                if gesture=="knock" or gesture=="shake": grasp=lerpf(grasp,.63,point)
                if gesture=="bell":
                    pointing=point
                    grasp=lerpf(grasp,.55,point)
            if hand_in_hand*side>.0: grasp=lerpf(grasp,.476,absf(hand_in_hand))
            if hold>.0: grasp=lerpf(grasp,-.144 if not vessel.is_empty() else .04,hold)
            var digit=0 if side>0. else 1
            grip[digit]=lerpf(grip[digit],grasp,1.-exp(-dt*17.9))
            fingers(side,suffix,grip[digit],fan,pointing)
        rot("Arm"+suffix,upper,side*arm_y,side*arm_z)
        rot("Fore"+suffix,fore,0.,-.045*side)
        rot("Hand"+suffix,wrist,0.,hand_z*side)
        if side<0 and sharing>.0:
            # Supinate the forearm before lifting the palm. The twist is
            # split across two joints; fingers stay very slightly cupped.
            var twist=Quaternion(Vector3.UP,-.713*sharing)
            sk.set_bone_pose_rotation(index.ForeR,sk.get_bone_pose_rotation(index.ForeR)*twist)
            var open=Basis(Vector3(.0,1.,-.106).normalized(),Vector3(.0,-.106,-1.).normalized(),Vector3.LEFT)
            var goal=bone("ForeR").basis.inverse()*open
            var q=sk.get_bone_pose_rotation(index.HandR)
            sk.set_bone_pose_rotation(index.HandR,q.slerp(goal.orthonormalized().get_rotation_quaternion(),sharing))
    var lag=sin(2.*cycle-.87)
    var flap=sin(p*3.8+.41)+.31*sin(p*7.7)
    var slide=.0
    if outfit in ["man","sailor"]:
        # Let the sling slip along the belt toward her back. Start
        # clearing the path before the right arm swings past her hip.
        var travel=.901+.099*smoothstep(-.54,.89,sin(cycle+.55))
        slide=(.291+.709*pace*(2.-pace)*travel) * (.794 if outfit=="sailor" else 1.)
        var rest=sk.get_bone_rest(index.Pouch).origin
        sk.set_bone_pose_position(index.Pouch,rest+Vector3(.042,.008,-.053)*slide)
    rot("Pouch",-.094+.17*sway*moving+.014*sin(p*3.),.016*flap+.11*lean-.261*slide,.51*lean*.3+.132*lag*moving)
    if streamers:
        streamers.wind(self,dt,head_pose,rising,land,maxf(pace,road_wind),maxf(run,road_wind*.964),lag,sway)
    else:
        rot("Bob",.02+.043*flap*wind+.105*lag*moving+.16*airborne+.13*land,.018*flap,.137*lean+.044*sway*moving)
    rot("Locks",-.022*lag*moving-.012*flap*wind,0.,.021*lean)
    rot("Hat",hat_angle+helm+.012*flap*wind+.019*lag*moving+.024*land,0.,.013*breath+.021*lean)
    if sign_to in ["tip","salute"]:
        if sign_to=="tip":rot("Hat",hat_angle+helm+.012*flap*wind+.019*lag*moving-.123*Cap.incline(at_cap),.0,.013*breath+.021*lean)
        Cap.greeting(self,at_cap,sign_to=="tip")
    if not streamers: rot("Bows",.135+.41*run+.18*pace+.095*flap*wind+.12*lag*moving+.34*airborne,.16*lean+.16*flap*wind,.081*sin(p*3.9+.8)+.073*moving*sway)
    if streamers and is_inside_tree():
        # A second, analytic shadow for the flexible brim. Let sunlight
        # through the straw weave even on low-end hardware.
        var tip=global_transform*bone("Hat")
        var straw=outfit=="man"
        var centre=tip*(Vector3(.0,-.031,.02266) if straw else Vector3(.0,-.002,.031))
        var up=(tip.basis*Vector3(-.06 if straw else .071,1.,-.184 if straw else -.103)).normalized()
        var along=tip.basis.x.slide(up).normalized()
        var radius=.313 if straw else (.225 if outfit=="apron" else .213)
        RenderingServer.global_shader_parameter_set("brim_pivot",Vector4(centre.x,centre.y,centre.z,radius))
        RenderingServer.global_shader_parameter_set("brim_plane",Vector4(up.x,up.y,up.z,float(straw)))
        RenderingServer.global_shader_parameter_set("brim_side",along)
    place_wreath()
    rot("Strings",.044+.17*run+.071*flap*wind+.057*lag*moving+.348*airborne,.04*lean,.071*flap+.11*sway*moving)
    rot("Scarf",-.099-.201*run-.1*wind*flap-.069*lag*moving,0.,.166*lean+.088*flap)
    _move_carry(true,dt)

func support_load(obj:Node3D,opposite:bool,progress:float,k:float):
    var board=global_transform.affine_inverse()*obj.global_transform
    var ratio=board.basis.get_scale().x
    board.basis=board.basis.orthonormalized()
    if opposite: board.basis=board.basis*Basis(Vector3.UP,PI)
    Cradle.put(self,board,vessel,ratio,k,-.058*progress)

# Hand contact on the jetty. Both actors seek the same point *after* their
# spine, breathing and ground contact have been evaluated. Solve shoulder
# and elbow separately, preserving limb lengths and the tilt of each palm.
const CLASP=Vector3(.0,-.048,.009)
func hand_contact()->Vector3:
    return to_global(bone("HandR" if hand_in_hand<.0 else "HandL")*CLASP)
func clasp(point:Vector3, heading:Basis):
    var k=absf(hand_in_hand)
    if k<.0001: return
    var child=hand_in_hand>.0
    var side=1. if child else -1.
    var s="L" if child else "R"
    var first=index["Arm"+s]
    var second=index["Fore"+s]
    var third=index["Hand"+s]
    var upper=sk.get_bone_rest(second).origin
    var lower=sk.get_bone_rest(third).origin
    var palm=Basis.from_euler(Vector3(-1.23,.494,.304) if child else Vector3(-.35,-.22,-.146))
    palm=basis.orthonormalized().inverse()*heading*palm
    var grasp=point-heading*Vector3(.0152,.008,.002)*side
    var joint=bone("Arm"+s).origin
    var seek=to_local(grasp)-palm*CLASP-joint
    var d=clampf(seek.length(),.009,upper.length()+lower.length()-.00012)
    var dir=seek.normalized()
    var pole=Vector3(.29*side,-.123,-1.)
    var arm=(upper.length_squared()-lower.length_squared()+d*d)/(2.*d)
    var elbow=dir*arm+pole.slide(dir).normalized()*sqrt(maxf(.0,upper.length_squared()-arm*arm))
    var fore=dir*d-elbow
    var roll=Basis(Vector3.UP,-.193 if child else .148)
    var reach=Basis(Quaternion(upper.normalized(),elbow.normalized()))
    var curl=Basis(Quaternion((roll*lower).normalized(),fore.normalized()))*roll
    var a=bone("Chest").basis.orthonormalized().inverse()*reach
    var b=reach.inverse()*curl
    var c=curl.inverse()*palm
    sk.set_bone_pose_rotation(first,sk.get_bone_pose_rotation(first).slerp(a.get_rotation_quaternion(),k))
    sk.set_bone_pose_rotation(second,sk.get_bone_pose_rotation(second).slerp(b.get_rotation_quaternion(),k))
    sk.set_bone_pose_rotation(third,sk.get_bone_pose_rotation(third).slerp(c.orthonormalized().get_rotation_quaternion(),k))
