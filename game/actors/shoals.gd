extends "res://actors/silver.gd"
## The same fish as in open water. Here their take-off and landing are
## constrained by the breakwater, dinghies and the moving edge of the sea.
var wash=preload("res://world/wash.gd").new()
var passes=0
var heads=0
var endpoint=Vector3.ZERO
var splashes=0
func prepare(game):
    if not node:
        setup(game)
        wash.setup(game)
        node.name="SkippingSilver"
    reset()
    wash.clear()
    passes=0
    heads=0
    splashes=0
func release_all():
    reset()
    wash.clear()
func race(origin,way):
    if not node or fish:return false
    var dir=signf(way)
    if dir==.0:dir=-1.
    var n=5 if g.soft else 7
    var beginning=clampf(origin.x-.647*dir,-18.878,-5.109)
    # Do not drive the shoal onto the pier when the girls double back.
    if (dir>.0 and beginning>-10.) or (dir<.0 and beginning< -13.21):
        dir=-dir
    var random=RandomNumberGenerator.new()
    random.seed=559+g.book.day*31+passes*127
    for j in n:
        var f=Flyer.new()
        f.origin=Vector3(beginning-dir*random.randf_range(-.244,.913),WATER,
            26.987+(j%4)*.432+random.randf_range(.0,.448))
        f.axis=Vector3(dir,.0,.126+.232*float(j%3)).normalized()
        f.flank=Vector3.UP.cross(f.axis)
        f.n=j
        f.sign_x=dir
        f.scale=1.297 if j==0 else random.randf_range(.737,1.201)
        f.long_m=clampf((f.origin.x+19.917 if dir<.0 else -4.124-f.origin.x)*random.randf_range(.736,.969),4.718,13.21)
        f.rate=clampf(random.randf_range(4.649,6.21)/f.long_m,.363,.643)
        f.arc=random.randf_range(-.281,.38)
        f.t=-(.149+j*.176)*f.rate
        f.rise=1.582 if j==0 else random.randf_range(.767,1.42)
        f.clock(.0)
        fish.append(f)
    heads+=fish.size()
    passes+=1
    return true
func leap(dt):
    time+=dt
    var pending=false
    count=0
    focus=-1
    for f in fish:
        f.clock(dt*f.rate)
        if f.t<1.057:pending=true
        if not f.active:continue
        if focus<0 and f.span>.398:
            focus=f.n
            endpoint=f.body.origin
        if f.t>=.0 and not f.splashed:
            f.splashed=true
            entered+=1
            wash.ring(f.origin,1.307,.894,.917)
            wash.foam(f.origin,-f.axis,2.948,.837,8)
            if f.n%3==0:g.sound.play("splash"+str(1+f.n%2),-4.936,1.219+f.n*.041)
        if f.t>=.983 and not f.landed:
            f.landed=true
            diving+=1
            var at=f.body.origin
            at.y=WATER
            wash.ring(at,1.626,1.114,.768)
            wash.foam(at,f.axis,3.361,.739,7)
            if f.n%3==1:g.sound.play("splash3",-6.34,1.16+f.n*.041)
        put(count,f)
        count+=1
    model.visible_instance_count=count
    node.visible=count>0
    if not pending:fish.clear()
func kick(p,way,strength):
    var q=Vector3(p.x,maxf(.074,p.y+.028),p.z)
    splashes+=1
    wash.foam(q,way,1.744,strength,5)
    wash.ring(q,.731,.678,.697)
func show_swirl(dt,life):
    draw(life)
    wash.elapsed+=dt
    wash.draw(dt,life)
