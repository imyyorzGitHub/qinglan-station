extends SceneTree
## Check the moving contents of the bakery eaves in the real chapter.
## art/bell_fit.py separately tests the mesh inside the bronze shell.
const Game=preload("res://main.gd")
var g
var b
var w
var p
var dt=1./24.
var flags
var failures={}
var left_count=0
var right_count=0
var travel={}
var fast=.0
var distance=.0
var spread=.0
var elbow=.0
var flow=.0
var swivel=.0
var corner=Vector2(1.,1.)
var farthest=Vector2.ZERO
var gap=.0
var gap_frame=.0
var gap_sash=.0
func _initialize():call_deferred("run")

func check(ok,label):
    if ok or label in failures:return
    failures[label]=true
    printerr("FAIL bronze ",label," mode ",g.mode," at ",w.elapsed," count ",w.count)

func spend(t):
    var n=ceili(t/dt)
    for i in n:
        g.advance(t/n)
        if g.mode=="chime":sample(t/n)

func contour(item):
    var data=[]
    for v in item.find_children("*","MeshInstance3D",true,false):
        var pts=PackedVector3Array()
        var box=v.get_aabb()
        for i in 8:pts.append(box.get_endpoint(i))
        data.append([v,pts])
    return data

func most(nodes):
    var x=-100.
    for pair in nodes:
        var t=pair[0].global_transform
        for q in pair[1]:x=maxf(x,(t*q).x)
    return x

func fit():
    var k=g.galley
    var old=k.swing
    var tin=contour(g.town.awning)
    var door=contour(k.sash.root)
    var frame=-100.
    var sash=-100.
    k.sash.joined=true
    for j in 21:
        var a=j*.05
        k.swing=a
        k.move_awning()
        frame=maxf(frame,most(tin))
        for q in [-1.,1.]:
            k.sash.position_bar(a,1.,q)
            sash=maxf(sash,most(door))
    k.sash.joined=false
    k.swing=old
    k.move_awning()
    var pivot=w.bell.global_position
    var brass=w.bell.get_node("Brass")
    var vertices=PackedVector3Array()
    for i in brass.mesh.get_surface_count():
        vertices.append_array(brass.transform*brass.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX])
    var left=pivot.x
    # Includes the more pronounced first shake at the start of the chapter.
    for j in range(-23,24):
        var r=Basis(Vector3.BACK,.019*j)
        for v in vertices:left=minf(left,pivot.x+(r*v).x)
    gap_frame=left-frame
    gap_sash=left-sash
    print("Overhang conservative gaps %.3f / %.3f, left %.3f awning %.3f rails %.3f"%[gap_frame,gap_sash,left,frame,sash])
    check(frame<=left and sash<=left,"clearance")

func trace(part,t):
    if not part.arm.visible:
        travel.erase(part.side)
        return
    var sk=part.sk
    var rig=part.arm.transform*sk.transform
    var n=part.joints.Wrist
    var wrist=rig*sk.get_bone_global_pose(n)
    var expected=part.contact*sk.get_bone_global_rest(n)
    distance=maxf(distance,wrist.origin.distance_to(expected.origin))
    var turn=sk.get_bone_pose_rotation(n).get_angle()
    swivel=maxf(swivel,minf(turn,TAU-turn))
    var location=w.bell.to_global(wrist.origin)
    if part.side in travel:
        var shift=location.distance_to(travel[part.side])
        fast=maxf(fast,shift/t)
        if "report" in flags and shift/t>4.:
            print("speed ",part.side," %.4f theta %.3f swash %.3f %.3f m/s"%[w.elapsed,w.theta,w.swash,shift/t])
    travel[part.side]=location
    var bend=sk.get_bone_pose_rotation(part.joints.Fore).get_angle()
    elbow=maxf(elbow,minf(bend,TAU-bend))
    if part.gap>.0001:return
    var target:Transform3D
    if part==p.left:
        left_count+=1
        target=Transform3D(w.tongue.basis,w.tongue.transform*p.FACE)
    else:
        right_count+=1
        var angle=p.slip.get_shader_parameter("hinge")
        var fold=Basis(Vector3.BACK,angle)
        var pin=w.tongue.transform*(p.KNOT+fold*(p.PIN-p.KNOT))
        target=Transform3D(w.tongue.basis*fold,pin)
    for id in ["Finger0Tip","ThumbTip","Wrist"]:
        var j=part.joints[id]
        var actual=rig*sk.get_bone_global_pose(j)
        var desired=target*sk.get_bone_global_rest(j)
        var diff=desired.origin.distance_to(actual.origin)
        if "report" in flags and diff>maxf(gap,.00019):
            print("offset ",id," %.5f part %.1f open %.6f t %.5f after %.5f"%[diff,part.side,part.gap,w.age,p.release_time])
        gap=maxf(gap,diff)
        spread=maxf(spread,(actual.basis.x-desired.basis.x).length())

func sample(t):
    trace(p.left,t)
    trace(p.right,t)
    check(absf(w.theta)<=w.LIMIT+.0001,"impact angle")
    flow=maxf(flow,absf(w.bell.rotation.z))
    var pts=[w.disc()]
    if w.step==w.TIE:pts.append(w.eye())
    elif w.step==w.PULL and w.age>.368:pts.append(w.ribbon())
    for v in pts:
        var r=v/root.get_visible_rect().size
        farthest=farthest.max(r)
        corner=corner.min(r)

func run():
    flags=OS.get_cmdline_user_args()
    for a in flags:
        if a.begins_with("fps="):dt=1./float(a.substr(4))
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    await process_frame
    w=g.chime
    p=w.palms
    b=g.book
    g.prefs.reduced="reduced" in flags
    g.apply_prefs()
    g.play()
    g.film.skip()
    b.phase=b.CLOSED
    b.water=true
    b.delivered=true
    b.repaired=true
    b.milled=true
    b.shaken=7
    b.fruit_bits=63
    b.gates=[0,2,0]
    b.picked=[true,true,true]
    b.tray=[0,1,0,1]
    b.sold=[0,1,2,3]
    g.sync()
    check(not p.slip.get_shader_parameter("printed"),"blank paper")
    b.emblem=[[0,3,5,0,256,256],[11,1,1,0,100,138]]
    g.sync()
    check(p.slip.get_shader_parameter("printed"),"sealed")
    g.hero.warp(g.land.at(.37,-.741),2.97)
    spend(.66)
    if "fit" in flags:fit()
    g.quest.interact("bell")
    spend(.48)
    check(g.mode=="chime" and p.left.arm.visible,"medallion")
    if "leave" in flags:
        w.action()
        spend(.811)
        g.back()
        check(g.mode=="field" and not b.rang and not p.pair.visible and not g.moments.iris.lens.visible,"stow")
        b.emblem=[]
        g.sync()
        check(not p.slip.get_shader_parameter("printed"),"clear print")
        spend(.34)
        travel.clear()
        g.quest.interact("bell")
        spend(.41)
    w.action()
    while w.step==w.TIE and w.elapsed<3.:spend(dt)
    check(w.step==w.PULL and w.count==0,"seat")
    if "fast" not in flags:spend(.7)
    if "cancel" in flags:
        var pin=w.ribbon()
        w.touch(31,pin)
        w.drag(31,pin+Vector2.RIGHT*w.unit()*.48)
        w.release(31,pin,true)
        spend(.37)
        check(not w.pulling and w.count==0,"cancel")
    for j in 3:
        var side=-1. if "left" in flags else 1.
        if j==1 and "same" not in flags:side=-side
        w.action(side)
        var t=w.elapsed
        while w.count<=j and w.elapsed-t<1.2:spend(dt)
        check(w.count==j+1 and b.rang==(j==2),"impact"+str(j))
        if j<2:spend(.65 if "fast" in flags else 1.31)
    spend(1.77)
    check(g.mode=="chat" and not p.pair.visible and not g.moments.iris.lens.visible,"answer")
    print("At %.1f Hz %d + %d poses. Wrist %.6f contact %.6f twist %.6f bends %.3f/%.3f rad speed %.3f swing %.4f"%[1./dt,left_count,right_count,distance,gap,spread,swivel,elbow,fast,flow])
    print("Region ",corner," -> ",farthest)
    check(left_count>2 and right_count>0,"grip")
    check(gap<.001 and spread<.003 and distance<.001,"contact")
    check(corner.x>.015 and corner.y>.08 and farthest.x<.985 and farthest.y<.934,"visibility")
    check(swivel<.62 and elbow<1.81,"reach")
    check(flow<.437 and fast<6.1,"motion")
    print("Windbell failures ",failures.size())
    g.sound.stop_all()
    await create_timer(.148).timeout
    quit(1 if failures.size() else 0)
