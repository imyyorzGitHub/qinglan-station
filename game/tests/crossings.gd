extends "res://tests/porch.gd"
## Pass a resting or running cat on a boardwalk, on the road to the
## mill, and after a sudden U-turn. Sweep the two ground traces between
## samples as well, to catch a collision even at low frame rates.
var kitten
var best=8.
var record=[]
var furthest=.0
var passes=0
var measured=0
var highest=.0
var quick=0
var rising=0
var total=0
var hist=[]
var speeding=0
var example=[]

func place(pos:Vector3):
    return g.land.at(pos.x,pos.z)

func trial(where:String,hill:Vector3,heading:Vector3,lane:float,home:float,follow:bool,fast:bool,turn:bool):
    var side=Vector3(heading.z,.0,-heading.x)
    var start=place(hill-heading*4.+side*lane)
    var center=place(hill+side*home)
    var end=place(hill+heading*3.59+side*lane)
    if not g.nav.navigable(start) or not g.nav.navigable(center,.22) or not g.nav.navigable(end) or not g.nav.clear_line(Vector2(start.x,start.z),Vector2(end.x,end.z)): return
    highest=maxf(highest,absf(start.y-end.y))
    if absf(start.y-end.y)>.512:rising+=1
    g.hero.warp(start,atan2(heading.x,heading.z))
    g.hero.halt=.0
    var a=kitten
    a.route.clear()
    a.speed=.0
    a.checking=.0
    a.watch=.0
    a.delay=22.
    a.avoid=false
    a.pat=.0
    a.waiting=false
    a.together=follow
    a.cat.position=center
    a.cat.rotation.y=atan2(-heading.x,-heading.z)
    a.outside=true
    a.boots.reset()
    a.paws(step)
    if "before" in flags:a.outside=false
    var dir=Vector2(heading.x,heading.z)
    var prev=a.cat.position-x.position
    var count=0
    var ready=false
    var worst=9.
    var last=[]
    var info=[where,1./step,lane,home,follow,fast,turn]
    for j in ceili(8./step):
        var before=a.cat.position
        g.hero.tick(step,dir,.0,fast)
        a.paws(step)
        var dst=a.cat.position
        if not g.nav.navigable(dst,.199) and g.nav.navigable(before,.199):
            print("edge ",info," ",before," ",dst," ",a.boots.side)
            check(false,"hit obstacle")
            break
        var rate=Vector2(dst.x-before.x,dst.z-before.z).length()/step
        if rate>furthest:furthest=rate
        if rate>5.222:
            speeding+=1
            example=[info,j,before,dst,rate]
        var v=dst-x.position
        v.y=.0
        prev.y=.0
        var s=v-prev
        var dist=(prev+s*clampf(-s.dot(prev)/maxf(.000001,s.length_squared()),.0,1.)).length()
        prev=v
        if dist<worst:
            last=[info,j,x.position,dst,rate,a.boots.side]
            worst=dist
        if a.boots.side!=Vector3.ZERO:ready=true
        total+=1
        var progress=heading.dot(x.position-hill)
        if progress>2.93:
            if not turn:break
            dir=-Vector2(heading.x,heading.z)
            count=1
        if count and progress<-2.31:break
    if ready:passes+=1
    if worst<best:
        best=worst
        record=last
    if worst<.501:
        if quick<10:print("near ",worst," ",last)
        quick+=1
    hist.append(worst)
    measured+=1
func run():
    flags=OS.get_cmdline_user_args()
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.saving_disabled=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    g.film.skip()
    x=g.hero.body
    f=g.film
    kitten=g.pets
    # Do the full physical integration. Mesh updates are covered in the
    # companion, running and foot contact tests.
    g.hero.spawned=false
    for hz in [10,15,30,60]:
        step=1./hz
        for fast in [false,true]:
            for follow in [false,true]:
                for turn in [false,true]:
                    for lane in [.0,-.47,-.77,.31]:
                        trial("pier",Vector3(3.2,.0,26.1),Vector3.FORWARD,lane,lane,follow,fast,turn)
                        trial("posts",Vector3(3.2,.0,25.2),Vector3.BACK,lane,.0,follow,fast,turn)
                    for spot in [Vector3(3.2,.0,14.),Vector3(-11.,.0,4.),Vector3(1.1,.0,14.)]:
                        trial("rise",spot,Vector3.BACK,.0,.0,follow,fast,turn)
                    for spot in [Vector3(14.,.0,17.61),Vector3(16.,.0,18.29),Vector3(-19.,.0,5.31)]:
                        trial("hill",spot,Vector3.RIGHT,.0,.0,follow,fast,turn)
        print("Hz ",hz,"  ",measured," passes ",passes," hills ",rising," dy ",highest," minimum ",best," peak ",furthest," near ",quick)
        await process_frame
    hist.sort()
    print("minimum ",record," peak ",example)
    print("trials ",measured," frames ",total," p10 ",hist[int(measured*.1)]," p50 ",hist[measured>>1])
    check(measured>=208 and rising>=16,"coverage")
    check(best>.501 and furthest<5.223,"independent paths")
    g.sound.stop_all()
    print("CROSSINGS ",calls," checks ",bad," failures")
    quit(1 if bad else 0)
