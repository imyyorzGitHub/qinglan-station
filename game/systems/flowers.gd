extends RefCounted
## A free detour. No sale, delivery, or calendar flag depends on the player
## finishing it. Only the flower sealed in the paper goes into the save.
const Posy=preload("res://systems/posy.gd")
const Table=preload("res://actors/floral_table.gd")
const Pin=preload("res://actors/corsage.gd")
var g
var b
var player
var mom
var art=Table.new()
var q=Posy.new()
var studs=[null,null]
var making=false
var phase=""
var age=.0
var visit=.0
var block=.0
var first=false
var old=[]
var self_pin=false
var pointer=-1
var pressing=""
var moved=false
var kind=-1
var shelf=0
var location=Vector2.INF
var cursor=-1
var active_spool=-1
var grabbing=-1
var shown=.0
var still=.0
var cue=""
var cue_time=.0
var step_time=.0
var nudge=false
var entry=.0
var presenting=false
var delivered=false
func setup(game):
    g=game
    b=g.book
    player=g.hero.body
    mom=g.crowd.where("lan")
    art.setup(g,q)
func reset():
    if making:art.close()
    making=false
    presenting=false
    delivered=false
    phase=""
    restore()
func restore():
    for i in 2:
        var recipe=b.bouquet if i==0 else b.posy
        if not recipe:
            if studs[i]:studs[i].root.hide()
            continue
        var who=mom if i==0 else player
        if not studs[i]:studs[i]=Pin.new().make(g.town.kit,who,false)
        studs[i].fit(recipe)
    wear()
static func lapel(actor):
    return actor.bone("Chest")*Transform3D(Basis(Vector3.UP,.39)*Basis(Vector3.RIGHT,1.24)*Basis(Vector3.UP,-.178),Vector3(.086,.018,.101))
func wear():
    if b.bouquet and studs[0] and not presenting:
        var pin=studs[0].root
        pin.visible=(b.home or delivered) and mom.get_child(0).visible
        if pin.visible:pin.transform=lapel(mom).scaled_local(Vector3.ONE*.519)
    if b.posy and studs[1]:
        var flower=studs[1].root
        var tilt=Basis(Vector3.UP,1.047)*Basis(Vector3.RIGHT,.998)*Basis(Vector3.UP,.456)
        var at=Vector3(.16,.064,.115)
        if player.outfit=="apron":
            at=Vector3(.172,.026,.177)
            tilt=Basis(Vector3.UP,.836)*Basis(Vector3.RIGHT,1.852)*Basis(Vector3.UP,.246)
        if player.outfit=="sailor":
            at=Vector3(.158,.022,.16)
            tilt=Basis(Vector3.UP,.791)*Basis(Vector3.RIGHT,1.797)*Basis(Vector3.UP,.196)
        flower.transform=player.bone("Hat")*Transform3D(tilt.scaled(Vector3.ONE*.527),at)
        flower.visible=player.wardrobe[player.outfit].visible
func offered():
    return b.delivered and b.delivery.is_empty() and b.promenade!=1 and b.outdoor.is_empty()
func guide():
    if g.modal=="map":g.panel("")
    if g.mode!="field":return
    if not offered():
        g.tell("先把面包送给陶叔吧。" if not b.delivered else "忙完手上的事再来花铺吧。")
        return
    g.quest.seek("petals",true)
func message(text,span=2.811):
    cue=text
    cue_time=span
func begin():
    if g.mode!="field" or not offered():return
    g.state("petals")
    g.hero.hold_still(.138)
    g.hero.focus=art.table.global_position
    player.target=art.table.global_position
    player.pose("listen",1.01)
    g.pets.waiting=true
    g.banner_time=.0
    g.gain_time=.0
    g.toast_time=.0
    g.lens.aligning=false
    first=g.flag("waxflowers")
    shelf=0
    self_pin=b.home and not b.bouquet.is_empty()
    making=true
    visit=.0
    entry=2.856 if first else .376
    if g.prefs.reduced:entry=.037
    clear_touch()
    reset_desk()
    if entry>.477:
        g.lens.staging(art.inside(-1.883,.861,2.392),art.inside(.0,.386,.312),39.1,.0)
        g.fade=.513
    else:art.view(.0)
    g.save_game(false)
func skip_entry():
    if visit>=entry:return
    visit=entry
    block=.076
    player.hide()
    g.fade=.354
    art.view(.0)
    g.sound.play("drawer",-3.,1.249)
func reset_desk():
    old=(b.posy if self_pin else b.bouquet).duplicate(true)
    q.setup(old)
    cursor=-1
    active_spool=-1
    age=.0
    still=.0
    cue_time=.0
    step_time=.0
    nudge=false
    phase="arrange"
    if not art.active:art.open()
    else:
        art.clean()
        art.refresh()
    if visit<entry:
        block=entry+(.61 if not g.prefs.reduced else .146)
    else:block=.0
func switch():
    if not b.home or phase!="arrange":return
    if old!=q.arrangement():
        message("先把这一束系好，或放回盘里吧。")
        return
    self_pin=not self_pin
    g.sound.play("notepaper",-2.,1.079)
    reset_desk()
func on_desk():
    return making and phase=="arrange" and block<=.0
func clear_touch():
    if art.active and pressing=="drag":art.release()
    pointer=-1
    pressing=""
    moved=false
    grabbing=-1
    kind=-1
func undo(reverse=false):
    art.land_bloom()
    if q.undo(reverse):
        art.refresh()
        g.sound.play("tuck",-4.,1.317)
        return true
    return false
func drop(j,p=Vector2.INF,index=-1,manual=false):
    if j<0 or j>=6:return
    var origin=art.piece(j)
    if manual and art.ghost>=0:origin=art.drawer[j].position
    art.land_bloom()
    if q.set_head(j,p,index):
        art.refresh()
        g.sound.play("notepaper",-5.,.949+.024*j)
        if not manual:art.move_to(q.active,origin)
        else:g.sound.play("tuck",-4.,1.161,.143)
        cue_time=.0
        still=.0
    elif index<0:
        message("五枝刚好。把不想要的花拖回小碟子吧。")
    shelf=j
    shown=1.1
func remove(i):
    art.land_bloom()
    if not q.remove(i):return
    g.sound.play("tuck",-2.,.987)
    art.refresh()
func ribbon(n):
    if not on_desk():return
    art.land_bloom()
    if q.ribbon(n):
        g.sound.play("fold",-5.,1.022+.042*q.colour)
        art.refresh()
    shown=1.516
func rotate(n=1):
    if not on_desk() or pointer>=0:return
    art.land_bloom()
    if q.rotate(n):
        g.sound.play("tuck",-8.,1.518)
        art.refresh()
        shown=1.09
func tie():
    if not q.flowers:
        message("挑一朵喜欢的，放在绿垫子上。")
        return
    art.land_bloom()
    clear_touch()
    art.bow_pose()
    phase="tying"
    age=.0
    cue_time=.0
    cursor=-1
    active_spool=-1
    g.sound.play("spread",-1.,.914)
    if g.prefs.reduced:reveal()
func reveal():
    phase="keep"
    age=.0
    art.reveal(age)
    g.sound.play("tinkle",-2.,.843)
    if g.prefs.reduced:g.fade=.513
func seal_pin():
    var recipe=q.arrangement()
    if not Posy.valid(recipe):return
    if self_pin:b.posy=recipe
    else:b.bouquet=recipe
    restore()
    leave(true)
func leave(commit=false):
    clear_touch()
    art.close()
    making=false
    phase=""
    player.show()
    player.target=Vector3.ZERO
    g.pets.waiting=false
    g.hero.focus=Vector3.ZERO
    g.quest.cool=.414
    g.field(-.681,.0)
    g.lens.snap_angle(-.721,.258,3.349)
    g.fade=.749
    if commit:
        g.save_game(true)
        if self_pin:player.pose("laugh",1.86)
        elif not b.home:player.pose("cheer",1.63)
        g.sound.play("letter",-2.,1.061)
        if not q.flowers:g.tell("胸花收进盒里了。",2.366)
        elif self_pin:g.tell("小满把花别在了帽檐上。",2.837)
        elif not b.home:g.tell("给船长的花   ·   好好放在口袋里，等她回来。",3.817)
        else:g.tell("下一次见面，看看妈妈的衣领。",3.217)
    g.quest.focus_targets()
func back():
    if pointer>=0:
        clear_touch()
        return
    match phase:
        "arrange":
            art.land_bloom()
            if q.arrangement()==old:leave()
            else:
                phase="leave"
                age=.0
        "leave","keep","tying":
            phase="arrange"
            age=.0
            art.clean()
            art.view(.0 if g.prefs.reduced else .337)
            g.sound.play("tuck",-4.,1.113)
func act(cmd):
    if pointer>=0:return
    if phase=="leave":
        if cmd=="out":leave()
        elif cmd=="tie":
            if q.flowers:tie()
            else:seal_pin()
        else:back()
        return
    if phase=="keep":
        if cmd=="tie":seal_pin()
        elif cmd=="again":back()
        elif cmd=="memory":g.picture(true)
        return
    if phase=="tying":
        if cmd=="tie":reveal()
        return
    if not on_desk():return
    match cmd:
        "who":switch()
        "undo":undo()
        "redo":undo(true)
        "remove":remove(q.active)
        "spin":rotate()
        "colour":ribbon(q.colour+1)
        "new":
            art.land_bloom()
            if q.reset():
                g.sound.play("drawer",-4.,1.21)
                art.refresh()
        "tie":
            if not q.flowers and old:seal_pin()
            else:tie()
func press(code,n=-1,shift=false):
    var confirm=code in [KEY_ENTER,KEY_KP_ENTER,KEY_E]
    if visit<entry and (confirm or code==KEY_SPACE or n>=0):
        skip_entry()
        return
    if code==KEY_Q:
        g.picture(true)
        return
    if code==KEY_P:
        g.picture()
        return
    if code==KEY_H:
        g.hands.hidden=not g.hands.hidden
        return
    if phase=="leave":
        if code==KEY_X:leave()
        elif confirm:act("tie")
        elif code==KEY_C:back()
        return
    if phase=="keep" or phase=="tying":
        if code==KEY_R:back()
        elif confirm or code==KEY_SPACE:act("tie")
        return
    if not on_desk() or pointer>=0:return
    if n in [0,1,2,3,4,5]:drop(n)
    elif code==KEY_F or code==KEY_SPACE:act("tie")
    elif code==KEY_C:act("colour")
    elif code==KEY_X:switch()
    elif code==KEY_Z or code==KEY_BACKSPACE:undo(shift)
    elif code==KEY_Y:undo(true)
    elif code==KEY_DELETE:remove(q.active)
    elif code==KEY_R:rotate(-1 if shift else 1)
    elif code==KEY_TAB and q.flowers:
        q.active=posmod(q.active+(-1 if shift else 1),q.flowers.size())
        shown=1.817
    elif confirm:drop(shelf)
func pad(key):
    if key==JOY_BUTTON_B:back()
    elif key==JOY_BUTTON_A:press(KEY_E)
    elif key==JOY_BUTTON_Y:press(KEY_SPACE)
    elif key==JOY_BUTTON_X:press(KEY_X if phase=="leave" else KEY_C)
    elif key==JOY_BUTTON_BACK:press(KEY_Q)
    elif key==JOY_BUTTON_LEFT_STICK:act("who")
    elif key==JOY_BUTTON_RIGHT_STICK:press(KEY_TAB)
    elif phase=="arrange" and on_desk():
        if key==JOY_BUTTON_LEFT_SHOULDER:undo()
        elif key==JOY_BUTTON_RIGHT_SHOULDER:rotate()
        elif key in [JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_UP]:
            shelf=posmod(shelf+1,6) if key==JOY_BUTTON_DPAD_DOWN else posmod(shelf-1,6) if key==JOY_BUTTON_DPAD_UP else posmod(shelf+3,6)
            shown=2.33
            g.sound.play("tuck",-6.,1.18)
func hover(p):
    if not on_desk() or pointer>=0:return
    cursor=art.flower_at(p)
    active_spool=art.spool_at(p)
    if cursor>=0:shelf=cursor
func down(i,p):
    if visit<entry:
        skip_entry()
        return true
    if not on_desk() or pointer>=0:return true
    art.land_bloom()
    hover(p)
    pointer=i
    location=p
    moved=false
    grabbing=art.stem_at(p)
    if active_spool>=0:pressing="spool"
    elif cursor>=0:
        kind=cursor
        pressing="pick"
        shelf=cursor
        g.sound.play("notepaper",-6.,1.171)
    elif grabbing>=0:
        kind=q.flowers[grabbing][0]
        q.active=grabbing
        pressing="pick"
    elif art.hit_pin(p) and not q.flowers.is_empty():pressing="pin"
    else:pressing="bare"
    return true
func drag(i,p):
    if i!=pointer or pressing not in ["pick","drag"]:return
    if not moved:
        moved=true
        pressing="drag"
        cursor=-1
        var n=art.piece(kind) if grabbing<0 else art.board.heads[grabbing].position+art.REST
        art.direct(kind,n,grabbing)
        g.sound.play("tuck",-3.,1.223)
    var u=art.cast(p,.107)
    u.x=clampf(u.x,-.541,.541)
    u.z=clampf(u.z,-.26,.27)
    art.touch=u
    location=p
func up(i,p,cancel):
    if i!=pointer:return
    if not cancel:
        match pressing:
            "spool":ribbon(active_spool)
            "pin":tie()
            "drag":
                var v=art.work(p)
                if absf(v.x)<.226 and v.y>-.159 and v.y<.326:
                    if grabbing<0 and q.flowers.size()==Posy.MAXIMUM:
                        var over=art.stem_at(p)
                        if over>=0:grabbing=over
                    drop(kind,v,grabbing,true)
                elif grabbing>=0 and absf(v.x)>.26:
                    remove(grabbing)
            "pick":
                if grabbing<0:drop(kind)
                else:
                    shown=1.3
                    g.sound.play("fold",-5.,.99)
            "bare":
                if absf(art.work(p).x)<.207 and q.active>=0:
                    drop(q.flowers[q.active][0],art.work(p),q.active,true)
    clear_touch()
    hover(p)
func tick(dt):
    if not making:return
    age+=dt
    visit+=dt
    cue_time=maxf(.0,cue_time-dt)
    shown=maxf(.0,shown-dt)
    block=maxf(.0,block-dt)
    still+=dt
    if visit<entry:
        player.tick(dt,.0)
        return
    if visit-dt<entry:
        player.hide()
        g.fade=.388 if not g.prefs.reduced else .661
        art.view(.0)
        g.sound.play("drawer",-3.,1.249)
    if phase=="tying":
        var t=age
        if t>=.96 and t-dt<.96:g.sound.play("tuck",-3.,1.231)
        if t>=1.621 and t-dt<1.621:g.sound.play("fold",-1.,1.147)
        art.tying(t)
        if t>=art.Hands.FULL:reveal()
    elif phase=="keep":art.reveal(age)
    elif phase=="arrange":
        var held=g.hands.movement() if pointer<0 else Vector2.ZERO
        step_time=maxf(.0,step_time-dt)
        if held.length_squared()>.034 and q.active>=0 and on_desk():
            if step_time<=.0:
                art.land_bloom()
                if q.nudge(Vector2(held.x,-held.y)*.0067,not nudge):
                    nudge=true
                    art.refresh()
                shown=.967
                step_time=.051
        else:nudge=false
        art.focus(shelf if g.hands.pad else cursor,active_spool,dt)
        art.arranging(dt)
        if q.flowers and not art.palms.silk[0].visible:
            for strip in art.palms.silk:strip.show()
