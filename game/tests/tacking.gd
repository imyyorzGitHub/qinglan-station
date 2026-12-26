extends "res://tests/summer_reel.gd"
## A pair of movement studies, using the real stick, character and
## camera. Use movie maker at 60 fps or sample a few poses on the quay.
var track=Vector3.ZERO
var checks=0
var pulses=0

func begin_day():
    g.play()
    g.film.skip()
    book.introduced=true
    book.delivered=true
    book.cat_friend=true
    g.sync()
    g.pets.together=false
    g.prefs.running=false
    hands.hidden=true
    g.ui.hide()
    g.fade=.0
    hands.stick=Vector2.ZERO
    skip_ahead(.82)
    g.fade=.0

func place(x,z,angle):
    h.warp(g.land.at(x,z),angle)
    h.halt=.0
    hands.stick=Vector2.ZERO
    skip_ahead(.682)
    track=h.body.position

func bearing(x,z):
    hands.stick=Vector2(x,z).rotated(g.lens.yaw)

func expose(delta,composition,fov,follow=16.):
    # Carry a little momentum through the cut-back. Without damping,
    # the horizon would stop dead the instant the player changed sign.
    track=track.lerp(h.body.position,1.-exp(-dt*follow))
    var eye=track+delta
    var aim=track.lerp(h.body.position,.536)+composition
    g.lens.staging(eye,aim,fov,.0)
    await frame()
    if h.pivot.stance!=0:pulses+=1
    checks+=1
    check(g.mode=="field" and g.lens.style=="frame" and h.grounded,"clear course")

func perform():
    key(KEY_SHIFT,true)
    if episode!="surf":
        place(2.686,25.82,.0)
        marker("风从身后追来")
        for i in roundi(4.21/dt):
            var t=i*dt
            if t<.361:bearing(0.,0.)
            elif t<1.06:bearing(0.,1.)
            elif t<1.912:bearing(.0,-1.)
            elif t<2.757:bearing(0.,1.)
            else:bearing(0.,0.)
            var beauty=smoothstep(.173,1.544,t)
            var out=smoothstep(1.483,3.911,t)
            var rad=4.381-1.446*beauty+.595*out
            var angle=1.542-.506*beauty-.375*out
            await expose(Vector3(rad*sin(angle),1.611-.521*beauty+.33*out+.36*exp(-pow((t-1.678)/.335,2.)),rad*cos(angle)),Vector3(.0,.803,.0),35.1)
            if done or failed:return
        check(pulses>=2,"on the planks")
        hands.stick=Vector2.ZERO
    if episode!="pier":
        g.pets.route.clear()
        g.pets.together=true
        g.pets.checking=.0
        g.pets.cat.position=g.land.at(-17.105,25.388)
        g.pets.cat.rotation.y=PI*.481
        place(-15.94,24.87,PI*.5)
        var last=pulses
        marker("麦粒，等等我")
        for i in roundi(5.449/dt):
            var t=i*dt
            if t<.423:bearing(0.,0.)
            elif t<1.661:bearing(1.,.0)
            elif t<2.544:bearing(-1.,.074)
            elif t<3.056:bearing(.916,-.498)
            else:bearing(0.,0.)
            var arc=smoothstep(.274,2.349,t)
            var out=smoothstep(2.351,4.982,t)
            var rad=4.242-.771*arc+.412*out
            var angle=-.62+.93*arc+.021*out
            var pos=Vector3(rad*sin(angle),1.61-.832*arc+1.127*out,rad*cos(angle))
            await expose(pos,Vector3(-.217,.742-.101*out,.0),36.3,8.3)
            if done or failed:return
        check(pulses>=last+2,"on the sand")
    hands.stick=Vector2.ZERO
    key(KEY_SHIFT,false)
    print("RUN ",checks," frames, ",pulses," checks on the ground")
