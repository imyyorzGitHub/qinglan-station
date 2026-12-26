extends "res://tests/sight.gd"
## Fixed camera, same in-game time, a changing sky. Measure actual light
## lost at the character and across a wide view of the port.
const SHOTS={
    "lane":[Vector2(1.514,2.14),.091,null,null,42.],
    "slope":[Vector2(-11.,1.),.52,Vector3(-13.096,13.41,-12.78),Vector3(-.83,1.751,11.51),47.31],
    "orchard":[Vector2(-10.66,3.),2.282,Vector3(-5.331,5.397,4.83),Vector3(-11.,2.87,2.161),47.12],
    "wet":[Vector2(1.,25.26),.0,Vector3(10.01,9.759,22.22),Vector3(-1.31,.871,29.58),43.891],
    "close":[Vector2(1.514,2.14),.091,Vector3(2.426,3.393,4.779),Vector3(1.548,3.24,2.14),32.77],
    "park":[Vector2(-9.,23.2),2.772,Vector3(-3.145,9.44,36.86),Vector3(-8.377,2.865,13.35),48.11],
    "mill":[Vector2(-14.,7.27),.061,Vector3(-17.36,8.11,14.93),Vector3(-15.,4.382,3.32),41.227],
    "light":[Vector2(11.,16.54),1.934,Vector3(20.146,13.33,20.17),Vector3(2.63,6.48,5.76),46.1],
}
var errors=0
var samples=0
var names=[]
var moments=[0.,6.,12.,18.,23.,26.,33.,51.]
func test(ok,desc):
    samples+=1
    if not ok:
        errors+=1
        printerr("FAIL ",desc)
func take(tag,clock,strength):
    g.land.cloud_at(clock,strength)
    await process_frame
    await RenderingServer.frame_post_draw
    var frame=root.get_texture().get_image()
    if "save" in options:
        frame.save_jpg("res://../build/"+out+"-"+tag+".jpg",.97)
    return frame

func still(key):
    var row=SHOTS[key]
    var pos=g.land.at(row[0].x,row[0].y)
    h.warp(pos,row[1])
    g.field(row[1]-PI,.0)
    step(.411)
    if row[2]!=null:c.staging(row[2],row[3],row[4],.0)
    g.town.kit.distance_models(c.cam.position,g.prefs.quality)
    g.town.read_signs(c.cam.position,h.body.position+Vector3.UP,.0)
    g.crowd.draw_crowd(c)
    if "close"==key:h.turn_to(c.cam.position,.0,true)
    g.ui.hide()
    var im=await take(key+"-clear",moments[0],.0)
    var largest=.0
    var full=.0
    var count=0
    for t in moments:
        var picture=await take(key+"-"+str(int(t)),t,1.)
        var luminous=.0
        var loss=.0
        var local=.0
        var local_loss=.0
        var area=0
        var n=0
        var maxloss=.0
        for x in range(1,im.get_width(),7):
            for y in range(1,im.get_height(),7):
                var a=im.get_pixel(x,y).get_luminance()
                var d=picture.get_pixel(x,y).get_luminance()
                if a<.142:continue
                luminous+=a
                loss+=a-d
                if a-d>.05:area+=1
                n+=1
                if absf(float(x)/im.get_width()-.5)<.111 and absf(float(y)/im.get_height()-.5)<.217:
                    local+=a
                    local_loss+=a-d
                maxloss=maxf(maxloss,a-d)
        var effect=float(area)/maxf(1.,n)
        var change=loss/maxf(1.,luminous)
        var center=local_loss/maxf(1.,local)
        if "detail" in options:print("%s %.1f  change %+.3f centre %+.3f area %.3f peak %.3f"%[key,t,change,center,effect,maxloss])
        largest=maxf(largest,center)
        full=maxf(full,effect)
        count+=1
    test(largest<.215,"preserve local contrast "+key)
    print("View ",key," peak change %.3f peak affected area %.3f"%[largest,full])
    return full

func run():
    options=OS.get_cmdline_user_args()
    out="sunbreak"
    for arg in options:
        if arg.begins_with("prefix="):out=arg.substr(7)
        if arg.begins_with("times="):
            moments=[]
            for m in arg.substr(6).split(","):moments.append(float(m))
        if arg in SHOTS:names.append(arg)
    if not names:names=SHOTS.keys()
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    g.saving_disabled=true
    root.add_child(g)
    await g.booted
    await process_frame
    c=g.lens
    h=g.hero
    b=g.book
    g.play()
    g.film.skip()
    step(1.738)
    var l=g.land
    test(l.cloud_time>1.71 and l.brightness>.53,"moves with the simulator")
    var temp=l.cloud_time
    g.hands.press(KEY_ESCAPE)
    step(.59)
    test(g.modal!="" and l.cloud_time==temp,"freeze with the player")
    g.hands.press(KEY_ESCAPE)
    step(.97)
    test(g.modal=="" and l.cloud_time>temp+.94,"resume")
    var clear=l.cloud_at(11.,.0)
    test(clear.z==.0,"no shade")
    l.wind(4.,false,.0)
    test(l.brightness>.95,"fair weather")
    l.wind(4.,false,1.)
    test(l.brightness<.1,"in rain")
    l.wind(4.,true,.0)
    test(l.brightness==.0,"reduced motion")
    l.daylight(.924)
    test(l.cloud_at(6.,1.).z==.0,"dusk")
    l.daylight(.21)
    test(l.cloud_at(6.,1.).z>.98,"clear morning")
    if DisplayServer.get_name()!="headless":
        for key in names:await still(key)
    print("SUNBREAK ",samples," checks ",errors," failures")
    g.sound.stop_all()
    quit(1 if errors else 0)
