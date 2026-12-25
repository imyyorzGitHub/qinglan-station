extends "res://systems/lights_out.gd"
## The table is the input surface. A tap, a drag from a physical lamp
## and one key on the keyboard all produce the same journey on foot.
const VIEW=["整张桌子","从上面看","跟着小满"]
const GROUP=["全家福","平视","桌上的花","麦粒"]
const FRAME=Vector3(-4.193,1.67,1.98)
var finger=-1
var turn=-1
var last=Vector2.ZERO
var start=Vector2.ZERO
var source=""
var pressed=""
var travel=false
var dragging=false
var moving=false
var hand_at=Vector2.ZERO
var pad_focus=false
var inspect_slot=1
var virtual=-1
var aim=Vector2.ZERO
var corner=Vector2.ZERO

func reset_input():
    finger=-1
    turn=-1
    virtual=-1
    hand_at=Vector2.ZERO
    aim=Vector2.ZERO
    corner=Vector2.ZERO
    desired_lamp=-1
    dragging=false
    travel=false
    moving=false
    source=""
    pressed=""
    sight=-1
    preview=-1
    direction=Vector2.ZERO
    pad_focus=false

func tick(dt):
    var h=g.hands
    if phase in ["play","picture","decor"]:h.camera_controls(dt)
    direction=Vector2.ZERO
    sprint=false
    if phase=="play":
        var keys=Vector2(float(h.key(KEY_D))-float(h.key(KEY_A)),float(h.key(KEY_S))-float(h.key(KEY_W)))
        direction=(keys+aim+h.axis(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)).limit_length()
        if direction.length_squared()>.016:
            direction=direction.rotated(-shot.yaw)
            pad_focus=false
            sight=-1
        if h.pad and sight<0 and preview<0 and not in_transit():
            # In manual mode A uses the nearest ring. Show its number
            # before the first button press, even while lining up on foot.
            if not focused or not pad_focus or direction.length_squared()>.016:
                focus=nearest()
                focused=true
                pad_focus=true
        sprint=h.key(KEY_SHIFT) or aim.length()>.889
    super.tick(dt)

func adjust(delta):
    if not phase in ["play","picture","decor"]:return
    angle=clampf(angle+delta.x,-.642,.642)
    tilt=clampf(tilt-delta.y,-.256,.289)

func magnify(distance):
    if phase in ["play","picture","decor"]:
        zoom=clampf(zoom+distance*.153,-.396,.191)

func view_next():
    if not phase in ["play","picture","decor"]:return
    var k=(view+1)%(4 if phase=="picture" else 3)
    reset_view()
    if phase=="decor":
        fabric=posmod(fabric+1,3)
    else:
        view=k
        whisper(GROUP[k] if phase=="picture" else VIEW[k],1.291)
    g.sound.play("focus",-2.183,.878+.093*k)

func seat_view(by):
    if not stable():return
    focused=false
    preview=-1
    for i in 8:
        var probe=posmod((sight if sight>=0 else -1 if by>0 else 0)+(i+1)*by,8)
        if story_ready(probe):
            sight=probe
            pad_focus=true
            g.sound.play("pat",-3.82,1.26)
            return
    whisper("灯亮起来，客人就来了。")

func nearest():
    var best=INF
    var index=0
    for i in 9:
        var distance=Walk.loc(v.position).distance_to(Plan.PADS[i])
        if distance<best:
            best=distance
            index=i
    return index

func go_pad(by):
    if phase!="play":return
    var start_index=focus if focused else preview if preview>=0 else nearest()
    var u=Plan.PADS[start_index]
    var k=-1
    var best=INF
    for i in 9:
        var dir=(Plan.PADS[i]-u).rotated(shot.yaw)
        var cos1=dir.normalized().dot(by)
        if cos1<.391:continue
        var value=dir.length()+2.791*(1.-cos1)
        if value<best:
            k=i
            best=value
    if k<0:
        var ahead=by.x if by.x else by.y*(-1 if start_index<4 else 1)
        k=posmod(start_index+int(ahead),9)
    focus=k
    sight=-1
    focused=true
    pad_focus=true
    preview=-1
    g.sound.play("switch",-4.78,.917+.035*focus)

func back():
    g.hands.hidden=false
    if not active:return
    reset_input()
    match phase:
        "memory","welcome":skip()
        "finish","rollcall":skip()
        "frame":picture_frame()
        "notes":notes()
        "decor":return_to_floor()
        "play":
            if loaded():recover()
            else:leave()
        "picture":leave()
        _:leave()

func press(code):
    if not active or g.taking_picture:return
    var ok=code in [KEY_ENTER,KEY_KP_ENTER,KEY_E,KEY_SPACE]
    var less=code in [KEY_LEFT,KEY_A]
    var more=code in [KEY_RIGHT,KEY_D]
    var motion=int(more)-int(less)
    var down_key=code in [KEY_DOWN,KEY_S]
    var up_key=code in [KEY_UP,KEY_W]
    var sway=int(down_key)-int(up_key)
    var num=code-KEY_1 if code>=KEY_1 and code<=KEY_9 else -1
    var h=g.hands
    if code==KEY_H:
        h.hidden=not h.hidden
        return
    if code==KEY_P:
        g.picture()
        return
    if code==KEY_Q:
        g.picture(true)
        return
    if code==KEY_ESCAPE:
        back()
        return
    if code==KEY_B:
        if phase!="notes":inspect_slot=preview if preview>=0 else focus
        notes()
        return
    if code==KEY_V:
        view_next()
        return
    if speech:
        if code==KEY_T:skip()
        elif ok:advance()
        return
    match phase:
        "play":
            if num>=0:
                sight=-1
                pad_focus=true
                preview=-1
                select(num)
            elif ok:
                if sight>=0 and stable():remember(sight)
                elif pad_focus and focused:select(focus)
                elif preview>=0:select(preview)
                else:select(nearest())
            elif code in [KEY_LEFT,KEY_UP,KEY_RIGHT,KEY_DOWN]:go_pad(Vector2(motion,sway))
            elif code in [KEY_Z,KEY_BACKSPACE]:reverse()
            elif code in [KEY_0,KEY_KP_0]:take_from_rack()
            elif code==KEY_T:assist()
            elif code==KEY_R:dress()
            elif code==KEY_F:summon()
            elif code==KEY_C:seat_view(1)
            elif code==KEY_X:picture_frame()
            elif code==KEY_G:leave(false,true)
        "decor":
            if num>=0 and num<4:swatch(fabric,num)
            elif sway:fabric=posmod(fabric+sway,3)
            elif motion:swatch(fabric,b.woven[fabric]+motion)
            elif ok or code==KEY_R:return_to_floor()
        "notes":
            if num>=0 and sheet==0:inspect_slot=num
            elif sway and sheet==0:inspect_slot=posmod(inspect_slot+sway,9)
            elif motion or sway or code==KEY_R:
                sheet=1-sheet
                g.sound.play("notepaper",-3.9,1.107)
            elif ok:notes()
        "frame":
            if ok or code==KEY_X:picture_frame()
        "picture":
            if ok:hang()
            elif code==KEY_F:pose()
            elif code==KEY_C:kitten.beckon()
            elif num>=0 and num<4:pose(num)
            elif code==KEY_X:picture_frame()
            elif code==KEY_G:leave(false,true)
            elif motion:pose(posmod(posture+motion,4))
            elif sway:view_next()

func project(point):
    var place=room.root.to_global(point)
    var eye=g.lens.cam
    return Vector2(-1888.,-1888.) if eye.is_position_behind(place) else eye.unproject_position(place)

func pad_screen(i):
    return project(Plan.xyz(Plan.PADS[i],Plan.BRASS+.013))

func lamp_screen(i):
    return project(s.lamps[i].position+Y*.176)

func bell_screen():
    return project(s.STAND+s.BELL)

func seat_screen(i):
    return project(Plan.xyz(Plan.CUPS[i],Plan.TRAY+.139))

func scale_at(p):
    var centre=project(p)
    var beside=project(p+room.root.global_basis.inverse()*g.lens.cam.global_basis.x)
    return centre.distance_to(beside)

func tag_at(p,lamps_only=false):
    if phase!="play":return ""
    var best=INF
    var tag=""
    var scale1=scale_at(Vector3(.0,.816,.0))
    var thumb=clampf(39.*g.get_viewport().get_visible_rect().size.y/900.,25.,52.)
    for k in 9:
        var center=pad_screen(k)
        var j=b.tealights.find(k)
        var radius=maxf(thumb,scale1*.251)
        var d=p.distance_to(center)/radius
        if j>=0 and j!=host.hand:
            var top=lamp_screen(j)
            d=minf(d,p.distance_to(top)/(radius*1.09))
        if d<=1. and d<best:
            best=d
            tag="pad"+str(k)
    if tag!="":
        if lamps_only or best<.067:return tag
        # A short table can project an occupied pad over a cup behind it.
        # Break ambiguous touches by proximity to the visible centre.
        var local_area=maxf(thumb,scale1*.266)
        for j in 8:
            var dist=minf(p.distance_to(seat_screen(j)),p.distance_to(project(s.keeps[j].position+Y*.051)))
            if dist<best*local_area:
                tag="guest"+str(j)
                best=dist/local_area
        return tag
    best=INF
    if solved and p.distance_to(bell_screen())<maxf(thumb,scale1*.223):return "ring"
    for j in 3:
        if b.tealights[j]>=0 or j==host.hand:continue
        var d=p.distance_to(lamp_screen(j))
        if d<maxf(thumb,scale1*.282) and d<best:
            tag="lamp"+str(j)
            best=d
    if tag!="":return tag
    if p.distance_to(project(s.STAND+Y*.466))<maxf(thumb,scale1*.751):return "rack"
    if lamps_only:return ""
    if p.distance_to(project(FRAME))<maxf(thumb,scale1*.517):return "frame"
    for j in 8:
        var guest=members[j]
        var seat=seat_screen(j)
        var dist=minf(p.distance_to(seat),p.distance_to(project(s.keeps[j].position+Y*.051)))
        if j!=7 and guest.v.visible:
            var centre=project(person(j))
            var base=project(guest.v.position+Y*.539)
            var hit=Geometry2D.get_closest_point_to_segment(p,base,centre)
            dist=minf(dist,p.distance_to(hit))
        if dist<maxf(thumb,scale1*.288) and dist<best:
            best=dist
            tag="guest"+str(j)
    return tag

func hover(p,tag=""):
    if phase!="play" or finger>=0 or g.hands.hidden:return
    var key=tag_at(p) if tag=="" else ""
    preview=int(key[-1]) if key.begins_with("pad") else -1
    sight=int(key[-1]) if key.begins_with("guest") else -1
    if preview>=0 or sight>=0:focused=false
    if key!="":pad_focus=false

# On the table a small amber shadow shows which lights this move
# gives up. Never count light still supplied by another lantern.
func prediction_base():
    if dragging and host.hand<0 and desired_lamp>=0 and preview>=0 and preview not in Plan.occupied(b.tealights,desired_lamp):
        return Plan.cover(Plan.occupied(b.tealights,desired_lamp))
    return s.hot

func shadowed():
    if phase!="play" or sight>=0 or solved and not dragging and not loaded():return 0
    if not dragging and host.hand<0 and (preview<0 or not g.prefs.hints):return 0
    var slot=chosen()
    var lamp=host.hand if host.hand>=0 else desired_lamp
    if lamp<0 and not loaded() and slot>=0:lamp=b.tealights.find(slot)
    if lamp<0 or b.tealights[lamp]<0:return 0
    var into=-1
    if host.hand>=0 or dragging:
        if slot>=0 and slot not in Plan.occupied(b.tealights,lamp):into=slot
        elif slot>=0:return 0
    return Plan.cover(b.tealights)&(~Plan.promise(b.tealights,lamp,into))

func key_from(key):
    if key.begins_with("lamp"):return int(key[-1])
    if key.begins_with("pad"):return b.tealights.find(int(key[-1]))
    if key=="rack":return free_lamp()
    return -1

func down(i,p,alt,h):
    if h!="":return false
    if alt or finger>=0:
        if turn>=0:return false
        turn=i
        last=p
        return true
    if g.touch and phase=="play" and not alt and virtual==-1 and p.distance_to(Vector2(134.,g.ui.H-167.))<88.:
        virtual=i
        corner=Vector2(134.,g.ui.H-167.)
        aim=((p-corner)/64.).limit_length()
        return true
    finger=i
    start=p
    hand_at=p
    travel=false
    dragging=false
    source=tag_at(p)
    pressed=phase
    if source.begins_with("pad"):preview=int(source[-1])
    return true

func drag(i,p,passed):
    if i==virtual:
        aim=((p-corner)/64.).limit_length()
        return
    if i==turn:
        g.hands.mouse_look(p-last)
        last=p
        return
    if i!=finger:return
    var delta=p-hand_at
    hand_at=p
    travel=travel or passed
    if not travel or pressed!=phase:return
    var index=key_from(source)
    if phase=="play" and not in_transit() and (index>=0 or host.hand>=0):
        dragging=true
        var key=tag_at(p,true)
        preview=int(key[-1]) if key.begins_with("pad") else -1
        desired_lamp=host.hand if host.hand>=0 else index
    elif phase in ["play","picture","decor"]:
        g.hands.mouse_look(delta)

func floor_place(p):
    var lens=g.lens.cam
    var origin=room.root.to_local(lens.project_ray_origin(p))
    var ray=room.root.global_basis.inverse()*lens.project_ray_normal(p)
    if ray.y>-.0001:return
    var q=origin-ray*origin.y/ray.y
    if absf(q.x)<=1.87 and q.z>=-.794 and q.z<3.073:
        host.move(Walk.loc(q))
        pad_focus=false
        focused=false

func up(i,p,cancelled=false):
    if i==virtual:
        aim=Vector2.ZERO
        virtual=-1
        return
    if i==turn:
        turn=-1
        return
    if i!=finger:return
    finger=-1
    var key=source
    var selected=key_from(key)
    var asking=dragging
    desired_lamp=-1
    dragging=false
    source=""
    sight=-1
    preview=-1
    if cancelled or pressed!=phase:return
    if asking:
        if in_transit():return
        var there=tag_at(p,true)
        if host.hand>=0:selected=host.hand
        if selected<0:return
        if there.begins_with("pad"):
            var slot=int(there[-1])
            if slot!=b.tealights[selected] or host.hand>=0:
                move_lamp(selected,slot)
        elif (there.begins_with("lamp") or there=="rack") and b.tealights[selected]>=0:
            move_lamp(selected,-1)
        return
    if travel:return
    if speech:
        advance()
        return
    if phase=="picture":
        if p.distance_to(project(kitten.eye()))<102.:kitten.beckon()
        else:g.hands.hidden=not g.hands.hidden
        return
    if phase=="frame":
        picture_frame()
        return
    if phase!="play":return
    if key=="ring":summon()
    elif key=="frame":picture_frame()
    elif key=="rack":take_from_rack()
    elif key.begins_with("pad"):select(int(key[-1]))
    elif key.begins_with("lamp"):take_from_rack(int(key[-1]))
    elif key.begins_with("guest"):remember(int(key[-1]))
    elif not loaded():floor_place(p)

func pad(button):
    match button:
        JOY_BUTTON_A:press(KEY_E)
        JOY_BUTTON_B:back()
        JOY_BUTTON_X:press(KEY_F)
        JOY_BUTTON_Y:press(KEY_C if phase=="picture" else KEY_T)
        JOY_BUTTON_RIGHT_SHOULDER:press(KEY_Q if phase=="picture" else KEY_R)
        JOY_BUTTON_LEFT_SHOULDER:press(KEY_C if phase=="picture" else KEY_Z)
        JOY_BUTTON_LEFT_STICK:press(KEY_C if phase=="play" else KEY_B)
        JOY_BUTTON_RIGHT_STICK:press(KEY_V)
        JOY_BUTTON_BACK:press(KEY_B if phase in ["play","notes"] and not g.hands.hidden else KEY_H)
        JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT:
            press([KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT][button-JOY_BUTTON_DPAD_UP])

func command(key):
    if key=="guide":
        guide()
        return
    if not active:return
    if key=="back":
        back()
        return
    if key=="leave":
        leave()
        return
    if key.begins_with("lookat"):
        inspect_slot=int(key[-1])
        g.sound.play("pat",-1.69,1.116)
        return
    if key.begins_with("fabric"):
        fabric=int(key[-1])
        return
    if key.begins_with("colour"):
        swatch(int(key[-2]),int(key[-1]))
        return
    var codes={"ok":KEY_E,"ring":KEY_F,"gesture":KEY_F,"pose":KEY_F,"hint":KEY_T,"skip":KEY_T,"view":KEY_V,
        "undo":KEY_Z,"talk":KEY_C,"book":KEY_B,"loft":KEY_G,"look":KEY_X,"photo":KEY_P,"keep":KEY_Q,
        "hide":KEY_H,"cloth":KEY_R,"flip":KEY_RIGHT,"rack":KEY_0}
    if key in codes:press(codes[key])
