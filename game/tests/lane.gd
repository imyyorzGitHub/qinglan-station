extends "res://tests/curios.gd"
## Talk to residents of different sizes on real slopes. Look at both the
## eye line and the framing of the reaction, including early exits.
const Lane=Game.Tale.Street
const CAST={
    "pu":["print",Vector2(1.33,5.48),Vector2(1.113,.085)],
    "lin":["eight",Vector2(-4.16,-1.49),Vector2(1.053,.466)],
    "tao":["paint",Vector2(3.94,34.014),Vector2(-.991,-.413)],
    "lan":["night_road",Vector2(-.825,.741),Vector2(.127,1.356)],
    "su":["afterglow",Vector2(7.56,-.39),Vector2(-1.038,-.063)],
    "gu":["sunday",Vector2(1.87,17.24),Vector2(-.096,-1.478)]}
var f
var c
var man
func near(who,angle=.0):
    var data=CAST[who]
    var v=data[1]
    var hero=v+data[2].rotated(angle)
    var p=c.people[who]
    p.actor.position=g.land.at(v.x,v.y)
    p.path.clear()
    p.speed=.0
    p.wait=4.
    var at=g.nav.snap(g.land.at(hero.x,hero.y))
    var facing=p.actor.position-at
    g.hero.warp(at,atan2(facing.x,facing.z))
    p.actor.rotation.y=atan2(-facing.x,-facing.z)
    step(.726)
func framed(who,zoom=false):
    var camera=g.lens.cam
    var dim=camera.get_viewport().get_visible_rect().size
    var v=c.where(who)
    var eye=v.to_global(v.bone("Head")*Vector3(.0,.077,.106))
    var u=pos(eye)/dim
    var margin=.163 if zoom else .091
    check(not camera.is_position_behind(eye) and u.x>margin and u.x<1.-margin and u.y>.091 and u.y<.679,
        "%s %s %d faces away or clipped %s"%[who,f.partner,f.number,u])
    if who!="man":check(v.get_child(0).visible,"partner visible")
    return u
func test(who,angle):
    near(who,angle)
    if who=="pu" and angle==.0:
        g.quest.interact("say_pu")
        check("lane:print" in b.tutorial,"recognises bake")
    else:
        f.start_chat("small",Lane.pair(who,CAST[who][0]),who)
    if not check(g.mode=="chat" and f.id=="small" and f.partner==who,"begins talk"):return
    var v=c.where(who)
    for k in 3:
        if not check(f.number==k and g.mode=="chat" and f.strip.size()==3,"speaker"):break
        var line=f.strip[k]
        step(maxf(.5,f.lane.beat+.228))
        var listener=v if line[0]=="man" else man
        check(listener.reply_pose.length()>.011,"moves while listening")
        check(listener.reply_pose.length()<(.102 if g.prefs.reduced else .386),"gentle nod")
        var u=framed(line[0],f.frame=="face")
        if f.frame!="face":
            var t=framed("man" if line[0]!="man" else who)
            check(absf(u.x-t.x)>.148,"separate silhouettes")
        check(g.fairs.radius>.01,"other objects")
        if angle==.0:await snap(who+str(k))
        f.advance(true)
    restore(who)
func restore(who):
    check(g.mode=="field" and not c.anchored and g.fairs.radius==.0,"clear on exit")
    check(man.reply_pose==Vector4.ZERO and c.where(who).reply_pose==Vector4.ZERO,"reset stance")
func run():
    flags=OS.get_cmdline_user_args()
    headless=DisplayServer.get_name()=="headless"
    for word in flags:
        if word.begins_with("prefix="):prefix=word.substr(7)
    await enter({})
    a.leave()
    f=g.film
    c=g.crowd
    man=g.hero.body
    step(.91)
    b.tutorial.append(f.palms.MARK)
    var wallet=b.tender
    var shelf=b.sold.duplicate()
    for who in CAST:
        await test(who,.0)
        if "sweep" in flags:
            for j in 7:await test(who,(j+1)*PI*.25)
    near("su")
    f.start_chat("small",Lane.pair("su","hive"),"su")
    step(.547)
    f.skip()
    restore("su")
    g.prefs.autoplay=true
    near("lin")
    f.start_chat("small",Lane.pair("lin","ten"),"lin")
    step(22.)
    restore("lin")
    check(wallet==b.tender and shelf==b.sold,"unchanged till")
    print("Lane • ",count," checks, ",errors," failed")
    quit(0 if not errors else 1)
