extends RefCounted
## A single input vocabulary for mouse, keyboard, gamepad and fingers.
## Pointer positions stay in viewport coordinates, including letterboxing.
var g
var quest
var yard
var hero
var lens
var ui
var book
var sound
var keys={}
var stick=Vector2.ZERO
var base=Vector2.ZERO
var moving_id=-1
var fan_id=-1
var jump_id=-1
var contact={}
var hovering=""
var active=""
var pointer=Vector2(-100.,-100.)
var pad=false
var joy=-1
var controller=preload("res://systems/joypad.gd").new()
var pad_confirm=false
var pad_sprint=false
var pad_jump=false
var pad_retouch=.0
var tab=""
var camera_id=-1
var hidden=false
var grab_key=""
var sprint_touch=false
func setup(parent):
    g=parent
    quest=g.quest
    yard=g.yard
    hero=g.hero
    lens=g.lens
    ui=g.ui
    book=g.book
    sound=g.sound
    controller.setup(g)
func photograph():
    # A fingertip holding the parasol or a direction may stay down.
    # Discard only taps on buttons that have just changed meaning.
    for i in contact.keys():
        if i==jump_id or i==moving_id:contact[i][2]=true
        else:contact.erase(i)
    camera_id=-1
    tab=""
    hovering=""
    active=""

func reset_press():
    g.craft.stop()
    g.galley.mould.clear_touch()
    g.galley.handmade.clear_touch()
    g.chime.cancel_motion()
    quest.dial.clear(quest)
    g.film.porch.drop()
    g.film.palms.drop()
    g.film.keepsake.book.cancel()
    g.fairs.reset_touch()
    g.tea.clear_touch()
    g.cove.clear_touch()
    g.seal.clear_touch()
    g.blooms.clear_touch()
    g.lantern.reset_input()
    g.fizz.reset_input()
    g.homing.reset_input()
    g.salon.reset_input()
    g.study.reset_input()
    g.supper.reset_input()
    g.provisions.clear_touch()
    g.glaze.clear_touch()
    g.pocket.stop_drag()
    g.taste.clear_touch()
    g.skiff.clear_touch()
    g.dress.spin_id=-1
    g.galley.sash.release()
    g.courier.clear_touch()
    g.pal.release()
    g.loft.rail.drag_slot=-1
    moving_id=-1
    fan_id=-1
    jump_id=-1
    camera_id=-1
    stick=Vector2.ZERO
    contact.clear()
    active=""
    tab=""
    hovering=""
    hidden=false
    sprint_touch=false
func clear():
    controller.reset()
    reset_press()
    keys.clear()
    pad_confirm=false
    pad_sprint=false
    pad_jump=false
func key(code):
    return keys.has(code)
func fanning():
    return key(KEY_SPACE) or key(KEY_E) or key(KEY_ENTER) or fan_id!=-1 or pad_confirm or pad_jump
func mode_follows():
    if g.mode=="lantern":return g.modal=="" and g.lantern.flight.active
    return g.modal=="" and g.mode in ["field","sit","photo","garden","tram","tea","patio","companion","sail","isle","cycle","parlour","stroll"]
func mouse_look(v):
    if not mode_follows(): return
    lens.can_drift=false
    var angle=Vector2(v.x*.0053,v.y*.0041*(-1. if g.prefs.invert else 1.))*g.prefs.speed
    if g.mode=="stroll":g.homeward.adjust()
    if g.mode=="cycle":g.milk.lens_wait=2.467
    if g.mode=="lantern":g.lantern.flight.lens.adjust(angle)
    elif g.mode=="sail":g.voyage.lens.adjust(angle)
    elif g.mode=="photo" and g.moments.finder.active:g.moments.finder.adjust(angle)
    elif g.mode=="tram": g.tram.adjust(angle)
    elif g.mode=="tea": g.tea.adjust(angle)
    elif g.mode=="parlour":g.salon.adjust(angle)
    elif g.mode=="patio":g.patio.adjust(angle)
    else: lens.drift(angle.x,angle.y)
func resize_view(distance):
    if g.mode=="stroll":g.homeward.adjust()
    if g.mode=="cycle":g.milk.lens_wait=2.467
    if g.mode=="lantern":g.lantern.flight.lens.zoom(distance)
    elif g.mode=="sail":g.voyage.lens.zoom(distance)
    elif g.mode=="photo" and g.moments.finder.active:g.moments.finder.magnify(distance)
    elif g.mode=="tram": g.tram.enlarge(distance)
    elif g.mode=="tea": g.tea.zoom(distance)
    elif g.mode=="parlour":g.salon.magnify(distance)
    elif g.mode=="patio":g.patio.magnify(distance)
    else: lens.zoom(distance)
func looking():
    return camera_id!=-1 or key(KEY_I) or key(KEY_K) or key(KEY_J) or key(KEY_L) or (joy>=0 and axis(JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y).length_squared()>.001)
func camera_controls(dt):
    var r=Vector2(float(key(KEY_L))-float(key(KEY_J)),float(key(KEY_K))-float(key(KEY_I)))
    if joy>=0: r+=axis(JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)
    if r.length_squared()>.001:
        mouse_look(Vector2(r.x*489,r.y*417)*dt)
    if g.mode=="photo" and joy>=0:
        var lever=axis(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y).y
        var shot=g.moments.finder.flight
        if shot.active and absf(lever)<.03:shot.lever=true
        if absf(lever)>.025 and (not shot.active or shot.lever):resize_view(lever*dt*3.4)
    if key(KEY_MINUS): resize_view(3.8*dt)
    if key(KEY_EQUAL): resize_view(-3.8*dt)
func axis(x,y):
    if joy<0: return Vector2.ZERO
    var v=Vector2(Input.get_joy_axis(joy,x),Input.get_joy_axis(joy,y))
    return controller.stick(v,g.prefs.deadzone)
func movement():
    var v=Vector2(float(key(KEY_D) or key(KEY_RIGHT))-float(key(KEY_A) or key(KEY_LEFT)),float(key(KEY_S) or key(KEY_DOWN))-float(key(KEY_W) or key(KEY_UP)))
    if joy>=0: v+=axis(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)
    return (v+stick).limit_length()
func motion(dt):
    camera_controls(g.moments.finder.dt_camera if g.mode=="photo" else dt)
    var v=movement()
    var real_run=key(KEY_SHIFT) or pad_sprint or sprint_touch
    var run=not real_run if g.prefs.running else real_run
    if v.length_squared()>.019:
        if hero.moving_to:
            quest.auto_tag=""
            g.life.stop_trail()
        if g.mode=="garden":
            yard.pointer=Vector2.INF
            yard.aim=Vector3.INF
        g.flag("walk")
    if g.mode=="photo": v=Vector2.ZERO
    hero.tick(dt,v,lens.yaw,run and g.mode in ["field","isle"],g.mode in ["field","isle"] and g.chime.breeze.age<.0 and (key(KEY_SPACE) or pad_jump or (pad and controller.jumping) or jump_id!=-1 or g.tram.assisted>.0),g.mode!="photo",g.crowd if g.mode in ["field","garden"] else null)
func read(e):
    if e is InputEventKey:
        if e.echo: return
        var code=e.keycode if e.keycode else e.physical_keycode
        if code in [KEY_META,KEY_ALT,KEY_CTRL] or e.alt_pressed or e.meta_pressed or e.ctrl_pressed:
            if not e.pressed: keys.erase(code)
            return
        if e.pressed:
            keys[code]=true
            pad=false
            press(code,e.shift_pressed)
        else: keys.erase(code)
        return
    if e is InputEventJoypadButton:
        if not e.pressed and e.device!=joy:return
        controller.select(e.device)
        gamepad(e.button_index,e.pressed)
        return
    if e is InputEventJoypadMotion:
        controller.motion(e)
        return
    if e is InputEventScreenTouch:
        if not g.touch: g.touch=true
        pad=false
        if e.pressed: down(e.index,e.position,false,true)
        else: up(e.index,e.position,e.canceled)
    elif e is InputEventScreenDrag:
        drag(e.index,e.position,e.relative)
    elif e is InputEventMouseButton:
        pad=false
        var b=e.button_index
        if b in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
            if g.modal==g.pocket.PANEL:
                if e.pressed and (b==MOUSE_BUTTON_WHEEL_UP)!=(g.pocket.close or g.pocket.mechanism):g.pocket.inspect()
                return
            if g.mode=="prep" and g.modal=="" and g.galley.mould.active and e.pressed:
                g.galley.mould.forward(g,1 if b==MOUSE_BUTTON_WHEEL_DOWN else -1)
                return
            if g.mode=="post" and g.modal=="" and e.pressed:
                g.homing.zoom(-1 if b==MOUSE_BUTTON_WHEEL_UP else 1)
                return
            if g.mode=="study" and g.modal=="" and e.pressed:
                g.study.resize(-1 if b==MOUSE_BUTTON_WHEEL_UP else 1)
                return
            if g.mode=="fountain" and g.modal=="" and e.pressed:
                g.fizz.roll(e.position,1 if b==MOUSE_BUTTON_WHEEL_UP else -1,e.shift_pressed)
            if g.mode=="petals" and g.modal=="" and e.pressed:
                g.blooms.rotate(1 if b==MOUSE_BUTTON_WHEEL_UP else -1)
            if g.mode=="signet" and g.modal=="" and e.pressed:
                g.seal.adjust(1 if b==MOUSE_BUTTON_WHEEL_UP else -1)
            if mode_follows() and e.pressed:
                resize_view((-.39 if b==MOUSE_BUTTON_WHEEL_UP else .39)*e.factor)
            return
        if b not in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE]: return
        if e.pressed: down(99+int(b),e.position,b!=MOUSE_BUTTON_LEFT,false)
        else: up(99+int(b),e.position,e.canceled)
    elif e is InputEventMouseMotion:
        pointer=e.position
        if e.relative.length_squared()>.7:
            pad=false
            tab=""
        hovering=ui.hit_at(pointer)
        if g.mode=="signet" and g.modal=="":g.seal.hover(pointer)
        if g.mode=="petals" and g.modal=="":g.blooms.hover(pointer)
        if g.mode=="parlour" and g.modal=="":g.salon.hover(pointer,hovering)
        if g.mode=="fountain" and g.modal=="":g.fizz.hover(pointer)
        if contact.is_empty() and g.mode=="garden" and g.modal=="" and hovering=="" and (yard.aim==Vector3.INF or yard.selected!=book.TABLE):
            yard.pointer=pointer
            yard.aim=Vector3.INF
        for mouse_id in [100,101,102]:
            if contact.has(mouse_id): drag(mouse_id,e.position,e.relative)
func down(i,p,alt,finger):
    if g.mode=="prep" and g.modal=="":g.galley.rim.finish_entrance(g)
    var h=ui.hit_at(p)
    pointer=p
    tab=""
    contact[i]=[p,p,false,h,alt,finger]
    if g.modal==g.trips.BOARD:
        if alt or contact.size()>1:contact.erase(i)
        else:active=h
        return
    if g.modal==g.pocket.PANEL:
        g.pocket.down(i,p,h)
        return
    if h=="guestpause" and g.modal=="":
        if not alt:active=h
        return
    if (g.mode in ["cater","cycle","kite","stroll"] or (g.mode=="field" and finger)) and g.modal=="" and not alt and hidden:
        hidden=false
        contact.erase(i)
        return
    if g.mode=="supper" and g.modal=="":
        if hidden:
            hidden=false
            contact.erase(i)
            return
        if not alt and (g.supper.phase=="platform" or g.supper.picture.close) and g.supper.drag!=-1:
            contact.erase(i)
            return
        if not alt and g.supper.down(i,p,h):
            active=h
            return
    if g.film.keepsake.reading and g.modal=="" and not alt and h=="":
        g.film.keepsake.book.begin(i,p)
        return
    if g.mode=="parlour" and g.modal=="":
        if hidden and not alt and (finger or g.salon.phase=="picture"):
            hidden=false
            contact.erase(i)
            return
        if g.salon.down(i,p,alt,h):
            active=h
            return
    if g.mode=="post" and g.modal=="":
        if hidden and finger:
            hidden=false
            contact.erase(i)
            return
        if g.homing.down(i,p,alt,h):
            active=h
            return
    if g.mode=="study" and g.modal=="":
        if hidden:
            hidden=false
            contact.erase(i)
            return
        if h=="":
            if alt:g.study.press(KEY_Z)
            else:g.study.down(i,p)
            return
    if g.mode=="lantern" and g.modal=="":
        if hidden and not alt:
            hidden=false
            contact.erase(i)
            return
        if not alt and g.lantern.down(i,p,h):
            active=h
            return
    if g.mode=="fountain" and g.modal=="" and h=="":
        if hidden:
            hidden=false
            contact.erase(i)
            return
        g.fizz.down(i,p,alt)
        if g.fizz.drag<0:contact.erase(i)
        return
    if g.mode=="petals" and g.modal=="" and h=="":
        if hidden:
            hidden=false
            contact.erase(i)
            return
        if alt:g.blooms.rotate()
        else:g.blooms.down(i,p)
        return
    if g.mode=="signet" and g.modal=="" and h=="":
        if hidden:
            hidden=false
            contact.erase(i)
            return
        if alt:g.seal.turn()
        elif g.seal.down(i,p):return
    if g.mode=="shade" and g.modal=="" and not alt and h=="":
        if hidden:
            hidden=false
            contact.erase(i)
            return
        if g.cove.down(i,p):return
    if g.mode=="cater" and g.modal=="" and not alt and g.provisions.grab(i,p,h):
        active=h
        return
    if g.mode in ["act","companion"] and g.modal=="" and h=="" and not alt and g.pal.point(i,p):return
    if g.mode=="facade" and g.modal=="" and h=="" and g.dress.spin_id==-1:
        g.dress.spin_id=i
        return
    if g.mode=="counter" and g.modal=="" and g.skiff.active:
        if hidden:
            # A tap brings the tools back. If the same finger pulls
            # the paper, keep the first stroke from its actual start.
            hidden=false
            if alt or g.skiff.a.pick(p)!=-1:contact.erase(i)
            else:contact[i][3]="wake_sheet"
        elif not alt and h=="":
            g.skiff.down(i,p)
            if g.skiff.finger!=i:contact.erase(i)
        elif h!="":active=h
        return
    if g.mode=="counter" and g.modal=="" and g.taste.active:
        if hidden:
            hidden=false
            contact.erase(i)
        elif not alt and h in ["","crumb@fan"]:
            active=h
            g.taste.grab(i,p)
        elif h!="":active=h
        return
    if g.mode=="counter" and g.modal=="" and g.glaze.active:
        if not alt and h=="": g.glaze.drag_start(i,p)
        elif h!="":active=h
        return
    if g.mode=="counter" and g.galley.sash.active and g.modal=="" and not alt and h=="":
        g.galley.sash.grip(i,p)
        return
    if g.mode=="tea" and g.modal=="" and not alt and h in ["","pour"] and g.tea.grab(i,p,h=="pour"):
        active=h
        return
    if g.modal=="" and g.film.palms.active and h in ["","next"] and not alt and g.film.palms.grab(g.film,i,p):return
    if g.modal=="" and g.film.porch.active and h!="skip" and not alt:
        g.film.porch.grab(i,p)
        return
    if g.mode=="parcel" and g.modal=="" and h=="" and not alt:
        g.courier.grab(i,p)
        return
    if g.mode=="party" and g.modal=="" and h=="" and not alt:
        g.fairs.tap(i,p)
        return
    if g.mode=="station" and g.modal=="" and not alt and (h.begins_with("price@") or h==""):
        var rail=g.loft.rail
        var which=int(h[-1]) if h!="" else rail.hit_scale(p)
        if which>=0 and rail.drag_slot==-1:
            rail.drag_slot=which
            rail.drag_initial=rail.q.part(which)
            rail.drag_y=p.y
            rail.drag_id=i
            active=h
            return
    if g.mode=="sluice" and g.modal=="" and (h=="" or h.begins_with("gate@")) and not alt:
        if quest.dial.grip(quest,i,p,h):
            active=h
        else:contact.erase(i)
        return
    if g.mode=="chime" and g.modal=="" and h=="" and not alt:
        g.chime.touch(i,p)
        return
    if g.modal=="" and g.mode=="prep":
        if g.galley.mould.active:
            if alt or g.galley.mould.finger!=-1:
                contact.erase(i)
            elif h!="":active=h
            elif not g.galley.mould.down(g,i,p):contact.erase(i)
            return
        var handmade=g.galley.handmade
        if h=="frills" and not handmade.active:
            if not alt:handmade.flowers.open(g)
            contact.erase(i)
            return
        if h=="knead":
            if alt or not handmade.enter(g):
                contact.erase(i)
                return
        if handmade.active:
            active=h
            if not alt and h in ["","knead","push"]: handmade.press(g,i,p)
            return
    if g.modal=="" and g.mode in ["prep","counter"]:
        if g.craft.pointer!=-1:
            contact.erase(i)
            return
        if g.craft.begin(i,p,h,finger,alt):
            active=h
            return
    if not alt and h!="":
        active=h
        if h=="jump" and g.mode in ["field","isle"]:
            jump_id=i
            hero.jump()
        if h=="fan" or h=="stroke": fan_id=i
        return
    if g.modal!="": return
    if (g.mode in ["field","garden","loft","companion","isle","sail","cycle","kite","stroll"] or g.lantern.flight.active) and finger and moving_id<0 and p.x<ui.width()*.37 and p.y>ui.height()*.42:
        moving_id=i
        base=p
    elif g.mode=="bake" and not alt: fan_id=i
    elif mode_follows() and camera_id==-1: camera_id=i
func drag(i,p,v):
    if not contact.has(i): return
    var record=contact[i]
    var threshold=15. if record[5] else 7.
    if p.distance_to(record[0])>threshold: record[2]=true
    record[1]=p
    if g.modal==g.trips.BOARD:
        if record[2]:active=""
        return
    if g.modal==g.pocket.PANEL:
        g.pocket.drag(i,p,record[2])
        return
    if record[3]=="guestpause":return
    if record[3]=="wake_sheet" and g.skiff.finger!=i:
        if not record[2] or not g.skiff.active or g.modal!="":return
        g.skiff.down(i,record[0])
        if g.skiff.finger!=i:return
    if g.skiff.finger==i:
        g.skiff.drag(i,p)
        return
    if g.taste.finger==i:
        g.taste.swipe(i,p)
        return
    if i in [g.salon.finger,g.salon.turn,g.salon.virtual]:
        g.salon.drag(i,p,record[2])
        return
    if i in [g.homing.finger,g.homing.turn,g.homing.push]:
        g.homing.drag(i,p)
        return
    if g.study.finger==i:
        g.study.drag(i,p)
        return
    if g.supper.drag==i:
        if record[2]:g.supper.dragged(i,p)
        return
    if g.film.keepsake.book.pick==i:
        if record[2]:g.film.keepsake.book.pull(i,p,ui.width())
        return
    if g.lantern.drag==i or g.lantern.assist==i:
        g.lantern.dragged(i,p)
        return
    if g.fizz.drag==i:
        if record[2]:g.fizz.dragged(i,p)
        return
    if g.blooms.pointer==i:
        if record[2]:g.blooms.drag(i,p)
        return
    if g.seal.pointer==i:
        if record[2]:g.seal.drag(i,p)
        return
    if g.cove.pointer==i:
        if record[2]:g.cove.drag(i,p)
        return
    if g.galley.mould.finger==i:
        g.galley.mould.drag(g,p)
        return
    if g.galley.handmade.id==i:
        g.galley.handmade.drag(g,i,p)
        return
    if g.provisions.hands_id==i:
        g.provisions.sweep(i,p)
        return
    if g.pal.pointer==i:
        g.pal.rub(v)
        return
    if g.mode=="bake" and g.modal=="" and fan_id==i and record[3]=="":
        g.galley.draught.stroke(v,g.get_viewport().get_visible_rect().size.y)
        return
    if g.dress.spin_id==i:
        g.dress.slide(v)
        return
    if g.glaze.pointer==i:
        g.glaze.drag(p)
        return
    if g.galley.sash.pointer==i:
        g.galley.sash.pull(i,p,ui.height())
        return
    if g.tea.pointer==i:
        g.tea.drag(i,p)
        return
    if g.film.palms.finger==i:
        g.film.palms.drag(i,p)
        return
    if g.film.porch.dragged==i:
        g.film.porch.drag(i,p)
        return
    if i==g.courier.drag_id:
        g.courier.roll(i,p)
        return
    if g.fairs.pointer==i:
        g.fairs.drag(i,p)
        return
    if g.mode=="shelf" and g.modal=="" and record[2] and (record[3]=="" or record[3].begins_with("souvenir@")):
        g.loft.gifts.turn(v)
        return
    if g.mode=="trunk" and g.modal=="" and record[2] and record[3]=="":
        g.loft.chest.rotate(v.x*.012)
        return
    if g.loft.rail.drag_slot!=-1 and g.loft.rail.drag_id==i and record[2]:
        g.loft.rail.drag_price(p)
        return
    if i==quest.dial.id and record[2]:
        quest.dial.turn(quest,p)
        return
    if g.chime.drag_id==i:
        g.chime.drag(i,p)
        return
    if g.craft.pointer==i and record[2]:
        g.craft.drag(i,p)
        return
    if i==moving_id:
        var move=p-base
        if move.length()>109.: base=p-move.normalized()*109.
        stick=(move/87.).limit_length()
        sprint_touch=move.length()>92. and g.mode!="lantern"
    if camera_id==i and record[2]:
        mouse_look(v*(.77 if record[5] else .89))
func up(i,p,cancelled=false):
    if not contact.has(i): return
    var record=contact[i]
    contact.erase(i)
    if g.modal==g.trips.BOARD:
        active=""
        if cancelled or record[4]:return
        if record[2] or record[0].distance_to(p)>=76.:
            g.trips.swipe(p-record[0])
        elif record[3]!="" and record[3]==ui.hit_at(p):invoke(record[3])
        return
    if g.modal==g.pocket.PANEL:
        g.pocket.up(i,p,cancelled)
        return
    if record[3]=="guestpause":
        active=""
        if not record[4] and not cancelled and ui.hit_at(p)=="guestpause":invoke("guestpause")
        return
    if g.skiff.finger==i:
        active=""
        g.skiff.up(i,p,cancelled)
        return
    if record[3]=="wake_sheet":return
    if g.taste.finger==i:
        active=""
        g.taste.finger=-1
        if cancelled:g.taste.clear_touch()
        return
    if i in [g.salon.finger,g.salon.turn,g.salon.virtual]:
        active=""
        g.salon.up(i,p,cancelled)
        return
    if i in [g.homing.finger,g.homing.turn,g.homing.push]:
        active=""
        g.homing.up(i,p,cancelled)
        return
    if g.study.finger==i:
        g.study.up(i,p,cancelled)
        return
    if g.supper.drag==i:
        active=""
        g.supper.release(i,p,cancelled)
        return
    if g.film.keepsake.book.pick==i:
        g.film.keepsake.book.lift(i,cancelled)
        return
    if g.lantern.drag==i or g.lantern.assist==i:
        active=""
        g.lantern.release(i,p,cancelled)
        return
    if g.fizz.drag==i:
        g.fizz.up(i,p,cancelled)
        return
    if g.blooms.pointer==i:
        g.blooms.up(i,p,cancelled)
        return
    if g.seal.pointer==i:
        g.seal.up(i,p,cancelled)
        return
    if g.cove.pointer==i:
        g.cove.up(i)
        return
    if g.galley.mould.finger==i:
        g.galley.mould.up(g,p,cancelled)
        active=""
        return
    if g.galley.handmade.id==i:
        g.galley.handmade.release(g,p,cancelled)
        active=""
        return
    if g.provisions.hands_id==i:
        active=""
        g.provisions.release(i,p,cancelled)
        return
    if g.pal.pointer==i:
        g.pal.release()
        return
    if g.mode=="bake" and fan_id==i:
        g.galley.draught.drag_vector=Vector2.ZERO
        if cancelled: g.galley.draught.drag=.0
    if g.dress.spin_id==i:
        g.dress.spin_id=-1
        if not record[2] and not cancelled and hidden:hidden=false
        return
    if g.glaze.pointer==i:
        g.glaze.release(p,cancelled)
        return
    if g.galley.sash.pointer==i:
        g.galley.sash.release()
        return
    if g.tea.pointer==i:
        active=""
        g.tea.drop(i,p,cancelled)
        return
    if g.film.palms.finger==i:
        g.film.palms.lift(g.film,i,p,cancelled)
        return
    if g.film.porch.dragged==i:
        g.film.porch.let_go(i,p,cancelled)
        return
    if i==g.courier.drag_id:
        g.courier.drop(i,cancelled)
        return
    if g.fairs.pointer==i:
        g.fairs.drop(i,cancelled)
        return
    if i==fan_id: fan_id=-1
    if i==jump_id: jump_id=-1
    if i==camera_id: camera_id=-1
    if i==moving_id:
        stick=Vector2.ZERO
        moving_id=-1
        sprint_touch=false
    active=""
    if g.loft.rail.drag_slot!=-1 and g.loft.rail.drag_id==i:
        g.loft.rail.drop_price(cancelled,record[2])
        return
    if i==quest.dial.id:
        quest.dial.release(quest,p,record[2],cancelled)
        return
    if g.chime.drag_id==i:
        g.chime.release(i,p,cancelled)
        return
    if g.craft.pointer==i:
        g.craft.release(i,p,cancelled)
        return
    if cancelled or record[2]: return
    var h=record[3]
    if g.modal=="map" and ui.folio.paper().has_point(p):
        if record[4]:ui.folio.clear()
        elif h=="" and ui.hit_at(p)=="":
            var tag=ui.map_key(p)
            if tag=="":ui.folio.set_flag(p)
            else:invoke(tag)
        elif h!="" and h==ui.hit_at(p):invoke(h)
        return
    if record[4]:
        if g.mode=="sluice" and g.modal=="": quest.rotate_gate(quest.closest_gate(p),-1)
        return
    if h!="":
        if h not in ["jump","fan"] and h==ui.hit_at(p): invoke(h)
        return
    if g.modal!="": return
    match g.mode:
        "chat": g.film.advance()
        "field": quest.touch_world(p)
        "stroll":g.homeward.tap(p)
        "companion": g.pal.go_to(p)
        "patio":
            if hidden:hidden=false
            else:g.patio.touch(p)
        "tea":
            if hidden:hidden=false
        "loft": g.loft.touch(p)
        "shelf": g.loft.gifts.touch(p)
        "album":g.prints.touch(p)
        "station":
            if g.loft.rail.traffic_light(p): g.loft.rail.dispatch()
        "window","basket": g.back()
        "garden":
            yard.aim=Vector3.INF
            yard.pointer=p
            yard.point_to()
            if not record[5]: plant()
        "sluice": quest.rotate_gate(quest.closest_gate(p))
        "prep":
            if g.galley.mould.active:return
            var index=g.galley.pick_bun(lens,p)
            if index!=-1: quest.remove_bun(index)
            else:
                var pos=g.galley.table_pos
                for k in 2:
                    var at=pos+Vector3(.889*(2*k-1),.94,.31)
                    if p.distance_to(lens.cam.unproject_position(at))<96.: quest.mixing(k)
        "counter":
            if g.taste.active or g.skiff.active:return
            var index=g.galley.pick_bun(lens,p,true,1.41)
            if index!=-1: quest.serve(index)
        "cycle":
            if not g.milk.answer and g.milk.reachable()>=0:g.milk.ring()
        "photo":
            if hidden:hidden=false
            elif not g.moments.finder.pick(p):hidden=true
        "tram","sail": hidden=not hidden
        "isle":
            if hidden:hidden=false
            else:g.voyage.walk.touch(p)
        "sit": g.back()
func walk_or_talk():
    if g.mode!="field" or not hero.grounded: return
    quest.focus_targets()
    quest.interact()
func guide():
    if g.mode!="field": return
    if g.scout.active():
        g.scout.follow()
        return
    if hero.moving_to and not g.galley.rim.walking_out(g):
        hero.cancel()
        quest.auto_tag=""
        g.life.stop_trail()
    elif hero.grounded:
        quest.seek("",true)
func garden():
    if g.mode=="field":
        if not hero.grounded: return
        quest.auto_tag=""
        g.state("garden")
        yard.enter()
        sound.play("letter",-3.8,1.04)
    elif g.mode=="garden": g.back()
func plant():
    if g.mode!="garden": return
    if not yard.build():
        g.tell(yard.message if yard.message!="" else "这里放不下，往旁边试试吧。",1.73)
        sound.play("thud",-4.7,.89)
        return
    sound.play("stamp",-1.,1.09)
    g.reward("摆好了  ·  "+book.NAMES[yard.selected])
    if yard.selected==4: g.visits.retry.pu=.0
    if yard.selected in [0,1,2,3]: g.visits.retry.gu=.0
    g.save_game()
    if yard.selected==book.HIVE:
        g.tell("蜜蜂搬来啦！",4.24,"旁边种几盆不同的花，过去浇浇水吧。")
    if yard.selected==book.TABLE:
        yard.fresh=-1
        yard.pop=1.
        g.field()
        g.tea.begin(book.table_at())
func reclaim():
    var j=yard.closest(3.16)
    if j<0 and not yard.pieces.is_empty(): j=yard.pieces.size()-1
    var folding=j>=0 and book.table_at()==j
    if j>=0 and yard.remove_piece(j):
        sound.play("pat",-2.)
        g.reward("折桌收进背篓了" if folding else "已收回  ·  花费全部退回")
        g.save_game()
    else: g.tell("还没有摆下东西。")
func photo():
    var finder=g.moments.finder
    if finder.flight.available(g):
        finder.flight.enter(finder)
    elif g.mode=="field" and hero.grounded:
        quest.auto_tag=""
        hero.hold_still(.091)
        hero.focus=Vector3.ZERO
        g.moments.enter()
    elif g.mode=="photo": g.back()
func follow_cat():
    if g.scout.active():
        g.scout.request()
        return
    if not book.cat_friend:
        quest.seek("cat",true)
        return
    if g.fruit.fetching>=0 or g.fruit.returning>=0:
        g.tell("麦粒正帮忙捡杏子呢！")
        return
    g.pets.call_over()
    g.tell("麦粒，跟我走！" if g.pets.together else "麦粒，去玩吧！")
    sound.play("mew",-4.2)
func full_screen():
    if OS.has_feature("web"):
        JavaScriptBridge.eval("if(document.fullscreenElement){document.exitFullscreen()}else{document.documentElement.requestFullscreen().catch(()=>{})}")
    elif DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN:
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
    else: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
func press(code,shifted=false):
    if g.mode=="prep" and g.modal=="":g.galley.rim.finish_entrance(g)
    var confirm=code in [KEY_ENTER,KEY_KP_ENTER,KEY_E]
    var number=code-KEY_1 if code>=KEY_1 and code<=KEY_9 else -1
    if code>=KEY_KP_1 and code<=KEY_KP_9: number=code-KEY_KP_1
    if code==KEY_F11: full_screen();return
    if code==KEY_ESCAPE:
        g.back()
        return
    if g.modal==g.pocket.PANEL:
        if code==KEY_TAB:advance_tab(-1 if shifted else 1)
        elif tab!="" and confirm:invoke(tab)
        else:
            tab=""
            g.pocket.key(code)
        return
    if (code==KEY_PERIOD and g.modal in ["","map"] or code==KEY_F and g.modal=="map") and g.pocket.available():
        g.pocket.open()
        return
    if code==KEY_F1:
        if g.modal in ["","pause","help"]: g.panel("help")
        return
    if code==KEY_F2 and (g.trips.live>=0 or g.book.introduced and g.mode!="title") and not g.taking_picture:
        if g.modal=="pause":g.back()
        elif g.modal=="" and contact.is_empty():g.panel("pause")
        return
    if code==KEY_J and ((g.mode=="title" and g.modal=="") or g.modal in ["pause","printing"]):
        g.passage.open()
        return
    if g.craft.pointer!=-1: return
    if (g.modal=="cargo" or g.modal=="" and g.mode=="cater" and g.provisions.drawer) and code in [KEY_A,KEY_D,KEY_W,KEY_S,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]:
        var pair:Vector2i=ui.sample_pair if ui.sample_pair.x>=0 else Vector2i(book.last_run[1],book.last_run[2])
        if code in [KEY_UP,KEY_W]:pair.y+=1
        if code in [KEY_DOWN,KEY_S]:pair.y-=1
        if code in [KEY_LEFT,KEY_A]:pair.x-=1
        if code in [KEY_RIGHT,KEY_D]:pair.x+=1
        ui.try_hold(pair)
        return
    if code in [KEY_0,KEY_KP_0] and g.modal in ["","map"] and g.mode=="field":
        g.sands.guide()
        return
    if g.mode=="field" and ((number==4 and g.modal in ["","map","finish"]) or (code==KEY_F and g.modal=="finish")):
        g.homeward.open()
        return
    if number==5 and g.modal in ["","map"] and g.mode in ["field","loft"]:
        g.salon.guide()
        return
    if number==6 and g.modal in ["","map"] and g.mode=="field":
        g.homing.guide()
        return
    if number==7 and g.modal in ["","map"] and g.mode=="field":
        g.study.guide()
        return
    if number==8 and g.modal in ["","map"] and g.mode=="field":
        g.lantern.guide()
        return
    if code==KEY_Z and g.modal in ["","map"] and g.mode=="field":
        g.fizz.guide()
        return
    if code==KEY_U and g.modal in ["","map"] and g.mode=="field":
        g.blooms.guide()
        return
    if controller.digital(code):return
    if code==KEY_TAB and g.mode=="petals" and g.modal=="":
        g.blooms.press(code,-1,shifted)
        return
    if code==KEY_TAB:
        advance_tab(-1 if shifted else 1)
        return
    if tab!="" and (confirm or code==KEY_SPACE):
        invoke(tab)
        return
    if g.modal!="":
        if g.modal==g.trips.BOARD:g.trips.key(code,number)
        elif g.modal==g.passage.PANEL:g.passage.key(code)
        elif g.modal=="breakfast":
            g.supper.note.key(code,number)
        elif g.modal=="ledger" and g.page==0 and book.letters and code==KEY_P:
            invoke(tab if tab.begins_with("read@") else "read@"+str(clampi(g.memo,0,book.letters.size()-1)))
        elif g.modal=="mail" and code==KEY_P:invoke("stamp_view")
        elif g.modal=="ledger" and book.home and code==KEY_V:invoke("page@3")
        elif g.modal=="ledger" and g.page==1 and code==KEY_X:invoke("compare")
        elif g.modal=="ledger" and g.page==3 and code in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]:
            ui.postage_index=posmod(ui.postage_index+(1 if code in [KEY_S,KEY_DOWN] else -1),4)
            sound.play("letter",-5.)
        elif g.modal=="ledger" and code==KEY_J and book.breakfast:invoke("breakfast")
        elif g.modal=="banquet":
            if code in [KEY_B,KEY_L]:g.back()
            else:g.patio.journal.key(code)
        elif g.modal=="ledger" and code==KEY_L and book.dining:invoke("banquet")
        elif g.modal=="printing":g.prints.key(code)
        elif code==KEY_B and g.modal in ["ledger","card","mail","tickets","honeybook"]: g.panel("")
        elif code==KEY_M and g.modal=="map": g.panel("")
        elif code==KEY_H and g.modal=="map":ui.folio.toggle()
        elif g.modal=="map" and code in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT,KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
            var k=[KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT,KEY_W,KEY_UP,KEY_S,KEY_DOWN].find(code)
            var chosen=ui.map_step([Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN][k/2])
            if chosen!=tab and chosen:
                tab=chosen
                sound.play("pat",-12.,1.36)
        elif code in [KEY_BACKSPACE,KEY_DELETE] and g.modal=="map" and ui.folio.flag!=Vector3.INF:ui.folio.clear()
        elif code==KEY_Y and g.modal=="map" and g.milk.outside():g.milk.fetch()
        elif code==KEY_O and g.modal=="map":g.voyage.visit()
        elif code==KEY_O and g.modal=="ledger":invoke("freightbook")
        elif code==KEY_R and g.modal=="map": invoke("station_walk@1")
        elif code==KEY_G and g.modal=="finish": invoke("teagarden")
        elif code==KEY_V and g.modal=="map" and g.fairs.announced(): invoke("invite")
        elif code in [KEY_A,KEY_LEFT,KEY_RIGHT,KEY_D]:
            var by=1 if code in [KEY_RIGHT,KEY_D] else -1
            if g.modal=="ledger": g.page=posmod(g.page+by,4 if book.home else 3)
            elif g.modal=="mail": g.memo=posmod(g.memo+by,maxi(1,book.letters.size()))
            elif g.modal=="card": card_shift(by)
            elif g.modal=="tickets": ui.ticket=posmod(ui.ticket+by,5)
            else: advance_tab(by)
        elif code in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]:
            advance_tab(1 if code in [KEY_DOWN,KEY_S] else -1)
        elif g.modal=="tickets" and number>=0 and number<5: ui.ticket=number
        elif g.modal=="ledger" and code==KEY_F and book.honey and book.phase==book.CLOSED:invoke("honeybook")
        elif g.modal=="honeybook" and number>=0:ui.taste(number)
        elif g.modal=="honeybook" and code==KEY_R:invoke("memento")
        elif g.modal=="ledger" and (code==KEY_R or number==3) and book.departures: invoke("tickets")
        elif number>=0 and g.modal=="ledger" and number<3: g.page=number
        elif confirm or code==KEY_SPACE:
            if g.modal=="sleep": g.start_day()
            elif g.modal=="map": invoke("map_flag" if ui.folio.flag!=Vector3.INF else "itinerary")
            elif g.modal not in ["reset","erase"]: g.back()
        return
    if code==KEY_Q and g.mode in ["photo","companion","sit","tea","shade","patio","tram","sail","isle","trunk","window","basket"]:
        g.picture(true)
        return
    if code==KEY_Y and g.mode=="field" and g.milk.outside():
        g.milk.fetch()
        return
    if code==KEY_O and g.mode=="field":
        g.voyage.visit()
        return
    match g.mode:
        "sail","isle":g.voyage.key(code)
        "shade":g.cove.press(code,number)
        "stroll":g.homeward.press(KEY_1+number if number>=0 else code)
        "parlour":g.salon.press(KEY_1+number if number>=0 else code)
        "post":g.homing.press(KEY_1+number if number>=0 else code)
        "study":g.study.press(code)
        "kite":g.sands.press(code)
        "lantern":g.lantern.press(KEY_1+number if number>=0 else code)
        "fountain":g.fizz.press(code,number,shifted)
        "petals":g.blooms.press(code,number,shifted)
        "signet":g.seal.press(code,number,shifted)
        "cycle":
            if code==KEY_H:hidden=not hidden
            else:g.milk.press(KEY_1+number if number>=0 else code)
        "supper":g.supper.press(code,number,shifted)
        "patio":g.patio.key(KEY_1+number if number>=0 else code)
        "cater":g.provisions.key(code)
        "album":g.prints.key(code)
        "title":
            if code==KEY_T:g.trips.open()
            elif code==KEY_C:g.film.doorstep.enter(g)
            elif confirm or code==KEY_SPACE: invoke("play")
            if code in [KEY_UP,KEY_DOWN]: advance_tab(1 if code==KEY_DOWN else -1)
        "loft":
            if confirm or code in [KEY_SPACE,KEY_F]: g.loft.near()
            elif code==KEY_T: g.loft.go("bed")
            elif code==KEY_I:g.loft.go("signet")
            elif code==KEY_R: g.loft.go("station")
            elif code==KEY_Q: g.loft.go("album")
            elif code==KEY_V: g.loft.go("shelf")
            elif code==KEY_C: g.loft.go("basket")
            elif code==KEY_P: g.picture()
            elif code==KEY_B: g.panel("ledger")
        "depot":
            var car=g.tram
            if number in [0,1,2]: car.choose(number)
            elif code in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:
                car.choose(3-car.here-car.dest)
            elif code==KEY_F:g.supper.open()
            elif code==KEY_R and not book.wind_car: car.repair()
            elif confirm or code==KEY_SPACE:
                if book.wind_car: car.start()
                elif car.here!=1: car.link()
        "act":
            if code in [KEY_X,KEY_R] and g.pal.phase=="pat":g.scout.request()
            elif confirm or code==KEY_C: g.pal.invite()
            elif code==KEY_SPACE:g.pal.stroke_more()
            elif code==KEY_H:hidden=not hidden
            elif code==KEY_P:g.picture()
        "companion":
            if confirm or code==KEY_C:g.pal.stop()
            elif code==KEY_F and g.pal.front:g.pal.blink()
            elif code==KEY_SPACE or code==KEY_F:g.pal.stroke_more()
            elif code==KEY_R:g.pal.portrait()
            elif code==KEY_H:hidden=not hidden
            elif code==KEY_P:g.picture()
        "party": g.fairs.key(code)
        "parcel": g.courier.key(code)
        "shelf": g.loft.gifts.key(code)
        "tram":
            if confirm: g.tram.ring()
            elif code==KEY_R: g.tram.change_view()
            elif code==KEY_SPACE: g.tram.jump()
            elif code==KEY_P: g.picture()
            elif code==KEY_H: hidden=not hidden
        "station":
            var rail=g.loft.rail
            if code in [KEY_A,KEY_LEFT]: rail.select(rail.selected-1)
            elif code in [KEY_D,KEY_RIGHT]: rail.select(rail.selected+1)
            elif code in [KEY_W,KEY_UP,KEY_EQUAL]: rail.adjust(rail.selected,1)
            elif code in [KEY_S,KEY_DOWN,KEY_MINUS]: rail.adjust(rail.selected,-1)
            elif number in [0,1]: rail.adjust(number,-1 if shifted else 1)
            elif code==KEY_R or code==KEY_Q: rail.offer_help()
            elif code==KEY_B: g.panel("ledger")
            elif confirm or code==KEY_SPACE: rail.dispatch()
        "trunk":
            var chest=g.loft.chest
            if code==KEY_P: g.picture()
            elif code==KEY_R: chest.flowers()
            elif code in [KEY_A,KEY_LEFT]: chest.fit(chest.index-1)
            elif code in [KEY_D,KEY_RIGHT]: chest.fit(chest.index+1)
            elif number in [0,1,2]: chest.fit(number)
            elif confirm or code==KEY_SPACE: g.back()
        "window","basket","train":
            if code==KEY_P: g.picture()
            elif code in [KEY_F,KEY_R]: g.birds.invite()
            elif confirm or code==KEY_SPACE: g.back()
        "field":
            if code==KEY_SPACE: hero.jump()
            elif code==KEY_F and g.homing.boxes():g.homing.begin(g.homing.boxes())
            elif code==KEY_F and g.patio.offered():g.patio.guide()
            elif confirm or code==KEY_F: walk_or_talk()
            elif code==KEY_Q: quest.seek("",false,false)
            elif code==KEY_T: guide()
            elif code==KEY_V: g.fairs.guide()
            elif code==KEY_N: g.courier.guide()
            elif code==KEY_M: g.panel("map")
            elif code==KEY_R: lens.centre()
            elif code==KEY_P: photo()
            elif code==KEY_H: hidden=not hidden
            elif code==KEY_G: garden()
            elif code==KEY_C: follow_cat()
            elif code==KEY_X: g.scout.request()
            elif code==KEY_B: g.panel("ledger")
        "photo":
            if code==KEY_SPACE or confirm:g.picture()
            elif code==KEY_H:hidden=not hidden
            elif code==KEY_V:g.moments.finder.switch()
            elif code==KEY_C:g.moments.finder.hold()
            elif code==KEY_B:g.moments.iris.shift(g)
            elif code==KEY_R:g.moments.front()
            elif code==KEY_P:photo()
            elif number in [0,1,2,3,4,5] or (number==6 and g.moments.has_letter()):g.moments.select(number)
            elif code in [KEY_F,KEY_D,KEY_RIGHT]:g.moments.shift(1)
            elif code in [KEY_A,KEY_LEFT]:g.moments.shift(-1)
        "tea":
            if code==KEY_P: g.picture()
            elif code==KEY_H: hidden=not hidden
            elif confirm or code==KEY_SPACE: g.tea.act()
            elif code==KEY_R: g.tea.reply()
            elif code==KEY_F: g.tea.launch()
        "sit":
            if code==KEY_P: g.picture()
            elif code==KEY_H:hidden=not hidden
            elif code in [KEY_F,KEY_R]: g.birds.invite()
            elif confirm or code in [KEY_SPACE,KEY_W,KEY_A,KEY_S,KEY_D]: g.back()
        "chat":
            if confirm or code==KEY_SPACE: g.film.advance()
            elif code==KEY_R:g.film.repeat_line()
            elif code==KEY_T and not g.film.porch.active:setting("autoplay",1)
        "film":
            if g.film.keepsake.ready:
                if confirm or code==KEY_SPACE:g.film.keepsake.act()
                elif code in [KEY_P,KEY_Q]:g.picture(code==KEY_Q)
            elif confirm or code==KEY_SPACE:g.film.skip()
        "hive":
            if confirm or code==KEY_SPACE: g.bees.turn()
        "facade":
            if confirm or code==KEY_SPACE:g.dress.adopt()
            elif number>=0 and number<5:g.dress.switch(number)
            elif code in [KEY_A,KEY_LEFT]:g.dress.change(-1)
            elif code in [KEY_D,KEY_RIGHT]:g.dress.change(1)
            elif code in [KEY_W,KEY_UP]:g.dress.select_part(g.dress.category-1)
            elif code in [KEY_S,KEY_DOWN]:g.dress.select_part(g.dress.category+1)
            elif code==KEY_H:hidden=not hidden
            elif code==KEY_P:g.picture()
            elif code==KEY_R:g.dress.cycle()
            elif code in [KEY_G,KEY_V]:g.back()
        "garden":
            if code==KEY_V:g.dress.open()
            elif confirm: plant()
            elif number>=0 and number<(book.TREASURES.size() if book.home else book.TABLE): yard.select(number)
            elif code==KEY_R: yard.rotate()
            elif code==KEY_G: garden()
            elif code in [KEY_X,KEY_BACKSPACE,KEY_DELETE]: reclaim()
            elif code in [KEY_Q,KEY_Z]: yard.select(yard.selected-1)
            elif code==KEY_C: yard.select(yard.selected+1)
        "chime":
            if confirm or code in [KEY_SPACE,KEY_W,KEY_UP]: g.chime.action()
            elif code in [KEY_A,KEY_LEFT]: g.chime.action(-1.)
            elif code in [KEY_D,KEY_RIGHT]: g.chime.action(1.)
        "sluice":
            if number>=0 and number<3: quest.rotate_gate(number,-1 if shifted else 1)
            elif confirm or code==KEY_SPACE: quest.rotate_gate(quest.shelf)
            elif code in [KEY_A,KEY_LEFT]: quest.shelf=posmod(quest.shelf-1,3)
            elif code in [KEY_D,KEY_RIGHT]: quest.shelf=posmod(quest.shelf+1,3)
        "prep":
            if g.galley.mould.active:g.galley.mould.key(g,code)
            elif code==KEY_Q:g.galley.mould.mount(g)
            elif g.galley.handmade.active:
                if g.galley.handmade.state=="floret":g.galley.handmade.flowers.key(g,code,number,confirm)
                elif number in [0,1]: g.galley.handmade.choose(g,number)
                elif code in [KEY_BACKSPACE,KEY_DELETE,KEY_X]: g.galley.handmade.leave(g)
                elif code==KEY_F:g.galley.handmade.hand_mode(g)
                elif confirm: g.galley.handmade.advance(g)
            elif code==KEY_F: g.craft.tally.inspect(g)
            elif g.craft.tally.arm>=0 and (number in [0,1,2,3] or confirm):
                g.craft.apply_token(g.craft.tally.cursor if confirm else number)
            elif code in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:
                g.craft.tally.shift(g,-1 if code in [KEY_A,KEY_LEFT] else 1)
            elif code==KEY_V: g.galley.handmade.flowers.open(g)
            elif code==KEY_SPACE: g.galley.handmade.enter(g)
            elif number in [0,1]: quest.mixing(number)
            elif code==KEY_R: g.craft.pair()
            elif code==KEY_B: g.panel("ledger")
            elif confirm: quest.quit_prep()
            elif code in [KEY_X,KEY_BACKSPACE,KEY_DELETE,KEY_Z]: quest.remove_bun()
        "counter":
            if g.galley.sash.active:
                if confirm or code==KEY_SPACE:g.galley.sash.tug=1.
                return
            if g.glaze.active:
                if confirm or code in [KEY_SPACE,KEY_F]:g.glaze.confirm()
                elif number in [0,1,2]:g.glaze.choose(number)
                elif code==KEY_LEFT:g.glaze.choose(g.glaze.pattern-1)
                elif code==KEY_RIGHT:g.glaze.choose(g.glaze.pattern+1)
                elif code in [KEY_R,KEY_BACKSPACE]:g.glaze.redo()
                return
            if g.skiff.active:
                g.skiff.key(code)
                return
            if g.taste.active:
                if code==KEY_SPACE:g.taste.puff()
                elif code==KEY_H:hidden=not hidden
                elif code in [KEY_Q,KEY_P]:g.picture(code==KEY_Q)
                elif confirm:g.taste.leave()
                return
            if code==KEY_V and g.skiff.offered():g.skiff.enter()
            elif code==KEY_V:g.taste.toggle()
            elif code in [KEY_F,KEY_R]:g.glaze.begin()
            elif number>=0 and number<book.tray.size(): quest.serve(book.tray.size()-1-number)
            elif code in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
                var slots=book.remaining_slots()
                if not slots.is_empty():
                    var n=slots.find(quest.selected_slot)
                    quest.selected_slot=slots[posmod(n+(1 if code in [KEY_LEFT,KEY_A] else -1),slots.size())]
            elif confirm or code==KEY_SPACE: quest.serve(quest.selected_slot)
func advance_tab(by):
    var choices=ui.available()
    if choices.is_empty(): return
    if not choices.has(tab): tab=choices[0] if by>0 else choices[-1]
    else: tab=choices[posmod(choices.find(tab)+by,choices.size())]
    sound.play("pat",-13.,1.44)
func gamepad(button,pressed):
    if button==JOY_BUTTON_A: pad_confirm=pressed
    if button==JOY_BUTTON_X: pad_jump=pressed
    if button==JOY_BUTTON_RIGHT_SHOULDER: pad_sprint=pressed
    if not pressed:return
    if controller.shortcut(button):return
    if g.modal==g.pocket.PANEL:
        tab=""
        g.pocket.pad(button)
        return
    if g.modal=="map" and button==JOY_BUTTON_START and g.pocket.available():
        g.pocket.open()
        return
    if g.modal==g.trips.BOARD:
        match button:
            JOY_BUTTON_B,JOY_BUTTON_START:g.back()
            JOY_BUTTON_A:press(KEY_E)
            JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_Y:press(KEY_V)
            JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_LEFT:press(KEY_UP)
            JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_RIGHT:press(KEY_DOWN)
        return
    if g.modal==g.passage.PANEL:
        match button:
            JOY_BUTTON_B,JOY_BUTTON_START:g.back()
            JOY_BUTTON_A:press(KEY_E)
            JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP:advance_tab(-1)
            JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN:advance_tab(1)
            JOY_BUTTON_LEFT_SHOULDER:press(KEY_LEFT)
            JOY_BUTTON_RIGHT_SHOULDER:press(KEY_RIGHT)
            JOY_BUTTON_RIGHT_STICK:
                if g.passage.photo.possible(g.passage):press(KEY_R)
            JOY_BUTTON_X:press(KEY_C if g.passage.photo.possible(g.passage) else KEY_O)
            JOY_BUTTON_Y:press(KEY_P)
        return
    if g.modal=="printing" and button==JOY_BUTTON_Y:
        press(KEY_J)
        return
    if g.modal=="mail" and button==JOY_BUTTON_Y and g.moments.can_read():
        invoke("stamp_view")
        return
    if g.modal=="ledger":
        if button==JOY_BUTTON_Y and g.page==0 and book.letters:
            press(KEY_P)
            return
        if button==JOY_BUTTON_X and g.page==1:
            press(KEY_X)
            return
        if button in [JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT] and g.page==3:
            press([KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT][button-JOY_BUTTON_DPAD_UP])
            return
    if g.film.keepsake.reading and g.modal=="":
        if button==JOY_BUTTON_RIGHT_SHOULDER:
            press(KEY_Q)
            return
        if button in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]:
            if button==JOY_BUTTON_DPAD_LEFT:g.film.keepsake.book.open()
            else:g.film.keepsake.book.goal=.0
            return
    if button==JOY_BUTTON_LEFT_STICK and g.modal=="map" and g.blooms.offered():
        g.blooms.guide()
        return
    if g.modal=="map":
        if button==JOY_BUTTON_LEFT_SHOULDER and g.sands.available():
            g.sands.guide()
            return
        if button==JOY_BUTTON_X and g.voyage.useful():
            g.voyage.visit()
            return
    if g.mode=="chat" and g.modal=="" and button in [JOY_BUTTON_X,JOY_BUTTON_Y]:
        press(KEY_R if button==JOY_BUTTON_X else KEY_T)
        return
    if g.modal=="finish" and button==JOY_BUTTON_Y:
        g.homeward.open()
        return
    if g.mode=="stroll" and g.modal=="" and button!=JOY_BUTTON_START:
        g.homeward.pad(button)
        return
    if g.mode=="parlour" and g.modal=="" and button!=JOY_BUTTON_START:
        g.salon.pad(button)
        return
    if g.mode=="post" and g.modal=="" and button!=JOY_BUTTON_START:
        g.homing.pad(button)
        return
    if g.mode=="study" and g.modal=="" and button!=JOY_BUTTON_START:
        g.study.pad(button)
        return
    if g.mode=="kite" and g.modal=="" and button!=JOY_BUTTON_START:
        g.sands.pad(button)
        return
    if g.mode=="lantern" and g.modal=="" and button!=JOY_BUTTON_START:
        g.lantern.pad(button)
        return
    if g.modal=="map" and g.lantern.available() and button==JOY_BUTTON_RIGHT_STICK:
        g.lantern.guide()
        return
    if g.modal=="map" and g.fizz.available() and button==JOY_BUTTON_RIGHT_SHOULDER:
        g.fizz.guide()
        return
    if g.mode=="fountain" and g.modal=="" and button!=JOY_BUTTON_START:
        g.fizz.pad(button)
        return
    if g.mode=="petals" and g.modal=="" and button!=JOY_BUTTON_START:
        g.blooms.pad(button)
        return
    if g.mode=="cycle" and g.modal=="" and button!=JOY_BUTTON_START:
        if button==JOY_BUTTON_BACK:hidden=not hidden
        else:g.milk.pad(button)
        return
    if button==JOY_BUTTON_Y and g.modal=="map" and g.milk.offered():
        g.milk.fetch()
        return
    if g.mode=="supper" and g.modal=="" and button!=JOY_BUTTON_START:
        g.supper.pad(button)
        return
    if g.modal=="breakfast":
        match button:
            JOY_BUTTON_X:press(KEY_H);return
            JOY_BUTTON_Y:press(KEY_F);return
            JOY_BUTTON_RIGHT_SHOULDER:press(KEY_R);return
    if g.mode=="signet" and g.modal=="" and button!=JOY_BUTTON_START:
        g.seal.pad(button)
        return
    if g.mode=="counter" and g.modal=="":
        if g.skiff.active and button!=JOY_BUTTON_START:
            g.skiff.pad(button)
            return
        if g.taste.active:
            match button:
                JOY_BUTTON_X:press(KEY_SPACE);return
                JOY_BUTTON_Y:press(KEY_P);return
                JOY_BUTTON_RIGHT_SHOULDER:press(KEY_Q);return
                JOY_BUTTON_BACK:press(KEY_H);return
        elif button==JOY_BUTTON_LEFT_STICK:
            press(KEY_V)
            return
    if g.mode=="prep" and g.modal=="":
        if g.galley.mould.active and button!=JOY_BUTTON_START:
            g.galley.mould.pad(g,button)
            return
        if button==JOY_BUTTON_DPAD_UP and g.galley.mould.available(g):
            press(KEY_Q)
            return
        var knead=g.galley.handmade
        if knead.active and button!=JOY_BUTTON_START:
            if knead.state=="floret":knead.flowers.pad(g,button)
            elif button in [JOY_BUTTON_B,JOY_BUTTON_LEFT_SHOULDER]: knead.leave(g)
            elif button==JOY_BUTTON_Y: knead.advance(g)
            elif button==JOY_BUTTON_RIGHT_SHOULDER: knead.hand_mode(g)
            elif knead.state=="pick" and button in [JOY_BUTTON_A,JOY_BUTTON_X]:knead.choose(g,0 if button==JOY_BUTTON_A else 1)
            return
        if button==JOY_BUTTON_DPAD_DOWN and g.craft.tally.shown:
            press(KEY_F)
            return
        if g.craft.tally.arm>=0:
            if button==JOY_BUTTON_A:
                press(KEY_ENTER)
                return
            if button in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]:
                press(KEY_LEFT if button==JOY_BUTTON_DPAD_LEFT else KEY_RIGHT)
                return
        if button==JOY_BUTTON_RIGHT_STICK:
            knead.flowers.open(g)
            return
        if button==JOY_BUTTON_LEFT_STICK:
            knead.enter(g)
            return
    match button:
        JOY_BUTTON_B: g.back()
        JOY_BUTTON_START:
            if g.mode=="title": invoke("play")
            elif g.modal!="": g.back()
            else: g.panel("pause")
        JOY_BUTTON_A:
            if g.mode=="prep" and g.modal=="" and tab=="": quest.mixing(0)
            else: press(KEY_E)
        JOY_BUTTON_X:
            if g.mode=="title" and g.modal=="":press(KEY_C)
            elif g.mode=="photo" and g.modal=="":press(KEY_F)
            elif g.mode=="party" and g.fairs.season==3 and g.modal=="": g.fairs.key(KEY_X)
            elif g.mode=="prep" and g.modal=="" and tab=="": quest.mixing(1)
            else: press(KEY_SPACE)
        JOY_BUTTON_Y:
            if g.mode=="title" and g.modal=="":g.trips.open()
            elif g.mode=="depot" and g.modal=="" and book.wind_car:press(KEY_F)
            elif g.mode=="prep" and g.modal=="": quest.quit_prep()
            elif g.mode=="field" and g.modal=="": guide()
            elif g.mode in ["loft","sail","isle"] and g.modal=="": press(KEY_T)
            else: press(KEY_R)
        JOY_BUTTON_RIGHT_STICK:
            if g.mode=="photo" and g.modal=="":press(KEY_V)
            elif g.mode=="sail" and g.modal=="":press(KEY_F)
            elif g.mode=="isle" and g.modal=="":press(KEY_X)
            elif g.mode=="field" or g.modal=="map":press(KEY_O)
        JOY_BUTTON_LEFT_STICK:
            if g.mode=="photo" and g.modal=="":press(KEY_B)
            elif g.mode=="loft" and g.modal=="":press(KEY_I)
            elif g.mode in ["sail","isle"] and g.modal=="":press(KEY_M)
            elif g.mode=="field" and g.homing.boxes() and g.modal=="":g.homing.begin(g.homing.boxes())
            elif g.mode=="field" and g.patio.offered() and g.modal=="":g.patio.guide()
            elif g.mode=="field" and g.fairs.after_close() and g.modal=="": g.fairs.guide()
            elif g.mode=="field" and g.courier.offered() and g.modal=="": g.courier.guide()
            elif g.mode=="parcel" and g.modal=="": g.courier.key(KEY_Q)
        JOY_BUTTON_RIGHT_SHOULDER:
            if g.modal=="" and g.mode in ["photo","companion","sit","tea","shade","patio","tram","sail","isle","trunk","window","basket"]:press(KEY_Q)
            elif g.mode in ["loft","garden"] and g.modal=="": press(KEY_V)
            elif g.mode=="prep" and g.modal=="": g.craft.pair()
        JOY_BUTTON_LEFT_SHOULDER:
            if g.mode=="companion" and g.pal.front and g.modal=="":press(KEY_F)
            elif g.mode=="photo" and g.modal=="":press(KEY_C)
            elif g.mode=="patio" and g.modal=="":g.patio.undo()
            elif g.mode=="tea" and g.modal=="":press(KEY_F if g.tea.can_launch() else KEY_R)
            elif g.mode=="prep" and g.modal=="": quest.remove_bun()
            else: press(KEY_R)
        JOY_BUTTON_BACK: press(KEY_H if g.mode=="photo" and g.modal=="" else KEY_M)
        JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN:
            var step=-1 if button in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP] else 1
            if g.modal=="printing" or g.mode=="album" and g.modal=="":g.prints.choose(g.prints.selection+step)
            elif g.modal in ["banquet","breakfast","map"]:press([KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT][button-JOY_BUTTON_DPAD_UP])
            elif g.modal=="cargo" or (g.mode=="cater" and g.provisions.drawer and g.modal==""):press([KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT][button-JOY_BUTTON_DPAD_UP])
            elif g.modal!="" or g.mode in ["title","parcel"]: advance_tab(step)
            elif g.mode=="garden": yard.select(yard.selected+step)
            elif g.mode=="photo":g.moments.shift(step)
            elif g.mode=="party": g.fairs.key([KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT][button-JOY_BUTTON_DPAD_UP])
            elif g.mode in ["station","trunk","shelf","facade"]: press([KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT][button-JOY_BUTTON_DPAD_UP])
            elif g.mode=="cater": press(KEY_1 if step<0 else KEY_2)
            elif g.mode=="isle":press([KEY_1,KEY_2,KEY_3,KEY_N][button-JOY_BUTTON_DPAD_UP])
            elif g.mode=="sail":press([KEY_T,KEY_M,KEY_H,KEY_P][button-JOY_BUTTON_DPAD_UP])
            elif g.mode in ["patio","sluice","counter","chime","depot"]: press(KEY_LEFT if step<0 else KEY_RIGHT)
            elif g.mode=="field" and button==JOY_BUTTON_DPAD_DOWN and not g.scout.hint.is_empty():g.scout.request()
            else: press([KEY_B,KEY_C,KEY_G,KEY_P][button-JOY_BUTTON_DPAD_UP])
func card_shift(by):
    var list=book.views
    if list.is_empty(): return
    g.card=list[posmod(list.find(g.card)+by,list.size())]
func setting(name,by):
    match name:
        "deadzone":
            g.prefs[name]=clampf(snappedf(g.prefs[name]+.02*by,.02),.06,.38)
        "music","effects","dialogue","rumble":
            g.prefs[name]=clampf(snappedf(g.prefs[name]+.1*by,.1),.0,1.)
        "quality":
            g.prefs.quality=posmod(g.prefs.quality+by,3)
        "speed":
            g.prefs.speed=clampf(snappedf(g.prefs.speed+.2*by,.2),.4,2.)
        _:
            g.prefs[name]=not g.prefs[name]
    g.apply_prefs(true)
    if name=="rumble":
        controller.stop()
        controller.feel("try")
    sound.play("pat",-7.,1.17)
func invoke(h):
    var raw=h.split("@")
    var cmd=raw[0]
    var param=raw[1] if raw.size()>1 else ""
    var num=int(param)
    if g.modal!="options" or h!=tab or cmd not in ["setting","decrease","full"]:tab=""
    match cmd:
        "guestpause":
            if g.trips.live>=0 and not g.modal and contact.is_empty():g.panel("pause")
        "daypass":g.trips.open()
        "doorstep":g.film.doorstep.enter(g)
        "nextleaf":g.trips.flip()
        "stop":g.trips.select(num)
        "depart":g.trips.depart()
        "miniport":g.pocket.open()
        "box":g.pocket.act(param)
        "ticketcase":g.passage.open()
        "passage":g.passage.action(param)
        "play": g.play(not g.saved.is_empty())
        "new":
            if g.mode=="title": g.panel("reset")
        "reset":
            g.panel("")
            g.play(false)
        "exit":
            g.save_game(false)
            g.get_tree().quit()
        "title":
            g.save_game(false)
            g.get_tree().reload_current_scene()
        "flyfish":g.sands.command(param)
        "skiff":g.skiff.command(param)
        "crumb":
            match param:
                "try":g.taste.toggle()
                "serve":g.taste.leave()
                "fan":g.taste.puff()
                "pin":press(KEY_Q)
                "shoot":press(KEY_P)
                "hide":press(KEY_H)
        "homeward":g.homeward.open()
        "laneway":g.homeward.command(param)
        "parlour":g.salon.command(param)
        "postal":g.homing.command(param)
        "aqua":g.study.command(param)
        "winder":g.lantern.command(param)
        "spritz":g.fizz.command(param)
        "leaf":
            if g.film.keepsake.reading:g.film.keepsake.act()
        "back","skip","close": g.back()
        "next": g.film.advance()
        "listen_again":g.film.repeat_line()
        "interact": walk_or_talk()
        "luncheon":g.patio.guide()
        "cycle":g.milk.fetch()
        "rider":g.milk.command(param)
        "diner":g.supper.open()
        "supper":g.supper.command(param)
        "sample":g.supper.pick(g.supper.focus,num)
        "breakfast":
            if book.breakfast:g.panel("breakfast")
        "orderbook":g.supper.note.touch(param)
        "banquet":
            if book.dining:g.panel("banquet")
        "swap":g.patio.journal.change(int(num/4),num%4)
        "peak":g.patio.journal.next_best()
        "seatback":g.patio.journal.reset()
        "quiet":g.patio.journal.earlier()
        "models":g.patio.journal.view=not g.patio.journal.view
        "shapes":g.patio.journal.peek(num)
        "chair":g.patio.select(num)
        "lunchact":g.patio.action()
        "unsit":g.patio.undo()
        "seathelp":g.patio.key(KEY_R)
        "group":g.patio.next_view()
        "guide": guide()
        "courier": g.courier.guide()
        "visit": g.courier.change(num)
        "windturn": g.courier.key(KEY_E)
        "chirp": g.courier.key(KEY_SPACE)
        "peek": g.courier.key(KEY_R)
        "invite":
            if g.modal=="map": g.panel("")
            g.fairs.guide()
        "party": g.fairs.key(KEY_E)
        "again": g.fairs.key(KEY_R)
        "circlet": g.loft.chest.flowers()
        "festival_photo": g.picture()
        "gear_back": g.fairs.key(KEY_X)
        "gear_tip": g.fairs.key(KEY_R)
        "gear_clear": g.fairs.key(KEY_C)
        "station_walk":
            g.panel("")
            if g.mode=="field": quest.seek("platform"+param,true)
        "canal": g.voyage.visit()
        "squeeze":g.voyage.walk.soda.tap(num)
        "bench":g.provisions.serve(num)
        "packnow":g.provisions.key(KEY_E)
        "press_tool":
            if g.provisions.stage=="work":g.provisions.key(KEY_SPACE)
        "tally":g.provisions.key(KEY_B)
        "loadtest":ui.try_hold(Vector2i(num%4,num/4))
        "freightbook":
            if book.last_run:
                ui.sample_pair=Vector2i(-1,-1)
                g.panel("cargo")
        "fish":g.voyage.key(KEY_F)
        "stroke":g.voyage.sea.row()
        "skipper":g.voyage.key(KEY_T)
        "east":g.voyage.key(KEY_R)
        "cross":g.voyage.key(KEY_E)
        "harbor":g.voyage.key(KEY_M)
        "hideboat":g.voyage.key(KEY_H)
        "grove":g.voyage.walk.head_for(g.voyage.walk.SITES[num])
        "unload":g.voyage.walk.undo(num)
        "repair": g.tram.repair()
        "join": g.tram.link()
        "ride": g.tram.book_place(num)
        "signal": g.tram.ring()
        "forward": g.tram.change_view()
        "disembark": g.tram.jump()
        "attic": g.loft.go(param)
        "souvenir": g.loft.gifts.select(num,true)
        "fiddle": g.loft.gifts.take()
        "look_left": g.loft.gifts.turn(Vector2(-82.,.0))
        "look_right": g.loft.gifts.turn(Vector2(82.,.0))
        "dress": g.loft.chest.fit(num)
        "room_use": g.loft.near()
        "price": g.loft.rail.select(num)
        "add": g.loft.rail.adjust(num,1)
        "sub": g.loft.rail.adjust(num,-1)
        "train": g.loft.rail.dispatch()
        "advice": g.loft.rail.offer_help()
        "hint": quest.seek("",false,false)
        "centre": lens.centre()
        "hang":g.picture(true)
        "print":g.prints.choose(num)
        "frame":g.prints.choose(g.prints.selection+num)
        "inspect":g.prints.magnify()
        "attach":g.prints.mount()
        "copy":g.prints.copy_photo()
        "portrait":g.moments.front()
        "pose":g.moments.shift(num if num else 1)
        "subject":g.moments.finder.switch()
        "iris":g.moments.iris.shift(g)
        "still":g.moments.finder.hold()
        "findit":g.scout.request()
        "florist":g.blooms.act(param)
        "chop":g.seal.button(param)
        "shelter":g.cove.choose(num)
        "movein":g.cove.press(KEY_E,-1)
        "unshade":g.cove.press(KEY_R,-1)
        "cat": follow_cat()
        "seeds": g.birds.invite()
        "capture": g.picture()
        "caress": g.pal.stroke_more()
        "liftcat": g.pal.invite()
        "catcam": g.pal.portrait()
        "blink":g.pal.blink()
        "zoom-in": resize_view(-.76)
        "zoom-out": resize_view(.76)
        "hide": hidden=not hidden
        "photo": photo()
        "gather_honey": g.bees.turn()
        "teagarden": g.tea.by_the_sea()
        "pour": g.tea.act()
        "toast": g.tea.reply()
        "teasail": g.tea.launch()
        "clear_tea": hidden=true
        "garden": garden()
        "options","help","pause","ledger","map","sleep": g.panel(cmd)
        "setting": setting(param,1)
        "decrease": setting(param,-1)
        "full": full_screen()
        "save":
            if g.trips.live>=0:
                g.trips.open()
                return
            g.save_game()
            if not g.saved_error: g.tell("今天的事，都写进日记了。",1.76)
        "map_clean":ui.folio.toggle()
        "map_flag":ui.folio.go()
        "map_clear":ui.folio.clear()
        "itinerary":
            g.panel("")
            guide()
        "place":
            g.panel("")
            if param=="parlour":g.salon.guide()
            else:quest.seek(param,param in ["pigeon","postoffice","fair","say_lan","say_gu","tide","petals","fountain","lantern","kite"])
        "wind":
            g.panel("")
            g.air.choose(num)
        "sail": g.air.toggle()
        "peel":g.air.swap_peel()
        "stack":
            g.memo=4*int(g.memo/4)+4
            if g.memo>=book.letters.size(): g.memo=0
            sound.play("letter",-4.)
        "try": ui.select_mix(num)
        "honeybook":
            ui.sample_mask=book.poured
            ui.sample_top=false
            ui.flutter=-1
            g.panel("honeybook")
        "taste": ui.taste(num)
        "memento":
            ui.sample_mask=book.poured
            ui.flutter=-1
            sound.play("letter",-4.8)
        "maximum":
            ui.sample_top=not ui.sample_top
            sound.play("letter",-4.2)
        "tickets":
            ui.ticket=posmod(book.day-1,5)
            for k in 5:
                if book.departures&(1<<ui.ticket): break
                ui.ticket=posmod(ui.ticket-1,5)
            g.panel("tickets")
        "ticket":
            ui.ticket=num
            sound.play("letter",-5.)
        "mailing":
            ui.postage_index=clampi(num,0,3)
            sound.play("letter",-5.)
        "compare":
            ui.compare=not ui.compare
            sound.play("letter",-5.1)
        "stamp_view":g.moments.read_stamp()
        "read":
            g.memo=num
            g.panel("mail")
        "page":
            g.page=num
            sound.play("letter",-5.)
        "mail":
            g.memo=posmod(g.memo+num,maxi(1,book.letters.size()))
            sound.play("letter",-5.)
        "card":
            g.card=num
            g.panel("card")
            g.parent_menu="ledger"
        "turn": card_shift(num)
        "start_day": g.start_day()
        "gate": quest.rotate_gate(num)
        "mould":g.galley.mould.mount(g)
        "mould_prev","mould_next","mould_back","mould_pin","mould_go":g.galley.mould.command(g,cmd)
        "frills":g.galley.handmade.flowers.open(g)
        "floret":
            if g.galley.handmade.state=="floret":g.galley.handmade.flowers.command(g,param)
        "knead":g.galley.handmade.enter(g)
        "finishknead":g.galley.handmade.advance(g)
        "handmode":g.galley.handmade.hand_mode(g)
        "mix": quest.mixing(num)
        "shutters": g.craft.tally.inspect(g)
        "pair": g.craft.pair()
        "undo": quest.remove_bun()
        "pack": quest.quit_prep()
        "sell": quest.serve(num)
        "glaze": g.glaze.begin()
        "swirl": g.glaze.confirm()
        "pattern": g.glaze.choose(num)
        "rewind": g.glaze.redo()
        "sort": quest.remove_bun(num)
        "dressing": g.dress.open()
        "fitting": g.dress.select_part(num)
        "blind": g.dress.switch(num)
        "look": g.dress.cycle()
        "adopt": g.dress.adopt()
        "select": yard.select(num)
        "plant": plant()
        "rotate": yard.rotate()
        "remove": reclaim()

