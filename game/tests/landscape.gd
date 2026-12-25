extends SceneTree
const Land=preload("res://world/land.gd")
const Town=preload("res://world/town.gd")
const Player=preload("res://actors/performer.gd")
func _initialize():
    call_deferred("shoot")
func shoot():
    var land=Land.new()
    root.add_child(land)
    var t=Time.get_ticks_msec()
    land.setup()
    var town=Town.new()
    land.add_child(town)
    town.setup(land)
    town.race.restore([0,2,0])
    town.ferry.visible=true
    town.docking=1.
    town.tick(.84)
    print(town.kit.parts.keys())
    print("Terrain ",Time.get_ticks_msec()-t)
    var player=Player.new()
    land.add_child(player)
    player.dress(load("res://assets/actors/man.glb"))
    player.tick(.04,0.)
    var cam=Camera3D.new()
    land.add_child(cam)
    cam.fov=50.
    cam.near=.048
    cam.far=332.
    var args=OS.get_cmdline_user_args()
    var views=[
        ["front",-3.38,2.73,.341,Vector3(.16,2.04,9.3),Vector3(-.53,2.69,-1.36),.26],
        ["shop",-1.98,-.08,-2.62,Vector3(-1.38,1.81,3.71),Vector3(.48,1.75,-1.18),.29],
        ["desk",-6.4,1.31,3.14,Vector3(-.96,2.21,2.4),Vector3(-.4,1.31,-.28),.37],
        ["wharf",3.19,30.21,.18,Vector3(-2.46,2.21,-4.47),Vector3(.28,1.17,2.12),.47],
        ["lock",-15.36,-17.46,-1.57,Vector3(-2.25,4.72,1.21),Vector3(-1.81,.46,-.97),.21],
        ["hill",4.04,-10.51,.46,Vector3(-2.7,1.83,6.43),Vector3(.82,3.78,-5.55),.37],
        ["flour",-15.14,-6.3,-1.99,Vector3(3.76,2.61,.36),Vector3(-2.39,1.63,-2.12),.26],
        ["port",3.11,19.12,.43,Vector3(.44,2.36,-4.54),Vector3(-.06,1.61,3.97),.65],
        ["sunset",3.71,33.41,.79,Vector3(1.39,2.61,-3.5),Vector3(-.49,1.42,2.96),.89],
        ["pan",0.,0.,0.,Vector3(19.,48.,64.),Vector3(-.5,1.,-5.),.23],
        ["bread",1.,3.,.49,Vector3(2.,1.29,2.14),Vector3(-.14,1.13,-.13),.34],
        ["bay",3.21,10.18,.09,Vector3(1.63,2.06,-4.21),Vector3(-.46,1.32,.5),.33],
        ["soil",2.56,3.41,3.24,Vector3(-.54,2.01,3.98),Vector3(.27,1.18,0.),.22],
        ["mill",-14.,-4.,-2.02,Vector3(4.4,1.99,2.5),Vector3(0.,1.41,-1.),.21],
        ["beach",-.06,23.77,.91,Vector3(-3.56,1.86,-3.),Vector3(.51,1.17,-.31),.89]]
    for j in [[.861,.16],[-1.25,.42],[-2.92,.27],[2.55,.2],[.266,.45],[1.53,.91],[3.73,.88],[-.25,.182]]:
        var a=j[0]
        var v=Vector3(sin(a),.0,cos(a))
        var p=v*29.
        var eye=Vector3(.0,9.63,.0)-v*2.83
        var to=v*35.+Vector3(.0,6.61,.0)
        views.append(["ocean"+str(views.size()-15),p.x,p.z,a,eye,to,j[1]])
    for j in [["pigeon",.861,37.,.298,7.63],["lido",-2.92,26.,.176,11.411],["dockyard",-1.25,41.,.431,10.8],["clock",-2.92,36.,1.,4.721],["boats",.861,48.,.86,3.656]]:
        var a=j[1]
        var v=Vector3(sin(a),.0,cos(a))
        var p=v*j[2]
        var eye=Vector3(.0,j[4],.0)
        var to=v*36.+Vector3(.0,4.16,.0)
        views.append([j[0],p.x,p.z,a,eye,to,j[3]])
    if "lite" in args:town.kit.level_for_islands(0)
    root.msaa_3d=Viewport.MSAA_2X
    for view in views:
        if args.size()>0 and not args.has(view[0]): continue
        var pos=land.at(view[1],view[2])
        player.position=pos
        RenderingServer.global_shader_parameter_set("girl_position",pos)
        player.rotation.y=view[3]
        land.daylight(view[6])
        cam.position=pos+view[4]
        cam.look_at(pos+view[5])
        for k in 3: await process_frame
        await RenderingServer.frame_post_draw
        var im=root.get_texture().get_image()
        im.save_png("res://../build/"+view[0]+".png")
        print(view[0]," ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," triangles, ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," draws")
    quit()
