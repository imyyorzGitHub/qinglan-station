extends SceneTree
## Every triangle cut from the original rectangle must retain its three
## edge lengths through both squash folds and the opening of the bow.
const Sheet=preload("res://actors/crease.gd")
var sheet=Sheet.new()
var misses=0
var errors=0
var gap=.0
var shift=.0
var seam=.0
var checks=0
func check(a):
    checks+=1
    if not a:errors+=1
func _initialize():
    var prev=[]
    for step in Sheet.STAGES:
        var bad=.0
        for frame in 51:
            var at=frame/50.
            sheet.place(step,at)
            var area=.0
            var here=[]
            for f in sheet.facets:
                var p=sheet.positions(f)
                for j in 3:
                    var d=p[j].distance_to(p[(j+1)%3])
                    var a=f[2][j].distance_to(f[2][(j+1)%3])
                    var e=absf(d-a)
                    gap=maxf(gap,e)
                    bad=maxf(bad,e)
                    check(e<.000005 and a>.005)
                area+=(p[1]-p[0]).cross(p[2]-p[0]).length()*.5
                if frame==0 and prev.size()>0:
                    for j in 3:
                        var e=p[j].distance_to(prev[here.size()][j])
                        shift=maxf(shift,e)
                        check(e<.000005)
                here.append(p)
            prev=here
            check(absf(area-4.*(1.+Sheet.HEM))<.000019)
            for j in 24:
                var w=j/23.
                var y=1.-w*(1.+Sheet.HEM)
                for s in [-1.,1.]:
                    var e=sheet.point(s,1.,w,1.).distance_to(sheet.point(s,-1.,w,1.))
                    var l=sheet.point(-1.,s,.0,y).distance_to(sheet.point(1.,s,.0,y))
                    seam=maxf(seam,maxf(e,l))
                    check(e<.000005 and l<.000005)
        print("Fold ",step," peak strain ",bad," errors ",errors)
    var tip=sheet.point(1.,1.,1.,.0)
    check(absf(tip.x)>.938 and tip.y>.52)
    print("Sheet ",sheet.facets.size()," triangles, max edge drift ",gap*Sheet.HALF*1000.," mm, hinge ",seam," between stages ",shift)
    print(checks," checks, ",errors," errors")
    quit(1 if errors else 0)
