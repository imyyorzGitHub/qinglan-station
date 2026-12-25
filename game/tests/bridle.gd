extends SceneTree
## Pull, release, run in both directions, then alternate between letting
## out and retrieving the whole line. Exercise terminal knots, gear ratio
## and line length across frame rates, including a deliberately ragged one.
const Flight=preload("res://systems/downwind.gd")
const Bow=preload("res://actors/carp.gd")
var errors=0
var n=0
func check(ok,id):
    n+=1
    if not ok:
        printerr("FAIL bridle ",id)
        errors+=1
func trial(fps):
    var q=Flight.new()
    q.launch(Vector3(-10.,1.5,24.),4.,1.3,.26)
    var low=10.
    var small=10.
    var slack=.0
    var speed=.0
    var top=.0
    var f=.0
    var residual=.0
    var balance=.0
    var min_reach=INF
    var max_reach=.0
    var dt=1./maxf(fps,1.)
    var t=.0
    while t<45.:
        if not fps:dt=.016+.099*pow(sin(t*3.1),2.)
        t+=dt
        var jump=fposmod(t+.31,3.011)
        var y=1.31+maxf(.0,5.6*jump-9.38*jump*jump)+.056*sin(t*19.)
        var start=maxf(.0,t-5.11)
        var x=-10.+8.861*sin(start*.658)
        var point=Vector3(x,y,24.+.773*sin(t*1.37))
        if jump<dt and t>6.:q.tug()
        if t>7.:q.desired=4.6+4.967*sin(.91*t)
        if t>35.:q.desired=9.
        if t>40.:q.desired=.0
        q.tick(dt,point,absf(cos(start*.658)) if t>=5.11 else .0)
        var offset=q.knot-q.pivot
        var d=offset.length()
        small=minf(small,d)
        residual=maxf(residual,absf(Bow.arc(d,Bow.solve(d,q.reach))-q.reach))
        balance=maxf(balance,absf(q.spindle*Flight.GEAR*Flight.BARREL+4.-q.reach))
        low=minf(low,q.knot.y)
        min_reach=minf(min_reach,q.reach)
        max_reach=maxf(max_reach,q.reach)
        slack=maxf(slack,q.slack)
        speed=maxf(speed,q.speed.length())
        top=maxf(top,q.knot.y)
        f=maxf(f,q.pull)
        if not q.face.is_finite() or not q.knot.is_finite() or absf(q.face.determinant()-1.)>.001:
            check(false,"transform at "+str(t))
            return
    print("fps=%d min %.2f gap %.2f slack %.2f bound %.6f speed %.2f max h %.2f pull %.2f length %.6f"%[fps,low,small,slack,q.bound,speed,top,f,residual])
    check(q.bound<.00001 and balance<.00001 and residual<.00002,"cord")
    check(slack>.023 and f>1. and f<=49.,"loose and taut")
    check(low>1.68 and top>5.34 and speed<16.261 and small>.694,"range")
    check(is_equal_approx(min_reach,Flight.LEFT) and is_equal_approx(max_reach,Flight.RIGHT),"stops %.6f %.6f"%[min_reach,max_reach])
func _initialize():
    for fps in [120,30,60,13,9,0]:trial(fps)
    for d in [.023,.033,.13,.317,.89,2.,6.]:
        for l in [d,d+.011,d+.811,d+1.617,7.62]:
            check(absf(Bow.arc(d,Bow.solve(d,l))-l)<.00002,"curvature")
    print("BRIDLE ",n-errors," passed, ",errors," failed")
    quit(int(errors>0))
