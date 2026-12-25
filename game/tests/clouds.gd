extends SceneTree
const Route=preload("res://systems/whaleroad.gd")
var bad=0
var trials=0
func verify(f,story):
    trials+=1
    if f:return
    bad+=1
    if bad<8:printerr("FAIL ",story)
func _initialize():
    var random=RandomNumberGenerator.new()
    random.seed=513216
    var long="long" in OS.get_cmdline_user_args()
    for fps in [10,29,50,90]:
        var r=Route.new()
        r.setup(fps==29)
        var dt=1./fps
        var laps=0
        var clos=Vector3.ZERO
        var worst=.0
        var maxb=.0
        var tilt=.0
        var closest=999.
        for frame in range((120 if not long else 242)*fps):
            var was=r.point
            r.advance(dt,Vector2.ZERO)
            var gap=r.point.distance_to(r.along(r.offset))
            worst=maxf(worst,gap)
            maxb=maxf(maxb,absf(r.roll))
            tilt=maxf(tilt,absf(r.pitch))
            closest=minf(closest,r.delta_to_coast(r.point).y)
            verify(r.point.distance_to(was)<16.6*dt,"unbroken")
            if r.at!=-1 and r.ready and not (r.lit&(1<<r.at)):
                verify(r.chime()>=0,"signal")
                verify(r.chime()==-2,"echo")
            if r.laps>laps:
                print("LAP ",fps,"  ",r.clock,"s  ",r.count(),"  Gap ",worst," Bank ",maxb," Pitch ",tilt," shore ",closest)
                verify(r.count()==5,"five lights")
                laps+=1
                if not long:break
        verify(laps>0,"lap "+str(fps)+" last "+str(r.point)+" at "+str(r.offset)+" / "+str(r.length))
    for j in (48 if long else 9):
        var v=Route.new()
        v.setup(j%2!=0)
        var min_y=99.
        var v0=.0
        var step=Vector2.DOWN
        for i in (930 if long else 380):
            if i%24==8:step=Vector2.from_angle(random.randf_range(-PI,PI))
            if j==0:step=Vector2.DOWN
            if j==1:step=Vector2(1.,-.1)
            var old=v.point
            var t=random.randf_range(.012,.108)
            v.advance(t,step,true,i%121<8)
            min_y=minf(min_y,v.delta_to_coast(v.point).y)
            v0=maxf(v0,old.distance_to(v.point)/t)
            verify(v.height>=v.minimum(v.point)-.00002 and v.height<=33.1,"altitude")
            verify(v.transform().basis.determinant()>.9999,"rigid")
        verify(v0<18.1,"speed "+str(v0))
        verify(min_y>-.011,"chart "+str(min_y))
        v.guide()
        var leap=.0
        var average=9999.
        for i in 630:
            var old=v.point
            v.advance(.065,Vector2.ZERO,true)
            leap=maxf(leap,old.distance_to(v.point))
            var gap=v.point.distance_to(v.along(v.offset))
            if i>308:average=minf(average,gap)
        verify(average<6.78 and leap<1.309,"return "+str([j,leap,average,v.point,v.along(v.offset)]))
    print("AIR ",trials," checks ",bad," failures")
    quit(1 if bad else 0)
