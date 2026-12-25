extends "res://tests/passage.gd"
## Exercise both turns of the boat. The last frame of the jump and the
## first playable frame should place all three neighbours on the same boards.
func run():
    flags=OS.get_cmdline_user_args()
    prefix="plank"
    dt=1./43.
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):dt=1./float(opt.substr(4))
    await boot()
    for side in [1,0]:
        var from=1-side
        var pier=v.pier
        var tag="lemon" if side else "port"
        h.warp(g.town.landmarks.sail if side else a.shore.locations.lark,.226)
        v.board(from)
        if not check(v.stage=="board","board "+tag):break
        var boat=v.ship
        check(g.nav.navigable(pier.anchor),"clear of crates")
        check(g.nav.navigable(pier.mother_jump),"near the opening")
        for j in 12:
            step(pier.HOP/12.)
            await photo(tag+"up"+str(j))
        v.skip()
        sea.center=sea.LANDING[side]
        sea.yaw=sea.HEAD[side]
        v.dock(side)
        step(v.MOORING+.00001)
        check(v.stage=="land","drop the sail")
        await photo(tag+"land")
        var nearest=Vector3(100.,100.,100.)
        var label=""
        var previous=[]
        var change=[.0,.0,.0]
        var frames=ceili(pier.EXIT/dt)
        for i in frames:
            step(pier.EXIT/frames+.000001)
            var pos=[h.body.position,boat.captain.position,g.pets.cat.position]
            if i>frames*.423:check(g.nav.navigable(pos[1]),"mother "+str(pos[1]))
            if i>frames*.678:check(g.nav.navigable(pos[0]),"girl "+str(pos[0]))
            for j in 3:
                var d=pos[j].distance_to(pos[(j+1)%3])
                nearest[j]=minf(nearest[j],d)
                if not previous.is_empty():
                    change[j]=maxf(change[j],pos[j].distance_to(previous[j])*frames/pier.EXIT)
            previous=pos
            var idx=str(ceili(24.*(i+1)/frames))
            if idx!=label:
                label=idx
                await photo(tag+idx)
        print(tag," nearest ", nearest," spikes ",change," land ",previous)
        check(g.mode==("isle" if side else "field"),"walk "+tag)
        check(nearest.x>.643 and nearest.y>.524 and nearest.z>.456,"space to jump "+tag)
        for j in 3:
            check(change[j]<10.339,"continuous "+tag+" "+str(j))
            var spot=previous[j]
            check(g.nav.navigable(spot),"no rail at "+str(spot))
            check(absf(g.land.floor_y(spot.x,spot.z)-spot.y)<.003,"settled on pier")
        step(.37)
        await photo(tag+"quay")
        step(1.27)
        await photo(tag+"path")
        check(boat.captain.position.distance_to(previous[1])>.66,"walking inland")
    print("gangway ",checks," checks ",failures," failures")
    quit(1 if failures else 0)
