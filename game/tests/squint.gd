extends "res://tests/porch.gd"
## Use normal calls for caress, portrait, whisper and a nuzzle. Verify
## that answering stays optional and that either action can yield to walking.
var c
var cat
var pet
var gap=.0
var clearance=1.
func ask():
    if g.touch:
        if DisplayServer.get_name()=="headless":h.invoke("blink")
        else:
            g.ui.queue_redraw()
            await process_frame
            await RenderingServer.frame_post_draw
            var hit=Vector2(164.,g.ui.H-65.)
            check(g.ui.hit_at(hit)=="blink","touch action")
            h.down(3,hit,false,true)
            h.up(3,hit)
    elif h.pad:
        h.gamepad(JOY_BUTTON_LEFT_SHOULDER,true)
        h.gamepad(JOY_BUTTON_LEFT_SHOULDER,false)
    else:h.press(KEY_F)
    check(c.blink_time==.0,"invite")

func witness():
    await ask()
    var prev=.0
    var half1=.0
    var half2=.0
    var hers=.0
    var his=.0
    var away=.0
    var eyes=[]
    var chin=1.
    for j in ceili(4.62/step):
        g.advance(step)
        var t=c.blink_time
        gap=maxf(gap,c.grip_error)
        var a=pet.face.global_transform
        var b=x.global_transform*x.bone("Head")
        var eyes_at=b*Vector3(.0,.092,.123)
        var cheek=pet.face.to_global(Vector3(.092,.019,.041))
        var ear_point=pet.ears[0].to_global(Vector3(.033,.086,.0))
        clearance=minf(clearance,eyes_at.distance_to(ear_point))
        chin=minf(chin,cheek.distance_to(b*Vector3(.0,-.028,.096)))
        check(cat.lid>=.0 and cat.lid<=1.00001 and x.eye_lid>=-.001 and x.eye_lid<=1.0001,"eye range")
        check(g.mode=="companion" and c.front and c.phase=="walk","safe pose")
        if t>=.0 and t<1.487:away=maxf(away,cat.lid)
        if t>=.0 and t<2.086:hers=maxf(hers,x.slow_blink)
        if t>=1.846 and t<2.13:half1=maxf(half1,cat.lid)
        if t>=2.15 and t<2.444:half2=maxf(half2,cat.lid)
        if t>2.6 and t<3.42:his=maxf(his,cat.lid)
        for mark in [.256,.56,.74,1.04,1.49,1.88,2.21,2.65,2.983,3.42,3.741,4.225]:
            if prev<mark and t>=mark:
                eyes.append([snappedf(t,.01),snappedf(1.-x.eye_lid,.01),snappedf(cat.lid,.01)])
                if "trace" in flags:
                    print("pose ",mark,"  eye ",eyes_at,"   cat ",a.origin,"  ",cat.gaze,"   ",c.grip_error," local ",x.to_local(ear_point))
                await shot("say"+str(roundi(100.*mark)))
        if t>=.4:check(g.prints.where()=="眨眼的秘密","caption")
        prev=t
    print("Acknowledgement t / girl / cat ",eyes,"  palms=",gap,"   chin=",chin,"  ear=",clearance)
    check(gap<.012,"secure grip")
    check(away<.136,"wait to respond")
    check(half1>.261 and half1<.953 and half2>.353 and half2<.971,"two half blinks")
    check(chin>.062 and clearance>.064,"room to turn")
    check(hers>.91 and his>.911 and c.answers==1,"a full exchange")
    check(c.blink_time<.0 and cat.response==.0 and x.slow_blink==.0 and cat.lid<.081,"return to neutral")
    await shot("rest")
    await ask()
    spend(.586)
    h.press(KEY_SPACE)
    spend(.666)
    check(c.nuzzles==1 and c.nestling>.892 and c.blink_time<.0 and cat.lid>.85 and cat.response==.0,"curl on demand")
    await shot("hug")
    spend(1.616)
    await ask()
    spend(1.732)
    var pt=x.position
    h.keys[KEY_S]=true
    spend(.867)
    h.keys.erase(KEY_S)
    check(not c.front and c.blink_time<.0 and c.regard==.0 and x.position.distance_to(pt)>.21,"walk out")
    check(cat.response==.0 and x.slow_blink==.0,"relax both")
    h.press(KEY_R)
    spend(.767)
    await ask()
    spend(1.614)
    h.press(KEY_E)
    spend(1.472)
    check(g.mode=="field" and x.desired_load and x.vessel=="Saltbread","return to errand")
    check(c.answers==1 and g.lens.style=="follow" and not pet.hugged and pet.cat.visible,"nothing stuck")
    await shot("back")
func run():
    flags=OS.get_cmdline_user_args()
    prefix="wink"
    for option in flags:
        if option.begins_with("prefix="):prefix=option.substr(7)
        if option.begins_with("fps="):step=1./float(option.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    h=g.hands
    f=g.film
    x=g.hero.body
    p=f.porch
    c=g.pal
    pet=g.pets
    cat=pet.mien
    g.touch="touch" in flags
    h.pad="pad" in flags
    g.prefs.large="large" in flags
    g.prefs.reduced="reduced" in flags
    spend(.512)
    g.play()
    f.skip()
    spend(3.573)
    if "sailor" in flags or "apron" in flags:
        g.book.clothes=2 if "sailor" in flags else 1
        g.loft.chest.restore(g)
    g.quest.seek("cat",true)
    for j in ceili(17./step):
        if g.mode=="act":break
        spend(step)
    check(c.phase=="pat","greet")
    h.press(KEY_E)
    spend(2.673)
    check(c.phase=="walk" and g.mode=="companion","lift")
    h.press(KEY_R)
    spend(1.338)
    check(c.front,"portrait")
    await shot("start")
    await witness()
    print("Blink ",calls," checks, ",bad," errors")
    g.sound.stop_all()
    await create_timer(.211).timeout
    quit(1 if bad else 0)
