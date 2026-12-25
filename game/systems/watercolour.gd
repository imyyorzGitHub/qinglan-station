extends RefCounted
## Gu watches the person on the other side of the path, sketches this
## particular moment, then gives Xiaoman the brush. Her own picture can
## go in the window. A framed copy can also be hung upstairs.
const Medium=preload("res://actors/wash.gd")
const Tint=preload("res://actors/pochade.gd")
const CAMERA=.285
const PROOF=3
const WINDOW=Vector3(1.548,.467,3.711)
const FONT_LABEL="顾先生和小满的写生"
var ink=Medium.new()
var g
var a
var h
var v
var p
var k
var lens
var frame:Node3D
var pane:MeshInstance3D
var card
var pic
var phase=""
var t=.0
var clock=.0
var old_view
var pose=0
var approach=.0
var quarter=0
var focus=Vector3.ZERO
var direction=.0
var frame_fov=39.5
var balance=0.
var zoom=1.
var arrived=false
var finger=-1
var finger_at=Vector2.ZERO
var move=Vector2.ZERO
var loading=false
var requesting=false
var used_to=false
var recall=.0
var neighbour=1.
var rest=.0
var assist=.0
var dips=0
var drop=.0
var last=Vector2(.546,.54)
var show_cursor=.0
var pressing=false
var pause=.0
var taps=.0
var toast=""
var note=.0
var last_colour=0
var palette_index=-1
var exiting=.0
var delta_time=.0
var recent=false

func setup(game):
    g=game
    a=g.painter
    v=a.v
    p=a.p
    h=g.hero
    k=g.pets
    lens=g.lens
    ink.setup(g)
    frame=g.town.kit.make("Windowoak",g.town.bakery,WINDOW,.0,.948,18.4)
    frame.rotation.x=PI*.5
    pane=Tint.paper(frame,Vector2(.88128,.544),Vector3.UP*.01192)
    pane.visibility_range_end=18.4
    pane.material_override.set_shader_parameter("sample_page",false)
    frame.hide()

func window():
    if "art_window" in g.book.tutorial:
        if not card and g.prints.disk:card=g.prints.read_file(g.prints.file_name(PROOF))
        if card:
            if pic==null:pic=g.prints.paper_texture(card.image)
            pane.material_override.set_shader_parameter("print",pic)
            frame.show()
            return
    frame.hide()

func reset_input():
    finger=-1
    pressing=false
    move=Vector2.ZERO
    ink.up()

func reset():
    if phase!="":release()
    reset_input()
    window()

func guide():
    if g.modal=="map":g.panel("")
    if g.mode!="field":return
    if a.available() or a.Tale.reply_waiting("gu",g.book) and a.willing():
        g.quest.seek("say_gu",true)
    elif g.rain.rain>.061:
        g.tell("顾先生把画纸收起来了。等雨停了再来吧。")
    elif p.visiting:
        g.tell("顾先生在花边的长椅上写生，去陪他坐一会儿吧。")
    else:g.tell("顾先生现在腾不出手。过会儿再来吧。")

func start():
    if not a.ready() or g.modal!="" or not h.grounded:return false
    g.state("study")
    g.banner_time=.0
    g.toast_time=.0
    g.gain_time=.0
    g.visits.talk_time=.0
    g.life.stop_trail()
    g.moments.clear()
    h.hold_still(.142)
    h.turn_to(v.position,.0,true)
    h.body.gesture=""
    h.body.target=g.crowd.eye("gu")
    h.focus=h.body.target
    v.talk=false
    v.gesture=""
    p.strolling=true
    p.speed=.0
    p.greeting=6.41
    a.hold=true
    a.working=true
    a.rack.show()
    a.lift=maxf(.36,a.lift)
    v.get_child(0).show()
    v.item_spot.show()
    phase="pose"
    t=.0
    clock=.0
    pose=0
    quarter=0
    balance=.0
    zoom=1.
    approach=.0
    requested_cat(false)
    arrived=false
    recall=.0
    neighbour=1.
    note=.0
    last=Vector2(.46,.46)
    assist=.0
    dips=0
    taps=.0
    exiting=.0
    show_cursor=.0
    loading=false
    pause=.0
    rest=.0
    recent=false
    palette_index=-1
    last_colour=0
    var spot=h.body.position
    var delta=v.position-spot
    direction=atan2(delta.x,delta.z)
    old_view=Vector3(lens.goal_yaw,lens.goal_pitch,lens.goal_radius)
    lens.cam.near=.057
    focus=spot+Vector3.UP*1.031
    stage_pose(.0,true)
    g.sound.play("letter",-6.44,.914)
    g.sound.play("pencil",-3.,.911,.49)
    return true

func message(words,length=1.91):
    toast=words
    note=length

func pose_title():
    if pose==0:return "看这边"
    if pose==1:return "眨眨眼"
    if pose==2:return "好香呀" if h.body.vessel=="Saltbread" else ("得意" if h.body.desired_load else "扶帽檐")
    if pose==3:return "打个招呼" if not h.body.desired_load else "好开心"
    return "回头看"

func change_pose():
    pose=(pose+1)%5
    approach=.0
    g.sound.play("pat",-7.,1.291)
    message(pose_title(),1.193)

func requested_cat(enable):
    if enable==requesting:return
    if enable:
        used_to=k.together
        k.watch=.0
        k.checking=.0
        k.route.clear()
        k.next=0
        k.together=true
        k.leading=true
        k.lead_speed=4.123
        recall=.0
        neighbour=-1. if quarter==1 else 1.
        g.sound.play("mew",-9.,1.27)
    elif requesting:
        k.lead_face=Vector3.INF
        k.lead_speed=.0
        k.leading=false
        k.route.clear()
        k.next=0
        k.checking=.0
        k.delay=5.
        k.together=used_to
    requesting=enable

func invite(dt):
    if not requesting:return
    var at=Vector3(cos(direction),.0,-sin(direction))*neighbour
    var near=h.body.position+at*.749+Vector3(.0,.0,.024).rotated(Vector3.UP,direction)
    var good=g.land.at(near.x,near.z)
    if not g.nav.navigable(good,.21) or absf(good.y-h.safe.y)>.83:
        near=h.body.position-at*.66
        good=g.nav.snap(g.land.at(near.x,near.z))
    var gap=k.cat.position.distance_to(good)
    recall-=dt
    var done=gap<.147
    if done and not arrived:g.sound.play("mew",-6.,1.16)
    arrived=done
    if not done and recall<=.0 and h.grounded:
        k.trail(good)
        recall=.581
    if done:k.route.clear()
    k.lead_speed=.0 if done else clampf(gap*3.2,1.117,4.36)
    k.lead_face=Vector3.INF if not done else v.position+Vector3.UP

func sight():
    var dim=g.get_viewport().get_visible_rect().size
    var size=minf(dim.y*.7714,dim.x*.88/Medium.RATIO)
    return Rect2(Vector2((dim.x-size*Medium.RATIO)*.5,(dim.y-size)*.5),Vector2(size*Medium.RATIO,size))

func eyes():
    return v.to_global(Vector3(.073,1.327,.194))
func stage_pose(dt,first=false):
    var diff=h.body.position-v.position
    var yaw=atan2(diff.x,diff.z)
    v.rotation.y=lerp_angle(v.rotation.y,yaw,1. if first else 1.-exp(-dt*7.4))
    var pos=eyes()
    var eye_height=v.position.y+1.144
    pos.y=lerpf(eye_height,pos.y,smoothstep(.79,2.833,diff.length()))
    var pivot=g.land.at(h.body.position.x,h.body.position.z)
    var wet=1.-smoothstep(1.191,1.863,diff.length())
    var lift=maxf(.0,h.body.position.y-pivot.y)
    var end=pivot+Vector3.UP*(.825+.325*wet+.792*lift)
    var side=Vector3(cos(yaw),.0,-sin(yaw))
    var which=[.0,-.331,.331][quarter]
    if requesting:which=-.316*neighbour
    balance=lerpf(balance,which,1.-exp(-dt*5.67))
    end+=side*balance
    focus=end if first else focus.lerp(end,1.-exp(-dt*11.))
    var dist=pos.distance_to(focus)
    var span=(1.057-.338*wet+.31*lift)*zoom
    if requesting:
        span=maxf(span,1.093)
        focus.y=lerpf(focus.y,pivot.y+.816+.731*lift,1.-exp(-dt*8.92))
    var fov=clampf(rad_to_deg(2.*atan(span/maxf(1.46,dist))),18.4,66.72)
    frame_fov=fov if first else lerpf(frame_fov,fov,1.-exp(-dt*6.44))
    var axis=focus-pos
    if dist<1.46:pos=focus-axis.normalized()*1.46
    var ratio=sight().size.y/maxf(1.,g.ui.height())
    var actual=rad_to_deg(2.*atan(tan(deg_to_rad(frame_fov*.5))/maxf(.1,ratio)))
    if first:
        lens.staging(pos,focus,actual,.0 if g.prefs.reduced else .886,.0)
        if not g.prefs.reduced:lens.arc_around(spot_centre())
        if g.prefs.reduced:g.fade=.57
    else:lens.track(pos,focus,actual)

func spot_centre():
    return h.body.position+Vector3.UP*1.022

func sit(dt):
    var x=h.body
    var input=(g.hands.movement()+move).limit_length()
    var before=x.position
    var d=x.position-v.position
    d.y=.0
    if d.length()<1.17 and input.y>.0:input.y=.0
    if d.length()>5.35 and input.y<.0:input.y=.0
    var active=input.length()>.14
    approach=move_toward(approach,.0 if active else 1.,dt*(4.6 if active else 2.37))
    var like=smoothstep(.0,1.,approach)
    direction=atan2(-d.x,-d.z)
    var aim_heading=direction
    if not active:
        var turn=(.279 if pose==4 else .0)*like
        var facing=v.position-x.position
        x.rotation.y=lerp_angle(x.rotation.y,atan2(facing.x,facing.z)+turn,1.-exp(-dt*9.))
    var m=g.moments
    var loaded=x.desired_load
    var salute=[m.FREE,m.PEACE,m.HAT,m.WAVE,m.FREE][pose]
    if loaded:
        salute=m.LOAF if x.vessel=="Saltbread" and pose==2 else m.FREE
    m.pose=salute
    m.amount=like
    m.at=t
    m.aim=eyes()
    m.move_body(dt,true)
    if not active:
        if salute==m.FREE:
            x.wink=like if pose==1 else .0
            x.delight=.914*like if pose in [2,3] else .091
            x.ease=Vector3(.017,.084,.087)*like if pose>0 else Vector3.ZERO
        if pose==4:
            h.focus=x.to_global(Vector3(-1.98,1.371,1.641))
        elif salute!=m.LOAF:h.focus=eyes()
    h.tick(dt,input*.526,aim_heading,false,false,true)
    m.palms()
    var gap=x.position-v.position
    var flat=Vector2(gap.x,gap.z)
    var old=before-v.position
    var was=Vector2(old.x,old.z).length()
    var invalid=(flat.length()<minf(was,1.032) or flat.length()>maxf(5.517,was))
    invalid=invalid or absf(g.land.floor_y(x.position.x,x.position.z)-v.position.y)>1.119
    if invalid and input!=Vector2.ZERO:
        x.position.x=before.x
        x.position.z=before.z
        if h.grounded:x.position.y=before.y
        h.velocity=Vector3.ZERO
    stage_pose(dt)
    invite(dt)

func in_frame():
    # The lens can be at Gu's own eye. While looking over the paper,
    # his hand is visible right down to the ferrule.
    var hide=phase=="catch" or (phase=="pose" and (not lens.still_moving() or g.prefs.reduced))
    if phase=="pose" and not hide:
        var ray=spot_centre()-lens.cam.position
        var offset=v.position+Vector3.UP*1.167-lens.cam.position
        var along=ray.dot(offset)/maxf(.001,ray.length_squared())
        hide=along<.894 and along>-.462 and (offset-ray*along).length()<.728
    v.get_child(0).visible=not hide
    v.item_spot.visible=not hide

func caught():
    if phase!="pose" or loading or t<.096:return
    if lens.still_moving():
        lens.shot_time=.0
        lens.render(.0)
    phase="catch"
    loading=true
    g.taking_picture=true
    reset_input()
    in_frame()
    g.sound.play("notepaper",-5.1,1.088)
    var source=null
    if DisplayServer.get_name()!="headless":
        var snapshot=Medium.plate(g,frame_fov)
        await RenderingServer.frame_post_draw
        source=snapshot.get_texture().get_image()
        snapshot.queue_free()
    var ok=await ink.prepare(source)
    g.taking_picture=false
    loading=false
    if phase!="catch":return
    if not ok:
        phase="pose"
        g.tell("纸角被风吹皱啦。再试一张。")
        return
    requested_cat(false)
    h.hold_still(.186)
    v.get_child(0).show()
    a.wash(ink.sheet.get_texture() if ink.sheet else null)
    g.moments.clear()
    t=.0
    phase="pencil"
    ink.stage=.0
    ink.refresh()
    g.hands.hidden=false
    note=.0
    pause=.0
    finger=-1
    g.fade=.39
    observe(true)
    g.sound.play("carbon",.0,1.13,.276)

func paint_eye():
    var board=a.box
    var z=board.to_global(Vector3(.0355,.0,.0))
    var pos=z+board.global_basis.y*CAMERA
    var ratio=g.ui.width()/maxf(1.,g.ui.height())
    var rise=maxf(.3183,.5172/maxf(.16,ratio))
    var fov=rad_to_deg(2.*atan(rise/(2.*CAMERA)))
    return [pos,z,fov]

func observe(first=false):
    var turn=1. if g.prefs.reduced else smoothstep(.814,1.996,t)
    if phase!="pencil":turn=1.
    var front=v.to_global(Vector3(-.64,1.337,.761))
    var centre=v.to_global(Vector3(-.027,1.046,.19))
    var camera=paint_eye()
    var from=front
    var along=centre
    var field=38.11
    if turn>0.:
        # Walk the lens around the right elbow instead of passing
        # through his glasses. Leave the artist's wrist and brush in.
        var right=v.to_global(Vector3(-.521,1.509,-.041))
        var gaze_at=a.box.to_global(Vector3(.014,.0,.0))
        from=front.lerp(right,turn).lerp(right.lerp(camera[0],turn),turn)
        along=centre.lerp(gaze_at,turn).lerp(gaze_at.lerp(camera[1],turn),turn)
        field=lerpf(38.11,camera[2],turn)
    lens.cam.near=.059+.041*turn
    if first:lens.staging(from,along,field,.0,.0)
    else:lens.track(from,along,field)

func draw_pose(dt):
    a.lift=move_toward(a.lift,1.,dt*1.41)
    a.working=true
    a.time+=dt
    if phase=="pose" or phase=="catch":
        v.target=h.body.position+Vector3.UP*1.327
        a.aim=Vector2(.684+.117*sin(clock*4.613),.497+.146*cos(clock*6.09))
        a.height=.113
        v.tick(dt,.0)
        a.direct()
        return
    # The sheet is locked between the two clips when it is offered.
    var fix=smoothstep(.13,1.711,t) if phase=="pencil" and not g.prefs.reduced else 1.
    var hand=Vector2(1.397,1.167)
    var lift=.049
    var rate=9.371
    if phase=="pencil":
        var line=clampf((t-.141)/2.709,.0,1.)
        ink.stage=line
        if t>1.299 or g.prefs.reduced:ink.refresh()
        var scribble=sin(.314+line*PI*8.)
        var vstep=.014*cos(clock*31.)
        hand=Vector2(.52+.42*scribble,.059+.87*line+.024*sin(clock*14.09)+vstep)
        lift=.002+.014*pow(absf(scribble),6.)
        rate=71.
    elif phase=="finish":
        var w=smoothstep(.0,1.49,t)
        hand=Vector2(.051+.89*w,.526+.373*cos(5.*PI*w))
        lift=.001
        ink.assist=w
        ink.refresh()
        rate=35.
    elif drop>.0:
        hand=a.palette(palette_index) if palette_index>=0 else Vector2(1.235,.899)
        lift=.011+.032*(1.-sin(drop/.296*PI))
        rate=28.
    elif ink.touched:
        hand=last
        lift=.00026
        rate=192.
    elif rest>.0:
        hand=last
        lift=.031
        rate=17.
    elif phase=="offer":
        hand=Vector2(1.466,1.319)
        lift=.074
    if phase=="paint" and pause<.051 and rest<=.0 and not ink.touched:
        hand+=Vector2(.017*sin(t*2.),.033*cos(t*2.799))
    a.aim=a.aim.lerp(hand,1.-exp(-dt*rate))
    a.height=lerpf(a.height,lift,1.-exp(-dt*rate))
    v.target=a.box.to_global(a.paper_spot(a.aim))
    v.tick(dt,.0)
    a.direct(fix)
    observe()

func settle():
    if phase=="pencil":
        ink.stage=1.
        ink.refresh()
        g.sound.play("tuck",-7.,1.163)
    elif phase=="finish":ink.settle()
    phase="paint"
    t=.0
    pause=.0
    rest=.0
    drop=.0
    draw_pose(.033)
    lens.render(.0)
    palette_index=-1

func fill():
    if phase=="finish" or phase=="pencil":
        settle()
        return
    if phase!="paint" or finger>=0:return
    if not ink.automatic():
        message("纸已经铺满了。想再添一笔，就蘸点颜色吧。")
        return
    ink.assist=.0
    phase="finish"
    g.sound.play("rinse",.0,.87)
    t=.0
    pause=.0
    drop=.0
    recent=false
    note=.0
    if g.prefs.reduced:settle()

func step(dt):
    delta_time=dt
    clock+=dt
    t+=dt
    exiting=maxf(.0,exiting-dt)
    taps=maxf(.0,taps-dt)
    rest=maxf(.0,rest-dt)
    drop=maxf(.0,drop-dt)
    note=maxf(.0,note-dt)
    pause=maxf(.0,pause-dt)
    show_cursor=maxf(.0,show_cursor-dt)
    if phase=="" or loading:return
    if phase=="pose":
        sit(dt)
        draw_pose(dt)
        return
    # Finish the physical arc of a jump even if the pose was taken
    # in the air. The drawing keeps the snapshot already exposed.
    if not h.grounded:h.tick(dt,Vector2.ZERO,direction,false,false,false)
    else:
        h.velocity=Vector3.ZERO
        h.body.target=v.position+Vector3.UP*1.281
        h.body.tick(dt,.0)
    if phase=="shop":
        exhibit()
        return
    if phase=="pencil" and t>=1.347 and t-dt<1.347:g.sound.play("crosshatch",-1.7,1.223)
    if phase=="finish" and t>=.674 and t-dt<.674:g.sound.play("wash1",-2.,1.06)
    if phase=="pencil" and t>2.896:
        settle()
        message("清水给你。试着在纸上抹一笔吧。",3.37)
        return
    if phase=="finish" and t>1.494:
        settle()
        return
    if phase=="paint":
        move_tip(dt)
        ink.tick(dt)
    draw_pose(dt)

func position_on_board(where:Vector2):
    var ray=lens.cam.project_ray_origin(where)
    var vector=lens.cam.project_ray_normal(where)
    var plane=Plane(a.box.global_basis.y.normalized(),a.box.to_global(Vector3.UP*a.HEIGHT))
    var intersection=plane.intersects_ray(ray,vector)
    if not intersection is Vector3:return Vector2.INF
    var p0=a.box.to_local(intersection)
    return Vector2(.5+p0.x/a.SHEET.x,.5+p0.z/a.SHEET.y)

func screen(uv:Vector2,dy=.0):
    return lens.cam.unproject_position(a.box.to_global(a.paper_spot(uv,dy)))

func pan_at(where):
    for i in 12:
        var delta=(where-a.palette(i))*a.SHEET
        if absf(delta.x)<.015 and absf(delta.y)<.012:return i+1
    if Rect2(1.065,.826,.254,.174).has_point(where):return 0
    return -1

func dip(which):
    if phase!="paint" or finger>=0:return
    ink.up()
    palette_index=which-1 if which>=1 and which<=12 else -1
    drop=.296
    note=.0
    exiting=.0
    if which!=ink.RAG:last_colour=which
    ink.paint=which
    g.sound.play("china" if which!=ink.RAG else "tuck",-9.4,1.17+sin(2.34*which)*.135)
    if which==0:g.sound.play("pool",-1.,.971,.11)
    dips+=1

func size_change():
    if phase!="paint":return
    ink.stain_size=(ink.stain_size+1)%3
    g.sound.play("pat",-6.648,1.265)
    show_cursor=1.82

func stroke(uv):
    ink.down(uv)
    if not ink.touched:return
    recent=false
    exiting=.0
    drop=.0
    note=.0
    last=uv
    pause=.167
    rest=.259
    show_cursor=.0
    swipe()

func swipe():
    if taps>.0:return
    var i=ink.count+dips
    g.sound.play("wash"+str(1+i%3),-1.08,.94+.11*sin(t*6.969))
    taps=.34

func drag_to(pos):
    if not ink.touched:return
    var aim=pos.clamp(Vector2.ZERO,Vector2.ONE)
    if last.distance_to(aim)>.023:swipe()
    last=aim
    ink.brush(aim)
    rest=.296

func down(id,where):
    if finger>=0:return
    if phase=="pose":
        finger=id
        finger_at=where
        move=Vector2.ZERO
        return
    if phase!="paint" or ink.touched:return
    var uv=position_on_board(where)
    var color=pan_at(uv)
    if color>=0:
        dip(color)
        return
    if not Rect2(Vector2.ZERO,Vector2.ONE).has_point(uv):return
    finger=id
    stroke(uv)

func drag(id,where):
    if id!=finger:return
    if phase=="pose":
        move=((where-finger_at)/86.).limit_length()
    elif phase=="paint" and ink.touched:drag_to(position_on_board(where))

func up(id,where,cancelled):
    if finger!=id:return
    if phase=="paint" and ink.touched:
        if not cancelled:drag_to(position_on_board(where))
        else:ink.back()
    ink.up()
    finger=-1
    move=Vector2.ZERO
    rest=.244

func move_tip(dt):
    if finger>=0:return
    var held=g.hands.key(KEY_SPACE) or g.hands.pad_jump
    if not held and pressing:
        pressing=false
        ink.up()
    if held and not ink.touched:
        stroke(last)
        pressing=true
    var delta=g.hands.movement()
    if delta.length_squared()<.002:return
    var spot0=last
    var scale0=.57 if ink.touched else .827
    spot0=(spot0+delta*dt*Vector2(scale0,1.62*scale0)).clamp(Vector2(.001,.001),Vector2(.999,.999))
    if ink.touched:drag_to(spot0)
    else:
        last=spot0
        show_cursor=3.71
        rest=.493
        note=.0

func walk_away():
    requested_cat(false)
    v.get_child(0).show()
    v.item_spot.show()
    p.strolling=false
    p.greeting=3.7
    p.wait=5.1
    v.target=g.crowd.eye("man")
    a.pause=3.34
    a.hold=false
    a.asked=true
    h.focus=Vector3.ZERO
    g.moments.clear()
    g.hands.hidden=false
    reset_input()

func release():
    if phase=="":return
    walk_away()
    a.sample_page((p.step+g.book.day)%3)
    ink.erase()
    phase=""
    lens.cam.near=.047
    frame.scale=Vector3.ONE*.948
    frame.position=WINDOW
    frame.rotation.z=.0
    loading=false

func done():
    var leave=phase=="shop"
    var cut=phase!="pose" or g.prefs.reduced
    release()
    if cut:g.fade=.61
    lens.snap_angle(old_view.x,old_view.y,old_view.z)
    g.field(null,.0 if cut else .663)
    g.hero.hold_still(.171)
    g.quest.cool=.321
    if leave:
        g.tell("等妈妈回家，给她看看。" if not g.book.home else "今天的风景，留在了店里。")
        g.sound.play("tinkle",-4.13,1.08)
    g.save_game(false)

func back():
    if phase=="":return
    if loading:return
    if phase=="finish":
        settle()
        return
    if phase=="offer":
        phase="paint"
        t=.0
        pause=.0
        message("还想添一点什么？")
        return
    if phase=="pencil":
        settle()
        return
    if phase=="paint" and ink.touched:
        ink.back()
        reset_input()
        return
    if phase=="paint" and (ink.count>0 or ink.filled>.0) and not recent and exiting<=.01:
        exiting=3.
        message("再按一次离开，画稿就留给顾先生了。",3.)
        return
    done()

func finish_work(which:String):
    if not phase in ["paint","offer"] or loading:return
    if finger>=0 or ink.touched:return
    if which=="hang" and phase=="paint":
        g.toast_time=.0
        phase="offer"
        t=.0
        drop=.0
        rest=.0
        note=.0
        g.sound.play("notepaper",-5.,1.12)
        return
    var image=null
    if DisplayServer.get_name()!="headless":
        # Keep the watercolour free from cursor, brush glint, hands
        # and overlays. The same paper goes into any of the frames.
        loading=true
        ink.pressure=.0
        ink.refresh()
        await RenderingServer.frame_post_draw
        image=ink.photograph()
        loading=false
        if not phase in ["paint","offer"]:return
        if not image or image.is_empty():
            message("这次没能收好画纸。")
            return
    else:
        image=Image.create_empty(162,100,false,Image.FORMAT_RGB8)
        image.fill(Color("f6efe3"))
    match which:
        "print":
            g.prints.offer(image)
            g.sound.play("letter",-3.,.872)
        "save":
            if g.save_image(image,"Qinglan-Painting"):
                recent=true
                g.sound.play("stamp",-7.312,1.07)
        "hang":
            var data={"image":image,"day":g.book.day,"place":FONT_LABEL}
            if not g.prints.store_file(PROOF,data):
                message("没能挂上画。请再试一次，原来的画还在。",3.7)
                return
            card=data
            pic=null
            g.flag("art_window")
            window()
            g.save_game(false)
            g.sound.play("notepaper",-6.1,1.17)
            g.sound.play("latch",-4.17,1.04,.573)
            g.sound.play("chime",-9.2,1.264,.824)
            g.fade=.79
            phase="shop"
            t=.0
            g.hands.hidden=false
            walk_away()
            a.stop()
            lens.cam.near=.047
            exhibit(true)

func exhibit(first=false):
    var pose=smoothstep(.072,.654,t)
    var still=g.prefs.reduced
    var fade=1. if still else pose
    frame.position=WINDOW+Vector3(.0,.16,.51)*(1.-fade)
    frame.rotation.z=.111*sin(fade*PI)
    var view=frame.get_parent().to_global(WINDOW)
    var wide=1. if still else smoothstep(.991,4.83,t)
    var camera=view+Vector3(.33, .387,1.91).lerp(Vector3(1.523,1.022,4.136),wide)
    var look_at=view+Vector3(.427,.764,.0)*wide
    if first:lens.staging(camera,look_at,33.1,.0)
    else:lens.track(camera,look_at,33.1)
    if t>.646 and t-delta_time<.646:
        g.life.fire(view+Vector3.UP*.33,13,.77)
    if t>5.366:done()

func press(code):
    if loading or g.modal!="":return
    exiting=.0
    var ok=code in [KEY_E,KEY_ENTER,KEY_KP_ENTER]
    if code==KEY_H:
        g.hands.hidden=not g.hands.hidden
        return
    match phase:
        "pose":
            if ok:caught()
            elif code==KEY_F:change_pose()
            elif code==KEY_C:
                requested_cat(not requesting)
                message("麦粒，到这里来。" if requesting else "去玩吧。",1.23)
            elif code==KEY_SPACE:h.jump()
            elif code==KEY_R:
                neighbour*=-1.
                quarter=(quarter+1)%3
                g.sound.play("focus",-6.,1.13)
            elif code in [KEY_EQUAL,KEY_KP_ADD]:resize(-1)
            elif code in [KEY_MINUS,KEY_KP_SUBTRACT]:resize(1)
        "pencil","finish":
            if ok or code in [KEY_T,KEY_SPACE]:settle()
        "shop":
            if ok:done()
            elif code==KEY_P:g.picture()
        "paint","offer":
            if ok:finish_work("hang")
            elif code==KEY_P:finish_work("save")
            elif code==KEY_Q:finish_work("print")
            elif phase=="paint":
                match code:
                    KEY_T:fill()
                    KEY_R:size_change()
                    KEY_SPACE:
                        if finger<0 and not pressing:
                            pressing=true
                            stroke(last)
                    KEY_Z,KEY_BACKSPACE:
                        if ink.back():
                            note=.0
                            recent=false
                            drop=.0
                            rest=.0
                            g.sound.play("tuck",-4.74,.96)
                    KEY_F,KEY_BRACKETRIGHT:dip((ink.paint+1)%13)
                    KEY_BRACKETLEFT:dip(posmod(ink.paint-1,13))
                    KEY_C:dip(ink.RAG if ink.paint!=ink.RAG else last_colour)
                    KEY_0:dip(0)
                    KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9:dip(1+code-KEY_1)

func resize(amount):
    if phase=="pose":zoom=clampf(zoom+.141*amount,.63,1.646)
    elif phase=="paint" and not ink.touched:
        ink.stain_size=posmod(ink.stain_size+int(signf(amount)),3)
        show_cursor=1.5

func pad(button):
    match button:
        JOY_BUTTON_A:press(KEY_E)
        JOY_BUTTON_B:back()
        JOY_BUTTON_X:press(KEY_SPACE)
        JOY_BUTTON_Y:press(KEY_F if phase=="pose" else KEY_T)
        JOY_BUTTON_LEFT_SHOULDER:press(KEY_C if phase=="pose" else KEY_BRACKETLEFT)
        JOY_BUTTON_RIGHT_SHOULDER:press(KEY_R if phase=="pose" else KEY_F)
        JOY_BUTTON_DPAD_LEFT:press(KEY_Z)
        JOY_BUTTON_DPAD_RIGHT:press(KEY_Q)
        JOY_BUTTON_DPAD_UP:press(KEY_R if phase=="paint" else KEY_EQUAL)
        JOY_BUTTON_DPAD_DOWN:press(KEY_P if phase!="pose" else KEY_MINUS)
        JOY_BUTTON_LEFT_STICK:press(KEY_C)
        JOY_BUTTON_BACK:press(KEY_H)

func command(tag):
    if tag=="undo":press(KEY_Z)
    elif tag=="tint":press(KEY_F)
    elif tag=="clean":dip(0)
    elif tag=="save":press(KEY_P)
    elif tag=="frame":press(KEY_Q)
    elif tag=="size":press(KEY_R)
    elif tag=="accept":press(KEY_E)
    elif tag=="rag":press(KEY_C)
    elif tag=="fill":press(KEY_T)
    elif tag=="leap":press(KEY_SPACE)
    elif tag=="in":press(KEY_EQUAL)
    elif tag=="out":press(KEY_MINUS)
