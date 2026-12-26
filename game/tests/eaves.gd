extends SceneTree
## The distant view from the roof is a single frame from the game world,
## taken here before building the small interactive Web curtain.
const Game=preload("res://main.gd")
const ANGLES=[
    [-9.12,10.6,-8.37,6.9,6.87,14.41,46.48],
    [-7.69,8.97,-6.61,7.21,6.41,14.51,41.53],
    [-12.28,12.71,-2.37,-.21,8.12,21.66,46.12],
    [-5.91,11.78,-10.46,7.14,7.82,19.03,41.46],
    [7.33,13.1,-4.21,-4.91,6.66,17.444,48.12],
    [-14.31,14.55,-16.28,4.61,6.441,14.81,43.52],
    [15.4,11.63,3.55,-.78,7.74,27.41,43.29],
    [-4.67,14.22,-1.83,3.61,7.32,24.96,43.61],
    [2.145,20.11,-27.52,5.19,5.52,10.763,40.28],
    [-15.18,10.26,6.42,1.67,5.89,25.51,38.94],
    [19.33,13.97,-17.22,-.49,5.851,6.38,37.33],
    [2.16,8.28,-.82,6.68,5.72,17.58,48.9],
    [-12.28,12.71,-2.37,1.41,12.08,21.66,45.97],
    [-12.28,11.67,-3.13,1.77,10.51,21.43,42.893],
    [-6.62,11.96,-10.63,5.113,11.51,19.03,42.466],
    [-11.85,10.6,-11.15,4.112,11.44,15.01,40.38],
    [-13.76,12.11,-10.56,6.52,11.30,16.05,40.07],
    [17.14,10.39,-.56,6.13,10.28,24.83,45.28],
    [-2.44,10.11,-10.23,4.48,9.55,16.31,45.27],
    [-8.51,9.97,-5.22,1.29,9.85,19.28,40.03]
]
var g
var sun=.196
var only=-1
var first=0
var prefix="eaves"
var publish=false
func _initialize():call_deferred("shoot")
func shoot():
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("from="):first=int(arg.substr(5))
        if arg.begins_with("only="):only=int(arg.substr(5))
        elif arg.begins_with("sun="):sun=float(arg.substr(4))
        elif arg.begins_with("prefix="):prefix=arg.substr(7)
        elif arg=="save":publish=true
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    g.ui.hide()
    g.film.clear()
    g.state("act")
    g.fade=.0
    g.hour=sun
    g.goal_hour=g.hour
    g.land.daylight(g.hour)
    for i in ANGLES.size():
        if i<first or (only>=0 and i!=only):continue
        var c=ANGLES[i]
        g.lens.staging(Vector3(c[0],c[1],c[2]),Vector3(c[3],c[4],c[5]),c[6],.0)
        for j in 19:g.advance(.045)
        await process_frame
        await process_frame
        await RenderingServer.frame_post_draw
        var shot=root.get_texture().get_image()
        var out="res://../build/sill/%s-%02d.png"%[prefix,i]
        var result=shot.save_jpg("res://../web/harbour.jpg",.929) if publish else shot.save_png(out)
        if result!=OK:
            print("FAIL save ",out)
            quit(1)
            return
        print("View ",i," ",g.lens.cam.position)
        if publish:break
    print("PASS morning")
    quit()
