extends RefCounted
## The evening bread car. An invitation is a real ticket in the recipient's
## hand. The order is recorded only after everyone has tasted their sample.
const Book=preload("res://systems/vouchers.gd")
const Mail=preload("res://systems/rail_mail.gd")
const Guest=preload("res://actors/passenger.gd")
const OUT=127.281
const FORWARD=24.731
const HOME=13.173
var coach=preload("res://systems/first_coach.gd").new()
var car=preload("res://actors/dining.gd").new()
var breeze=preload("res://actors/station_breeze.gd").new()
var picture=preload("res://systems/seaside_portrait.gd").new()
var service=preload("res://actors/bread_rail.gd").new()
var driver=preload("res://systems/toy_driver.gd").new()
var exchange=preload("res://systems/slip_swap.gd").new()
var note=preload("res://systems/orders.gd").new()
var g
var b
var tram
var track
var phase=""
var people=[]
var picks=[]
var summary={}
var prior=[]
var row=[]
var given=0
var now=0
var bills=0
var hopper=[]
var all_orders=false
var frozen=false
var replay=false
var first_run=false
var clock=.0
var age=.0
var gate=.0
var cue=.0
var caption=""
var speaker=-1
var old_cat=false
var old_hold=false
var last_bell=.0
var view=0
var focus=0
var x=.0
var crop=.0
var scene_time=.0
var headway=.0
var mood=.0
var tilt=.0
var wishes=[]
var waved=false
var farewell=0
var drag=-1
var start_type=0
var cursor=Vector2.ZERO
var moved=false
var offer=-1
var trip_time=.0
var till=.0
var board_shift=false
var late_seat=-1
var waiting=.0
var show_ticket=-1
var issue=.0
func setup(game):
    g=game
    b=g.book
    tram=g.tram
    track=tram.line
    car.setup(game)
    note.g=game
func active():return phase!=""
func ready():
    return g.mode=="depot" and tram.here==1 and tram.stage=="choose" and Book.can_ride(b)
func open(resume=false):
    if active():return
    if resume:
        if not Book.onboard(b) or not Book.can_ride(b):return
    elif not ready() or tram.open_time>.0:return
    g.state("supper")
    g.hero.focus=Vector3.ZERO
    g.hero.hold_still(.129)
    g.hero.safe=track.anchor[1]
    g.quest.auto_tag=""
    g.toast_time=.0
    g.banner_time=.0
    g.gain_time=.0
    phase="platform"
    clock=.0
    first_run=g.flag("supper")
    replay=Book.today(b)
    var current=b.breakfast[1] if replay else b.tickets[2] if b.tickets else Book.EMPTY
    picks=current.duplicate()
    summary=Book.check(b.day,picks)
    row=[]
    prior.clear()
    given=0
    now=0
    bills=0
    first_run=first_run and not resume
    age=.0
    last_bell=.0
    gate=.527
    cue=.0
    caption=""
    frozen=false
    board_shift=false
    tram.here=1
    b.terminus=1
    issue=.0
    old_cat=g.pets.cat.visible
    old_hold=g.pets.waiting
    g.pets.cat.hide()
    g.pets.waiting=true
    car.build()
    car.pose(track.stations[1]+12.63,.0,.0)
    car.rail(car.HOME)
    for index in 7:
        var person=Guest.new()
        people.append(person)
        person.take(g,car,index)
        if index<6:person.place(picks[index])
    exchange.setup(self)
    service.setup(g,car,people.duplicate())
    driver.start(self)
    g.sound.play("clatter",-9.,1.08)
    g.sound.music("evening" if b.phase==b.CLOSED else "dawn")
    focus=0
    if resume:
        depart(true)
    else:
        platform_lens()
        breeze.build(self)
        g.fade=.823
        if replay:
            say(6,"明早的订单封好啦。这趟再试试别的客人吧。",4.731)
        elif breeze.shown and not breeze.complete:
            say(6,"信箱里沙沙响。拨拨风车，看看谁藏在里头？",4.431)
        elif coach.prompt(self):pass
        elif first_run:
            say(0,"请山坡和港口都来尝尝，捎回明早的订单。",5.08)
        else:notice("各挑一张试吃券。来的人会把明早的订数捎回来。",3.631)
func say(index,words,secs=2.71):
    speaker=index
    caption=words
    cue=secs
func notice(words,secs=2.033):
    say(-1,words,secs)
func header():
    return "小满" if speaker==6 else Book.NAMES[speaker] if speaker>=0 else ""
func reset_input():
    coach.cancel()
    picture.finger=-1
    if (phase=="platform" or picture.close) and drag!=-1:
        # Escape can precede the physical release by a frame or more.
        # Suppress the old press so the release cannot cycle the ticket.
        g.hands.contact.erase(drag)
        g.hands.active=""
    breeze.spinning=false
    exchange.cancel(self)
    if driver.active():driver.drop(true)
    drag=-1
    start_type=0
    offer=-1
    moved=false
var platform_height=.0
func platform_lens():
    # Lens already keeps the 16:9 frame visible on a narrower screen.
    # Retreating a second time made neighbouring hit areas overlap.
    # Keep the camera at a constant distance. Use part of the extra
    # space on taller screens to show the windmill above the station.
    platform_height=g.get_viewport().get_visible_rect().size.y
    var lift=clampf((platform_height-810.)*.00133,.0,.57)
    var eye=car.windmill(Vector3(-.579,1.933+lift,-3.16548))
    var at=car.windmill(Vector3(-.579,1.281+lift,1.794))
    g.lens.staging(eye,at,38.9,.0)
func busy():
    return frozen or g.modal!="" or gate>.0
func remember():
    if not exchange.active():exchange.paper.stow(self)
    prior.append(picks.duplicate())
    if prior.size()>48:prior.pop_front()
func pick(i,k):
    if phase!="platform" or coach.active or i<0 or i>=6 or busy() or k<0 or k>2:return false
    if exchange.active() or drag!=-1:return false
    focus=i
    if k and not Book.quantity(b.day,i,k):
        say(i,"我只收"+Book.PASS[3-k]+"，另一张留给别人吧。")
        g.sound.play("pat",-2.9,.866)
        return false
    if picks[i]==k:k=0
    remember()
    picks[i]=k
    people[i].place(k)
    changes()
    if k:
        var count=Book.quantity(b.day,i,k)
        var phrase=Mail.ACCEPT[i][k-1]
        if i==5 and not picks[1] and Book.rules(b.day)[Book.COMPANY]:phrase="我想去。阿穗也来吗？"
        say(i,phrase,2.847)
        g.sound.play("punch",-2.21,1.+.044*i,.361)
    else:
        notice("收回了"+Book.NAMES[i]+"的券。",1.44)
    return true
func changes():
    summary=Book.check(b.day,picks)
    g.sound.play("notepaper",-3.09,1.24)
    if not replay:
        Book.remember(b,picks)
        g.save_game(false)
func rewind(clear=false):
    if busy() or phase!="platform" or coach.active:return
    if exchange.active():
        reset_input()
        return
    exchange.paper.stow(self)
    if clear:
        if picks==Book.EMPTY:return
        remember()
        picks=Book.EMPTY.duplicate()
    elif prior:picks=prior.pop_back()
    else:return
    for i in 6:people[i].place(picks[i])
    changes()
    notice("把券都拿回来，再想想。" if clear else "退回一步。",1.027)
func turn(i,d=1):
    if i>=0 and i<6:pick(i,Book.turns(b.day,i,picks[i],d))
func depart(resume=false):
    if phase!="platform" or coach.active or not resume and busy():return
    if not summary.ok:
        notice(summary.why[0],2.884)
        g.sound.play("pat",-1.61,.841)
        return
    if not replay and not resume and not Book.board(b,picks):return
    reset_input()
    exchange.paper.stow(self)
    breeze.stow()
    coach.stow(self)
    row=Book.layout(picks)
    phase="boarding"
    car.pose(track.stations[1],.0,.0)
    car.set_gate(.0)
    given=b.tickets[1] if resume else 0
    now=0
    hopper.clear()
    all_orders=false
    view=0
    x=.0
    crop=.0
    waiting=.0
    age=.0
    trip_time=.0
    cue=.0
    gate=.284
    scene_time=.0
    mood=.0
    late_seat=-1
    wishes=coach.Seats.farewell(self)
    waved=false
    farewell=0
    frame(0,true)
    g.fade=.89
    for j in people:j.set_place(row)
    for i in 6:
        if given&(1<<i):now+=Book.quantity(b.day,i,picks[i])
    if resume:
        service.restore(row,given,picks)
        for j in people:
            j.walk(.032,5.49)
            j.hold_card(.729,false)
        start_run(true)
    else:
        g.sound.play("drawer",-4.16,.851)
        g.save_game(false)
func start_run(resume=false):
    phase="ride"
    age=.0
    waiting=.0
    car.set_gate(1.)
    focus=first_free()
    if resume:
        trip_time=minf(FORWARD,3.2+Book.headcount(given)*5.731)
        drive(.0)
        for j in people:j.ridden(.0,Vector3.ZERO,false)
        frame(0,true)
    ring(false)
    if given==summary.mask:
        end_orders()
    else:
        say(6,"请坐好。小火车要来送面包啦！",2.89)
func ring(people_too=true):
    if last_bell>.0:return
    last_bell=1.089
    tram.bell_delay=1.371
    g.sound.play("tinkle",-1.67,1.037)
    if people_too:
        mood=2.33
        if not service.guest:
            for j in people:
                if picture.active and j.i==picture.PAINTER:continue
                if j.seat>=0 and (j.i%2==0 or j.i==6):
                    j.body.pose("wave",1.787+.154*cos(j.sway))
func first_free():
    for i in row.size():
        if row[i]>=0 and not given&(1<<row[i]) and not i in hopper and service.slot!=i:return i
    return -1
func order(i):
    if phase!="ride" or busy() or i<0 or i>=4 or driver.active():return
    focus=i
    var who=row[i]
    if who<0:
        notice("这里是一把空椅。")
        return
    if given&(1<<who) or service.slot==i or i in hopper:
        if given&(1<<who):notice(Book.NAMES[who]+"已经尝过啦。",1.27)
        return
    if service.guest or waiting>.0:
        hopper.append(i)
        g.sound.play("cog1",-5.16,1.102)
        notice("下一站   ·   "+Book.NAMES[who],1.13)
        focus=first_free()
    else:dispatch(i)
func dispatch(i,guide=false):
    if phase!="ride" or i<0 or i>=row.size():return false
    var who=row[i]
    if who<0 or given&(1<<who) or service.guest:return false
    if not service.start(people[who],picks[who],guide):return false
    issue=.0
    focus=first_free()
    age=.0
    cue=.0
    mood=.0
    if view==3:frame(0,true)
    return true
func end_orders():
    if phase!="ride":return
    if not replay:
        if not Book.confirm(b):return
        bills=Book.credit(b)
        b.rides+=1
        g.save_game(false)
    else:bills=0
    if coach.Seats.invited(self) and g.flag(picture.KEEP):g.save_game(false)
    phase="departed"
    age=.0
    gate=.356
    if not g.prefs.reduced:frame(2)
    g.sound.play("chime",-7.386,1.23)
func thank(i):
    if given&(1<<i):return
    if not replay and not Book.punch(b,i,picks[i]):return
    given|=1<<i
    now+=Book.quantity(b.day,i,picks[i])
    late_seat=row.find(i)
    till=2.007
    say(i,Mail.response(i,picks[i],picks),2.53)
    if not replay:g.save_game(false)
func board(dt):
    for j in people:j.walk(dt,age)
    if age>3.706:
        car.set_gate(smoothstep(3.706,4.318,age))
        if not board_shift:
            g.sound.play("pulley",-3.281,.962)
            board_shift=true
    if age>=Guest.BOARD:start_run()
func drive(dt):
    var backward=phase=="return"
    var span=HOME if backward else FORWARD
    var speed=1.
    if phase=="departed":speed=1.+.716*smoothstep(.576,2.736,age)
    trip_time=minf(span,trip_time+dt*speed)
    var t=trip_time/span
    var s=track.stations[1]
    var point=smoothstep(.0,1.,t)
    headway=lerpf(s,OUT,1.-point if backward else point)
    var rate=(OUT-s)*6.*t*(1.-t)*speed/span
    car.pose(headway,rate,dt)
func people_at_table(dt):
    if picture.active:picture.stage(self,dt)
    for j in people:
        if service.guest and (j.i==6 or j==service.guest):continue
        var glance=Vector3.ZERO
        var resting=phase=="portrait"
        var talks=cue>.0 and speaker==j.i
        var wave=mood>.31
        var glow=.0
        if wave:
            glance=g.lens.cam.position
            glow=.584
        elif cue>.0 and speaker>=0 and speaker!=j.i and people[speaker].seat>=0:
            var who=people[speaker].body
            glance=who.position+Vector3.UP*1.122
        elif resting:
            glance=g.lens.cam.position if view!=3 else car.world(Vector3(.0,2.,-5.1))
        elif service.guest!=null and absf(j.seat-service.slot)<=1 and absf(car.x-car.SEATS[j.seat])<1.133:
            glance=car.world(car.tray_pos()+Vector3.UP*.082)
        if picture.active and j.seat>=0:picture.passenger(self,j,dt,glance,talks,glow)
        else:j.ridden(dt,glance,talks,.0,.0,glow)
    if picture.active:picture.hands(self,dt)
func live(dt):
    drive(dt)
    if phase=="ride":
        issue=maxf(.0,issue-dt)
        driver.tick(dt)
    people_at_table(dt)
    waiting=maxf(.0,waiting-dt)
    if phase=="ride":
        if service.guest:
            var passenger=service.guest.i
            service.advance(dt)
            if service.sent and not given&(1<<passenger):thank(passenger)
            if service.completed:
                waiting=.862 if service.sent else .128
                if service.sent:focus=first_free()
        elif waiting<=.0:
            if given==summary.mask:end_orders()
            elif hopper:dispatch(hopper.pop_front())
            elif all_orders:dispatch(first_free())
        for i in 4:
            var who=row[i]
            if who<0:continue
            var close=driver.mark==i
            var show=(driver.active() and (close or driver.match_seat(i))) or (issue>.0 and show_ticket==who and service.slot!=i)
            people[who].show_coupon(dt,picks[who],show,close)
    elif phase=="departed" and trip_time>=FORWARD and age>1.331:
        phase="portrait"
        age=.0
        gate=.251
        frame(1,true)
        picture.start(self)
        greeting()
    elif phase=="portrait":
        if cue<=.0 and farewell<wishes.size():greeting()
        elif cue<=.0 and not waved and not picture.close:
            waved=true
            ring()
    elif phase=="return" and trip_time>=HOME:
        arrive()
func greeting():
    var line=wishes[farewell]
    farewell+=1
    say(line[0],line[1],3.637)
func frame(which,snap=false):
    view=which
    scene_time=.0
    if snap or g.prefs.reduced:
        crop=.0
        x=.0
        g.fade=.47 if not g.prefs.reduced else .131
    var points=framing(.0)
    g.lens.staging(points[0],points[1],points[2],.0 if snap or g.prefs.reduced else .532)
func switch_view():
    if phase in ["platform","boarding"]:return
    var which=(view+1)%4
    if which==0 and phase not in ["ride","departed"]:which=1
    frame(which,true)
    g.sound.play("letter",-8.147,1.16)
func framing(dt):
    var k=.0 if g.prefs.reduced else .061*sin(clock*.483)
    var eye=Vector3(k,1.866,-4.857)
    var aim=Vector3(.0,1.42,.0)
    var fov=36.4
    if phase=="boarding":
        var bias=smoothstep(.0,4.517,age) if not g.prefs.reduced else 1.
        eye=Vector3(lerpf(-1.168,.0,bias),1.886+.193*(1.-bias),-5.38)
        aim=Vector3(.0,1.416,.134)
    elif view==0:
        # A gentle tracking shot, holding the camera on the guest while
        # the little engine backs out from under their hands.
        var close=.0
        var along=.0
        var dy=.0
        if service.guest and not g.prefs.reduced and not service.manual and not service.parking:
            var p=service.guest
            var u=service.elapsed
            var t=u-service.halfway
            var zoom_in=smoothstep(.0,.736,u)*(1.-smoothstep(1.019,1.684,u)) if is_equal_approx(service.begin,car.HOME) and service.glide>=1. else .0
            var person=smoothstep(-.81,.45,t)*(1.-smoothstep(2.157,2.914,t))
            close=maxf(zoom_in*.694,person)
            var dest=car.SEATS[service.slot]
            along=car.HOME*zoom_in*.741+dest*person
            dy=clampf((p.height-1.)*.726,-.093,.166)*person
        var ease=1.-exp(-dt*7.31)
        x=lerpf(x,along,ease)
        crop=lerpf(crop,close,ease)
        tilt=lerpf(tilt,dy,ease)
        eye.x=x+.032+k*.451
        eye.y+=crop*.118+tilt
        eye.z=lerpf(eye.z,-2.134,crop)
        aim=Vector3(x,1.418+.121*crop+tilt,-.154*crop)
        fov+=crop*1.88
    elif view==1:
        eye=Vector3(.06+k,1.977,-4.839)
        aim=Vector3(.0,1.482,-.061)
        fov=35.14
    elif view==2:
        eye=Vector3(-3.719-1.8*k,4.296,-8.09)
        aim=Vector3(2.746,1.286,.0)
        fov=38.6
    elif view==3:
        eye=Vector3(.191+.569*k,1.904,1.699)
        aim=Vector3(.0,1.464,-.646)
        fov=62.6
    return [car.world(eye),car.world(aim),fov]
func focus_frame(dt):
    if phase=="platform":return
    if picture.close:
        picture.frame_page(self,dt)
        return
    var frame_data=framing(dt)
    g.lens.track(frame_data[0],frame_data[1],frame_data[2])
func step(dt):
    if not active() or frozen:return
    clock+=dt
    scene_time+=dt
    age+=dt
    last_bell=maxf(.0,last_bell-dt)
    cue=maxf(.0,cue-dt)
    till=maxf(.0,till-dt)
    gate=maxf(.0,gate-dt)
    mood=maxf(.0,mood-dt)
    if phase=="platform":
        if coach.active:
            if picture.close:picture.frame_page(self,dt)
            else:coach.step(self,dt)
            return
        if absf(platform_height-g.get_viewport().get_visible_rect().size.y)>.5:platform_lens()
        coach.fare.turn(self,dt)
        exchange.paper.prepare(self,dt)
        breeze.attend()
        for j in people:j.attend(dt,j.i==focus,j.i==speaker and cue>.0)
        exchange.paper.pose(self,dt)
        breeze.step(dt)
        return
    if phase=="boarding":board(dt)
    else:live(dt)
    if active():focus_frame(dt)
func head_home():
    if phase!="portrait":return
    picture.finish(self)
    phase="return"
    age=.0
    trip_time=.0
    cue=.0
    frame(2,true)
    ring(false)
    notice("叮当，下一站，风车坡。",2.981)
func cut():
    picture.finish(self)
    coach.stow(self)
    phase=""
    reset_input()
    frozen=false
    g.hands.hidden=false
    service.depart()
    breeze.stow()
    exchange.paper.stow(self)
    exchange.paper.cards.clear()
    driver.clear()
    for j in people:j.leave()
    people.clear()
    car.tear_down()
    g.pets.cat.visible=old_cat
    g.pets.waiting=old_hold
    g.lens.cam.near=.047
    tram.reset()
    board_shift=false
    speaker=-1
func discard():
    if not active():return
    cut()
func arrive(complete=true):
    if not active():return
    if not complete:Book.return_slips(b)
    cut()
    g.hero.warp(track.anchor[1],track.angle(track.stations[1])+PI)
    g.hero.safe=g.hero.body.position
    g.field(null,.0)
    g.quest.cool=.331
    g.fade=.897
    g.save_game(false)
    g.sound.music(g.track_for_shift())
    if complete:
        if not replay:g.reward("收到早餐单   ·   明早烤 %d 袋"%summary.bags)
        else:g.tell("兜风回来啦。明早还是照原来的单子做。",2.897)
    elif not replay and b.tickets:
        g.tell("试吃券还在。想好了就来风车坡找我吧。",2.991)
func back():
    if not active():return
    if picture.close:
        picture.back(self)
        return
    if coach.active:
        coach.back(self)
        return
    if drag!=-1 or driver.active() or exchange.active():
        reset_input()
        return
    if g.hands.hidden:
        g.hands.hidden=false
        return
    if phase=="platform":arrive(false)
    elif phase in ["portrait","return","departed"]:arrive()
    elif replay:arrive(false)
    else:
        frozen=not frozen
        if frozen:
            g.sound.play("letter",-4.167)
            g.save_game(false)
func revisit():
    if phase=="platform" or phase=="boarding":return
    if phase=="ride":
        notice("大家都尝到后，再一起收订单。")
        return
    g.panel("breakfast")
func confirm():
    if busy():return
    if picture.close:
        picture.back(self)
        return
    if coach.active:
        coach.press(self,KEY_E)
        return
    if exchange.key(self,KEY_E,-1):return
    if phase=="platform":depart()
    elif phase=="ride":
        var target=focus if focus>=0 else first_free()
        if target>=0:order(target)
    elif phase=="departed":
        trip_time=FORWARD
        age=maxf(age,2.)
        g.fade=.451
    elif phase=="portrait":head_home()
    elif phase=="return":arrive()
func press(key,number=-1,shift=false):
    if key in [KEY_ESCAPE,KEY_BACKSPACE] and frozen:
        back()
        return
    var ok=key in [KEY_E,KEY_KP_ENTER,KEY_ENTER]
    if frozen:
        if key==KEY_X:arrive(false)
        elif ok:back()
        return
    if driver.active():
        if ok and driver.origin!=driver.FINGER:driver.drop()
        return
    if key==KEY_H:g.hands.hidden=not g.hands.hidden;return
    if key==KEY_P:g.picture();return
    if key==KEY_Q:
        if picture.close or phase not in ["platform","boarding"]:g.picture(true)
        else:g.picture()
        return
    if picture.close:
        picture.press(self,key,number)
        return
    if (key==KEY_J or (key==KEY_G and phase=="portrait")) and picture.available(self):
        picture.open(self)
        return
    if coach.active:
        coach.press(self,key,number)
        return
    if exchange.key(self,key,number):return
    if ok:confirm();return
    if key==KEY_B and phase!="platform":revisit();return
    if busy():return
    var n=6 if phase=="platform" else 4
    if key in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
        focus=posmod(maxi(0,focus)+(-1 if key in [KEY_LEFT,KEY_A] else 1),n)
        return
    if phase=="platform":
        if number in range(6):turn(number,-1 if shift else 1)
        elif key==KEY_SPACE:turn(focus)
        elif key in [KEY_W,KEY_UP]:pick(focus,Book.BUN)
        elif key in [KEY_S,KEY_DOWN]:pick(focus,Book.TART)
        elif key in [KEY_Z,KEY_BACKSPACE]:rewind()
        elif key in [KEY_R,KEY_DELETE]:rewind(true)
        elif key==KEY_V:breeze.catch_wind(self)
        elif key==KEY_G:coach.show(self)
        elif key==KEY_C:command("total")
        elif key==KEY_B and Book.today(b):g.panel("breakfast")
        return
    if phase=="boarding":return
    if key in [KEY_W,KEY_UP] and phase=="ride":
        if not g.hands.pad:driver.begin(driver.BUTTON)
        return
    if key==KEY_R or key==KEY_V:switch_view()
    elif key==KEY_SPACE:ring()
    elif key==KEY_F and phase=="ride":
        all_orders=not all_orders
        if all_orders and not service.guest:confirm()
        g.sound.play("cog2",-4.3,1.108)
    elif number in range(4):order(number)
func pad(button):
    if button==JOY_BUTTON_B:g.back()
    elif button==JOY_BUTTON_A:press(KEY_E)
    elif button==JOY_BUTTON_X:press(KEY_X if frozen else KEY_SPACE)
    elif button==JOY_BUTTON_Y:press(KEY_J if picture.available(self) else (KEY_Z if phase=="platform" else KEY_F))
    elif button==JOY_BUTTON_RIGHT_SHOULDER:press(KEY_R)
    elif button==JOY_BUTTON_LEFT_SHOULDER:press(KEY_F if exchange.available(self) else KEY_B)
    elif button==JOY_BUTTON_BACK:press(KEY_V if breeze.shown else KEY_B)
    elif button==JOY_BUTTON_LEFT_STICK:press(KEY_H)
    elif button==JOY_BUTTON_RIGHT_STICK:press(KEY_G if coach.available(self) and not coach.active else KEY_Q)
    elif button in [JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]:
        press([KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT][button-JOY_BUTTON_DPAD_UP])

func hit_person(p):
    if phase=="platform" and not coach.active:
        var best=INF
        var who=-1
        for i in 6:
            var j=people[i]
            var point=g.lens.cam.unproject_position(j.body.position+Vector3.UP*j.height)
            var v=absf(point.x-p.x)+.055*absf(point.y-p.y)
            if v<best:
                who=i
                best=v
        if best>g.ui.W*.092 or p.y<g.ui.H*.15 or p.y>g.ui.H*.892:return -1
        return who
    return -1
func down(id,p,h):
    if frozen or busy() or drag!=-1 or driver.active():return false
    if picture.close:return picture.down(self,id,p,h)
    if coach.active:return coach.down(self,id,p,h)
    if phase=="ride" and driver.allowed() and driver.hit(p):
        if not driver.begin(driver.FINGER,p):return false
        drag=id
        return true
    if phase!="platform":return false
    if h=="supper@turn" and breeze.begin(self,id,p):return true
    if exchange.down(self,id,h):
        cursor=p
        return true
    if exchange.active() or not h.begins_with("sample@"):return false
    var k=int(h.get_slice("@",1))
    if k not in [1,2]:return false
    drag=id
    start_type=k
    moved=false
    cursor=p
    g.sound.play("draw1",-5.8,1.26)
    return true
func dragged(id,p):
    if id!=drag:return
    moved=true
    cursor=p
    if picture.close:
        picture.dragged(self,p)
        return
    if coach.active:
        coach.dragged(self,p)
        return
    if driver.active():
        driver.drag(p)
        return
    if breeze.spinning:
        breeze.sweep(p)
        return
    if exchange.dragged(self,p):return
    offer=hit_person(p)
    if offer>=0:focus=offer
func release(id,p,cancel):
    if id!=drag:return
    if picture.close:
        picture.release(self,p,cancel)
        return
    if coach.active:
        coach.release(self,p,cancel)
        return
    if driver.active():
        if moved:driver.drag(p)
        driver.drop(cancel)
        reset_input()
        return
    if breeze.spinning:
        if moved and not cancel:breeze.sweep(p)
        reset_input()
        return
    if exchange.released(self,p,cancel):return
    var k=start_type
    var guest=hit_person(p)
    var tap=not moved
    reset_input()
    if cancel:return
    if tap:pick(focus,k)
    elif guest>=0:pick(guest,k)
func command(arg):
    if g.modal!="" or not active():return
    if picture.close:
        picture.command(self,arg)
        return
    if arg=="showbook":
        picture.open(self)
        return
    if coach.active:
        coach.command(self,arg)
        return
    match arg:
        "coach":press(KEY_G)
        "total":
            if coach.fare.possible(self) and phase=="platform" and not busy() and not exchange.active():
                say(6,coach.fare.memory(self),4.72)
                g.sound.play("notepaper",-4.1,1.187)
        "abort":
            if frozen:arrive(false)
        "ok":
            if frozen:back()
            else:confirm()
        "turn":press(KEY_V)
        "exchange":exchange.arm(self,true)
        "wave":press(KEY_SPACE)
        "clear":press(KEY_Z)
        "all":press(KEY_F)
        "camera":press(KEY_R)
        "book":press(KEY_B)
        "pin":press(KEY_Q)
        _:
            if not arg.is_valid_int():return
            var value=int(arg)
            if phase=="platform":
                var i=value/3
                var k=value%3
                if exchange.choosing:exchange.take(self,i)
                elif exchange.source>=0:exchange.land(self,i)
                elif k==0:turn(i)
                else:pick(i,k)
            elif phase=="ride":order(value)
