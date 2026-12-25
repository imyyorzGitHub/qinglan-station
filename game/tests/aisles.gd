extends "res://tests/picnic.gd"
## Follow the two walkers, including their turn out of the chair.
func plan(dt0):
    var slow=.0
    var narrow=INF
    for p in 3:
        for q in range(p+1,4):
            for v in [[0,1,2,3],[2,3,0,1],[1,0,2,3],[2,1,3,0],[3,1,0,2]]:
                var left=a.people[v[p]]
                var right=a.people[v[q]]
                var sim=.0
                var touch=INF
                var inc=""
                for i in 4:
                    var guest=a.people[v[i]]
                    guest.step="porch"
                    guest.place(i,true)
                left.place(q)
                right.place(p)
                var last=""
                var index=0
                if trace:print("SWAP ",p,"/",q," ",v)
                var inv=a.table.root.transform.affine_inverse()
                var worst=[]
                while sim<9. and not a.settled():
                    for guest in [left,right]:
                        guest.clock+=dt0
                        guest.motion(dt0,false)
                    sim+=dt0
                    var xy=[inv*left.body.position,inv*right.body.position]
                    var phases=left.step+"/"+right.step
                    if trace and (last!=phases or index%7==0):
                        print(" +",snappedf(sim,.01)," ",phases," ",xy)
                    last=phases
                    var d=xy[0].distance_to(xy[1])
                    if d<touch:
                        touch=d
                        inc="pair"
                        worst=xy
                    for g1 in [left,right]:
                        for j in 4:
                            var g2=a.people[j]
                            if g2==left or g2==right:continue
                            var sep=g1.body.position.distance_to(g2.body.position)
                            if sep<touch:
                                touch=sep
                                inc=g1.key+"/"+g2.key
                                worst=[inv*g1.body.position,inv*g2.body.position]
                    index+=1
                if "detail" in args or touch<.401:
                    print("  timing ",p,q," ",v," ",snappedf(sim,.01)," ",snappedf(touch,.01)," ",inc," ",worst)
                check(a.settled() and sim<5.54,"exchange timed out "+str([p,q]))
                check(touch>.414,"no overlapping walkers "+str([p,q,touch]))
                narrow=minf(narrow,touch)
                slow=maxf(slow,sim)
    print("Aisles ",a.site,"  dt ",dt0,"  max ",slow,"  min ",narrow)
func run():
    trace="trace" in args
    await boot()
    g.hero.warp(a.table.stand.position)
    a.start()
    span(.909)
    for site in Plan.PLACES.size():
        if site>0 and "all" not in args:continue
        a.unmark()
        if not a.room(site):continue
        a.site=site
        a.table.ready_site(site)
        a.fence()
        if "fuzz" in args:
            var rng=RandomNumberGenerator.new()
            rng.seed=51873
            for test in 80:
                var events=[]
                var ids=[0,1,2,3]
                var t=.0
                for j in rng.randi_range(1,8):
                    var first=rng.randi_range(0,3)
                    var second=(first+rng.randi_range(1,3))%4
                    var temp=ids[first]
                    ids[first]=ids[second]
                    ids[second]=temp
                    events.append([t,ids.duplicate()])
                    t+=rng.randf_range(.00,2.4)
                if trace:print("SCENARIO ",test," ",events)
                scramble(rng.randi_range(12,36),events,test%3==0)
            continue
        if "quick" in args:
            for fps in [12,30,60]:
                scramble(fps,[[.0,[0]],[.096,[0,3]],[.154,[0,3,1]],[.246,[0,3,1,2]]],true)
                scramble(fps,[[.0,[3]],[.78,[3,2]],[1.4,[3,2,0]],[2.061,[3,2,0,1]]],true)
                scramble(fps,[[.0,[2,1,0,3]],[.136,[2,3,0,1]]],false)
                scramble(fps,[[.0,[2,1,0,3]],[.839,[2,3,0,1]],[1.722,[2,0,3,1]]],false)
                scramble(fps,[[.0,[0,2,1,3]],[1.19,[1,2,0,3]],[2.41,[1,2,3,0]],[2.786,[0,2,3,1]]],false)
                scramble(fps,[[.0,[3,1,2,0]],[.974,[0,1,2,3]]],false)
            continue
        plan(.083)
        if "trace" not in args:
            for step in [1./24.,1./45.,1./60.]:plan(step)
    await stop()
    print("AISLE CHECK ",checks," ",failed)
    quit(1 if failed else 0)
func scramble(dt0:int,events,from_queue):
    for i in 4:
        var guest=a.people[i]
        guest.step="porch"
        guest.place(-1 if from_queue else i,true)
        guest.lane=-1
    var index=0
    var clock=0.
    var touch=INF
    var culprit
    var near=0.
    var ds=1./dt0
    var last=events[-1][0]
    var dest=[] if from_queue else [0,1,2,3]
    while clock<last+12.:
        while index<events.size() and clock>=events[index][0]:
            dest=events[index][1]
            for i in 4:a.people[i].place(dest[i] if dest.size()>i else -1)
            index+=1
        for guest in a.people:guest.change_position(ds,false)
        a.Aisle.space(a.people,ds)
        for i in 4:
            var one=a.people[i]
            for j in i:
                var two=a.people[j]
                var d=one.body.position.distance_to(two.body.position)
                if d<.369:near+=ds
                if d<touch:
                    touch=d
                    culprit=[snappedf(clock,.01),i,j,one.step,two.step,a.table.root.to_local(one.body.position),a.table.root.to_local(two.body.position)]
        if index==events.size() and a.settled():break
        clock+=ds
    if trace or touch<.394 or not a.settled():print("MIX ",dt0," ",snappedf(clock-last,.01)," ",snappedf(touch,.01)," ",snappedf(near,.01)," ",culprit)
    check(a.settled() and clock<last+9.,"group got stuck "+str([events,dest,state()]))
    check(touch>.394,"pass without clipping "+str(events))
