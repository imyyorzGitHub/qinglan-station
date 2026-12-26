extends RefCounted
## A missing tongue and three peals for Mum. The brass disc and ribbon are
## part of the shop model. Dragging, a tap or a key all move the same joint.
const TIE=0
const PULL=1
const ANSWER=2
const HOME=Vector3(0.,-.304,0.)
# Contact between the 91 mm copper rim and the inside of the bell.
const LIMIT=.59568
var breeze=preload("res://actors/second_breeze.gd").new()
var palms=preload("res://actors/fastening.gd").new()
var g
var bell
var tongue
var cam
var step=TIE
var count=0
var elapsed=.0
var age=.0
var theta=.0
var speed=.0
var swash=.0
var wobble=.0
var lifting=false
var pulse=.0
var auto_tie=.0
var pulling=false
var held=.0
var goal=.0
var cooldown=.0
var origin=Vector3.ZERO
var drag_id=-1
var drag_step=0
var finger0=Vector2.ZERO
var initial=Vector3.ZERO
var angle0=.0
var moved=false
var side=1.
var strike_at=-1.
var ready_for_hold=false
func setup(scene):
    g=scene
    bell=g.town.bell
    tongue=g.town.clapper
    cam=g.lens.cam
func begin():
    if g.book.rang or not g.book.repaired: return
    g.state("chime")
    breeze.reset()
    g.hero.body.carry_object()
    # A close first-person insert. Keep the brim outside the lens.
    g.hero.body.visible=false
    g.hero.turn_to(bell.global_position,.0,true)
    g.hero.focus=bell.global_position
    g.pets.waiting=true
    step=TIE
    count=0
    elapsed=.0
    age=.0
    speed=.0
    theta=.0
    swash=.0
    wobble=.0
    lifting=false
    auto_tie=.0
    pulse=.0
    strike_at=-1.
    cooldown=.0
    side=1.
    pulling=false
    moved=false
    held=.0
    goal=.0
    ready_for_hold=not g.hands.fanning()
    drag_id=-1
    bell.rotation.z=.0
    tongue.position=loose()
    tongue.rotation.z=.0
    tongue.visible=true
    g.toast_time=.0
    g.fade=.83
    palms.start(self)
    var focus=bell.global_position
    g.lens.staging(focus+Vector3(-.493,-1.213,1.198),focus+Vector3(-.039,-.731,.0),44.8,.0)
func loose():
    return Vector3(-.346,-.706,.103)
func at(p:Vector3)->Vector2:
    return cam.unproject_position(bell.to_global(p))
func eye()->Vector2:
    return at(HOME-Vector3.UP*.142)
func disc()->Vector2:
    return cam.unproject_position(tongue.to_global(Vector3(.0,-.233,.0)))
func ribbon()->Vector2:
    return cam.unproject_position(tongue.to_global(Vector3(.0,-.529,.0)))
func unit():
    return at(HOME+Vector3.RIGHT).distance_to(at(HOME))
func focus():
    if g.mode!="chime":return
    var aim=tongue.to_global(Vector3(.0,-.237,.0))
    g.moments.iris.focus_on(cam,aim,.0092 if g.prefs.quality>0 else .0)

func in_plane(pixel:Vector2,depth:float):
    var o=bell.to_local(cam.project_ray_origin(pixel))
    var v=bell.global_basis.transposed()*cam.project_ray_normal(pixel)
    return o+v*((depth-o.z)/minf(v.z,-.02))

func inside_lip(p:Vector3):
    # Let the little loop slide underneath the lip before it rises.
    # Near the hook the upper part of the bell narrows further.
    var u=Vector2(p.x,p.z).length()
    p.y=minf(p.y,lerpf(-.272,-.516,smoothstep(.079,.161,u)))
    return p

func touch(id,pt):
    if step==ANSWER or drag_id!=-1 or elapsed<.211: return
    drag_id=id
    finger0=pt
    initial=tongue.position
    angle0=theta
    moved=false
    drag_step=step
    held=.0
func drag(id,pt):
    if id!=drag_id or drag_step!=step or step==ANSWER: return
    var delta=pt-finger0
    if delta.length()<10. and not moved: return
    moved=true
    var r=maxf(unit(),11.)
    if step==TIE and not lifting:
        var v=initial+in_plane(pt,initial.z)-in_plane(finger0,initial.z)
        var place=Vector3(clampf(v.x,-.409,.428),clampf(v.y,-.818,HOME.y),.071)
        tongue.position=inside_lip(place)
        if tongue.position.distance_to(HOME)<.163: tie()
    elif step==PULL and cooldown<=.0:
        pulling=true
        goal=clampf(angle0+delta.x/(r*.493),-1.21,1.21)
func release(id,pt,cancelled):
    if id!=drag_id: return
    if not cancelled: drag(id,pt)
    drag_id=-1
    if cancelled:
        if step==PULL and pulling:
            pulling=false
            speed*=.237
        return
    if step!=drag_step: return
    if moved and step==TIE and tongue.position.distance_to(HOME)<.284:
        tie()
    elif not moved and held<.576:
        action()
    elif moved and step==PULL and pulling:
        if absf(goal)<.33: pulling=false
func cancel_motion():
    drag_id=-1
    held=.0
    pulling=false
func tie():
    if step!=TIE or lifting: return
    origin=tongue.position
    angle0=tongue.rotation.z
    lifting=true
    auto_tie=.0
    g.hero.body.pose("bell",.949)
    g.sound.play("pat",-5.)
func lock():
    step=PULL
    lifting=false
    age=.0
    side=1.
    theta=.0
    speed=-.59
    tongue.position=HOME
    palms.lock(self)
    g.sound.play("stamp",-7.,1.15)
    g.hands.controller.feel("tap")
    g.life.fire(tongue.global_position-Vector3.UP*.103,12,.297)
    g.fade=.0
    pulse=.0
func action(direction=.0):
    ready_for_hold=true
    if step==TIE:
        tie()
    elif step==PULL and cooldown<=.0:
        goal=(side if absf(direction)<.1 else signf(direction))*.857
        pulling=true
func strike():
    var d=signf(theta)
    cooldown=.642
    side=-d
    pulling=false
    theta=d*LIMIT
    palms.strike(self)
    speed=-d*2.963
    wobble+=d*2.61
    pulse=1.
    strike_at=elapsed
    drag_id=-1
    count+=1
    g.hands.controller.feel("glass",.57+.158*count)
    g.sound.play("strike",[-5.,-2.,.0][count-1])
    g.life.fire(tongue.global_position+Vector3(.169*d,-.146,.0),9+count*5,.29+.061*count)
    if count==3:
        step=ANSWER
        age=.0
        g.book.rang=true
        g.save_game(false)
        g.update_hour()
func spring(t):
    if pulling and cooldown<=.0 and age>=.35:
        speed+=((goal-theta)*123.-speed*14.43)*t
    else:
        speed+=(-31.*sin(theta)-3.15*speed)*t
    theta+=t*speed
    if absf(theta)>=LIMIT:
        if step==PULL and cooldown<=.0: strike()
        else:
            speed*=-.158
            theta=clampf(theta,-LIMIT,LIMIT)
    palms.follow(self,t)
    wobble+=(-38.*sin(swash)-4.66*wobble)*t
    swash+=wobble*t
func tick(dt):
    age+=dt
    elapsed+=dt
    cooldown=maxf(.0,cooldown-dt)
    pulse=maxf(.0,pulse-dt*1.52)
    var keys=g.hands
    if not keys.fanning(): ready_for_hold=true
    if drag_id!=-1: held+=dt
    if (ready_for_hold and keys.fanning() or drag_id!=-1 and held>.571 and not moved) and age>.38:
        if step==TIE or (step==PULL and elapsed-strike_at>1.39): action()
    var focus=bell.global_position
    if step==TIE:
        bell.rotation.z=.024*sin(elapsed*2.83)
        if lifting:
            auto_tie=minf(1.,auto_tie+dt*1.869)
            # Lift in front of the hook, slide the eye over its open
            # end, then let the eye drop onto the bearing.
            var u=auto_tie
            var path=origin.lerp(Vector3(.0,-.274,.066),smoothstep(.0,.647,u))
            path.y=lerpf(origin.y,-.274,smoothstep(.112,.692,u))
            path.z=lerpf(path.z,.0,smoothstep(.628,.928,u))
            path.y=lerpf(path.y,HOME.y,smoothstep(.869,1.,u))
            tongue.position=inside_lip(path)
            var turn=smoothstep(.0,.63,u)
            tongue.rotation.z=angle0*(1.-turn)+.046*sin(turn*TAU)
            var glance=smoothstep(.169,1.,auto_tie) if not g.lens.stop_motion else .0
            g.lens.track(focus+Vector3(-.493,-1.213,1.198-.139*glance),focus+Vector3(-.039*(1.-glance),-.731+.169*glance,.0),44.8-8.29*glance)
            if auto_tie>=1.: lock()
        elif drag_id==-1:
            tongue.position=inside_lip(tongue.position.lerp(loose()+.019*sin(elapsed*2.63)*Vector3.UP,1.-exp(-dt*6.1)))
            tongue.rotation.z=-.048+.066*sin(elapsed*3.77)
    else:
        var left=dt
        while left>.00001:
            var t=minf(.0111,left)
            spring(t)
            left-=t
        bell.rotation.z=swash
        tongue.position=HOME
        tongue.rotation.z=theta
        var push=smoothstep(.0,1.18,elapsed-.41)*smoothstep(.0,.76,age) if step==PULL else 1.
        var finish=smoothstep(.0,1.28,age) if step==ANSWER else .0
        var glance=(1.-smoothstep(.0,.613,age)) if step==PULL and not g.lens.stop_motion else .0
        g.lens.track(focus+Vector3(-.493-.067*push,-1.213+.148*push,1.198-.174*push-.139*glance+.273*finish),
                     focus+Vector3(-.039*(1.-push)*(1.-glance),-.731+.107*push+.169*glance,.0),44.8-8.29*glance)
        if step==ANSWER and age>1.47:
            reply()
            return
    palms.tick(self)
func leave():
    palms.stow()
    g.moments.iris.release()
    if step==ANSWER: reply();return
    tongue.visible=false
    tongue.position=HOME
    tongue.rotation.z=.0
    g.pets.waiting=false
    g.hero.body.visible=true
    g.restore_cargo()
    g.field(.14,.03)
    g.fade=.66
func reply():
    palms.stow()
    g.moments.iris.release()
    g.hero.body.visible=true
    tongue.visible=true
    tongue.position=HOME
    breeze.coast(self)
    g.film.start_chat("bell",g.Tale.finish_bell(g.book),"lin")
