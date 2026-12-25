extends "res://tests/porch.gd"
## Pu always finds the same stitch. Lan can return a salute while
## looking down at her daughter. Check the fingertips after the full
## shoulder, collar, elbow, wrist and finger chain has been evaluated.
const Cap=preload("res://actors/hat_tip.gd")
var wrist=.0
var travel=.0
var reach=.0
var min_space=.2
var counts=0
var trace=[]
var twist=[]
var worst_speed=[]
var actor

func trial(k,look,tag,show=true):
    var v=actor
    var post=k=="pu"
    var id="L" if post else "R"
    var hand="Hand"+id
    var fore="Fore"+id
    v.position=g.land.at(3.18,24.72) if g!=null else Vector3.ZERO
    v.rotation.y=.0
    v.show()
    v.terrain=g.nav if g!=null else null
    v.hat_angle=.0
    v.helm=.0
    v.target=v.position+look
    v.pose("",.1)
    for i in 22:v.tick(.042,.0)
    var prev=v.bone(hand).origin
    v.pose("tip" if post else "salute",1.63 if post else 1.392)
    var n=0
    var next=.052
    var s=1. if post else -1.
    for frame in ceili(v.gest_span/step)+3:
        v.tick(step,.0)
        var t=v.gest_time/v.gest_span
        var cap=v.bone("Hat")
        var location=cap*(Cap.FELT if post else Cap.VISOR)
        var contact=v.bone("IndexTip"+id)*(Cap.PAD if post else Cap.TIP)
        var thumb=v.bone("ThumbTip"+id)*Cap.THUMB
        var mid=(contact+thumb)*.5 if post else contact
        var mark=v.bone(hand)
        var elbow=v.bone(fore).origin
        var angle=rad_to_deg((mark.origin-elbow).angle_to(mark.basis*v.sk.get_bone_rest(v.index[hand]).origin))
        var speed=mark.origin.distance_to(prev)/step
        var d=location.distance_to(mid)
        var local=cap.affine_inverse()
        var row=[k,t,look,d,angle,local*contact,local*thumb,local*mark.origin]
        if speed>travel:
            travel=speed
            worst_speed=[row,prev,mark.origin]
        if angle>wrist:
            wrist=angle
            twist=row
        if t>.307 and t<.651:
            counts+=1
            if post:min_space=minf(min_space,thumb.distance_to(contact))
            if d>reach:
                reach=d
                trace=row
        if "report" in flags and frame%3==0:print(k," t=%.3f d_mm=%7.3f arc=%5.1f w=%.2f "%[t,d*1000.,angle,speed],local*contact," ",local*thumb," ",local*mark.origin)
        prev=mark.origin
        if show and t>=next:
            var center=v.to_global(Vector3(.0,1.176,.123))-p.stage
            var shot_id=tag+str(n)
            await shot(shot_id,Vector3(.613*s,.131,1.529),center,34.)
            if n in [2,3,4,6]:
                await shot(shot_id+"a",Vector3(.643*s,.103,.319),v.to_global(location+Vector3(.0,-.055,-.076))-p.stage,37.)
                await shot(shot_id+"b",Vector3(.091*s,.349,.618),v.to_global(location+Vector3(.0,-.053,-.06))-p.stage,35.)
            next=[.163,.26,.321,.454,.553,.653,.749,.859,.953,10.][n]
            n+=1
    v.hide()

func run():
    flags=OS.get_cmdline_user_args()
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
    if DisplayServer.get_name()!="headless" or "full" in flags:await village()
    await study()

func village():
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
    f=g.film
    p=f.porch
    g.book.home=true
    g.hero.warp(g.land.at(3.2,29.),PI)
    g.field(.0,.0)
    g.advance(.07)
    g.town.tick(.4)
    for resident in g.crowd.people: g.crowd.where(resident).hide()
func study():
    const Crowd=preload("res://actors/crowd.gd")
    for k in ["pu","lan"]:
        if ("pu" in flags or "lan" in flags) and k not in flags:continue
        if g!=null:actor=g.crowd.where(k)
        else:
            actor=Crowd.Actor.new()
            root.add_child(actor)
            actor.dress(Crowd.FACES[k],true,5.45 if k=="pu" else 2.45)
            actor.scale=Vector3.ONE*Crowd.SIZE[k]
        wrist=.0
        travel=.0
        counts=0
        reach=.0
        await trial(k,Vector3(.0,1.336,2.214),k,g!=null)
        if "angles" in flags:
            for y in [.882,1.336,1.934]:
                for z in [.62,1.455]:
                    for side in [-1.3,-.421,.338,1.1]:await trial(k,Vector3(side,y,z),k,false)
        print(k," samples ",counts," wrist ",wrist," reach mm ",reach*1000.," speed ",travel," pinch mm ",min_space*1000.)
        print("max ",trace," turn ",twist)
        print("fastest ",worst_speed)
        check(counts>3 and reach<.0012,k+" visor")
        check(wrist<43.,k+" wrist")
        check(travel<4.74,k+" controlled swing")
        if k=="pu":check(min_space>.012 and min_space<.02,k+" pinch")
        if not g:actor.free()
    if g:g.sound.stop_all()
    print("GREETINGS ",calls," checks ",bad," failures")
    quit(1 if bad else 0)

func check(ok,what):
    calls+=1
    if not ok:
        printerr("FAIL ",what)
        bad+=1
