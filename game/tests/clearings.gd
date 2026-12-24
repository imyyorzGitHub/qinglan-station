extends SceneTree
const Land=preload("res://world/land.gd")
const Town=preload("res://world/town.gd")
const Paths=preload("res://world/paths.gd")
func _initialize(): call_deferred("scan")
func scan():
    var land=Land.new()
    root.add_child(land)
    land.setup(false)
    var town=Town.new()
    land.add_child(town)
    town.setup(land,false)
    var paths=Paths.new()
    paths.setup(town)
    for site in [[-16.5,10.53,2.61,1.49],[-21.48,1.49,4.,2.6],[5.41,6.51,4.36,2.13],[3.21,30.,4.7,1.41],[15.48,15.93,4.,2.41],[-20.98,7.7,3.,1.27]]:
        var list=[]
        for ix in range(-20,21):
            for iz in range(-20,21):
                var c=Vector2(site[0]+ix*.25,site[1]+iz*.25)
                if c.distance_squared_to(Vector2(site[0],site[1]))>site[2]**2: continue
                var p=land.at(c.x,c.y)
                if p.y<.31: continue
                var cost=0.
                var h_min=p.y
                var h_max=p.y
                for j in 20:
                    var test=c+Vector2.UP.rotated(j*TAU/20.)*site[3]*(1. if j%2==0 else .62)
                    var y=land.floor_y(test.x,test.y)
                    h_min=minf(h_min,y)
                    h_max=maxf(h_max,y)
                    if paths.inside(test.x,test.y,.38) or y<.31: cost+=1.
                if paths.inside(c.x,c.y,.55): cost+=1.
                var d=c.distance_to(Vector2(site[0],site[1]))
                list.append([cost+(h_max-h_min)+d*.058,p,h_min,h_max])
        list.sort_custom(func(a,b): return a[0]<b[0])
        print(site,"  ",list[0])
        var spots=[list[0][1]]
        for mark in list:
            var ok=true
            for s in spots: 
                if s.distance_to(mark[1])<1.41: ok=false
            if ok: 
                print("  ",mark)
                spots.append(mark[1])
            if spots.size()==3: break
    print("Trunks ",town.green.trunks.filter(func(k):return k[0]<-11. and k[1]>1. and k[1]<16.))
    quit()
