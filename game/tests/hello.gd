extends "res://tests/oncoming.gd"
## Tap a moving person, interrupt the approach with a stick or
## complete the conversation. A free hand can answer their greeting.
var homebound
var passenger
var location
func ready_lane(k):
    if g.mode=="chat":f.skip()
    c.resume()
    alone([k])
    c.reply=""
    c.answered=.0
    x.pose("",.023)
    x.carry_object()
    x.hold=.0
    g.hero.warp(g.land.at(3.18,29.83),PI)
    g.field(.0,.0)
    g.hero.halt=.0
    passenger=c.people[k]
    passenger.greeting=-.01
    passenger.joining=false
    passenger.aside.cancel()
    homebound=passenger.actor
    homebound.paused=false
    homebound.position=g.land.at(3.17,23.81)
    homebound.rotation.y=PI
    passenger.face=PI
    g.quest.auto_tag=""
    g.quest.cool=.0
    spend(.37)
    passenger.travel(g.land,g.nav,Vector2(3.1,18.72),1.7)
    spend(.68)
    check(passenger.pacing() and passenger.speed>1.,k+" mid-stride")
    location=homebound.position

func call_over(k,touch):
    var key="say_"+k
    if touch:
        var where=g.lens.cam.unproject_position(g.quest.station(key))
        check(g.quest.near_point(where)==key,k+" tap")
        g.quest.touch_world(where)
    else:
        check(g.quest.seek(key,true),k+" route")
    check(g.quest.auto_tag==key and g.hero.moving_to,k+" on my way")

func walk_up(k,style):
    ready_lane(k)
    var code=k+str(style)
    if style==1:
        x.carry_object(g.town.kit.make("Blossom",null))
        x.hold=.998
    call_over(k,style!=1)
    var furthest=.0
    var salute=false
    var wave=false
    var action={"pu":"tip","lan":"salute","su":"wave"}[k]
    var t=.0
    var peak=.0
    var jump=false
    var visits=[]
    for i in ceili(4.1/step):
        var old_pos=homebound.position
        if style==2 and t>.235:h.stick=Vector2.RIGHT
        if style==3 and not jump and c.reply!="":
            g.hero.jump()
            jump=true
        g.advance(step)
        t+=step
        peak=maxf(peak,flat(homebound.position-old_pos).length()/step)
        var delta=homebound.position.distance_to(location)
        furthest=maxf(furthest,delta)
        wave=wave or x.gesture=="wave"
        salute=salute or homebound.gesture==action
        if "trace" in flags:
            print(code," %.2f  gap "%t,x.position.distance_to(homebound.position)," ",g.mode," ",x.gesture," ",homebound.gesture," / ",c.reply," ",c.answer_delay," f ",x.position," ",homebound.position," ",g.quest.auto_tag)
        var fraction=homebound.gest_time/homebound.gest_span
        if style==0 and homebound.gesture==action:
            for beat in [.121,.318,.493,.677]:
                var index=visits.size()
                if fraction<beat or beat in visits:continue
                if "shots" in flags:
                    var target=(x.position+homebound.position)*.5+Vector3.UP*1.05-p.stage
                    await shot(k+str(index),Vector3(-2.87,.397,1.104),target,35.)
                    await shot(k+str(index)+"b",Vector3(1.635,.182,-.42),target+Vector3.UP*.079,38.)
                    await shot(k+str(index)+"v")
                visits.append(beat)
        if g.mode!="field" or (style==2 and t>1.152) or (style==3 and t>1.35):break
    h.stick=Vector2.ZERO
    if style==2:
        check(g.mode=="field" and g.quest.auto_tag=="" and not g.hero.moving_to,code+" leave")
        check(peak<2.25 and location.z-homebound.position.z>.693,code+" original path resumes")
        return
    if style==3:
        check(jump and not wave,code+" jumping")
        return
    print(code," ",step," ",t," offset ",furthest," gesture ",salute," reply ",wave," ",g.mode)
    check(g.mode=="chat" and f.partner==k,code+" hello")
    check(furthest<.43 and x.position.distance_to(homebound.position)<2.19,code+" same spot")
    check(salute and wave==(style==0),code+" hands")
    if g.mode=="chat":
        check(homebound.gesture==action,code+" follow through")
        spend(.49)
        if style==0 and "shots" in flags:await shot(k+"chat")
        h.press(KEY_E)
        f.skip()
        check(g.mode=="field",code+" farewell")

func run():
    flags=OS.get_cmdline_user_args()
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    g.saving_disabled=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    g.film.skip()
    x=g.hero.body
    c=g.crowd
    f=g.film
    p=f.porch
    h=g.hands
    g.book.home=true
    g.book.day=2
    g.book.phase=c.Book.WAIT
    for k in ["pu","lan","su"]:
        for style in [0,1,2,3]:
            if "shots" in flags and style!=0:continue
            await walk_up(k,style)
        await process_frame
    g.sound.stop_all()
    print("HELLO ",calls," checks ",bad," failures")
    quit(1 if bad else 0)
