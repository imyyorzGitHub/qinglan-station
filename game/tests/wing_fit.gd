extends "res://tests/gauge.gd"
## Isolate canopy geometry from town navigation. Check the moving cloth,
## runner, grip, brim and knuckles on a regular lift and a mid-air restart.
const Traveler=preload("res://actors/traveler.gd")
const Girl=preload("res://actors/performer.gd")

var failures=0
func check(ok,why):
    if not ok:
        failures+=1
        printerr("FAIL ",why)
func test_mesh():
    # The Blender export packs the section into alpha and the material
    # coordinate of each hinge in UV.x. Check the imported data, too.
    var top=hero.skyhook.STOCK.instantiate()
    var sheets=top.find_children("*","MeshInstance3D",true,false)
    check(sheets.size()==3,"all three parasols")
    for node in sheets:
        var m=node.mesh
        var tags={}
        var stays={}
        var peak=.0
        var error=.0
        var count=0
        for surface in m.get_surface_count():
            var a=m.surface_get_arrays(surface)
            var vertices=a[Mesh.ARRAY_VERTEX]
            var groups=a[Mesh.ARRAY_COLOR]
            var tex=a[Mesh.ARRAY_TEX_UV]
            check(tex!=null and groups!=null,"authored panel coordinates")
            if tex==null or groups==null:continue
            for i in vertices.size():
                var v=vertices[i]
                count+=1
                var k=roundi(groups[i].a*15.)
                tags[k]=tags.get(k,0)+1
                var u=tex[i].x
                var angle=TAU*tex[i].y
                if k==3:
                    var side=roundi(tex[i].y*12.)%12
                    var span=stays.get(side,Vector2(1.,.0))
                    stays[side]=Vector2(minf(span.x,u),maxf(span.y,u))
                    var rev=Vector3(cos(angle),.0,-sin(angle))
                    var pin=rev*(.027+.40374387*u)+Vector3.UP*(.78507208+.2266272*u)
                    error=maxf(error,v.distance_to(pin))
                if k==5:
                    var center=hero.skyhook.rib(u,1.48,.646)
                    peak=maxf(peak,center.distance_to(Vector2(Vector2(v.x,v.z).length(),v.y)))
        print(node.name," ",count," vertices, ",tags.size()," groups, ",stays.size()," stays, vertex margins ",snappedf(peak,.0001)," / ",snappedf(error,.0001))
        check(count>13000 and tags.size()>=15 and tags.get(7,0)>1000,"panels and hardware")
        check(peak<.022 and error<.018,"section coordinates agree with open frame")
        check(stays.size()==12,"twelve hinges")
        for range1 in stays.values():
            check(range1.x<.037 and range1.y>.963,"full pin span")
    top.free()

func glide(rate,phase,rot,op,repeat):
    step=1./rate
    var k=hero.skyhook
    k.reset(hero)
    first=true
    x.rotation.y=.0
    x.position=Vector3.ZERO
    hero.grounded=true
    x.clock=phase
    x.gait_speed=op
    hero.velocity=Vector3.BACK*op
    for i in 11:x.tick(step,op,.0,false,.0)
    local_time=.0
    var signum=signf(rot)
    for j in ceili(2.61/step):
        var t=step*(j+1)
        var on=t<1.463 or (repeat and t>1.637 and t<1.992)
        var flight=on and t>.167
        var yaw=rot*(smoothstep(.49,.753,t)-smoothstep(.983,1.232,t))
        x.rotation.y+=yaw*step
        var wish=Vector3.BACK.rotated(Vector3.UP,x.rotation.y+.08*signum)
        hero.velocity=hero.velocity.move_toward(wish*lerpf(op,5.32,smoothstep(.61,1.,t)),step*13.)
        hero.actual_speed=hero.velocity.length()
        hero.time_off=t
        hero.grounded=false
        hero.do_glide=flight
        hero.glide=move_toward(hero.glide,1. if flight else .0,step*(6.4 if flight else 10.))
        if t<.168:hero.dy=6.12-t*16.6
        else:hero.dy=move_toward(hero.dy,(5.89 if t<1.04 and op<4. else -1.39) if flight else -9.32,step*12.3)
        k.advance(hero,step,on,yaw)
        x.tick(step,hero.actual_speed,hero.dy,true,yaw)
        k.fit(hero)
        local_time=t
        record(j)
    print("wing %s %.1f %.1f %.1f total %d   cloth %.1fmm   post %.1fmm   hand %.1f°   speed %.1f   swing %.1f"%[rate,phase,rot,op,sample_count,1000.*canvas_gap,1000.*flutter_gap,elbow,high_speed,hard_stop])
func run():
    flags=OS.get_cmdline_user_args()
    hero=Traveler.new()
    x=Girl.new()
    hero.body=x
    root.add_child(x)
    x.dress(Traveler.GIRL)
    cover=Node3D.new()
    x.add_child(cover)
    hero.umbrella=cover
    hero.skyhook.material=ShaderMaterial.new()
    hero.skyhook.material.shader=hero.skyhook.FABRIC
    hero.spawned=true
    test_mesh()
    var rates=[60]
    var poses=[[1.263,-3.7,.0,true]]
    for key in flags:
        if key.begins_with("fps="):rates=[int(key.substr(4))]
    if "trial" in flags or "sweep" in flags:
        poses.append([23.8,13.41,5.7,false])
        poses.append([97.31,-12.461,4.19,true])
        poses.append([84.11,.0,.36,false])
    if "sweep" in flags:rates=[10,11,12,15,18,24,30,47,60,90,120]
    for rate in rates:
        for trial in poses:
            glide(rate,trial[0],trial[1],trial[2],trial[3])
    check(sample_count>21,"fully lifted")
    check(sound_frame(),"head clearance and stretcher length")
    check(secure_grip(),"wrist and leather contact")
    check(high_speed<7.447 and hard_stop<6.471,"no wrist pop")
    if failures or "trace" in flags:print("Peaks ",stats)
    print("Inspected ",sample_count," airborne frames, ",failures," errors")
    x.free()
    quit(0 if failures==0 else 1)
