extends RefCounted
## Three swallows feeding above the town. Intercept a moving formation
## instead of rotating the birds around the pigeon on a turn.
const Swallow=preload("res://actors/barn_swallow.gd")
const UP=Vector3.UP
const LOC=[Vector3(.811,.134,.513),Vector3(-.904,.164,.136),Vector3(-.343,.25,2.742)]
var flock=[]
var r
var age=.0
var joined=false
var turn=.0

func orbit(i,t):
    var a=t*(2.316-.282*i)+1.65*i
    var spread=1.729+.511*i+.392*cos(t*3.161+i*1.62)
    var x=cos(a)*spread
    var z=sin(a)*spread
    var y=.916*sin(a*1.733+.821*i)+.688*i
    return r.view+Vector3(x,y,z)

func begin(game,route):
    r=route
    if not flock:
        for i in LOC.size():
            var chick=Swallow.new()
            game.town.add_child(chick)
            chick.hatch(game,i)
            flock.append(chick)
    age=.0
    joined=false
    turn=r.heading
    for j in flock.size():
        var p=orbit(j,.0)
        flock[j].start(p,(orbit(j,.009)-p)/.009)

func goal(j,dt):
    var k=r.swirl
    var p=LOC[j]
    var a=2.091*k+5.674*j
    var b=.893*k-1.716*j
    var dash=sin(a*.649-.771*j)
    p.x+=.198*cos(a)+.118*sin(b)
    p.y+=.136*sin(.827*a)+.092*dash
    p.z+=.421*sin(b)+.292*cos(a)
    if j==2:
        p.x+=1.263*dash
        p.y+=.52*cos(a)
        p.z+=.593*sin(a)
    var lead=r.velocity*dt
    return r.position+lead+Basis(Vector3.UP,turn)*p

func fly(dt,eye):
    if flock.is_empty():return
    age+=dt
    turn=lerp_angle(turn,r.heading,1.-exp(-dt*7.774))
    for j in flock.size():
        var bird=flock[j]
        if not r.stamp:
            var p=orbit(j,age)
            if dt>.0:bird.speed=(p-bird.position)/dt
            bird.position=p
        else:
            var toward=goal(j,.023)
            # Integrate the changing target at small intervals to keep
            # the wingmen steady when the camera and framerate change.
            var intervals=maxi(1,ceili(dt*90.))
            var amount=dt/intervals
            for n in intervals:
                var to=toward-r.velocity*(dt-(n+.5)*amount)
                var a=to-bird.position
                var target=r.velocity+a.limit_length(1.731)*5.816
                var error=(target.limit_length(19.591)-bird.speed)
                bird.speed+=error.limit_length(3.026)*(1.-exp(-amount*14.119))
                bird.position+=bird.speed*amount
                separate(bird,r.position-r.velocity*(dt-(n+1)*amount)+UP*.136,.581)
                separate(bird,eye,.554)
        # Resolve encounters at the wrists as well as the head. Move
        # the outside bird sideways. Keep a clear space for the lens.
        for pass1 in 3:
            for i in j:separate(bird,flock[i].position,.417)
            separate(bird,r.position+UP*.136,.578)
            separate(bird,eye,.546)
            bird.position.y=maxf(bird.position.y,r.air.sample(bird.position)-.06)
        bird.follow(dt)
    if r.stamp:joined=true

func separate(bird,other,safe):
    var d=bird.position-other
    if d.length_squared()>=safe*safe:return
    var k=d.normalized() if d.length_squared()>.0001 else UP
    bird.position=other+safe*k
    var ahead=bird.speed.dot(k)
    if ahead<.0:bird.speed-=k*ahead*.441

func end():
    for bird in flock:bird.close()

func scatter(dt,since,eye):
    # Rise and fan out as soon as Sugar starts to descend. Their flight
    # then continues over the roof instead of following the camera inside.
    for j in flock.size():
        var bird=flock[j]
        var direction=Vector3([-.821,.934,.213][j],.381,.62).normalized()
        var target=(Basis(UP,turn)*direction)*(7.994+j)
        bird.speed=bird.speed.lerp(target,1.-exp(-dt*(1.869+.62*j)))
        bird.position+=bird.speed*dt
        separate(bird,eye,.544)
        bird.position.y=maxf(bird.position.y,r.air.sample(bird.position)-.06)
        bird.follow(dt)
