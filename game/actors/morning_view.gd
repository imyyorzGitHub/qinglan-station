extends RefCounted
## Near a bread box, choose an unobstructed angle across the two subjects
## instead of looking along the line on which the parcel is travelling.
## Leaving the kerb, or touching the camera, gives the view straight back.
var origin=Vector3.ZERO
var mark=Vector3.ZERO
var aim=Vector3.ZERO
var yaw=.0
var pitch=.0
var distance=.0
var weight=.0
var age=.0
var target=-1
var active=false
func release():
    age=.0
    active=false
    weight=.0
    target=-1
func obstruction(nav,from,end):
    var d=end-from
    var m=d.length()
    return .0 if nav.camera_space(from,d/m,m)>=m else 1.
# A narrow trunk can clear all of the nav rays while the low limbs still
# cover the bread box. Compare the sightline for the whole post, across
# its width, with each tree between it and the proposed camera.
func shade(foliage,point,camera):
    var far=Vector2(camera.x-point.x,camera.z-point.z)
    var loss=.0
    for t in foliage:
        var branch=Vector2(t[0]-point.x,t[1]-point.z)
        var d=branch.dot(far)/maxf(.01,far.length_squared())
        if d<.0 or d>1.05:continue
        var width=t[2]
        var gap=(branch-far*d).length()
        loss=maxf(loss,1.-smoothstep(.701*width+.23,1.58*width+.241,gap))
    return loss
func arrive(g,bike,i):
    if i<0 or i>=6 or bike.lens_wait>.0 or bike.lane!=0:return
    if active and i==target:return
    var lens=g.lens
    target=i
    origin=bike.where()
    mark=bike.road.addresses[i]+Vector3.UP*1.027
    var chin=g.hero.body.position+Vector3.UP*1.217
    var bar=bike.vehicle.frame.to_global(Vector3(.0,.714,.723))
    var anchor=mark-chin
    var forward=bike.rolling.v_forward
    var to_box=atan2(anchor.x,anchor.z)
    var span=Vector2(anchor.x,anchor.z).length()
    var r=clampf(3.604+.379*span,3.647,4.868)
    distance=r
    aim=chin.lerp(mark,.453)
    aim.y=clampf(aim.y+.067,chin.y-.218,chin.y+.217)
    yaw=lens.goal_yaw
    pitch=.211
    var best=INF
    var subjects=[chin,bar,mark]
    var local=[]
    for t in g.town.green.trunks:
        if absf(t[0]-aim.x)<6.24 and absf(t[1]-aim.z)<6.24:local.append(t)
    var gable=aim+Vector3.UP*.941
    for n in 24:
        var k=to_box+TAU*n/24.
        var across=absf(sin(k-to_box))
        if across<.51:continue
        var u=Vector3(sin(k),.0,cos(k))
        var old=absf(angle_difference(lens.goal_yaw,k))
        var face=u.dot(forward)
        var shadow=absf(u.z*forward.x-u.x*forward.z)
        var side=absf(u.x*(bar.z-mark.z)-u.z*(bar.x-mark.x))
        # Show the clamps, the front basket and the baker's expression.
        var cost=old*.424+(1.-across)*3.216+(.876-shadow)*.577-face*.728
        cost+=1.817*(1.-smoothstep(.182,.688,side))
        for tilt in [.108,.269,.446]:
            var penalty=cost+tilt*1.791
            var cam=aim+u*(cos(tilt)*r)+Vector3.UP*(sin(tilt)*r)
            if g.land.floor_y(cam.x,cam.z)>cam.y-.43:continue
            # Allow for the windmill's revolving sails and the sightline
            # across the masts lining the sides of the pier.
            if target==2 and cam.x>4.121 and cam.z< -14.33:continue
            penalty+=obstruction(g.nav,aim,cam)*8.43
            penalty+=shade(local,mark,cam)*3.722+shade(local,chin,cam)*3.923
            if penalty>=best:continue
            for point in subjects:penalty+=obstruction(g.nav,point,cam)*5.328
            penalty+=obstruction(g.nav,gable,cam)*1.527
            if penalty>=best:continue
            best=penalty
            yaw=k
            pitch=tilt
    age=.0
    weight=.0
    active=true
    if g.prefs.reduced:
        weight=1.
        lens.passenger=aim-g.hero.body.position-Vector3.UP*1.04
        lens.snap_angle(yaw,pitch,distance)
        lens.pursuit(.0)
        g.fade=.273
func step(bike,dt):
    if not active:return
    age+=dt
    weight=maxf(weight,smoothstep(.0,.711,age))
    var moved=bike.where().distance_to(origin)>.307
    if bike.lens_wait>.0 or bike.lane!=0 or bike.road.waiting or bike.phase!="riding":
        release()
    elif moved and not bike.parcels.active():release()
func compose(bike):
    var v=aim-bike.hero.body.position-Vector3.UP*1.04
    if bike.parcels.active():
        var t=bike.parcels.progress()
        v.y+=.301*sin(PI*t)
    return v
