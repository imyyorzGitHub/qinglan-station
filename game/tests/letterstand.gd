extends "res://tests/porch.gd"
## Plant next to the box after the build, move the box or flowers while
## Sugar is at the other end of the lane and during final approach.
func run():
    flags=OS.get_cmdline_user_args()
    prefix="yardmail"
    for option in flags:
        if option.begins_with("prefix="):prefix=option.substr(7)
        if option.begins_with("fps="):step=1./float(option.substr(4))
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    g.play()
    f=g.film
    p=f.porch
    f.skip()
    var b=g.book
    var post=g.posthouse
    var bird=post.bird
    var yard=g.yard
    var nav=g.nav
    b.delivered=true
    b.home=true
    b.rang=true
    b.repaired=true
    for i in 9:b.shell(i)
    g.sync()
    g.hero.warp(g.land.at(-8.31,21.08),.24)
    g.hands.garden()
    for row in [[4,-8.42,22.86,.11],[1,-9.72,22.8,.0],[3,-10.91,22.65,.0]]:
        yard.select(row[0])
        yard.aim=g.land.at(row[1],row[2])
        yard.angle=row[3]
        check(yard.build(),[row,yard.message])
        check(post.cages.size()==int(row[0]!=4),"perch by flowers")
    g.back()
    g.ui.hide()
    g.fade=.0
    g.lens.cam.near=.021
    var key=yard.pieces[0].get_instance_id()
    var nest=post.point(key)
    var distance=0.
    var high=.0
    var i=0
    var next_stamp=[.091,.238,.433,1.369,-1.32,-.562,-.299,-.114,.014,.211]
    var stamps=0
    var floor_err=.0
    var last=bird.position
    var tag="rise"
    for j in 700:
        g.advance(step)
        if post.taking_air:
            var t=post.hop.time
            var left=post.hop.arrival()
            var v=bird.position
            var gap=v.distance_to(last)
            high=maxf(high,v.y)
            distance+=gap
            last=v
            speed=maxf(speed,gap/step)
            check(bird.transform.is_finite() and bird.scale.distance_to(Vector3.ONE)<.001,"rigid motion")
            var k=Vector2i(floori(v.x/nav.BINS),floori(v.z/nav.BINS))
            for obj in nav.cam_bins.get(k,[]):
                if obj[4]<2.1:continue
                var dif=Vector2(v.x-obj[0],v.z-obj[1])
                if absf(dif.x*obj[5]-dif.y*obj[6])<obj[2]+.084 and absf(dif.x*obj[6]+dif.y*obj[5])<obj[3]+.084:
                    floor_err=maxf(floor_err,obj[4]+obj[8]-v.y)
            if stamps<next_stamp.size():
                var tick=next_stamp[stamps]
                if (left if tick<.0 or stamps>=8 else t)>tick:
                    p.stage=bird.position
                    bird.show()
                    RenderingServer.global_shader_parameter_set("follow_view",.0)
                    await shot(tag+str(stamps),Vector3(.651,.191,.941),Vector3.UP*.091,37.)
                    stamps+=1
            i+=1
        elif i:break
    check(i>6 and not post.taking_air and bird.position.distance_to(nest)<.0021 and post.home_id==key,"arrival")
    check(speed<27. and floor_err<.04,"clear arc")
    print("Distance ",distance," m • max ",speed," • highest ",high," • intrusion ",floor_err," • nest ",nest)
    g.hero.warp(g.land.at(-8.31,21.06),.24)
    spend(.89)
    p.stage=nest
    RenderingServer.global_shader_parameter_set("follow_view",.0)
    await shot("end",Vector3(-1.36,.462,1.11),Vector3.DOWN*.214,37.)
    await shot("side",Vector3(.913,.164,.268),Vector3.UP*.009,37.)
    await shot("feet",Vector3(-.073,.008,.382),Vector3.DOWN*.019,39.)
    await shot("yard",Vector3(1.52,1.291,3.08),Vector3(-.671,-.471,.0),37.)
    yard.remove_piece(1)
    check(post.cages.size()==1,"another flower")
    g.hero.warp(g.land.at(1.813,2.581),.24)
    spend(.43)
    check(post.taking_air and not post.home_id,"far enough")
    spend(6.8)
    check(not post.taking_air and bird.position.distance_to(post.atop)<.005,"back on the street")
    g.hero.warp(g.land.at(-8.31,21.08),.24)
    spend(2.311 if "mid" in flags else 7.82)
    yard.remove_piece(1 if "mid" in flags else 0)
    spend(8.)
    check(post.cages.is_empty() and not post.home_id and bird.position.distance_to(post.atop)<.012,"recover")
    print("Check yard ",calls," calls ",bad," problems")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(1 if bad else 0)
