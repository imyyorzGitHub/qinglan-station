extends "res://tests/render_cost.gd"
## Compare alternate masks and pixel scales within the same process.
## Run with --disable-vsync --max-fps 0 and flags after --, e.g.
## --software frame=street loops=12 or scale frame=shop.
var presized=false
var prior=1.
var loops=10
var level_mask=(1<<20)-1
var profiles=[]
var chosen="street"
var cycles=1
var results={}

func config(mask,ui,ratio):
    g.ui.visible=ui
    g.lens.cam.cull_mask=mask
    root.scaling_3d_scale=prior*ratio
func sample(label,rec):
    var key=rec[0]
    config(rec[1],rec[2],rec[3])
    for i in 2:await RenderingServer.frame_post_draw
    var pass_usec=Time.get_ticks_usec()
    var prev=pass_usec
    var times=[]
    var physics=0
    for i in loops:
        if "step" in args:
            g.advance(.023)
            physics+=Time.get_ticks_usec()-prev
            g.ui.visible=rec[2]
        elif rec[2] and "fixed" not in args:
            g.ui.queue_redraw()
        await RenderingServer.frame_post_draw
        var now=Time.get_ticks_usec()
        times.append((now-prev)*.001)
        prev=now
    var average=(prev-pass_usec)*.001/loops
    var polys=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
    var calls=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
    if key not in results:results[key]=[]
    results[key].append_array(times)
    times.sort()
    print("Cost %-12s %-12s   %7d %4d   %5.2f mean, %5.2f median [%5.2f, %5.2f] • %4.2f ms step"%[label,key,polys,calls,average,times[loops/2],times[loops/4],times[3*loops/4],physics*.001/loops])
func init_profile():
    presized=true
    Engine.max_fps=0
    prior=root.scaling_3d_scale
    print("base display ",root.size," scale ",prior," cap ",Engine.max_fps)
    for j in args:
        if j.begins_with("frame="):chosen=j.substr(6)
        if j.begins_with("loops="):loops=int(j.substr(6))
        if j.begins_with("cycles="):cycles=int(j.substr(7))
    if "scale" in args:
        for factor in [1.,.754,.511,1.373]:
            for hud in [true,false]:
                profiles.append(["%s-%s"%[factor,int(hud)],level_mask,hud,factor])
    else:
        profiles.append(["all",level_mask,true,1.])
        profiles.append(["empty",0,false,1.])
        profiles.append(["HUD",0,true,1.])
        profiles.append(["land",level_mask,false,1.])
        if "brief" in args:return
        for names in ["ground,sea","tree,woods,grass,flowers","house,shop,work,street","girl,clothes","crowd","cat,animals,broom","props,many,other"]:
            var mask=0
            for key in names.split(","):mask+=1<<GROUPS.find(key)
            if "without" in args:mask=level_mask-mask
            profiles.append([names.split(",")[0],mask,false,1.])
func time(label):
    if not presized:init_profile()
    if chosen!="all" and not label in chosen.split(","):return
    for j in 6:g.advance(.026)
    if label=="street" and "later" in args:
        for k in 90:g.advance(.067)
    group()
    await process_frame
    results.clear()
    for cycle in cycles:
        if cycle%2:profiles.reverse()
        for rec in profiles:
            await sample(label,rec)
        if cycle%2:profiles.reverse()
    if cycles>1:
        for key in results:
            var times=results[key]
            times.sort()
            var trimmed=times.slice(times.size()/6,5*times.size()/6)
            print("TOTAL %-10s %-10s median %6.2f trimmed %6.2f"%[label,key,times[times.size()/2],trimmed.reduce(func(a,b):return a+b,.0)/trimmed.size()])
    config(level_mask,true,1.)
