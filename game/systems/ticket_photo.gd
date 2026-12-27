extends RefCounted
## The ticket photographer. Only the paused 3D camera or a fresh print
## from this session can be the source. Never open an incoming image.
const Exposure=preload("res://systems/exposure.gd")
var slide:Texture2D
var caption=""
var showing=false
var winding=false
var received=false
var shutter=0
var motif=-1

func clear():
    shutter+=1
    motif=-1
    slide=null
    caption=""
    showing=false
    winding=false
    received=false

func possible(f):
    return f.active and f.g.mode!="title" and f.g.modal==f.PANEL and f.printable()

func use_print(g):
    slide=g.prints.pending_texture
    caption=g.prints.pending.place
    showing=slide!=null

func title():
    if winding:return "取景中"
    if showing:return "换风景照"
    return "用实拍照" if slide else "拍下此刻"

func turn_over():
    showing=false
    if winding:
        shutter+=1
        winding=false

func choose(f):
    if not possible(f) or winding or f.issuing:return
    var g=f.g
    if slide:
        showing=not showing
        f.reprint()
        g.sound.play("letter",-4.3,1.073)
        return
    if DisplayServer.get_name()=="headless":return
    # A dedicated viewport keeps the pause menu, prompts and HUD off
    # the paper, even on a large screen with no 3D scaling.
    var film=Exposure.plate(g,true,true)
    if not film:
        f.message("没有拍下来。可以再拍一次，或选一张风景照。",true)
        return
    shutter+=1
    var shot=shutter
    var name=g.prints.where()
    winding=true
    g.sound.play("shutter")
    await RenderingServer.frame_post_draw
    var picture
    if is_instance_valid(film):
        if shutter==shot:picture=film.get_texture().get_image()
        film.queue_free()
    if shutter!=shot:return
    winding=false
    if not possible(f):return
    if not picture or picture.is_empty():
        f.message("没有拍下来。可以再拍一次，或选一张风景照。",true)
        return
    picture.convert(Image.FORMAT_RGB8)
    picture.generate_mipmaps()
    slide=ImageTexture.create_from_image(picture)
    caption=name
    showing=true
    f.reprint()
    g.sound.play("advance",-2.57,1.099)
