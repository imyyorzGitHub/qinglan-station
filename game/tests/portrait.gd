extends SceneTree
## Inspect front, profile, blink transition and speech under the same light.
const Actor=preload("res://actors/performer.gd")
var actor
var cam
var stage
var args
var prefix="checks"
var id="man"
var errors=0
var checks=0
var time=.0
var speed=.0
func _initialize():
    call_deferred("shoot")
func test(t,why):
    checks+=1
    if not t:
        errors+=1
        printerr("FAIL ",id," ",why," at ",time)
func sample(seconds):
    var count=ceili(seconds*60.)
    for n in count:
        var step=seconds/count
        actor.tick(step,speed)
        time+=step
        test(actor.joy>=-.000001 and actor.joy<=1.00001 and is_finite(actor.eyes_y) and is_finite(actor.eyes),"gaze")
        test(actor.eye_lid>=-.000001 and actor.eye_lid<=1.00001 and actor.jaw>=-.00001 and actor.jaw<=1.00001,"lids")
func pose(label,angle=.06,pitch=.0,gap=.0266,lift=.0):
    if DisplayServer.get_name()=="headless" or not ("all" in args or label in args):return
    var aim=actor.global_transform*actor.bone("Head")*Vector3(.0,.109+(-.064 if id in ["lan","gu","su","lin"] else .0),.071)
    aim.y+=lift
    cam.position=aim+Vector3(sin(angle),pitch,cos(angle))*gap*35.
    cam.look_at(aim)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+id+"-"+label+".png")
func shoot():
    stage=Node3D.new()
    root.add_child(stage)
    cam=Camera3D.new()
    stage.add_child(cam)
    var bg=Environment.new()
    bg.background_mode=Environment.BG_COLOR
    bg.background_color=Color("d0e3db")
    cam.environment=bg
    cam.near=.027
    cam.fov=31.
    root.msaa_3d=Viewport.MSAA_4X
    args=OS.get_cmdline_user_args()
    for arg in args:
        if arg.begins_with("prefix="):prefix=arg.substr(7)
    var lineup=["man","lin","su","lan","pu","gu","tao","apron","sailor"]
    for name in lineup:
        id=name
        if id!="man" and not ("cast" in args or name in args or DisplayServer.get_name()=="headless"):continue
        actor=Actor.new()
        stage.add_child(actor)
        actor.dress(load("res://assets/actors/"+name+".glb"),true,.221)
        var skin=actor.find_child("Portrait",true,false)
        test(skin!=null,"skin")
        test(skin.mesh.surface_get_format(0)&Mesh.ARRAY_FORMAT_TEX_UV2,"chart")
        if "original" in args:actor.find_child("Ink",true,false).show()
        speed=.0
        actor.target=Vector3(0.,1.386,2.134)
        sample(.41)
        await pose("front")
        await pose("right",-.81,-.07)
        await pose("profile",1.423)
        await pose("top",.67,.43)
        await pose("body",-.37,.01,.071)
        await pose("back",PI-.153,.16,.062,-.238)
        await pose("collar",.281,-.011,.029,-.31)
        await pose("button",-.717,.33,.031,-.323)
        await pose("ribbon",2.267,.443,.059,-.121)
        await pose("allover",.716,.18,.107,-.51)
        actor.target=Vector3(.86,1.81,1.846)
        actor.mood="surprise"
        sample(.137)
        await pose("notice")
        sample(.32)
        await pose("wonder",-.421,-.2)
        for mood in ["consider","concern","hope","happy","decided"]:
            actor.mood=mood
            sample(.572)
            await pose(mood,.267,-.117)
        actor.mood="calm"
        actor.target=Vector3(-1.64,.177,.86)
        sample(.12)
        await pose("see",.091,.07)
        sample(.34)
        await pose("read",-.897,.344)
        actor.target=Vector3(0.,1.31,1.1)
        sample(.661)
        actor.eye_delay=.0
        for i in 7:
            sample(.015)
            await pose("blink"+str(i))
        sample(.35)
        actor.talk=true
        for i in 10:
            sample(.04)
            await pose("talk"+str(i),-.279)
        actor.talk=false
        actor.smile_override=1.
        for i in 6:
            sample(.031)
            await pose("joy"+str(i),.373)
        actor.target=Vector3(.51,1.4,1.4)
        sample(.34)
        await pose("hug",1.12,.07)
        actor.smile_override=.0
        speed=4.957
        sample(.65)
        await pose("run",.713,.23,.034)
        actor.free()
    print("Portrait: ",checks," checks, ",errors," errors")
    quit(1 if errors else 0)
