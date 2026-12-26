extends RefCounted
## Xiaoman's printmaking bench. The first tap chooses a wooden block.
## A mark goes down on contact with the rice paper, never on pickup.
const Mark=preload("res://systems/hallmark.gd")
const Desk=preload("res://actors/dyer.gd")
const Motion=preload("res://actors/pressing.gd")
const TOUCH=Motion.TOUCH
const END=Motion.END
var q=Mark.new()
var art=Desk.new()
var g
var a
var active=false
var pointer=-1
var source=""
var action=""
var age=.0
var ready=.0
var clock=.0
var show_mark=false
var view=0
var state="desk"
var pressing_key=false
var die=[]
var pending=[]
var withdrawing=false
var info=""
var reading=.0
var finishing=false
var hover_tool=-1
var hover_ink=-1
var idle=.0
var sound_at=.0

func setup(game):
    g=game
    a=g.loft
    art.setup(game,q)
    g.crowd.printing=art
func restore():
    active=false
    pending.clear()
    finishing=false
    die=[]
    state="desk"
    clear_touch()
    action=""
    q.begin(g.book.emblem)
    art.use_design(q.marks.is_empty())
    art.reset_wind()
func attach():
    art.studio()
func clear_touch():
    pointer=-1
    source=""
    pressing_key=false
    if action!="stamp":
        q.cancel()
        if action=="write":
            art.rest()
            action=""
func notice(s,d=2.01):
    info=s
    reading=d
func start():
    if not a.active or active or not g.book.home:return
    g.state("signet")
    active=true
    a.still=.0
    q.begin(g.book.emblem)
    art.studio()
    art.rest()
    var first=g.flag("signet")
    state="desk"
    action=""
    ready=.51 if not g.prefs.reduced else .194
    age=.0
    idle=.0
    clock=.0
    sound_at=.0
    reading=.0
    show_mark=false
    finishing=false
    hover_tool=-1
    hover_ink=-1
    art.look(.651 if not g.prefs.reduced else .0)
    art.canvas.display([])
    g.sound.play("drawer",.21,1.266)
    if first:
        a.say("妈妈","这些小木章，陪我跑过十九个港口。给咱家也印一个吧。",5.783)
    else:
        notice("左边选印章，右边蘸颜色。",2.389)
func clear_action():
    action=""
    pending.clear()
    finishing=false
    die=[]
    age=.0
    clear_touch()
    art.rest()
func finish(commit=false):
    if not active:return
    if commit:
        if not q.adopt(g.book):return
        g.save_game(false)
    else:q.begin(g.book.emblem)
    active=false
    clear_action()
    art.fitting(false)
    art.use_design(q.marks.is_empty())
    g.sands.decorate()
    g.chime.palms.imprint(g.chime)
    var outside=state=="proof"
    state="desk"
    a.resume(.0 if outside else .627)
    if commit:
        a.mother.pose("laugh",1.572)
        g.sound.play("chime",-4.92,1.18)
        if q.marks:
            a.say("妈妈","下回买面包，我可要把包面包的纸好好留着。",4.237)
        else:a.say("小满","门帘洗好啦。下回再画一个。",2.593)
    else:g.sound.play("notepaper",-1.17)
func back():
    if not active:return
    if state=="proof":
        g.hands.hidden=false
        art.fitting(false)
        state="desk"
        art.look(.0)
        show_mark=false
        ready=.226
        return
    if state=="close":
        state="desk"
        return
    if action=="write" or pointer!=-1:
        clear_action()
        return
    if action=="stamp":
        if age<TOUCH:q.cancel()
        clear_action()
    if q.diff(g.book):
        state="close"
        art.canvas.display([])
    else:finish()
func present():
    if not active or action=="write" or ready>.0:return
    if action=="stamp":
        finishing=true
        notice("落完这几道印，去门口瞧瞧。")
        return
    if state=="proof":
        finish(true)
        return
    if q.marks.is_empty() and g.book.emblem.is_empty():
        notice("先在圆圈里留个印子吧。")
        state="desk"
        return
    clear_action()
    state="proof"
    a.still=.0
    view=0
    show_mark=false
    art.fitting()
    art.shoot(0)
    ready=.341
    clock=.0
    g.sound.play("notepaper",.0,1.071)
    g.sound.play("flutter",-6.73,1.141,.19)
func lens():
    if state!="proof":return
    view=(view+1)%3
    art.shoot(view,.541 if not g.prefs.reduced else .061)
    g.sound.play("pat",-6.46,1.12)
func choose(i):
    if action=="write" or i<0 or i>q.BRUSH or finishing:return
    q.block=i
    a.still=.0
    show_mark=true
    g.sound.play("inkbox",-1.291,1.+.022*i)
    if i==q.BRUSH:
        notice("按住画一笔，松开收笔。",2.37)
    else:notice(q.SHAPES[i]+"   ·   "+q.COLOURS[q.ink],1.254)
func colour(i):
    if action=="write" or i<0 or i>=q.INKS.size() or finishing:return
    a.still=.0
    q.ink=i
    show_mark=true
    notice(q.COLOURS[i],.929)
    g.sound.play("inkpad",-2.17,.93+.062*i)
func history(which):
    if action=="write":return
    if action=="stamp":
        finishing=false
        if which<0 and pending:
            pending.pop_back()
            notice("收回最后一次落印。",1.07)
            return
        if which<0 and q.line:
            clear_action()
            notice("先不盖这枚。",1.09)
            return
        if which!=0 and q.line:return
        clear_action()
    show_mark=false
    a.still=.0
    var moved=q.erase() if which==0 else q.reverse(which>0)
    notice(("换了张纸，能撤销。" if which==0 else "重做" if which>0 else "撤销") if moved else "已经到底了。",1.597)
    g.sound.play("notepaper",-1.09,1.137 if which<0 else 1.)
func adjust(amount):
    if not active or state!="desk" or action=="write" or finishing:return
    q.resize(q.size_index()+amount)
    a.still=.0
    show_mark=true
    notice("笔尖  "+str(q.nib+1) if q.block==q.BRUSH else "大小  "+str(q.scale+1),.816)
    g.sound.play("pat",-6.86,1.147)
func turn(amount=1):
    if q.block==q.BRUSH or action=="write" or finishing:return
    q.turn(amount)
    a.still=.0
    show_mark=true
    notice("转动   %d°"%(q.turns*15),.72)
    g.sound.play("pat",-5.8,1.251)

func place():
    if action=="write" or state!="desk" or ready>.0 or finishing:return
    if q.marks.size()+pending.size()+int(not q.line.is_empty())>=q.LIMIT:
        notice("纸上满满的了。撤掉几笔，或者先看看门帘。",3.12)
        return
    if action=="stamp":
        if q.block==q.BRUSH:
            notice("等把手里的印章放好，再拿笔。",1.316)
            return
        if pending.size()>=4:
            notice("让我先把手里的盖完吧。",1.467)
            return
        pending.append(q.single())
        show_mark=false
        notice("接着盖   "+q.SHAPES[q.block],.877)
        g.sound.play("pat",-4.31)
        return
    if not q.down():return
    a.still=.0
    reading=.0
    show_mark=false
    age=.0
    if q.block==q.BRUSH:
        action="write"
        sound_at=.36
        g.sound.play("brush1",1.366,1.3)
    else:
        start_stamp(q.line)
func start_stamp(record):
    action="stamp"
    age=.0
    art.rest()
    die=record
    q.line=die
    withdrawing=false
func lift():
    if action!="write":return
    q.extend_line()
    q.lift()
    action=""
    clear_touch()
    if g.prefs.reduced:art.rest()
    g.sound.play("inkbox",-6.71,1.227)
    show_mark=false
    idle=.0
func hit(p):
    var up=art.floor_at(p,.124)
    for i in q.BRUSH:
        if (up-art.block(i)).slide(Vector3.UP).length()<=.05346:
            return ["type",i]
    var middle=art.floor_at(p,.054)
    for i in q.INKS.size():
        var v=middle-art.pad(i)
        if absf(v.x)<.063 and absf(v.z)<.054:return ["ink",i]
    if absf(middle.x-.492)<.153 and absf(middle.z-.20)<.061:return ["type",q.BRUSH]
    var sheet=art.sheet(art.floor_at(p))
    if sheet.distance_to(q.CENTRE)<249.:return ["paper",sheet]
    return ["",-1]
func hover(p):
    if not active or pointer!=-1 or state!="desk" or action=="write" or ready>.0 or g.modal!="" or finishing:return
    var tag=hit(p)
    hover_tool=tag[1] if tag[0]=="type" else -1
    hover_ink=tag[1] if tag[0]=="ink" else -1
    if tag[0]=="paper":
        q.point(tag[1])
        show_mark=true
        idle=.0
    else:show_mark=false
func down(i,p):
    if not active or pointer!=-1 or action=="write" or state!="desk" or ready>.0 or finishing:return false
    var tag=hit(p)
    hover_tool=-1
    hover_ink=-1
    source=tag[0]
    match source:
        "type":
            choose(tag[1])
            pointer=i
        "ink":colour(tag[1])
        "paper":
            pointer=i
            q.point(tag[1])
            show_mark=true
            if q.block==q.BRUSH:place()
        _:return false
    return true
func drag(i,p):
    if pointer!=i:return
    var xy=art.sheet(art.floor_at(p))
    if xy.distance_to(q.CENTRE)>249.:
        if action=="write":lift()
        else:show_mark=false
        return
    q.point(xy)
    idle=.0
    show_mark=true
    if q.block==q.BRUSH:
        if action!="write":place()
        if action=="write":q.extend_line()
    source="paper"
func up(i,p,cancel):
    if pointer!=i:return
    if cancel:
        if action!="stamp":clear_action()
        else:clear_touch()
        return
    pointer=-1
    var xy=art.sheet(art.floor_at(p))
    if source=="paper" and xy.distance_to(q.CENTRE)<=249.:
        q.point(xy)
        if action=="write":lift()
        else:place()
    elif action=="write":lift()
    source=""
func button(cmd):
    if not active or (cmd!="back" and ready>.0):return
    if cmd=="back":
        back()
        return
    if cmd=="signoff":
        present()
        return
    if state=="close" and cmd=="split":
        finish()
        return
    if state=="proof":
        if cmd=="curtain":lens()
        return
    if action=="write" or state!="desk" or pointer!=-1:return
    match cmd:
        "disc":turn()
        "thicker":adjust(1)
        "thinner":adjust(-1)
        "wipe":history(0)
        "repeat":history(1)
        "prior":history(-1)
        "quill":choose(q.BRUSH if q.block!=q.BRUSH else 0)
func press(code,n=-1,shift=false):
    if code==KEY_P and state!="close":
        g.picture()
        return
    if code==KEY_H and state=="proof":
        g.hands.hidden=not g.hands.hidden
        return
    if ready>.0:return
    hover_tool=-1
    hover_ink=-1
    var confirm=code in [KEY_ENTER,KEY_KP_ENTER,KEY_E,KEY_SPACE]
    if state=="close":
        if confirm:present()
        elif code in [KEY_X,KEY_DELETE,KEY_BACKSPACE]:finish()
        elif code==KEY_C:back()
        return
    if state=="proof":
        if confirm or code==KEY_F:present()
        if code in [KEY_R,KEY_V]:lens()
        return
    if action=="write" or pointer!=-1:return
    if code==KEY_F:present()
    elif confirm:
        pressing_key=true
        place()
    elif n>=0:choose(n)
    elif code==KEY_R:turn(-1 if shift else 1)
    elif code==KEY_X:button("quill")
    elif code==KEY_Q:choose(posmod(q.block+(-1 if shift else 1),q.SHAPES.size()))
    elif code==KEY_C:colour(posmod(q.ink+(-1 if shift else 1),q.INKS.size()))
    elif code in [KEY_MINUS,KEY_KP_SUBTRACT,KEY_BRACKETLEFT]:adjust(-1)
    elif code in [KEY_PLUS,KEY_EQUAL,KEY_KP_ADD,KEY_BRACKETRIGHT]:adjust(1)
    elif code in [KEY_Z,KEY_BACKSPACE]:history(1 if shift else -1)
    elif code==KEY_Y:history(1)
    elif code==KEY_DELETE:history(0)
    elif code==KEY_V:
        show_mark=false
        q.point(q.CENTRE)
func pad(code):
    if code==JOY_BUTTON_B:g.back()
    elif code==JOY_BUTTON_A:press(KEY_E)
    elif code==JOY_BUTTON_Y:press(KEY_F)
    elif code==JOY_BUTTON_X:press(KEY_X if state=="close" else KEY_R)
    elif code==JOY_BUTTON_RIGHT_SHOULDER:press(KEY_Q)
    elif code==JOY_BUTTON_LEFT_SHOULDER:press(KEY_Q,-1,true)
    elif code==JOY_BUTTON_DPAD_LEFT:press(KEY_C,-1,true)
    elif code==JOY_BUTTON_DPAD_RIGHT:press(KEY_C)
    elif code==JOY_BUTTON_DPAD_UP:adjust(1)
    elif code==JOY_BUTTON_DPAD_DOWN:adjust(-1)
    elif code==JOY_BUTTON_RIGHT_STICK:press(KEY_Y)
    elif code==JOY_BUTTON_LEFT_STICK:press(KEY_Z)

func step(dt):
    if not active:return
    ready=maxf(.0,ready-dt)
    age+=dt*(1.67 if action=="stamp" and (pending or finishing) else 1.)
    clock+=dt
    idle+=dt
    reading=maxf(.0,reading-dt)
    var h=g.hands
    if state=="proof":
        art.shoot(view,.0,clock)
        return
    if state!="desk":return
    if ready<=.0 and pointer==-1 and not finishing:
        var direction=h.movement()
        if direction.length_squared()>.001:
            var speed=87. if h.key(KEY_SHIFT) else 278.
            q.point(q.cursor+direction*speed*dt)
            show_mark=true
            idle=.0
            if action=="write":q.extend_line()
        if action=="write" and pressing_key and not (h.key(KEY_E) or h.key(KEY_SPACE) or h.key(KEY_ENTER) or h.key(KEY_KP_ENTER) or h.pad_confirm):lift()
    animate(dt)
    if state!="desk" or not active:return
    if action=="write":art.canvas.display([])
    elif show_mark and not q.full():
        art.canvas.display(q.single(),pointer!=-1)
    else:art.canvas.display([])
func animate(dt):
    var lite=g.prefs.reduced
    var rate=1. if not lite else .247
    var spot=art.stroke(q.cursor)
    if action=="write":
        var brush=art.brush
        art.hands.write(brush,spot,dt,lite)
        art.shade(spot+Vector3.UP*.076,.0 if lite else .71)
        sound_at-=dt
        if sound_at<=.0 and idle<.186:
            sound_at=.56
            g.sound.play("brush2",.729,1.147)
    if action=="stamp":
        var press=die[0]
        spot=art.stroke(Vector2(die[4],die[5]))
        var t=age/rate
        if not withdrawing and t>=.579:
            withdrawing=true
            g.sound.play("inkpad",-4.2,1.57)
        var start=art.block(press)
        var ink=art.pad(die[1])
        var pose=art.types[press]
        if not lite:
            pose.transform=art.hands.raised(die,t,start,ink,spot,false)
            art.shade(pose.position)
        if q.line and t>=TOUCH:
            q.lift()
            g.sound.play("impress",.0,.952+.022*die[2])
            g.hands.controller.feel("die")
        if t>=END:
            action=""
            pressing_key=false
            art.rest()
            idle=.0
            if pending:start_stamp(pending.pop_front())
            elif finishing:present()
    elif action=="":
        if art.hands.pen.visible:
            if not art.hands.return_pen(art,dt):art.rest()
        var k=1.-exp(-dt*16.2)
        for i in art.types.size():
            var up=hover_tool==i or q.block==i
            var stamp=art.types[i]
            stamp.position.y=lerpf(stamp.position.y,art.block(i).y+(.012 if up else .0),k)
