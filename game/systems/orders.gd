extends RefCounted
## The copies in this page never go to the counter. A comparison can
## include an impossible manifest, but it can never pay the baker.
const Day=preload("res://systems/vouchers.gd")
var g
var day=1
var index=0
var base=[]
var show=[]
var paid={}
var forecast={}
var census={}
var better=-1
var detail=false
var credit=0
func open(b):
    var live=g.supper.active() and g.supper.given==g.supper.summary.mask and g.supper.summary.mask!=0
    day=b.day if live else b.breakfast[0]
    base=(g.supper.picks if live else b.breakfast[1]).duplicate()
    census=Day.all(day)
    paid=Day.check(day,base)
    credit=0 if live and g.supper.replay else Day.credit(b) if Day.today(b) else Day.paid(b.bags)-Day.paid(b.bags-paid.bags)
    index=0
    detail=false
    reset()
func reset():
    better=-1
    show=base.duplicate()
    forecast=Day.check(day,show)
func best():
    var choices=census.choices
    if better<0:better=choices.find(Day.nearest(day,show))
    else:better=(better+1)%choices.size()
    show=choices[better].duplicate()
    forecast=Day.check(day,show)
    g.sound.play("stamp",-5.)
func change(i,flavour):
    if i<0 or i>=6 or flavour<0 or flavour>2:return
    if flavour and Day.quantity(day,i,flavour)==0:return
    better=-1
    index=i
    show[i]=flavour
    forecast=Day.check(day,show)
    g.sound.play("punch",-4.38,1.129)
func adjust(i,direction=1):
    if i>=0 and i<6:change(i,Day.turns(day,i,show[i],direction))
func key(code,number=-1):
    if code in [KEY_B,KEY_J]:g.back()
    elif number>=0:adjust(number)
    elif code in [KEY_RIGHT,KEY_D,KEY_ENTER,KEY_E,KEY_SPACE]:adjust(index)
    elif code in [KEY_LEFT,KEY_A]:adjust(index,-1)
    elif code in [KEY_UP,KEY_W]:index=posmod(index-1,6)
    elif code in [KEY_DOWN,KEY_S]:index=(index+1)%6
    elif code==KEY_F:best()
    elif code==KEY_H:detail=not detail
    elif code in [KEY_R,KEY_BACKSPACE]:reset()
func touch(cmd):
    match cmd:
        "best":best()
        "clear":reset()
        "chart":detail=not detail
        _:
            if cmd.is_valid_int():
                var i=int(cmd)/3
                var k=int(cmd)%3
                if i>=0 and i<6:change(i,0 if k==show[i] else k)
