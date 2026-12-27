extends RefCounted
## Three permanent frames above the bed. A printed copy belongs to this
## installation. Ordinary screenshots stay separate, so changing a frame
## never deletes anything in the player's Pictures or Downloads folders.
const PRINT=preload("res://shaders/print.gdshader")
const PLACES=[-3.92,-3.27,-2.62]
const ELEVATION=2.05
const WIDTH=.506
const HEIGHT=.313
const LENGTH=3
const PATH="user://windbell-print-"
const PRINT_LIMIT=1572864
const DEFAULT_NOTE="还没有放照片。在小镇按 P 打开相机，再选「挂在阁楼」。"
var g
var room
var records=[null,null,null]
var copies=[null,null,null]
var frames=[]
var pending
var pending_texture
var selection=0
var ready=false
var close=false
var path=PATH
var latest_error=""
var disk=true
var formats=["第一张","第二张","第三张"]

func setup(game):
    g=game
    room=g.loft
    disk=not g.test_mode

func file_name(i):
    return path+str(i)+".wbp"

func read_file(file):
    if not FileAccess.file_exists(file):return
    var f=FileAccess.open(file,FileAccess.READ)
    if not f or f.get_length()<56 or f.get_length()>PRINT_LIMIT+2048:return
    if f.get_32()!=0x57424631:return
    var size=f.get_32()
    if size>768 or size<2 or f.get_length()<size+36:return
    var raw=f.get_buffer(size).get_string_from_utf8()
    var data=JSON.new()
    if data.parse(raw)!=OK or not data.data is Dictionary:return
    var info=data.data
    if not info.get("place") is String or info.place.length()>20 or not info.get("day") is float:return
    if not is_finite(info.day) or info.day<1 or info.day>9000000:return
    var encoded=f.get_buffer(f.get_length()-f.get_position())
    if encoded.size()>PRINT_LIMIT:return
    var photo=Image.new()
    if photo.load_jpg_from_buffer(encoded)!=OK:return
    if maxi(photo.get_width(),photo.get_height())>1900:return
    return {"day":int(info.day),"place":info.place,"image":photo}

func store_file(i,card):
    if not disk:return true
    var target=file_name(i)
    var partial=target+".part"
    var bytes=card.image.save_jpg_to_buffer(.944)
    if bytes.size()>PRINT_LIMIT:bytes=card.image.save_jpg_to_buffer(.819)
    if bytes.is_empty() or bytes.size()>PRINT_LIMIT:return false
    var f=FileAccess.open(partial,FileAccess.WRITE)
    if f==null:return false
    f.store_32(0x57424631)
    var tag=JSON.stringify({"day":card.day,"place":card.place}).to_utf8_buffer()
    f.store_32(tag.size())
    f.store_buffer(tag)
    f.store_buffer(bytes)
    f.flush()
    var result=f.get_error()
    f.close()
    if result!=OK or not read_file(partial):return false
    return DirAccess.rename_absolute(ProjectSettings.globalize_path(partial),ProjectSettings.globalize_path(target))==OK

func load_photos():
    if ready:return
    for i in LENGTH:
        var photo=read_file(file_name(i)) if disk else null
        records[i]=photo
        copies[i]=paper_texture(photo.image) if photo else null
    ready=true

func paper_texture(source):
    var mips=source.duplicate()
    mips.generate_mipmaps()
    return ImageTexture.create_from_image(mips)

func attach():
    load_photos()
    for i in LENGTH:
        var page=MeshInstance3D.new()
        page.name="Print"+str(i+1)
        room.place.add_child(page)
        page.position=Vector3(PLACES[i],ELEVATION,-2.389)
        var quad=QuadMesh.new()
        quad.size=Vector2(WIDTH,HEIGHT)
        page.mesh=quad
        page.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var mat=ShaderMaterial.new()
        mat.shader=PRINT
        page.material_override=mat
        frames.append(page)
        sync_photo(i)

func sync_photo(i):
    if i>=frames.size():return
    var page=frames[i]
    page.visible=copies[i]!=null
    if not page.visible:return
    var photo=copies[i]
    var ratio=float(photo.get_width())/photo.get_height()
    var fit=ratio*HEIGHT/WIDTH
    page.material_override.set_shader_parameter("print_image",photo)
    page.material_override.set_shader_parameter("fit",Vector2(maxf(1.,1./fit),maxf(1.,fit)))

func caption(i):
    if records[i]:return records[i].place+"    ·    第 %d 天"%records[i].day
    return "空相框  "+str(i+1)

func where():
    if g.mode=="parlour":return "等船的小客厅"
    if g.mode=="stroll":return "小鲸灯，晚安" if g.homeward.at_home else "牵手回家"
    if g.mode=="prep" and g.galley.handmade.state=="floret":return g.galley.handmade.flowers.LABEL
    if g.mode=="counter" and g.skiff.active:return g.skiff.LABEL
    if g.mode=="counter" and g.taste.active:return g.crowd.ALIASES[g.taste.watching.name]+"的第一口"
    if g.mode=="study":return g.study.FONT_LABEL
    if g.mode=="photo" and g.moments.finder.active:return g.moments.finder.caption()
    if g.mode=="companion" and g.pal.blink_time>.19:return "眨眼的秘密"
    if g.mode=="companion" or g.mode=="act":return "两只小花猫" if g.book.flour_dab==2 else "我和麦粒"
    if g.mode=="fountain":return "小蜜号" if g.fizz.pollen.active else "海风汽水"
    if g.mode=="lantern":return "一百扇窗" if g.lantern.flight.active else "顾先生的小戏箱"
    if g.mode=="film" and g.film.palms.active:return "开张邮戳"
    if g.mode=="petals":return "帽檐上的花" if g.blooms.self_pin else "给妈妈的花"
    if g.mode=="film" and g.film.animation=="pocket":return "去年那朵"
    if g.mode=="post":
        if g.homing.phase=="wall":return "南风邮局"
        if g.homing.phase in ["fly","launch","dive"]:return "白糖捎来的风"
        return "收件人，阿浦"
    if g.mode=="isle":return "柠檬屿"
    if g.mode=="sail":return "海里的燕子" if g.voyage.shoal.framing() else "和妈妈出海"
    if g.mode=="tram":return "乘风车"
    if g.mode=="kite":return "和阿珠的飞鱼风筝"
    if g.mode=="shade":return "沙滩上的搬家日"
    if g.mode=="cycle" and g.milk.parcels.cat.watching:return "第一百袋的纸猫"
    if g.mode=="supper" and g.supper.picture.close and g.supper.picture.placed:return "把海往旁边挪一点"
    if g.mode=="supper" and g.supper.picture.active:return "头班车的五位乘客"
    if g.mode=="supper" and g.supper.coach.active:return "陶叔的头班车"
    if g.mode=="cycle":return "麦粒也来兜风" if g.milk.carrying else "早安，晴岚镇"
    if g.mode=="supper":return "风铃号的试吃班车"
    if g.mode=="patio":return "长桌上的午饭"
    if g.mode=="tea":return "和妈妈喝茶"
    if g.mode=="sit":return "树下的长椅"
    if g.mode=="party":return "收店以后"
    if g.mode=="trunk":return "妈妈的海员箱"
    if g.loft.active:return "面包房阁楼"
    if g.hero.glide>.1:return "顺风飞"
    if g.mode in ["field","photo"]:
        for j in g.town.line.anchor.size():
            if g.town.line.anchor[j].distance_to(g.hero.body.position)<2.13:
                return g.town.line.STOPS[j]+"站"
        var round_=g.flower_round
        if round_.age>.453 and round_.age<3.434 and round_.rack.is_visible_in_tree():
            if g.lens.cam.is_position_in_frustum(g.crowd.eye("su")):return "阿穗吹来的风"
        if round_.field.brim.visible:return "帽檐上的小伞"
        if round_.field.plant:return "给春天留个位置"
    var p=g.hero.body.position
    if p.z>27.:return "海港"
    if p.z>16.:return "海风坡"
    if p.z< -17.:return "山坡上"
    if p.x< -15.:return "老磨坊"
    if p.x< -9. and p.z< -4.:return "杏林"
    if p.x>14.:return "东岭"
    if p.distance_to(g.land.at(-4.,.79))<7.21:return "风铃面包房"
    return "晴岚镇"

func offer(image):
    load_photos()
    if not image or image.is_empty():return
    var side=maxi(image.get_width(),image.get_height())
    var copy=image.duplicate()
    copy.convert(Image.FORMAT_RGB8)
    if side>1600:
        var k=1600./side
        copy.resize(maxi(1,roundi(copy.get_width()*k)),maxi(1,roundi(copy.get_height()*k)),Image.INTERPOLATE_LANCZOS)
    pending={"day":g.book.day,"place":where(),"image":copy}
    pending_texture=paper_texture(copy)
    if records.has(null):selection=records.find(null)
    latest_error=""
    g.panel("printing")

func mount():
    if not pending or g.modal!="printing":return
    if not store_file(selection,pending):
        latest_error="这次没能挂上，原来的照片还在。"
        return
    records[selection]=pending
    copies[selection]=pending_texture
    sync_photo(selection)
    if g.mode=="study":g.study.recent=true
    g.panel("")
    g.hands.hidden=false
    g.sound.play("letter",-5.,1.27)
    var result="夹进床头第 %d 只相框啦！"%(selection+1)
    if g.trips.live>=0:result+="　只在这趟试乘中展出。"
    elif OS.has_feature("web") and not OS.is_userfs_persistent():result+="　浏览器关闭后可能丢失。"
    g.tell(result,3.61)

func forget_pending():
    pending=null
    pending_texture=null
    latest_error=""

func begin():
    room.still=.0
    close=false
    g.state("album")
    g.sound.play("letter",-6.,1.186)
    look(.813)

func look(duration=.487):
    var aspect=g.get_viewport().get_visible_rect().size.aspect()
    var centre=PLACES[selection] if close else -3.27
    var distance=(.562 if close else 1.611)*maxf(.911,1.82/aspect)
    var target=Vector3(centre,2.036,-2.389)
    var cam=target+Vector3(.016 if close else .057,.027 if close else .154,distance)
    room.pose(cam,target,37.883 if close else 42.786,.0 if g.prefs.reduced else duration)

func choose(i):
    selection=posmod(i,LENGTH)
    g.sound.play("pat",-9.,1.074+.12*selection)
    if g.mode=="album" and close:look()

func magnify():
    if g.mode!="album":return
    close=not close
    look()
    g.sound.play("letter",-8.,1.061 if close else .88)

func touch(where):
    if g.hands.hidden:
        g.hands.hidden=false
        return
    if close:
        magnify()
        return
    var nearest=INF
    var best=selection
    var cam=g.lens.cam
    for i in LENGTH:
        var gap=cam.unproject_position(frames[i].global_position).distance_to(where)
        if gap<nearest:
            nearest=gap
            best=i
    choose(best)
    magnify()

func copy_photo():
    if records[selection]:
        g.save_image(records[selection].image,"Wheat-"+str(selection+1))
    else:
        g.tell(DEFAULT_NOTE,3.289)

func key(code):
    match code:
        KEY_LEFT,KEY_A:choose(selection-1)
        KEY_RIGHT,KEY_D:choose(selection+1)
        KEY_1,KEY_2,KEY_3:choose(code-KEY_1)
        KEY_KP_1,KEY_KP_2,KEY_KP_3:choose(code-KEY_KP_1)
        KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:
            if g.modal=="printing":mount()
            else:magnify()
        KEY_H:
            if g.mode=="album":g.hands.hidden=not g.hands.hidden
        KEY_P:
            if g.mode=="album":copy_photo()
