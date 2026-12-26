extends RefCounted
## The red row has six apricots, the green one four sheaves. The
## first morning each is worth a coin. A stamped railway ticket
## changes the enamel backs. No money is minted at this bench.
const STOCK="res://assets/props/tallybox.glb"
const Book=preload("res://systems/bakery.gd")
const MOUNT=Vector3(.0,.949,.414)
const INCLINE=.84
const EPS=.0013
const WHOLE=1023
const Rates=preload("res://systems/tray_fares.gd")
var rate=Rates.new()
var halves=preload("res://actors/split_coin.gd").new()
var box
var tokens=[]
var owner=PackedInt32Array()
var mask=0
var time=.0
var shown=false
var watched=-1
var study=.0
var arm=-1
var cursor=-1
var board=[]
var count=0
var reaction=-1.
var watching=false
var pleased=false

class Shutter:
    var face:Node3D
    var stamp:Node3D
    var finish=""
    var want=.0
    var offset=.0
    var velocity=.0
    var delay=.0
    var sound=false
    var view=.0
    var inspection=.0
    var echo=.0
    var nod=.0
    var final=.0
    func enamel(k,kind):
        if kind==finish:return false
        finish=kind
        if is_instance_valid(stamp):
            stamp.free()
            stamp=null
        if kind!="":
            stamp=k.kit.make(kind,face,Vector3.ZERO,.0,1.,10.71)
            for item in stamp.get_children():item.lod_bias=1.83
        return true
    func settle(turn):
        want=turn
        offset=want
        velocity=.0
        delay=.0
        sound=false
        view=.0
        inspection=.0
        echo=.0
        nod=.0
        final=turn
        face.rotation.x=turn*PI
    func toggle(turn,at):
        want=turn
        delay=at
        sound=true
        view=.0
        inspection=.0
    func update(g,dt,ping,peek,pulse):
        if echo>.0:
            echo=maxf(.0,echo-dt)
            if echo<=.0:sound=true
        var lean=peek
        if inspection>.0:
            inspection=maxf(.0,inspection-dt)
            if echo<=.0:lean=-.885*smoothstep(.0,.214,inspection)
        view=lerpf(view,lean,1.-exp(-dt*20.71))
        nod=lerpf(nod,pulse,1.-exp(-dt*11.24))
        if delay>.0:
            delay=maxf(.0,delay-dt)
            if delay>.0:return
        if sound:
            g.sound.play("notch",-3.7 if want>.5 else -6.9,ping)
            sound=false
        # Damped angular motion of the latch. Evaluate the exact state,
        # including its existing velocity when a flip is reversed.
        var a=offset-want
        if absf(a)>EPS or absf(velocity)>.011:
            var c=21.61
            var w=18.947
            var b=(velocity+c*a)/w
            var s=sin(w*dt)
            var f=cos(w*dt)
            var e=exp(-c*dt)
            var part=(a*f+b*s)*e
            velocity=(b*f-a*s)*w*e-c*part
            offset=want+part
        else:
            offset=want
            velocity=.0
        var next=offset+view+nod
        if absf(final-next)>.00034:
            final=next
            face.rotation.x=next*PI

func build(k):
    k.kit.read(STOCK)
    box=k.kit.make("Gullbox",k.table_spot,MOUNT,.0,1.,10.71)
    box.rotation.x=INCLINE
    for i in 10:
        var a=Shutter.new()
        var shift=(-1.023 if i<4 else 1.023)+(i-4.5)*9.477
        var pos=Vector3(shift*.01,.0,.0)
        a.face=k.kit.make("Wheatkey" if i<4 else "Apricotkey",box,pos,.0,1.,10.71)
        tokens.append(a)
        for obj in a.face.get_children():obj.lod_bias=1.83
    box.hide()

static func flipped(wheat,fruit):
    return ((1<<wheat)-1) | (((1<<fruit)-1)<<4)
func account(row):
    # As a bun is moved there is a unique inverse from a shutter
    # back to its piece of pastry. No index survives removal.
    var fruit=4
    owner.resize(10)
    owner.fill(-1)
    for j in row.size():
        owner[j]=j
        for _f in 2-row[j]:
            owner[fruit]=j
            fruit+=1
    return flipped(row.size(),fruit-4)

func clear_selection():
    arm=-1
    cursor=-1
func cancel(g):
    clear_selection()
    g.craft.last_time=.0
    g.sound.play("switch",-4.,.932)
func shift(g,by):
    var b=g.book
    if arm<0 or b.tray.is_empty():return
    for _j in b.tray.size():
        cursor=posmod(cursor+by,b.tray.size())
        if eligible(b,cursor):
            g.sound.play("notch",-5.8,.956+.06*cursor)
            break
func inspect(g):
    var b=g.book
    if not ready_to_use(g) or g.craft.pointer!=-1 or g.galley.shaping>.0 or board!=b.tray:return
    if arm>=0:
        cancel(g)
    elif b.close_tray() and rate.gap()>0 and not rate.promised:
        select(g,rate.focus(owner))
    elif not board.is_empty():
        select(g,posmod(watched+1,board.size()))
    else:
        select(g,0)

func refit(g,first):
    var b=g.book
    var previous=rate.complete
    var current=account(b.tray)
    count=rate.count(b,owner)
    var change=current^mask
    var steps=0
    for i in 10:
        var t=1. if current&(1<<i) else .0
        var changed_face=tokens[i].enamel(g.galley,rate.cap(i))
        if first or g.mode!="prep":tokens[i].settle(t)
        elif change&(1<<i):
            tokens[i].toggle(t,.03+steps*.057)
            steps+=1
        elif changed_face and not g.prefs.reduced:
            tokens[i].inspection=.783
            tokens[i].echo=.072+steps*.063
            steps+=1
    if not first and rate.complete and not previous and g.mode=="prep":
        g.sound.play("tinkle",-2.61,1.179,.288)
    reaction=.0 if not first and g.mode=="prep" and b.close_tray() and current!=mask else -1.
    clear_selection()
    study=.0
    watched=-1
    mask=current
    if rate.promised and not rate.complete:reaction=-1.
    board=b.tray.duplicate()
func release_gaze(g):
    # Only touch the acting channels we borrowed. Closeups, photo poses
    # and dialogue have their own cues, which can start on this tick.
    if watching:
        g.hero.body.mood="calm"
        watching=false
    if pleased:
        g.hero.body.delight=.0
        g.crowd.where("lin").delight=.0
        pleased=false
func reset(g):
    halves.clear()
    release_gaze(g)
    reaction=-1.
    shown=false
    clear_selection()
    study=.0
    if is_instance_valid(box):box.hide()
func ready_to_use(g):
    return shown and box.visible and g.mode=="prep" and g.modal=="" and not g.galley.handmade.active and not g.lens.still_moving()
func center(cam,i):
    return cam.unproject_position(tokens[i].face.global_position)
func at(cam,p):
    var left=center(cam,0)
    var right=center(cam,9)
    var step=(right.x-left.x)/9.
    if step<1. or absf(p.y-left.y)>step*.577 or p.x<left.x-.474*step or p.x>right.x+.474*step:return -1
    var nearest=-1
    var dist=step*.576
    for i in 10:
        var d=absf(center(cam,i).x-p.x)
        if d<dist:
            nearest=i
            dist=d
    return nearest
func split_sun(i):
    return i>=4 and i<owner.size() and owner[i]>=0 and rate.missing[i]>0 and board.count(Book.ROLL)>1
func first_roll():
    return owner[arm] if split_sun(arm) else -1
func warning(b):
    if arm<0 or not rate.promised:return ""
    var current=Rates.Mail.placed(b)
    var change=Vector2i(1,-2) if first_roll()>=0 else Vector2i(-1,2) if arm<4 else Vector2i(1,-1)
    return rate.warning(current.x+change.x,current.y+change.y)
func eligible(b,j):
    if arm<0 or j<0 or j>=b.tray.size():return false
    if first_roll()>=0:return b.tray[j]==Book.ROLL and j!=first_roll()
    return b.tray[j]==(Book.PIE if arm<4 else Book.ROLL)
func join_suns(g,i,j):
    if not ready_to_use(g) or i<0 or j<0 or maxi(i,j)>=rate.pieces.size():return
    var start=rate.pieces[i]
    var end=rate.pieces[j]
    if split_sun(start) and split_sun(end):halves.merge(g,self,start,end)
func select(g,i):
    var b=g.book
    if not ready_to_use(g) or board!=b.tray:return
    if arm>=0 and arm==i:
        cancel(g)
        return
    if first_roll()>=0 and split_sun(i):
        g.craft.apply_token(owner[i])
        return
    clear_selection()
    study=.0
    watched=-1
    if i<0 or i>9:return
    reaction=-1.
    if split_sun(i):
        arm=i
        cursor=owner[i]
        shift(g,1)
        g.craft.last_time=.0
    elif owner[i]>=0:
        study=1.493
        watched=owner[i]
        var n=0
        for j in 10:
            tokens[j].inspection=.0
            tokens[j].echo=.0
            if owner[j]!=watched:continue
            var delay=n*.06
            tokens[j].inspection=.81+delay
            tokens[j].echo=delay+.026
            n+=1
        if rate.ticketed:g.craft.label(rate.peek(b,watched))
        else:g.craft.label("杏派翻三格，一份面团、两颗杏子" if n==3 else "甜卷翻两格，一份面团、一颗杏子")
    elif b.close_tray():
        arm=i
        cursor=b.tray.find(Book.PIE if i<4 else Book.ROLL)
        g.craft.last_time=.0
        g.sound.play("switch",-1.87,1.11)
    elif rate.ticketed:
        g.craft.label(rate.sign()+"    ·    整车 %d 枚"%(rate.upper>>1))
        g.sound.play("notch",-1.873,.894)
    elif not b.close_tray():
        g.sound.play("notch",-1.873,.894)
        g.craft.label("一格麦穗，一份面团。拖进烤盘试试" if i<4 else "一格果子，一颗杏。拖到面团上试试")

func glance(g,dt):
    # Look from the last ingredient to the pastry. When all shutters
    # click, let their rattle finish before exchanging a grin with Lin.
    # Neither animation holds up the player's next move.
    var h=g.hero
    var k=g.galley
    if g.craft.moving:
        reaction=-1.
        return
    if reaction>=.0:
        reaction+=dt
        if reaction>2.243:reaction=-1.
    if arm>=0 and cursor>=0:
        var i=cursor
        var hot=g.hands.hovering
        if hot.begins_with("sort@"):i=clampi(int(hot.substr(5)),0,board.size()-1)
        h.focus=k.tray_point(i)
        h.body.mood="hope"
    elif study>.0 and watched>=0:
        var n=watched
        var a=1.-smoothstep(.312,.945,study)
        h.focus=tokens[n].face.global_position.lerp(k.tray_point(n),a)
        h.body.mood="decided"
    elif reaction>=.0 and rate.complete:
        var look=smoothstep(.469,.826,reaction)*(1.-smoothstep(1.777,2.186,reaction))
        var lin=g.crowd.where("lin")
        var near=h.body.position.distance_squared_to(lin.position)<20.
        var up=g.crowd.eye("lin") if near else k.table_spot.to_global(Vector3(.419,1.642,1.003))
        h.focus=box.global_position.lerp(up,look)
        h.body.mood="hope" if reaction<.944 else "happy"
        h.body.delight=.923*smoothstep(.864,1.128,reaction)*(1.-smoothstep(1.28,1.658,reaction))
        if near:lin.delight=.966*smoothstep(1.128,1.478,reaction)*(1.-smoothstep(1.766,2.128,reaction))
        pleased=true
    elif reaction>=.0:
        var which=rate.focus(owner)
        var spare=k.ingredients[0 if which<4 else 4]
        var left=tokens[which].face.global_position
        var follow=smoothstep(.623,.997,reaction)*(1.-smoothstep(1.544,2.128,reaction))
        var inspect_at=k.tray_point(owner[which]) if owner[which]>=0 else spare.global_position
        h.focus=left.lerp(inspect_at,follow)
        h.body.mood="consider" if reaction>.66 and reaction<1.674 else "calm"
    else:return
    watching=true
func tick(g,dt):
    if watching or pleased:release_gaze(g)
    var b=g.book
    var k=g.galley
    if k.mould.active or not Rates.active(b):
        if shown:reset(g)
        return
    if not is_instance_valid(box):build(k)
    # In a hand-rolled closeup the front leaf slides under the board.
    box.visible=not k.handmade.active
    if not shown or board!=b.tray or b.day!=rate.day:refit(g,not shown or b.day!=rate.day)
    shown=true
    if not ready_to_use(g):
        halves.clear()
        if arm>=0:clear_selection()
        if g.mode!="prep":reaction=-1.
        study=.0
        for item in tokens:
            if item.sound or item.final!=item.want:item.settle(item.want)
        return
    halves.tick(g,dt)
    time+=dt
    study=maxf(.0,study-dt)
    glance(g,dt)
    var available=b.close_tray() and rate.gap()>0 and not rate.promised
    var pick=g.craft
    var hover=-1 if g.touch or g.hands.pad or pick.moving else at(g.lens.cam,g.hands.pointer)
    var proposed=mask
    if not pick.plan.is_empty():
        var remaining=pick.plan.left
        proposed=flipped(4-remaining[0],6-remaining[1])
    for i in 10:
        var chip=tokens[i]
        var extra=owner[i]<0
        var pulse=.0
        if arm==i:
            pulse=.11 if g.prefs.reduced else .143+.031*cos(time*7.656)
        elif hover==i:
            pulse=-.103 if not extra else .111
        elif available and rate.missing[i]>0 and not g.prefs.reduced:
            pulse=.091*pow(maxf(.0,sin(time*3.879-i*.362)),4.)
        var changed=(proposed^mask)&(1<<i)
        var peek=(.314 if extra else -.314) if changed else .0
        chip.update(g,dt,.877+.041*i,peek,pulse)
