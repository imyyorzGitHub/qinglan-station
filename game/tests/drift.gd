extends SceneTree
## Check close petals and the wider halo around harbour lights through
## tilted, wide and telephoto views, including viewpoints over the sea.
const Game=preload("res://main.gd")
class Pollen extends "res://world/life.gd":
    var samples=[]
    func mote(pos:Vector3,size:float,color:Color,alpha:float,type:float=.0,spin:float=.0,lamp=Vector2.ZERO):
        if alpha>=.012:samples.append([pos,size,color,alpha,type,spin])
var g
var field=Pollen.new()
var count=0
var failures=0
var all=0
var total=0
var on_screen=0
var ran=0
func check(ok,note):
    count+=1
    if ok:return
    failures+=1
    if failures<8:print("FAIL ",note)
func survey(location,pitch,yaw,roll,angle,span):
    var cam=field.lens.cam
    cam.fov=angle
    cam.global_transform=Transform3D(Basis.from_euler(Vector3(pitch,yaw,roll)),location)
    field.point=location
    field.time=span
    var planes=cam.get_frustum()
    check(planes.size()==6,"view pyramid")
    field.all_directions=true
    field.samples=[]
    field.pollen()
    var full=field.samples
    field.all_directions=false
    field.samples=[]
    field.pollen()
    var fraction=field.samples
    var i=0
    for mark in full:
        var keep=true
        for edge in planes:
            if edge.distance_to(mark[0])>mark[1]*.708:
                keep=false
                break
        var stays=i<fraction.size() and mark==fraction[i]
        if stays:i+=1
        if keep:
            on_screen+=1
            check(stays,"a visible mote was dropped at "+str(mark[0]))
    all+=full.size()
    total+=fraction.size()
    check(i==fraction.size(),"sample order or colour changed")
    ran+=1
func _initialize():call_deferred("run")
func run():
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    await process_frame
    field.land=g.land
    field.floaters=g.life.floaters
    var places=[Vector3(-2.3,3.62,1.2),Vector3(-6.5,2.21,2.),Vector3(-17.4,4.61,-5.45),Vector3(3.17,3.14,31.),Vector3(6.49,17.51,2.8),Vector3(4.31,2.03,68.)]
    var levels=[.39,.654,.97]
    var view=SubViewport.new()
    view.render_target_update_mode=SubViewport.UPDATE_DISABLED
    root.add_child(view)
    var camera=Camera3D.new()
    view.add_child(camera)
    field.lens={"cam":camera}
    for extent in [Vector2i(1440,810),Vector2i(844,390),Vector2i(420,814),Vector2i(960,720)]:
        view.size=extent
        await process_frame
        check(camera.get_viewport().size==extent,"viewport dimensions")
        for hour in levels:
            g.land.daylight(hour)
            for location in places:
                for j in 32:
                    field.quality=j%3
                    survey(location,1.39*sin(1.37*j),j*TAU/32.,.39*cos(j*.51),24.+(j*7)%78,.283*j+.089*ran)
    view.queue_free()
    print("Pollen ",ran," views. ",total," / ",all," motes submitted, ",on_screen," within view")
    check(on_screen>100 and total<.81*all,"unhelpful filter")
    g.play()
    g.film.skip()
    check(not g.life.all_directions,"normal field")
    g.moments.enter()
    check(g.mode=="photo" and g.life.all_directions,"keep motes on the far side when orbiting a frozen shot")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    print("DRIFT ",count," checks ",failures," failures")
    quit(1 if failures else 0)
