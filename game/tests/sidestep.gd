extends "res://tests/oncoming.gd"
## Plant both shoes, one at a time, on the boardwalk and the road.
const SAMPLES=preload("res://tests/cobbles.gd").SPOTS
var low=2.
var high=-1.
var error=0.
var ratio=[]
var boots=[]
var skates=[]
var attempted=0
var largest=.0
var ankle=.0
var closest=1.7

func inspect(passer,row,prev,hold):
    var v=passer.actor
    var s=passer.aside
    var any=10.
    var legs=[]
    for k in 2:
        var suffix="L" if k==0 else "R"
        var shoe=v.global_transform*v.bone("Foot"+suffix)
        var toes=v.global_transform*v.bone("Toe"+suffix)
        var gap=10.
        var boot=shoe*Vector3(.0,-.0802,.0)
        legs.append(boot)
        for j in SAMPLES.size():
            var at=(shoe if j<6 else toes)*SAMPLES[j]
            var below=at.y-g.nav.support(at)
            gap=minf(gap,below)
        if gap<low:
            low=gap
            boots=[row,k,boot,s.elapsed/s.duration,s.lifted[k],v.boots[k].margin,s.depth]
        any=minf(any,gap)
        var planted=s.lifted[k]<.0001
        if prev[k]!=null and hold[k] and planted:
            var travel=flat(boot-prev[k]).length()
            ratio.append(travel)
            if travel>error:
                error=travel
                skates=[row,k,boot,s.elapsed/s.duration,s.lifted[k],v.boots[k].margin,s.depth]
        hold[k]=planted
        prev[k]=boot
        largest=maxf(largest,gap)
        ankle=minf(ankle,v.boots[k].margin)
        total+=1
    closest=minf(closest,legs[0].distance_to(legs[1]))
    if any>high:high=any

func together(mid,who,dir,turn,pace,tag=""):
    alone([who])
    var passer=c.people[who]
    passer.aside.cancel()
    var v=passer.actor
    v.paused=false
    var post=ground(mid)
    var start=ground(mid-dir*4.728)
    v.position=post
    v.rotation.y=atan2(-dir.x,-dir.z)+turn
    passer.face=v.rotation.y
    passer.greeting=-.01
    g.hero.warp(start,atan2(dir.x,dir.z))
    g.hero.halt=.0
    g.field(g.hero.body.rotation.y+PI,.0)
    g.town.tick(.35)
    for j in 12:
        g.hero.tick(step,Vector2.ZERO,.0,false,false,true,c)
        c.tick(step,x.position,null,true)
    var prev=[null,null]
    var hold=[false,false]
    var active=false
    var n=0
    var crossings=0
    var minimum=5.
    var row=[post,who,dir,turn,pace,1./step]
    var back=-dir
    var side=Vector3(dir.z,.0,-dir.x)
    for frame in ceili(2.816/step):
        var s=passer.aside
        g.hero.tick(step,street(dir),.0,pace,false,true,c)
        c.tick(step,x.position,null,true)
        var d=x.position-v.position
        minimum=minf(minimum,d.length())
        if s.active():
            inspect(passer,row,prev,hold)
            active=true
            if tag!="":
                var frac=s.elapsed/s.duration
                if frac>=(.017+n*.127):
                    await shot(tag+str(n),-side*1.976+Vector3.UP*.34+back*2.766,post+Vector3.UP*.72-side*.391-p.stage,34.6)
                    n+=1
        elif active:
            crossings+=1
            if tag!="" and crossings in [6,13,19]:
                await shot(tag+"b"+str(crossings),-side*3.428+Vector3.UP*.451+back*1.093,post+Vector3.UP*.794-side*.426-p.stage,36.8)
        if dir.dot(d)>2.13:break
    attempted+=1
    if active:count+=1
    if minimum<best:
        best=minimum
        record=row
func run():
    flags=OS.get_cmdline_user_args()
    for z in flags:
        if z.begins_with("prefix="):prefix=z.substr(7)
        if z.begins_with("fps="):step=1./float(z.substr(4))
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
    c=g.crowd
    c.resume()
    c.stoop=null
    c.smith=null
    c.flowers=null
    c.painter=null
    g.hero.spawned=DisplayServer.get_name()!="headless"
    var pier=Vector3(3.2,.0,25.8)
    var road=Vector3(3.2,.0,14.)
    for who in ["pu","su","lan","gu"]:
        g.book.home=true
        await together(pier,who,Vector3.BACK,.0,true,who)
        if "view" in flags:continue
        await together(road,who,Vector3.FORWARD,.0,false)
        await together(road,who,Vector3.BACK,.0,true)
        if "turn" in flags:
            for turn in [1.46,-1.46,3.03,-2.33,-.655]:
                await together(pier,who,Vector3.FORWARD,turn,true)
                await together(road,who,Vector3.BACK,turn,false)
    ratio.sort()
    if not ratio.is_empty():print("Plant slip cm median ",100*ratio[ratio.size()>>1]," p95 ",100*ratio[int(ratio.size()*.95)]," high ",100*error," ",skates)
    print("Soles ",low," contact ",high," swing ",largest," margin ",ankle," apart ",closest," ",boots)
    print("Passes ",count," / ",attempted," feet ",total," gap ",best," ",record)
    check(low>-.011 and high<.026,"one grounded boot")
    check(error<.0019,"shoe stays on one cobble in the turn")
    check(count==attempted and best>.734 and closest>.105,"traces")
    g.sound.stop_all()
    print("SIDESTEP ",calls," checks ",bad," failures")
    quit(1 if bad else 0)
