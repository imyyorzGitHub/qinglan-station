extends RefCounted
## Move one day's ledger from a browser to another device. Always show
## what is about to be adopted. Export never overwrites an existing PNG,
## and import saves the displaced playthrough first.
const Book=preload("res://systems/bakery.gd")
const Codec=preload("res://systems/ticket_png.gd")
const Paper=preload("res://ui/return_ticket.gd")
const PANEL="passage"
var g
var printer
var bridge
var picker
var selecting=false
var pending={}
var before={}
var previous={}
var recall=false
var invitation=-1
var error=false
var text=""
var index=0
var elapsed=.0
var ink=.0
var notice=.0
var web=false
var active=false
var drop_root=""
var file=""
var stamp=-1.
var counter=0
var photo=preload("res://systems/ticket_photo.gd").new()
var issuing=false
var leaf=preload("res://systems/ticket_turn.gd").new()

func setup(game):
    g=game
    web=OS.has_feature("web")
    if web:bridge=JavaScriptBridge.get_interface("WindbellTickets")
    else:g.get_window().files_dropped.connect(dropped)
func detach():
    if bridge!=null:bridge.allow(false)
    if g!=null and is_instance_valid(g) and g.get_window()!=null and g.get_window().files_dropped.is_connected(dropped):
        g.get_window().files_dropped.disconnect(dropped)
func standby():
    return g.mode=="title" and g.modal in ["",PANEL] and g.loaded
func spare():
    return g.slot+".previous-ticket"
func last_record():
    var local=Book.read_data(spare())
    if bridge!=null:local=Book.newest(local,bridge.backup())
    return local if local.get("introduced",false) else {}
func slot():
    return before if pending.is_empty() else pending
func open():
    if active or (g.mode!="title" and g.modal not in ["pause","printing"]):return
    if g.mode!="title" and g.saving_disabled:return
    if g.modal=="printing" and not g.prints.pending:return
    if g.mode!="title" and not g.book.introduced:
        g.tell("等小满拿到海盐包，就能把旅程带走了。")
        return
    if g.mode!="title":g.save_game(false)
    photo.clear()
    if g.mode!="title":photo.motif=Paper.Letter.context(g)
    if g.modal=="printing":photo.use_print(g)
    active=true
    selecting=false
    before=g.saved.duplicate(true)
    previous=last_record() if g.mode=="title" else {}
    pending={}
    recall=false
    file=""
    stamp=-1.
    g.panel(PANEL)
    g.hands.tab=""
    g.hands.hovering=""
    if bridge!=null:bridge.allow(g.mode=="title")
    if not is_instance_valid(printer):
        printer=Paper.new()
        printer.build(g)
    index=0 if before.is_empty() else (before.day-1)%3
    reprint()
func close():
    counter+=1
    issuing=false
    photo.clear()
    leaf.clear()
    if bridge!=null:bridge.allow(false)
    selecting=false
    active=false
    pending={}
    previous={}
    before={}
    if is_instance_valid(picker):picker.queue_free()
    picker=null
    if is_instance_valid(printer):
        printer.board.queue_free()
        printer=null
func back():
    if selecting:return
    if pending.is_empty():g.panel(g.parent_menu)
    else:
        pending={}
        photo.received=false
        photo.motif=-1
        recall=false
        g.hands.tab=""
        g.sound.play("letter",-3.8,.89)
        reprint()
func message(s,bad=false):
    notice=6.31 if not bad else 8.63
    error=bad
    text=s
func reprint():
    leaf.clear()
    counter+=1
    issuing=false
    ink=.0
    elapsed=.0
    text=""
    error=false
    stamp=-1.
    invitation=-1 if not pending or recall else g.trips.match_visit(pending)
    printer.print_face(slot(),index,invitation,photo)
func flip(by):
    if pending:return
    photo.turn_over()
    index=posmod(index+by,3)
    g.sound.play("letter",-5.,1.124 if by>0 else .941)
    reprint()
func printable():
    return not before.is_empty() and pending.is_empty()
func tick(dt):
    if not active:return
    leaf.tick(self,dt)
    elapsed+=dt
    ink=move_toward(ink,1.,dt*3.16)
    notice=maxf(.0,notice-dt)
    if notice<=.0:text=""
    if stamp>=.0:stamp+=dt
    if bridge==null or not standby():return
    var result=bridge.take()
    if result==null:return
    if result is JavaScriptObject and JavaScriptBridge.is_js_buffer(result):
        var extra={}
        var data=Codec.read_ticket(JavaScriptBridge.js_buffer_to_packed_byte_array(result),extra)
        check(data,false,extra)
    elif result is String and result!="":message(result,true)

func request():
    if not standby() or selecting or not pending.is_empty():return
    if web:
        if bridge==null or bridge.pick()!=true:message("没能打开选票窗口。可以把 PNG 原图拖到这里。",true)
        return
    selecting=true
    picker=FileDialog.new()
    picker.name="OpenTicket"
    picker.access=FileDialog.ACCESS_FILESYSTEM
    picker.file_mode=FileDialog.FILE_MODE_OPEN_FILE
    picker.use_native_dialog=true
    picker.title="选择晴岚小站的回程票"
    picker.filters=PackedStringArray(["*.png,*.PNG ; 晴岚回程票"])
    var dir=destination()
    if DirAccess.dir_exists_absolute(dir):picker.current_dir=dir
    picker.file_selected.connect(chosen)
    picker.canceled.connect(stop_selecting)
    g.add_child(picker)
    picker.popup_centered_ratio(.789)
func stop_selecting():
    if is_instance_valid(picker):picker.queue_free()
    picker=null
    selecting=false
    g.hands.reset_press()
func chosen(path):
    stop_selecting()
    if standby() and g.modal==PANEL:read_file(path)
func read_file(path):
    var extra={}
    var data=Codec.read_local(path,extra)
    check(data,false,extra)
func dropped(paths):
    if not standby() or selecting or paths.size()!=1 or not pending.is_empty():return
    if not active:open()
    read_file(paths[0])
func check(candidate,from_desk=false,extra={}):
    if not standby() or not active or not pending.is_empty():return
    if candidate.is_empty() or not candidate.get("introduced",false):
        g.sound.play("thud",-10.23,.926)
        message("没读到完整进度。请选择游戏导出的 PNG 原图，截图和压缩图不能当票用。",true)
        return
    pending=candidate.duplicate(true)
    recall=from_desk
    index=extra.get("view",(pending.day-1)%3)
    photo.received=not from_desk and extra.get("photo",false)==true
    photo.motif=extra.get("motif",-1) if photo.received else -1
    g.hands.reset_press()
    reprint()
    g.sound.play("switch",-1.92,1.114)
func store(data,backup:bool):
    var b=Book.new()
    if not b.restore(data):return false
    var ok=b.save(spare() if backup else g.slot)
    if web and not OS.is_userfs_persistent():ok=false
    if backup and bridge!=null:ok=bridge.keep(JSON.stringify(data))==true or ok
    if not backup and g.browser_saves!=null:ok=g.browser_saves.write(JSON.stringify(data))==true or ok
    return ok
func visit():
    if not standby() or not active or not pending or elapsed<.274 or invitation<0:return
    g.trips.begin(invitation)
func can_borrow():
    return active and not selecting and standby() and g.modal==PANEL and pending and not recall and invitation<0
func borrow():
    if not can_borrow() or elapsed<.274:return
    if not g.trips.borrow(pending):message("没能试乘。请检查原图。",true)
func adopt():
    if pending.is_empty() or not standby() or not active or elapsed<.274:return
    if not before.is_empty():
        var kept=before.duplicate(true)
        kept.sequence=maxi(previous.get("sequence",0),kept.sequence)+1
        if not store(kept,true):
            message("存不下备份，原来的旅程没有改动。请检查存储空间。",true)
            return
    var next=pending.duplicate(true)
    # Sequence numbers belong to the destination, not the traveller.
    # An old ticket may intentionally replace today's game.
    next.sequence=g.latest_write+1
    if not store(next,false):
        message("进度没有存好。请检查存储空间后重试。",true)
        return
    g.saved=next
    g.latest_write=next.sequence
    g.saved_error=false
    g.panel("")
    g.sound.play("paid",-.7,1.126)
    g.play(true)

func destination():
    if drop_root!="":return drop_root
    var folder=OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
    if folder=="" or not DirAccess.dir_exists_absolute(folder):
        folder=OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
    if folder=="" or not DirAccess.dir_exists_absolute(folder):return OS.get_user_data_dir()
    return folder
func save_as(b:PackedByteArray):
    var clock=Time.get_datetime_string_from_system(false,true).replace(":","-").replace(" ","_")
    var stem="晴岚回程票-第%d天-%s"%[before.day,clock]
    if web:
        file=stem+".png"
        JavaScriptBridge.download_buffer(b,file,"image/png")
        return true
    var path=destination()
    for n in 128:
        var basename=stem+("-%d"%n if n else "")+".png"
        var output=path.path_join(basename)
        if FileAccess.file_exists(output) or DirAccess.dir_exists_absolute(output):continue
        var f=FileAccess.open(output,FileAccess.WRITE)
        if not f:return false
        f.store_buffer(b)
        f.flush()
        var ok=f.get_error()==OK
        f.close()
        if ok and not Codec.read_local(output).is_empty():
            file=output
            return true
        return false
    return false
func print_now():
    if not active or not printable() or stamp>=.0 and stamp<1.1:return
    if DisplayServer.get_name()=="headless":return
    if issuing or photo.winding:return
    var version=counter
    if not printer.drawn or elapsed<.083:
        issuing=true
        await RenderingServer.frame_post_draw
        if not active or version!=counter:return
        issuing=false
        if not printer.drawn:return
    if not active or version!=counter or not printable():return
    var sheet=printer.board.get_texture().get_image()
    if sheet==null or sheet.is_empty():
        message("墨水还没干，再按一次试试。",true)
        return
    var issued=Codec.issue(sheet.save_png_to_buffer(),before,index,photo.showing,photo.motif)
    if issued.is_empty() or Codec.read_ticket(issued).is_empty():
        message("没能核对票面。请保留本机的进度。",true)
        return
    if not save_as(issued):
        message("没能写入文件。请检查下载文件夹和可用空间。",true)
        return
    g.sound.play("paid",-2.56,1.17)
    stamp=.0
    message("已请求下载「"+file+"」" if web else "已存到 "+file)
func action(what):
    if not active or selecting or g.modal!=PANEL:return
    match what:
        "left":flip(-1)
        "right":flip(1)
        "issue":print_now()
        "shot":photo.choose(self)
        "over":leaf.open(self)
        "load":request()
        "recall":check(previous,true)
        "borrow":borrow()
        "adopt":adopt()
        "visit":visit()
        "cancel":back()
func key(code):
    if selecting:return
    match code:
        KEY_J:back()
        KEY_A,KEY_LEFT:flip(-1)
        KEY_D,KEY_RIGHT:flip(1)
        KEY_W,KEY_UP:g.hands.advance_tab(-1)
        KEY_S,KEY_DOWN:g.hands.advance_tab(1)
        KEY_P:print_now()
        KEY_C:photo.choose(self)
        KEY_V:borrow()
        KEY_O:
            if can_borrow():borrow()
            elif pending and invitation>=0:adopt()
            else:request()
        KEY_R:
            if photo.possible(self):leaf.open(self)
            else:check(previous,true)
        KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:
            if pending and invitation>=0:visit()
            elif not pending.is_empty():adopt()
            elif printable():print_now()
            else:request()
