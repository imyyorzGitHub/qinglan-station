extends RefCounted
## The shopkeeper can try an exchange before altering the guest list.
## One undo restores the whole exchange. The tickets on the shelf are
## untouched. A guest with no slip can also take another person's place.
const Book=preload("res://systems/vouchers.gd")
const Paper=preload("res://actors/slips_in_wind.gd")
var paper=Paper.new()
var choosing=false
var source=-1
var target=-1
var choice={}
var armed=-1
var tapped=""
var passenger=-1
var original=-1

func active():
    return choosing or source>=0

static func compare(day,picks,donor,other):
    if donor<0 or donor>=Book.SIZE or other<0 or other>=Book.SIZE:return {}
    var a=picks[donor]
    var b=picks[other]
    if a==0 or donor==other:return {}
    var c={"a":a,"b":b,"i":donor,"j":other,"refuse":-1,"same":a==b,"delta":0,"list":[],"report":{}}
    if a==b:return c
    if not Book.quantity(day,other,a):c.refuse=other
    elif b and not Book.quantity(day,donor,b):c.refuse=donor
    if c.refuse>=0:return c
    var trial=picks.duplicate()
    trial[donor]=b
    trial[other]=a
    c.list=trial
    c.report=Book.check(day,trial)
    c.delta=Book.quantity(day,other,a)-Book.quantity(day,donor,a)
    if b:c.delta+=Book.quantity(day,donor,b)-Book.quantity(day,other,b)
    return c

func setup(t):
    paper.setup(t)
    clear()
func clear():
    choosing=false
    source=-1
    target=-1
    choice={}
    armed=-1
    tapped=""
    passenger=-1
    original=-1
func cancel(t):
    if source>=0:
        paper.return_to(t,source)
        t.focus=source
    clear()

func available(t):
    return t.phase=="platform" and t.picks!=Book.EMPTY

func take(t,i):
    if i<0 or i>=Book.SIZE or not t.picks[i] or t.busy():return false
    choosing=false
    source=i
    target=-1
    choice={}
    t.focus=i
    original=t.picks[i]
    t.cue=.0
    paper.lift(t,i)
    t.g.sound.play("draw1",-4.73,1.17)
    return true

func aim(t,i):
    if source<0 or target==i:return
    target=i
    if i>=0:t.focus=i
    choice=compare(t.b.day,t.picks,source,i)
    if i>=0 and i!=source:t.g.sound.play("pat",-10.9,.88+.061*i)

func reason():
    if choice.is_empty():return ""
    if choice.same:return "两张都是%s。"%Book.PASS[choice.a]
    if choice.refuse>=0:
        var ticket=choice.a if choice.refuse==choice.j else choice.b
        return Book.NAMES[choice.refuse]+"只收"+Book.PASS[3-ticket]+"。"
    if not choice.report.ok:return choice.report.why[0]
    return ""

func verdict():
    if choice.is_empty():return ""
    if choice.refuse>=0 or choice.same:return reason()
    var name=Book.NAMES[target]
    var label=("%s和%s换券"%[Book.NAMES[source],name]) if choice.b else ("请%s代替%s"%[name,Book.NAMES[source]])
    var change="一样多" if choice.delta==0 else ("多 %d 袋"%choice.delta if choice.delta>0 else "少 %d 袋"%(-choice.delta))
    return "%s    ·    %s    ·    %d 袋"%[label,change,choice.report.bags]

func changes(day):
    if not choice:return ""
    var a=choice.a
    var b=choice.b
    var name=Book.NAMES[source]
    var other=Book.NAMES[target]
    if choice.same or choice.refuse>=0:
        return "%s把%s递给%s"%[name,Book.PASS[a],other]
    var before=Book.quantity(day,source,a)
    var after=Book.quantity(day,target,a)
    var line="%s %d → %d    %s %d → %d"%[name,before,Book.quantity(day,source,b),other,Book.quantity(day,target,b),after]
    var delta=choice.delta
    var total="一样多" if not delta else "多 %d 袋"%delta if delta>0 else "少 %d 袋"%(-delta)
    return line+"    ·    "+total

func land(t,i):
    if source<0:return
    aim(t,i)
    if t.busy() or t.phase!="platform" or choice.is_empty() or original!=t.picks[source]:
        cancel(t)
        return
    if choice.same or choice.refuse>=0:
        var who=choice.refuse
        var words=reason()
        var accepts=Book.PASS[3-choice.a] if who==choice.j else Book.PASS[3-choice.b]
        cancel(t)
        if who>=0:
            t.people[who].body.pose("listen",.74)
            t.say(who,"我只收"+accepts+"。",2.43)
        else:t.notice(words,1.69)
        t.g.sound.play("pat",-3.56,.897)
        return
    var slip=choice
    var text=verdict()
    t.remember()
    paper.send(t,slip)
    t.picks=slip.list
    for j in [slip.i,slip.j]:
        t.people[j].place(t.picks[j],true)
    t.changes()
    clear()
    t.focus=i
    t.notice(text,2.53)
    t.g.sound.play("punch",-4.7,1.146,paper.span*.81)

func arm(t,by_tap=false):
    if active():
        cancel(t)
        return
    if not available(t) or t.busy() or t.drag!=-1:return
    var i=t.focus
    if not t.picks[i]:
        for j in Book.SIZE:
            if t.picks[j]:
                i=j
                break
    if by_tap:
        choosing=true
        t.cue=.0
        t.g.sound.play("draw1",-5.33,.911)
    else:take(t,i)

func key(t,code,n):
    if t.phase!="platform":return false
    if t.drag!=-1:
        if code in [KEY_BACKSPACE,KEY_Z,KEY_F]:t.reset_input()
        return true
    if not active():
        if code==KEY_F:
            arm(t)
            return true
        return false
    if code in [KEY_BACKSPACE,KEY_Z]:
        cancel(t)
        return true
    if code in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D,KEY_DOWN,KEY_UP,KEY_S,KEY_W] or n in range(6):
        var step=-1 if code in [KEY_LEFT,KEY_A,KEY_W,KEY_UP] else 1
        var i=n if n in range(6) else posmod(t.focus+step,6)
        if choosing:t.focus=i
        else:aim(t,i)
    elif code in [KEY_SPACE,KEY_F,KEY_E,KEY_ENTER,KEY_KP_ENTER]:
        if choosing:take(t,t.focus)
        else:land(t,t.focus)
    return true

func down(t,id,hit):
    if not hit.begins_with("supper@"):return false
    var label=hit.get_slice("@",1)
    if not label.is_valid_int():return false
    var slot=int(label)
    var i=slot/3
    if i<0 or i>=6:return false
    if active():
        passenger=i
    else:
        # A tap still cycles an invitation or explicitly sets a flavour.
        # A drag can only take a ticket that exists in this hand.
        if not t.picks[i] or (slot%3 and t.picks[i]!=slot%3):return false
        armed=i
    tapped=label
    t.drag=id
    t.moved=false
    return true

func dragged(t,p):
    if armed>=0:
        if not take(t,armed):return true
        armed=-1
    if not active():return false
    var i=t.hit_person(p)
    if source>=0:aim(t,i)
    elif i>=0:t.focus=i
    return true

func released(t,p,canceled):
    if armed<0 and tapped=="":return false
    var label=tapped
    var from_tap=passenger>=0
    var hover=t.hit_person(p) if t.moved else passenger
    var tap=not t.moved
    t.drag=-1
    t.moved=false
    t.start_type=0
    t.offer=-1
    tapped=""
    armed=-1
    passenger=-1
    if canceled or (tap and p.distance_to(t.cursor)>15.):
        cancel(t)
        return true
    if not from_tap and tap:
        t.command(label)
    elif choosing:
        if hover>=0:
            t.focus=hover
            if not take(t,hover):t.g.sound.play("pat",-3.6,.855)
    elif source>=0:
        if from_tap and tap and hover!=target and hover!=source:aim(t,hover)
        else:land(t,hover)
    return true
