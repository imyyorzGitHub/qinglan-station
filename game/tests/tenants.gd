extends SceneTree
const Chain=preload("res://systems/tenants.gd")
var fails=0
var cases=0
var least=10.
var seed1=RandomNumberGenerator.new()
var longest=.0
func _initialize():
    seed1.seed=159321
    var args=OS.get_cmdline_user_args()
    var many=18000 if "deep" in args else 1800 if "all" in args else 48
    for fps in [10,12,15,23,30,60]:
        for i in 3:
            for k in 3-i:
                scenario(1./fps,i,k,0)
                scenario(1./fps,i,k,1)
    for n in many:
        var i=n%3
        scenario(1./seed1.randi_range(10,60),i,seed1.randi_range(0,2-i),2+n%2)
    print("TENANTS %d paths, %.3fs max, %.4f least room, %d fail"%[cases,longest,least,fails])
    quit(1 if fails>0 else 0)
func scenario(dt,r,i,pattern):
    var q=Chain.new()
    q.reset(r)
    q.choose(i)
    if pattern>=2:
        for j in 5:
            if not q.available():break
            var edge=.02 if j==0 else -.492
            q.steer(Vector2(seed1.randf_range(-1.,1.),seed1.randf_range(edge,.492)))
            for k in ceili(.563/dt):
                if not q.available():break
                q.tick(dt)
        if not q.available():pattern=2
    if pattern in [0,2]:q.invite()
    elif pattern==3:q.release()
    else:q.steer(q.space())
    var expected=r+(1 if pattern!=3 and i==2-r else 0)
    var elapsed=.0
    var initial=q.points[i]
    var gap=1.
    var step=.0
    var last=q.points[i]
    for _k in ceili(13./dt):
        if q.actor<0:break
        q.tick(dt)
        gap=minf(gap,q.any_distance())
        step=maxf(step,last.distance_to(q.points[i])/dt)
        last=q.points[i]
        elapsed+=dt
    least=minf(least,gap)
    longest=maxf(longest,elapsed)
    if q.actor>=0 or gap<-.032 or q.reached!=expected or step>1.32:
        if fails<8:print("FAIL ",pattern," case ",r," ",i," from ",initial," final ",q.stage," ",q.points," v ",step," clearance ",gap)
        fails+=1
    cases+=1
