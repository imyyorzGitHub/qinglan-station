extends "res://tests/murmur.gd"
## Trace the overtake at the rack, not just the final composition. Vary
## the direction in which the player came home, as well as the frame time.
var smallest=INF
var frames=0
var gap=INF
var trouble=[]
var bound=0
var nearest=INF
var trial=0
var bearing=.0
var measured=0

func project(v):
    var size=g.get_viewport().get_visible_rect().size
    var uv=pos(v)/size
    if size.x/size.y<16./9.:uv.y=(uv.y-.5)*(16./9.)*(size.y/size.x)+.5
    return uv

func inspect(t,m):
    var cam=g.lens.cam
    var x=cam.to_local(m.place)
    var p=project(m.place)
    var w=minf(minf(p.x,1.-p.x),minf(p.y,1.-p.y))
    var r=m.trunk.global_basis.x.length()*.103
    var corner=project(m.place+cam.global_basis.y*r)
    var border=w-p.distance_to(corner)
    if -x.z<.0:border=minf(border,x.z-1.)
    if border<smallest:
        smallest=border
        trouble=[trial,snappedf(bearing,.01),snappedf(t,.001),m.number,p,snappedf(-x.z,.01)]
    if border<.0:bound+=1
    nearest=minf(nearest,-x.z)
    measured+=1
    if t<2.3:
        var brim=where_hat()
        # Check horizontal clearance through a cylinder just above the hat.
        var gap_above=m.place.y-brim.y
        if gap_above<.08:gap=minf(gap,(m.place-brim).slide(Vector3.UP).length()-r)
func where_hat():
    return bike.driver.body.to_global(bike.driver.body.bone("Hat").origin)+Vector3.UP*.173

func play():
    var spot=bike.where()
    var defaults=bike.rolling.yaw
    var mark=bike.road.addresses[6]
    var shots=[[spot,defaults]]
    var n=16 if "wide" in flags else 0 if "one" in flags else 8
    for c in [0.,.5,1.9,3.52]:
        for i in n:
            var ang=TAU*i/n
            var at=mark+Vector3(sin(ang),.0,cos(ang))*c
            at=g.land.at(at.x,at.z)
            var yaw=ang+PI if c>.01 else ang
            if bike.rolling.passable(at,yaw):shots.append([at,yaw])
            if "wide" in flags and c>.01 and bike.rolling.passable(at,ang+1.26):shots.append([at,ang+1.26])
    for camera in shots:
        var p=camera[0]
        bearing=camera[1]
        if trial!=0:
            bike.rolling.position=p
            bike.rolling.yaw=bearing
            bike.rolling.present(bike.vehicle,bike.driver,.04)
            g.lens.snap_angle(bearing+PI,.278,4.533)
            g.lens.pursuit(.0)
        g.chime.breeze.reset()
        bike.lane=0
        bike.lens_wait=.0
        mail.send(bike)
        if not check(mail.looking,"free view"):return
        var t=.0
        var local_min=INF
        var where=[]
        while t<6.789:
            t+=dt
            mail.step(bike,dt)
            g.chime.breeze.tick(g.chime,dt)
            mail.settle(g.chime,dt)
            g.lens.render(dt)
            frames+=1
            for m in mail.butterflies:
                if not m.trunk.visible or t>6.41 or t<.174:continue
                if t>=.18:
                    inspect(t,m)
                    var p1=project(m.place)
                    var guard=minf(minf(p1.x,1.-p1.x),minf(p1.y,1.-p1.y))
                    if guard<local_min:
                        local_min=guard
                        where=[t,m.number,p1]
        if "trace" in flags:print(trial," ",p," yaw ",bearing," margin ",local_min," ",where)
        check(mail.hits==3 and mail.gap<.001 and tour.notes==3 and tour.answers==1,"physical contact")
        mail.finish(bike,.0)
        trial+=1
    print("ROOF ",trial," shots ",frames," frames ",measured," samples, overscan ",bound," margin ",snappedf(smallest,.001)," nearest ",snappedf(nearest,.001)," hat ",gap," ",trouble)
    check(measured>0 and bound==0 and nearest>.47,"rider and butterfly clearance in the approach and three visits")
    check(gap>.293,"no shortcuts through the hat")
