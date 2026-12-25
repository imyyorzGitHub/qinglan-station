extends SceneTree
const Quote=preload("res://systems/offer.gd")
const Book=preload("res://systems/bakery.gd")
const Walking=preload("res://systems/attic_walk.gd")
func fail(text):
    push_error(text)
    quit(1)
func _initialize():
    var q=Quote.new()
    var b=Book.new()
    var earned=[[2,2],[4,0],[0,4],[6,0],[0,5]]
    var counted=0
    b.home=true
    for k in b.FAIRS.size():
        b.day=k+1
        q.set_day(b)
        var found=[]
        for a in range(7):
            for c in range(7):
                q.set_price(0,a)
                q.set_price(1,c)
                if q.fair(): found.append([a,c])
                if q.observation(b).is_empty(): return fail("empty observation")
                if q.covers():
                    for x in range(4):
                        for y in range(5-x):
                            if 2*x+y>6: continue
                            counted+=1
                            if q.truck()<(x*b.price(0)+y*b.price(1))*2: return fail("invalid upper limit")
        var t=q.record(b.FAIRS,k)
        if [t.flour,t.fruit]!=earned[k] or t.cost!=q.budget: return fail("ticket")
        if found!=[earned[k]]: return fail("Wrong dispatch "+str([k,found]))
        q.set_price(0,earned[k][0])
        q.set_price(1,earned[k][1])
        if not q.stamp_ticket(b) or q.truck()!=b.frontier()[0]*2: return fail("Wrong ticket %d"%k)
    if b.departures!=31: return fail("Lost carriage")
    var w=Walking.new()
    var runs=0
    var h=Node3D.new()
    var options=[w.START]+w.HERE.values()
    for dt in [.0167,.05,.11]:
        for a in options:
            for z in w.HERE:
                var at=w.HERE[z]
                if not w.go(a,at,z): return fail("Can't reach "+z+" from "+str(a))
                h.position=Vector3(a.x,.014,a.y)
                var done=""
                for i in range(ceili(8./dt)):
                    done=w.step(h,Vector2.ZERO,dt)
                    if done!="": break
                if done!=z or w.closest!=z: return fail("Missed "+z+" from "+str(a)+" at "+str(w.coord(h))+" close "+w.closest)
                runs+=1
    # Some accidental clips are only a few millimetres wide. Include
    # irregular frame durations and starts along edges of the furniture.
    var rng=RandomNumberGenerator.new()
    rng.seed=541778
    for j in 1200:
        var start=w.AREA.position+w.AREA.size*Vector2(rng.randf(),rng.randf())
        if not w.can_stand(start):continue
        var key=w.HERE.keys()[j%w.HERE.size()]
        if not w.go(start,w.HERE[key],key):return fail("Unreachable "+key+" from "+str(start))
        h.position=Vector3(start.x,.014,start.y)
        var result=""
        for k in 370:
            result=w.step(h,Vector2.ZERO,rng.randf_range(.012,.114))
            if result!="":break
        if result!=key or w.closest!=key:return fail("Stop before "+key+" from "+str(start)+" reached "+str(w.coord(h)))
        runs+=1
    h.free()
    print("PASS ",counted," upper bounds across 5 market days, 245 price pairs, ",runs," paths and arrivals")
    quit()
