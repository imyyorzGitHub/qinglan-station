extends SceneTree
const L=preload("res://core/linear.gd")
var errors:=[]
var checks:=0

func verify(truth:bool,what:String):
    checks+=1
    if not truth:
        errors.append(what)
        push_error(what)

func _init():
    var targets:=[34.,34.,35.,37.5,37.5,37.5,39.,39.6,40.6,40.6]
    var k:=0
    var rand=RandomNumberGenerator.new()
    rand.seed=51727
    for key in L.CASES:
        var m:Dictionary=L.CASES[key]
        var optimum=L.solve(m)
        var stat=L.read(m,optimum.x,optimum.p)
        verify(stat.certified and absf(optimum.z-targets[k])<.000001,key+" certificate")
        verify(is_equal_approx(optimum.z,optimum.w),key+" strong duality")
        print(key,"  ",L.vec(optimum.x)," @ ",L.vec(optimum.p)," = ",L.fmt(optimum.z))
        k+=1
        for j in 80:
            var x:=[]
            for n in m.c.size():x.append(rand.randf_range(0,4))
            var p:=[rand.randf_range(.8,4.5),rand.randf_range(.7,4.5)]
            var r=L.read(m,x,p)
            verify(absf(r.gap-r.idle-r.mix_gap)<L.EPS,key+" gap identity")
            if r.feasible and r.dual:verify(r.gap>=-L.EPS,key+" weak duality")
    var idle=L.read(L.CASES.idle,[5,1,0,1],[2.5,2.5])
    var full=L.read(L.CASES.full,[5,1,1,1],[2.5,2.5])
    var loose=L.read(L.CASES.current,[0,8,7,0],[3,4])
    verify(idle.idle==2.5 and idle.mix_gap==.5,"idle gap")
    verify(full.idle==0. and full.mix_gap==1.5 and not full.certified,"full but suboptimal")
    verify(loose.feasible and loose.dual and loose.w==52 and not loose.certified,"valid loose bound")
    var old=L.read(L.CASES.joint,[0,0,3,4],[2.1,3.4])
    verify(absf(old.rc[3]+.1)<.00001 and old.rc[2]==0 and absf(old.gap-.4)<.00001,"N vs D")
    for i in range(231,374):
        var m=L.CASES.single.duplicate(true)
        var d=i/100.
        m.c[2]=d
        var r=L.read(m,m.x,[(7.5-d)/2.,d])
        verify(r.certified==(i>=250 and i<=350),"single range %s"%i)
    verify(L.corners([[1,1,4],[2,1,6]]).size()==4,"LP polygon")
    verify(L.fmt(.0001)=="0.0001" and L.fmt(-.0001)=="−0.0001","small loss stays visible")
    var tickets=L.best_tickets()
    verify(tickets.revenue==21 and tickets.ok,"coupon optimum")
    print("Coupon plan ",tickets.items," z=",tickets.revenue)
    print("LP checks ",checks," errors ",errors.size())
    quit(0 if errors.is_empty() else 1)
